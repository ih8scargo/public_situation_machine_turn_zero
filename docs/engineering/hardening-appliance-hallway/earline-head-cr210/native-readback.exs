alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCornering, AtRestEmbodiedCob, AtRestMaterialRegard, CardRelationings
}

{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"45e0837b512e430260ade6f780f2e1d4a2a17000" = String.trim(commit)
%{"center" => here} =
  Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))

for chart <- ["A", "B"] do
  sign = &CardRelationings.point(&1, chart)
  center = sign.([0, 0, 0])
  corners = Enum.map([[-2, -2, 0], [2, -2, 0], [2, 2, 0], [-2, 2, 0]], sign)
  stage = %{
    chart: chart,
    center: %{point: center, corners: corners, screen: "synthetic comparison"},
    receiving_here: %{center: sign.(here)},
    path: %{term: "synthetic comparison"},
    registration: "bounded isolated geometry",
    turn: 1
  }

  %{wrist_trial: trial} = AtRestEmbodiedCob.harbor_clip(stage, "center")
  false = trial.appointed
  nil = trial.sleeve_clearance
  true = String.contains?(trial.first_missing, "registered same-owner 1.5 HERE-to-Table Wrist leg")
  true = trial.inverse < 1.0e-9

  wrong_chart = if chart == "A", do: "B", else: "A"
  %{recorded: nil, prepared: nil} =
    AtRestMaterialRegard.read(
      %{}, %{holding: "personal"}, %{chart: chart, turn: 1, registration: stage.registration},
      %{chart: wrong_chart, turn: 1, registration: stage.registration}
    )

  table = AtRestCornering.water_table(chart)
  IO.puts(Jason.encode!(%{
    chart: chart,
    signed_wrist_comparator_extent: trial.native_here.developed,
    inverse_residual: trial.inverse,
    appointed: trial.appointed,
    sleeve_clearance: trial.sleeve_clearance,
    first_missing: trial.first_missing,
    lower_plane: table.lower.plane,
    upper_plane: table.upper.plane,
    wrong_chart: "recorded and prepared refused"
  }))
end
