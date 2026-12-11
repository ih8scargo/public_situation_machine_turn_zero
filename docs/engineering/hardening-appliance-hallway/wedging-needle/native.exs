alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold,
  ReciprocalRegistration,
  SeatEqualization,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")

as_path = fn path ->
  signed = Enum.map(path, b)
  inverse_error = path |> Enum.zip_with(signed, &norm(sub(&1, a.(&2)))) |> Enum.max()
  %{a: path, b: signed, inverse_error: inverse_error}
end

data = CardThreshold.source()
reliable = ProjectioningManifold.reliable()
ground = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))

tilted =
  Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

seam = reliable["seam"]
axis = seam |> List.last() |> sub(hd(seam)) |> unit()

bend = fn corners, origin, angle ->
  Enum.map(corners, &add(origin, RoomRibbon.rotate(sub(&1, origin), axis, angle)))
end

monitor = reliable["monitor"]["corners"]
here = reliable["here"]["corners"]
projection = bend.(monitor, hd(seam), :math.pi() / 2)
back = bend.(projection, hd(seam), -:math.pi() / 2)
residual = fn left, right -> left |> Enum.zip_with(right, &norm(sub(&1, &2))) |> Enum.max() end
hinge_discrepancy = TraversalingPurchase.seam()
waist = FurnishingSurface.geometry(0)
waist_down = FurnishingSurface.geometry(1).pivot_lower
true = residual.(here, projection) < 1.0e-12
true = residual.(monitor, back) < 1.0e-12
2 = Enum.count(waist_down, fn [_, y, _] -> y < 0 end)

pocket = hd(data["pockets"])
address_half = data["address"]["addressHalf"]
center = CardThreshold.pocket_reference(pocket, [0, 0], "A")["point"]
finite_xt = CardThreshold.pocket_reference(pocket, [-address_half, -address_half], "A")["point"]
[u, v, _] = pocket["basis"]
full_xt = center |> sub(u) |> sub(v)
perch = NinthPerch.read()
state = CardMotor.initial()
turn = TraversalingPurchase.current(TraversalingPurchase.course(state))
nil = turn

{:error, fresh_guard} =
  TraversalingPurchase.appoint_needle_from(state, %{"preceding" => 0, "holding" => "comparison"})

synthetic =
  state
  |> Map.put("pocket", pocket)
  |> Map.put("pocket_reference", %{"address" => [0, 0]})
  |> Map.put("traversaling_purchase", %{
    "ship" => "comparison",
    "turns" => [%{"index" => 1, "aperture" => pocket["key"]}]
  })

{:ok, prepared} =
  TraversalingPurchase.appoint_needle_from(synthetic, %{
    "preceding" => 1,
    "holding" => "comparison"
  })

{:error, _} =
  TraversalingPurchase.appoint_needle_from(synthetic, %{
    "preceding" => 0,
    "holding" => "comparison"
  })

{:error, _} =
  TraversalingPurchase.appoint_needle_from(synthetic, %{"preceding" => 1, "holding" => "other"})

medium = TraversalingPurchase.medium()
valve = ClaspedSections.valve()
shaft = medium["needle"]
[root, _] = Computatorium.native_world()["fixed"]["post"]
[_, oy, _] = valve.route.origin
site = valve.flap.site
stop = valve.references["Station 24"]
pan = SeatEqualization.read(state)["airCourse"]["seatPan"]
[[lo_x, lo_y, lo_z], [hi_x, hi_y, hi_z]] = pan
[x, _, z] = valve.route.origin
true = x > lo_x and x < hi_x and z > lo_z and z < hi_z
top = [x, hi_y, z]
panned = [stop, top]
root_trial = [x, 0, z]
shaft_tip = List.last(shaft)
refusal = ClaspedSections.seat_pan(site, "A")["nativeStation24"]
false = refusal["occupiedPassageAvailable"]

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]["origin"]
light = body["light"]["origin"]
slate = hd(data["slate"]["native"]) |> Enum.take(4)

