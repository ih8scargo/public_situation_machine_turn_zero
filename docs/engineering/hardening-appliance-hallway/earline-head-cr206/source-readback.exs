# Read-only source comparison. Run against the served candidate without starting the app.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob,
  AtRestPurchasingSurfacing,
  AtRestScene,
  BarLettering,
  CardRelationings,
  ClaspedSections,
  FurnishingSurface,
  InscriptionResolution,
  NinthPerch,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  SeventhReference
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

glyphs = fn source -> source["text"] |> String.replace(" ", "") |> String.graphemes() end
[short, long] = SeventhReference.inscription_references()
bunting = SeventhReference.inscription_ancestry()
short_glyphs = glyphs.(short)
long_glyphs = glyphs.(long)
25 = length(short_glyphs)
26 = length(long_glyphs)
"U" = Enum.at(long_glyphs, 16)
^short_glyphs = List.delete_at(long_glyphs, 16)
false = List.delete_at(long_glyphs, 15) == short_glyphs
false = List.delete_at(long_glyphs, 17) == short_glyphs

kept = Enum.reject(1..26, &(&1 == 17))

pairs =
  Enum.map(Enum.with_index(kept, 1), fn {from, toward} ->
    glyph = Enum.at(long_glyphs, from - 1)
    ^glyph = Enum.at(short_glyphs, toward - 1)
    %{from: from, toward: toward, glyph: glyph}
  end)

[17] = Enum.to_list(1..26) -- Enum.map(pairs, & &1.from)
backward = Map.new(pairs, &{&1.toward, &1.from})
25 = map_size(backward)
^kept = Enum.map(1..25, &Map.fetch!(backward, &1))
[first_pair, second_pair | tail] = pairs
duplicated = [%{first_pair | toward: second_pair.toward}, second_pair | tail]
24 = map_size(Map.new(duplicated, &{&1.toward, &1.from}))

letters = InscriptionResolution.letters()
25 = length(letters)
bunting_glyphs = glyphs.(bunting)
^bunting_glyphs = Enum.map(letters, & &1["letter"])

machine_overlay =
  Enum.map(8..14, fn index ->
    glyph = Enum.at(short_glyphs, index - 1)
    ^glyph = Enum.at(bunting_glyphs, index + 10)

    %{
      glyph: glyph,
      machine_for_index: index,
      bunting_index: index + 11,
      bunting_source_id: Enum.at(letters, index + 10)["id"]
    }
  end)

nil = short["geometry"]
nil = long["geometry"]
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
%{bar_extents: 26, letter_extents: 25, ordered_signed_measure: nil} = law.extent_correspondence
{:error, missing_law} = ProjectioningLaw.require_integrated(law)
nil = law.u13.actual_return.finite_line

workshop_u13 =
  for chart <- ~w(A B), into: %{} do
    {:ok, workshop} = ProjectioningLaw.workshop_projection(law, chart)
    true = workshop.forward.inside and workshop.reverse.inside
    true = workshop.forward.signed > 0 and workshop.reverse.signed < 0
    true = norm(sub(workshop.forward.point, workshop.reverse.point)) < 1.0e-9

    {chart,
     Map.take(workshop, [
       :source,
       :scope,
       :aperture,
       :center,
       :forward,
       :reverse,
       :return_toward_here
     ])}
  end

e25 = List.last(letters)
%{"letter" => "E", "index" => 25} = e25
[before, terminal] = Enum.take(e25["samples"], -2)
25 = terminal["purchase"]

e_refusals =
  for chart <- ~w(A B), door <- BarLettering.roomings() do
    {:error, :unregistered_letter_or_rooming} = BarLettering.read(%{}, %{chart: chart}, "E", door)
    %{chart: chart, rooming: door, result: "unregistered_letter_or_rooming"}
  end

# A representative continuous angle family: trace the middle-height line of a registered Door.
# Transform the same ray and its local axes together into the reciprocal chart.
rooming = ResponsiveApproach.rooming("ROOMING/01")
eye = NinthPerch.read().groundward.eye

angles =
  for chart <- ~w(A B) do
    signed = &CardRelationings.point(&1, chart)
    [a, b, _, d] = corners = Enum.map(rooming["points"], signed)
    origin = signed.(eye)
    across = sub(b, a)
    up = sub(d, a)
    midpoint = add(a, scale(up, 0.5))
    normal = unit(cross(across, up))
    toward = if dot(sub(midpoint, origin), normal) > 0, do: normal, else: scale(normal, -1)

    samples =
      Enum.map([-0.05, 0.0, 0.25, 0.5, 0.75, 1.0, 1.05], fn u ->
        ray = sub(add(midpoint, scale(across, u)), origin)
        hit = ProjectioningManifold.incidence(corners, origin, ray)
        true = abs(hit.parameter - 1.0) < 1.0e-9
        true = hit.inside == (u > 0 and u < 1)
        reverse = ProjectioningManifold.incidence(corners, origin, scale(ray, -1))
        true = reverse.parameter < 0

        %{
          u: u,
          angle_radians: :math.atan2(dot(ray, unit(across)), dot(ray, toward)),
          finite_forward: hit.inside and hit.parameter > 0,
          reverse_parameter: reverse.parameter
        }
      end)

    nil = ProjectioningManifold.incidence(corners, origin, across)

    %{
      chart: chart,
      origin: origin,
      forward_normal: toward,
      perpendicular_from_eye: abs(dot(sub(midpoint, origin), normal)),
      samples: samples
    }
  end

