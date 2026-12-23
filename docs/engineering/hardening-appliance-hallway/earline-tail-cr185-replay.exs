Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR185Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    CardMotor,
    EmbodiedRegarding,
    FurnishingSurface,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_gobbs_bars_yt_earline_cr185_")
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
  test "both claimed owners recover each directed SIX receipt in both charts" do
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

    for {incoming, outgoing} <- [
          {a_reads.inward, b_reads.outward},
          {b_reads.inward, a_reads.outward}
        ] do
      assert Enum.map(incoming, & &1.resolution) == Enum.map(outgoing, & &1.resolution)
    end

    assert saved_rows([ft, tf, foreign]) == rows
  end

  @tag :tmp_dir
  @tag timeout: 120_000
  test "both seated owners keep their current addressed Hailing across twenty signed selections" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    furnish(ft, ["garden"], "garden-notes", "FT acquired source through FIVE", 9)
    furnish(tf, ["garden"], "garden-notes", "TF acquired source through own TWO", 9)

    for {profile, text} <- [{ft, "Independent FT saved TWO"}, {tf, "Independent TF saved TWO"}] do
      prepare_harbor(profile, text)
      assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
    end

    {inbound, toward_tf} = accept_harbor(ft, tf)
    {outbound, toward_ft} = accept_harbor(tf, ft)
    assert toward_tf.projected_hailing.registration != toward_ft.projected_hailing.registration
    assert toward_tf.projected_hailing.from.rooming == toward_ft.projected_hailing.toward.rooming
    assert toward_tf.projected_hailing.toward.rooming == toward_ft.projected_hailing.from.rooming

    for chart <- ~w(A B) do
      assert toward_tf.projected_hailing.charts[chart].from_five ==
               CardRelationings.point(FurnishingSurface.fifth_projection().point, chart)

      assert toward_ft.projected_hailing.charts[chart].from_five ==
               CardRelationings.point(FurnishingSurface.fifth_projection().point, chart)
    end

    [bar] =
      CardMotor.initial()
      |> then(fn state -> CardMotor.command(state, :ft, "card", %{"ordinal" => 2}) end)
      |> then(fn {:ok, state} -> CardMotor.geometry(CardMotor.view(state, "A")) end)
      |> Enum.flat_map(fn
        {"bar", paths} -> [paths]
        _ -> []
      end)

    assert [[[1.8, 2.4, -1], [4.2, 2.4, -1]]] = bar
    assert_in_delta FurnishingSurface.fifth_projection().angle, :math.pi() / 4, 1.0e-12
    assert toward_tf.projected_hailing.toward.regarding_from == "own TWO"
    assert toward_ft.projected_hailing.toward.regarding_from == "own TWO"

    rows = saved_rows([ft, tf, foreign])

    visible =
      for {owner, invitation, receipt} <- [{ft, outbound, toward_ft}, {tf, inbound, toward_tf}] do
        walk_selection(owner, invitation, receipt, bar)
      end

    assert visible == [2, 2]

    for {owner, invitation, receipt} <- [{ft, outbound, toward_ft}, {tf, inbound, toward_tf}] do
      entered = cards(owner)

      assert {:ok, selected} =
               Grounding.card_event(owner.token, :ft, "card", %{"ordinal" => 9}, entered)

      assert {:ok, regarded} = AtRestRestep.regard(owner.token, selected, "personal", 17)
      assert regarded["ordinal"] == 9
      assert FurnishingSurface.read(regarded)["prospect"]["pivot"] == 17
      assert regarded["traversaling_purchase"] == entered["traversaling_purchase"]

      assert {:ok, %{receipt: ^receipt}} =
               harbor(owner, "metadata", %{"invitation" => invitation})
    end

    changed = saved_rows([ft, tf, foreign])
    assert Enum.map(changed, &outside_motor/1) == Enum.map(rows, &outside_motor/1)
    assert List.last(changed) == List.last(rows)

    assert {:ok, tf_entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    tf = %{tf | token: tf_entrance}
    assert {:ok, %{receipt: ^toward_tf}} = harbor(tf, "metadata", %{"invitation" => inbound})
    assert saved_rows([ft, tf, foreign]) == changed

    assert {:error, :unauthorized_pathway} =
             harbor(foreign, "metadata", %{"invitation" => inbound})

    assert {:error, :unauthorized_pathway} =
             Grounding.harbor_exchange(tf.token, "personal", ["personal", -1, -1], "metadata", %{
               "invitation" => inbound,
               "purpose" => "harbor-regard"
             })

    assert {:ok, %{withdrawn: true}} = harbor(ft, "withdraw", %{"invitation" => inbound})
    assert {:error, :unauthorized_pathway} = harbor(tf, "metadata", %{"invitation" => inbound})
    assert {:ok, %{receipt: ^toward_ft}} = harbor(ft, "metadata", %{"invitation" => outbound})
    assert List.last(saved_rows([ft, tf, foreign])) == List.last(rows)
  end

  defp walk_selection(owner, invitation, receipt, bar) do
    initial = cards(owner)

    for {role, chart} <- [{:ft, "A"}, {:tf, "B"}], reduce: 0 do
      total ->
        start = CardMotor.view(cards(owner), chart)

        assert %{"seat" => seat, "sacral" => sacral} =
                 EmbodiedRegarding.read(0, "monitorPlane", nil, chart)

        assert seat != sacral

        visible =
          for ordinal <- Enum.to_list(0..9) ++ Enum.to_list(8..0//-1) do
            assert {:ok, selected} =
                     Grounding.card_event(
                       owner.token,
                       role,
                       "card",
                       %{"ordinal" => ordinal, "expected_holding" => "personal"},
                       cards(owner)
                     )

            view = CardMotor.view(selected, chart)
            assert view.card["ordinal"] == ordinal
            assert view.from == start.from
            assert view.zeroeth == start.zeroeth and view.equalization == start.equalization
            assert selected["traversaling_purchase"] == initial["traversaling_purchase"]
            assert selected["piece"] == initial["piece"]

            assert {:ok, %{receipt: ^receipt}} =
                     harbor(owner, "metadata", %{"invitation" => invitation})

            paths = for {"bar", paths} <- CardMotor.geometry(view), do: paths

            if ordinal == 2 do
              assert paths == [bar]
            else
              assert paths == []
            end

            if paths != [], do: ordinal
          end

        total + Enum.count(Enum.take(visible, 10), &is_integer/1)
    end
  end

  defp outside_motor(row),
    do: update_in(row.standing, ["lanes", "personal"], &Map.delete(&1, "cardMotor"))

  defp prepare_harbor(%{token: token} = profile, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => "1",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    assert {:ok, _} = AtRestRestep.regard(token, cards(profile), "personal", 17)
    plan = FurnishingSurface.ordinary_proposal(cards(profile))

    assert {:ok, _} =
             Fixture.event(token, "ordinary_square", %{"index" => 3, "bearing" => plan["bearing"]})

    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => read["stringRevision"]
               })
    end
  end

  defp accept_harbor(from, toward) do
    source = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = harbor(from, "own", source)

    selection =
      Map.merge(source, %{
        "binding" => own.source,
        "occasion" => own.occasion,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    assert {:ok, %{guard: inquiry}} = harbor(from, "inquire", selection)

    assert {:ok, %{harbor: section}} =
             harbor(from, "fashion", Map.put(selection, "guard", inquiry))

    offer =
      Map.merge(source, %{
        "binding" => section.source,
        "occasion" => section.occasion,
        "includeSection" => true,
        "pupil" => toward.name
      })

    assert {:ok, %{guard: prepared}} = harbor(from, "prepare", offer)

    assert {:ok, %{invitation: invitation}} =
             harbor(from, "hail", Map.put(offer, "guard", prepared))

    request = %{"invitation" => invitation}
    assert {:ok, %{review: %{turn: 1}, guard: guard}} = harbor(toward, "metadata", request)

    assert {:ok, %{receipt: receipt}} =
             harbor(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert receipt.issuing.turn == 1 and receipt.receiving.turn == 1
    assert {:ok, %{receipt: ^receipt}} = harbor(toward, "metadata", request)
    {invitation, receipt}
  end

  defp harbor(%{token: token}, action, request) do
    assert {:ok, state} = Grounding.read(token)
    guard = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]

    Grounding.harbor_exchange(
      token,
      "personal",
      guard,
      action,
      Map.put(request, "purpose", "harbor-regard")
    )
  end

  defp verify_direction_reads(owner, peer, relation) do
    assert {:error, :unauthorized_pathway} =
             pathway(owner, "visit", %{"id" => relation.outward.receipt})

    assert {:ok, visit} = pathway(peer, "visit", %{"id" => relation.outward.receipt})
    assert visit.from == relation.outward.from and visit.toward == relation.outward.toward
    assert visit.term == relation.outward.term

    views =
      for direction <- ~w(inward outward), into: %{} do
        {line, wrong} =
          if direction == "inward",
            do: {relation.inward, relation.outward},
            else: {relation.outward, relation.inward}

        pair =
          for chart <- ~w(A B) do
            assert {:ok, %{motor: %{direction: ^direction} = view}} =
                     motor(owner, peer, chart, %{
                       "direction" => direction,
                       "receipt" => line.receipt,
                       "term" => line.term
                     })

            verify_resolution(view, relation.id, line, chart)

            for substitution <- [%{"receipt" => wrong.receipt}, %{"term" => wrong.term}] do
              assert {:ok, %{motor: %{refusal: _}}} =
                       motor(
                         owner,
                         peer,
                         chart,
                         Map.merge(%{"direction" => direction}, substitution)
                       )
            end

            view
          end

        [a, b] = pair
        assert a.card["returnTo"] == b.card["id"] and b.card["returnTo"] == a.card["id"]

        assert b.resolution.finite_receiver ==
                 Enum.map(a.resolution.finite_receiver, &CardRelationings.point(&1, "B"))

        assert norm(
                 sub(
                   CardRelationings.native_point(b.resolution.law.hit.point, "B"),
                   a.resolution.law.hit.point
                 )
               ) < 1.0e-12

        assert_in_delta a.resolution.law.hit.parameter + b.resolution.law.hit.parameter,
                        1.0,
                        1.0e-12

        assert_in_delta a.resolution.law.hit.signed + b.resolution.law.hit.signed, 0.0, 1.0e-12
        {String.to_existing_atom(direction), pair}
      end

    assert {:ok, %{motor: a}} = motor(owner, peer, "A")
    assert a == hd(views.inward)

    assert {:ok, %{motor: %{refusal: _}}} =
             motor(owner, peer, "A", %{"direction" => "unavailable"})

    assert {:ok, %{motor: %{refusal: _}}} = motor(owner, peer, "C")
    views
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
