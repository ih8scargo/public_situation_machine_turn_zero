# Run at exact native d6e37b6 with MIX_ENV=test mix run --no-start.
# Pure in-memory card state. No server, Repo, files, or Holding operations.
alias PublicSituationMachineTurnZero.Architecture.{CardMotor, FurnishingSurface, TheatreStanding}

revision = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^revision = String.trim(head)

regard = fn cards, data ->
  CardMotor.command(
    cards,
    :ft,
    "ordinary_regarding",
    Map.put(data, "occasion", FurnishingSurface.ordinary_occasion(cards))
  )
end

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

draft = "Synthetic Road"
{:ok, cards} = FurnishingSurface.ordinary_draft(cards, %{"text" => draft, "turn" => "0"})
point = %{"action" => "point", "along" => 0, "pivot" => 9, "address" => [0.2, 0.1]}
{:ok, pointed} = regard.(cards, point)
{:ok, second} = regard.(pointed, %{point | "along" => 1})

{:ok, authored} =
  FurnishingSurface.ordinary_draft(second, %{"text" => "Synthetic Road II", "turn" => "0"})

{:ok, left} = regard.(authored, %{point | "along" => -1})
{:ok, frozen_left} = regard.(left, %{"action" => "freeze", "slot" => "five"})
{:ok, right} = regard.(frozen_left, %{point | "along" => 1})
{:ok, frozen_both} = regard.(right, %{"action" => "freeze", "slot" => "two"})
{:ok, clasped} = regard.(frozen_both, %{"action" => "clasp"})
before = FurnishingSurface.read(clasped)
before_proposal = FurnishingSurface.ordinary_proposal(clasped)
before_occasion = FurnishingSurface.ordinary_occasion(clasped)

{:ok, returned} = regard.(clasped, %{"action" => "return"})
after_return = FurnishingSurface.read(returned)
after_proposal = FurnishingSurface.ordinary_proposal(returned)
after_occasion = FurnishingSurface.ordinary_occasion(returned)

true = before["text"] == after_return["text"]
true = before["draftRegion"] == after_return["draftRegion"]
true = before["regardings"] == after_return["regardings"]
true = is_map(before_proposal["opticalPurchase"])
nil = after_proposal["opticalPurchase"]
[_, _] = before["clasp"]
nil = after_return["clasp"]
nil = TheatreStanding.current_turn(clasped)
nil = TheatreStanding.current_turn(returned)

{:error, _} =
  CardMotor.command(returned, :ft, "ordinary_regarding", %{
    "action" => "clasp",
    "occasion" => before_occasion
  })

IO.puts(
  Jason.encode!(
    %{
      revision: revision,
      scope:
        "Native ordinary_regarding return on a synthetic draft with a live prospect and two frozen Regardings",
      before: %{
        text: before["text"],
        pocket: before_proposal["pocket"],
        optical_purchase: is_map(before_proposal["opticalPurchase"]),
        frozen_slots: Enum.sort(Map.keys(before["regardings"])),
        clasp: length(before["clasp"]),
        material_turn: TheatreStanding.current_turn(clasped)
      },
      after: %{
        text: after_return["text"],
        pocket: after_proposal["pocket"],
        optical_purchase: is_map(after_proposal["opticalPurchase"]),
        frozen_slots: Enum.sort(Map.keys(after_return["regardings"])),
        clasp: after_return["clasp"],
        material_turn: TheatreStanding.current_turn(returned)
      },
      retained_authored_region: before["draftRegion"] == after_return["draftRegion"],
      retained_exact_frozen_regardings: before["regardings"] == after_return["regardings"],
      occasion_changed: before_occasion != after_occasion,
      stale_clasp_refused: true,
      scope_limits:
        "No signed Bar staging, new RE-CLASPING operator, browser gesture or mounted passage was exercised."
    },
    pretty: true
  )
)
