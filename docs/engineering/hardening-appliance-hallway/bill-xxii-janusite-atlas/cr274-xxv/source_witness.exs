Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR274SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    InauguralComingAboard,
    ThereHereRegard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive
  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr274_xxv_")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => database
    }

    previous = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    old_routes = Application.fetch_env(@app, :dev_routes)
    old_launch = Application.fetch_env(@app, :private_machine)
    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)
    Application.put_env(@app, :private_machine, database: database, synthetic_restep: false)

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      restore(:dev_routes, old_routes)
      restore(:private_machine, old_launch)
    end)

    :ok
  end

  test "B's exact acquired-source Cartridge binds into CENTER and B58 with both ordinary material writer boundaries held",
       %{conn: conn} do
    b = Fixture.profile()
    a = Fixture.profile()
    other = Fixture.profile()
    b_file = prepare(b, "B's own synthetic receiving File")
    a_file = prepare(a, "A repeated A · same File")
    save(b)

    # Only the established source fixture uses the isolated synthetic release.
    build = Application.fetch_env!(@app, :private_machine)
    Application.put_env(@app, :private_machine, Keyword.put(build, :synthetic_restep, true))
    acquire(a)
    Application.put_env(@app, :private_machine, build)
    refute AtRestRestep.synthetic?()

    other_before = snapshot(other)
    b_native = cards(b)
    a_native = cards(a)

    discarded = cartridge_offer(a, b, true)
    assert {:ok, %{revoked: true}} = cartridge(a, "revoke", discarded)
    assert {:error, :unauthorized_pathway} = cartridge(b, "regard", discarded)
    granted = cartridge_offer(a, b, true)
    b_pre_receive = snapshot(b)
    a_offered = snapshot(a)
    assert {:error, :unauthorized_pathway} = cartridge(other, "regard", granted)
    assert {:ok, %{hailing: regarding}} = cartridge(b, "regard", granted)
    refute Map.has_key?(regarding, :derivative)
    assert snapshot(b) == b_pre_receive
    assert snapshot(a) == a_offered
    assert {:ok, %{received: content}} = cartridge(b, "receive", granted)
    assert {:error, :unauthorized_pathway} = cartridge(b, "receive", granted)
    assert content["from"] != content["toward"]
    assert content["file"]["id"] == a_file["id"]

    invitation = offer(a, b)
    assert {:error, :unauthorized_pathway} = exchange(other, "metadata", invitation)
    assert {:ok, %{guard: guard}} = exchange(b, "metadata", invitation)

    assert {:ok, %{receipt: hailing}} =
             exchange(
               b,
               "respond",
               Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert {:ok, %{receipts: [^content]}} = receipts(b)
    refute hailing.registration == content["id"]

    assert %{wall_facing: nil, bearing: %{degrees: bearing}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert {:ok, _} =
             Fixture.event(b.token, "ordinary_square", %{"index" => 3, "bearing" => bearing})

    b_packet = stage_packet(invitation, hailing, "B")
    a_packet = stage_packet(invitation, hailing, "A")

    assert {:error, :unauthorized_pathway} =
             exchange(
               b,
               "stage-center",
               Map.put(b_packet, "pathway_receipt", "other signed occurrence")
             )

    assert {:error, :unauthorized_pathway} =
             exchange(b, "stage-center", Map.put(b_packet, "direction", "outward"))

    assert {:error, :unauthorized_pathway} =
             exchange(b, "stage-center", Map.update!(b_packet, "center", &add(&1, [0.01, 0, 0])))

    assert {:error, :unauthorized_pathway} =
             exchange(b, "stage-center", Map.put(b_packet, "term", "other authored TERM"))

    assert {:ok, %{stage: b_stage}} = exchange(b, "stage-center", b_packet)
    assert b_stage.path.receipt == content["id"]
    assert b_stage.path.term == content["digest"]
    assert b_stage.path.road == content["course"]["road"]
    assert b_stage.path.file["id"] == a_file["id"]
    assert b_stage.direction == %{from: content["from"], toward: content["toward"]}
    assert b_stage.acquisition == nil
    assert b_stage.interim_standing.four.ordered_center_matches

    assert {:ok, %{ordinary_five: b_five}} = center(b, b_packet, "elect-five")
    assert {:error, :unauthorized_pathway} = center(b, b_packet, "elect-five")
    assert {:error, :unauthorized_pathway} = center(other, b_packet, "read-five")
    b_after_election = snapshot(b)
    a_after_election = snapshot(a)
    assert {:ok, %{ordinary_five: a_chart}} = center(b, a_packet, "read-five")
    assert {:ok, %{stage: a_stage}} = center(b, a_packet, "read-center")
    assert a_chart.receipt == b_five.receipt
    assert a_chart.screen == b_five.screen
    assert a_stage.path.receipt == content["id"]
    assert a_stage.path.term == b_stage.path.term
    assert a_stage.path.road == b_stage.path.road
    assert a_stage.path.bearing.signed == -b_stage.path.bearing.signed
    assert_projection(b_five.retained_four.point, a_chart.retained_four.point)

    Enum.zip(b_five.retained_four.corners, a_chart.retained_four.corners)
    |> Enum.each(fn {signed, native} -> assert_projection(signed, native) end)

    attachment = b_five.purchase_section.zero_i.purchasing_surface.five_mounting
    assert attachment.recipient.file == b_file["id"]
    assert attachment.recipient.file_revision == b_file["revision"]
    assert attachment.recipient.frame == content["toward"]
    assert attachment.material_contract.first_missing == "material_point"
    assert attachment.material_point == nil and attachment.support == nil

    assert b_five.purchase_section.directed_e == nil and
             b_five.purchase_section.ordered_toes == nil

    assert %{
             receiving_course: %{
               tf_aperture: %{
                 square: nil,
                 gate: %{standing: :held},
                 closure: %{tunnel_swing: nil}
               }
             }
           } = Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert_e_readback(cards(b))
    assert snapshot(a) == a_after_election and snapshot(b) == b_after_election
    assert snapshot(other) == other_before
    assert cards(a) == a_native
    assert TheatreStanding.current_turn(cards(b)) == TheatreStanding.current_turn(b_native)

    assert {:ok, token} =
             CoStewardingProfile.authenticate(b.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    renewed = %{b | token: token}
    assert {:ok, %{ordinary_five: ^a_chart}} = center(renewed, a_packet, "read-five")

    reverse = cartridge_offer(renewed, a, false)
    assert {:ok, %{received: reversed}} = cartridge(a, "receive", reverse)
    assert reversed["from"] == content["toward"]
    assert reversed["toward"] == content["from"]
    assert reversed["file"]["id"] == b_file["id"]
    refute reversed["id"] == content["id"]
    assert {:ok, %{receipts: [^content]}} = receipts(renewed)

    # This is the ordinary receiver attempt, with the synthetic release still disabled.
    arm(renewed)
    assert {:ok, lock} = AtRestRestep.lock(renewed.token, cards(renewed), @holding)

    assert %{"frame" => frame, "pin" => pin, "election" => elected, "pending" => pending} =
             lock.pending

    assert frame == content["toward"]
    assert Enum.all?([pin, elected, pending], &is_binary/1)
    armed_cards = cards(renewed)
    prior = snapshot(renewed)
    # The supported physical joint remains absent even with the exact current native ticket.
    sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}

    assert {:error, refusal} =
             AtRestRestep.sweep(renewed.token, armed_cards, @holding, lock, sweep)

    assert refusal =~ "Missing /02 signed pointerInterval for loaded Wrist PINNING."

    assert {:error, "Recover the current signed Cross LOCK on the originating Face."} =
             AtRestRestep.sweep(
               renewed.token,
               armed_cards,
               @holding,
               lock,
               Map.put(sweep, "face", "B")
             )

    assert {:error, "Consequential RE-STEPPING is HELD."} =
             Grounding.ordinary_sweep(
               renewed.token,
               Map.put(lock.command, "pending_rooming", lock.pending),
               armed_cards
             )

    assert {:error, "Recover the current signed Cross LOCK on the originating Face."} =
             AtRestRestep.sweep(
               renewed.token,
               armed_cards,
               @holding,
               lock,
               Map.put(sweep, "token", "obsolete-lock")
             )

    assert snapshot(renewed) == prior
    assert TheatreStanding.current_turn(armed_cards) == nil
    assert snapshot(other) == other_before
    IO.puts("Native B refusal: " <> refusal)

    live_refusal(conn, renewed, refusal)
    assert snapshot(other) == other_before
    assert TheatreStanding.current_turn(cards(renewed)) == nil
  end

  defp live_refusal(conn, b, refusal) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr274-review-fixture",
      "tenth_machine_owner" => b.token,
      "steward_profile_name" => b.name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    render_hook(view, "at-rest-context", %{})
    assert_reply(view, %{context: entering})
    render_hook(view, "at-rest-native-iii", Map.put(packet(entering), :action, "material-lock"))
    assert_reply(view, %{context: %{restep: %{token: token}} = locked})
    assert is_binary(token)
    before = snapshot(b)

    request =
      Map.merge(packet(locked), %{
        action: "restep-sweep",
        token: token,
        face: "A",
        from: [300, 0],
        toward: [300, 54]
      })

    render_hook(view, "at-rest-native-iii", request)
    assert_reply(view, %{refusal: ^refusal, context: %{standing: %{turn: 0}}})
    render_hook(view, "at-rest-native-iii", request)
    assert_reply(view, %{refusal: ^refusal, context: %{standing: %{turn: 0}}})
    render_hook(view, "at-rest-native-iii", %{request | receiver_revision: ["stale"]})

    assert_reply(view, %{
      refusal: "The signed native context has changed. Recover the current occasion."
    })

    assert snapshot(b) == before
  end

  defp packet(context), do: Map.take(context, [:scope, :geometry_revision, :receiver_revision])

  defp assert_projection(signed, native),
    do: assert(norm(sub(CardRelationings.native_point(signed, "B"), native)) < @tolerance)

  defp assert_e_readback(cards) do
    b = ThereHereRegard.read(cards, "B")
    a = ThereHereRegard.read(cards, "A")
    assert b.opening == a.opening and b.opening.mounted == nil
    assert b.opening.first.addresses == [1, 2, 3]
    assert b.opening.second.addresses == [4, 5, 6, 7, 8, 9]
    assert b.opening.e.addresses == [3]
    assert b.safety == %{shared_e_receiver: nil, installed_fold: nil, joined_five_incidence: nil}

    for reading <- [b, a] do
      glass = reading.engagingmenting
      assert glass.mounted_e3_transform == nil and glass.mounted_independent_receiver == nil
      refute glass.current.eye.origin == glass.current.light.origin
      refute glass.current.eye.direction == glass.current.light.direction
    end

    b_glass = b.engagingmenting.current
    a_glass = a.engagingmenting.current

    for ray <- [:eye, :light] do
      from = b_glass[ray].origin
      toward = add(from, b_glass[ray].direction)
      assert_projection(from, a_glass[ray].origin)

      native_vector =
        sub(CardRelationings.native_point(toward, "B"), CardRelationings.native_point(from, "B"))

      assert norm(sub(native_vector, a_glass[ray].direction)) < @tolerance
    end

    assert Enum.all?(b_glass.samples, &(not &1.material_passage))
    assert Enum.any?(b_glass.samples, & &1.finite_computation)
    assert Enum.any?(b_glass.samples, &(not &1.finite_computation))
    assert Enum.all?(b_glass.samples, &(&1.inverse_residual < @tolerance))

    IO.inspect(
      {b.opening.boundary_gap, b.opening.tangent_difference, b_glass.stock_depth,
       Enum.map(
         b_glass.samples,
         &Map.take(&1, [:address, :finite_computation, :inverse_residual])
       )},
      label: "Native E boundary, Glass depth and finite comparison"
    )
  end

  defp snapshot(profile), do: Repo.get!(Standing, profile.owner)

  defp receipts(profile),
    do: Grounding.situation_pathway(profile.token, @holding, expected(profile), "read", %{})

  defp cartridge_offer(from, toward, acquired) do
    request = %{"pupil" => toward.name, "purpose" => "situation-pathway"}

    assert {:ok, %{prepared: prepared}} =
             Grounding.situation_pathway(
               from.token,
               @holding,
               expected(from),
               "preview",
               Map.put(request, "acquired", acquired)
             )

    assert {:ok, %{invitation: invitation}} =
             Grounding.situation_pathway(
               from.token,
               @holding,
               expected(from),
               "offer",
               Map.put(request, "prepared", prepared)
             )

    invitation
  end

  defp cartridge(profile, action, invitation),
    do:
      Grounding.situation_pathway(profile.token, @holding, expected(profile), action, %{
        "invitation" => invitation
      })

  defp restore(key, {:ok, value}), do: Application.put_env(@app, key, value)
  defp restore(key, :error), do: Application.delete_env(@app, key)

  defp expected(profile) do
    {:ok, state} = Grounding.read(profile.token)
    [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
  end

  defp cards(profile), do: Grounding.diorama_standing(profile.token).cards

  defp prepare(profile, text) do
    native = cards(profile)
    candidate = InauguralComingAboard.successor_candidate(native)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        native,
        Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             Fixture.event(profile.token, "inaugural_successor", %{
               "lock" => lock,
               "face" => "A",
               "expected_sequence" => native["sequence"],
               "expected_holding" => @holding
             })

    assert {:ok, _, file} =
             Grounding.ordinary_resources(profile.token, @holding, ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(profile.token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    file
  end

  defp save(profile) do
    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

      assert {:ok, _} =
               operate(profile, read, "save", %{
                 "locality" => locality,
                 "digest" => read["stringRevision"]
               })
    end
  end

  defp acquire(profile) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    save(profile)
    arm(profile)

    assert {:ok, lock} = AtRestRestep.lock(profile.token, cards(profile), @holding)

    assert {:ok, _} =
             AtRestRestep.sweep(profile.token, cards(profile), @holding, lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = TheatreStanding.current_turn(cards(profile))
    assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
  end

  defp arm(profile) do
    assert {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

    assert {:ok, staged} =
             operate(profile, read, "pending", %{
               "locality" => "two",
               "draft" => read["record"]["two"]["id"]
             })

    pending = staged["record"]["pending"]

    assert {:ok, _} =
             operate(profile, staged, "elect", %{
               "pending" => pending["id"],
               "receiver" => pending["preparedReceiver"]
             })
  end

  defp operate(profile, read, action, params) do
    fields = %{
      "action" => action,
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"]
    }

    Grounding.rooming_operation(profile.token, :ft, @holding, nil, Map.merge(fields, params))
  end

  defp offer(a, b) do
    request = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = exchange(a, "own", request)

    selection =
      Map.merge(request, %{
        "binding" => own.source,
        "occasion" => nil,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    assert {:ok, %{guard: guard}} = exchange(a, "inquire", selection)
    assert {:ok, %{harbor: chosen}} = exchange(a, "fashion", Map.put(selection, "guard", guard))

    offer =
      Map.merge(request, %{
        "binding" => chosen.source,
        "occasion" => chosen.occasion,
        "includeSection" => true,
        "pupil" => b.name
      })

    assert {:ok, %{guard: grant}} = exchange(a, "prepare", offer)
    assert {:ok, %{invitation: token}} = exchange(a, "hail", Map.put(offer, "guard", grant))
    %{"invitation" => token}
  end

  defp stage_packet(invitation, receipt, chart) do
    Map.merge(invitation, %{
      "chart" => chart,
      "registration" => receipt.registration,
      "center" => receipt.projected_hailing.charts[chart].own_two
    })
  end

  defp exchange(profile, action, fields),
    do:
      Grounding.harbor_exchange(
        profile.token,
        @holding,
        expected(profile),
        action,
        Map.put(fields, "purpose", "harbor-regard")
      )

  defp center(profile, fields, action),
    do:
      Grounding.harbor_center_read(
        profile.token,
        @holding,
        expected(profile),
        Map.put(fields, "purpose", "harbor-regard"),
        action
      )
end
