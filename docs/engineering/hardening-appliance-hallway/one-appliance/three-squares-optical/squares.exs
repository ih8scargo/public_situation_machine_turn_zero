alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CardRelationings,
  Computatorium,
  ProjectioningManifold,
  ReciprocalRegistration,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, norm: 1, sub: 2, unit: 1]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
thing = Map.new(scene.things, &{&1.id, &1})

square = fn [a, b, c, d | _] ->
  u = unit(sub(b, a))
  v = unit(sub(d, a))
  n = cross(u, v)
  corners = [a, b, c, d]
  reciprocal = Enum.map(corners, &CardRelationings.point(&1, "B"))

  residual =
    Enum.zip_with(corners, reciprocal, &norm(sub(&1, CardRelationings.native_point(&2, "B"))))

  %{
    a: corners,
    b: reciprocal,
    basis: [u, v, n],
    b_normal: sub(CardRelationings.point(n, "B"), CardRelationings.point([0, 0, 0], "B")),
    extents: [norm(sub(b, a)), norm(sub(d, a))],
    inverse_residual: Enum.max(residual)
  }
end

config = Jason.decode!(File.read!("priv/grounding/eighteenth/configurationings.json"))
native = Computatorium.native_world()

candidates =
  for id <- ~w(here-approaching next-approaching here-square),
      data = config["things"][id],
      data != nil,
      do:
        {id, %{square: square.(hd(data["paths"])), point: data["point"], filing: data["filing"]}}

reliable =
  for {id, record} <- Map.take(ProjectioningManifold.reliable(), ~w(here monitor staging)),
      into: %{},
      do:
        {id,
         %{square: square.(record["corners"]), center: record["center"], basis: record["basis"]}}

underside =
  Map.new(shell.underside, fn {id, datum} ->
    {id,
     %{
       filing: datum["filing"],
       path_count: length(datum["paths"]),
       paths: if(length(datum["paths"]) < 8, do: datum["paths"])
     }}
  end)

support = Map.take(native["stock"], ~w(cb:seat cb:seat-back cb:square-axle))

mixing =
  Map.take(
    ReciprocalRegistration.source()["mixing"],
    ~w(axle through sections profiles clearance seatRefusal installed receipt valve)
  )

IO.puts(
  Jason.encode!(%{
    build: String.trim(build),
    geometry: scene.geometry_revision,
    native_chart: shell.chart,
    candidate_squares: Map.new(candidates),
    reliable_squares: reliable,
    underside: underside,
    floor_render_bounds: shell.theatre.bounds,
    floor_scene: thing["gallery-floor"],
    waistband_scene: thing["waistband"],
    centred_landinging: Map.take(TheatreStanding.groundward_landing(), ~w(point filing)),
    support: support,
    ground: shell.ground,
    mixing: mixing
  })
)
