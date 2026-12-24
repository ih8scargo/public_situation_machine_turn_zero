# Native geometry at the served build. This file does not start the application.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob,
  AtRestScene,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  NinthPerch
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[seal_path, output] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"7909b9a5871bb8f10312d5006303f47d8e384923" = build = String.trim(head)
epsilon = 1.0e-9

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
grounded = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
[_, _, _, _] = square = Enum.take(grounded["boundary"], 4)
table = Computatorium.registration().optics.structural_table
stock = ClaspedSections.table("A")
perch = NinthPerch.read()
optical = sub(perch.optics.five_control.from, table)
true = abs(norm(optical) - 1.5) < epsilon
incoming = sub(table, optical)
vertical = [0.0, 1.5, 0.0]

faces = fn start, finish ->
  delta = sub(finish, start)

  Map.new([underside: stock.underside, top: stock.top], fn {side, y} ->
    parameter = (y - Enum.at(start, 1)) / Enum.at(delta, 1)
    [x, _, z] = stock.center
    point = add(start, scale(delta, parameter))
    radial = norm(sub(point, [x, y, z]))

    {side,
     %{
       point: point,
       parameter: parameter,
       on_segment: parameter >= 0 and parameter <= 1,
       radial: radial,
       inside_bore: radial < stock.bore,
       on_stock: radial >= stock.bore and radial <= stock.radius
     }}
  end)
end

comparison =
  Map.new([straight: optical, upstanding: vertical], fn {choice, outgoing} ->
    finish = add(table, outgoing)
    across = Enum.map([finish, table, incoming], &CardRelationings.point(&1, "B"))
    [last_b, table_b, first_b] = across
    true = abs(norm(sub(table_b, last_b)) - 1.5) < epsilon
    true = abs(norm(sub(first_b, table_b)) - 1.5) < epsilon

    true =
      norm(sub(sub(table_b, last_b), ClaspedSections.vector(scale(outgoing, -1), "B"))) < epsilon

    cosine = dot(unit(optical), unit(outgoing)) |> max(-1.0) |> min(1.0)
    turn = :math.acos(cosine)
    chord = norm(sub(finish, incoming))
    true = abs(chord - 3 * :math.cos(turn / 2)) < epsilon

    {choice,
     %{
       a: [incoming, table, finish],
       b_reciprocal_reversed: across,
       chord: chord,
       legs: [norm(optical), norm(outgoing)],
       bend_degrees: turn * 180 / :math.pi(),
       paired_stock_planes:
         Map.merge(faces.(incoming, table), faces.(table, finish), fn
           :underside, left, _ -> left
           :top, _, right -> right
         end)
     }}
  end)

charts =
  Map.new(~w(A B), fn chart ->
    point = &CardRelationings.point(&1, chart)
    table_here = point.(table)

    params = %{
      "chart" => chart,
      "target" => "projectioning-crossing",
      "side" => "left",
      "pose" => "filed",
      "pivot" => 0
    }

    body = AtRestEmbodiedCob.read(sources, %{}, params)

    other =
      AtRestEmbodiedCob.read(sources, %{}, %{
        params
        | "side" => "right",
          "pose" => "forearm",
          "pivot" => 9
      })

    wrists =
      Enum.map([body, other], fn read ->
        gap = sub(read.wrist.from, read.sleeve.exit)
        ahead = dot(gap, read.sleeve.axis)
        radial = norm(sub(gap, scale(read.sleeve.axis, ahead)))
        true = abs(ahead - 0.4) < epsilon
        true = is_nil(read.sleeve.radius) and is_nil(read.wrist.sleeve_clearance)

        %{
          origin: read.wrist.from,
          pose: read.wrist.pose,
          side: read.wrist.side,
          sleeve: read.sleeve,
          clearance: read.wrist.sleeve_clearance,
          axial_beyond_exit: ahead,
          radial_to_sleeve_axis: radial,
          native_direct_displacement_to_table: sub(table_here, read.wrist.from),
          native_direct_distance_to_table: norm(sub(table_here, read.wrist.from))
        }
      end)

    {chart,
     %{
       registered_groundward: point.(grounded["center"]),
       ordered_groundward_corners: Enum.map(square, point),
       native_structural_table: table_here,
       native_ninth_upper_opening: point.(Computatorium.ninth_join().opening),
       native_groundward_post: point.(perch.groundward.origin),
       seat: body.body.seat,
       virtual_eye: body.body.eye,
       wrists: wrists
     }}
  end)

