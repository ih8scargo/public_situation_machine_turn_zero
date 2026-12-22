# Run from the sealed native repository with mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestHarbor, AtRestScene, BoundedStageOne, CardMotor, CardRelationings,
  CivicInstrument, ClaspedSections, Computatorium, EmbodiedRegarding, FurnishingSurface,
  HelicalNext, NeedleMixingRegarding, ProjectioningLaw, ResponsiveApproach, TraversalingPurchase
}

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
cards = CardMotor.initial()
reference = HelicalNext.reference()
context = BoundedStageOne.context(
  "277d9cbadd44247c5246e97564394be628b4db94", scene.geometry_revision, "cr169-source-trial", %{turn: 0}, cards
)
filing = %{folder: nil, file: nil, acquired_file: nil}
harbor = AtRestHarbor.read(sources)
phase = BoundedStageOne.phase_registration(sources)
name = "ROOMING/02"
alternate = "ROOMING/03"
seated = ResponsiveApproach.initial()
elect = fn state, id -> ResponsiveApproach.command(state, "elect", %{"id" => id}) end
selected = elect.(seated, name)
other = elect.(selected, alternate)
bad_lock = ResponsiveApproach.command(other, "lock", %{"id" => name})
returned = ResponsiveApproach.command(other, "return", %{})
true = bad_lock == other
true = seated == returned
case_pick = fn id -> ResponsiveApproach.rooming(id) |> Map.take(~w(id points floor floorSource threshold thresholdSource bearing table tableSource installed)) end
read_map = for chart <- ~w(A B), into: %{} do
  gallery = AtRestConjoint.read(cards, sources, chart, filing, reference, context).tupleship.groundward_gallery
  needle = NeedleMixingRegarding.read(cards, chart, filing)
  {chart, %{
    gallery: Map.take(gallery, [:origin, :chart, :turn, :levels, :wedgings, :ring, :projection, :hips, :authority]),
    needle: Map.drop(needle, [:originating, :seam])
  }}
end
world = Computatorium.native_world()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
valve = ClaspedSections.valve()
stock = Map.new(world["stock"], fn {id, v} -> {id, v["bounds"]} end)
harbor_reads = for {label, pose} <- [before: seated, elected: selected, alternate: other, exact_return: returned], into: %{} do
  at_pose = Map.update(cards, "native", %{"A" => pose}, &Map.put(&1, "A", pose))
  view = AtRestHarbor.read(sources)
  {label, %{
    same_held_source: view.harbor == harbor.harbor,
    chambers: ProjectioningLaw.harbor_mouthing(view, phase, at_pose).charts,
    material_preserved: Map.drop(cards, ["native"]) == Map.drop(at_pose, ["native"])
  }}
end
true = Enum.all?(harbor_reads, fn {_, r} -> r.same_held_source && r.material_preserved end)
export = %{
  initial: %{turn: context.turn, seat: reference.seat, camera: Computatorium.registration().optics.invariant_camera, body: Map.take(body, ~w(eye light hips sacral))},
  charts: read_map,
  door_rows: Enum.map(ResponsiveApproach.source()["doors"], &case_pick.(&1["id"])),
  civic: Map.take(CivicInstrument.source(), ~w(wedgings)),
  stock: stock,
  mixing: Map.take(sources["mixing-down-under"], [:origin,:registration,:shapes,:source]),
  medium: Map.take(TraversalingPurchase.medium(),~w(needle hips sacral seat)),
  valve: valve,
  harbor: harbor.harbor,
  harbor_reads: harbor_reads,
  mouthing: ProjectioningLaw.harbor_mouthing(harbor, phase, cards),
  prepared_fifth: FurnishingSurface.geometry(0).fifth,
  selection: %{before: seated, elected: selected, other: other, wrong_lock_refused: true, exact_return: returned},
  chart_round_trip: CardRelationings.native_point(CardRelationings.point(reference.seat,"B"),"B")
}
File.write!(System.fetch_env!("CR169_NATIVE_OUTPUT"), Jason.encode!(export, pretty: true))
