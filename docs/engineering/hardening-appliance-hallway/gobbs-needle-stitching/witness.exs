# The CR-143 fixture asserts the private synthetic profile before any write.
{_, fixture} = Code.eval_file("test/browser/cr143_fixture.exs")

alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestRestep,
  AtRestStorybooking,
  CardRelationings,
  CollarRegistration,
  FurnishingSurface,
  TheatreStanding
}

pair = Keyword.fetch!(fixture, :pair)
owner = Keyword.fetch!(fixture, :profile)
holding = pair[:holding]
cards = pair[:cards]
first = cards.(owner)
%{"index" => 1, "reciprocalSuccession" => prior} = old = TheatreStanding.current_turn(first)

{:error, _} = Fixture.event(owner.token, "appoint_needle_from", %{"preceding" => 0})
^first = cards.(owner)
{:ok, _} = Fixture.event(owner.token, "appoint_needle_from", %{"preceding" => 1})
appointed = cards.(owner)
purchase = appointed["needle_from"]

{:ok, _, file} = Grounding.ordinary_resources(owner.token, holding, ["garden"], "garden-notes", 0)

{:ok, _} =
  Fixture.event(owner.token, "ordinary_text", %{
    "turn" => "1",
    "text" => "Retained Needle · continuing signed synthetic String",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

draft = cards.(owner)
^old = TheatreStanding.current_turn(draft)
true = draft["piece"]["head"] == first["piece"]["head"]
false = FurnishingSurface.ordinary_proposal(draft)["draftDigest"] == prior["revision"]
{:ok, lock} = AtRestRestep.lock(owner.token, draft, holding)
staged = cards.(owner)
^old = TheatreStanding.current_turn(staged)

sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
{:error, _} = AtRestRestep.sweep(owner.token, staged, holding, lock, %{sweep | "face" => "B"})
^staged = cards.(owner)

{:ok, _} = AtRestRestep.sweep(owner.token, staged, holding, lock, sweep)
afterward = cards.(owner)

%{"index" => 2, "reciprocalSuccession" => receipt} =
  turn = TheatreStanding.current_turn(afterward)

{:error, _} = AtRestRestep.sweep(owner.token, afterward, holding, lock, sweep)
^afterward = cards.(owner)

true = AcquiredTail.valid?(afterward, turn)
true = turn["aperture"] == old["aperture"] and turn["bearing"] == old["bearing"]
true = turn["index"] == old["index"] + 1 and receipt["revision"] != prior["revision"]
true = afterward["piece"]["head"] != first["piece"]["head"]

true =
  receipt["headTail"]["head"]["authoredPredecessor"] == prior["ribbonSection"]["authoredHead"]

true = receipt["authoredHead"]["identity"] == hd(receipt["authoredMarks"]["marks"])["identity"]
true = receipt["authoredHead"]["material"] == afterward["piece"]["id"]

needle = receipt["needleFrom"]
true = needle["appointment"] == purchase and needle["occasion"] == appointed["sequence"]
true = needle["pinning"] == prior["headTail"]["tail"]["point"]
true = needle["pinning"] == turn["succession"]["pin"]
nil = needle["fittedContact"]

[a, b] =
  for chart <- ~w(A B) do
    %{current: _current, previous: previous, pin: pin} = AcquiredTail.read(afterward, chart)
    true = pin == previous.tail and pin == CardRelationings.point(needle["pinning"], chart)
    %{reference: _, mounting: nil, release: nil} = AtRestStorybooking.cob(afterward, chart)
    chart
  end

collar = CollarRegistration.acquired(afterward["traversaling_purchase"]["turns"], turn, a)
true = is_map(collar)

File.write!(
  System.fetch_env!("PSM_NEEDLE_EVIDENCE"),
  Jason.encode!(
    %{
      build: System.fetch_env!("THIRTIETH_EXPECT_BUILD"),
      charts: [a, b],
      turn: turn["index"],
      priorTurn: old["index"],
      sameBearing: turn["bearing"],
      opening: get_in(turn, ~w(succession tunnel openedAt)),
      pocket: turn["aperture"],
      pocketNeedle: purchase["reference"],
      pinning: needle["pinning"],
      pinningB: needle["pinningB"],
      offsetA: needle["referenceToPinning"],
      fittedContact: needle["fittedContact"],
      capturedAuthoredHead: receipt["authoredHead"]["address"] == 1,
      collarXtTowardYt: collar["xtTowardYt"],
      collarYtTowardYt: collar["ytTowardYt"],
      priorHeadRetained: true,
      sameRoadTail: true,
      oppositeSweepRefused: true,
      repeatedSweepRefused: true,
      staleNeedleRefused: true
    },
    pretty: true
  ) <> "\n"
)
