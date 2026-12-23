alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  NinthPerch,
  ProjectioningManifold,
  ReciprocalRegistration
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
true = build == "e0bc6ebd04b62e2b5fddaf6fd590cfad4ca5781a"

tolerance = 1.0e-10
registered = ReciprocalRegistration.source()["planes"]
[grounded, constitutional] = registered
true = grounded["id"] == "grounded-HERE"
true = constitutional["id"] == "constitutional:HERE"
true = grounded["center"] != constitutional["center"]

near_and_far = NinthPerch.read().aperture
[near, far] = near_and_far

topology = fn [a, b, c, d] ->
  u = sub(b, a)
  v = sub(d, a)
  true = abs(dot(unit(u), unit(v))) < tolerance
  true = norm(sub(c, add(b, v))) < tolerance
  %{u: unit(u), v: unit(v), n: unit(cross(u, v)), width: norm(u), height: norm(v)}
end

sides =
  Enum.map(0..3, fn index ->
    next = rem(index + 1, 4)
    [Enum.at(near, index), Enum.at(near, next), Enum.at(far, next), Enum.at(far, index)]
  end)

for side <- sides do
  true = abs(dot(topology.(near).n, topology.(side).n)) < tolerance
end

charts =
  for chart <- ~w(A B), into: %{} do
    point = &CardRelationings.point(&1, chart)
    inverse = &CardRelationings.native_point(&1, chart)
    vector = &sub(point.(&1), point.([0, 0, 0]))
    native_faces = Enum.map(0..9, &CardMotor.face(&1, chart))
    true = native_faces |> Enum.map(& &1["id"]) |> Enum.uniq() |> length() == 10
    origin = CardMotor.originating_bar(%{"sequence" => 0}, chart, nil)
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
    two = origin.two.registered_cross
    sacral = body["sacral"]
    true = sacral == origin.zero.pivot
    direction = sub(sacral, two)
    true = norm(direction) > 0

    true =
      norm(sub(inverse.(two), CardMotor.originating_bar(%{}, "A", nil).two.registered_cross)) <
        tolerance

    sections =
      for %{"vertices" => [pivot, left, right, pivot]} = section <- body["hipSections"] do
        true = pivot == sacral
        normal = unit(cross(sub(left, pivot), sub(right, pivot)))

        %{
          source: section["materialAddress"],
          vertices: [pivot, left, right, pivot],
          n: normal,
          base: norm(sub(right, left)),
          two_signed_plane_distance: dot(sub(two, pivot), normal),
          regarding: %{
            forward: %{from: two, toward: sacral, direction: unit(direction)},
            inverse: %{from: sacral, toward: two, direction: unit(scale(direction, -1))}
          }
        }
      end

    true = length(sections) == 3
    true = Enum.all?(sections, &(abs(&1.base - 0.35 / 3) < tolerance))
    [first, middle, last] = sections
    true = norm(sub(first.n, middle.n)) < tolerance and norm(sub(middle.n, last.n)) < tolerance

    eye = body["eye"]

    apertures =
      Enum.zip(~w(near far), near_and_far)
      |> Map.new(fn {office, corners} ->
        signed = Enum.map(corners, point)
        eye_hit = ProjectioningManifold.incidence(signed, eye["origin"], eye["direction"])
        sacral_hit = ProjectioningManifold.incidence(signed, two, direction)

        {
          office,
          %{
            corners: signed,
            frame: topology.(signed),
            native_eye: eye_hit,
            proposed_two_to_sacral: sacral_hit
          }
        }
      end)

    zero = point.([0, 0, 0])
    inverse_vector = &sub(inverse.(add(zero, &1)), inverse.(zero))
    true = norm(sub(inverse_vector.(direction), sub(inverse.(sacral), inverse.(two)))) < tolerance

    {chart,
     %{
       registered_faces: Enum.map(native_faces, &Map.take(&1, ~w(id ordinal))),
       registered_two: two,
       resolving_cross: origin.two.resolving_cross,
       sacral: sacral,
       working_bar: origin.bar.working,
       registry_center: origin.bar.center,
       five: origin.five.point,
       direction: direction,
       extent: norm(direction),
       pivot_axis: body["axis"],
       hip_sections: sections,
       aperture: apertures,
       registered_planes:
         Enum.map(registered, fn %{"boundary" => corners, "center" => center, "id" => id} = p ->
           basis = Enum.map(~w(u v normal), &vector.(p[&1]))
           [u, v, n] = basis
           true = norm(sub(cross(u, v), n)) < tolerance
           %{id: id, origin: point.(center), basis: basis, corners: Enum.map(corners, point)}
         end)
     }}
  end

%{"A" => a, "B" => b} = charts
expected_b = sub(CardRelationings.point(a.direction, "B"), CardRelationings.point([0, 0, 0], "B"))
true = norm(sub(b.direction, expected_b)) < tolerance
true = norm(sub(a.direction, [0, -1.3, -2.175])) < tolerance

for office <- ~w(near far), key <- [:native_eye, :proposed_two_to_sacral] do
  from = a.aperture[office][key]
  across = b.aperture[office][key]
  true = abs(from.parameter - across.parameter) < tolerance
  true = norm(sub(from.point, CardRelationings.native_point(across.point, "B"))) < tolerance
  true = from.inside == across.inside