[a, b] = Enum.map(~w(A B), &charts[&1])

for key <- [
      :registered_groundward,
      :native_structural_table,
      :native_ninth_upper_opening,
      :seat,
      :virtual_eye
    ] do
  true = norm(sub(a[key], CardRelationings.native_point(b[key], "B"))) < epsilon
end

published = seal_path |> File.read!() |> Jason.decode!()
^build = published["executable"]

native_replay =
  for %{"records" => records, "side" => side, "turn" => 1} <- published["connected"], into: %{} do
    outputs =
      Map.new(records, fn {chart, signed} ->
        surface = signed["surface"]
        reference = signed["pair"]["reference"]

        endpoint = fn role ->
          signed["pair"][role]
          |> Map.take(~w(turn role opening phase))
          |> Map.new(fn
            {"turn", value} -> {:turn, value}
            {"role", value} -> {:role, value}
            {"opening", value} -> {:opening, value}
            {"phase", value} -> {:phase, value}
          end)
        end

        # This pure entry point receives public source coordinates for a functional
        # check. Its placeholder registration is never sent to the Harbor.
        stage = %{
          chart: chart,
          registration: :pure_public_readback,
          turn: 1,
          center: %{
            point: surface["center"],
            corners: surface["corners"],
            screen: :public_fixture
          },
          path: %{term: :public_fixture},
          receiving_here: %{center: signed["wrist"]["native_here"]["from"]},
          paired_cob: %{ft: endpoint.("ft"), tf: endpoint.("tf"), reference_course: reference}
        }

        held = AtRestEmbodiedCob.harbor_clip(stage, "out", "straight")
        changed = AtRestEmbodiedCob.harbor_clip(stage, "out", "upstanding")
        ^held = AtRestEmbodiedCob.harbor_clip(stage, "out", "straight")
        nil = AtRestEmbodiedCob.harbor_clip(stage, "out", "unsupported")
        true = changed.cob_pair.ft == held.cob_pair.ft and changed.clip == held.clip
        true = changed.grounded == held.grounded and changed.surface == held.surface
        true = changed.cob_pair.tf.trial.incoming == held.cob_pair.tf.trial.incoming
        true = abs(changed.cob_pair.tf.trial.chord - signed["changed"]["chord"]) < epsilon
        true = abs(changed.cob_pair.tf.trial.developed - 3.0) < epsilon
        2 = length(changed.cob_pair.tf.trial.cuts)
        true = Enum.all?(changed.cob_pair.tf.trial.cuts, &(&1.bore and not &1.finite))

        true =
          norm(sub(changed.visual.center_finite.point, signed["centerMonitor"]["point"])) <
            epsilon

        false = changed.visual.center_finite.finite
        nil = changed.cob_pair.dollop
        nil = changed.cob_pair.table_edge_opening
        nil = changed.cob_pair.traversaling_course.matched_arc

        {chart,
         %{
           ft_held: true,
           own_outbound_only_changed: true,
           held_ground_and_five: true,
           restoring_pose_is_exact: true,
           native_chart: chart,
           source_endpoint: side,
           same_candidate_monitor_miss: changed.visual.center_finite,
           changed_trial: changed.cob_pair.tf.trial,
           held_trial: held.cob_pair.tf.trial
         }}
      end)

    {side, outputs}
  end

2 = map_size(native_replay)

result = %{
  build: build,
  native_public_geometry_functional_replay: native_replay,
  source: "Grounded HERE, registered structural Table and NINTH optical comparison",
  charts: charts,
  table: Map.take(stock, [:top, :underside, :radius, :bore]),
  idealized_articulation: comparison,
  mounted_fit: nil,
  dollop_transform: nil,
  owner_bound_trial_registration: nil,
  pretending_table_opening_edge_registration: nil,
  scope:
    "Independent owner Wrist registrations are still unbound. The virtual comparison uses the native optical axis, its truncated origin and an idealized vertical continuation."
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
