# Point the app at the isolated CR-118 database before running this witness.
"psm_thirtieth_restep_earline118" = db = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
ExUnit.start(autorun: false, seed: 118)

defmodule EarlineCR118 do
  use ExUnit.Case

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.Architecture.AtRestOnOn
  alias PublicSituationMachineTurnZero.Grounding

  test "explicit Clear retires prior NEXT actions but retains the same saved File and TURN" do
    actor = Fixture.profile()
    text = "Review one synthetic project"
    {:ok, _, file} = Grounding.ordinary_resources(actor.token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(actor.token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    for locality <- ~w(one two) do
      assert {:ok, current} = Grounding.rooming_fashion(actor.token, "personal", "read", nil)

      assert {:ok, _} =
               Grounding.rooming_operation(actor.token, :ft, "personal", nil, %{
                 "action" => "save",
                 "frame" => current["frame"]["identity"],
                 "expected" => current["revision"],
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end

    assert {:ok, standing} = Grounding.read(actor.token)
    read = fn action ->
      expected = [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
      Grounding.continuing_undertaking(actor.token, "personal", expected, action)
    end

    assert {:ok, %{turn: 0, steps: [%{next: nil, guard: old_guard, revision: revision} | _]}} = read.(nil)
    elect = %{"action" => "elect-next", "guard" => old_guard, "start" => 1, "count" => 6}
    assert {:ok, %{steps: [%{next: %{text: "Review"}, guard: elected} | _]}} = read.(elect)
    clear = %{"action" => "clear-next", "guard" => elected}
    assert {:ok, %{turn: 0, steps: [%{next: nil, guard: fresh_guard, revision: ^revision} | _]}} = read.(clear)
    refute fresh_guard == old_guard
    assert {:error, "The saved File or NEXT election changed. Read locality TWO again."} = read.(elect)

    assert {:ok, %{steps: [%{next: %{text: "Review"}, guard: new_election} | _]}} =
             read.(%{elect | "guard" => fresh_guard})

    refute new_election == elected
    assert {:error, "The saved File or NEXT election changed. Read locality TWO again."} = read.(clear)
    assert {:ok, %{turn: 0, steps: [%{text: ^text, revision: ^revision} | _]}} = read.(nil)
  end

  test "endpoint equality cannot stand for source or signed station equality" do
    signed = %{"ratio" => 0.95, "eligible" => true, "station" => 3, "source" => "A"}
    opposing = %{signed | "station" => -3, "source" => "B"}
    assert {:ok, first} = AtRestOnOn.comparison(signed, %{hz: 360, level: 0.04})
    assert {:ok, retuned} = AtRestOnOn.comparison(signed, %{hz: 440, level: 0.04})
    assert {:ok, second} = AtRestOnOn.comparison(opposing, %{hz: 360, level: 0.0})
    assert first["endpoint"] == 342.0
    assert retuned["endpoint"] == 418.0
    assert second["endpoint"] == first["endpoint"]
    assert second["source"] != first["source"]
    assert second["station"] == -first["station"]
    assert second["level"] == 0
    assert Enum.all?([first, retuned, second], &is_nil(&1["secure"]))
    assert {:error, _} = AtRestOnOn.comparison(signed, %{hz: 80, level: 0.04})
    assert {:error, _} = AtRestOnOn.comparison(%{signed | "ratio" => 0}, %{hz: 360, level: 0.04})
  end
end

%{failures: 0} = ExUnit.run()
