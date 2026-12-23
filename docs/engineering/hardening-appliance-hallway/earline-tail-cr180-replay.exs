Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR180Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStorybooking,
    CardRelationings,
    SameMaterialSource,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_earline_cr180_")
    File.chmod!(root, 0o700)
    app = :public_situation_machine_turn_zero

    for {key, value} <- [
          dev_routes: true,
          private_machine: [synthetic_restep: true, database: database]
        ] do
      previous = Application.fetch_env(app, key)
      Application.put_env(app, key, value)

      on_exit(fn ->
        case previous do
          {:ok, setting} -> Application.put_env(app, key, setting)
          :error -> Application.delete_env(app, key)
        end
      end)
    end

    for {key, value} <- [
          {"PSM_COMPOSITION_FIXTURE_DB", database},
          {"PSM_GROUNDWARD_CABINET_ROOT", root}
        ] do
      previous = System.get_env(key)
      System.put_env(key, value)

      on_exit(fn ->
        if previous, do: System.put_env(key, previous), else: System.delete_env(key)
      end)
    end

    :ok
  end

  @tag :tmp_dir
  test "TF receives and visits the exact acquired FT source, then the two owners reverse" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    assert ft.owner != tf.owner
    furnish(ft, ["garden"], "garden-notes", "Synthetic FT source marks", 9)
    furnish(tf, ["garden", "plans"], "garden-log", "Independent synthetic TF marks", 9)
    [before_ft, before_tf, before_foreign] = Enum.map([ft, tf, foreign], &cards/1)
    foreign_row = Repo.get!(Standing, foreign.owner)
    assert {:error, :unauthorized_pathway} = region(ft, tf)
    Enum.each([before_ft, before_tf], &round_trip/1)

    {withdrawn, _} = offer(ft, tf)
    assert {:ok, %{revoked: true}} = pathway(ft, "revoke", %{"invitation" => withdrawn})
    assert {:error, :unauthorized_pathway} = pathway(tf, "receive", %{"invitation" => withdrawn})

    forward = convey(ft, tf, foreign)
    assert {:error, :unauthorized_pathway} = region(tf, ft)
    reverse = convey(tf, ft, foreign)
    refute forward["id"] == reverse["id"]
    refute forward["digest"] == reverse["digest"]
    assert forward["from"] == reverse["toward"]
    assert forward["toward"] == reverse["from"]

    assert {:ok, %{outward: outward, inward: inward, region: here, tuple_ships: ft_relation}} =
             region(ft, tf)

    assert {:ok, %{outward: ^inward, inward: ^outward, region: there, tuple_ships: tf_relation}} =
             region(tf, ft)

    assert %{id: relation, outward: ft_line, inward: tf_line} = ft_relation
    assert is_binary(relation) and byte_size(relation) == 64
    assert %{id: ^relation, outward: ^tf_line, inward: ^ft_line} = tf_relation
    assert {:ok, %{tuple_ships: ^ft_relation}} = region(ft, tf)
    assert {:ok, %{tuple_ships: ^tf_relation}} = region(tf, ft)
    assert_line(ft_line, forward, before_ft)
    assert_line(tf_line, reverse, before_tf)
    assert outward == forward["id"]
    assert inward == reverse["id"]
    assert here["eye"].passage.area > 0
    assert_in_delta here["eye"].passage.area, there["eye"].passage.area, 1.0e-9

    assert [^before_ft, ^before_tf, ^before_foreign] = Enum.map([ft, tf, foreign], &cards/1)
    assert Repo.get!(Standing, foreign.owner) == foreign_row
    Enum.each([cards(ft), cards(tf)], &round_trip/1)

    IO.puts(
      "TF and FT received exact ordered reservations of #{forward["course"]["count"]} and #{reverse["course"]["count"]} marks; reciprocal Eye area #{here["eye"].passage.area}"
    )
  end

  defp assert_line(line, receipt, source_cards) do
    assert line.receipt == receipt["id"]
    assert line.file == receipt["file"]
    assert line.from == receipt["from"] and line.toward == receipt["toward"]
    assert line.term == receipt["digest"]
    assert line.turn == receipt["course"]["turn"]
    assert line.chaining.road == receipt["course"]["road"]

    assert line.station == %{
             pocketing: receipt["course"]["pocket"],
             address: receipt["course"]["address"]
           }

    assert %{turn: turn} = SameMaterialSource.read(source_cards)
    custody = get_in(turn, ["reciprocalSuccession", "stringingCustody"])
    assert line.stringing == Map.take(custody["stringing"], ~w(appointment extent))
    assert line.chaining.disposition == custody["chaining"]["disposition"]
    assert %{chart: "B", corners: [_, _, _, _] = corners} = line.receiving_geometry

    for {point, original} <- Enum.zip(corners, receipt["course"]["plane"]["corners"]) do
      for {actual, expected} <- Enum.zip(CardRelationings.native_point(point, "B"), original) do
        assert_in_delta actual, expected, 1.0e-9
      end
    end
  end

  defp round_trip(cards) do
    assert %{binding: binding, turn: turn} = source = SameMaterialSource.read(cards)
    read = &AtRestStorybooking.local(cards, &1, nil, source)
    assert %{chart: "A", signed: signed, term: term} = here = read.("A")
    assert %{chart: "B", signed: opposite, term: ^term} = read.("B")
    assert opposite == Enum.map(signed, &CardRelationings.point(&1, "B"))
    assert read.("A") == here
    assert here.order == binding.reservation.digest
    assert here.turn == 1

    assert get_in(turn, ["reciprocalSuccession", "faceB"]) ==
             Enum.map(
               get_in(turn, ["reciprocalSuccession", "faceA"]),
               &CardRelationings.point(&1, "B")
             )
  end

  defp furnish(%{token: token}, path, id, text, pivot) do
    entered = cards(%{token: token})
    binding = InauguralComingAboard.successor_candidate(entered)

    {:ok, prospect} =
      InauguralComingAboard.successor_prospect(
        entered,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             Fixture.event(token, "inaugural_successor", %{
               "lock" => prospect,
               "face" => "A",
               "expected_sequence" => entered["sequence"],
               "expected_holding" => "personal"
             })

    assert {:ok, _, file} = Grounding.ordinary_resources(token, "personal", path, id, 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => file}
             })

    assert {:ok, _} = AtRestRestep.regard(token, cards(%{token: token}), "personal", pivot)

    for locality <- ~w(one two) do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end

    assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

    assert {:ok, staged} =
             room(token, %{
               "action" => "pending",
               "locality" => "two",
               "draft" => current["record"]["two"]["id"]
             })

    pending = staged["record"]["pending"]

    assert {:ok, _} =
             room(token, %{
               "action" => "elect",
               "pending" => pending["id"],
               "receiver" => pending["preparedReceiver"]
             })

    assert {:ok, lock} = AtRestRestep.lock(token, cards(%{token: token}), "personal")

    assert {:ok, _} =
             AtRestRestep.sweep(token, cards(%{token: token}), "personal", lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = TheatreStanding.current_turn(cards(%{token: token}))
  end

  defp room(token, request) do
    assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

    Grounding.rooming_operation(
      token,
      :ft,
      "personal",
      nil,
      Map.merge(request, %{
        "expected" => current["revision"],
        "frame" => current["frame"]["identity"]
      })
    )
  end

  defp offer(from, toward) do
    request = %{
      "purpose" => "situation-pathway",
      "pupil" => toward.name,
      "paired" => true,
      "acquired" => true
    }

    assert {:ok, %{prepared: prepared, conditioning: %{derivative: derivative}}} =
             pathway(from, "preview", request)

    assert %{
             "paired" => true,
             "file" => %{"revision" => revision},
             "course" => %{"order" => marks}
           } =
             derivative

    assert is_binary(revision) and is_binary(marks) and byte_size(marks) == 64

    assert {:ok, %{invitation: invitation}} =
             pathway(from, "offer", Map.put(request, "prepared", prepared))

    {invitation, derivative}
  end

  defp convey(from, toward, foreign) do
    {invitation, derivative} = offer(from, toward)
    input = %{"invitation" => invitation}
    issued = Enum.map([from, toward, foreign], &Repo.get!(Standing, &1.owner))

    for action <- ~w(regard receive) do
      assert {:error, :unauthorized_pathway} = pathway(foreign, action, input)
      assert {:error, :unauthorized_pathway} = pathway(toward, action, input, "work")
    end

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               toward.token,
               "personal",
               ["personal", -1, -1],
               "regard",
               input
             )

    assert {:ok, %{hailing: hailing}} = pathway(toward, "regard", input)
    assert hailing.originating.rooming == derivative["from"]
    assert hailing.receiving.rooming == derivative["toward"]
    assert hailing.term == derivative["digest"]
    assert hailing.source == derivative["file"]
    refute Map.has_key?(hailing, :derivative)
    refute Map.has_key?(hailing, :text)
    assert Enum.map([from, toward, foreign], &Repo.get!(Standing, &1.owner)) == issued
    assert {:ok, %{received: ^derivative}} = pathway(toward, "receive", input)
    assert {:error, :unauthorized_pathway} = pathway(from, "revoke", input)
    assert {:error, :unauthorized_pathway} = pathway(toward, "receive", input)
    assert {:ok, %{receipts: [^derivative]}} = pathway(toward, "read", %{})
    assert {:ok, %{receipts: []}} = pathway(foreign, "read", %{})
    assert {:ok, visit} = pathway(toward, "visit", %{"id" => derivative["id"]})
    assert visit.from == derivative["from"] and visit.toward == derivative["toward"]

    for key <- ~w(order count term road standing seventh turn) do
      assert Map.fetch!(visit, String.to_existing_atom(key)) ==
               Map.fetch!(derivative["course"], key)
    end

    assert visit.chart == "B"

    assert visit.signed ==
             Enum.map(
               derivative["course"]["seventh"]["carried"],
               &CardRelationings.point(&1, "B")
             )

    derivative
  end

  defp region(from, toward),
    do: pathway(from, "region", %{"pupil" => toward.name, "purpose" => "paired-eighth"})

  defp cards(%{token: token}), do: Grounding.diorama_standing(token).cards

  defp pathway(%{token: token}, action, request, scope \\ "personal") do
    assert {:ok, state} = Grounding.read(token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    Grounding.situation_pathway(token, scope, expected, action, request)
  end
end
