Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR182Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStorybooking,
    CardRelationings,
    FurnishingSurface,
    HeadTailRegistration,
    SameMaterialSource,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_gobbs_bars_yt_earline_cr182_")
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

  @tag :tmp_dir
  test "guarded Hailing, own TWO selection and a separately elected continuing TAIL" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    unrelated = Fixture.profile()
    unrelated_row = Repo.get!(Standing, unrelated.owner)
    assert ft.owner != tf.owner
    prepare(ft, ["garden"], "garden-notes", "Synthetic FT origin with repeated marks")
    prepare(tf, ["garden", "plans"], "garden-log", "Independent synthetic TF own TWO")
    acquire(ft, 9)
    source_cards = cards(ft)
    untouched_tf = cards(tf)
    round_trip(source_cards)
    assert TheatreStanding.current_turn(untouched_tf) == nil

    invitation = hail(ft, tf)
    request = %{"invitation" => invitation}
    issued = rows(ft, tf)
    assert {:error, :unauthorized_pathway} = exchange(unrelated, "metadata", request)
    assert {:error, :unauthorized_pathway} = exchange(ft, "metadata", request)
    assert {:error, :unauthorized_pathway} = exchange(tf, "metadata", request, "work")

    assert {:ok, %{review: review, guard: guard, receipt: nil}} =
             exchange(tf, "metadata", request)

    assert rows(ft, tf) == issued

    assert {:ok, %{"frame" => local}} =
             Grounding.rooming_fashion(tf.token, "personal", "read", nil)

    assert {:ok, %{"frame" => origin}} =
             Grounding.rooming_fashion(ft.token, "personal", "read", nil)

    assert review.prepared_receiver.frame == local["identity"]
    assert review.prepared_receiver.frame != origin["identity"]
    assert review.prepared_receiver.receiver.origin == local["two"]["pointB"]

    answer = Map.merge(request, %{"answer" => "receive-hailing", "guard" => guard})

    assert {:error, :unauthorized_pathway} =
             exchange(tf, "respond", Map.put(answer, "guard", nil))

    assert {:error, :unauthorized_pathway} = exchange(unrelated, "respond", answer)
    assert {:ok, %{receipt: read, hailingReceived: true}} = exchange(tf, "respond", answer)
    assert {:error, :unauthorized_pathway} = exchange(tf, "respond", answer)
    assert {:ok, %{receipt: ^read, guard: accepted}} = exchange(tf, "metadata", request)
    assert read.receiving_term == review.term
    assert read.inverse < 1.0e-9
    assert %{optical_approach: optics} = read
    assert optics.furnishing.provenance != optics.approaching.provenance
    assert optics.furnishing.ray != optics.approaching.ray
    assert optics.approaching.ray != optics.approaching.light
    assert optics.furnished_ray_in_approaching_chart.inverse_residual < 1.0e-9
    projected = read.projected_hailing
    assert review.projected_hailing == projected
    assert projected.registration == read.registration

    assert projected.from == %{
             office: "FIVE · Purchasing Surfacing",
             rooming: origin["identity"],
             turn: 1
           }

    assert %{
             office: "TENTH · addressed Hailing",
             rooming: rooming,
             turn: 0,
             regarding_from: "own TWO"
           } = projected.toward

    assert rooming == local["identity"]

    for key <- [:from_five, :own_two] do
      assert projected.charts["B"][key] == CardRelationings.point(projected.charts["A"][key], "B")
    end

    assert %{common_forward_point: nil, cuts: cuts} = optics.finite_following

    for {key, expected_u} <- [
          furnished: -0.486344054,
          own_ray: -0.486344054,
          own_light: -1.247733582
        ] do
      assert %{standing: "outside finite Screen", hit: %{uv: [u, _]}, return_to_origin: nil} =
               cuts[key]

      assert_in_delta u, expected_u, 1.0e-9
    end

    assert %{side: "before", distance: distance} = read.receiving_gap
    assert_in_delta distance, 0.053949487, 1.0e-9

    IO.puts(
      "Hailing point inverse #{read.inverse}; ray inverse #{optics.furnished_ray_in_approaching_chart.inverse_residual}; receiving gap #{inspect(read.receiving_gap)}"
    )

    assert %{common_forward_light: false, through_selected_span: false, mounted_width: nil} =
             read.finite_receiving

    assert {:ok, %{response: "returned"}} =
             exchange(
               tf,
               "respond",
               Map.merge(answer, %{"answer" => "returned", "guard" => accepted})
             )

    assert {:ok, %{receipt: returned, outcome: "returned", hailingReceived: true}} =
             exchange(tf, "metadata", request)

    assert returned.registration == read.registration
    assert returned.optical_approach == read.optical_approach

    assert {:ok, entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    refute entrance == tf.token
    tf = %{tf | token: entrance}
    assert {:ok, %{receipt: ^returned, outcome: "returned"}} = exchange(tf, "metadata", request)

    assert {:ok, %{outcome: "returned", term: source_term}} = exchange(ft, "outcome", request)
    assert %{binding: %{term: ^source_term}} = SameMaterialSource.read(source_cards)

    receiver_row = Repo.get!(Standing, tf.owner)
    assert [reference_map] = stored_references(receiver_row.standing)
    assert [{nonce, reference}] = Map.to_list(reference_map)
    assert is_binary(nonce) and is_binary(reference) and reference == read.registration

    assert {:error, :unauthorized_pathway} = exchange(tf, "withdraw", request)
    assert {:ok, %{withdrawn: true}} = exchange(ft, "withdraw", request)
    assert {:error, :unauthorized_pathway} = exchange(tf, "metadata", request)
    assert {:error, :unauthorized_pathway} = exchange(tf, "respond", answer)
    assert Repo.get!(Standing, tf.owner) == receiver_row
    assert cards(ft) == source_cards
    assert cards(tf) == untouched_tf
    assert Repo.get!(Standing, unrelated.owner) == unrelated_row

    acquire(tf, 9)
    assert_issue(cards(tf), 1, 1)
    reverse = hail(tf, ft)

    assert {:ok, %{review: nil, receipt: nil, guard: reverse_guard}} =
             exchange(ft, "metadata", %{"invitation" => reverse})

    before_rejection = rows(ft, tf)

    assert {:error, :unauthorized_pathway} =
             exchange(ft, "respond", %{
               "invitation" => reverse,
               "answer" => "receive-hailing",
               "guard" => reverse_guard
             })

    assert rows(ft, tf) == before_rejection
    round_trip(cards(tf))
    round_trip(cards(ft))

    first = cards(tf)
    first_turn = TheatreStanding.current_turn(first)
    stage_successor(tf, 1, "The next independently selected mark")
    assert TheatreStanding.current_turn(cards(tf)) == first_turn
    assert_issue(cards(tf), 1, 1)
    assert cards(ft) == source_cards

    assert_receiver_refusal(ft, tf, hail(ft, tf))
    before_sweep = cards(tf)
    assert {:ok, lock} = AtRestRestep.lock(tf.token, before_sweep, "personal")

    assert %{prepared: %{preceding: 1}, token: token} =
             AtRestRestep.read(cards(tf), "personal", lock)

    assert token == lock.token
    sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
    locked = Repo.get!(Standing, tf.owner)

    assert {:error, _} =
             AtRestRestep.sweep(tf.token, cards(tf), "personal", lock, %{
               sweep
               | "from" => [300, 54],
                 "toward" => [300, 0]
             })

    assert Repo.get!(Standing, tf.owner) == locked
    assert {:ok, _} = AtRestRestep.sweep(tf.token, cards(tf), "personal", lock, sweep)
    second = cards(tf)
    assert_issue(second, 2, 0)
    turn = TheatreStanding.current_turn(second)

    assert %{turn: 2, chart: "A", term: received_term, plane: plane} =
             a =
             HeadTailRegistration.acquired(turn, "A")

    assert %{turn: 2, chart: "B", term: ^received_term, inverse_error: residual, plane: reflected} =
             HeadTailRegistration.acquired(turn, "B")

    assert reflected == Enum.map(plane, &CardRelationings.point(&1, "B"))
    assert residual < 1.0e-9
    assert HeadTailRegistration.acquired(turn, "A") == a

    previous = first_turn["reciprocalSuccession"]
    current = TheatreStanding.current_turn(second)["reciprocalSuccession"]

    assert Map.take(current["savedRooming"]["predecessor"], ~w(turn material revision)) ==
             previous["headTail"]["result"]

    assert previous["savedRooming"]["pending"] != current["savedRooming"]["pending"]

    assert %{"turn" => 2, "material" => material, "revision" => term} =
             current["headTail"]["result"]

    assert material == current["material"] and term == current["revision"]

    assert current["headTail"]["head"]["authoredPredecessor"] ==
             previous["ribbonSection"]["authoredHead"]

    assert current["headTail"]["tail"]["point"] ==
             current["stringingCustody"]["chaining"]["terminal"]

    saved = Repo.get!(Standing, tf.owner)
    assert {:error, _} = AtRestRestep.sweep(tf.token, second, "personal", lock, sweep)
    assert Repo.get!(Standing, tf.owner) == saved

    assert {:ok, entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    tf = %{tf | token: entrance}
    assert cards(tf) == second
    assert Repo.get!(Standing, tf.owner) == saved
    assert cards(ft) == source_cards
    assert Repo.get!(Standing, unrelated.owner) == unrelated_row

    select_successor(tf, 2, "A later own TWO prospect")
    assert_issue(cards(tf), 2, 0)
    assert_receiver_refusal(ft, tf, hail(ft, tf))
  end

  defp assert_receiver_refusal(from, toward, invitation) do
    request = %{"invitation" => invitation}
    snapshot = rows(from, toward)

    assert {:ok, %{review: nil, receipt: nil, guard: guard}} =
             exchange(toward, "metadata", request)

    assert {:error, :unauthorized_pathway} =
             exchange(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert rows(from, toward) == snapshot
  end

  defp assert_issue(cards, turn, remaining) do
    assert %{
             "index" => ^turn,
             "reciprocalSuccession" => %{
               "isolatedExtent" => %{
                 "turn" => ^turn,
                 "issued" => 1,
                 "remaining" => ^remaining,
                 "physicalPayout" => nil
               }
             }
           } =
             TheatreStanding.current_turn(cards)
  end

  defp select_successor(%{token: token} = profile, turn, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden", "plans"], "garden-log", 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => to_string(turn),
               "text" => text,
               "draft_source" => %{"path" => ["garden", "plans"], "descriptor" => file}
             })

    assert {:ok, _} = AtRestRestep.regard(token, cards(profile), "personal", 17)

    assert %{"from" => ^turn, "draftDigest" => digest} =
             FurnishingSurface.ordinary_proposal(cards(profile))

    assert %{"turn" => ^turn, "revision" => ^digest, "pivot" => 17} =
             FurnishingSurface.read(cards(profile))["prospect"]
  end

  defp stage_successor(%{token: token} = profile, turn, text) do
    select_successor(profile, turn, text)

    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => read["stringRevision"]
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
  end

  defp stored_references(%{"hailingReceipts" => references} = branch) do
    [references | stored_references(Map.delete(branch, "hailingReceipts"))]
  end

  defp stored_references(branch) when is_map(branch),
    do: Enum.flat_map(Map.values(branch), &stored_references/1)

  defp stored_references(branch) when is_list(branch),
    do: Enum.flat_map(branch, &stored_references/1)

  defp stored_references(_), do: []

  defp rows(ft, tf), do: Enum.map([ft, tf], &Repo.get!(Standing, &1.owner))

  defp hail(from, toward) do
    source = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = exchange(from, "own", source)

    selection =
      Map.merge(source, %{
        "binding" => own.source,
        "occasion" => own.occasion,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    assert {:ok, %{guard: inquiry}} = exchange(from, "inquire", selection)

    assert {:ok, %{harbor: section}} =
             exchange(from, "fashion", Map.put(selection, "guard", inquiry))

    offer =
      Map.merge(source, %{
        "binding" => section.source,
        "occasion" => section.occasion,
        "includeSection" => true,
        "pupil" => toward.name
      })

    assert {:ok, %{guard: prepared}} = exchange(from, "prepare", offer)

    assert {:ok, %{invitation: invitation}} =
             exchange(from, "hail", Map.put(offer, "guard", prepared))

    invitation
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

  defp prepare(%{token: token}, path, id, text) do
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

    for locality <- ~w(one two) do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end
  end

  defp acquire(%{token: token}, pivot) do
    assert {:ok, _} = AtRestRestep.regard(token, cards(%{token: token}), "personal", pivot)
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
    assert {:ok, _} = Fixture.appoint(token, cards(%{token: token}))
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

  defp cards(%{token: token}), do: Grounding.diorama_standing(token).cards

  defp exchange(%{token: token}, action, request, scope \\ "personal") do
    assert {:ok, state} = Grounding.read(token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]

    Grounding.harbor_exchange(
      token,
      scope,
      expected,
      action,
      Map.put(request, "purpose", "harbor-regard")
    )
  end
end
