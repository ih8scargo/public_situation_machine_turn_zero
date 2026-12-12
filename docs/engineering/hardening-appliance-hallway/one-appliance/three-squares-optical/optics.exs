alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestScene,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  ReciprocalRegistration,
  TheatreStanding,
  TraversalingPurchase,
  TwoArrows
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"241d61a88a580ba00dc1bfe206568cb56e92a969" = build = String.trim(build)
b = &CardRelationings.point(&1, "B")
back = &CardRelationings.native_point(&1, "B")
b_vector = &sub(b.(&1), b.([0, 0, 0]))
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
common = TraversalingPurchase.seam()["line"]
reliable = ProjectioningManifold.reliable()

old =
  File.read!("docs/architecture/inspectioning/one-working-machine/sixteenth-approach.json")
  |> Jason.decode!()
  |> Map.fetch!("optics")

directed = fn from, toward -> %{"origin" => from, "direction" => unit(sub(toward, from))} end

old_eye = directed.(old["regarding"]["from"], old["regarding"]["to"])
old_light = directed.(old["light"]["from"], old["light"]["toward"])
new_eye = %{"origin" => instrument.eye.origin, "direction" => instrument.eye.direction}
new_light = %{"origin" => instrument.light.origin, "direction" => instrument.light.direction}

faces = %{
  historical_crossing: instrument.crossing.corners,
  reliable_monitor: reliable["monitor"]["corners"],
  staging: reliable["staging"]["corners"]
}

read_ray = fn %{"origin" => p, "direction" => v} = ray ->
  finite =
    Map.new(faces, fn {name, corners} ->
      a_hit = ProjectioningManifold.incidence(corners, p, v)
      b_hit = ProjectioningManifold.incidence(Enum.map(corners, b), b.(p), b_vector.(v))

      if a_hit && b_hit do
        true = abs(a_hit.parameter - b_hit.parameter) < 1.0e-12
        true = a_hit.inside == b_hit.inside
      end

      {name, %{a: a_hit, b: b_hit}}
    end)

  %{source_ray: ray, b_origin: b.(p), b_direction: b_vector.(v), finite: finite}
end

[left, right] = common
edge = %{"origin" => left, "direction" => sub(right, left)}
finite_edge = fn ray -> TwoArrows.directed_incidence(ray, edge, :segment) end

mixing = ReciprocalRegistration.source()["mixing"]
points = mixing["through"]

segments =
  Enum.zip_with(points, tl(points), fn from, toward ->
    %{
      a: [from, toward],
      b: [b.(from), b.(toward)],
      length: norm(sub(toward, from)),
      tangent: unit(sub(toward, from))
    }
  end)

turns =
  Enum.zip_with(segments, tl(segments), fn prior, next ->
    cross_axis = dot(cross(prior.tangent, next.tangent), [1, 0, 0])
    :math.atan2(cross_axis, dot(prior.tangent, next.tangent)) * 180 / :math.pi()
  end)

chest = FurnishingSurface.chest_reference()
cage = sources["letter-cage"].shapes |> hd() |> Map.fetch!(:points)

cage_offsets =
  Enum.map(cage, &%{point: &1, signed_from_chest: sub(&1, chest), length: norm(sub(&1, chest))})

[pocket | _] = CardThreshold.source()["pockets"]
aimed = EmbodiedRegarding.receiving(pocket, [0, 0], 0, "A")
table = TheatreStanding.referent("table")
up = add(table, [0, 1, 0])
out = add(up, reliable["guide"]["axis"])
nil = ClaspedSections.valve().installed_actuation
false = aimed["monitorThrough"]

IO.puts(
  Jason.encode!(%{
    build: build,
    historical: %{
      eye: read_ray.(old_eye),
      light: read_ray.(old_light),
      pair: TwoArrows.directed_incidence(old_eye, old_light, :ray),
      edge: [finite_edge.(old_eye), finite_edge.(old_light)]
    },
    current: %{
      eye: read_ray.(new_eye),
      light: read_ray.(new_light),
      pair: TwoArrows.directed_incidence(new_eye, new_light, :ray),
      edge: [finite_edge.(new_eye), finite_edge.(new_light)]
    },
    prospective_aimed:
      Map.take(aimed, ~w(target source eye projection directedReceiving monitorThrough)),
    mixing: %{
      segments: segments,
      signed_turns_about_x: turns,
      polygonal_length: Enum.sum(Enum.map(segments, & &1.length)),
      max_b_inverse_error: Enum.max(Enum.map(points, &norm(sub(&1, back.(b.(&1)))))),
      rim: mixing["nativeRim"],
      valve: mixing["valve"],
      installed: mixing["installed"],
      receipt: mixing["receipt"]
    },
    issuing: %{chest_landmark: chest, cage_offsets: cage_offsets},
    ordered_cob: Enum.map([table, up, out], &%{a: &1, b: b.(&1)})
  })
)
