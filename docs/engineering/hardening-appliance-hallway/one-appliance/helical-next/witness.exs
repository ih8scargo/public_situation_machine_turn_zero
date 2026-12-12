alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestOnOn,
  AtRestScene,
  AtRestSuccessor,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  InscriptionResolution,
  NinthPerch,
  ProjectioningManifold,
  ReciprocalRegistration,
  ResponsiveApproach,
  TheatreStanding,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailBody, ThreeFourStudy}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, dot: 2, cross: 2, norm: 1, unit: 1]

{current, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"4d1c591cc39bedbd4766af5552883ed8771bec23" = build = String.trim(current)
tolerance = 1.0e-10
near = fn a, b -> norm(sub(a, b)) < tolerance end
b = &CardRelationings.point(&1, "B")
inverse = &CardRelationings.native_point(&1, "B")
vector_b = &sub(b.(&1), b.([0, 0, 0]))
pair = fn p -> %{a: p, b: b.(p), inverse_residual: norm(sub(p, inverse.(b.(p))))} end

reliable = ProjectioningManifold.reliable()
seam = reliable["guide"]["origin"]
here = reliable["here"]
monitor = reliable["monitor"]
ground = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))
ground_basis = [ground["u"], ground["v"], ground["normal"]]
ground_edge = Enum.take(ground["boundary"], 2)
seam_drop = sub(ground["center"], here["center"])

true =
  Enum.zip(reliable["seam"], ground_edge)
  |> Enum.all?(fn {a, z} -> near.(add(a, seam_drop), z) end)

true = dot(ground["normal"], List.last(monitor["basis"])) == 0

historical = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
operating = Jason.decode!(File.read!(historical))
seat = operating["datum"]["seat"]
foot = operating["datum"]["axleFoot"]
up = sub(seat, foot)
up_over = add(up, [0, 0, 1])
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]["origin"]
light = body["light"]["origin"]
monitor_normal = List.last(monitor["basis"])
sacral = body["sacral"]
wheel_root = add(sacral, scale(monitor_normal, dot(sub(seam, sacral), monitor_normal)))

wheel =
  for i <- 0..64 do
    angle = i * 2 * :math.pi() / 64
    Map.put(pair.(add(wheel_root, [2 * :math.cos(angle), 2 * :math.sin(angle), 0])), :station, i)
  end

true = near.(hd(wheel).a, List.last(wheel).a)

arc = SnailBody.reference_arc()
placed = operating["assembly"]["coil"]
w = &Enum.at(placed, &1)
n = &Enum.at(arc.samples, &1)
forward = sub(w.(0), w.(96))
true = near.(forward, [0, 1, 0]) && near.(sub(n.(0).point, n.(96).point), forward)
radius_scale = abs((hd(w.(0)) - hd(foot)) / hd(n.(0).point))
place = fn [x, y, z] -> add(foot, [radius_scale * x, y + 0.55, radius_scale * z]) end

max_fit =
  Enum.zip(arc.samples, placed)
  |> Enum.map(fn {a, w} -> norm(sub(place.(a.point), w)) end)
  |> Enum.max()

true = max_fit < tolerance

stations =
  for index <- 0..16 do
    ordinal = rem(index, 8)
    level = div(index, 8)
    sample = 96 - 12 * ordinal
    point = add(w.(sample), scale(forward, level))
    station = n.(sample)
    [tx, ty, tz] = station.tangent
    tangent = unit(scale([radius_scale * tx, ty, radius_scale * tz], -1))
    radial = station.radial
    binormal = cross(radial, tangent)
    basis = [radial, tangent, binormal]
    true = dot(cross(radial, tangent), binormal) > 1 - tolerance
    true = near.(point, inverse.(b.(point)))

    %{
      index: index,
      ordinal: ordinal,
      level: level,
      source_sample: sample,
      phase_degrees_about_positive_y: index * 45,
      point: pair.(point),
      developed_source_address: station.address,
      basis_a: basis,
      basis_b: Enum.map(basis, vector_b),
      fixed_eye: pair.(eye),
      regard_ray: unit(sub(point, eye)),
      in_native_layer: index <= 8
    }
  end

