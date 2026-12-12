defmodule PublicSituationMachineTurnZero.Architecture.AtRestSensory do
  @moduledoc "The ordinary signed Table and shared display phase through the inherited sensory producers."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStringing,
    FurnishingSurface,
    SensoryRegarding,
    SeventhReference,
    TheatreStanding
  }

  def table(cards, holding, boundary) do
    if AtRestStringing.authorized?(cards, holding) do
      draft = FurnishingSurface.read(cards)
      table = draft["workingTable"] || FurnishingSurface.ordinary_table(cards)
      comparison = SeventhReference.table_comparison(cards, %{"workingTable" => table})
      contour = SensoryRegarding.table_plane(%{"table" => comparison})
      source = comparison["panelComparison"]["source"]
      token = FurnishingSurface.digest(:erlang.term_to_binary({boundary, contour["id"], source}))

      {:ok,
       %{
         "referenceRevision" => source,
         "table" => contour,
         "token" => token,
         "context" => %{
           "draftDigest" => FurnishingSurface.digest(draft["text"]),
           "pocket" => get_in(cards, ["pocket", "key"]),
           "turn" => (TheatreStanding.current_turn(cards) || %{})["index"] || 0
         },
         "native" => Enum.take(comparison["panelComparison"]["forward"], 4)
       }}
    else
      {:error, "Recover the current Holding and signed Pocketing before taking Table Purchase."}
    end
  end

  def lift(table, params) do
    outcome = SensoryRegarding.elect(SensoryRegarding.initial(), table, "vector", params)

    case outcome.vector do
      %{} = vector -> {:ok, vector}
      nil -> {:error, outcome.last["refusal"]}
    end
  end

  def phase(census, cell, cards) do
    current = TheatreStanding.current_turn(cards)
    source = current && get_in(current, ["reciprocalSuccession", "road"])
    SensoryRegarding.display_phase(census, cell, %{"acquired" => %{"road" => source}}, false)
  end
end
