# Run in the exact operative checkout against a disposable migrated dev database.
"psm_thirtieth_restep_" <> _ = db = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
ExUnit.start(autorun: false, seed: 106)

defmodule EarlineCR106 do
  use ExUnit.Case, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  defp guard(token) do
    {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  defp harbor(token, action, request) do
    Grounding.harbor_exchange(
      token,
      "personal",
      guard(token),
      action,
      Map.merge(%{"purpose" => "harbor-regard", "kind" => "saved", "chart" => "A"}, request)
    )
  end

  def count_repo_event(_, _, _, {owner, counts}) do
    if self() == owner, do: :counters.add(counts, 1, 1)
  end

  defp measure_reads(probes) do
    handler = {__MODULE__, self()}
    counts = :counters.new(1, [])
    event = Keyword.fetch!(Repo.config(), :telemetry_prefix) ++ [:query]
    :ok = :telemetry.attach(handler, event, &__MODULE__.count_repo_event/4, {self(), counts})

    try do
      for {office, probe} <- probes, into: %{} do
        samples =
          for _ <- 1..3 do
            :counters.put(counts, 1, 0)
            assert {:ok, result} = probe.()
            {result, :counters.get(counts, 1)}
          end

        [{first, n} | _] = samples
        assert n > 0
        assert Enum.all?(samples, &(&1 == {first, n}))
        {office, n}
      end
    after
      :telemetry.detach(handler)
    end
  end

  defp save_source(token, text) do
    {:ok, _, file} =
      Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    {:ok, _} =
      Fixture.event(token, "ordinary_text", %{
        "turn" => "0",
        "text" => text,
        "draft_source" => %{"path" => ["garden"], "descriptor" => file}
      })

    for locality <- ~w(one two) do
      {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      {:ok, _} =
        Grounding.rooming_operation(token, :ft, "personal", nil, %{
          "action" => "save",
          "frame" => current["frame"]["identity"],
          "expected" => current["revision"],
          "locality" => locality,
          "digest" => current["stringRevision"]
        })
    end
  end

  test "a changed native TURN 0 source requires a fresh exact selected extent" do
    owner = Fixture.profile()
    save_source(owner.token, "Alder and Birch")
    assert {:ok, %{harbor: initial}} = harbor(owner.token, "own", %{})

    old = %{
      "binding" => initial.source,
      "occasion" => nil,
      "start" => 1,
      "count" => 5,
      "bearing" => "provision"
    }

    assert {:ok, %{proposed: %{particular: "Alder"}, guard: first}} =
             harbor(owner.token, "inquire", old)

    save_source(owner.token, "Birch and Alder")

    assert {:error, :unauthorized_pathway} =
             harbor(owner.token, "fashion", Map.put(old, "guard", first))

    assert {:ok, %{harbor: updated}} = harbor(owner.token, "own", %{})
    assert updated.source != initial.source
    assert updated.selected == nil
    current = Map.put(old, "binding", updated.source)

    assert {:ok, %{proposed: %{particular: "Birch"}, guard: next}} =
             harbor(owner.token, "inquire", current)

    assert {:ok, %{harbor: elected}} =
             harbor(owner.token, "fashion", Map.put(current, "guard", next))

    assert %{turn: 0, extent: [1, 5], particular: "Birch"} = elected.selected
    assert elected.offices == nil
    assert elected.inquiry.received_here == 0
  end

  test "a TURN 0 visiting Regard and a material receipt use distinct native offices" do
    owner = Fixture.profile()
    visitor = Fixture.profile()
    save_source(owner.token, "Alder and Birch")
    save_source(visitor.token, "Maple and Spruce")

    assert {:ok, %{harbor: starting}} = harbor(owner.token, "own", %{})

    select = %{
      "binding" => starting.source,
      "occasion" => nil,
      "start" => 1,
      "count" => 5,
      "bearing" => "provision"
    }

    assert {:ok, %{guard: selection}} = harbor(owner.token, "inquire", select)

    assert {:ok, %{harbor: elected}} =
             harbor(owner.token, "fashion", Map.put(select, "guard", selection))

    address = %{
      "binding" => elected.source,
      "occasion" => elected.occasion,
      "pupil" => visitor.name
    }

    assert {:ok, %{preview: exact, guard: prepared, lifetime: 3600}} =
             harbor(owner.token, "prepare", address)

    assert {:ok, %{invitation: invitation}} =
             harbor(owner.token, "hail", Map.put(address, "guard", prepared))

    reference = %{"invitation" => invitation}

    assert {:ok, %{metadata: ^exact, visitor: own, order: ["light", "eye"]}} =
             harbor(visitor.token, "metadata", reference)

    assert exact.turn == 0

    assert Map.keys(exact) |> Enum.sort() ==
             ~w(bearing extent file particular phase pocket purpose reference turn)a

    assert own.eye != own.light
    own_guard = guard(owner.token)
    visitor_guard = guard(visitor.token)
    purpose = %{"purpose" => "harbor-regard", "kind" => "saved", "chart" => "A"}

    counts =
      measure_reads(
        own: fn ->
          Grounding.harbor_exchange(owner.token, "personal", own_guard, "own", purpose)
        end,
        visiting: fn ->
          Grounding.harbor_exchange(
            visitor.token,
            "personal",
            visitor_guard,
            "metadata",
            Map.merge(purpose, reference)
          )
        end
      )

    IO.puts("Scoped read query events (three matched repetitions): " <> Jason.encode!(counts))
    assert {:ok, %{outcome: "unreturned"}} = harbor(owner.token, "outcome", reference)

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               visitor.token,
               "personal",
               guard(visitor.token),
               "receive",
               reference
             )

    assert {:ok, %{receipts: []}} =
             Grounding.situation_pathway(
               visitor.token,
               "personal",
               guard(visitor.token),
               "read",
               %{}
             )

    assert {:ok, %{withdrawn: true}} = harbor(owner.token, "withdraw", reference)
    assert {:error, :unauthorized_pathway} = harbor(visitor.token, "metadata", reference)
    assert {:ok, %{harbor: %{selected: ^exact}}} = harbor(owner.token, "own", %{})
  end

  test "revoking a pending Cartridge leaves a separately received derivative in its own ROOMING" do
    origin = Fixture.profile()
    recipient = Fixture.profile()
    save_source(origin.token, "A signed original")
    save_source(recipient.token, "Recipient's own string")

    pathway = fn token, action, request ->
      Grounding.situation_pathway(token, "personal", guard(token), action, request)
    end

    address = %{"pupil" => recipient.name, "purpose" => "situation-pathway"}

    offer = fn ->
      assert {:ok, %{prepared: prepared}} = pathway.(origin.token, "preview", address)

      assert {:ok, %{invitation: token}} =
               pathway.(origin.token, "offer", Map.put(address, "prepared", prepared))

      %{"invitation" => token}
    end

    sent = offer.()
    assert {:ok, %{received: derivative}} = pathway.(recipient.token, "receive", sent)
    assert {:error, :unauthorized_pathway} = pathway.(recipient.token, "receive", sent)
    pending = offer.()
    assert {:ok, %{revoked: true}} = pathway.(origin.token, "revoke", pending)
    assert {:error, :unauthorized_pathway} = pathway.(recipient.token, "receive", pending)
    assert {:ok, %{receipts: [^derivative]}} = pathway.(recipient.token, "read", %{})
    assert {:ok, %{harbor: own}} = harbor(recipient.token, "own", %{})
    assert own.inquiry.received_here == 1
    assert own.selected == nil

    assert {:ok, %{proposed: %{particular: "Recipient"}}} =
             harbor(recipient.token, "inquire", %{
               "binding" => own.source,
               "occasion" => nil,
               "start" => 1,
               "count" => 9,
               "bearing" => "provision"
             })
  end

  test "an adult draft appointment changes authorship of the proposal only" do
    owner = Fixture.profile()
    author = Fixture.profile()
    other = Fixture.profile()
    save_source(owner.token, "Custodian source")
    assert {:ok, %{harbor: prior}} = harbor(owner.token, "own", %{})
    frame = prior.inquiry.rooming

    assert {:ok, grant} =
             Grounding.appoint_rooming_agent(owner.token, "personal", frame, author.name)

    draft = %{"grant" => grant["receipt"], "expected" => 0, "text" => "Synthetic proposal"}

    appointment = fn token, holding, change ->
      Grounding.rooming_agent_draft(token, grant["custodian"], holding, frame, change)
    end

    assert {:ok, authored} = appointment.(author.token, "personal", draft)
    assert authored["author"] == author.owner
    assert authored["custodian"] == owner.owner
    assert {:error, _} = appointment.(other.token, "personal", draft)
    assert {:error, _} = appointment.(author.token, "work", draft)

    assert {:error, _} =
             appointment.(author.token, "personal", %{draft | "text" => "Different proposal"})

    assert {:error, _} =
             Grounding.appoint_rooming_agent(author.token, "personal", frame, other.name)

    assert {:ok, %{harbor: after_draft}} = harbor(owner.token, "own", %{})
    assert after_draft.inquiry.draft_only
    assert after_draft.source == prior.source
    assert after_draft.selected == nil

    assert {:ok, _} = CoStewardingProfile.relinquish(author.token)
    assert {:error, _} = appointment.(author.token, "personal", draft)
    assert {:ok, %{harbor: after_return}} = harbor(owner.token, "own", %{})
    assert after_return.source == prior.source
    assert after_return.inquiry.draft_only

    assert {:ok, renewed} =
             CoStewardingProfile.authenticate(author.name, "synthetic-private-passphrase")

    assert {:ok, ^authored} = appointment.(renewed, "personal", draft)
  end
end

System.halt(ExUnit.run().failures)
