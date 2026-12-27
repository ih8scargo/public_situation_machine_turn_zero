# Run MIX_ENV=test mix run --no-start this_file output.json on exact Gobbs.
alias PublicSituationMachineTurnZero.Architecture

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleRegarding,
  AtRestBodilySection,
  AtRestScene,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  EighteenthFiling,
  EncompassingCards,
  GroundwardUpstanding,
  NinthPerch,
  ProjectioningLaw,
  ResponsiveApproach,
  Rugging,
  TransverseCircuit,
  TraversalingPurchase,
  TwoZeroLocalities,
  VolumetricStanding
}

[output] = System.argv()
world = Computatorium.native_world()
body = AtRestBodilySection.read()
register = CivicInstrument.source()["registration"]
ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
{:ok, filing} = EighteenthFiling.fetch()
rp = filing["things"]["rp-computer"]
pp = filing["things"]["pp-computer"]
ninth = NinthPerch.read()
source = "docs/visual-witnesses/appliance-cutaway-nav/shared-course.json"
samples = File.read!(source) |> Jason.decode!() |> Map.fetch!("samples")
model = Architecture.new()
{:ok, open} = Architecture.operate(model, {:opening_pull, %{"dx" => 12, "dy" => 0}})
{:ok, seated} = Architecture.operate(open, :puff)
restored = Architecture.restore(seated.standing)
circle = VolumetricStanding.registration()["landinging"]
scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
medium = TraversalingPurchase.medium()

doors =
  for i <- 1..8 do
    survey = CardThreshold.gallery_rotation("ROOMING/0#{i}")

    %{
      id: survey.door,
      angle: survey.degrees,
      axis: survey.signed_axis,
      pivot: survey.pivot,
      eye: survey.regarding.eye,
      inverse: survey.post_inverse_residual,
      camera: hd(survey.pockets).table_camera["A"].aimed.render.origin,
      targets: Enum.map(survey.pockets, &Map.take(&1, [:ordinal, :center]))
    }
  end

result = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  ground: ground,
  land_circle: GroundwardUpstanding.plate("A").circle,
  seat: register["seat"],
  sacral: register["sacral"],
  eye: register["eye"],
  world_zero: hd(world["fixed"]["zero_one"]),
  table: Computatorium.registration().optics,
  body: Map.take(body, [:source, :foot, :chord, :axial_comparison]),
  cob: %{
    source: scene["bodily-cob"].source,
    point: scene["bodily-cob"].origin,
    filed_center: register["cob"]["point"],
    material_identity: "cob"
  },
  stock:
    Map.take(world["stock"], ~w(cb:seat cb:seat-back cb:square-axle cb:monitor cb:glass cb:table)),
  eight: world["eight"],
  partitions: world["partitions"],
  doors: doors,
  rugging: %{
    initial: Rugging.presentation(model),
    open: Rugging.presentation(open),
    seated: Rugging.presentation(seated),
    restore: Rugging.presentation(restored),
    fixed_before: model.standing["from"],
    fixed_after: seated.standing["from"],
    aperture: seated.standing["opening_geometry"]["aperture"]
  },
  working_seam: Computatorium.reference().seam,
  six: Map.take(circle, ~w(base top diameter height axisA axisB mountedGroundwardBinding)),
  fore: AtRestAxleRegarding.foot_restinging("A").fore_edge,
  computer: %{
    a: TwoZeroLocalities.computering("A", {:ok, filing}),
    b: TwoZeroLocalities.computering("B", {:ok, filing}),
    down_under: Map.take(rp, ~w(id point paths office)),
    at_nine: Map.take(pp, ~w(id point office))
  },
  wheel: ProjectioningLaw.steering_column("A"),
  ninth: %{
    parent: ResponsiveApproach.source()["screens"]["perch"],
    flat: ninth.readable,
    aperture: ninth.aperture
  },
  wall: TransverseCircuit.longhouse_wall(),
  cards: EncompassingCards.index(),
  bank: %{source: source, rows: Enum.slice(samples, 32, 3)},
  zeroeth: Map.take(medium, ~w(zero seat sacral xt yt))
}

File.write!(output, Jason.encode!(result))
