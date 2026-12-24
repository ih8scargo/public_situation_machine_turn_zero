# Read-only B-first North/NINTH source comparison. No application start or registration mutation.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOagRegarding,
  AtRestScene,
  BarLettering,
  CardRelationings,
  ClaspedSections,
  ConjointZero,
  InauguralComingAboard,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[output] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
true = build in ["7909b9a5871bb8f10312d5006303f47d8e384923"]
tol = 1.0e-9
near = fn a, b -> norm(sub(a, b)) < tol end
crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
reliable = ProjectioningManifold.reliable()
[grounded | _] = CardRelationings.source()["squares"]
"grounded-HERE" = grounded["id"]
ground = Enum.take(grounded["boundary"], 4)
font_path = "assets/js/workshop/inspection.js"
[_, bitmap] = Regex.run(~r/\bE:(\[[^\]]+\])/, File.read!(font_path))
bitmap = bitmap |> String.replace("'", "\"") |> Jason.decode!()
false = "E" in BarLettering.letters()

{:error, :unregistered_letter_or_rooming} =
  BarLettering.read(%{}, %{chart: "B"}, "E", "ROOMING/01")

nil = AtRestOagRegarding.acquired_line(nil, "B")

frames =
  for chart <- ~w(B A), into: %{} do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    row = ProjectioningManifold.crossing_regard(crossing, chart)
    nil = row.common_square_binding
    nil = row.installed_crossing
    4 = length(row.native_squares)
    4 = length(row.local_squares)

    slots =
      Enum.map(row.native_squares, fn square ->
        [a, b, c, d] = square.corners
        u = sub(b, a)
        v = sub(d, a)
        true = abs(dot(unit(u), unit(v))) < tol
        true = near.(add(b, v), c)
        normal = unit(cross(u, v))
        center = scale(Enum.reduce(square.corners, &add/2), 0.25)
        registration = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == square.id))
        placed_center = sign.(registration["center"])

        inside =
          ProjectioningManifold.incidence(square.corners, add(center, normal), scale(normal, -2))

        true = inside.inside
        true = abs(inside.parameter - 0.5) < tol
        nil = ProjectioningManifold.incidence(square.corners, add(center, normal), u)
        behind = ProjectioningManifold.incidence(square.corners, add(center, normal), normal)
        true = behind.inside and behind.parameter < 0

        misplaced =
          ProjectioningManifold.incidence(
            square.corners,
            add(add(center, u), normal),
            scale(normal, -2)
          )

        false = misplaced.inside

        corners =
          Enum.with_index(square.corners, 1)
          |> Enum.map(fn {p, slot} ->
            minus =
              ProjectioningManifold.incidence(square.corners, add(p, normal), scale(normal, -2))

            plus =
              ProjectioningManifold.incidence(square.corners, sub(p, normal), scale(normal, 2))

            true = near.(minus.point, p) and near.(plus.point, p)
            true = abs(minus.signed + plus.signed) < tol
            true = abs(plus.parameter - 0.5) < tol
            false = minus.inside or plus.inside

            %{
              slot: slot,
              corner: p,
              half_diagonal: sub(p, center),
              center_span: norm(sub(p, center)),
              negative: minus,
              positive: plus,
              strict_finite_receiver: false
            }
          end)

        Map.merge(square, %{
          center: center,
          native_placed_center: placed_center,
          placed_to_source_center: norm(sub(placed_center, center)),
          basis: [unit(u), unit(v), normal],
          edge_extents: [norm(u), norm(v)],
          rectangle_center_hit: inside,
          translated_plane_miss: misplaced,
          backwards_plane_cut: behind,
          parallel: nil,
          slots: corners
        })
      end)

    ground_normal = vector.(grounded["normal"])
    monitor_normal = vector.(Enum.at(reliable["monitor"]["basis"], 2))
    true = abs(dot(ground_normal, monitor_normal)) < tol

    rooms =
      Enum.map(ResponsiveApproach.doors(%{locality: nil}), fn %{"id" => id} ->
        room = ResponsiveApproach.rooming(id)
        [inside, a, _, _, b, closed] = room["floor"]
        true = near.(inside, closed)
        centroid = scale(add(add(a, b), inside), 1 / 3)
        true = near.(sub(room["table"], centroid), [0, 1.025, 0])
        path = hd(ResponsiveApproach.source()["table"]["paths"])
        table_origin = ResponsiveApproach.source()["table"]["point"]
        recovered = Enum.map(room["tablePath"], &add(sub(&1, room["table"]), table_origin))
        residual = Enum.zip_with(path, recovered, fn p, q -> norm(sub(p, q)) end) |> Enum.max()
        true = residual < tol
        view = vector.(room["bearing"])
        [x, _, z] = room["bearing"]

        %{
          id: id,
          threshold_source: room["thresholdSource"],
          floor_source: room["floorSource"],
          table_source: room["tableSource"],
          threshold: sign.(room["threshold"]),
          floor: Enum.map(room["floor"], sign),
          table: sign.(room["table"]),
          table_path_inverse: residual,
          bearing: view,
          azimuth_a: :math.atan2(x, z) * 180 / :math.pi(),
          native_pocket_keys: Enum.map(InauguralComingAboard.pockets(id), & &1["key"]),
          own_pocketing_qualification: nil
        }
      end)

    8 = length(rooms)
    8 = MapSet.size(MapSet.new(rooms, & &1.table))
    [2, 0, 0, 0, 0, 0, 0, 0] = Enum.map(rooms, &length(&1.native_pocket_keys))

    {chart,
     %{
       ground: %{
         center: sign.(grounded["center"]),
         corners: Enum.map(ground, sign),
         normal: ground_normal
       },
       monitor: %{center: sign.(reliable["monitor"]["center"]), normal: monitor_normal},
       distinct_native_frames:
         for(
           name <- ~w(here monitor staging),
           into: %{},
           do: {name, sign.(reliable[name]["center"])}
         ),
       crossing:
         Map.take(row, [
           :source,
           :center,
           :diagonals,
           :entrances,
           :edge_extent,
           :common_square_binding
         ]),
       native_square_comparators: slots,
       rooming: rooms
     }}
  end

