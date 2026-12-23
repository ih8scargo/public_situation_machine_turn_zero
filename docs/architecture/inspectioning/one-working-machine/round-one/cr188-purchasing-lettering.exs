alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestScene,
  CardMotor,
  CardRelationings,
  ConjointRegard,
  EmbodiedRegarding,
  FurnishingSurface,
  GroundwardUpstanding,
  HelicalNext,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, Steeling}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
entering_build = "e0bc6ebd04b62e2b5fddaf6fd590cfad4ca5781a"
successor_build = "f6c8904dbecdf016627be250acbc55dc8211f449"
true = build in [entering_build, successor_build]
[staging_path, earlier_path] = System.argv()
staging = staging_path |> File.read!() |> Jason.decode!()
true = staging["build"] == entering_build and staging["exact_rows_after_staging"]
earlier = earlier_path |> File.read!() |> Jason.decode!()
true = earlier["exact_rows_after_read"]

tolerance = 1.0e-10
degrees = &(&1 * 180 / :math.pi())

bearing = fn [x, y, z] ->
  planar = :math.sqrt(x * x + z * z)
  %{azimuth: degrees.(:math.atan2(x, z)), elevation: degrees.(:math.atan2(y, planar))}
end

angles = fn points ->
  tangents =
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] -> sub(b, a) end)
    |> Enum.reject(&(norm(&1) < tolerance))

  turns =
    tangents
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] -> :math.atan2(norm(cross(a, b)), dot(a, b)) end)

  developed = Enum.sum(Enum.map(tangents, &norm/1))

  %{
    points: length(points),
    length: developed,
    corner_turns_radians: turns,
    total_turn_radians: Enum.sum(turns),
    mean_turn_per_extent: Enum.sum(turns) / developed
  }
end

cards = CardMotor.initial()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
origin_a = CardMotor.originating_bar(cards, "A", nil)
[bar_left, bar_right] = origin_a.bar.working.endpoints
bar_mid = scale(add(bar_left, bar_right), 0.5)
u = unit(sub(bar_right, bar_left))
[seam_from, seam_toward] = origin_a.bar.working.seam
seam_direction = unit(sub(seam_toward, seam_from))
seam_collinearity = norm(cross(u, seam_direction))
true = seam_collinearity < tolerance
v = unit(sub(body["sacral"], origin_a.two.registered_cross))
n = unit(cross(u, v))
true = abs(dot(u, v)) < tolerance
true = norm(sub(cross(u, v), n)) < tolerance

controls =
  for chart <- ~w(A B), station <- ~w(-1 0 1) do
    origin = CardMotor.originating_bar(cards, chart, nil)
    {:ok, read} = CardMotor.regard_bar(cards, origin, station)
    true = read.toward == origin.five.point
    true = Enum.reverse(read.curve.approaching) == read.curve.returning

    %{
      chart: chart,
      station: read.curve.station,
      rotation_degrees: read.curve.degrees,
      from: read.from,
      toward: read.toward,
      held: read.curve.held,
      curve: angles.(read.curve.approaching)
    }
  end

[control | rest] = controls

true =
  Enum.all?(
    rest,
    &(abs(&1.curve.total_turn_radians - control.curve.total_turn_radians) < tolerance)
  )

true = Enum.all?(rest, &(abs(&1.curve.length - control.curve.length) < tolerance))

[stage_a, stage_b] = staging["native_staging"]["a"]
true = stage_a["chart"] == "A" and stage_b["chart"] == "B"
reference_eye = NinthPerch.read().groundward.eye
survey = ResponsiveApproach.source()["doors"]
rooming = ConjointRegard.doors()
true = length(rooming) == 8 and length(survey) == 8

room_frames =
  for {door, address} <- Enum.zip(survey, rooming) do
    id = door["id"]
    true = id == address.id

    true =
      ConjointRegard.valid?(
        %{
          "door" => id,
          "index" => address.index,
          "source" => address.source,
          "extent" => "reading"
        },
        9
      )

    false =
      ConjointRegard.valid?(
        %{
          "door" => id,
          "index" => address.index,
          "source" => address.source,
          "extent" => "reading"
        },
        6
      )

    first = door["first"]
    threshold = door["threshold"]
    ray = sub(threshold, reference_eye)
    corners = door["points"]
    target = stage_a["center"]["corners"]
    comparison = ProjectioningManifold.incidence(target, reference_eye, ray)

    charts =
      for chart <- ~w(A B), into: %{} do
        point = &CardRelationings.point(&1, chart)
        inv = &CardRelationings.native_point(&1, chart)
        vector = &sub(point.(&1), point.([0, 0, 0]))
        signed = Enum.map(corners, point)
        [a, b, _, d] = signed
        signed_u = unit(sub(b, a))
        signed_v = unit(sub(d, a))
        signed_n = unit(cross(signed_u, signed_v))
        true = abs(dot(signed_u, signed_v)) < tolerance

        true =
          Enum.all?(Enum.zip(corners, signed), fn {x, y} -> norm(sub(x, inv.(y))) < tolerance end)

        signed_screen = if chart == "A", do: target, else: stage_b["center"]["corners"]

        signed_cut =
          ProjectioningManifold.incidence(signed_screen, point.(reference_eye), vector.(ray))

        true = abs(signed_cut.parameter - comparison.parameter) < tolerance
        true = norm(sub(inv.(signed_cut.point), comparison.point)) < tolerance
        true = signed_cut.inside == comparison.inside

        {chart,
         %{
           same_stage_screen_cut: signed_cut,
           eye: point.(reference_eye),
           first: point.(first),
           threshold: point.(threshold),
           bearing_vector: vector.(door["bearing"]),
           corners: signed,
           axes: [signed_u, signed_v, signed_n],
           opening_cut:
             ProjectioningManifold.incidence(signed, point.(reference_eye), vector.(ray))
         }}
      end

    %{
      source: address.source,
      rooming: id,
      request_ordinal: 9,
      survey_bearing_degrees: bearing.(door["bearing"]).azimuth,
      eye_to_threshold_comparison: bearing.(ray),
      charts: charts,
      same_stage_screen_comparison_a: comparison,
      same_stage_screen_on_eye_to_threshold_segment:
        match?(%{inside: true, parameter: t} when t > 0 and t <= 1, comparison),
      registered_pocket_count: length(InauguralComingAboard.pockets(id)),
      material_approach_acquired: false
    }
  end

