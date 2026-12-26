# Entering source witness. Run on the exact Gobbs executable with the disposable database below.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR279SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNeedlePurchases,
    AtRestRestep,
    AtRestScene,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr279_xxv_")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => database
    }

    previous = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    old_routes = Application.fetch_env(@app, :dev_routes)
    old_launch = Application.fetch_env(@app, :private_machine)
    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)

    Application.put_env(@app, :private_machine,
      database: database,
      synthetic_restep: false,
      constitutional_succession: true
    )

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      restore(:dev_routes, old_routes)
      restore(:private_machine, old_launch)
    end)

    :ok
  end

  test "authorized own B58 retains two prepared depths and separates both Groundward readings",
       %{conn: conn} do
    control = Fixture.profile()

    for start <- ["B", "A"] do
      supplier = Fixture.profile()
      receiving = Fixture.profile()
      outgoing_label = "Source of directed station check " <> start
      own_label = "Private retained receiver for start " <> start
      prepare(supplier, outgoing_label)
      own_file = prepare(receiving, own_label)
      save(receiving)
      launch = Application.fetch_env!(@app, :private_machine)

      # Seed only the inherited acquired antecedent under the established fixture flag.
      try do
        Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
        acquire(supplier)
      after
        Application.put_env(@app, :private_machine, launch)
      end

      refute AtRestRestep.synthetic?()
      before_control = snapshot(control)
      content_token = cartridge_offer(supplier, receiving, true)
      assert {:ok, %{received: content}} = cartridge(receiving, "receive", content_token)
      invitation = offer(supplier, receiving)
      assert {:ok, %{guard: guard}} = exchange(receiving, "metadata", invitation)

      assert {:ok, %{receipt: hailing}} =
               exchange(
                 receiving,
                 "respond",
                 Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
               )

      assert %{bearing: %{degrees: bearing}} =
               Grounding.here_engaging(receiving.token, @holding, expected(receiving), start)

      assert {:ok, _} =
               Fixture.event(receiving.token, "ordinary_square", %{
                 "index" => 3,
                 "bearing" => bearing
               })

      packet = stage_packet(invitation, hailing, start)
      assert {:ok, %{stage: _}} = exchange(receiving, "stage-center", packet)
      assert {:ok, %{ordinary_five: elected}} = center(receiving, packet, "elect-five")
      before_receiving = snapshot(receiving)
      before_supplier = snapshot(supplier)

      assert {:ok, renewed_token} =
               CoStewardingProfile.authenticate(receiving.name, "synthetic-private-passphrase",
                 preserve_standing: true
               )

      renewed = %{receiving | token: renewed_token}
      other_chart = if(start == "B", do: "A", else: "B")

      readings =
        for chart <- [start, other_chart], into: %{} do
          signed_packet = stage_packet(invitation, hailing, chart)
          assert {:ok, %{stage: stage}} = center(renewed, signed_packet, "read-center")
          assert {:ok, %{ordinary_five: five}} = center(renewed, signed_packet, "read-five")
          assert five.receipt == elected.receipt and five.screen == elected.screen
          {chart, verify_stage(stage, five, own_file, content, hailing)}
        end

      verify_reciprocal(readings["A"], readings["B"])
      verify_own_head_tail(cards(renewed), readings[start].registered)

      {view, clip} =
        verify_connected_return(conn, renewed, packet, elected, readings[start].registered)

      assert TheatreStanding.current_turn(cards(renewed)) == nil
      assert snapshot(renewed) == before_receiving
      assert snapshot(supplier) == before_supplier
      assert snapshot(control) == before_control

      assert {:ok, %{withdrawn: true}} = exchange(supplier, "withdraw", invitation)
      assert {:error, :unauthorized_pathway} = center(renewed, packet, "read-five")
      render_hook(view, "at-rest-incoming-five", Map.put(clip, :action, "return-five"))

      assert_reply(view, %{
        refusal: "Recover this owner's current grant, retained Screen and signed local FOUR."
      })

      assert snapshot(renewed) == before_receiving

      if start == "B" do
        reverse_offer = cartridge_offer(renewed, supplier, false)
        assert {:ok, %{received: reverse}} = cartridge(supplier, "receive", reverse_offer)
        assert reverse["from"] == content["toward"] and reverse["toward"] == content["from"]
        assert reverse["file"]["id"] == own_file["id"] and reverse["id"] != content["id"]

        arm(renewed)
        verify_loaded_refusal(renewed)
      end
    end
  end

  defp verify_loaded_refusal(receiving) do
    refute AtRestRestep.synthetic?()
    before_lock = cards(receiving)
    assert {:ok, lock} = AtRestRestep.lock(receiving.token, before_lock, @holding)
    assert is_map(lock.pending)
    current = cards(receiving)
    before = snapshot(receiving)
    sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}

    assert {:error, refusal} =
             AtRestRestep.sweep(receiving.token, current, @holding, lock, sweep)

    assert refusal =~ "Missing /02 signed pointerInterval for loaded Wrist PINNING."

    assert {:error, "Consequential RE-STEPPING is HELD."} =
             Grounding.ordinary_sweep(
               receiving.token,
               Map.put(lock.command, "pending_rooming", lock.pending),
               current
             )

    assert snapshot(receiving) == before and TheatreStanding.current_turn(cards(receiving)) == nil
    IO.puts("Ordinary loaded refusal: " <> refusal)
  end

  defp verify_own_head_tail(cards, r) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    head_tail = HeadTailRegistration.read(proposal, road, nil)
    assert head_tail["head"]["draftRevision"] == r.scope.local_term
    assert head_tail["road"]["registration"] == r.head_tail.tf_prepared.road
    native = head_tail["tail"]["charts"]["A"]
    signed = head_tail["tail"]["charts"]["B"]
    assert_inverse(signed["from"], native["from"])
    assert_inverse(signed["point"], native["point"])
    assert_vector_inverse(signed["axis"], native["axis"])
    assert_vector_inverse(signed["direction"], native["direction"])
    purchases = head_tail["receiving"]["signedTailPurchase"]
    assert_in_delta purchases["A"], purchases["B"], @tolerance
    assert head_tail["head"]["source"] == r.head_tail.tf_prepared.interim_head.source
    assert head_tail["acquisition"] == "prospective"
    assert r.head_tail.tf_acquired_tail == nil

    IO.inspect(
      %{signed_tail_degrees: purchases, head_axis_a: hd(head_tail["head"]["frame"]["basis"])},
      label: "Known originating Head frame and signed Tail purchase"
    )
  end

  test "the existing PRETEND two-phase precedent preserves the original same pin through confirmation" do
    [first, second] = CardThreshold.source()["pockets"]

    cards =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> command("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> command("take_seat", %{})
      |> open(first, 0)
      |> open(second, 1)
      |> open(first, 2)
      |> command("fashion", %{"text" => "G", "door" => "ROOMING/01"})
      |> command("regard_posture", %{"posture" => "CLASPING"})

    id = cards["piece"]["id"]
    staged = command(cards, "stage_clasped", %{"id" => id})
    initial = ClaspedPassage.active(staged)
    assert initial["standing"] == "STAGING FOR STANDING"
    pinned = open(staged, second, 3)
    phase = ClaspedPassage.active(pinned)
    point = phase["interimInterimTail"]["point"]
    assert phase["standing"] == "PROVISIONALLY PINNED"
    assert phase["finiteSecuring"] == nil and point == initial["frame"]["yt"]

    prepared =
      pinned |> command("elect_pocket", %{"id" => first["key"]}) |> command("puff_seat", %{})

    attempt = %{"id" => first["key"], "preceding" => 4, "holding" => "test"}

    assert {:error, "Take up this exact receiving Purchase Angle before the second RE-STEP."} =
             CardMotor.command(prepared, :ft, "open_pocket", attempt)

    assert {:error, _} =
             CardMotor.command(prepared, :ft, "take_receiving_purchase", %{
               "id" => "swapped",
               "holding" => "test"
             })

    adopted = command(prepared, "take_receiving_purchase", %{"id" => id})
    signed = ClaspedPassage.active(adopted)["receivingPurchase"]["charts"]
    assert signed["B"]["axis"] == [0, 0, -1]
    assert_in_delta signed["B"]["signedDegrees"], signed["A"]["signedDegrees"], @tolerance
    assert_inverse(signed["B"]["fromHERE"], signed["A"]["fromHERE"])
    confirmed = command(adopted, "open_pocket", Map.drop(attempt, ["holding"]))
    assert [result] = ClaspedPassage.records(confirmed)
    assert result["standing"] == "RE-ZIPPERED"
    assert result["confirmation"]["point"] == point
    assert result["confirmation"]["turn"] == 5
    assert result["confirmation"]["purchaseFrom"]["material"] == id
    assert result["digest"] == initial["digest"] and result["receipt"] == nil
    assert {:error, _} = CardMotor.command(confirmed, :ft, "open_pocket", attempt)

    next_pin = result["confirmation"]["nextPin"]
    if next_pin, do: refute(next_pin["point"] == point)

    IO.inspect(
      %{
        point: point,
        confirmation_point: result["confirmation"]["point"],
        next_pin: next_pin && next_pin["point"],
        signed_purchase: signed["B"]["signedDegrees"]
      },
      label: "Native prepared PINNING precedent"
    )
  end

  defp open(cards, pocket, index) do
    cards
    |> command("puff_seat", %{})
    |> command("elect_pocket", %{"id" => pocket["key"]})
    |> command("open_pocket", %{"id" => pocket["key"], "preceding" => index})
  end

  defp command(cards, action, params) do
    assert {:ok, next} = CardMotor.command(cards, :ft, action, Map.put(params, "holding", "test"))
    next
  end

  defp verify_stage(stage, five, own_file, content, hailing) do
    r = stage.station_registration
    purchase = five.purchase_section
    mounting = purchase.zero_i.purchasing_surface.five_mounting
    assert mounting.recipient.file == own_file["id"]
    assert mounting.recipient.frame == content["toward"]
    assert mounting.seat.occasion == r.scope.seat_occasion
    assert r.scope.registration == hailing.registration and r.scope.screen == five.screen
    assert r.scope.term == content["digest"] and r.scope.road == content["course"]["road"]
    assert stage.path.receipt == content["id"] and r.scope.extent == [3, 10]
    assert stage.turn == 0 and stage.acquisition == nil
    assert purchase.station_registration.scope == r.scope
    assert purchase.engaging_menting.first_missing == "material_point"

    assert purchase.engaging_menting.material_point == nil and
             purchase.engaging_menting.restep == :held

    assert mounting.ordered_vertices == nil and mounting.support == nil
    assert r.station_24.mounted_stanchion == nil and r.w_m.mounted_strokes == nil
    assert r.out_readings.landinging.after == nil
    assert r.out_readings.landinging.return == r.local_four.corners
    assert r.head_tail.ft_disclosed_tail.turn == 1 and r.head_tail.tf_acquired_tail == nil
    assert r.head_tail.common_supported_pin == nil
    hairpin = stage.hairpin

    assert hairpin.u13.reciprocal_residual < @tolerance and
             hairpin.u13.mounted_correspondence == nil

    assert hairpin.first_tail_pinning.locality["standing"] == "reserved"
    assert hairpin.first_tail_pinning.opening == nil
    assert hairpin.second_tail_pinning.confirmation == nil
    assert hairpin.second_tail_pinning.actual_end_of_instringing_menting == nil
    assert hairpin.traversaling.road == r.head_tail.tf_prepared.road

    assert hairpin.traversaling.reverse["path"] ==
             Enum.reverse(hairpin.traversaling.forward["path"])

    pair = purchase.comparison

    assert pair.actual_purchases == nil and purchase.ordered_toes == nil and
             purchase.directed_e == nil

    assert_in_delta pair.separation, 0.02, @tolerance
    assert [first, second] = pair.faces
    refute first.id == second.id
    assert_in_delta first.normal_offset, 0.01, @tolerance
    assert_in_delta second.normal_offset, -0.01, @tolerance
    assert [x, y] = pair.finite_pair.contacts
    assert x.forward.parameter < y.forward.parameter
    assert pair.finite_pair.travel > pair.separation
    assert Enum.uniq([x.face, y.face]) == [x.face, y.face]

    for contact <- [x, y] do
      assert contact.forward.inside and contact.reverse.inside
      assert_in_delta contact.forward.parameter + contact.reverse.parameter, 1, @tolerance
      assert norm(sub(contact.forward.point, contact.reverse.point)) < @tolerance
      assert contact.forward.signed * contact.reverse.signed < 0
    end

    reverse = AtRestNeedlePurchases.finite_pair(pair.faces, pair.line.toward, pair.line.from)
    assert Enum.map(reverse.contacts, & &1.face) == pair.finite_pair.return_order
    refute AtRestNeedlePurchases.finite_pair([first, first], pair.line.from, pair.line.toward)
    [a | rest] = first.corners
    invalid = %{first | corners: [a, a | Enum.drop(rest, 1)]}
    refute AtRestNeedlePurchases.finite_pair([invalid, second], pair.line.from, pair.line.toward)

    assert_in_delta purchase.structural.extent, 0.01, @tolerance
    refute purchase.structural.rotated == purchase.structural.unrotated
    assert purchase.independent.acquired == nil
    square_pair = stage.incidence_plate.pretend.square_pair
    assert_in_delta square_pair.signed_degrees, -90, @tolerance
    assert square_pair.normals_dot == 0 and square_pair.inverse_residual < @tolerance
    assert square_pair.corner_residual < @tolerance
    assert stage.incidence_plate.real.measured_support == nil
    assert stage.incidence_plate.material_incidence == nil

    assert stage.incidence_plate.real.near.native_depth !=
             stage.incidence_plate.real.far.native_depth

    IO.inspect(
      %{
        chart: stage.chart,
        faces: Enum.map(pair.faces, & &1.id),
        forward: Enum.map([x, y], &{&1.face, &1.forward.parameter, &1.forward.uv}),
        travel: pair.finite_pair.travel,
        structural_gap: purchase.structural.magnitude
      },
      label: "Authorized FIVE source-derived prepared pair"
    )

    %{registered: r, profile: pair, plate: square_pair, structural: purchase.structural}
  end

  defp verify_reciprocal(a, b) do
    assert a.registered.scope == b.registered.scope
    assert_inverse(b.registered.station_24.seat, a.registered.station_24.seat)

    assert_vector_inverse(
      b.registered.station_24.from_seat_to_ring.vector,
      a.registered.station_24.from_seat_to_ring.vector
    )

    assert_vector_inverse(
      b.registered.w_m.from_ft_to_tf.vector,
      a.registered.w_m.from_ft_to_tf.vector
    )

    assert_vector_inverse(List.last(b.plate.here.basis), List.last(a.plate.here.basis))
    assert_vector_inverse(List.last(b.plate.monitor.basis), List.last(a.plate.monitor.basis))
    assert_inverse(b.plate.here.center, a.plate.here.center)
    assert_inverse(b.plate.monitor.center, a.plate.monitor.center)
    assert_inverse(b.structural.rotated, a.structural.rotated)
    assert_inverse(b.structural.unrotated, a.structural.unrotated)

    for bf <- b.profile.faces do
      af = Enum.find(a.profile.faces, &(&1.id == bf.id))
      assert af.native_corners == bf.native_corners
      for {bp, ap} <- Enum.zip(bf.corners, af.corners), do: assert_inverse(bp, ap)
    end
  end

  defp verify_connected_return(conn, receiver, packet, elected, r) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr279-review-fixture",
      "tenth_machine_owner" => receiver.token,
      "steward_profile_name" => receiver.name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    source = Enum.find(AtRestScene.read().things, &(&1.id == "ninth-perch")).source
    render_hook(view, "at-rest-context", %{"restore" => "ninth-perch", "source" => source})
    assert_reply(view, %{context: %{selected: %{source: ^source}} = current})
    context = current |> Map.take([:scope, :geometry_revision, :receiver_revision])
    context = Map.put(context, :source, source)

    render_hook(
      view,
      "at-rest-harbor-exchange",
      context
      |> Map.merge(packet)
      |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{
      stage: %{station_registration: ^r, readiness: %{needle_purchases: prepared}},
      center_clip: clip
    })

    assert prepared.actual_purchases == nil
    assert prepared.registration == r.scope.registration
    assert prepared.grounding.receiving_file_registered
    assert prepared.e_merging_menting.ordered_toes == nil

    chart = r.chart
    request = Map.merge(context, %{reference: clip, chart: chart})
    registration = r.scope.registration
    signed_targets = ~w(center lower-left lower-right upper-right upper-left)

    for target <- signed_targets do
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "regard", choice: "center", center_target: target})
      )

      assert_reply(view, %{clip: %{groundward_incidence: incidence, oag: %{center_through: read}}})

      assert incidence.registration == registration and incidence.chart == chart
      assert incidence.near.source != incidence.far.source and incidence.physical_place == nil
      assert length(incidence.choices) == 16 and incidence.sq_binding == nil
      assert incidence.resolution.material_head_confirmation == nil
      assert_in_delta incidence.resolution.difference, -9.735610317, @tolerance
      assert read.cob.comparison == nil
      assert read.cob.parameter == nil
      assert read.out_reading.scope.target == target
      assert read.out_reading.operation == :particular_regard

      assert read.out_reading.return == read.out_reading.before and
               read.out_reading.effect == :none

      if target == "center" do
        IO.inspect(
          %{
            chart: chart,
            near_source: incidence.near.source,
            far_source: incidence.far.source,
            near_status: incidence.selected.near.status,
            far_status: incidence.selected.far.status,
            origin: read.centers.groundward.center,
            cob_actual_pair: read.cob.comparison
          },
          label: "Authenticated prospective cuts and retained comparator"
        )
      end
    end

    other = if(chart == "B", do: "A", else: "B")

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, %{action: "regard", chart: other, choice: "center"})
    )

    assert_reply(view, %{
      refusal: "Recover this owner's current signed Harbor CENTER, accepted Hailing and chart."
    })

    render_hook(view, "at-rest-center-clip", Map.put(request, :action, "return"))
    assert_reply(view, %{returned: true, registration: ^registration, chart: ^chart})
    receipt = elected.receipt
    four = elected.retained_four
    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "read-five"))

    assert_reply(view, %{
      ordinary_five: %{
        receipt: ^receipt,
        retained_four: ^four,
        purchase_section: %{comparison: %{actual_purchases: nil}}
      }
    })

    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "return-five"))
    assert_reply(view, %{returned: ^four, receipt: ^receipt, chart: ^chart})
    {view, request}
  end

  defp assert_vector_inverse(b, a) do
    assert norm(sub(b, ClaspedSections.vector(a, "B"))) < @tolerance
  end

  defp assert_inverse(b, a),
    do: assert(norm(sub(CardRelationings.native_point(b, "B"), a)) < @tolerance)

  defp snapshot(profile), do: Repo.get!(Standing, profile.owner)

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