b = frames["B"]
a = frames["A"]

inverse = fn xs, ys ->
  Enum.zip_with(xs, ys, fn x, y ->
    norm(sub(x, CardRelationings.native_point(y, "B")))
  end)
  |> Enum.max()
end

corner_inverse =
  Enum.zip_with(a.native_square_comparators, b.native_square_comparators, fn left, right ->
    true = left.id == right.id
    inverse.(left.corners, right.corners)
  end)
  |> Enum.max()

true = corner_inverse < tol
room_inverse = inverse.(Enum.map(a.rooming, & &1.table), Enum.map(b.rooming, & &1.table))
true = room_inverse < tol

# The finite, read-only OAG reader receives source points for an isolated
# functional comparison. This is not an acquired Road or a selected E receipt.
source = ProjectioningManifold.reliable()["seam"]
[first, last] = source

oag =
  Map.new(~w(B A), fn chart ->
    sign = &CardRelationings.point(&1, chart)

    probe =
      AtRestOagRegarding.acquired_line(
        %{zero: sign.(first), intervals: [%{point: sign.(last)}]},
        chart
      )

    nil = probe.e14.binding
    nil = probe.e14.segment_addresses
    {chart, probe.e14}
  end)

resolution = ConjointZero.signed_resolution()
true = abs(resolution.appointed_seventh - :math.atan(1 / :math.sqrt(2)) * 180 / :math.pi()) < tol

result = %{
  build: build,
  comparison_order: ["B", "A"],
  frames: frames,
  round_six_base_a: get_in(VolumetricStanding.registration(), ["landinging", "base"]),
  inverse: %{corner_max: corner_inverse, rooming_table_max: room_inverse},
  candidate_ordered_corners: 16,
  mounted_corner_slots: 0,
  native_resolution: resolution,
  e: %{
    source_display: %{path: font_path, bitmap: bitmap},
    ordinary_letter_registry: BarLettering.letters(),
    registered_lexical_source_count:
      Enum.count(InscriptionResolution.letters(), &(&1["letter"] == "E")),
    oag_functional_refusal: oag,
    selected_acquired_e: nil
  },
  device_place_registration: nil,
  physical_monitor_measurement: nil,
  actual_e_head_to_post: nil,
  same_occurrence_e_tail_next_pin: nil,
  human_stop: true
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
