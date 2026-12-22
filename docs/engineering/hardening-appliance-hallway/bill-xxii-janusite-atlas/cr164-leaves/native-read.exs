# Run at 2460c05d with MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  RibbonSection,
  TraversalingPurchase
}

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(ref)
true = executable == "2460c05df4794653f2e67b163b5bcc60ed436119"
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    executable,
    scene.geometry_revision,
    "cr164-read-only",
    %{turn: 0},
    cards
  )

read = fn chart ->
  AtRestConjoint.read(
    cards,
    sources,
    chart,
    %{folder: nil, file: nil},
    HelicalNext.reference(),
    context
  )
end

a = read.("A")
b = read.("B")
body = TraversalingPurchase.medium()
paths = CardThreshold.source()["paths"]
target = [5.498361316135508, 1.63, -0.9558861958891294]
{:ok, table} = AtRestTableGauge.table_reference(cards, "table-left", "table-right")

take = fn local ->
  tuple = local.tupleship

  %{
    cage: tuple.cage_ray.cage,
    longhouse: tuple.cage_ray.longhouse,
    machine_light: tuple.cage_ray.ray,
    handle: tuple.gallery_handle.handle,
    regions: Map.take(tuple.five_seven, [:territories, :oag]),
    gallery:
      Enum.map(tuple.gallery_handle.gallery.surveyed, &Map.take(&1, [:id, :outward, :finite]))
  }
end

IO.puts(
  Jason.encode!(%{
    executable: executable,
    geometry_revision: scene.geometry_revision,
    selected_head: RibbonSection.head(target, nil),
    target: target,
    exact_mounted_voicing_origin: nil,
    voicing: hd(paths["c-voice"]),
    mouth_to_slate: hd(paths["c-mouth-to-slate"]),
    source_slate: CardThreshold.source()["slate"],
    chest: FurnishingSurface.chest_reference(),
    body:
      Map.new(~w(A B), fn chart ->
        {chart,
         Map.take(
           EmbodiedRegarding.read(0, "monitorPlane", nil, chart),
           ~w(seat sacral hips eye light axis)
         )}
      end),
    gimbal: body["gimbalizing"],
    table: table.charts,
    stock:
      Map.take(
        Computatorium.native_world()["stock"],
        ~w(cb:seat cb:seat-back cb:table cb:monitor)
      ),
    charts: %{A: take.(a), B: take.(b)},
    live_writes: 0,
    live_advances: 0
  })
)
