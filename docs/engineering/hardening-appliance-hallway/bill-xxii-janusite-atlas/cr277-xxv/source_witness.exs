# Run from the exact Gobbs entering executable, with the disposable database named below.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR277SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    AtRestOutreading,
    AtRestRestep,
    AtRestScene,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    HelicalNext,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZero.Workshop.CoBuilding
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr277_xxv_")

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

  test "independent receivers carry the changed SEVENTH and Seat through B-first and A-first Return",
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

      a = readings["A"]
      b = readings["B"]
      assert a.course.reference == b.course.reference
      assert a.bridge.source == b.bridge.source
      assert a.bridge.gauge == b.bridge.gauge
      assert a.bridge.seventh.variance == b.bridge.seventh.variance
      assert a.bridge.seventh.fraction == b.bridge.seventh.fraction
      assert a.bridge.receiving_seat.occasion == b.bridge.receiving_seat.occasion
      assert_inverse(b.bridge.receiving_seat.point, a.bridge.receiving_seat.point)
      assert_inverse(b.center, a.center)
      assert_vector_inverse(b.seat_offset, a.seat_offset)

      for {bp, ap} <- Enum.zip(b.bridge.seventh.ordered_four, a.bridge.seventh.ordered_four),
          do: assert_inverse(bp, ap)

      for office <- [:furnishing, :approaching] do
        wm_a = Map.fetch!(a.regarding, office)
        wm_b = Map.fetch!(b.regarding, office)
        assert wm_a.source == wm_b.source
        for {bp, ap} <- Enum.zip(wm_b.corners, wm_a.corners), do: assert_inverse(bp, ap)
        assert_vector_inverse(wm_b.normal, wm_a.normal)
      end

      assert {:error, :unauthorized_pathway} = center(supplier, packet, "read-five")
      assert {:error, :unauthorized_pathway} = center(control, packet, "read-five")

      assert {:error, :unauthorized_pathway} =
               center(renewed, Map.put(packet, "term", "separate private term"), "read-center")

      verify_connected_return(conn, renewed, packet, elected, a.bridge.gauge)
      assert TheatreStanding.current_turn(cards(renewed)) == nil
      assert snapshot(renewed) == before_receiving
      assert snapshot(supplier) == before_supplier
      assert snapshot(control) == before_control

      if start == "B" do
        reverse_offer = cartridge_offer(renewed, supplier, false)
        assert {:ok, %{received: reverse}} = cartridge(supplier, "receive", reverse_offer)
        assert reverse["from"] == content["toward"] and reverse["toward"] == content["from"]
        assert reverse["file"]["id"] == own_file["id"] and reverse["id"] != content["id"]

        arm(renewed)
        verify_loaded_refusal(renewed)
      end

      IO.inspect(
        %{
          start: start,
          center_from_receiver_seat_b: b.seat_offset,
          variance: b.bridge.seventh.variance,
          filed_turn: b.bridge.seventh.turn,
          filed_predecessor: b.bridge.seventh.preceding,
          first_material: b.course.first_missing
        },
        label: "Authorized station/face and two-chart Return"
      )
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

  defp verify_stage(stage, five, own_file, content, hailing) do
    chart = stage.chart
    assert stage.registration == hailing.registration
    assert stage.path.receipt == content["id"]
    assert stage.path.term == content["digest"]
    assert stage.path.road == content["course"]["road"]
    assert stage.turn == 0 and stage.acquisition == nil
    assert stage.direction == %{from: content["from"], toward: content["toward"]}
    assert stage.path.selected_section.authored_extent == [3, 10]
    assert stage.path.selected_section.inverse_residual < @tolerance
    assert length(stage.path.selected_section.ordered_ends.near) == 4
    assert length(stage.path.selected_section.ordered_ends.far) == 4

    taken = five.purchase_section.zero_i.purchasing_surface.five_mounting

    assert taken.recipient.file == own_file["id"] and
             taken.recipient.file_revision == own_file["revision"]

    assert taken.recipient.frame == content["toward"]
    assert taken.seat.source == "FirstXtLineage.issuing_origin/2"
    assert taken.seat.to_observationing_center == sub(stage.center.point, taken.seat.signed)
    assert taken.material_point == nil and taken.seat_transform == nil and taken.support == nil

    [first | four] =
      AtRestCenterThrough.five_targets(%{
        center: stage.center.point,
        corners: stage.center.corners
      })

    assert first.id == "center" and first.point == stage.center.point
    assert Enum.map(four, & &1.point) == stage.center.corners
    assert Enum.map(four, & &1.id) == ~w(lower-left lower-right upper-right upper-left)
    refute first.point in stage.center.corners

    course = five.purchase_section.engaging_menting
    bridge = course.seventh_bridge
    assert bridge.chart == chart and bridge.source == stage.seventh_bridge.source
    assert bridge.receiving_seat == %{point: taken.seat.signed, occasion: taken.seat.occasion}
    assert bridge.gauge == stage.oag_station.stationing.reference
    assert bridge.gauge == course.gauge_stationing
    assert bridge.source.screen == five.screen and bridge.source.extent == [3, 10]
    assert bridge.hip.order == ["XT", "sacral", "YT"]
    assert bridge.hip.signed_up == ClaspedSections.vector([0, 1, 0], chart)
    assert_in_delta bridge.hip.neutral_up_difference, 0, @tolerance
    assert_in_delta bridge.hip.constitutional_v_difference, 0.052168564059, @tolerance
    assert_in_delta bridge.hip.constitutional_normal_difference, 0.031181210702, @tolerance
    assert bridge.hip.inverse_residual < @tolerance
    assert bridge.common_seam == nil and bridge.hip.mounted_w_m == nil
    assert bridge.seventh.inverse_residual < @tolerance
    assert bridge.seventh.variance["reciprocalResidual"] < @tolerance
    assert bridge.caging.selected_addresses == Enum.to_list(3..10)
    assert bridge.caging.mounted_toes == nil and bridge.helix.common_caging_point == nil
    assert course.first_missing == "material_point" and course.restep == :held
    assert course.material_point == nil and course.mounted_e == nil and course.acquisition == nil

    advance = stage.staged_advance
    assert advance.current.term != advance.current.source_term
    assert advance.current.registration == stage.registration
    assert advance.regarding.furnishing.office == "W FROM HERE"
    assert advance.regarding.approaching.office == "M FROM approaching Standing"
    assert advance.regarding.finite_receiver == nil
    assert advance.retained_tail.turn == 1 and advance.retained_tail.term == stage.path.term
    assert stage.succession.retained_tail == nil
    assert stage.hairpin.first_tail_pinning.locality["standing"] == "reserved"
    assert stage.hairpin.second_tail_pinning.confirmation == nil
    assert advance.eligible_restep == nil and advance.supported_receiver == nil
    assert Enum.map(advance.stages, & &1.reference_height) == [2.63, 2.76, 2.89, 3.02]
    assert advance.return_order == [3, 2, 1, 0]
    initial = hd(advance.stages)

    for row <- advance.stages do
      assert row.tail == initial.tail
      assert row.inverse_residual < @tolerance

      for {corner, origin} <- Enum.zip(row.corners, initial.corners),
          do: assert(norm(sub(add(corner, row.inverse_displacement), origin)) < @tolerance)
    end

    station = stage.oag_station.stationing
    assert station.stationings.reciprocal == Enum.reverse(station.stationings.forward)
    assert_in_delta station.stationings.native_elevation_change, -0.115352444458, @tolerance
    refute station.stationings.finite_face_comparison.forward.crosses_both
    refute station.stationings.finite_face_comparison.reciprocal.crosses_both
    assert station.station_arrival == nil and station.stationings.station_binding == nil
    refute station.axial.landing.boundary["nativeStation24"]["occupiedPassageAvailable"]
    assert station.bellows.station_transform == nil
    assert stage.oag_station.gauge.control.parameter > 1
    assert stage.oag_station.gauge.control.finite_parameter == 1

    %{
      bridge: bridge,
      course: course,
      center: stage.center.point,
      seat_offset: taken.seat.to_observationing_center,
      regarding: advance.regarding
    }
  end

  test "ring offsets invert, the separate Collar/Sail source retains its face, and a stale trace refuses" do
    at_rest = CoBuilding.new()
    model = CoBuilding.model(at_rest)
    ring = CoBuilding.selected(model, "cb:EIGHT")
    [region6, region7, region8] = Enum.slice(ring.regions, 5, 3)

    assert Enum.map([region6, region7, region8], & &1.parameter_interval) ==
             [[0.625, 0.75], [0.75, 0.875], [0.875, 1.0]]

    assert List.last(region6.points) == hd(region7.points)
    assert List.last(region7.points) == hd(region8.points)
    assert Enum.all?([region6, region7, region8], &is_nil(&1.physical_join))

    [stations] = ring.lines
    p24 = Enum.at(stations, 24)
    p27 = Enum.at(stations, 27)
    p28 = Enum.at(stations, 28)
    assert p24 == hd(region7.points)
    assert p28 == hd(region8.points)
    assert_in_delta Enum.at(p24, 1), 3.6, @tolerance
    chord = sub(p28, p27)
    signed = ClaspedSections.vector(chord, "B")
    assert_in_delta norm(chord), 2.6 * :math.sin(:math.pi() / 32), @tolerance
    assert_in_delta dot(signed, [0, 0, -1]), 0, @tolerance
    assert_vector_inverse(signed, chord)

    verify_filed_faces()

    # This comparison uses the native Sail outline, keeping the independent Collar
    # transport in its acquired test and the Ring as its own namespace.
    a = CollarRegistration.sail_cloth("A")
    b = CollarRegistration.sail_cloth("B")
    assert a.source == b.source and length(a.purchases) == 4
    assert a.mounted_screen == nil and b.mounted_screen == nil
    for {bp, ap} <- Enum.zip(b.purchases, a.purchases), do: assert_inverse(bp, ap)
    [first, second, _, last] = b.purchases
    assert dot(unit(cross(sub(second, first), sub(last, first))), b.normal) > 1 - @tolerance
    assert_vector_inverse(b.normal, a.normal)

    assert {:ok, particular} = CoBuilding.change(at_rest, 0, {:interpolation, 0.25})
    assert {:ok, ^particular} = CoBuilding.change(at_rest, 0, {:interpolation, 0.25})
    assert {:error, :stale} = CoBuilding.change(particular, 0, {:interpolation, 0.5})

    assert %{
             sequence: 1,
             kind: :material_refashioning,
             scope: :rehearsal_only,
             acquired_delta: 0,
             interpolation: 0.25
           } = List.last(particular.trace)

    assert particular.revision == 1 and at_rest.interpolation == 0.0
    assert {:ok, returned} = CoBuilding.change(particular, 1, {:interpolation, 0.0})
    assert returned.interpolation == at_rest.interpolation
    assert Enum.take(returned.trace, 1) == particular.trace
    assert returned.revision == 2

    IO.inspect(
      %{
        ring_27_28_native: chord,
        ring_27_28_b: signed,
        ring_extent: norm(chord),
        b_sail_normal: b.normal
      },
      label: "Distinct source namespaces"
    )
  end

  defp verify_filed_faces do
    helix = HelicalNext.reference()
    filed = AtRestOutreading.read(helix)
    assert filed == AtRestOutreading.read(helix)
    a = filed.braining_stemming.charts["A"]
    b = filed.braining_stemming.charts["B"]
    assert length(a) == 4 and length(b) == 4

    for {native, signed} <- Enum.zip(a, b) do
      assert native.id == signed.id and native.source == signed.source
      assert_inverse(signed.origin, native.origin)
      assert Enum.map(signed.candidates, & &1.boundary_index) == [1, 2, 3, 4]
      assert signed.mounted_receiver == nil

      for {ap, bp} <- Enum.zip(native.candidates, signed.candidates) do
        assert_inverse(bp.point, ap.point)
        assert norm(sub(bp.local, ap.local)) < @tolerance
        assert bp.residual < @tolerance and bp.receiver == nil
        assert norm(add(bp.center_comparison.forward, bp.center_comparison.reverse)) < @tolerance
      end
    end
  end

  defp assert_vector_inverse(b, a) do
    assert norm(sub(b, ClaspedSections.vector(a, "B"))) < @tolerance
  end

  defp verify_connected_return(conn, b, packet, elected, gauge_reference) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr277-review-fixture",
      "tenth_machine_owner" => b.token,
      "steward_profile_name" => b.name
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
      stage: %{oag_station: %{stationing: %{reference: ^gauge_reference}}},
      center_clip: reference
    })

    chart = packet["chart"]
    other = if(chart == "B", do: "A", else: "B")
    request = Map.merge(context, %{action: "read-five", chart: chart, reference: reference})
    render_hook(view, "at-rest-incoming-five", %{request | chart: other})

    assert_reply(view, %{
      refusal: "Recover this owner's current grant, retained Screen and signed local FOUR."
    })

    render_hook(view, "at-rest-incoming-five", request)
    receipt = elected.receipt
    four = elected.retained_four

    assert_reply(view, %{
      ordinary_five: %{
        receipt: ^receipt,
        retained_four: ^four,
        purchase_section: %{engaging_menting: %{gauge_stationing: ^gauge_reference}}
      }
    })

    render_hook(view, "at-rest-incoming-five", %{request | action: "return-five"})
    assert_reply(view, %{returned: ^four, receipt: ^receipt, chart: ^chart})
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
