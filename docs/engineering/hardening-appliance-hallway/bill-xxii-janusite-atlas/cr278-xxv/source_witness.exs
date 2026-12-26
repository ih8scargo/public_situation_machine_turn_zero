# Run the independent B-first witness from the exact Gobbs CR-277 changed executable.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR278SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestReceivingCourse,
    AtRestRestep,
    AtRestScene,
    AtRestStationRegistration,
    CageCensus,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Floatationing.Diorama
  alias PublicSituationMachineTurnZero.Workshop.CoBuilding
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr278_xxv_")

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

  test "known CENTER and registered 24 survive signed Return while actual material stays unavailable",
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
      verify_reciprocal_registration(a.registered, b.registered)
      verify_own_head_tail(cards(renewed), b.registered)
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

      IO.inspect(
        %{
          start: start,
          center_from_receiver_seat_b: b.seat_offset,
          seat_to_ring_b: b.registered.station_24.from_seat_to_ring.vector,
          seat_to_sacral_b: b.registered.station_24.seat_to_sacral.vector,
          wm_b: b.registered.w_m.from_ft_to_tf.vector,
          valve: b.registered.collar_sail.valve_face["standing"],
          variance: b.bridge.seventh.variance,
          filed_turn: b.bridge.seventh.turn,
          filed_predecessor: b.bridge.seventh.preceding,
          first_material: b.course.first_missing
        },
        label: "Known prepared registration; actual support held"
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

  test "prior EIGHTH outward faces crosswalk by original IDs while cage and Bar keep their own scopes" do
    pipe = CoBuilding.selected(CoBuilding.model(CoBuilding.new()), "cb:yt-pipe")
    eighth = Diorama.outer_facets(pipe, 28..31)
    ring = AtRestStationRegistration.ring("A")
    assert length(eighth) == 32
    assert Enum.map(eighth, & &1.id) == Enum.map(Enum.take(ring.faces, -32), & &1.address)

    for {facet, face} <- Enum.zip(eighth, Enum.take(ring.faces, -32)) do
      assert facet.face == face.corners and facet.original.face == face.source_order
    end

    census = CageCensus.summary()
    assert census["addresses"] == 512 and census["localFaces"] == 3072
    assert census["interiorInterfaces"] == 1344 and census["boundaryFaces"] == 384

    assert census["missing"] == [
             "signedFaceOfficeAssignment",
             "interfaceSeamAndStitchRegistration"
           ]

    valve = ClaspedSections.valve()

    a =
      ClaspedSections.incidence(
        valve.flap.outline,
        valve.route.origin,
        valve.route.direction,
        "A"
      )

    b =
      ClaspedSections.incidence(
        valve.flap.outline,
        valve.route.origin,
        valve.route.direction,
        "B"
      )

    assert a["forwardInsideSection"] and b["forwardInsideSection"]
    assert_inverse(b["intersection"], a["intersection"])

    original = [[1, 0, -1], [5, 0, -1], [5, 4, -1], [1, 4, -1]]
    proposed = List.replace_at(original, 1, [5, 0, -0.75])
    pair = %{corners: proposed, prior: original, station: 1, contacts: [%{delta: 0}, %{delta: 1}]}
    prepared = %{plane: %{"corners" => original}, pocket: "ordinary", preceding: 2}
    returned = AtRestRestep.paired_line(pair, prepared)
    assert returned.elected == nil and returned.result == nil

    for chart <- ["B", "A"] do
      r = returned.charts[chart].out_reading
      assert r.operation == :prepared_bar_regard
      assert r.effect == :none and r.status == :read_only
      assert r.return == r.before and r.after != r.before
      assert_in_delta Enum.at(r.offsets, 1).extent, 0.25, @tolerance
    end

    a = returned.charts["A"].out_reading
    b = returned.charts["B"].out_reading
    assert_vector_inverse(Enum.at(b.offsets, 1).vector, Enum.at(a.offsets, 1).vector)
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

  defp verify_stage(stage, five, own_file, content, hailing) do
    assert stage.registration == hailing.registration
    assert stage.path.term == content["digest"] and stage.path.road == content["course"]["road"]
    assert stage.path.receipt == content["id"]
    assert stage.turn == 0 and stage.acquisition == nil
    assert stage.direction == %{from: content["from"], toward: content["toward"]}

    selected = stage.path.selected_section
    assert selected.authored_extent == [3, 10]
    assert selected.inverse_residual < @tolerance
    assert length(selected.ordered_ends.near) == 4 and length(selected.ordered_ends.far) == 4

    purchase = five.purchase_section
    mounting = purchase.zero_i.purchasing_surface.five_mounting
    assert mounting.recipient.file == own_file["id"]
    assert mounting.recipient.file_revision == own_file["revision"]
    assert mounting.recipient.frame == content["toward"]

    r = stage.station_registration
    assert r.scope.registration == stage.registration and r.scope.screen == five.screen
    assert r.scope.term == stage.path.term and r.scope.road == stage.path.road
    assert r.scope.extent == [3, 10] and r.scope.office == :tf and r.scope.turn == 0
    assert r.scope.seat_occasion == mounting.seat.occasion
    assert r.scope.locative_occasion == mounting.seat.confirmation
    assert purchase.station_registration.scope == r.scope
    assert purchase.station_registration.receipt == five.receipt
    assert purchase.station_registration.local_four == r.local_four
    assert purchase.station_registration.out_readings == r.out_readings
    assert r.station_24.seat == mounting.seat.signed
    assert r.station_24.own_locative["pocketSource"]
    assert r.station_24.address == ["cb:yt-pipe", 24]
    assert r.station_24.mounted_stanchion == nil

    four = r.local_four
    assert four.center == stage.center.point and four.corners == stage.center.corners
    assert length(four.corners) == 4
    refute four.center in four.corners

    assert Enum.map(four.points, & &1.id) ==
             ~w(center lower-left lower-right upper-right upper-left)

    assert four.inverse_residual < @tolerance

    course = purchase.engaging_menting
    bridge = course.seventh_bridge
    assert bridge.receiving_seat.occasion == r.scope.seat_occasion
    assert bridge.gauge == stage.oag_station.stationing.reference
    assert bridge.gauge == course.gauge_stationing
    assert bridge.seventh.variance["reciprocalResidual"] < @tolerance
    assert bridge.hip.signed_up == ClaspedSections.vector([0, 1, 0], stage.chart)
    assert bridge.hip.order == ["XT", "sacral", "YT"]
    assert bridge.hip.neutral_up_difference == 0
    assert bridge.hip.inverse_residual < @tolerance
    assert r.w_m.ft.office == "W FROM HERE" and r.w_m.tf.office == "M FROM approaching Standing"
    assert r.w_m.mounted_strokes == nil

    assert r.first_missing == "material_point" and r.material_point == nil
    assert course.first_missing == "material_point" and course.material_point == nil
    assert course.acquisition == nil and course.restep == :held
    assert mounting.ordered_vertices == nil and mounting.seat_transform == nil
    assert mounting.support == nil and course.mounted_e == nil

    assert r.collar_sail.term == r.scope.local_term
    assert length(r.collar_sail.transport["purchases"]) == 4
    assert r.collar_sail.valve_face["support"] == nil
    assert r.collar_sail.valve_face["standing"] == "parallel-miss"
    assert r.collar_sail.mounted_support == nil
    assert r.head_tail.ft_disclosed_tail.turn == 1
    assert r.head_tail.tf_prepared.interim_interim_tail.confirmation == nil
    assert r.head_tail.tf_acquired_tail == nil and r.head_tail.common_supported_pin == nil

    assert r.bodies.operating_ribbon.station_binding == nil
    refute r.bodies.operating_ribbon.finite_face_comparison.forward.crosses_both
    refute r.bodies.operating_ribbon.finite_face_comparison.reciprocal.crosses_both
    assert_in_delta r.bodies.operating_ribbon.native_elevation_change, -0.115352444458, @tolerance
    assert r.bodies.bellows.station_transform == nil
    assert stage.oag_station.gauge.control.parameter > 1
    assert stage.oag_station.gauge.control.finite_parameter == 1

    verify_namespaced_datums(stage, r)
    verify_events(r)

    %{
      bridge: bridge,
      course: course,
      center: stage.center.point,
      registered: r,
      seat_offset: mounting.seat.to_observationing_center,
      regarding: stage.staged_advance.regarding
    }
  end

  defp verify_namespaced_datums(stage, r) do
    assert r.ring.namespace == "cb:yt-pipe"
    assert Enum.map(r.ring.regions, & &1.stations) == [[20, 24], [24, 28], [28, 32]]
    assert length(r.ring.stations) == 13 and length(r.ring.edges) == 12
    assert length(Enum.uniq_by(r.ring.faces, & &1.address)) == 96
    assert r.ring.physical_join == nil

    for %{id: id, point: point} <- r.ring.stations do
      read = verify_datum(stage, r, id)
      assert norm(sub(read.toward, point)) < @tolerance
    end

    for face <- r.ring.faces do
      read = verify_datum(stage, r, face.address)
      assert read.out_reading.scope.face_basis == face.basis
      assert norm(sub(read.toward, face.center)) < @tolerance
      assert length(face.corners) == 4 and face.corners != face.source_order
      assert face.inverse_residual < @tolerance
    end

    for id <- ~w(24 cb:yt-pipe/station/33 Gauge/station/24 cb:yt-pipe/edge/24-25),
        do: refute(AtRestReceivingCourse.signed_reference(stage, id))
  end

  defp verify_datum(stage, r, id) do
    read = AtRestReceivingCourse.signed_reference(stage, id)
    assert read.target == id and read.from == r.local_four.center
    assert read.out_reading.scope.revision == r.ring.revision
    assert read.out_reading.scope.reference == r.scope.reference
    assert read.out_reading.scope.term == r.scope.term
    assert read.out_reading.before == read.out_reading.return
    assert read.out_reading.status == :read_only and read.out_reading.effect == :none
    assert read.inverse < @tolerance
    read
  end

  defp verify_events(r) do
    events = r.out_readings
    assert events.filed_seventh.scope.filed_seventh.turn == 1
    assert events.filed_seventh.scope.filed_seventh.preceding == 0
    assert events.filed_seventh.before == events.filed_seventh.return
    assert events.filed_seventh.effect == :none

    for {row, index} <- Enum.with_index(events.staged_advances, 24) do
      assert row.scope.station == ["cb:yt-pipe", index, index + 1]
      assert row.return == row.before and row.effect == :none

      for d <- row.offsets do
        assert_in_delta d.extent, 0.13, @tolerance
        assert norm(add(d.vector, d.reciprocal)) < @tolerance
      end
    end

    assert length(events.staged_advances) == 3

    landing = events.landinging
    assert landing.station == ["cb:yt-pipe", 27, 28]
    assert landing.status == :refused and landing.after == nil and landing.effect == :none
    assert landing.return == landing.before and landing.before == r.local_four.corners
    assert landing.reason =~ "Missing finite receiving face"
  end

  defp verify_reciprocal_registration(a, b) do
    assert a.scope == b.scope
    assert a.ring.revision == b.ring.revision
    assert a.station_24.own_locative == b.station_24.own_locative

    assert_vector_inverse(
      b.station_24.from_seat_to_ring.vector,
      a.station_24.from_seat_to_ring.vector
    )

    assert_vector_inverse(b.station_24.seat_to_sacral.vector, a.station_24.seat_to_sacral.vector)
    assert_vector_inverse(b.w_m.from_ft_to_tf.vector, a.w_m.from_ft_to_tf.vector)
    assert_inverse(b.station_24.seat, a.station_24.seat)
    assert_inverse(b.station_24.sacral, a.station_24.sacral)

    for {ap, bp} <-
          Enum.zip(a.collar_sail.transport["transported"], b.collar_sail.transport["transported"]),
        do: assert_inverse(bp, ap)

    for {af, bf} <- Enum.zip(a.ring.faces, b.ring.faces) do
      assert af.address == bf.address

      for {ap, bp} <- Enum.zip(af.source_order ++ af.corners, bf.source_order ++ bf.corners),
          do: assert_inverse(bp, ap)
    end
  end

  defp verify_connected_return(conn, receiver, packet, elected, r) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr278-review-fixture",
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

    assert_reply(view, %{stage: %{station_registration: ^r}, center_clip: clip})
    chart = r.chart
    other = if(chart == "B", do: "A", else: "B")
    request = Map.merge(context, %{reference: clip, chart: chart})
    reference = r.scope.reference
    registration = r.scope.registration

    for target <-
          ~w(four here finished-table table monitor camera cb:yt-pipe/station/20 cb:yt-pipe/station/24 cb:yt-pipe/station/28 cb:yt-pipe/station/32 cb:yt-pipe/outer/20-21/0-1 cb:yt-pipe/outer/31-32/7-0) do
      datum = Map.merge(request, %{action: "reference", target: target})
      render_hook(view, "at-rest-center-clip", datum)
      assert_reply(view, %{reference_read: %{target: ^target, chart: ^chart, out_reading: read}})
      assert read.scope.registration == registration and read.effect == :none
      assert read.before == read.return
      render_hook(view, "at-rest-center-clip", datum)
      assert_reply(view, %{reference_read: %{out_reading: ^read}})
    end

    for target <- ~w(24 Gauge/station/24 cb:yt-pipe/station/33) do
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "reference", target: target})
      )

      assert_reply(view, %{refusal: "Choose a registered datum in this signed Harbor stage."})
    end

    for target <- ~w(center lower-left lower-right upper-right upper-left) do
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(request, %{action: "regard", choice: "center", center_target: target})
      )

      assert_reply(view, %{clip: %{oag: %{center_through: %{out_reading: reading}}}})
      assert reading.scope.target == target and reading.operation == :particular_regard
      assert reading.return == reading.before and reading.effect == :none
    end

    render_hook(view, "at-rest-center-clip", Map.put(request, :action, "return"))
    assert_reply(view, %{returned: true, registration: ^registration, chart: ^chart})

    render_hook(
      view,
      "at-rest-incoming-five",
      Map.merge(request, %{action: "read-five", chart: other})
    )

    assert_reply(view, %{
      refusal: "Recover this owner's current grant, retained Screen and signed local FOUR."
    })

    receipt = elected.receipt
    four = elected.retained_four
    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "read-five"))

    assert_reply(view, %{
      ordinary_five: %{
        receipt: ^receipt,
        retained_four: ^four,
        purchase_section: %{station_registration: %{scope: %{reference: ^reference}}}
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
