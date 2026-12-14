# Run against the compiled exact candidate with its ebin paths and no service.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  ResponsiveApproach,
  UpstandingRegarding
}

cards =
  Enum.reduce([
    {"ordinary_aboard", %{}},
    {"ordinary_text", %{"text" => "G", "turn" => "0"}},
    {"ordinary_square", %{"index" => 3}}
  ], CardMotor.initial(), fn {operation, data}, cards ->
    {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "test"))
    next
  end)

# Existing in-memory fixture acquisition provides the exact historical origin for both regards.
# The subsequent A/B and Return operations below do not make a second material transition.
token = FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards))
{:ok, acquired} =
  CardMotor.command(cards, :ft, "surface_open", %{"holding" => "test", "token" => token})

approach = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
source = UpstandingRegarding.source(acquired, approach)
initial = UpstandingRegarding.initial()
baseline = UpstandingRegarding.read(source, initial)
grip = UpstandingRegarding.apply(source, initial, "grip", %{"token" => source["token"]})
reading_b = UpstandingRegarding.read(source, grip)
face_a = UpstandingRegarding.apply(source, grip, "face", %{"face" => "A"})
reading_a = UpstandingRegarding.read(source, face_a)
returned = UpstandingRegarding.apply(source, grip, "return", %{})
returned_read = UpstandingRegarding.read(source, returned)
exact_return = Map.delete(returned_read, "events") == Map.delete(baseline, "events")

normal_a = get_in(reading_a, ["ribbonOrientation", "comparisonMark", "normal"])
normal_b = get_in(reading_b, ["ribbonOrientation", "comparisonMark", "normal"])
display_normal_b = get_in(reading_b, ["ribbonOrientation", "originating", "normal"])
mark_a = get_in(reading_a, ["ribbonOrientation", "comparisonMark", "points"])
mark_b = get_in(reading_b, ["ribbonOrientation", "comparisonMark", "points"])
vector_b = fn vector ->
  Enum.zip_with(CardRelationings.point(vector, "B"), CardRelationings.point([0, 0, 0], "B"), &Kernel.-/2)
end

true = reading_a["face"] == "A" and reading_b["face"] == "B"
true = reading_a["identity"] == reading_b["identity"]
true = reading_a["material"] == reading_b["material"] and mark_a == mark_b and normal_a == normal_b
true = display_normal_b == vector_b.(get_in(reading_a, ["ribbonOrientation", "originating", "normal"]))
true = reading_b["crossing"]["presented"] ==
  Enum.map(reading_a["crossing"]["presented"], &CardRelationings.point(&1, "B"))
true = reading_a["crossing"]["materialHits"] == reading_b["crossing"]["materialHits"]
true = exact_return

mark = reading_b["ribbonOrientation"]["historicalG"]
true = get_in(mark, ["positive", "endToes"]) == get_in(mark, ["negative", "endToes"])
true = get_in(mark, ["positive", "marker"]) != get_in(mark, ["negative", "marker"])

summary = %{
  executable: "084afdb9f545beb247f885b502ff6d2ea52ad1e9",
  scope: "In-memory acquired fixture, no persistent writer or release",
  fixtureTurn: reading_a["identity"]["turn"],
  electedAddress: reading_a["identity"]["address"],
  sameIdentity: true,
  exactReturnExceptAppendOnlyRegardEvents: exact_return,
  regardEvents: returned_read["events"],
  faces: %{a: reading_a["crossing"]["presented"], b: reading_b["crossing"]["presented"]},
  originatingSample: %{samePoints: mark_a == mark_b, sameNormal: normal_a == normal_b,
    firstPoint: hd(mark_a), rawNormal: normal_a, displayedSectionNormalB: display_normal_b},
  inverseResidual: reading_b["inverseResidual"],
  nativeMaterialHitUnchanged: true,
  historicalOppositeMidpointsDistinct: true,
  historicalEndpointToesEqual: true
}

IO.puts(Jason.encode!(summary, pretty: true))
