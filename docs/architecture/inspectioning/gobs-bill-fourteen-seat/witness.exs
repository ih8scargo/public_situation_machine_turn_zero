# Run with MIX_ENV=test mix run --no-start from the native checkpoint.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  ResponsiveApproach,
  SeatedSection,
  TransverseRegarding
}

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "seat-comparison"})

proposal = FurnishingSurface.ordinary_proposal(cards)
regional = FurnishingSurface.ordinary_resolution(proposal, FurnishingSurface.road_registration(proposal))
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
initial = ResponsiveApproach.initial()
limit = TransverseRegarding.limit()

reads =
  for station <- [0, -limit, limit] do
    handle = TransverseRegarding.waistband(Computatorium.reference(), %{initial | bar_scan: station}, proposal)
    SeatedSection.read(cards, proposal, regional, body, handle)
  end

[rest, behind, ahead] = reads

result = %{
  "rest" => rest,
  "opposedHandleComparisons" =>
    Enum.map([behind, ahead], fn reading ->
      Enum.map(reading["wedgings"], &Map.take(&1, ["office", "handleComparison"]))
    end)
}

IO.puts(Jason.encode!(result, pretty: true))
