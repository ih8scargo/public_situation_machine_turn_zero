# Exact read-only executable. All authoring and Regardings below are detached and synthetic.
alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestBodilySection,
  AtRestFootings,
  AtRestHarbor,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  CardThreshold,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  OperativeAtRest,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  TerminalBearinging,
  TheatreStanding,
  TwoZeroLocalities,
  UpstandingRegarding
}

build = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
{actual, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(actual)

stock = OperativeAtRest.prepare(build)
phase = BoundedStageOne.phase_registration(stock.sources)
law = ProjectioningLaw.read(phase)
{:error, law_refusal} = ProjectioningLaw.require_integrated(law)
stock_harbor = AtRestHarbor.read(stock.sources)
[seam | _] = hd(CardThreshold.source()["seam"]["halfSections"])["path"]
seat = AtRestBodilySection.read().seat
tongue = AnchoredProjectioning.tongue(seam, seat)
phase_context = BoundedStageOne.context(build, stock.scene.geometry_revision, "detached phase", %{turn: 0}, CardMotor.initial())
phase_packet = %{"revision" => build, "geometry_revision" => stock.scene.geometry_revision,
  "owner_scope" => phase_context.owner_scope, "turn" => 0, "draft_digest" => phase_context.draft_digest,
  "chart" => "A", "source" => phase.source, "action" => "pending"}
{:ok, %{opened: false} = pending_phase} = BoundedStageOne.read(phase_packet, phase_context, %{phase: phase})
{:error, :stale_revision} = BoundedStageOne.read(Map.put(phase_packet, "revision", "stale"), phase_context, %{phase: phase})
trials = ProjectioningLaw.horn_trials()

issue = fn cards, bearing, holding ->
  proposal = FurnishingSurface.ordinary_proposal(cards, bearing)
  params = %{"holding" => holding, "bearing" => bearing, "token" => FurnishingSurface.token(cards, proposal)}
  {:error, _} = CardMotor.command(cards, :tf, "surface_open", params)
  {:ok, issued} = CardMotor.command(cards, :ft, "surface_open", params)
  {:error, _} = CardMotor.command(issued, :ft, "surface_open", params)
  issued
end

draft = fn cards, text, turn ->
  {:ok, typed} = CardMotor.command(cards, :ft, "ordinary_text", %{"text" => text, "turn" => Integer.to_string(turn)})
  {:ok, table} = CardMotor.command(typed, :ft, "ordinary_square", %{"index" => 3})
  table
end

scenario = fn holding ->
  {:ok, seated} = CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => holding})
  first = draft.(seated, "THIS ONE MACHINE FOUR EVERY ONE", 0)
  issued = issue.(first, FurnishingSurface.ordinary_proposal(first)["bearing"], holding)
  preceding = TheatreStanding.current_turn(issued)
  latest_draft = draft.(issued, "THIS ONE MACHINE FOR EVERY ONE", 1)
  true = TheatreStanding.current_turn(latest_draft) == preceding
  successor = issue.(latest_draft, preceding["bearing"] - 1.25, holding)
  turn = TheatreStanding.current_turn(successor)
  nil = TerminalBearinging.between("a different synthetic Holding", preceding, turn)
  true = Enum.find(successor["versions"], &(&1["id"] == issued["piece"]["id"])) == issued["piece"]

  source = UpstandingRegarding.source(successor, ResponsiveApproach.initial())
  idle = UpstandingRegarding.initial()
  start = UpstandingRegarding.read(source, idle)
  params = %{"token" => source["token"], "delta" => 12}
  grip = UpstandingRegarding.apply(source, idle, "grip", params)
  viewed = UpstandingRegarding.read(source, grip)
  "B" = viewed["face"]
  "A" = start["face"]
  true = start["identity"] == viewed["identity"]
  true = start["identity"]["turn"] == 2
  released = UpstandingRegarding.apply(source, grip, "return", params)
  finish = UpstandingRegarding.read(source, released)
  true = Map.take(start, ~w(identity face viewerYaw pin table crossing)) == Map.take(finish, ~w(identity face viewerYaw pin table crossing))
  {:error, onward} = HelicalNext.onward(successor)
  extension = AnchoredProjectioning.append(turn)
  term = TerminalBearinging.read(successor)
  before = TheatreStanding.current_turn(issued)
  previous_turns = issued["traversaling_purchase"]["turns"]
  current_turns = successor["traversaling_purchase"]["turns"]

  turns =
    for [cards, current] <- [[issued, before], [successor, turn]] do
      road = current["reciprocalSuccession"]["road"]

      %{
        turn: current["index"], authored: cards["piece"]["text"], piece: cards["piece"]["id"],
        holding: get_in(cards, ["traversaling_purchase", "ship"]),
        origin: current["origin"], bearing: current["bearing"], prior: current["preceding"],
        road: Map.take(road, ~w(identity registration interval chord developed)),
        seventh: Enum.map([0,0.5,1], fn fraction ->
          Map.put(AnchoredProjectioning.lettering_chart(road["path"], fraction), "fraction", fraction)
        end),
        collar: Map.new(["A","B"], &{&1, CollarRegistration.acquired(current_turns, current, &1)}),
        purchase: get_in(current, ["succession", "purchase"]),
        file_tail: get_in(cards, ["piece", "furnishing", "tail"])
      }
    end

  %{
    turns: turns, earlier_retained: true, reverse_writer_refused: true,
    cloth_succession: CollarRegistration.succession(previous_turns, preceding, turn["plane"], turn["succession"]["pin"]),
    foreign_holding_refused: true, duplicate_refused: true, extension: extension,
    exact_return: true, entered: Map.take(start, ~w(identity face viewerYaw pin)),
    regarded: Map.take(viewed, ~w(identity face viewerYaw pin)),
    returned: Map.take(finish, ~w(identity face viewerYaw pin)),
    terminal: Map.take(term, [:terminal, :head, :mounted_terminal, :landing_receipt, :terminal_address, :head_address, :charts]),
    footings: AtRestFootings.read(successor).footings |> Enum.map(&Map.take(&1, [:id, :station, :acquired])),
    onward_refusal: onward
  }
