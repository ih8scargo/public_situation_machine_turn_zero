# Run from the exact Gobbs candidate with a disposable psm_thirtieth_restep_cr276_xxv_ database.
# This reproduces the CR-275 fixture prerequisites and verifies the CR-276 reciprocal scope.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR276SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestConjoint,
    AtRestRestep,
    AtRestScene,
    BoundedStageOne,
    CagingPassage,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    EmbodiedRegarding,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach,
    StandingLandinging,
    TheatreStanding,
    UpstandingRegarding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr276_xxv_")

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

  test "B's authorized center and FIVE retain the same signed Gauge source and first missing material point",
       %{conn: conn} do
    b = Fixture.profile()
    a = Fixture.profile()
    witness = Fixture.profile()
    b_file = prepare(b, "Own B prepared receiver")
    a_file = prepare(a, "A repeated A · same File 27")
    save(b)

    # Only the inherited synthetic supplier fixture needs an acquired source.
    launch = Application.fetch_env!(@app, :private_machine)

    try do
      Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
      acquire(a)
    after
      Application.put_env(@app, :private_machine, launch)
    end

    refute AtRestRestep.synthetic?()
    before_witness = snapshot(witness)

    content_token = cartridge_offer(a, b, true)
    assert {:ok, %{received: content}} = cartridge(b, "receive", content_token)
    invitation = offer(a, b)
    assert {:ok, %{guard: guard}} = exchange(b, "metadata", invitation)

    assert {:ok, %{receipt: hailing}} =
             exchange(
               b,
               "respond",
               Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert %{bearing: %{degrees: bearing}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert {:ok, _} =
             Fixture.event(b.token, "ordinary_square", %{"index" => 3, "bearing" => bearing})

    packet_b = stage_packet(invitation, hailing, "B")
    packet_a = stage_packet(invitation, hailing, "A")
    assert {:ok, %{stage: _}} = exchange(b, "stage-center", packet_b)
    assert {:ok, %{ordinary_five: elected}} = center(b, packet_b, "elect-five")
    before_b = snapshot(b)
    before_a = snapshot(a)

    {:ok, renewed_token} =
      CoStewardingProfile.authenticate(b.name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    renewed_b = %{b | token: renewed_token}

    reads =
      for {chart, packet} <- [{"B", packet_b}, {"A", packet_a}], into: %{} do
        assert {:ok, %{stage: stage}} = center(renewed_b, packet, "read-center")
        assert {:ok, %{ordinary_five: five}} = center(renewed_b, packet, "read-five")
        assert five.receipt == elected.receipt and five.screen == elected.screen
        assert stage.path.receipt == content["id"]
        assert stage.path.road == content["course"]["road"]
        assert stage.path.term == content["digest"]
        assert stage.path.selected_section.authored_extent == five.source.extent
        assert course_source_file(five) == a_file["id"]
        assert length(stage.path.selected_section.ordered_ends.near) == 4
        assert length(stage.path.selected_section.ordered_ends.far) == 4
        assert stage.path.selected_section.inverse_residual < @tolerance

        course = five.purchase_section.engaging_menting
        assert course.content_receipt == content["id"]
        assert course.five.receipt == five.receipt
        assert course.first_missing == "material_point"
        assert course.material_point == nil and course.mounted_e == nil
        assert course.restep == :held and course.acquisition == nil

        attachment = five.purchase_section.zero_i.purchasing_surface.five_mounting
        assert attachment.recipient.file == b_file["id"]
        assert attachment.recipient.file_revision == b_file["revision"]
        assert attachment.recipient.frame == content["toward"]

        gauge = stage.oag_station.gauge
        station = stage.oag_station.stationing
        assert station.chart == chart
        assert station.reference == course.gauge_stationing
        assert station.current.registration == hailing.registration
        assert station.current.screen == five.screen
        assert station.current.term == stage.path.term and station.current.road == stage.path.road
        assert station.current.extent == five.source.extent
        assert station.station_arrival == nil and station.footing_tongue.fitted_support == nil
        assert gauge.station_binding == nil and gauge.station_arrival == nil
        assert gauge.control.parameter > 1 and gauge.control.finite_parameter == 1

        assert_in_delta gauge.control.parameter + gauge.control.reciprocal_parameter,
                        1,
                        @tolerance

        assert gauge.inverse_residual < @tolerance
        assert_in_delta gauge.control.parameter, 2.5141583734, @tolerance
        assert_in_delta gauge.distance, 3.2280350850, @tolerance
        extents = Enum.map(station.axial.landing.intervals, & &1.extent)

        for {actual, expected} <- Enum.zip(extents, [0.06, 0.04, 0.06]),
            do: assert_in_delta(actual, expected, @tolerance)

        assert length(extents) == 3
        assert station.axial.landing.mounted_opening == nil

        {chart, {stage, gauge, station, course}}
      end

    {stage_b, gauge_b, station_b, course_b} = reads["B"]
    {stage_a, gauge_a, station_a, course_a} = reads["A"]
    assert course_b.reference == course_a.reference
    assert station_b.reference == station_a.reference
    assert stage_b.path.selected_section == stage_a.path.selected_section
    assert_inverse(gauge_b.point, gauge_a.point)
    assert_inverse(gauge_b.control.point, gauge_a.control.point)
    assert station_b.stationings.scope == :filed_operating_ribbon
    assert station_b.mixing.source == station_b.stationings.source
    assert station_b.bellows.source != station_b.stationings.source

    assert {:error, :unauthorized_pathway} = center(witness, packet_b, "read-five")
    assert {:error, :unauthorized_pathway} = center(a, packet_b, "read-five")

    assert {:error, :unauthorized_pathway} =
             center(renewed_b, Map.put(packet_b, "term", "other occurrence"), "read-center")

    registration = Grounding.groundward_registration(renewed_token, @holding, expected(renewed_b))
    assert registration.locative.sequence == course_b.five.seat.confirmation

    assert snapshot(renewed_b) == before_b
    assert snapshot(a) == before_a and snapshot(witness) == before_witness
    assert TheatreStanding.current_turn(cards(renewed_b)) == nil

    IO.inspect(
      %{
        parameter: gauge_b.control.parameter,
        bounded: gauge_b.control.finite_parameter,
        distance: gauge_b.distance,
        inverse: gauge_b.inverse_residual,
        first_material: course_b.first_missing,
        first_gauge: station_b.first_required
      },
      label: "B58, same CENTER and FIVE"
    )

    assert stage_b.path.selected_section.authored_extent == [3, 10]
    verify_source_caging(cards(a), stage_b.path.road)
    verify_connected_return(conn, renewed_b, packet_b, elected, station_b.reference)
    assert snapshot(renewed_b) == before_b
    compare_native_bridge(cards(renewed_b), registration)
  end

  defp course_source_file(five) do
    case five.purchase_section.engaging_menting.source.file do
      %{"id" => id} -> id
      %{id: id} -> id
      id when is_binary(id) -> id
    end
  end

  defp verify_source_caging(cards, road) do
    a = CagingPassage.read(cards, "A").authored
    b = CagingPassage.read(cards, "B").authored
    assert a.count == 27 and b.count == 27
    assert a.road == road and b.road == road
    assert a.three_nines == b.three_nines

    assert Enum.map(b.three_nines.groups, & &1.addresses) ==
             [Enum.to_list(1..9), Enum.to_list(10..18), Enum.to_list(19..27)]

    assert Enum.map(b.three_nines.groups, &length(&1.internal)) == [8, 8, 8]
    assert Enum.map(b.three_nines.bridges, & &1.addresses) == [[9, 10], [18, 19]]
    assert b.mounted_stitches == nil
    for {bp, ap} <- Enum.zip(b.boundaries, a.boundaries), do: assert_inverse(bp, ap)
  end

  defp verify_connected_return(conn, b, packet, elected, gauge_reference) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr276-review-fixture",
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

    request = Map.merge(context, %{action: "read-five", chart: "B", reference: reference})
    render_hook(view, "at-rest-incoming-five", %{request | chart: "A"})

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
    assert_reply(view, %{returned: ^four, receipt: ^receipt, chart: "B"})
  end

  defp compare_native_bridge(cards, registration) do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})

    context =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "cr276",
        %{turn: 0},
        cards
      )

    groundward = %{
      folder: %{"id" => @holding},
      file: nil,
      acquired_file: nil,
      registration: registration
    }

    helix = HelicalNext.reference()
    read_b = AtRestConjoint.read(cards, sources, "B", groundward, helix, context)
    read_a = AtRestConjoint.read(cards, sources, "A", groundward, helix, context)
    b = read_b.tupleship.akimbo
    a = read_a.tupleship.akimbo

    assert b.body.order == ["L", "S", "R"]
    assert a.body.order == b.body.order
    assert b.body.installed_pose == nil
    assert_inverse(b.seam.seat, a.seam.seat)
    assert a.seam.seat == [3, 1, -3]
    assert a.seam.w == [3, 2.4, -1]

    for {bp, ap} <- Enum.zip(b.body.points ++ b.seam.w_seam, a.body.points ++ a.seam.w_seam),
        do: assert_inverse(bp, ap)

    assert b.seam.hip_offices.points == %{xt: hd(b.body.points), yt: List.last(b.body.points)}
    assert b.seam.axes.up == [0, 0, -1]
    assert b.seam.hip_offices.coupled_bar_purchase == nil
    assert b.correspondence.appointed_side_to_xt_yt == nil
    assert b.correspondence.forward.from == b.correspondence.reciprocal.toward
    assert b.correspondence.forward.toward == b.correspondence.reciprocal.from

    basis = CardThreshold.source()["here"]["basis"]
    check_hip_frames(a, b, basis)
    check_seventh_reference(cards)
    check_prepared_seventh_and_helix(read_a, read_b, helix)
  end

  defp check_hip_frames(a, b, [_u, v, n]) do
    delta_a = a.seam.hip_offices.signed_difference
    delta_b = b.seam.hip_offices.signed_difference
    flat = ProjectioningManifold.reliable()["here"]["basis"]
    [_u, flat_v, flat_n] = flat
    assert_in_delta dot(delta_b, b.seam.axes.up), 0, @tolerance
    assert_in_delta dot(delta_b, ClaspedSections.vector(v, "B")), 0.052168564059, @tolerance
    assert_in_delta dot(delta_b, ClaspedSections.vector(n, "B")), 0.031181210702, @tolerance
    assert_in_delta dot(delta_a, flat_v), -0.060776862183, @tolerance
    assert_in_delta dot(delta_a, flat_n), 0, @tolerance

    [x, pivot, y] = a.body.points

    turn = fn point, degrees ->
      add(pivot, RoomRibbon.rotate(sub(point, pivot), [1, 0, 0], degrees * :math.pi() / 180))
    end

    [xp, yp] = Enum.map([x, y], &turn.(&1, -45))
    [xr, yr] = Enum.map([x, y], &turn.(&1, 45))
    assert_in_delta Enum.at(xp, 1), 1.194271637228, @tolerance
    assert_in_delta Enum.at(yp, 1), 1.237247368617, @tolerance
    assert dot(ClaspedSections.vector(sub(yr, xr), "B"), b.seam.axes.up) < 0

    assert_in_delta dot(ClaspedSections.vector(sub(yp, xp), "B"), b.seam.axes.up),
                    0.042975731389,
                    @tolerance

    repeat = [xp, yp] |> Enum.map(&norm(sub(turn.(&1, -45), &1))) |> Enum.max()
    assert_in_delta repeat, 0.106653113186, @tolerance

    for chart <- ["A", "B"] do
      body = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
      assert Enum.map(body["hipSections"], &length(&1["vertices"])) == [4, 4, 4]
    end

    [u, v, n] = Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &ClaspedSections.vector(&1, "B"))
    assert_in_delta dot(cross(u, v), n), 1, @tolerance

    IO.inspect(
      %{
        repeated_pitch_displacement: repeat,
        native_up: dot(delta_b, b.seam.axes.up),
        inclined:
          dot(
            delta_b,
            ClaspedSections.vector(Enum.at(CardThreshold.source()["here"]["basis"], 1), "B")
          )
      },
      label: "Held Hip THREE and separate PRETEND pitch"
    )
  end

  defp check_seventh_reference(cards) do
    approach =
      cards
      |> get_in(["native", "A"])
      |> ResponsiveApproach.restore()
      |> ResponsiveApproach.command("bar-regarding", %{"station" => "0"})
      |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
      |> Map.put(:finite_closure, true)
      |> Map.put(:seventh_reference, true)

    proposal = FurnishingSurface.ordinary_proposal(cards)

    for chart <- ["B", "A"] do
      reference = StandingLandinging.read(cards, approach, proposal, chart).seventh_reference
      assert reference["bar"]["approaching"] == Enum.reverse(reference["bar"]["returning"])
      assert reference["bar"]["road"]["barAndRoadShareOrderedSource"]
      assert reference["seams"]["sixth"] == nil and reference["seams"]["seventh"] == nil
      assert reference["seams"]["commonPoint"] == nil
      assert reference["acquired"] == nil
    end
  end

  defp check_prepared_seventh_and_helix(a, b, reference) do
    a_cage = a.caging_passage
    b_cage = b.caging_passage
    assert a_cage.authored == nil and b_cage.authored == nil
    assert b_cage.workshop.matched_cob_source
    assert b_cage.workshop.line_id == a_cage.workshop.line_id

    for {bp, ap} <- Enum.zip(b_cage.workshop.letters, a_cage.workshop.letters) do
      assert bp.identity == ap.identity

      for {bt, at} <- Enum.zip(bp.toes, ap.toes) do
        assert bt.address == at.address and bt.office == at.office
        assert_inverse(bt.point, at.point)
      end
    end

    br = HelicalNext.regarding(reference, "B")
    ar = HelicalNext.regarding(reference, "A")
    assert br.gauge_station_binding == nil and br.mounted_wheel == nil
    assert br.fixed_seat.inverse == ar.fixed_seat.regarded
    assert Enum.map(br.stations, & &1.index) == Enum.to_list(0..16)
    assert Enum.map(Enum.take(br.stations, 9), & &1.degrees) == Enum.map(0..8, &(&1 * 45))
    assert Enum.at(br.stations, 0).ordinal == Enum.at(br.stations, 8).ordinal
    refute Enum.at(br.stations, 0).point.regarded == Enum.at(br.stations, 8).point.regarded

    for {bs, as} <- Enum.zip(br.stations, ar.stations),
        do: assert_inverse(bs.point.regarded, as.point.regarded)

    source_a = Enum.map(ar.stations, & &1.point.regarded)
    source_b = Enum.map(br.stations, & &1.point.regarded)
    law_a = AnchoredProjectioning.lettering_chart(source_a, 0.25)
    law_b = AnchoredProjectioning.lettering_chart(Enum.reverse(source_b), 0.25)
    seven = law_b["seven"]
    assert seven["available"] > 0
    assert_in_delta seven["particular"], 0.25 * seven["available"], @tolerance
    assert_in_delta seven["three"]["projected"], seven["four"]["return"], @tolerance
    assert_in_delta law_a["presented"], law_b["presented"], @tolerance

    IO.inspect(Map.take(seven, ~w(available particular remaining reciprocalResidual)),
      label: "Prepared same-helix address order, elected arithmetic trial"
    )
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