owner_returns =
  for owner <- ~w(a b) do
    for stage <- staging["native_staging"][owner] do
      chart = stage["chart"]
      source = stage["supplying_here"]
      recipient = stage["receiving_here"]
      true = source["grounding"] != recipient["grounding"]
      true = Enum.all?(~w(file folder term road bearing), &Map.has_key?(stage["path"], &1))
      true = is_nil(stage["acquisition"])
      cut = stage["six"]["cut"]
      true = cut["hit"]["inside"]

      %{
        chart: chart,
        owning_rooming: recipient["origin"]["door"],
        supplying_rooming: source["origin"]["door"],
        supplying_here: source["center"],
        receiving_here: recipient["center"],
        signed_pathway_bearing: stage["path"]["bearing"]["signed"],
        prepared_center: stage["center"]["point"],
        cut_parameter: cut["hit"]["parameter"],
        cut_radial_clearance: cut["radial_clearance"],
        source_file_and_term_present: true,
        held_turn: stage["turn"]
      }
    end
  end

m = CoBuilding.model(CoBuilding.new())

material_letters =
  for {letter, id} <- [{"M", "cb:terminal-M"}, {"R", "cb:R"}], into: %{} do
    part = CoBuilding.selected(m, id)
    shape = part.source_geometry

    midpoint = fn ring ->
      scale(Enum.reduce(ring, [0, 0, 0], &add/2), 1.0 / length(ring))
    end

    segments =
      for %{faces: [from, to | _]} <- shape.cells do
        [midpoint.(from), midpoint.(to)]
      end

    {letter,
     %{
       source_id: part.source_letter,
       source_address: part.source_id,
       source_hash: part.source_hash,
       normal: part.plane_normal,
       segments: segments,
       vertices: Enum.uniq(shape.vertices),
       source_faces: length(shape.faces),
       acquired: part.acquired
     }}
  end

lift = HelicalNext.reference()
lift_a = HelicalNext.regarding(lift, "A")
lift_b = HelicalNext.regarding(lift, "B")

samples =
  for {a, b} <- Enum.zip(lift_a.stations, lift_b.stations) do
    true = a.index == b.index

    true =
      norm(sub(a.point.regarded, CardRelationings.native_point(b.point.regarded, "B"))) <
        tolerance

    a.point.regarded
  end

five = FurnishingSurface.fifth_projection("A")

result = %{
  build: build,
  chart_transport: CardRelationings.source()["chart"],
  rest_bar_frame: %{
    origin: bar_mid,
    axes: [u, v, n],
    length: norm(sub(bar_right, bar_left)),
    signed_chart: "A",
    native_seam_parallel_residual: seam_collinearity,
    scope: "Comparison plane from Bar transverse and registered TWO toward sacral"
  },
  native_working_bar_controls: controls,
  source_bearings: %{
    historical_survey_convention: "atan2(X,Z) in native chart A",
    rooms: room_frames
  },
  existing_groundward_bumps: GroundwardUpstanding.calibration(),
  ground_zero: origin_a.zero.ground,
  medium_five: five,
  common_hip_pivot: body["sacral"],
  local_owner_staging_evidence_build: staging["build"],
  local_owner_staging: owner_returns,
  earlier_asymmetric: %{
    build: earlier["build"],
    bearings: Enum.map(earlier["cr186"]["two_directions"], & &1["origin_bearinging"])
  },
  paired_lock: staging["paired_local_lock"],
  wharf: %{
    office: AtRestRestep.wharf_receiving(),
    comparison:
      (
        crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
        NinthPerch.wharf_regard(NinthPerch.read(), crossing, "A")
      )
  },
  elevator: %{
    source: lift_a.source,
    beginning: hd(samples),
    ending: List.last(samples),
    curve: angles.(samples),
    same_occurrence_mounted_join: false
  },
  historical_display_stations:
    Enum.filter(Steeling.model(Steeling.defaults())["stations"], &(&1["letter"] in ~w(C I T M))),
  materials: material_letters
}

IO.puts(Jason.encode!(result, pretty: true))
