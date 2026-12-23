Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR184Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_gobbs_bars_yt_earline_cr184_")
    File.chmod!(root, 0o700)
    app = :public_situation_machine_turn_zero

    for {key, value} <- [
          dev_routes: true,
          private_machine: [synthetic_restep: true, database: database, fixture_extents: 2]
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

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1]

  @tag :tmp_dir
  test "the Motor qualifies approaching SIX and keeps the separate outward receipt scoped" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    assert ft.owner != tf.owner
    furnish(ft, ["garden"], "garden-notes", "Synthetic FT source for the other seat", 9)

    furnish(
      tf,
      ["garden", "plans"],
      "garden-log",
      "Independent TF source for the opposite seat",
      9
    )

    assert {:error, :unauthorized_pathway} = region(ft, tf)
    {withdrawn, _} = offer(ft, tf)
    assert {:ok, %{revoked: true}} = pathway(ft, "revoke", %{"invitation" => withdrawn})
    assert {:error, :unauthorized_pathway} = pathway(tf, "receive", %{"invitation" => withdrawn})
    forward = convey(ft, tf, foreign)
    assert {:error, :unauthorized_pathway} = region(tf, ft)
    reverse = convey(tf, ft, foreign)
    refute forward["id"] == reverse["id"]
    refute forward["digest"] == reverse["digest"]

    assert {:ok, %{tuple_ships: a}} = region(ft, tf)
    assert {:ok, %{tuple_ships: b}} = region(tf, ft)
    assert a.id == b.id
    assert a.outward == b.inward and a.inward == b.outward
    assert a.outward.receipt == forward["id"] and b.outward.receipt == reverse["id"]
    assert a.outward.from == a.inward.toward and a.inward.from == a.outward.toward

    rows = saved_rows([ft, tf, foreign])

    for profile <- [ft, tf] do
      assert %{
               "index" => 1,
               "reciprocalSuccession" => %{
                 "isolatedExtent" => %{"opening" => 2, "issued" => 1, "remaining" => 1}
               }
             } = TheatreStanding.current_turn(cards(profile))
    end

    a_reads = verify_direction_reads(ft, tf, a)
    b_reads = verify_direction_reads(tf, ft, b)
    assert {:error, :unauthorized_pathway} = motor(foreign, ft, "A")
    assert {:error, :unauthorized_pathway} = pathway(tf, "region", motor_query(ft, "A"), "work")

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               tf.token,
               "personal",
               ["personal", -1, -1],
               "region",
               motor_query(ft, "A")
             )

    assert saved_rows([ft, tf, foreign]) == rows

    assert {:ok, entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    assert {:error, :unauthorized} = Grounding.read(tf.token)
    tf = %{tf | token: entrance}
    assert verify_direction_reads(tf, ft, b) == b_reads
    assert verify_direction_reads(ft, tf, a) == a_reads
    assert saved_rows([ft, tf, foreign]) == rows
  end

  @tag :tmp_dir
  test "two lawful pivots keep the peer receipt and finite frame tied to their own direction" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    furnish(ft, ["garden"], "garden-notes", "First signed source at nine degrees", 9)

    furnish(
      tf,
      ["garden", "plans"],
      "garden-log",
      "Second signed source at seventeen degrees",
      17
    )

    forward = convey(ft, tf, foreign)
    reverse = convey(tf, ft, foreign)
    assert {:ok, %{tuple_ships: a}} = region(ft, tf)
    assert {:ok, %{tuple_ships: b}} = region(tf, ft)
    assert a.outward == b.inward and a.inward == b.outward
    assert a.outward.receipt == forward["id"] and b.outward.receipt == reverse["id"]
    refute a.inward.receiving_geometry.corners == a.outward.receiving_geometry.corners
    rows = saved_rows([ft, tf, foreign])

    [a_point, b_point] =
      for {owner, peer, relation} <- [{ft, tf, a}, {tf, ft, b}] do
        views =
          for chart <- ~w(A B) do
            assert {:ok, %{motor: %{resolution: %{law: law} = resolution}}} =
                     motor(owner, peer, chart, %{"receipt" => relation.inward.receipt})

            assert resolution.occurrence.receipt == relation.inward.receipt

            assert resolution.finite_receiver ==
                     Enum.map(
                       relation.inward.receiving_geometry.corners,
                       &CardRelationings.point(CardRelationings.native_point(&1, "B"), chart)
                     )

            assert law.hit.inside and law.inverse_residual < 1.0e-12
            law.hit.point
          end

        [point, opposite] = views
        assert norm(sub(CardRelationings.native_point(opposite, "B"), point)) < 1.0e-12
        point
      end

    separation = norm(sub(a_point, b_point))
    assert separation > 1.0e-9
    IO.puts("Independent 9° and 17° receipt contacts are #{separation} EX-TENT apart")

    assert saved_rows([ft, tf, foreign]) == rows
  end

  defp verify_direction_reads(owner, peer, relation) do
    assert {:error, :unauthorized_pathway} =
             pathway(owner, "visit", %{"id" => relation.outward.receipt})

    assert {:ok, visit} = pathway(peer, "visit", %{"id" => relation.outward.receipt})
    assert visit.from == relation.outward.from and visit.toward == relation.outward.toward
    assert visit.term == relation.outward.term

    pair =
      for chart <- ~w(A B) do
        assert {:ok, %{motor: view}} = motor(owner, peer, chart)

        assert {:ok, %{motor: ^view}} =
                 motor(owner, peer, chart, %{"receipt" => relation.inward.receipt})

        verify_resolution(view, relation.id, relation.inward, chart)

        assert {:ok, %{motor: %{refusal: _}}} =
                 motor(owner, peer, chart, %{"receipt" => relation.outward.receipt})

        assert {:ok, %{motor: %{refusal: _}}} =
                 motor(owner, peer, chart, %{
                   "direction" => "outward",
                   "receipt" => relation.outward.receipt
                 })

        view
      end

    [a, b] = pair
    a_law = a.resolution.law
    b_law = b.resolution.law
    assert a.card["returnTo"] == b.card["id"] and b.card["returnTo"] == a.card["id"]

    assert b.resolution.finite_receiver ==
             Enum.map(a.resolution.finite_receiver, &CardRelationings.point(&1, "B"))

    assert norm(sub(CardRelationings.native_point(b_law.hit.point, "B"), a_law.hit.point)) <
             1.0e-12

    assert_in_delta a_law.hit.parameter + b_law.hit.parameter, 1.0, 1.0e-12
    assert_in_delta a_law.hit.signed + b_law.hit.signed, 0.0, 1.0e-12

    assert {:ok, %{motor: ^a}} = motor(owner, peer, "A")
    assert {:ok, %{motor: %{refusal: _}}} = motor(owner, peer, "C")

    for chart <- ~w(A B), ordinal <- 0..9, ordinal != 6 do
      assert {:ok, %{motor: %{card: %{"ordinal" => ^ordinal}, resolution: %{refusal: _}}}} =
               motor(owner, peer, chart, %{"ordinal" => ordinal})
    end

    pair
  end

  defp verify_resolution(view, relation_id, line, chart) do
    assert %{
             relation: ^relation_id,
             chart: ^chart,
             resolution: %{
               law: law,
               occurrence: occurrence,
               finite_receiver: [_, _, _, _] = screen
             }
           } = view

    assert occurrence ==
             line
             |> Map.take([:receipt, :file, :from, :toward, :turn, :term, :station, :chaining])
             |> Map.put(:holding, "personal")

    assert screen ==
             Enum.map(
               line.receiving_geometry.corners,
               &CardRelationings.point(CardRelationings.native_point(&1, "B"), chart)
             )

    assert law.scope == "Regarding" and law.chart == chart
    assert law.inverse_residual < 1.0e-12
    assert %{inside: true, uv: [u, v]} = law.hit
    assert law.segment == [3, 4]
    assert_in_delta u, 0.553789728, 1.0e-9
    assert_in_delta v, 0.922707355, 1.0e-9
    assert_in_delta law.radial_clearance, 1.360016694, 1.0e-9
  end

  defp saved_rows(profiles), do: Enum.map(profiles, &Repo.get!(Standing, &1.owner))

  defp motor(owner, peer, chart, extra \\ %{}),
    do: pathway(owner, "region", motor_query(peer, chart, extra))

  defp motor_query(peer, chart, extra \\ %{}),
    do: %{
      "pupil" => peer.name,
      "purpose" => "paired-eighth",
      "motor" => Map.merge(%{"chart" => chart, "ordinal" => 6}, extra)
    }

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
