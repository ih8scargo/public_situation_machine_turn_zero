# Run from the exact native tree with mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor, AtRestStorybooking, BoundedStageOne, CardMotor,
  ClaspedSections, ProjectioningLaw, ResponsiveApproach
}
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFurnishing, AtRestGlass, AtRestScene, FirstXtLineage
}
alias PublicSituationMachineTurnZero.Workshop.GeometryExploration, as: Footing

cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
harbor = AtRestHarbor.read(sources)
phase = BoundedStageOne.phase_registration(sources)
seated = ResponsiveApproach.initial()
pick = fn state, id -> ResponsiveApproach.command(state,"elect",%{"id" => id}) end
p6 = pick.(seated,"ROOMING/06")
p7 = pick.(p6,"ROOMING/07")
p6_back = pick.(p7,"ROOMING/06")
returned = ResponsiveApproach.command(p6_back, "return", %{})
true = p6 == p6_back
true = returned == seated

read = fn pose ->
  local = Map.update(cards,"native",%{"A"=>pose},&Map.put(&1,"A",pose))
  r = ProjectioningLaw.harbor_mouthing(harbor,phase,local)
  %{
    selected: pose.selected,
    both_charts: r.charts,
    preserved_held_state: Map.drop(local,["native"]) == Map.drop(cards,["native"]),
    initial_acquired_cob: AtRestStorybooking.cob(local,"A")
  }
end

reads = Enum.map([seated,p6,p7,p6_back,returned],read)
true = Enum.map(reads,& &1.both_charts) |> Enum.uniq() |> length() == 1
true = Enum.all?(reads,& &1.preserved_held_state)
initial = Footing.new()

step = fn state, command ->
  {:ok, updated} = Footing.operate(state,state.revision,command)
  {updated,List.last(updated.events)}
end

{framed,_} = step.(initial,:furnish_frame)
{one,first} = step.(framed,:propose_coil)
{trial,second} = step.(one,:propose_coil)
true = trial.coils == one.coils
coils = Enum.map([1,2,3,4,16], fn index ->
  Footing.coil(index)
  |> Map.take([:id,:ordinal,:frame,:radius,:depth,:width,:thickness,:entrance,
               :minimum_center_height,:status,:material_length,:points])
end)
bar = CardMotor.native_subject(%{"object"=>"bar"})
valve=ClaspedSections.valve()

export = %{
  reads: reads, view_return: returned==seated, elected_return: p6_back==p6,
  coil: %{witnesses: coils, first_operation: first, next_operation: second,
          retained: Enum.map(trial.coils,& &1.id), interference: trial.proposal.interference},
  filed_bar: Map.take(bar,~w(point paths filing)),
  valve: valve, r58_tail: List.last(ClaspedSections.table("A").sections),
  native_initial_tip: AtRestStorybooking.following(cards,"A").tip,
  supported_tip: AtRestFurnishing.read(sources,cards).cob.supported_tip,
  initial_issuing_origin: FirstXtLineage.issuing_origin(cards,"personal"),
  terminal_glass: Map.new(~w(A B), &{&1,AtRestGlass.traversaling_reservation(&1)})
}
File.write!(System.fetch_env!("CR169_FOOT_OUTPUT"),Jason.encode!(export,pretty: true))
