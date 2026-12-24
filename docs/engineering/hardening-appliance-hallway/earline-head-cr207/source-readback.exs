# Read-only source comparison. Run against the served candidate without starting the app.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob,
  AtRestGroundwardIncidence,
  AtRestPurchasingSurfacing,
  AtRestScene,
  BarLettering,
  CardRelationings,
  ClaspedSections,
  Computatorium,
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

# The source fixes the incoming tangent. Test a straight Return to independent
# Groundward HERE as a comparator, with no assertion of an installed XT course.
ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
tangent = unit(terminal["tangent"])
normal = cross([0, 0, 1], tangent)
last_secant = unit(sub(terminal["point"], before["point"]))
path = Enum.flat_map(letters, &Enum.map(&1["samples"], fn sample -> sample["point"] end))

sampled_length = fn points ->
  points
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.map(fn [p, q] -> norm(sub(q, p)) end)
  |> Enum.sum()
end

7.539640291 = Float.round(sampled_length.(path), 9)

terminal_trial =
  for chart <- ~w(A B), into: %{} do
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    terminal_point = point.(terminal["point"])
    groundward = point.(ground["center"])
    eye = point.(eye)
    camera = point.(Computatorium.reference().camera)
    true = norm(sub(eye, camera)) > 1.0e-9
    return_direction = unit(sub(groundward, terminal_point))
    incoming = vector.(tangent)

    turn_angle =
      :math.atan2(norm(cross(incoming, return_direction)), dot(incoming, return_direction))

    true = norm(cross(scale(incoming, -1), return_direction)) > 1.0e-9
    inverse = CardRelationings.native_point(terminal_point, chart)
    true = norm(sub(inverse, terminal["point"])) < 1.0e-9

    {chart,
     %{
       terminal: terminal_point,
       incoming_tangent: incoming,
       sample_secant: vector.(last_secant),
       in_plane_normal: vector.(normal),
       groundward_here: groundward,
       straight_return_direction: return_direction,
       straight_return_extent: norm(sub(groundward, terminal_point)),
       deflection_radians: turn_angle,
       eye: eye,
       fixed_camera: camera,
       qualified_xt_return: nil,
       pinning_seat: nil,
       pinning_support: nil
     }}
  end

true =
  abs(terminal_trial["A"].deflection_radians - terminal_trial["B"].deflection_radians) < 1.0e-9

result =
  Map.put(result, :e25_terminal_trial, %{
    source: "CivicInstrument registration inscription Letter 25 terminal sample",
    groundward_source: "CardRelationings.source/0#/squares/grounded-HERE",
    eye_source: "NinthPerch.read/0#/groundward/eye",
    camera_source: "Computatorium.reference/0#/camera",
    sampled_course_length: sampled_length.(path),
    sampled_course_chord: norm(sub(List.last(path), hd(path))),
    sampled_curve_sections: length(letters),
    sample_intervals: length(letters) * (length(e25["samples"]) - 1),
    charts: terminal_trial
  })

# Re-execute the finite incidence reader using the exact signed surfaces
# returned by the connected fixture. Authorization was exercised by the browser.
connected = System.fetch_env!("EARLINE_CONNECTED_READBACK") |> File.read!() |> Jason.decode!()

corner_replay =
  for %{"side" => owner, "records" => records} <- Enum.take(connected, 2),
      {chart, record} <- records,
      into: %{} do
    slice = fn source, keys ->
      Map.new(keys, fn key -> {key, Map.fetch!(source, Atom.to_string(key))} end)
    end

    clip = %{
      chart: chart,
      grounded: slice.(record["grounded"], [:center, :corners]),
      surface: slice.(record["surface"], [:source, :corners]),
      registration: nil
    }

    crossing = sources["projectioning-crossing"]
    native = AtRestGroundwardIncidence.read(clip, crossing, %{})
    16 = length(native.choices)
    finite = fn cut -> cut.status == "finite prospective cut" end
    4 = Enum.count(native.choices, &finite.(&1.near))
    0 = Enum.count(native.choices, &finite.(&1.far))
    nil = native.sq_binding
    false = match?(%{e: %{}}, AtRestGroundwardIncidence.read(clip, crossing, %{"corner" => 16}))

    false =
      match?(
        %{e: %{}},
        AtRestGroundwardIncidence.read(clip, crossing, %{"e_source" => "unregistered"})
      )

    rooms =
      for room <- BarLettering.roomings() do
        %{gallery: gallery} = AtRestGroundwardIncidence.read(clip, crossing, %{"rooming" => room})
        true = gallery.inverse < 1.0e-9
        gallery
      end

    {"#{owner}/#{chart}",
     %{
       choices: native.choices,
       rooms: rooms,
       near_bounded_cuts: 4,
       further_bounded_cuts: 0,
       unregistered_source_refused: true
     }}
  end

4 = map_size(corner_replay)
result = Map.put(result, :connected_surface_incidence, corner_replay)

File.write!(
  System.fetch_env!("EARLINE_SOURCE_READBACK"),
  Jason.encode!(result, pretty: true) <> "\n"
)
