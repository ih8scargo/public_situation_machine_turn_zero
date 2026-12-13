# Run with exact compiled application modules. This fixture starts no Repo.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestOnOn,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  OperativeAtRest,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  SituatedCamera,
  TerminalBearinging,
  TheatreStanding
}

build = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
stock = OperativeAtRest.prepare(build)
reference = Computatorium.reference()
native = ProjectioningManifold.reliable()
instrument = AtRestOnOn.instrument(stock.sources)
harbor = AtRestHarbor.read(stock.sources).harbor
phase = BoundedStageOne.phase_registration(stock.sources)

phrases = ["THIS ONE MACHINE FOUR EVERY ONE", "THIS ONE MACHINE FOR EVERY ONE"]
[longer, shorter] = phrases
holding = "Bill synthetic Letter Bar review"
input = %{"holding" => holding}

command = fn cards, name, args ->
  {:ok, next} = CardMotor.command(cards, :ft, name, args)
  next
end

initial = CardMotor.initial()
here = ResponsiveApproach.initial()
seated = command.(initial, "ordinary_aboard", input)

draft = fn cards, phrase, index ->
  cards =
    command.(cards, "ordinary_text", %{"text" => phrase, "turn" => Integer.to_string(index)})

  command.(cards, "ordinary_square", %{"index" => 3})
end

issue = fn cards, bearing ->
  prop = FurnishingSurface.ordinary_proposal(cards, bearing)

  step =
    Map.merge(input, %{"token" => FurnishingSurface.token(cards, prop), "bearing" => bearing})

  {command.(cards, "surface_open", step), step}
end

prepared = draft.(seated, longer, 0)
{turn1, step1} = issue.(prepared, FurnishingSurface.ordinary_proposal(prepared)["bearing"])
prior = TheatreStanding.current_turn(turn1)
%{"index" => 1} = prior
%{"text" => ^longer} = turn1["piece"]
{:error, _} = CardMotor.command(turn1, :ft, "surface_open", step1)

pending = draft.(turn1, shorter, 1)
true = pending["piece"] == turn1["piece"]
true = TheatreStanding.current_turn(pending) == prior
bearing = prior["bearing"] - 1.25
{turn2, step2} = issue.(pending, bearing)
later = TheatreStanding.current_turn(turn2)
%{"index" => 2} = later
%{"text" => ^shorter} = turn2["piece"]
true = Enum.find(turn2["versions"], &(&1["id"] == turn1["piece"]["id"])) == turn1["piece"]
true = hd(turn2["traversaling_purchase"]["turns"]) == prior
{:error, _} = CardMotor.command(turn2, :ft, "surface_open", step2)
nil = TerminalBearinging.between("alternate Holding", prior, later)
%{mounted_terminal: nil, landing_receipt: nil} = transfer = TerminalBearinging.read(turn2)

rows =
  Enum.map([turn1, turn2], fn cards ->
    turn = TheatreStanding.current_turn(cards)
    app = turn["reciprocalSuccession"]
    p = FurnishingSurface.ordinary_proposal(cards)
    t = app["road"]

    %{
      turn: turn["index"],
      authored_text: cards["piece"]["text"],
      piece: cards["piece"]["id"],
      source: app["material"],
      revision: app["revision"],
      predecessor: app["predecessor"],
      receiving: Map.take(turn, ~w(aperture address origin precedingOrigin bearing)),
      road:
        Map.take(
          t,
          ~w(identity registration interval path from toward developed chord bearing receivingFrame fromFrame)
        ),
      prospective_road:
        Map.take(FurnishingSurface.road_interval(p), ~w(path developed chord registration)),
      head_tail: Map.take(cards["piece"]["furnishing"] || %{}, ~w(head tail)),
      reservation: cards["reservation"],
      groundward_track: CardMotor.groundward_track(cards, %{"id" => "synthetic-folder"}),
      acquired: Map.take(app, ~w(headTail needles conJointing)),
      protected_pin: get_in(cards, ["piece", "furnishing", "tail", "actualPinning"])
    }
  end)

letters = InscriptionResolution.letters()
true = length(letters) == 25

changed =
  List.update_at(letters, 17, fn letter ->
    put_in(letter, ["samples", Access.at(4), "purchase"], 1000)
  end)

true = ProjectioningLaw.catalogue(changed) == ProjectioningLaw.catalogue(letters)
%{refusal: _} = ProjectioningLaw.catalogue(Enum.reverse(letters))
{:error, refusal} = ProjectioningLaw.require_integrated(ProjectioningLaw.read(phase))
helix = HelicalNext.reference()

read_basis = fn chart ->
  h = HelicalNext.regarding(helix, chart)

  %{
    step: h.station_step,
    same_ordinal_pitch: h.next_pitch,
    fixed_eye: h.fixed_eye,
    stations: Enum.map([0, 8, 16], &Enum.at(h.stations, &1))
  }
end

IO.puts(
  Jason.encode!(
    %{
      build: build,
      geometry: stock.scene.geometry_revision,
      formal_surfaces: Map.take(native, ~w(here monitor staging seam)),
      ordinary: Map.take(instrument, [:from_here, :bar, :piton, :crossing, :eye, :light]),
      wall: harbor.four,
      structural_five: harbor.r59,
      table_camera: reference.camera,
      table_half: AtRestTableGauge.signed_half(),
      prepared_bellows: AtRestHarbor.read(stock.sources).bellows,
      source_literals: phrases,
      invalidity: %{geometry_references_moved: false, acquired_material_passage: false},
      situated: Enum.map(["A", "B"], &SituatedCamera.read(reference, here, &1)),
      phase: Map.take(phase, [:margin, :opened_yt_toward_yt]),
      helix: %{a: read_basis.("A"), b: read_basis.("B"), source: helix.source},
      native_letters: letters,
      catalogue_interior_negative: "unchanged endpoints allow altered interior",
      integrated_refusals: refusal,
      pretend_turns: rows,
      terminal_chain: transfer,
      invariant: %{
        prior_piece_retained: true,
        duplicate_or_stale_refused: true,
        foreign_holding_refused: true
      },
      reciprocal_origin_control: CardRelationings.point([3, 1.63, -3], "B")
    },
    pretty: true
  )
)
