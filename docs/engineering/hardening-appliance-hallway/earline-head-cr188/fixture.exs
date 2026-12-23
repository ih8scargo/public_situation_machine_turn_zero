app = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing"
scratch = System.fetch_env!("GOBBS_PLANES_SCRATCH")

case System.fetch_env!("EARLINE_SOURCE_PHASE") do
  "seed" ->
    path = app <> "/cr185/native.exs"
    ref = "d0088aab87d57d5895c96cffe30e014553b9fcc6"
    {original, 0} = System.cmd("git", ["show", ref <> ":" <> path])
    [seed, _] = String.split(original, ~s|done = Path.join(scratch, "browser-done.json")|)

    source = ~S"""
      {path, id} =
        if profile.owner == profiles.a.owner, do: {["garden"], "garden-notes"},
          else: {["garden", "plans"], "garden-log"}

      {:ok, _, file} = Grounding.ordinary_resources(profile.token, holding, path, id, 0)
    """

    seed =
      seed
      |> String.replace(
        "psm_thirtieth_restep_gobbs_bars_yt_cr185_",
        "psm_thirtieth_restep_gobbs_bars_yt_cr187_"
      )
      |> String.replace("GOBBS_CONJOINT_", "GOBBS_PLANES_")
      |> String.replace(
        ~s|  {:ok, _, file} =\n    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)|,
        source
      )
      |> String.replace(
        ~s|%{"path" => ["garden"], "descriptor" => file}|,
        ~s|%{"path" => path, "descriptor" => file}|
      )
      |> String.replace(
        "holding, 9)",
        "holding, if(profile.owner == profiles.a.owner, do: 9, else: 17))"
      )

    Code.eval_string(seed, [], file: path)

    File.rename!(
      Path.join(scratch, "browser-fixture.json"),
      Path.join(scratch, "entering-fixture.json")
    )

  "witness" ->
    path = app <> "/cr187/native.exs"
    ref = "a29886f9ddb78593e84ca1c32589a794efd5df3b"
    {original, 0} = System.cmd("git", ["show", ref <> ":" <> path])
    Code.require_file("native-readback.exs", __DIR__)

    [before, after_anchor] = String.split(original, ~s|write.("browser-fixture.json"|)

    witness = ~S"""
    source_readback =
      EarlineCR188Readback.read(profiles, cards, entering["tuple_ships"], stages)
    """

    varied_medium = ~S"""
        case direction.medium.two do
          %{disposition: :coplanar, coplanar_interval: %{ordered: [start, _], extent: extent}} ->
            assert_near.(start, direction.planes.recepting_framing.origin)
            true = abs(extent - 2) < 1.0e-9

          %{disposition: :parallel, coplanar_interval: nil, incidence: nil,
            signed_depths: [first, last]} ->
            true = abs(first - last) < 1.0e-9 and abs(first) > 1.0e-9
        end
    """

    reciprocal_medium = ~S"""
    true = a.direction.medium.two.disposition == b.direction.medium.two.disposition
    case {a.direction.medium.two.coplanar_interval, b.direction.medium.two.coplanar_interval} do
      {%{ordered: left}, %{ordered: right}} ->
        for {point, reciprocal} <- Enum.zip(left, right) do
          assert_near.(point, CardRelationings.native_point(reciprocal, "B"))
        end

      {nil, nil} ->
        true = a.direction.medium.two.disposition == :parallel
    end
    """

    fixture =
      (before <> witness <> ~s|write.("browser-fixture.json"| <> after_anchor)
      |> String.replace(
        ~r/        %\{disposition: :coplanar, coplanar_interval:.*?true = abs\(extent - 2\) < 1\.0e-9\n/s,
        varied_medium
      )
      |> String.replace(
        ~r/    for \{point, reciprocal\} <-\n          Enum.zip\(\n            a.direction.medium.two.coplanar_interval.ordered,.*?\n    end\n/s,
        reciprocal_medium
      )
      |> String.replace(
        "  browser: browser,",
        "  browser: browser,\n  source_readback: source_readback,"
      )

    Code.eval_string(fixture, [], file: path)
end
