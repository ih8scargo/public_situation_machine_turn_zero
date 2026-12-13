# Exact compiled fixture. No Repo, persistent Holding, Cabinet or live service.
alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  CardMotor,
  CardThreshold,
  Computatorium,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  ResponsiveApproach,
  SituatedCamera,
  TerminalBearinging,
  TheatreStanding,
  TraversalingPurchase
}

build = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(revision)

holding = "Bill synthetic Letter Bar review"
command = fn cards, name, data ->
  {:ok, next} = CardMotor.command(cards, :ft, name, data)
  next
end

draft = fn cards, text, turn ->
  cards
  |> command.("ordinary_text", %{"text" => text, "turn" => Integer.to_string(turn)})
  |> command.("ordinary_square", %{"index" => 3})
end

open = fn cards, bearing ->
  proposal = FurnishingSurface.ordinary_proposal(cards, bearing)
  data = %{"holding" => holding, "bearing" => bearing, "token" => FurnishingSurface.token(cards, proposal)}
  {command.(cards, "surface_open", data), data}
end

seated = command.(CardMotor.initial(), "ordinary_aboard", %{"holding" => holding})
first = draft.(seated, "THIS ONE MACHINE FOUR EVERY ONE", 0)
{issued, initial_token} = open.(first, FurnishingSurface.ordinary_proposal(first)["bearing"])
preceding = TheatreStanding.current_turn(issued)
pending = draft.(issued, "THIS ONE MACHINE FOR EVERY ONE", 1)

preview =
  for index <- 0..4 do
    data = %{"occasion" => FurnishingSurface.ordinary_occasion(pending), "action" => "interpolate", "index" => index}
    {:ok, previewed} = FurnishingSurface.ordinary_regarding(pending, data)
    true = previewed["piece"] == issued["piece"]
    true = TheatreStanding.current_turn(previewed) == preceding
    {:error, _} = FurnishingSurface.ordinary_regarding(previewed, data)
    current = FurnishingSurface.ordinary_proposal(previewed)["ordinaryInterpolation"]
    %{"index" => index, "fraction" => current["fraction"], "revision" => current["revision"], "turn" => current["turn"]}
  end

{successor, token} = open.(pending, preceding["bearing"] - 1.25)
turn = TheatreStanding.current_turn(successor)
{:error, _} = CardMotor.command(issued, :ft, "surface_open", initial_token)
{:error, _} = CardMotor.command(successor, :ft, "surface_open", token)
nil = TerminalBearinging.between("foreign holding", preceding, turn)
%{mounted_terminal: nil, landing_receipt: nil} = transfer = TerminalBearinging.read(successor)
true = Enum.find(successor["versions"], &(&1["id"] == issued["piece"]["id"])) == issued["piece"]
active = turn["reciprocalSuccession"]

pocket = hd(CardThreshold.source()["pockets"])
charts =
  for chart <- ["A", "B"], into: %{} do
    optics = EmbodiedRegarding.receiving(pocket, [0, 0], 0, chart)
    true = optics["directedReceiving"]
    false = optics["monitorThrough"]

    {chart,
     %{
       pose: Map.take(EmbodiedRegarding.read(0, "monitorPlane", nil, chart), ~w(seat sacral axis hips hipSections eye)),
       prepared: Map.take(optics, ~w(target eye projection includedAngle directedReceiving monitorThrough monitorObstruction)),
       camera: SituatedCamera.read(Computatorium.reference(), ResponsiveApproach.initial(), chart)
     }}
  end

IO.puts(
  Jason.encode!(
    %{
      exe: build,
      charts: charts,
      interpolation: preview,
      appointed_succession: Map.take(turn, ~w(index preceding aperture address origin bearing succession)),
      previous_plane: Map.take(preceding["plane"], ~w(center basis bearing)),
      next_plane: Map.take(turn["plane"], ~w(center basis bearing)),
      re_step_purchase: ConstitutionalAlignment.purchase(preceding, turn["plane"]),
      extension: AnchoredProjectioning.append(turn),
      consumed_material_course: Map.take(TraversalingPurchase.material_course(successor), ~w(extension turn address reference actualPinning receipt)),
      actual_receipt: Map.take(active, ~w(turn material revision holding predecessor road headTail needles)),
      file_tail: get_in(successor, ["piece", "furnishing", "tail"]),
      groundward_track: CardMotor.groundward_track(successor, %{"id" => "synthetic-folder"}),
      terminal: transfer,
      controls: %{prior_piece_retained: true, stale_and_duplicate_refused: true, foreign_holding_refused: true}
    },
    pretty: true
  )
)
