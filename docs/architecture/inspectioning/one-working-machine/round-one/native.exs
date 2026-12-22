# Run from the exact sealed checkout: MIX_ENV=test mix run --no-start /path/to/native.exs
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  AtRestHailingMarble,
  AtRestRestep,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  ProjectioningManifold,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
ref = String.trim(head)

true =
  ref in ~w(b97e6730c5febbf6179318cc4e7e4c1e5b199d40 03e356429609ce12a2f623da522b338eae709c64)

scene = AtRestScene.read()

things =
  Map.new(scene.things, fn row ->
    {row.id, Map.take(row, [:id, :label, :source, :standing, :origin, :shapes])}
  end)

cards = CardMotor.initial()
glass = AtRestGlass.read(cards)
helix = HelicalNext.reference()
workshop = JanusiteInheritance.model(JanusiteInheritance.new())
letter = hd(workshop.letters)
bar = Computatorium.reference().bar
trusted = ProjectioningManifold.reliable()

IO.puts(
  Jason.encode!(%{
    seal: ref,
    geometry_revision: scene.geometry_revision,
    things: things,
    frame:
      Map.take(TraversalingPurchase.medium(), ~w(zero seat sacral hips eye groundward bearing)),
    optics:
      EmbodiedRegarding.read(0, "monitorPlane", nil, "A") |> Map.take(~w(eye light vocal voicing)),
    FOUR: Map.take(trusted, ~w(here monitor staging seam guide)),
    source_glass: glass.glass |> Map.take([:bounds, :face, :head, :post]),
    reliable_measures: Computatorium.measures(),
    motor_addresses: Computatorium.addresses(),
    faces:
      for ordinal <- 0..9, chart <- ~w(A B) do
        source = CardMotor.face(ordinal, chart)

        %{
          chart: chart,
          ordinal: ordinal,
          source: Map.take(source, ~w(id name course standing source))
        }
      end,
    bar: bar,
    five: FurnishingSurface.fifth_projection().point,
    gauge: AtRestTableGauge.gauge() |> Map.take([:title, :fixed, :section, :source]),
    helix: Map.take(helix, [:source, :stations, :opening, :mounted_wheel]),
    current_guard: AtRestRestep.read(cards, nil, nil) |> Map.take([:prepared, :acquired, :token]),
    first_pocketing:
      CardThreshold.gallery_rotation("ROOMING/01").pockets
      |> hd()
      |> Map.take([:antecedent, :center, :pretend]),
    material: %{
      workshop_id: letter.id,
      toes: Enum.map(letter.toes, &Map.take(&1, [:point, :address])),
      guide: letter.loop.points,
      guide_is_stitch: letter.loop.stitch,
      road: workshop.source_line.id,
      cob_uses_same_source: workshop.source_line.points == workshop.cob_course.points,
      civic: InscriptionResolution.letters() |> Enum.map(&Map.take(&1, ~w(id index letter word)))
    },
    marble_module: Atom.to_string(AtRestHailingMarble),
    b_probe:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B"))
  })
)
