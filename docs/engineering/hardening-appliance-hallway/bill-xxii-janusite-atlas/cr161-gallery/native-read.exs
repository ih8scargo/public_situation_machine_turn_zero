# Pure native read. No application, database, browser events or Motor writes.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  CollarRegistration,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  SeatEqualization,
  TheatreStanding,
  TransverseCircuit,
  AtRestRestep
}

alias PublicSituationMachineTurnZero.Workshop.WedgingGeometry

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
source = String.trim(ref)
true = source == "b79ea5d75c6b1a4fa8923899bbe1a1ab554d8e77"
b_point = &CardRelationings.point(&1, "B")
b_vector = fn [x, y, z] -> [x, z, -y] end
b_inverse = &CardRelationings.native_point(&1, "B")
rotate = fn [x, y, z] -> [-x, y, -z] end
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
seat = body["seat"]
eye = body["eye"]["origin"]
pose = fn p -> add(seat, rotate.(sub(p, seat))) end
angle = fn [x, _, z] -> :math.atan2(x, z) * 180 / :math.pi() end

stock =
  File.read!("docs/architecture/inspectioning/machine-atlas/source-world.json")
  |> Jason.decode!()
  |> Map.fetch!("stock")

midpoint = fn [a, b] -> scale(add(a, b), 0.5) end
screen = midpoint.(stock["cb:monitor"]["bounds"])
perch = NinthPerch.read()
[near, far] = perch.aperture
hip = [body["hips"]["left"], body["sacral"], body["hips"]["right"]]
[l, s, r] = hip
u = unit(sub(s, l))
n = unit(cross(sub(s, l), sub(r, l)))
axes = [u, cross(n, u), n]
axial = Enum.map(axes, rotate)
source_zero = [3, 0, -2]

points = %{
  "zero" => source_zero,
  "seat" => seat,
  "l" => l,
  "s" => s,
  "r" => r,
  "eye" => eye,
  "light" => body["light"]["origin"],
  "screen" => screen,
  "ninth" => perch.origin,
  "fixed_camera" => body["camera"]
}

same = fn a, b -> norm(sub(a, b)) < 1.0e-10 end

signed = fn a, b ->
  %{
    a: [a, b],
    b: Enum.map([a, b], b_point),
    extent: norm(sub(b, a)),
    delta_a: sub(b, a),
    delta_b: b_vector.(sub(b, a)),
    return_a: [b, a],
    return_b: Enum.map([b, a], b_point)
  }
end

door_rows = ResponsiveApproach.source()["doors"]
pairs = Enum.with_index(door_rows)

rows =
  for {door, index} <- pairs do
    b = door["bearing"]
    first = door["first"]
    threshold = door["threshold"]
    true = same.(first, add(eye, scale(b, 1.5))) and same.(threshold, add(eye, scale(b, 3)))
    reflected = rotate.(b)
    ranked = Enum.sort_by(pairs, fn {candidate, _} -> -dot(reflected, candidate["bearing"]) end)
    {nearest, j} = hd(ranked)
    {plus_four, _} = Enum.at(pairs, rem(index + 4, 8))

    angular_gap = fn candidate ->
      :math.atan2(
        norm(cross(reflected, candidate["bearing"])),
        dot(reflected, candidate["bearing"])
      ) * 180 / :math.pi()
    end

    cut = fn candidate ->
      hit = ProjectioningManifold.incidence(candidate["points"], eye, reflected)

      if hit do
        [u, v] = hit.uv
        margin = min(min(u, 1 - u) * candidate["width"], min(v, 1 - v) * candidate["height"])

        %{
          native: hit,
          A_point: hit.point,
          B_point: b_point.(hit.point),
          signed_edge_margin: margin,
          in_three_extent_interval: hit.parameter >= 0 and hit.parameter <= 3
        }
      end
    end

    %{
      index: index,
      id: door["id"],
      source: door["source"],
      angle_a: angle.(b),
      bearing_a: b,
      bearing_b: b_vector.(b),
      first: signed.(eye, first),
      threshold: signed.(first, threshold),
      full: signed.(eye, threshold),
      perimeter_a: door["points"],
      perimeter_b: Enum.map(door["points"], b_point),
      width: door["width"],
      height: door["height"],
      surveyed_installed: door["installed"],
      floor_a: ResponsiveApproach.rooming(door["id"])["floor"],
      table_a: ResponsiveApproach.rooming(door["id"])["table"],
      pocket_addresses: Enum.map(InauguralComingAboard.pockets(door["id"]), & &1["key"]),
      opposed_bearing_a: reflected,
      opposed_bearing_b: b_vector.(reflected),
      opposed_first_a: pose.(first),
      opposed_threshold_a: pose.(threshold),
      nearest: %{
        id: nearest["id"],
        index: j,
        gap_degrees: angular_gap.(nearest),
        cut: cut.(nearest)
      },
      plus_four: %{
        id: plus_four["id"],
        gap_degrees: angular_gap.(plus_four),
        cut: cut.(plus_four)
      }
    }
  end

