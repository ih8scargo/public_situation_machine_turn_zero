alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestPlanes,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CollarRegistration,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  NinthPerch,
  ProjectioningManifold,
  TheatreStanding,
  TraversalingPurchase
}

[output] = System.argv()
{raw_build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(raw_build)
holding = "disposable signed Groundward Holding"
fresh = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
reliable = ProjectioningManifold.reliable()
perch = NinthPerch.read()

groundward = %{
  folder: %{"id" => "synthetic-plate-root", "label" => "Synthetic Grounding Folder"},
  file: nil
}

read = fn cards, chart ->
  turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0
  context = BoundedStageOne.context(build, scene.geometry_revision, holding, %{turn: turn}, cards)
  AtRestConjoint.read(cards, sources, chart, groundward, basis, context)
end

# The same isolated, immutable fixture sequence used by the existing AT REST Conjoint test.
issue = fn cards, text, index, bearing ->
  {:ok, typed} =
    CardMotor.command(cards, :ft, "ordinary_text", %{"text" => text, "turn" => to_string(index)})

  {:ok, square} = CardMotor.command(typed, :ft, "ordinary_square", %{"index" => 3})
  proposal = FurnishingSurface.ordinary_proposal(square, bearing)

  guard = %{
    "holding" => holding,
    "bearing" => proposal["bearing"],
    "token" => FurnishingSurface.token(square, proposal)
  }

  {:error, reciprocal_refusal} = CardMotor.command(square, :tf, "surface_open", guard)
  {:ok, issued} = CardMotor.command(square, :ft, "surface_open", guard)
  result = TheatreStanding.current_turn(issued)
  true = result["index"] == index + 1

  {issued,
   %{
     index: result["index"],
     locked: Map.take(proposal["plane"], ~w(center corners basis bearing)),
     filed: Map.take(result["plane"], ~w(center corners basis bearing)),
     rejected_reciprocal: reciprocal_refusal,
     aperture: result["aperture"],
     address: result["address"]
   }}
end

{:ok, seated} = CardMotor.command(fresh, :ft, "ordinary_aboard", %{"holding" => holding})
{first, first_issue} = issue.(seated, "THIS ONE MACHINE FOUR EVERY ONE", 0, 0)
current = TheatreStanding.current_turn(first)

{second, second_issue} =
  issue.(first, "THIS ONE MACHINE FOR EVERY ONE", 1, current["bearing"] - 1.25)

held_collar = fn cards ->
  for chart <- ~w(A B), into: %{} do
    alignment = ConstitutionalAlignment.read(cards, chart)
    proposal = FurnishingSurface.ordinary_proposal(cards)
    current = TheatreStanding.current_turn(cards)
    observed = read.(cards, chart)

    {:ok, retained} =
      if current && alignment["collar"] do
        held_view =
          CollarRegistration.prospective(%{"apertureOffice" => "retained"}, alignment, chart)

        true = held_view == alignment["collar"]
        {:ok, held_view}
      else
        {:ok, nil}
      end

    {chart,
     %{
       prospective:
         if(proposal["plane"], do: CollarRegistration.prospective(proposal, alignment, chart)),
       retained: retained,
       ordinary: observed.collar,
       now:
         Map.take(alignment, ~w(turn terminal precedingTerminal pin nativePin tunnel aperture)),
       material: observed.material |> Map.take([:standing, :native_bearing]),
       stringing:
         Map.get(observed, :string_regarding)
         |> case do
           nil -> nil
           x -> Map.take(x, [:acquired_pinning, :head, :acquired_terminal])
         end
     }}
  end
end

at_rest = held_collar.(fresh)
acquired1 = held_collar.(first)
acquired2 = held_collar.(second)
true = acquired2["A"].ordinary == read.(second, "A").collar
true = is_nil(TheatreStanding.current_turn(fresh))

%{"plane" => plane} = FurnishingSurface.ordinary_proposal(fresh)

counterfactuals =
  for bearing <- [0, 9, 24, -24], into: %{} do
    proposal = FurnishingSurface.ordinary_proposal(fresh, bearing)

    row =
      for chart <- ~w(A B), into: %{} do
        alignment = ConstitutionalAlignment.read(fresh, chart)
        {chart, CollarRegistration.prospective(proposal, alignment, chart)}
      end

    {to_string(bearing), row}
  end

current_turns = get_in(second, ["traversaling_purchase", "turns"])
[initial, subsequent] = current_turns
true = is_nil(CollarRegistration.acquired([initial], subsequent, "A"))
true = is_nil(CollarRegistration.acquired([subsequent], initial, "B"))

direct_reopen =
  CollarRegistration.succession(
    current_turns,
    subsequent,
    subsequent["plane"],
    subsequent["succession"]["pin"]
  )

legacy_fixtures = %{
  missing_referenced_opening_refused: true,
  wrong_acquired_phase_refused: true,
  turn1: Map.take(initial, ~w(index origin aperture address bearing)),
  turn2: Map.take(subsequent, ~w(index origin aperture address bearing)),
  prepared_then_filed: [first_issue, second_issue],
  succession_comparator:
    Map.take(
      direct_reopen,
      ~w(openedFrom from toward relativeBearing inverseResidual nativeTransportResidual)
    )
}

native_optics = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")

rays =
  for name <- ~w(eye light), into: %{} do
    eye = native_optics[name]

    {name,
     %{source: "EmbodiedRegarding.read/4", origin: eye["origin"], direction: eye["direction"]}}
  end

aperture =
  for chart <- ~w(A B), into: %{} do
    {chart, ProjectioningManifold.aperture_widths(rays["eye"], rays["light"], chart)}
  end

return_base = %{
  read_head: Map.take(AtRestRestep.read(fresh, nil, nil), [:prepared, :acquired, :elected_line]),
  world: AtRestPlanes.read(fresh, perch),
  aperture: aperture,
  plane: Map.take(plane, ~w(center basis corners)),
  chair: Map.take(TraversalingPurchase.medium(), ~w(seat hips sacral groundward zero))
}

out = %{
  build: build,
  at_rest: at_rest,
  acquired_first: acquired1,
  retained_second: acquired2,
  bearing_controls: counterfactuals,
  whole: legacy_fixtures,
  reliable: reliable,
  reference: return_base
}

File.write!(output, Jason.encode!(out))