[first_chart, reciprocal_chart] = angles

true =
  Enum.zip(first_chart.samples, reciprocal_chart.samples)
  |> Enum.all?(fn {first, reciprocal} ->
    abs(first.angle_radians - reciprocal.angle_radians) < 1.0e-9
  end)

signed_tip = AtRestPurchasingSurfacing.read(%{}, %{})
0.01 = signed_tip.resolution.extent
nil = signed_tip.resolution.mounted_receiver

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

roots =
  for chart <- ~w(A B), into: %{} do
    pose =
      AtRestEmbodiedCob.read(sources, %{}, %{
        "chart" => chart,
        "target" => "projectioning-crossing",
        "side" => "left",
        "pose" => "filed",
        "pivot" => 0
      })

    purchasing = signed_tip.charts[chart]
    true = abs(norm(purchasing.displacement) - 0.01) < 1.0e-9
    true = norm(sub(purchasing.from, purchasing.returned)) < 1.0e-9
    nil = pose.sleeve.radius

    {chart,
     %{
       seat: pose.body.seat,
       sleeve: Map.take(pose.sleeve, [:entry, :exit, :axis, :radius]),
       pointer: Map.take(pose.pointer, [:source, :origin, :tip, :extent, :seam]),
       five_tip: Map.take(purchasing, [:from, :toward, :direction, :returned]),
       e25_terminal: CardRelationings.point(terminal["point"], chart),
       e25_tangent: ClaspedSections.vector(terminal["tangent"], chart),
       u13_bearing: ClaspedSections.vector(law.u13.zeroeth.direction, chart)
     }}
  end

root_angles =
  for chart <- ~w(A B), into: %{} do
    [a, b, _, d] = corners = Enum.map(rooming["points"], &CardRelationings.point(&1, chart))
    tangent = unit(sub(b, a))
    normal = unit(cross(sub(b, a), sub(d, a)))
    endpoints = [add(a, scale(sub(d, a), 0.5)), add(b, scale(sub(d, a), 0.5))]
    [from, toward] = endpoints
    middle = scale(add(from, toward), 0.5)

    limit = fn origin ->
      forward = if dot(sub(middle, origin), normal) > 0, do: normal, else: scale(normal, -1)
      midpoint_ray = sub(middle, origin)

      %{inside: true, parameter: parameter} =
        ProjectioningManifold.incidence(corners, origin, midpoint_ray)

      true = parameter > 0

      signed_bearing = fn point ->
        ray = sub(point, origin)
        :math.atan2(dot(ray, tangent), dot(ray, forward))
      end

      %{
        origin: origin,
        endpoint_angles: Enum.map(endpoints, signed_bearing),
        midpoint_angle: signed_bearing.(middle),
        midpoint_inside: true
      }
    end

    root = roots[chart]

    {chart,
     %{registered_seat: limit.(root.seat), registered_sleeve_exit: limit.(root.sleeve.exit)}}
  end

result = %{
  lexical: %{
    bunting: bunting,
    bunting_source_addresses: Enum.map(letters, &Map.take(&1, ~w(id index letter word))),
    machine_for: short,
    machine_four: long,
    reserved_u17: %{glyph: "U", four_ordinal: 17, spatial_address: nil},
    ordered_pairs: pairs,
    distinct_machine_overlay: machine_overlay
  },
  e25: %{
    id: e25["id"],
    previous_sample: before,
    terminal: terminal,
    sampled_terminal_direction: unit(sub(terminal["point"], before["point"]))
  },
  e14: %{registered_post: nil, signed_counterpart_residual: nil, ordinary_refusals: e_refusals},
  u13: Map.take(law.u13, [:id, :zeroeth, :normalized_center, :actual_return]),
  u13_workshop: workshop_u13,
  integrated_law: %{extent_correspondence: law.extent_correspondence, missing: missing_law},
  angle_trial: %{
    door: rooming["id"],
    source: rooming["thresholdSource"],
    origin_source: "NinthPerch.read().groundward.eye",
    charts: angles,
    alternative_filed_roots: root_angles
  },
  signed_five_tip: signed_tip.resolution,
  signed_roots: roots,
  five:
    Map.new(~w(A B), fn chart ->
      five = FurnishingSurface.fifth_projection(chart)
      {chart, Map.put(five, :structural_offset_extent, norm(five.offset))}
    end)
}

File.write!(
  System.fetch_env!("EARLINE_SOURCE_READBACK"),
  Jason.encode!(result, pretty: true) <> "\n"
)
