# Run with mix run --no-start --no-compile from the sealed native repository.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestScene, AtRestWedgingNeedle, BoundedStageOne, CardMotor,
  ClaspedSections, EmbodiedRegarding, FirstXtLineage, FurnishingSurface, HelicalNext,
  InscriptionResolution, ProjectioningLaw, ProjectioningManifold, TraversalingPurchase,
  TwoZeroLocalities
}

cards=CardMotor.initial()
scene=AtRestScene.read()
sources=Map.new(scene.things,&{&1.id,&1})
basis=HelicalNext.reference()
context=BoundedStageOne.context("277d9cbadd44247c5246e97564394be628b4db94",scene.geometry_revision,"cr170-source-trial",%{turn: 0},cards)
phase=BoundedStageOne.phase_registration(sources)
filing=%{folder: nil,file: nil,acquired_file: nil}
refs=ProjectioningManifold.reliable()
law=ProjectioningLaw.read(phase)
select_leaf = fn leaf ->
  %{
    first: hd(leaf.stations), last: List.last(leaf.stations),
    sampled: leaf.developed_sampled, slit: leaf.finite.slit,
    reverse_slit: leaf.reverse_finite.slit, slate: leaf.finite.slate
  }
end

charts=for face <- ~w(A B), into: %{} do
  reading=AtRestConjoint.read(cards,sources,face,filing,basis,context)
  leaves=reading.tupleship.curved_leaves
  {face,%{
    leaves: %{
      fixed: Map.take(leaves.references,[:center,:seat,:sacral,:slit,:slate,:seat_back_front,:table]),
      directed: Map.new(leaves.hands.directed,fn {id,l}->{id,select_leaf.(l)} end),
      reflected: Map.new(leaves.hands.reflected,fn {id,l}->{id,select_leaf.(l)} end),
      physical_transfer: leaves.physical_transfer
    },
    origins: TwoZeroLocalities.read("origins",face,cards),
    computers: TwoZeroLocalities.computering(face,{:error,:filing_unavailable}),
    reliable_six: AtRestConjoint.reliable_six(TraversalingPurchase.medium()["seat"])
  }}
end

letters=InscriptionResolution.letters()
selected=for i <- [11,13,16] do
  cage=InscriptionResolution.curved_cage("inscription-letter-#{i}")
  %{
    id: Enum.at(letters,i-1)["id"], address: i,
    cage: Map.take(cage,~w(id source index letter interval)),
    native: Map.take(cage["native"],~w(from toward leadingToe trailingToe))
  }
end
value=%{
  turn: context.turn,
  catalogue: Enum.map(letters,&Map.take(&1,~w(id index word letter character interval))),
  selected_cages: selected,
  u13: Map.take(law.u13,[:id,:center,:cage_center,:civic_cage,:zeroeth,:tines,:actual_return,:nesting_mount,:normalized_center]),
  wedge: AtRestWedgingNeedle.wedge(),
  here_basis: refs["here"]["basis"], monitor_basis: refs["monitor"]["basis"],
  chart_eyes: CardMotor.source()["pairedEyes"],
  embodied: Map.take(EmbodiedRegarding.read(0,"monitorPlane",nil,"A"),~w(eye light hips sacral)),
  frame: charts,
  working_table: FurnishingSurface.geometry(0).fifth,
  valve: Map.take(ClaspedSections.valve(),[:native_margin,:interval,:native_pan,:installed_actuation]),
  tail: ProjectioningManifold.prospective_tail(nil),
  initial_issuing: FirstXtLineage.issuing_origin(cards,"personal"),
  working_seam: sources["bodily-cob"].registration
}
File.write!(System.fetch_env!("CR170_NATIVE_OUTPUT"),Jason.encode!(value,pretty: true))