true = Enum.all?(rows, &(&1.nearest.gap_degrees > 0.001))
octagon = WedgingGeometry.outline() |> Enum.map(&Tuple.to_list/1)

reliable = ProjectioningManifold.reliable()
fresh = CardMotor.initial()
proposed = FurnishingSurface.ordinary_proposal(fresh)
native_a = CollarRegistration.prospective(proposed, ConstitutionalAlignment.read(fresh, "A"), "A")
native_b = CollarRegistration.prospective(proposed, ConstitutionalAlignment.read(fresh, "B"), "B")
[q, p] = native_a["xtTowardYt"]
[p_b, q_b] = native_b["ytToXt"]
true = same.(p, b_inverse.(p_b)) and same.(q, b_inverse.(q_b))
[^p, ^q] = native_a["ytToXt"]
[terminal, yt] = native_a["ytTowardYt"]
outward = add(p, sub(yt, terminal))
source_cross = CivicInstrument.source()["cross"]
crossing = source_cross["point"]
civic = source_cross["paths"] |> hd() |> Enum.take(4)
historical = CardThreshold.source()["here"]["center"]
diagonal_b = [[0, 6, 0], [6, 0, 0]]
nozzle = Enum.find(TransverseCircuit.ordinary("A", "forward").legs, &(&1.id == "nozzle"))
flat_table = ResponsiveApproach.source()["table"]
room_table = ResponsiveApproach.rooming("ROOMING/01")["table"]
footing = ProjectioningManifold.projected_footing(reliable["here"])["reliable"]

inside_box = fn point, [low, high] ->
  Enum.zip([point, low, high]) |> Enum.all?(fn {x, a, b} -> x >= a and x <= b end)
end

[table_min, table_max] = table_box = stock["cb:table"]["bounds"]

closest_in_table_bounds =
  Enum.zip([crossing, table_min, table_max])
  |> Enum.map(fn {value, low, high} -> max(low, min(value, high)) end)

true = norm(sub(crossing, closest_in_table_bounds)) > 1.50

one_half =
  for {office, start, finish} <- [
        {"Civic TWO → finished Table", crossing, flat_table["point"]},
        {"Civic TWO → ROOMING/01 prepared pivot", crossing, room_table},
        {"Constitutional HERE → finished Table", historical, flat_table["point"]}
      ] do
    step = add(start, scale(unit(sub(finish, start)), 1.5))

    %{
      office: office,
      direction: signed.(start, finish),
      one_half: signed.(start, step),
      remaining_to_pivot: norm(sub(step, finish)),
      candidate_in_fixed_table_stock: inside_box.(step, table_box),
      table_bounds_a: [table_min, table_max],
      delta_to_fixed_min_x: hd(step) - hd(table_min)
    }
  end

eye_ray = body["eye"]
light_ray = body["light"]

f = fn corners, ray ->
  a = ProjectioningManifold.incidence(corners, ray["origin"], ray["direction"])

  b =
    ProjectioningManifold.incidence(
      Enum.map(corners, b_point),
      b_point.(ray["origin"]),
      b_vector.(ray["direction"])
    )

  %{a: a, b: b}
end

ray_length_two = add(eye, scale(eye_ray["direction"], 2))

surfaces = %{
  "NINTH_near" => near,
  "NINTH_far" => far,
  "Civic_TWO" => civic,
  "Monitor_reference_FOUR" => reliable["monitor"]["corners"]
}

planes =
  Map.new(surfaces, fn {label, corners} ->
    {label,
     %{
       corners_a: corners,
       corners_b: Enum.map(corners, b_point),
       eye: f.(corners, eye_ray),
       light: f.(corners, light_ray)
     }}
  end)

true = planes["Civic_TWO"].eye.a.inside
true = same.(ray_length_two, planes["Civic_TWO"].eye.a.point)
true = !planes["NINTH_near"].eye.a.inside and !planes["NINTH_far"].eye.a.inside
state = AtRestRestep.read(fresh, nil, nil)
true = state.acquired == nil

two_frames =
  for {label, mapping} <- [{"A template", &Function.identity/1}, {"B opposed template", pose}],
      into: %{} do
    selected = Map.new(points, fn {k, point} -> {k, mapping.(point)} end)
    origin = mapping.(s)
    frame_axes = if label == "A template", do: axes, else: axial
    screen_dev = sub(selected["screen"], selected["seat"])

    monitor_corners =
      for x <- [1.8, 4.2], y <- [1.5, 3.3], z <- [-1.01, -0.99], do: mapping.([x, y, z])

    {label,
     %{
       source:
         "one native template per modeled local standing; pose comparison, no mounted placement",
       landmarks_a: selected,
       landmarks_b: Map.new(selected, fn {k, pt} -> {k, b_point.(pt)} end),
       body_origin_a: origin,
       axes_a: frame_axes,
       axes_b: Enum.map(frame_axes, b_vector),
       screen_offset_a: screen_dev,
       screen_offset_b: b_vector.(screen_dev),
       screen_offset_uvw: Enum.map(frame_axes, &dot(screen_dev, &1)),
       screen_stock_vertices_a: monitor_corners,
       screen_stock_vertices_b: Enum.map(monitor_corners, b_point),
       inaugural: signed.(selected["zero"], selected["seat"]),
       ninth_near_a: Enum.map(near, mapping),
       ninth_far_a: Enum.map(far, mapping),
       ninth_near_b: Enum.map(near, &b_point.(mapping.(&1))),
       eye_direction_a:
         if(label == "A template", do: eye_ray["direction"], else: rotate.(eye_ray["direction"])),
       actual_owner_local_appointment: nil
     }}
  end