monitor_incidence = fn origin, target ->
  dir = sub(target, origin)
  forward = ProjectioningManifold.incidence(monitor, origin, dir)
  reverse = ProjectioningManifold.incidence(monitor, target, scale(dir, -1))

  with_b =
    ProjectioningManifold.incidence(Enum.map(monitor, b), b.(origin), sub(b.(target), b.(origin)))

  true = abs(forward.parameter - with_b.parameter) < 1.0e-10
  true = abs(forward.parameter + reverse.parameter - 1) < 1.0e-10
  true = forward.inside == with_b.inside and forward.inside == reverse.inside

  %{
    monitor: forward,
    monitor_reverse: reverse,
    monitorB: with_b,
    slate: ProjectioningManifold.incidence(slate, origin, dir),
    closed_ninth: ProjectioningManifold.incidence(perch.readable.corners, origin, dir)
  }
end

particular = TraversalingPurchase.correspondence(pocket, [0, 0], state)["particular"]
true = particular["common"] == center

angle = fn first, second ->
  :math.atan2(norm(cross(first, second)), dot(first, second)) * 180 / :math.pi()
end

common = fn target ->
  %{
    toward: target,
    towardB: b.(target),
    angle: angle.(sub(target, eye), sub(target, light)),
    regarding: monitor_incidence.(eye, target),
    light: monitor_incidence.(light, target)
  }
end

result = %{
  squares: %{
    ground: as_path.(ground["boundary"]),
    tilted_here: as_path.(tilted["boundary"]),
    monitor: as_path.(monitor),
    here: as_path.(here),
    seam: as_path.(seam),
    monitor_to_here: %{
      axis: axis,
      degrees: 90,
      residual: residual.(here, projection),
      inverse: residual.(monitor, back)
    },
    waist_lower_comparison: as_path.(waist_down),
    waist_seam: as_path.(waist.seam),
    waist_to_reliable_y: hd(seam) |> Enum.at(1) |> Kernel.-(hd(waist.seam) |> Enum.at(1)),
    actual_lip_discrepancy: hinge_discrepancy["discrepancy"],
    actual_pinning: hinge_discrepancy["actualPinning"]
  },
  localities: %{
    closed_ninth: as_path.([perch.origin]),
    center_of_pocketing: as_path.([center]),
    native_footprint: as_path.(pocket["footprint"]),
    native_corner: as_path.([finite_xt]),
    native_corner_address: [-address_half, -address_half],
    full_two_xt: as_path.([full_xt]),
    full_two_distance: norm(sub(full_xt, center)),
    physical_pocket_corner_distance: norm(sub(finite_xt, center))
  },
  needle: %{
    ground_root: as_path.([root]),
    shaft: as_path.(shaft),
    shaft_length: norm(sub(shaft_tip, hd(shaft))),
    extrapolated_shaft_ground: as_path.([[Enum.at(shaft_tip, 0), 0, Enum.at(shaft_tip, 2)]]),
    pan: pan,
    grounded_tie: as_path.([root, root_trial, valve.route.origin]),
    route_to_stop: as_path.([valve.route.origin, stop]),
    seat_stock: as_path.(panned),
    prospective: as_path.([top, site, valve.route.toward]),
    addresses: valve.route.addresses,
    station_24: refusal,
    native_margin: valve.native_margin,
    comparative_pan_length: hi_y - lo_y,
    onward_y: oy,
    directed_election: as_path.([shaft_tip, center]),
    fresh_refusal: fresh_guard,
    synthetic_registration:
      Map.take(prepared, ~w(operation turn aperture address reference reciprocal)),
    actual_turn: turn,
    physical_transmission: SeatEqualization.read(state)["physicalTransmission"]
  },
  optics: %{
    eye: as_path.([eye]),
    main_light: as_path.([light]),
    pocket: common.(center),
    full_two_corner: common.(full_xt),
    regarding_to_perch: monitor_incidence.(eye, perch.origin),
    native_correspondence:
      Map.take(
        particular,
        ~w(source appointment common reciprocal regarding pointing projectioning pretendProjectioning needleFollows retainedFrom)
      )
  }
}

IO.puts(Jason.encode!(result, pretty: true))
