# Run in the exact operative checkout against a disposable migrated dev database.
"psm_thirtieth_restep_" <> _ = db = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
ExUnit.start(autorun: false, seed: 111)

defmodule EarlineCR111 do
  use ExUnit.Case, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CardRelationings,
    DirectedSleeve,
    SameMaterialCourse,
    SameMaterialSource
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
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

  test "the exact occasion records one native answer without granting material or another Standing" do
    origin = Fixture.profile()
    recipient = Fixture.profile()
    other = Fixture.profile()
    save_source(origin.token, "Garden transfers and event notes")
    save_source(recipient.token, "Recipient's own authored File")

    assert {:ok, %{harbor: before}} = harbor(origin.token, "own", %{})

    marks = %{
      "binding" => before.source,
      "occasion" => nil,
      "start" => 1,
      "count" => 6,
      "bearing" => "provision"
    }

    assert {:ok, %{guard: fashion}} = harbor(origin.token, "inquire", marks)

    assert {:ok, %{harbor: elected}} =
             harbor(origin.token, "fashion", Map.put(marks, "guard", fashion))

    assert elected.inquiry.particular.extent == [1, 6]
    assert elected.inquiry.particular.recorded_outcomes == %{}

    address = %{
      "binding" => elected.source,
      "occasion" => elected.occasion,
      "pupil" => recipient.name
    }

    prepare = fn packet ->
      assert {:ok, prepared} = harbor(origin.token, "prepare", packet)
      prepared
    end

    issue = fn packet ->
      prepared = prepare.(packet)

      assert {:ok, %{invitation: invitation}} =
               harbor(origin.token, "hail", Map.put(packet, "guard", prepared.guard))

      %{"invitation" => invitation}
    end

    eligible = prepare.(address)
    unknown = Map.put(address, "pupil", "unassigned-" <> String.slice(Ecto.UUID.generate(), 0, 8))
    unavailable = prepare.(unknown)
    assert Map.drop(eligible, [:guard, :audience]) == Map.drop(unavailable, [:guard, :audience])
    assert unavailable.audience == unknown["pupil"]

    assert {:error, :unauthorized_pathway} =
             harbor(origin.token, "hail", Map.put(unknown, "guard", unavailable.guard))

    guard = guard(origin.token)
    purpose = %{"purpose" => "harbor-regard", "kind" => "saved", "chart" => "A"}

    compare = fn packet ->
      fn ->
        Grounding.harbor_exchange(
          origin.token,
          "personal",
          guard,
          "prepare",
          Map.merge(purpose, packet)
        )
      end
    end

    measured = measure_reads(eligible: compare.(address), unavailable: compare.(unknown))
    IO.puts("Synthetic local preview Ecto events: " <> Jason.encode!(measured))

    ref = issue.(address)
    assert {:ok, %{outcome: "unreturned"}} = harbor(origin.token, "outcome", ref)
    assert {:error, :unauthorized_pathway} = harbor(other.token, "metadata", ref)

    assert {:error, :unauthorized_pathway} =
             harbor(recipient.token, "respond", Map.put(ref, "answer", "returned"))

    standing = guard(recipient.token)

    assert {:ok,
            %{
              metadata: %{extent: [1, 6], particular: "Garden", turn: 0},
              guard: response,
              order: ["light", "eye"],
              visitor: viewing
            }} = harbor(recipient.token, "metadata", ref)

    assert viewing.light != viewing.eye
    assert standing == guard(recipient.token)

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(recipient.token, "personal", standing, "receive", ref)

    assert {:ok, %{response: "declined"}} =
             harbor(
               recipient.token,
               "respond",
               Map.merge(ref, %{"guard" => response, "answer" => "declined"})
             )

    assert {:ok, %{harbor: %{inquiry: %{particular: %{recorded_outcomes: %{"declined" => 1}}}}}} =
             harbor(origin.token, "own", %{})

    next = issue.(address)
    assert {:ok, %{guard: yes}} = harbor(recipient.token, "metadata", next)
    answer = Map.merge(next, %{"guard" => yes, "answer" => "returned"})
    assert {:ok, %{response: "returned"}} = harbor(recipient.token, "respond", answer)
    assert {:error, :unauthorized_pathway} = harbor(recipient.token, "respond", answer)
    assert {:ok, %{outcome: "returned"}} = harbor(origin.token, "outcome", next)

    assert {:ok, %{receipts: []}} =
             Grounding.situation_pathway(
               recipient.token,
               "personal",
               guard(recipient.token),
               "read",
               %{}
             )

    assert {:ok,
            %{
              harbor: %{
                inquiry: %{received_here: 0, particular: %{recorded_outcomes: %{"returned" => 1}}}
              }
            }} =
             harbor(origin.token, "own", %{})

    prior = issue.(address)
    replacement = %{marks | "occasion" => elected.occasion, "count" => 5}
    assert {:ok, %{guard: rest}} = harbor(origin.token, "inquire", replacement)

    assert {:ok, %{harbor: %{inquiry: %{particular: %{extent: [1, 5], recorded_outcomes: %{}}}}}} =
             harbor(origin.token, "fashion", Map.put(replacement, "guard", rest))

    assert {:error, :unauthorized_pathway} = harbor(recipient.token, "metadata", prior)
  end

  if System.get_env("PSM_CR111_ACQUIRED_FIXTURE") do
    test "A's own finite miss and B's own finite miss remain distinct native operands" do
      fixture = System.fetch_env!("PSM_CR111_ACQUIRED_FIXTURE") |> File.read!() |> Jason.decode!()

      record = fn label ->
        assert {:ok, token} =
                 CoStewardingProfile.authenticate(fixture[label], "synthetic-private-passphrase",
                   preserve_standing: true
                 )

        assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
        assert %{turn: turn, binding: binding} = SameMaterialSource.read(cards)
        assert turn["index"] == 1
        {cards, turn, binding}
      end

      {a_cards, a_turn, a} = record.("teacher")
      {b_cards, b_turn, b} = record.("pupil")
      assert a.term != b.term
      assert a.token != b.token
      assert SameMaterialCourse.selected_faces(b_cards, b_turn, a.term, 3, 8) == nil
      assert SameMaterialCourse.read(b_cards, "B", a.token, 3) == nil
      assert {:ok, _} = AtRestStorybooking.replay(a_turn)

      assert :unavailable =
               AtRestStorybooking.replay(put_in(a_turn, ["deformation", "fraction"], 0.5))

      signed = &CardRelationings.point(&1, "B")

      witnessed =
        for {owner, cards, turn, binding} <- [{:a, a_cards, a_turn, a}, {:b, b_cards, b_turn, b}],
            into: %{} do
          assert %{bounds: [2, 10], near: near, far: far} =
                   SameMaterialCourse.selected_faces(cards, turn, binding.term, 3, 8)

          cut = turn["deformation"]["carried"]
          chart_b = Enum.map(cut, signed)

          rows =
            Enum.zip_with(near, far, fn p, q ->
              native = DirectedSleeve.trace(p, q, cut, "A")
              view = DirectedSleeve.trace(signed.(p), signed.(q), chart_b, "B")
              assert native.position == "beyond" and native.interval == "beyond"
              assert view.position == native.position and view.interval == native.interval
              assert native.hit.parameter < 0
              assert abs(native.hit.parameter - view.hit.parameter) < 1.0e-9

              assert Enum.zip_with(native.hit.uv, view.hit.uv, &abs(&1 - &2)) |> Enum.max() <
                       1.0e-9

              %{
                t: native.hit.parameter,
                uv: native.hit.uv,
                inverse: max(native.inverse, view.inverse)
              }
            end)

          assert length(rows) == 4
          {owner, rows}
        end

      IO.puts("Independent own finite traces: " <> Jason.encode!(witnessed))
    end
  end
end

System.halt(ExUnit.run().failures)
