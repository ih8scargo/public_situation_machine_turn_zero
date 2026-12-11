alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold,
  ReciprocalRegistration,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.ComingAboardMachine

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
direction_b = &sub(b.(&1), b.([0, 0, 0]))
degrees = fn u, v -> :math.atan2(norm(cross(u, v)), dot(u, v)) * 180 / :math.pi() end

census = CageCensus.summary()
cells = CageCensus.inventory()
faces = Enum.flat_map(cells, & &1["faces"])
by_id = Map.new(faces, &{&1["id"], &1})
pairs = Enum.filter(faces, & &1["opposite"])

face_residual = fn face ->
  inverse = &a.(b.(&1))
  Enum.map(face["corners"], &norm(sub(&1, inverse.(&1)))) |> Enum.max()
end

pair_error = fn face ->
  other = Map.fetch!(by_id, face["opposite"])
  true = other["opposite"] == face["id"]
  true = other["interface"] == face["interface"]
  expected = Enum.zip_with(face["basis"], [1, -1, -1], &scale/2)

  expected
  |> Enum.zip_with(other["basis"], &norm(sub(&1, &2)))
  |> Enum.max()
end

512 = census["addresses"]
3072 = census["localFaces"]
1344 = census["interiorInterfaces"]
384 = census["boundaryFaces"]
true = Enum.all?(faces, &(is_nil(&1["office"]) and is_nil(&1["seam"]) and is_nil(&1["stitch"])))

rail = Computatorium.vertical_rail()
join = Computatorium.ninth_join()
perch = NinthPerch.read()
roof = List.last(rail.stations).point
eight = Enum.at(rail.stations, 8).point
ground = hd(rail.stations).point
historical_join = sub(join.perch, roof)
mounted_gap = sub(perch.origin, roof)
sequence = Enum.take(rail.stations, 9)
rail_record = fn list -> Enum.map(list, &%{id: &1.id, point: &1.point, pointB: b.(&1.point)}) end

source = CardThreshold.source()
parts = source["seam"]["halfSections"]

length_of = fn points ->
  points |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [x, y] -> norm(sub(y, x)) end)
end

path = Enum.flat_map(parts, & &1["path"])

quarter = %{
  total_sample_length: source["seam"]["totalSampleLength"],
  remainder: source["seam"]["totalSampleLength"] - length_of.(path),
  tenth_corner: source["seam"]["tenthCorner"],
  first: hd(path),
  last: List.last(path),
  developed: length_of.(path),
  chord: norm(sub(List.last(path), hd(path))),
  first_tangent: unit(sub(Enum.at(path, 1), hd(path))),
  last_tangent: unit(sub(List.last(path), Enum.at(path, -2))),
  sections:
    Enum.map(
      parts,
      &%{developed: length_of.(&1["path"]), from: hd(&1["path"]), to: List.last(&1["path"])}
    ),
  forms_match:
    Enum.chunk_every(parts, 2, 1, :discard)
    |> Enum.all?(fn [first, next] -> List.last(first["path"]) == hd(next["path"]) end)
}

grounded = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))

fashioning =
  Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

file = File.read!("priv/grounding/eighteenth/configurationings.json") |> Jason.decode!()
real_pretend = file["things"]["rp-computer"]["point"]
world = Computatorium.native_world()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]["origin"]
light = body["light"]["origin"]
medium = TraversalingPurchase.medium_fitment()
monitor = ProjectioningManifold.reliable()["monitor"]

upper =
  Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "monitor-FOUR-projected-HERE"))

slate = source["slate"]
three = FurnishingSurface.geometry(0)
turn = fn [x, y, z] -> [x, -z, y] end
unturn = fn [x, y, z] -> [x, z, -y] end
g_to_monitor = &add(upper["center"], turn.(sub(&1, grounded["center"])))
monitor_to_g = &add(grounded["center"], unturn.(sub(&1, upper["center"])))

ground_map_residual =
  Enum.zip_with(grounded["boundary"], upper["boundary"], fn g, m ->
    max(norm(sub(g, monitor_to_g.(m))), norm(sub(m, g_to_monitor.(g))))
  end)
  |> Enum.max()

true = ground_map_residual < 1.0e-12

apertures = %{
  three_upper: three.upper,
  three_lower: three.lower,
  lower_monitor_four: monitor["corners"],
  upper_monitor_four: Enum.take(upper["boundary"], 4),
  slate: slate["native"] |> hd() |> Enum.take(4),
  closed_ninth: perch.readable.corners,
  open_ninth_near: hd(perch.aperture),
  open_ninth_far: List.last(perch.aperture),
  ground: Enum.take(grounded["boundary"], 4)
}

ray = fn origin, target ->
  delta = sub(target, origin)

  hits =
    Map.new(apertures, fn {key, corners} ->
      ab = ProjectioningManifold.incidence(corners, origin, delta)

      test_b =
        ProjectioningManifold.incidence(Enum.map(corners, b), b.(origin), direction_b.(delta))

      if ab do
        true = abs(ab.parameter - test_b.parameter) < 1.0e-10
        true = ab.inside == test_b.inside
        true = norm(sub(ab.point, a.(test_b.point))) < 1.0e-10
      else
        true = is_nil(test_b)
      end

      {key, %{a: ab, b: test_b}}
    end)

  %{
    origin: origin,
    target: target,
    length: norm(delta),
    direction: unit(delta),
    originB: b.(origin),
    targetB: b.(target),
    directionB: direction_b.(unit(delta)),
    incidence: hits
  }
