# Seed with the prior native guarded acquisition, paired Pathway and Hailing.
# Reopen the same disposable DB on the exact CENTER staging executable.
app = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing"
scratch = System.fetch_env!("GOBBS_CENTER_SCRATCH")

case System.fetch_env!("EARLINE_PLANE_PHASE") do
  "seed" ->
    path = app <> "/cr185/native.exs"
    ref = "d0088aab87d57d5895c96cffe30e014553b9fcc6"
    {original, 0} = System.cmd("git", ["show", ref <> ":" <> path])
    [seed, _] = String.split(original, ~s|done = Path.join(scratch, "browser-done.json")|)

    seed =
      seed
      |> String.replace(
        "psm_thirtieth_restep_gobbs_bars_yt_cr185_",
        "psm_thirtieth_restep_gobbs_bars_yt_cr186_"
      )
      |> String.replace("GOBBS_CONJOINT_", "GOBBS_CENTER_")

    Code.eval_string(seed, [], file: path)

    File.rename!(
      Path.join(scratch, "browser-fixture.json"),
      Path.join(scratch, "entering-fixture.json")
    )

  "stage" ->
    path = app <> "/cr186/native.exs"
    ref = "60b76ea86f7a8835ab5534c4113895fe8d960530"
    {original, 0} = System.cmd("git", ["show", ref <> ":" <> path])
    Code.require_file("native-readback.exs", __DIR__)

    anchor = ~s|stages_b = stage_witness.("b", "a")|
    [before, after_anchor] = String.split(original, anchor)

    witness = ~S"""
    plane_witness = EarlineCR187Readback.read(
      cards.(profiles["a"]), cards.(profiles["b"]), [stages_a, stages_b])
    """

    fixture =
      (before <> anchor <> "\n" <> witness <> after_anchor)
      |> String.replace(
        "  browser: browser,",
        "  browser: browser,\n  plane_witness: plane_witness,"
      )
      |> String.replace(
        "^blocked_turn = turn.(blocked)",
        "^blocked_turn = turn.(blocked)\ntrue = refusal =~ \"no eligible material approach\""
      )

    Code.eval_string(fixture, [], file: path)
end
