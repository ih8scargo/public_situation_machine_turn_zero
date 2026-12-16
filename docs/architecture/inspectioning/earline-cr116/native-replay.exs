# Synthetic adult fixture, on the named disposable database only.
"psm_thirtieth_restep_earline116" = db = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
ExUnit.start(autorun: false, seed: 116)

defmodule EarlineCR116 do
  use ExUnit.Case, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Continuity}

  defp guard(token) do
    {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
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

  defp harbor(token, key, request) do
    defaults =
      if Map.has_key?(request, "outgoing"),
        do: %{"purpose" => "harbor-regard"},
        else: %{"purpose" => "harbor-regard", "kind" => "saved", "chart" => "A"}

    Grounding.harbor_exchange(token, "personal", guard(token), key, Map.merge(defaults, request))
  end

  def count_query(_, _, _, {owner, counter}) do
    if self() == owner, do: :counters.add(counter, 1, 1)
  end

  defp matched_query_counts(token, operands) do
    expected = guard(token)
    event = Keyword.fetch!(Repo.config(), :telemetry_prefix) ++ [:query]
    identity = {__MODULE__, self()}
    counter = :counters.new(1, [])
    :ok = :telemetry.attach(identity, event, &__MODULE__.count_query/4, {self(), counter})

    try do
      Map.new(operands, fn {office, reference} ->
        observations =
          for _ <- 1..3 do
            :counters.put(counter, 1, 0)

            assert {:ok, result} =
                     Grounding.harbor_exchange(
                       token,
                       "personal",
                       expected,
                       "outcome",
                       Map.put(reference, "purpose", "harbor-regard")
                     )

            {result, :counters.get(counter, 1)}
          end

        [{result, n} | _] = observations
        assert n > 0
        assert Enum.all?(observations, &(&1 == {result, n}))
        {office, n}
      end)
    after
      :telemetry.detach(identity)
    end
  end

  test "equal project text and shared surveyed geometry do not yield the other owner's ROOMING" do
    owner = Fixture.profile()
    other = Fixture.profile()
    text = "Review garden évidence before the private event."
    save_source(owner.token, text)
    save_source(other.token, text)

    assert {:ok, a} = Grounding.rooming_fashion(owner.token, "personal", "read", nil)
    assert {:ok, b} = Grounding.rooming_fashion(other.token, "personal", "read", nil)
    assert a["frame"]["table"] == b["frame"]["table"]
    assert a["frame"]["two"]["pointA"] == b["frame"]["two"]["pointA"]
    assert a["frame"]["identity"] != b["frame"]["identity"]

    assert {:error, _} =
             Grounding.rooming_operation(other.token, :ft, "personal", nil, %{
               "action" => "save",
               "frame" => a["frame"]["identity"],
               "expected" => b["revision"],
               "locality" => "two",
               "digest" => b["stringRevision"]
             })

    previous = guard(owner.token)
    assert {:ok, old} = Grounding.continuing_undertaking(owner.token, "personal", previous)
    assert old.turn == 0

    assert [%{text: ^text, revision: term}, %{id: "garden-notes", revision: file_revision} | _] =
             old.steps

    assert {:error, _} = Grounding.continuing_undertaking(owner.token, "work", previous)

    save_source(owner.token, "File is retained while authored next material changes.")
    assert {:ok, refreshed} = Grounding.continuing_undertaking(owner.token, "personal", previous)
    assert [%{revision: from_current} | _] = refreshed.steps
    refute from_current == term

    assert {:ok, fresh} =
             Grounding.continuing_undertaking(owner.token, "personal", guard(owner.token))

    assert [%{revision: revised}, %{revision: ^file_revision} | _] = fresh.steps
    assert revised != term
  end

  test "same exact selection can issue twice, but older or withdrawn invitations cannot operate" do
    origin = Fixture.profile()
    recipient = Fixture.profile()
    unrelated = Fixture.profile()
    save_source(origin.token, "Invite to a synthetic private garden review.")
    save_source(recipient.token, "Recipient's independent held File")
    assert {:ok, %{harbor: own}} = harbor(origin.token, "own", %{})

    marks = %{
      "binding" => own.source,
      "occasion" => nil,
      "start" => 1,
      "count" => 6,
      "bearing" => "provision"
    }

    assert {:ok, %{guard: chosen}} = harbor(origin.token, "inquire", marks)

    assert {:ok, %{harbor: selected}} =
             harbor(origin.token, "fashion", Map.put(marks, "guard", chosen))

    address = %{
      "binding" => selected.source,
      "occasion" => selected.occasion,
      "pupil" => recipient.name
    }

    issue = fn ->
      assert {:ok, %{guard: exact, preview: preview}} = harbor(origin.token, "prepare", address)

      assert {:ok, %{invitation: invitation}} =
               harbor(origin.token, "hail", Map.put(address, "guard", exact))

      {preview, %{"invitation" => invitation}}
    end

    {particular, first} = issue.()

    assert {:ok, %{metadata: ^particular, guard: prepared}} =
             harbor(recipient.token, "metadata", first)

    {^particular, second} = issue.()
    refute first == second
    assert {:error, _} = harbor(origin.token, "outcome", first)

    assert {:error, _} =
             harbor(
               recipient.token,
               "respond",
               Map.merge(first, %{"guard" => prepared, "answer" => "returned"})
             )

    assert {:error, _} = harbor(unrelated.token, "metadata", second)

    assert {:ok, %{outcome: "unreturned", hailingReceived: false}} =
             harbor(origin.token, "outcome", second)

    assert {:ok, %{metadata: ^particular, guard: answer}} =
             harbor(recipient.token, "metadata", second)

    assert {:ok, %{response: "returned"}} =
             harbor(
               recipient.token,
               "respond",
               Map.merge(second, %{"guard" => answer, "answer" => "returned"})
             )

    assert {:ok, %{outcome: "returned", hailingReceived: false}} =
             harbor(origin.token, "outcome", second)

    assert {:ok, %{receipts: []}} =
             Grounding.situation_pathway(
               recipient.token,
               "personal",
               guard(recipient.token),
               "read",
               %{}
             )

    {^particular, next} = issue.()
    assert {:ok, %{withdrawn: true}} = harbor(origin.token, "withdraw", next)
    assert {:error, _} = harbor(origin.token, "outcome", next)
    assert {:error, _} = harbor(recipient.token, "metadata", next)

    assert {:ok,
            %{
              harbor: %{selected: ^particular, inquiry: %{particular: %{recorded_outcomes: none}}}
            }} =
             harbor(origin.token, "own", %{})

    assert none == %{}

    assert {:ok, renewed} =
             CoStewardingProfile.authenticate(origin.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    assert {:error, _} =
             Grounding.harbor_exchange(origin.token, "personal", guard(renewed), "outcome", next)

    assert {:error, _} = harbor(renewed, "outcome", next)
    assert {:ok, %{harbor: %{selected: ^particular}}} = harbor(renewed, "own", %{})
  end

  test "a continuity record attributes trajectory, navigation and custody, without minting a grant" do
    lane = %{"folder" => %{"id" => "personal"}}
    now = ~U[2026-12-15 00:00:00Z]

    cards = %{
      "events" => [%{"source" => "synthetic-signed-file", "occasion" => 2, "side" => "B"}]
    }

    moved = Continuity.motor(lane, :ft, "fashion", cards, now)
    navigated = Continuity.motor(moved, :ft, "theatre_nav", cards, now)
    unchanged = Continuity.motor(navigated, :ft, "harbor_issue", cards, now)
    assert unchanged == navigated

    after_save =
      put_in(%{"personal" => navigated}, ["personal", "cabinet_files"], %{
        "retained-reference" => %{
          "reference" => "retained-reference",
          "material" => "synthetic-material"
        }
      })

    cabinet =
      Continuity.cabinet(
        %{"personal" => navigated},
        after_save,
        "personal",
        "preserve",
        "synthetic-material",
        now
      )

    assert [
             %{"kind" => "trajectory", "turn" => 0},
             %{"kind" => "navigation", "face" => "B"},
             %{"kind" => "custody", "secureReference" => "retained-reference"}
           ] =
             Continuity.desk(cabinet, []).events

    assert Continuity.withdrawal(Continuity.desk(cabinet, []), "synthetic-material").actual ==
             false
  end

  if System.get_env("PSM_CR116_SUCCESSOR") == "1" do
    alias PublicSituationMachineTurnZero.Architecture.{DirectedHarbor, SensoryRegarding}

    test "NEXT exact election rejects stale input, a foreign frame and invalid ranges" do
      author = Fixture.profile()
      other = Fixture.profile()
      a = "élan Garden notes"
      save_source(author.token, a)
      save_source(other.token, a)

      read = fn token, action ->
        Grounding.continuing_undertaking(token, "personal", guard(token), action)
      end

      assert {:ok, %{steps: [%{next: nil, guard: initial, file: file} | _]}} =
               read.(author.token, nil)

      command = %{"action" => "elect-next", "guard" => initial, "start" => 1, "count" => 4}

      for change <- [%{"start" => 0}, %{"count" => 300}, %{"start" => 5, "count" => 1}] do
        assert {:error, _} = read.(author.token, Map.merge(command, change))
      end

      assert {:error, _} = read.(other.token, command)

      assert {:ok,
              %{
                steps: [%{next: %{extent: [1, 4], text: "élan"}, guard: elected, file: ^file} | _]
              }} =
               read.(author.token, command)

      assert {:error, _} = read.(author.token, command)

      assert {:ok, %{steps: [%{next: %{extent: [1, 4], text: "élan"}} | _]}} =
               read.(author.token, nil)

      save_source(author.token, "A different authored project")
      assert {:ok, %{steps: [%{next: nil, file: ^file} | _]}} = read.(author.token, nil)
      assert {:error, _} = read.(author.token, %{"action" => "clear-next", "guard" => elected})
      assert {:error, _} = read.(author.token, command)

      save_source(author.token, a)
      assert {:ok, %{steps: [%{next: restored, guard: latest} | _]}} = read.(author.token, nil)

      original_command_replayed =
        case read.(author.token, command) do
          {:ok, %{steps: [%{next: %{extent: [1, 4]}, guard: current_guard} | _]}} ->
            assert {:ok, _} =
                     read.(author.token, %{"action" => "clear-next", "guard" => current_guard})

            true

          {:error, _} ->
            assert {:ok, _} =
                     read.(author.token, %{"action" => "clear-next", "guard" => latest})

            false
        end

      IO.puts(
        "NEXT identical source re-save: " <>
          Jason.encode!(%{
            electionReappears: not is_nil(restored),
            formerGuardMatches: latest == elected,
            initialGuardMatches: latest == initial,
            staleOriginalCommandAccepted: original_command_replayed
          })
      )
    end

    test "clearing NEXT within one unchanged save distinguishes withdrawal from stale input" do
      actor = Fixture.profile()
      save_source(actor.token, "Review one synthetic project")

      read = fn action ->
        Grounding.continuing_undertaking(actor.token, "personal", guard(actor.token), action)
      end

      assert {:ok, %{steps: [%{next: nil, guard: before} | _]}} = read.(nil)
      old = %{"action" => "elect-next", "guard" => before, "start" => 1, "count" => 6}
      assert {:ok, %{steps: [%{next: %{text: "Review"}, guard: elected} | _]}} = read.(old)

      assert {:ok, %{steps: [%{next: nil, guard: cleared} | _]}} =
               read.(%{"action" => "clear-next", "guard" => elected})

      stale = match?({:ok, %{steps: [%{next: %{text: "Review"}} | _]}}, read.(old))

      IO.puts(
        "NEXT clear at same save: " <>
          Jason.encode!(%{
            oldEmptyGuardMatches: cleared == before,
            stalePreClearCommandAccepted: stale
          })
      )
    end

    test "owner-only outgoing reference is issue-specific and does not convey recipient authority" do
      owner = Fixture.profile()
      recipient = Fixture.profile()
      other = Fixture.profile()
      save_source(owner.token, "One private synthetic garden Hailing")
      save_source(recipient.token, "Independent receiving project")

      assert {:ok, %{harbor: %{source: source}}} = harbor(owner.token, "own", %{})

      marks = %{
        "binding" => source,
        "occasion" => nil,
        "start" => 1,
        "count" => 7,
        "bearing" => "provision"
      }

      assert {:ok, %{guard: chosen}} = harbor(owner.token, "inquire", marks)

      assert {:ok, %{harbor: selected}} =
               harbor(owner.token, "fashion", Map.put(marks, "guard", chosen))

      target = %{"binding" => source, "occasion" => selected.occasion, "pupil" => recipient.name}

      issue = fn ->
        assert {:ok, %{guard: prepared, preview: preview}} =
                 harbor(owner.token, "prepare", target)

        assert {:ok, %{invitation: invitation}} =
                 harbor(owner.token, "hail", Map.put(target, "guard", prepared))

        assert {:ok, %{harbor: %{inquiry: %{particular: %{outgoing: [row]}}}}} =
                 harbor(owner.token, "own", %{})

        assert Enum.sort(Map.keys(row)) == [:issued, :received, :reference, :response]
        {preview, %{"outgoing" => row.reference}, %{"invitation" => invitation}}
      end

      {particular, first, first_invitation} = issue.()
      {^particular, current, invitation} = issue.()
      refute first == current
      assert {:error, _} = harbor(owner.token, "outcome", first)
      assert {:error, _} = harbor(recipient.token, "metadata", first_invitation)

      for actor <- [recipient.token, other.token] do
        assert {:error, _} = harbor(actor, "outcome", current)
        assert {:error, _} = harbor(actor, "metadata", current)
      end

      assert {:error, _} =
               Grounding.harbor_exchange(
                 owner.token,
                 "work",
                 guard(owner.token),
                 "outcome",
                 Map.put(current, "purpose", "harbor-regard")
               )

      assert {:ok, %{outcome: "unreturned", hailingReceived: false, metadata: ^particular}} =
               harbor(owner.token, "outcome", current)

      counts =
        matched_query_counts(owner.token, invitation: invitation, current_reference: current)

      IO.puts("Matched sender lookup Ecto events: " <> Jason.encode!(counts))
      assert {:ok, %{guard: response}} = harbor(recipient.token, "metadata", invitation)

      assert {:ok, %{response: "returned"}} =
               harbor(
                 recipient.token,
                 "respond",
                 Map.merge(invitation, %{"guard" => response, "answer" => "returned"})
               )

      assert {:ok, %{outcome: "returned", hailingReceived: false}} =
               harbor(owner.token, "outcome", current)

      assert {:ok, %{receipts: []}} =
               Grounding.situation_pathway(
                 recipient.token,
                 "personal",
                 guard(recipient.token),
                 "read",
                 %{}
               )

      assert {:ok, %{withdrawn: true}} = harbor(owner.token, "withdraw", current)
      assert {:error, _} = harbor(owner.token, "outcome", current)
      assert {:error, _} = harbor(recipient.token, "metadata", invitation)

      {^particular, changed, _} = issue.()
      save_source(owner.token, "A newly saved second String")
      assert {:error, _} = harbor(owner.token, "outcome", changed)

      save_source(owner.token, "One private synthetic garden Hailing")
      assert {:ok, %{harbor: restored}} = harbor(owner.token, "own", %{})
      refute restored.source == source
      assert restored.selected == nil
      assert {:error, _} = harbor(owner.token, "outcome", changed)
    end

    test "issue-time envelope boundary is fixed and Tone rejects retuning outside the interval" do
      stamp = %{"issuedAt" => 123}
      assert DirectedHarbor.live?(stamp, 123_000, 3600)
      assert DirectedHarbor.live?(stamp, 3_723_000, 3600)
      refute DirectedHarbor.live?(stamp, 3_723_001, 3600)
      refute DirectedHarbor.live?(stamp, 122_999, 3600)
      refute DirectedHarbor.live?(%{}, 123_000, 3600)
      measured = %{"ratio" => 0.9528794432265781, "eligible" => true}

      for hz <- [220, 440] do
        assert {:ok, %{"hz" => ^hz, "ratio" => ratio, "endpoint" => endpoint, "secure" => nil}} =
                 SensoryRegarding.comparison(measured, %{hz: hz, level: 0.02})

        assert ratio == measured["ratio"]
        assert_in_delta endpoint, hz * ratio, 1.0e-9
      end

      assert {:error, _} = SensoryRegarding.comparison(measured, %{hz: 80, level: 0.02})
      assert {:error, _} = SensoryRegarding.comparison(measured, %{hz: 220, level: 0.11})
    end
  end
end

System.halt(ExUnit.run().failures)