true =
  same.(
    two_frames["A template"].screen_offset_uvw,
    two_frames["B opposed template"].screen_offset_uvw
  )

true = Enum.all?(Map.values(points), &same.(&1, pose.(pose.(&1))))

owner_prepared =
  for {chart, holding, pivot} <- [{"A", "CR-161 synthetic A", 9}, {"B", "CR-161 synthetic B", 12}],
      into: %{} do
    run = fn cards, operation, params ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
      next
    end

    ready =
      fresh
      |> run.("ordinary_aboard", %{})
      |> run.("ordinary_text", %{"text" => holding, "turn" => "0"})
      |> run.("ordinary_square", %{"index" => 3})

    draft = FurnishingSurface.ordinary_proposal(ready)

    preview =
      run.(ready, "ordinary_regarding", %{
        "action" => "point",
        "along" => 0,
        "pivot" => pivot,
        "address" => [0, 0],
        "occasion" => FurnishingSurface.ordinary_occasion(ready)
      })

    returning =
      run.(preview, "ordinary_regarding", %{
        "action" => "return",
        "occasion" => FurnishingSurface.ordinary_occasion(preview)
      })

    final = FurnishingSurface.ordinary_proposal(returning)
    true = TheatreStanding.current_turn(returning) == nil
    true = ready["piece"] == returning["piece"] and draft["draftDigest"] == final["draftDigest"]
    true = draft["plane"]["corners"] == final["plane"]["corners"]

    {chart,
     %{
       holding_label: holding,
       scope: "isolated prepared owner model; originating face has its ordinary own-state role",
       seated: SeatEqualization.read(ready)["taken"],
       draft_term: draft["draftDigest"],
       pivot: pivot,
       turn: 0,
       prepared_where: draft["plane"]["center"],
       stable_return: final["plane"]["center"],
       check: "term, no TURN, piece, and exact ordered corners preserved",
       eligible_live_source: nil
     }}
  end

true = owner_prepared["A"].draft_term != owner_prepared["B"].draft_term

evidence = %{
  build: source,
  state_writes: 0,
  motor_advances: 0,
  independent_owner_fixtures: owner_prepared,
  body: two_frames,
  reference: %{
    fixed_camera: body["camera"],
    pose_pivot_a: seat,
    pose_pivot_b: b_point.(seat),
    pose_axis_a: [0, 1, 0],
    pose_axis_b: [0, 0, -1],
    gallery_eye_a: eye,
    gallery_eye_b: b_point.(eye)
  },
  gallery: %{
    doors: rows,
    illustrative_outline: octagon,
    correspondence_by_ordinal: nil,
    max_a_b_a:
      Enum.flat_map(rows, & &1.perimeter_a)
      |> Enum.map(&norm(sub(&1, b_inverse.(b_point.(&1)))))
      |> Enum.max(),
    owner_to_owner_relative_translation: nil
  },
  handle: %{
    basis_a: reliable["here"]["basis"],
    basis_b: Enum.map(reliable["here"]["basis"], b_vector),
    reliable_xt_to_yt: signed.(q, p),
    reciprocal_from_p: signed.(p, q),
    appointed_issuing_yt: signed.(p, outward),
    former_native_continuation: signed.(terminal, yt),
    former_terminal_gap: signed.(p, terminal),
    p_to_table_stock_center: signed.(p, flat_table["point"]),
    historical_diagonal_b: diagonal_b,
    historical_length: norm(sub(List.last(diagonal_b), hd(diagonal_b))),
    transverse_monitor_span: reliable["seam"],
    prepared_nozzle: Map.take(nozzle, [:from, :toward, :span, :source]),
    physical_section: nil,
    one_half_trials: one_half,
    civic_to_table_lower_bound: signed.(crossing, closest_in_table_bounds),
    footing: footing
  },
  ray: %{
    wording: "opening from ray for regarding and closure of ray for regarding at 2",
    numerical_two: signed.(eye, ray_length_two),
    eye: eye_ray,
    light: light_ray,
    planes: planes,
    actual_phase_and_closure: nil
  }
}

IO.puts(Jason.encode!(evidence))
