defmodule PublicSituationMachineTurnZero.Architecture.AtRestSensory do
  @moduledoc "The ordinary signed Table and shared display phase through the inherited sensory producer."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStringing,
    FurnishingSurface,
    SensoryRegarding,
    SeventhReference,
    TheatreStanding
  }

  def table(cards, holding, boundary, census, cell) do
    if AtRestStringing.authorized?(cards, holding) do
      {reference, sensory} = read(cards, census, cell)
      contour = sensory["table"]
      comparison = reference["table"]["panelComparison"]

      token =
        FurnishingSurface.digest(:erlang.term_to_binary({boundary, sensory["token"]}))

      {:ok,
       %{
         "referenceRevision" => sensory["referenceRevision"],
         "table" => contour,
         "token" => token,
         "context" => sensory["context"],
         "native" => Enum.take(comparison["forward"], 4)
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
    {_reference, sensory} = read(cards, census, cell)
    sensory["shimmer"]
  end

  defp read(cards, census, cell) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    current = TheatreStanding.current_turn(cards)
    road = FurnishingSurface.road_interval(proposal)

    reference = %{
      "sourceRevision" => "SeventhReference.table_comparison/2",
      "table" => SeventhReference.table_comparison(cards, proposal),
      "prospect" => proposal,
      "acquired" => current && get_in(current, ["reciprocalSuccession", "ribbonSection"]),
      "bar" => %{
        "source" => "FurnishingSurface.road_interval/1",
        "road" => road,
        "coordinate" => 0,
        "degrees" => 0,
        "approaching" => road["path"]
      }
    }

    {reference,
     SensoryRegarding.read(cards, reference, nil, census, cell, SensoryRegarding.initial())}
  end
end
