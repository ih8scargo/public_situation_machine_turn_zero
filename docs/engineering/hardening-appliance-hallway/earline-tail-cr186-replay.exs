Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR186Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    CardMotor,
    AtRestScene,
    BoundedStageOne,
    ProjectioningLaw,
    FurnishingSurface,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_gobbs_bars_yt_earline_cr186_")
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
  test "held HERE references and one furnished course survive two independently elected TAILs" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    foreign_row = Repo.get!(Standing, foreign.owner)
    place(ft)
    place(tf)
    prepare_harbor(ft, "A repeated A · same File")
    prepare_harbor(tf, "B distinct File B · at zero")
    first_ft = acquire(ft)
    assert {:ok, _} = Fixture.appoint(ft.token, cards(ft))
    retained = Enum.map([ft, tf], &here_support/1)
    refute hd(retained).reservation_scope == List.last(retained).reservation_scope

    a_course = furnished_course(first_ft)
    {initial, zero} = accept_harbor(ft, tf)
    assert_hailing(zero, tf, 0)
    assert %{office: "RE-SEATING FOR Standing"} = zero.reseating
    verify_working_bar(tf, zero)
    assert turn_index(tf) == 0

    assert {:error, :unauthorized_pathway} =
             harbor(foreign, "metadata", %{"invitation" => initial})

    assert Enum.map([ft, tf], &here_support/1) == retained

    first_tf = acquire(tf)
    assert {:ok, _} = Fixture.appoint(tf.token, cards(tf))
    assert {:error, :unauthorized_pathway} = harbor(tf, "metadata", %{"invitation" => initial})
    prepare_harbor(ft, "A continuing independently at one")
    prepare_harbor(tf, "B continuing independently at one")

    first_pathway = convey(ft, tf, foreign)
    reverse_pathway = convey(tf, ft, foreign)
    assert {:ok, %{tuple_ships: before_pathways}} = region(tf, ft)
    assert before_pathways.inward.receipt == first_pathway["id"]
    assert before_pathways.outward.receipt == reverse_pathway["id"]

    {_, reverse} = accept_harbor(tf, ft)
    assert_hailing(reverse, ft, 1)
    refute reverse.issuing_term == zero.issuing_term
    {one_invitation, one} = accept_harbor(ft, tf)
    assert_hailing(one, tf, 1)
    assert %{office: "RE-SEATING FOR Standing"} = one.reseating
    verify_working_bar(tf, one)
    verify_working_bar(ft, reverse)

    assert Map.take(one, [:particular, :issuing_term, :bounds, :order]) ==
             Map.take(zero, [:particular, :issuing_term, :bounds, :order])

    row_before_withdrawal = Repo.get!(Standing, tf.owner)
    assert {:ok, %{withdrawn: true}} = harbor(ft, "withdraw", %{"invitation" => one_invitation})

    assert {:error, :unauthorized_pathway} =
             harbor(tf, "metadata", %{"invitation" => one_invitation})

    assert Repo.get!(Standing, tf.owner) == row_before_withdrawal
    {current, staged} = accept_harbor(ft, tf)
    assert_hailing(staged, tf, 1)

    second_tf = acquire(tf)

    assert second_tf["reciprocalSuccession"]["firstXt"]["origin"] ==
             first_tf["reciprocalSuccession"]["firstXt"]["origin"]

    assert second_tf["reciprocalSuccession"]["pinning"] ==
             first_tf["reciprocalSuccession"]["headTail"]["tail"]["point"]

    assert second_tf["reciprocalSuccession"]["isolatedExtent"]["remaining"] == 0
    assert first_tf["reciprocalSuccession"]["isolatedExtent"]["remaining"] == 1
    assert {:error, :unauthorized_pathway} = harbor(tf, "metadata", %{"invitation" => current})

    prepare_harbor(tf, "B current signed saved TWO after the second acquisition")

    assert {:error, :unauthorized_pathway} =
             pathway(tf, "visit", %{"id" => first_pathway["id"]})

    next_pathway = convey(ft, tf, foreign)

    assert Map.take(next_pathway, ~w(from file digest course)) ==
             Map.take(first_pathway, ~w(from file digest course))

    refute next_pathway["id"] == first_pathway["id"]
    refute next_pathway["toward"] == first_pathway["toward"]

    prepared = FurnishingSurface.ordinary_proposal(cards(tf))
    assert %{"developed" => length} = FurnishingSurface.road_registration(prepared)
    assert_in_delta length, 0.0, 1.0e-12

    {two_invitation, two} = accept_harbor(ft, tf)
    assert_hailing(two, tf, 2)
    assert two[:reseating] == nil
    verify_working_bar(tf, two)

    assert Map.take(two, [:particular, :issuing_term, :bounds, :order]) ==
             Map.take(zero, [:particular, :issuing_term, :bounds, :order])

    assert furnished_course(TheatreStanding.current_turn(cards(ft))) == a_course
    assert Enum.map([ft, tf], &here_support/1) == retained

    rows = saved_rows([ft, tf, foreign])

    assert {:ok, entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    tf = %{tf | token: entrance}
    assert {:ok, %{receipt: ^two}} = harbor(tf, "metadata", %{"invitation" => two_invitation})
    assert saved_rows([ft, tf, foreign]) == rows
    assert List.last(rows) == foreign_row

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    law = sources |> BoundedStageOne.phase_registration() |> ProjectioningLaw.read()
    assert {:ok, workshop} = ProjectioningLaw.workshop_projection(law, "A")
    assert_in_delta workshop.forward.parameter, 0.6, 1.0e-12
    assert_in_delta workshop.reverse.parameter, 0.4, 1.0e-12
    assert {:error, _} = ProjectioningLaw.require_integrated(law)
  end

  defp verify_working_bar(profile, receipt) do
    row = Repo.get!(Standing, profile.owner)
    current = cards(profile)
    identity = local_frame(profile)["identity"]

    [a, b] =
      for {chart, role} <- [{"A", :ft}, {"B", :tf}] do
        receiver = %{
          identity: identity,
          phase: "prepared",
          corners: receipt.projected_hailing.charts[chart].receiving_screen
        }

        expected = CardMotor.originating_bar(current, chart, receiver)

        samples =
          for ordinal <- 0..9 do
            assert {:ok, presented} =
                     CardMotor.command(current, role, "card", %{"ordinal" => ordinal})

            assert CardMotor.view(presented, chart).card["ordinal"] == ordinal
            bar = CardMotor.originating_bar(presented, chart, receiver)
            assert Map.delete(bar, :sequence) == Map.delete(expected, :sequence)
            assert bar.two.own_plane == receiver
            assert bar.turn == receipt.receiving.turn
            assert bar.five.point == receipt.projected_hailing.charts[chart].from_five
            assert bar.bar.endpoints != bar.bar.working.endpoints
            assert {:ok, regard} = CardMotor.regard_bar(presented, bar, "1")
            assert regard.toward == bar.five.point
            assert {:error, :unregistered_bar_station} = CardMotor.regard_bar(presented, bar, "6")
            %{bar: bar, regard: regard}
          end

        assert [one] = Enum.uniq(samples)
        one
      end

    assert b.bar.one.seat == CardRelationings.point(a.bar.one.seat, "B")
    assert b.bar.zero.ground == CardRelationings.point(a.bar.zero.ground, "B")
    assert b.regard.from == CardRelationings.point(a.regard.from, "B")
    assert Repo.get!(Standing, profile.owner) == row
  end

  defp assert_hailing(receipt, recipient, index) do
    assert receipt.receiving.turn == index
    assert receipt.standing.acquisition == %{standing: "held", turn: nil, tail_pinning: nil}
    assert receipt.optical_approach.finite_following.common_forward_point == nil
    assert receipt.projected_hailing.toward.rooming == local_frame(recipient)["identity"]
    a = receipt.projected_hailing.charts["A"]
    b = receipt.projected_hailing.charts["B"]
    assert b.own_two == CardRelationings.point(a.own_two, "B")
    assert b.receiving_screen == Enum.map(a.receiving_screen, &CardRelationings.point(&1, "B"))
  end

  defp here_support(profile) do
    frame = local_frame(profile)
    row = Repo.get!(Standing, profile.owner)

    %{
      reservation_scope: frame["reservationScope"],
      anchor: frame["anchor"],
      localities: Map.take(frame, ~w(one two holding room)),
      folder: get_in(row.standing, ["lanes", "personal", "folder"]),
      from: CardMotor.view(cards(profile), "A").from
    }
  end

  defp local_frame(%{token: token}) do
    assert {:ok, %{"frame" => frame}} = Grounding.rooming_fashion(token, "personal", "read", nil)
    frame
  end

  defp furnished_course(turn) do
    receipt = turn["reciprocalSuccession"]

    %{
      bearing: turn["bearing"],
      road: receipt["road"]["registration"],
      custody: receipt["stringingCustody"],
      original: Map.take(receipt, ~w(material revision authoredOrigin))
    }
  end

  defp turn_index(profile),
    do: (TheatreStanding.current_turn(cards(profile)) || %{})["index"] || 0

  defp place(%{token: token} = profile) do
    entered = cards(profile)
    binding = InauguralComingAboard.successor_candidate(entered)

    assert {:ok, prospect} =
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
  end

  defp acquire(%{token: token} = profile) do
    prior = TheatreStanding.current_turn(cards(profile))
    next = turn_index(profile) + 1
    assert {:ok, rooming} = Grounding.rooming_fashion(token, "personal", "read", nil)

    assert {:ok, staged} =
             room(token, %{
               "action" => "pending",
               "locality" => "two",
               "draft" => rooming["record"]["two"]["id"]
             })

    head = staged["record"]["pending"]
    assert is_map(head["headComputation"])
    assert staged["record"]["election"] == nil
    assert TheatreStanding.current_turn(cards(profile)) == prior

    assert {:ok, %{pending: nil} = unelected} =
             AtRestRestep.lock(token, cards(profile), "personal")

    before_election = Repo.get!(Standing, profile.owner)

    direction = %{
      "token" => unelected.token,
      "face" => "A",
      "from" => [300, 0],
      "toward" => [300, 54]
    }

    assert {:error, reason} =
             AtRestRestep.sweep(token, cards(profile), "personal", unelected, direction)

    assert reason =~ "receiver election"
    assert Repo.get!(Standing, profile.owner) == before_election

    assert {:ok, elected} =
             room(token, %{
               "action" => "elect",
               "pending" => head["id"],
               "receiver" => head["preparedReceiver"]
             })

    assert elected["record"]["election"]["tailComputation"]["headComparison"] ==
             head["headComputation"]["comparisonReceipt"]

    assert TheatreStanding.current_turn(cards(profile)) == prior

    assert {:ok, lock} = AtRestRestep.lock(token, cards(profile), "personal")
    command = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
    locked = Repo.get!(Standing, profile.owner)

    for alternate <- [
          %{command | "from" => [300, 54], "toward" => [300, 0]},
          %{command | "toward" => [300, 0]}
        ] do
      assert {:error, _} = AtRestRestep.sweep(token, cards(profile), "personal", lock, alternate)
      assert Repo.get!(Standing, profile.owner) == locked
    end

    assert {:ok, _} = AtRestRestep.sweep(token, cards(profile), "personal", lock, command)

    assert %{"index" => ^next, "reciprocalSuccession" => receipt} =
             turn =
             TheatreStanding.current_turn(cards(profile))

    assert %{"issued" => 1, "turn" => ^next} = receipt["isolatedExtent"]

    assert receipt["headTail"]["predecessor"] ==
             get_in(prior || %{}, ~w(reciprocalSuccession headTail result))

    assert receipt["headTail"]["head"]["projected"]["toward"] ==
             receipt["headTail"]["tail"]["point"]

    assert receipt["headTail"]["tail"]["point"] ==
             receipt["stringingCustody"]["chaining"]["terminal"]

    saved = Repo.get!(Standing, profile.owner)
    assert {:error, _} = AtRestRestep.sweep(token, cards(profile), "personal", lock, command)
    assert Repo.get!(Standing, profile.owner) == saved
    turn
  end

  defp prepare_harbor(%{token: token} = profile, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => to_string(turn_index(profile)),
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    assert {:ok, _} =
             AtRestRestep.regard(
               token,
               cards(profile),
               "personal",
               if(turn_index(profile) == 0, do: 9, else: 17)
             )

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

    section =
      if own.occasion do
        own
      else
        selection =
          Map.merge(source, %{
            "binding" => own.source,
            "occasion" => own.occasion,
            "bearing" => "provision",
            "start" => 3,
            "count" => 8
          })

        assert {:ok, %{guard: inquiry}} = harbor(from, "inquire", selection)

        assert {:ok, %{harbor: selected}} =
                 harbor(from, "fashion", Map.put(selection, "guard", inquiry))

        selected
      end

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
    index = turn_index(toward)

    assert {:ok, %{review: %{turn: ^index, prepared_receiver: prepared}, guard: guard}} =
             harbor(toward, "metadata", request)

    assert prepared.frame == local_frame(toward)["identity"]

    assert {:error, :unauthorized_pathway} =
             harbor(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => "stale"})
             )

    assert {:ok, %{receipt: receipt}} =
             harbor(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert receipt.issuing.turn == turn_index(from) and receipt.receiving.turn == index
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