end

[u_a, v_a, n_a] = Enum.at(a.registered_planes, 0).basis
[u_c, v_c, n_c] = Enum.at(a.registered_planes, 1).basis
true = u_a == u_c
angle = :math.atan2(dot(cross(v_a, v_c), u_a), dot(v_a, v_c)) * 180 / :math.pi()
true = abs(angle - 149.133190549) < 1.0e-8

[stage_path] = System.argv()
stage_replay = stage_path |> File.read!() |> Jason.decode!()
true = stage_replay["build"] == build
true = stage_replay["exact_rows_after_staging"]
false = stage_replay["isolated_local_writer"]["finite_hailing_used_to_acquire"]

six_staging =
  for owner <- ~w(a b) do
    [native_a, native_b] = stage_replay["native_staging"][owner]
    true = native_a["chart"] == "A" and native_b["chart"] == "B"
    true = native_a["path"]["receipt"] == native_b["path"]["receipt"]
    true = native_a["path"]["term"] == native_b["path"]["term"]
    true = native_a["receiving_here"]["grounding"] != native_a["supplying_here"]["grounding"]

    for stage <- [native_a, native_b] do
      chart = stage["chart"]
      comparison = charts[chart]
      center = stage["center"]["point"]
      corners = stage["center"]["corners"]
      frame = topology.(corners)
      signed_start = dot(sub(comparison.registered_two, center), frame.n)
      signed_end = dot(sub(comparison.sacral, center), frame.n)
      cut = get_in(stage, ["six", "cut"])
      true = cut["hit"]["inside"]
      [rail_start, rail_end] = cut["directed_rail"]
      rechecked = ProjectioningManifold.incidence(corners, rail_start, sub(rail_end, rail_start))
      true = abs(rechecked.parameter - cut["hit"]["parameter"]) < tolerance
      true = norm(sub(rechecked.point, cut["hit"]["point"])) < tolerance

      bar_start = stage["bar"]["from"]
      center_check = ProjectioningManifold.incidence(corners, bar_start, sub(center, bar_start))
      true = abs(center_check.parameter - 1.0) < tolerance
      true = norm(sub(center_check.point, center)) < tolerance

      proposed_hit =
        ProjectioningManifold.incidence(corners, comparison.registered_two, comparison.direction)

      upward = Enum.at(hd(comparison.registered_planes).basis, 2)
      proposed_up = add(comparison.direction, upward)

      one_up_comparison =
        ProjectioningManifold.incidence(corners, comparison.registered_two, proposed_up)

      %{
        chart: chart,
        registered_static_two_to_sacral_signed_plane_endpoints: [signed_start, signed_end],
        registered_static_two_to_sacral_screen_intersection: proposed_hit,
        comparison_one_up_at_toward_endpoint: one_up_comparison,
        actual_staging_bar_from: bar_start,
        actual_center: center,
        center_hit: center_check,
        finite_receiving_frame: Map.put(frame, :vertices, corners),
        local_six: %{
          segment: cut["segment"],
          inside: rechecked.inside,
          parameter: rechecked.parameter,
          uv: rechecked.uv,
          point: rechecked.point,
          signed: rechecked.signed,
          radial_clearance: cut["radial_clearance"],
          in_plane_center_distance: norm(sub(rechecked.point, center))
        },
        read_turn: stage["turn"],
        elected_acquisition: stage["acquisition"]
      }
    end
  end

station_refs = ClaspedSections.references()
station_24 = station_refs["Station 24"]
native_pan = ClaspedSections.seat_pan(station_24, "A")

result = %{
  build: build,
  scope: "Exact native read and bounded finite comparisons at the registered rest pose",
  sources: %{
    standing: "ReciprocalRegistration.source/0#/planes",
    direction: "CardMotor.originating_bar/3 and EmbodiedRegarding.read/4",
    aperture_control: "NinthPerch.read/0#/aperture",
    incidence: "ProjectioningManifold.incidence/3",
    working_bar: "Computatorium.reference/0"
  },
  charts: charts,
  ground_to_constitutional: %{
    signed_angle_degrees: angle,
    displacement: sub(constitutional["center"], grounded["center"]),
    normals_dot: dot(n_a, n_c)
  },
  aperture_depth: norm(sub(hd(far), hd(near))),
  perpendicular_side_faces: length(sides),
  current_computatorium_addresses: Computatorium.addresses(),
  station_24: %{
    point: station_24,
    signed_native_pan: native_pan["nativeStation24"],
    station_27_in_same_register: station_refs["Station 27"]
  },
  authenticated_exact_stage_replay: %{
    scope:
      "Two independently authenticated synthetic owners on the existing served private route",
    separate_owners_and_pathways: true,
    exact_saved_rows: true,
    chart_stages_by_owner: six_staging,
    browser:
      Enum.map(stage_replay["browser"]["results"], fn r ->
        Map.take(r, ~w(viewport exact_reload sequence))
        |> Map.put("chart_stages", length(r["chart_stages"]))
      end),
    controls: stage_replay["controls"],
    paired_local_lock: stage_replay["paired_local_lock"],
    separate_local_writer_turns:
      Enum.map(~w(zero one two), &get_in(stage_replay, ["isolated_local_writer", &1, "turn"]))
  }
}

IO.puts(Jason.encode!(result, pretty: true))