rotate_eighth = fn point ->
  add(add(foot, RoomRibbon.rotate(sub(point, foot), up, :math.pi() / 4)), [0, 0.125, 0])
end

for i <- 0..15 do
  true = near.(rotate_eighth.(Enum.at(stations, i).point.a), Enum.at(stations, i + 1).point.a)
end

for i <- 0..8 do
  a = Enum.at(stations, i).point
  z = Enum.at(stations, i + 8).point
  true = near.(add(a.a, forward), z.a)
  true = near.(a.b, sub(z.b, vector_b.(forward)))
end

[p1, p2] = InauguralComingAboard.pockets("ROOMING/01")
[] = InauguralComingAboard.pockets("ROOMING/02")
approach = ResponsiveApproach.initial()
{:ok, first} = InauguralComingAboard.prospect("ROOMING/01", p1["key"], [0, 0], approach)
{:ok, second} = InauguralComingAboard.prospect("ROOMING/01", p2["key"], [0, 0], approach)
{:error, outside} = InauguralComingAboard.prospect("ROOMING/01", p2["key"], [8, 8], approach)
{:error, wrong_room} = InauguralComingAboard.prospect("ROOMING/02", p2["key"], [0, 0], approach)
{:ok, seated, _, _} = InauguralComingAboard.seat(CardMotor.initial())
{:ok, within, _, _} = InauguralComingAboard.within(seated, 1)
{:ok, roomed, _, _} = InauguralComingAboard.elect_rooming(within, %{"door" => "ROOMING/01"})
{:ok, confirmed, _, _} = InauguralComingAboard.confirm(roomed, first)
{:error, stale} = InauguralComingAboard.confirm(confirmed, second)

{:error, wrong_source} =
  InauguralComingAboard.confirm(roomed, %{second | "doorSource" => "wrong-source"})

{:ok, alternative, _, _} = InauguralComingAboard.confirm(roomed, second)
nil = TheatreStanding.current_turn(alternative)

pocket_read = fn p, prospect ->
  hit = ProjectioningManifold.incidence(p["footprint"], eye, p["signedRay"])
  reverse = ProjectioningManifold.incidence(p["footprint"], eye, scale(p["signedRay"], -1))

  %{
    id: p["key"],
    room: p["room"],
    road: p["road"],
    point: pair.(p["center"]),
    basis_a: p["basis"],
    basis_b: Enum.map(p["basis"], vector_b),
    corners: Enum.map(p["footprint"], pair),
    bearing: prospect["bearing"],
    optical: prospect["optical"],
    finite_eye: hit,
    reverse: reverse,
    source_sample: p["sourceSample"],
    material_receipt: nil
  }
end

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "fixture"})

{:ok, draft} =
  CardMotor.command(cards, :ft, "ordinary_text", %{
    "holding" => "fixture",
    "text" => "Prepared letter comparison",
    "turn" => "0"
  })

road = FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(draft))
chart = AnchoredProjectioning.lettering_chart(road["path"], 0)
transport = InscriptionResolution.transport(road["path"], road["developed"], 2, chart)

[cage11, cage16] =
  for id <- ["inscription-letter-11", "inscription-letter-16"],
      do: InscriptionResolution.curved_cage(id)

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
bar_record = AtRestOnOn.instrument(sources).bar
[left, right] = bar_record.endpoints
bar = [left, bar_record.center, right]
axis = unit(sub(List.last(bar), hd(bar)))
bar_zero = Enum.at(bar, 1)

