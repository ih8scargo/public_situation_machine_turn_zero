alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestBodilySection,
  AtRestOnOn,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  HelicalNext,
  InauguralComingAboard,
  NinthPerch,
  OperativeAtRest,
  ProjectioningManifold,
  TheatreStanding,
  TraversalCourse,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.{SnailBody, Surfacing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1]

{source, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"8b7fae43f2e8dffb5a5169516180e5e1461ad6ff" = exact = String.trim(source)
epsilon = 1.0e-10

pair = fn p ->
  b = CardRelationings.point(p, "B")
  %{a: p, b: b, error: norm(sub(p, CardRelationings.native_point(b, "B")))}
end

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
civic = AtRestOnOn.instrument(sources)
reference = HelicalNext.reference()
a = HelicalNext.regarding(reference, "A")
b = HelicalNext.regarding(reference, "B")
native = SnailBody.reference_arc()
145 = length(native.samples)
6 = length(native.purchases)
17 = length(a.stations)
placed = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
operating = placed |> File.read!() |> Jason.decode!()
body = AtRestBodilySection.read()
fp = operating["datum"]["axleFoot"]

points =
  native.samples
  |> Enum.zip(operating["assembly"]["coil"])
  |> Enum.with_index()
  |> Enum.map(fn {{frame, point}, i} ->
    true = abs(frame.address - i / 144 * native.length) < epsilon

    expected =
      add(fp, [
        hd(frame.point) * (1.5 / 0.85),
        Enum.at(frame.point, 1) + 0.55,
        List.last(frame.point) * (1.5 / 0.85)
      ])

    true = norm(sub(expected, point)) < epsilon

    %{
      id: i,
      phase_degrees: i * 3.75,
      developed_address: frame.address,
      snail_local: frame.point,
      world: pair.(point)
    }
  end)

station_zero = hd(a.stations).point.a
true = norm(sub(station_zero, Enum.at(points, 96).world.a)) < epsilon
true = norm(sub(Enum.at(a.stations, 8).point.a, add(station_zero, [0, 1, 0]))) < epsilon

true =
  norm(sub(Enum.at(b.stations, 8).point.regarded, add(hd(b.stations).point.regarded, [0, 0, -1]))) <
    epsilon

true = abs(norm(sub(Enum.at(points, 96).world.a, hd(points).world.a)) - 1) < epsilon
basis = OperativeAtRest.basis(OperativeAtRest.prepare(exact), "transverse-bar", "B")
true = basis.helical == b

true =
  Enum.all?(Enum.zip(a.stations, b.stations), fn {sa, sb} ->
    sa.point.a == sb.point.a && norm(sub(sa.point.a, sb.point.inverse)) < epsilon
  end)

pockets =
  for pocket <- InauguralComingAboard.pockets("ROOMING/01") do
    ray = pocket["signedRay"]
    aperture = pocket["footprint"]
    from = reference.eye
    hit = ProjectioningManifold.incidence(aperture, from, ray)
    reverse = ProjectioningManifold.incidence(aperture, from, scale(ray, -1))
    lateral = add(from, scale(hd(pocket["basis"]), 0.16))
    exterior = ProjectioningManifold.incidence(aperture, lateral, ray)
    true = hit.inside && hit.parameter > 0
    true = reverse.parameter < 0 && !exterior.inside
    toward = pocket["center"]

    %{
      id: pocket["key"],
      source_eye: pair.(from),
      target: pair.(toward),
      finite: [0.30, 0.20],
      ahead: hit,
      reversed_from_eye: reverse,
      lateral_016: exterior,
      ray: ray
    }
  end

[] = InauguralComingAboard.pockets("ROOMING/02")
axial = VolumetricStanding.registration()["axial"]
true = axial["referenceRayThroughBore"] && !axial["reverseControl"] && !axial["exteriorControl"]
nil = axial["commonMount"]
tunnel = sources["tunneling-reference"]
probe = BoundedStageOne.registration(exact, ApplianceShell.read(scene), sources)
true = Enum.map(probe.alongside.stations, & &1.index) == [96, 108, 120]
true = Enum.all?(probe.alongside.stations, &(length(&1.wheel_contacts) == 4))
true = Enum.all?(body.feet, &is_nil(&1.contact))

nav =
  TraversalCourse.initial(%{
    standing: %{
      "opening_geometry" => %{
        "stick" => %{"cob_center" => [0, 0, 1], "direction" => [0, 0, 1]}
      }
    }
  })

169 = length(nav["samples"])

true =
  Enum.chunk_every(nav["samples"], 2, 1, :discard)
  |> Enum.all?(fn [p, z] -> p["distance"] < z["distance"] end)

named = Surfacing.registrations()
valve = ClaspedSections.valve()
cross = civic.crossing.corners
ray = ProjectioningManifold.incidence(cross, reference.eye, [0, 0, 1])
opposed = ProjectioningManifold.incidence(cross, reference.eye, [0, 0, -1])
true = ray.inside && ray.parameter > 0 && opposed.parameter < 0
register = Jason.decode!(File.read!("docs/architecture/constitutional-invariants/register.json"))
145 = length(register["records"])
head = List.first(register["records"])["id"]
tail = List.last(register["records"])["id"]

IO.puts(
  Jason.encode!(%{
    build: exact,
    geometry: scene.geometry_revision,
    identity_count: %{count: 145, first: head, last: tail, revision: register["currentRevision"]},
    stations: %{
      native: points,
      source: placed,
      first_winding: [0, 96],
      whole_source: [0, 144],
      positive_step_degrees: 3.75,
      native_arc_length: native.length,
      six_purchase_addresses: Enum.map(native.purchases, & &1.address),
      replay_from_eye: %{a: a, b: b},
      bounded_contacts: probe.alongside
    },
    tunnel_locality: %{
      id: tunnel.id,
      source: tunnel.source,
      standing: tunnel.standing,
      path_lengths: Enum.map(tunnel.shapes, &length(&1.points)),
      ordered_signed_paths: Enum.map(tunnel.shapes, fn shape -> Enum.map(shape.points, pair) end)
    },
    finite: %{
      pockets: pockets,
      historical_cross_a: %{positive: ray, reverse: opposed},
      independent_light: civic.light,
      table_bore_b: axial,
      ninth:
        Map.take(NinthPerch.read().optics, [:eye, :aimed_light, :reciprocal_eye, :five_control]),
      pan: %{intact: valve.native_margin, detached_relief: valve.relieved_margin}
    },
    body: body,
    historical_nav: %{
      id: nav["id"],
      count: length(nav["samples"]),
      extent: nav["length"],
      scope: "current retained producer with detached synthetic handoff operands",
      from: hd(nav["samples"]),
      toward: List.last(nav["samples"]),
      signs: Enum.map(nav["signs"], &Map.take(&1, ~w(id distance title)))
    },
    attention: %{
      consoling: Map.take(named["consoling"], ~w(id FROM_WITHIN FROM_OUT_OF BY_WAY_OF placement)),
      material_turn_in_unused_motor: TheatreStanding.current_turn(CardMotor.initial())
    }
  })
)
