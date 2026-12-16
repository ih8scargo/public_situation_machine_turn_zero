# CR-143 verifies synthetic launch and private database authority before its first write.
{_, fixture} = Code.eval_file("test/browser/cr143_fixture.exs")
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestRestep,
  CardRelationings,
  FurnishingSurface,
  RetainedFifth,
  TheatreStanding
}

pair = Keyword.fetch!(fixture, :pair)
owner = Keyword.fetch!(fixture, :profile)
holding = pair[:holding]
cards = fn -> pair[:cards].(owner) end
turn = fn -> TheatreStanding.current_turn(cards.()) end

ordinary = fn operation, data ->
  old = cards.()

  Grounding.card_event(
    owner.token,
    :ft,
    operation,
    Map.merge(data, %{"expected_sequence" => old["sequence"], "expected_holding" => holding}),
    old
  )
end

draft = fn number, text ->
  {:ok, _, file} =
    Grounding.ordinary_resources(owner.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    ordinary.("ordinary_text", %{
      "turn" => to_string(number),
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })
end

lock = fn ->
  {:ok, lock} = AtRestRestep.lock(owner.token, cards.(), holding)
  lock
end

sweep = fn lock, face ->
  AtRestRestep.sweep(owner.token, cards.(), holding, lock, %{
    "token" => lock.token,
    "face" => face,
    "from" => [300, 0],
    "toward" => [300, 54]
  })
end

%{"index" => 1, "reciprocalSuccession" => first_receipt} = first = turn.()
fifth = first_receipt["fifth"]["purchase"]
true = first_receipt["fifth"]["phase"] == "confirmed"
true = fifth["inaugural"] == first_receipt["firstXt"]["origin"]

{:ok, _} = ordinary.("re_reference", %{"face" => "A"})
^first = turn.()

[%{"operation" => "re_reference", "reading" => %{"fifth" => %{"opening" => 1}}} | _] =
  cards.()["events"]

{:ok, _} = ordinary.("return_reference", %{"face" => "A"})
^first = turn.()

{:error, _} = ordinary.("appoint_needle_from", %{"preceding" => 0})
{:ok, _} = ordinary.("appoint_needle_from", %{"preceding" => 1})
draft.(1, "First continued synthetic File")

{:ok, _} = AtRestRestep.regard(owner.token, cards.(), holding, 12)
cancelled_lock = lock.()

%{prepared: %{fifth: %{"phase" => "prospective"}}} =
  AtRestRestep.read(cards.(), holding, cancelled_lock)

^first = turn.()

{:ok, _} =
  ordinary.("ordinary_regarding", %{
    "action" => "return",
    "occasion" => FurnishingSurface.ordinary_occasion(cards.())
  })

{:error, _} = sweep.(cancelled_lock, "A")
^first = turn.()
held_lock = lock.()
staged = cards.()
{:error, _} = sweep.(held_lock, "B")
^staged = cards.()
{:ok, _} = sweep.(held_lock, "A")
held = cards.()
{:error, _} = sweep.(held_lock, "A")
^held = cards.()
%{"index" => 2, "reciprocalSuccession" => held_receipt} = second = turn.()
true = second["bearing"] == first["bearing"]
true = held_receipt["revision"] != first_receipt["revision"]
true = held_receipt["fifth"]["phase"] == "retained"
true = held_receipt["fifth"]["purchase"] == fifth
true = held_receipt["fifth"]["fromHead"] == Map.put(first_receipt["authoredHead"], "turn", 1)
true = held_receipt["fifth"]["tail"] == held_receipt["fifth"]["pinning"]
true = held_receipt["fifth"]["stitching"]["needleFrom"] == held_receipt["needleFrom"]["occasion"]
true = held_receipt["fifth"]["stitching"]["receiving"]["chart"] == "B"

draft.(2, "Elected signed synthetic File")
{:ok, _} = AtRestRestep.regard(owner.token, cards.(), holding, 20)
elected_lock = lock.()
%{prepared: %{fifth: prospective}} = AtRestRestep.read(cards.(), holding, elected_lock)
"prospective" = prospective["phase"]
^second = turn.()

{:ok, _} = sweep.(elected_lock, "A")
%{"index" => 3, "reciprocalSuccession" => elected} = third = turn.()
true = third["bearing"] != second["bearing"]
true = elected["fifth"]["phase"] == "confirmed"
fresh = elected["fifth"]["purchase"]
true = fresh["opening"] == 3
true = fresh["four"] == prospective["four"]
true = fresh["fromHead"] == prospective["fromHead"]
true = elected["pinning"] == held_receipt["fifth"]["tail"]

draft.(3, "Continued synthetic File from elected FIFTH")
{:ok, _} = sweep.(lock.(), "A")
%{"index" => 4, "reciprocalSuccession" => latest} = fourth = turn.()
true = fourth["bearing"] == third["bearing"]
true = latest["fifth"]["phase"] == "retained"
true = latest["fifth"]["purchase"] == fresh
true = latest["fifth"]["tail"] == elected["fifth"]["tail"]
true = latest["headTail"]["tail"] == elected["headTail"]["tail"]
true = AcquiredTail.intact?(cards.())
nil = fresh["fifthPoint"]

a = RetainedFifth.read(cards.(), fourth, "A")
b = RetainedFifth.read(cards.(), fourth, "B")

for key <- ~w(four cloth xtTowardYt ytTowardYt twoTowardThree) do
  true = b.purchase[key] == Enum.map(a.purchase[key], &CardRelationings.point(&1, "B"))
end

true = b.tail == CardRelationings.point(a.tail, "B")

for chart <- ~w(A B) do
  %{current: current, previous: previous} = AcquiredTail.read(cards.(), chart)
  [first | _] = latest["road"]["path"]
  true = current.here == previous.here
  true = current.departure == CardRelationings.point(first, chart)
end

File.write!(
  System.fetch_env!("PSM_FIFTH_EVIDENCE"),
  Jason.encode!(
    %{
      build: System.fetch_env!("THIRTIETH_EXPECT_BUILD"),
      turns: [1, 2, 3, 4],
      openings: [1, 1, 3, 3],
      phases: ["confirmed", "retained", "confirmed", "retained"],
      bearings: Enum.map([first, second, third, fourth], & &1["bearing"]),
      electedPivotDegrees: prospective["regarding"]["pivot"],
      laterRoadDeparture: hd(latest["road"]["path"]),
      laterRoadDeveloped: latest["road"]["developed"],
      heldFirstTail: held_receipt["fifth"]["tail"],
      electedTail: latest["fifth"]["tail"],
      electedPinning: elected["fifth"]["pinning"],
      fourA: a.purchase["four"],
      fourB: b.purchase["four"],
      clothA: a.purchase["cloth"],
      xtTowardYtA: a.purchase["xtTowardYt"],
      ytTowardYtA: a.purchase["ytTowardYt"],
      twoTowardThreeA: a.purchase["twoTowardThree"],
      materialFifthPoint: fresh["fifthPoint"],
      chartControl: "A/B of one signed Holding",
      reReferenceStayedAtTurn: first["index"],
      staleNeedleRefused: true,
      cancelAndStaleSweepRefused: true,
      reciprocalAndRepeatSweepRefused: true,
      signedNeedleAndStitching: true
    },
    pretty: true
  ) <> "\n"
)