letter_records =
  for cage <- [cage11, cage16] do
    line = Enum.find(transport, &(&1["id"] == cage["id"]))
    points = for key <- ["from", "toward"], do: cage["native"][key]["origin"]

    samples =
      for sample <- line["samples"],
          do: Map.put(sample, "projectedAB", pair.(sample["projected"]))

    first_point = hd(samples)["projected"]
    last_point = List.last(samples)["projected"]

    %{
      id: cage["id"],
      glyph: cage["letter"],
      interval: cage["interval"],
      native_ends: Enum.map(points, pair),
      native_glyph: pair.(cage["native"]["glyph"]["point"]),
      prepared_road: samples,
      signed_projected_extent_a: sub(last_point, first_point),
      signed_projected_extent_b: vector_b.(sub(last_point, first_point)),
      detached_bar_parameters: Enum.map([first_point, last_point], &dot(sub(&1, bar_zero), axis))
    }
  end

study = ThreeFourStudy.model(0, false, true, 360)
successor = AtRestSuccessor.read(confirmed, "fixture")

IO.puts(
  Jason.encode!(%{
    executable: build,
    geometry: scene.geometry_revision,
    squares: %{
      seam: Enum.map(reliable["seam"], pair),
      seam_zero: pair.(seam),
      here_center: pair.(here["center"]),
      monitor_center: pair.(monitor["center"]),
      ground_center: pair.(ground["center"]),
      ground_edge: Enum.map(ground_edge, pair),
      ground_basis_a: ground_basis,
      ground_basis_b: Enum.map(ground_basis, vector_b),
      monitor_basis_a: monitor["basis"],
      monitor_basis_b: Enum.map(monitor["basis"], vector_b),
      ground_to_raised_here: scale(seam_drop, -1),
      ground_axle: pair.(foot),
      seat: pair.(seat),
      eye: pair.(eye),
      light: pair.(light),
      up_over: %{delta_a: up_over, delta_b: vector_b.(up_over), target: pair.(add(seat, up_over))},
      r01_roundabout: %{origin: pair.(wheel_root), radius: 2, samples: wheel},
      chest: pair.([3, 1.43, -2.96]),
      ninth: pair.(NinthPerch.origin()),
      volume_six: VolumetricStanding.registration()["landinging"],
      gauge_center: pair.(AtRestTableGauge.table().finished_table)
    },
    helix: %{
      axis_origin: pair.(foot),
      same_ordinal_delta_a: forward,
      same_ordinal_delta_b: vector_b.(forward),
      stations_per_winding: 8,
      samples_per_winding: 96,
      phase_step: 12,
      eighth: %{
        a_degrees: 45,
        a_lift: [0, 0.125, 0],
        b_axis: vector_b.(up),
        b_lift: vector_b.([0, 0.125, 0])
      },
      axis_a: up,
      axis_b: vector_b.(up),
      station_zero: pair.(w.(96)),
      source: historical,
      native_length: arc.length,
      radius_scale: radius_scale,
      max_fit_residual: max_fit,
      historical_steering_eye_lift: forward,
      fixed_eye_delta: [0, 0, 0],
      stations: stations
    },
    pockets: %{
      first: pocket_read.(p1, first),
      second: pocket_read.(p2, second),
      delta_a: sub(p2["center"], p1["center"]),
      delta_b: vector_b.(sub(p2["center"], p1["center"])),
      second_as_inaugural_alternative: alternative["pocket"]["key"],
      after_first_refusal: stale,
      wrong_source: wrong_source,
      exterior: outside,
      wrong_room: wrong_room
    },
    three_four:
      Map.take(study, [:offset, :references, :circuit, :actual_next_footing, :physical_join]),
    closing: ClosingFraming.offices(),
    successor:
      Map.take(successor, [
        :local_out,
        :local_up,
        :opening,
        :inherited_room,
        :acquired,
        :receipt_present
      ]),
    lettering: %{
      records: letter_records,
      bar: Enum.map(bar, pair),
      native_road: road["identity"],
      projection: %{
        source: "AnchoredProjectioning.lettering_chart/2",
        fraction: 0,
        weight: chart["weight"],
        ordinary_default_weight: road["projection"]["weight"]
      },
      physical_twist: InscriptionResolution.model()["twist"]
    }
  })
)