end

first = scenario.("isolated groundward Holding A")
second = scenario.("isolated groundward Holding B")
true = Enum.map(first.turns, & &1.origin) == Enum.map(second.turns, & &1.origin)
true = first.entered["identity"]["holding"] != second.entered["identity"]["holding"]

charts =
  for chart <- ["A", "B"], into: %{} do
    {:ok, horn} = ProjectioningLaw.horn_regarding(trials, phase, CardMotor.initial(), chart, %{"ship" => "approaching", "hand" => 1})
    {:error, refusal} = ProjectioningLaw.horn_release(phase, %{"receiver" => phase.receiver, "ship" => "approaching", "hand" => 1})
    p = &CardRelationings.point(&1, chart)

    {chart, %{
      groundward: TwoZeroLocalities.read("computering", chart, nil),
      origins: TwoZeroLocalities.read("origins", chart, nil),
      valve: ClaspedSections.seat_pan([3.18, 1.04, -3.02], chart),
      table: Map.take(ClaspedSections.table(chart), [:center, :cob, :cob_up, :bore, :rim_margin, :bore_exclusion]),
      out_axis: ClaspedSections.vector(Computatorium.axes().out, chart),
      floor_route: Enum.map(ClaspedSections.gallery_passage(), p),
      horn: %{receiver: horn.receiving, steering: horn.steering_column, release_refusal: refusal}
    }}
  end

reliable = ProjectioningLaw.catalogue(InscriptionResolution.letters())
empty_n18 = List.update_at(InscriptionResolution.letters(), 17, &put_in(&1, ["samples", Access.at(4), "purchase"], 1000))
true = reliable == ProjectioningLaw.catalogue(empty_n18)
traced = Map.new(trials, fn {hand, trial} ->
  endpoints = [hd(trial.trace), List.last(trial.trace)]
  {hand, %{poses: endpoints, appointed_hand: trial.appointed_hand, clearance: trial.clearance}}
end)

IO.puts(Jason.encode!(%{
  build: build, digest: stock.scene.geometry_revision, detached: [first, second], charts: charts,
  body: AtRestBodilySection.read(),
  footing: ClaspedSections.footing(),
  reliable_six: tongue, here_and_staging: Map.take(ProjectioningManifold.reliable(), ~w(here seam staging)),
  pending_phase: pending_phase,
  valve: Map.take(ClaspedSections.valve(), [:references, :interval, :route, :installed_actuation, :native_margin, :relieved_margin]),
  course: Map.take(ClaspedSections.course("A"), [:sections, :profile, :leading_toe, :trailing_toe, :bridge_supported]),
  half: AtRestTableGauge.signed_half(),
  prepared_upstanding: Map.take(UpstandingRegarding.prepared(), ~w(source upByOne translation stageSignedDepths)),
  phase: Map.take(phase, [:opened_yt_toward_yt, :margin, :closed_eye, :closed_light, :aimed_eye, :aimed_light]),
  harbor: ProjectioningLaw.harbor_mouthing(stock_harbor, phase, CardMotor.initial()),
  law: %{read: law, refusal: law_refusal, catalogue_mutation_passes: true, prepared_horn_hands: traced}
}, pretty: true))
