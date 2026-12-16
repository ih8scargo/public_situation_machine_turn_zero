# Read-only export. Run with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  AtRestScore,
  AtRestTableGauge,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  HelicalNext,
  InscriptionResolution,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  SituatedCamera,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{LayeringZero, MaterialRibbon, SnailBody}

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
pin = CardRelationings.source()["pivot"]
sources = Map.new(scene.things, &{&1.id, &1})
world = LayeringZero.model()
initial = CardMotor.initial()

cards =
  for ordinal <- 0..9 do
    for side <- ~w(A B), into: %{} do
      state = %{initial | "ordinal" => ordinal}
      view = CardMotor.view(state, side)
      paths = CardMotor.geometry(view)

      ordinary =
        for {office, strands} <- paths, into: %{} do
          {office,
           for(
             path <- strands,
             match?([[_, _, _] | _], path),
             do: CardMotor.project(path, side, view)
           )}
        end

      cob = [view.cob.upon, view.cob.toward]
      true = abs(MaterialRibbon.norm(MaterialRibbon.sub(hd(cob), List.last(cob))) - 0.5) < 1.0e-9

      {side,
       %{
         card: view.card,
         from: view.from,
         cob: cob,
         regarding: view.regarding,
         operations: CardRelationings.available(ordinal, side, state["piece"]),
         subject: view.subject,
         ordinary: ordinary,
         paths: paths,
         turn: TheatreStanding.current_turn(state),
         authority: view.authority
       }}
    end
  end

room = ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => "ROOMING/01"})
poses = for delta <- [-24, 0, 24], do: ResponsiveApproach.sweep(room, delta)
triangle = ResponsiveApproach.perimeter(room)
[a, b, inside, _] = triangle

signed_distance = fn [ax, _, az], [bx, _, bz], [x, _, z] ->
  ((bx - ax) * (z - az) - (bz - az) * (x - ax)) / :math.sqrt((bx - ax) ** 2 + (bz - az) ** 2)
end

orient = if signed_distance.(a, b, inside) > 0, do: 1, else: -1

sweeps =
  for pose <- poses do
    p = pose.pointer

    margin =
      Enum.min(
        for [a, b] <- Enum.chunk_every(triangle, 2, 1, :discard),
            do: orient * signed_distance.(a, b, p.tip)
      )

    %{
      yaw: pose.yaw,
      a: [p.cob, p.tip],
      b: Enum.map([p.cob, p.tip], &CardRelationings.point(&1, "B")),
      margin: margin
    }
  end

helix = HelicalNext.reference()
pockets = Enum.filter(CardThreshold.source()["pockets"], &(&1["room"] == "rooming:pretend/01"))

rooming =
  for p <- pockets do
    CardThreshold.pocket_reference(p, [0.0, 0.0], "A") |> Map.put("pocketDefinition", p)
  end

tamp = SituatedCamera.tamping_reference(initial, sources, nil)

{:ok, quiet_score} =
  AtRestScore.compile(
    %{elected: true, station: 3, hz: 360, level: 0, text: "My independent signed TWO"},
    %{
      "pulse" => 320,
      "pattern" => "X.x.",
      "frames" => "4 11 5 4 3 7 6 0\n16 6 2 1 0 1 1 0\n1 2 3 2 2 2 1 -1"
    }
  )

data = %{
  quiet_score: quiet_score,
  scene: scene,
  shell:
    Map.take(shell, [
      :revision,
      :theatre,
      :chart,
      :ground,
      :seat,
      :reciprocal,
      :apron,
      :underside,
      :seam_curve,
      :land,
      :line,
      :cards
    ]),
  world: world.pieces,
  reliable: ProjectioningManifold.reliable(),
  cards: cards,
  aperture_pockets: rooming,
  room: ResponsiveApproach.rooming("ROOMING/01"),
  triangle: triangle,
  sweeps: sweeps,
  pin: pin,
  coil: helix,
  native_arc: SnailBody.reference_arc(),
  cage: CageCensus.summary(),
  cage_cells: Enum.map(CageCensus.inventory(), &Map.take(&1, ~w(id indices center frameB))),
  cage_interface: Enum.map([[0, 0, 0], [1, 0, 0], [7, 7, 7]], &CageCensus.resolve/1),
  leading: InscriptionResolution.leading_cage(),
  letters: InscriptionResolution.curved_cages(),
  gauge: AtRestTableGauge.gauge(),
  table: AtRestTableGauge.table(),
  stringing_sections: Computatorium.stringing_sections(),
  half: AtRestTableGauge.signed_half(),
  optics: EmbodiedRegarding.read(0, "monitorPlane", nil, "A"),
  perch: NinthPerch.read(),
  tamp: %{
    a: SituatedCamera.tamping_comparison(tamp, "tamp", "A"),
    b: SituatedCamera.tamping_comparison(tamp, "tamp", "B")
  },
  measures: Computatorium.measures()
}

defmodule AtlasJson do
  def normalize(value) when is_tuple(value), do: value |> Tuple.to_list() |> normalize()
  def normalize(value) when is_list(value), do: Enum.map(value, &normalize/1)

  def normalize(value) when is_map(value),
    do: Map.new(value, fn {key, item} -> {key, normalize(item)} end)

  def normalize(value), do: value
end

File.write!(Enum.fetch!(System.argv(), 0), Jason.encode!(AtlasJson.normalize(data)) <> "\n")
