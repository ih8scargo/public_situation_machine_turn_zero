# Run with MIX_ENV=test mix run --no-start witness.exs EARLINE_WITNESS.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestStorybooking,
  CardMotor,
  FurnishingSurface,
  ResponsiveApproach,
  TheatreStanding
}

{_, binding} = Code.eval_file(hd(System.argv()))
cards = Keyword.fetch!(binding, :sixth)
turn = TheatreStanding.current_turn(cards)
holding = turn["ship"]

assert_fixed = fn current ->
  true = TheatreStanding.current_turn(current) == turn
  true = current["piece"] == cards["piece"]
end

for {side, role} <- [{"A", :ft}, {"B", :tf}] do
  compare = AtRestStorybooking.following(cards, side)
  {:ok, ref} = CardMotor.command(cards, role, "re_reference", %{"holding" => holding})
  assert_fixed.(ref)
  true = AtRestStorybooking.following(ref, side) == compare
  {:ok, returned} = CardMotor.command(ref, role, "return_reference", %{"holding" => holding})
  assert_fixed.(returned)

  true =
    Map.drop(returned["views"][side], ["reference_return"]) ==
      Map.drop(cards["views"][side], ["reference_return"])
end

pose = ResponsiveApproach.restore(get_in(cards, ~w(native A)))
tilted = ResponsiveApproach.command(pose, "tip-table", %{"delta" => 12})
changed = put_in(cards, ~w(native A), tilted)
a = AtRestStorybooking.following(cards, "A")
trial = AtRestStorybooking.following(changed, "A")
true = trial.pivot == a.pivot and trial.fifth == a.fifth and trial.table != a.table
assert_fixed.(changed)

{:error, stale} =
  CardMotor.command(cards, :ft, "ordinary_regarding", %{
    "occasion" => "stale",
    "action" => "point",
    "pivot" => 30,
    "along" => 0,
    "holding" => holding
  })

{:error, miss} =
  CardMotor.command(cards, :ft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(cards),
    "action" => "pretend-miss",
    "holding" => holding
  })

IO.inspect(
  %{
    re_reference: ["A", "B"],
    unchanged_turn: turn["index"],
    pivot: a.pivot,
    tilt: trial.degrees,
    stale: stale,
    pretend_miss: miss
  },
  label: "Probe"
)

{:error, nil_holding} =
  CardMotor.command(cards, :ft, "surface_extent", %{
    "axis" => "up",
    "pair" => "across-out",
    "value" => 0.25,
    "holding" => "foreign synthetic holding"
  })

signed =
  CardMotor.command(cards, :ft, "surface_extent", %{
    "axis" => "up",
    "pair" => "across-out",
    "value" => 0.25,
    "holding" => holding
  })

true = match?({:error, _}, signed)
IO.inspect(%{foreign: nil_holding, ordinary_holding_refused: signed}, label: "Scope")

{:ok, prospective} =
  CardMotor.command(cards, :ft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(cards),
    "action" => "point",
    "along" => 0,
    "pivot" => 30,
    "holding" => holding
  })

assert_fixed.(prospective)
30 = FurnishingSurface.read(prospective)["prospect"]["pivot"]

{:ok, cleared} =
  CardMotor.command(prospective, :ft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(prospective),
    "action" => "return",
    "holding" => holding
  })

assert_fixed.(cleared)
nil = FurnishingSurface.read(cleared)["prospect"]

IO.puts(
  "The 30-degree synthetic ordinary prospect cleared on Return with the exact signed TURN and piece intact."
)