end

at_seated_depth = fn origin, target ->
  z = List.last(medium["seat"])
  dz = List.last(sub(target, origin))

  if abs(dz) > 1.0e-10 do
    t = (z - List.last(origin)) / dz
    %{parameter: t, point: add(origin, scale(sub(target, origin), t))}
  end
end

common = fn target ->
  opposite_eye = at_seated_depth.(target, eye)
  opposite_light = at_seated_depth.(target, light)

  %{
    target: target,
    targetB: b.(target),
    eye: ray.(eye, target),
    projection: ray.(light, target),
    toward_here_eye: ray.(target, eye),
    toward_here_projection: ray.(target, light),
    included_angle: degrees.(sub(target, eye), sub(target, light)),
    seated_depth: %{
      eye: opposite_eye,
      light: opposite_light,
      transverse_separation: norm(sub(opposite_eye.point, opposite_light.point))
    }
  }
end

pocket = hd(source["pockets"])
target = CardThreshold.pocket_reference(pocket, [0, 0], "A")["point"]
[u, v, normal] = pocket["basis"]
corner = target |> sub(u) |> sub(v)
table = ClaspedSections.table("A")
[t_x, _, t_z] = table.center
table_trial = [t_x + 0.75, table.top, t_z]
true = 0.75 > table.bore and 0.75 < table.radius

result = %{
  squares: %{
    grounded: grounded,
    groundedB: Enum.map(grounded["boundary"], b),
    grounded_to_nominal_monitor: %{
      from: grounded["center"],
      toward: upper["center"],
      direction: "+90 degrees about +XT, with independent origin translation",
      transformed_boundary: Enum.map(grounded["boundary"], g_to_monitor),
      inverse_residual: ground_map_residual
    },
    monitor_wedgings_at_three: three |> Map.take([:upper, :lower, :seam]),
    adjacent_cell_examples:
      for id <- ["EIGHT/2/0/3", "EIGHT/1/3/5"] do
        CageCensus.resolve(id) |> Map.take(~w(id center frameB))
      end,
    fashioning: fashioning,
    fashioningB: Enum.map(fashioning["boundary"], b),
    historical_six: ComingAboardMachine.registration().ground,
    real_pretend: real_pretend,
    real_pretendB: b.(real_pretend),
    body: medium,
    wheel_stock: world["fixed"]["post"],
    flat_center: perch.origin,
    flat_centerB: b.(perch.origin),
    flat: perch.readable,
    flatB: perch.reciprocal.readable
  },
  manifold: %{
    census: census,
    maximum_cell_return:
      Enum.map(cells, &norm(sub(&1["center"], &1["inverseToA"]))) |> Enum.max(),
    maximum_face_return: Enum.map(faces, face_residual) |> Enum.max(),
    maximum_pair_basis_error: Enum.map(pairs, pair_error) |> Enum.max(),
    sample: CageCensus.resolve("EIGHT/7/7/0") |> Map.take(~w(id indices center frameB inverseToA))
  },
  courses: %{
    zeroeth: rail.zeroeth,
    zero_through_eight: rail_record.(sequence),
    eight_through_zero: rail_record.(Enum.reverse(sequence)),
    eight_point: eight,
    roof: roof,
    ground_distance: norm(sub(eight, ground)),
    roof_distance: norm(sub(roof, ground)),
    historical: join,
    historical_heading_change: degrees.(rail.direction, historical_join),
    historical_reciprocal_elevation: degrees.([0, 0, -1], sub(join.perch, join.opening)),
    mounted_chord: mounted_gap,
    mounted_chord_length: norm(mounted_gap),
    mounted_heading_change: degrees.(rail.direction, mounted_gap),
    mounted_do_not_identify: %{
      historical_to_real: sub(perch.origin, join.perch),
      eye_passage: perch.optics.eye
    },
    independent_quarter: quarter
  },
  projectioning: %{
    reference_separation_eye_light: norm(sub(light, eye)),
    seated_table_comparator: common.(table_trial),
    rooming_pocketing_reference: %{source: pocket["key"], address: [0, 0], rays: common.(target)},
    seat_z: List.last(medium["seat"]),
    lower_left: %{
      point: corner,
      b: b.(corner),
      center: target,
      local_ordinates: [-1, -1, 0],
      length: norm(sub(corner, target)),
      eye_to_corner: ray.(eye, corner),
      eye_to_ninth_center: ray.(eye, perch.origin),
      corner_to_ninth_center: ray.(corner, perch.origin),
      native_normal_extension: ray.(corner, add(corner, normal)),
      from_ground_projection: ray.(List.replace_at(corner, 1, 0), corner)
    }
  }
}

IO.puts(Jason.encode!(result, pretty: true))
