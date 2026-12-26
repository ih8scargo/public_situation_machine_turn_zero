Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR275SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestRestep,
    AtRestScene,
    AtRestTableGauge,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    HelicalNext,
    NeedleMixingRegarding,
    ProjectioningManifold,
    InauguralComingAboard,
    ThereHereRegard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr275_xxv_")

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

  test "B's retained authorized FIVE reads the native Gauge without appointing a station, material point or Gate" do
    b = Fixture.profile()
    a = Fixture.profile()
    third = Fixture.profile()
    b_file = prepare(b, "Own B prepared receiver")
    prepare(a, "A repeated A · same File")
    save(b)
    launch = Application.fetch_env!(@app, :private_machine)
    Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
    acquire(a)
    Application.put_env(@app, :private_machine, launch)
    refute AtRestRestep.synthetic?()
    witness = snapshot(third)

    cartridge_token = cartridge_offer(a, b, true)
    assert {:ok, %{received: content}} = cartridge(b, "receive", cartridge_token)
    invitation = offer(a, b)
    assert {:ok, %{guard: guard}} = exchange(b, "metadata", invitation)

    assert {:ok, %{receipt: hailing}} =
             exchange(
               b,
               "respond",
               Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert %{wall_facing: nil, bearing: %{degrees: bearing}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert {:ok, _} =
             Fixture.event(b.token, "ordinary_square", %{"index" => 3, "bearing" => bearing})

    packet_b = stage_packet(invitation, hailing, "B")
    packet_a = stage_packet(invitation, hailing, "A")
    assert {:ok, %{stage: _}} = exchange(b, "stage-center", packet_b)
    assert {:ok, %{ordinary_five: elected}} = center(b, packet_b, "elect-five")
    original_b = snapshot(b)
    original_a = snapshot(a)

    assert {:ok, %{stage: stage_b}} = center(b, packet_b, "read-center")
    assert {:ok, %{stage: stage_a}} = center(b, packet_a, "read-center")
    assert {:ok, %{ordinary_five: previous}} = center(b, packet_a, "read-five")
    assert elected.receipt == previous.receipt and elected.screen == previous.screen
    assert stage_b.path.receipt == content["id"]
    assert stage_b.path.road == content["course"]["road"]
    assert stage_b.path.term == content["digest"]
    assert stage_b.direction == %{from: content["from"], toward: content["toward"]}
    assert stage_a.path.selected_section == stage_b.path.selected_section
    assert stage_b.path.selected_section.authored_extent == elected.source.extent
    assert length(stage_b.path.selected_section.ordered_ends.near) == 4
    assert length(stage_b.path.selected_section.ordered_ends.far) == 4
    assert stage_b.path.selected_section.inverse_residual < @tolerance
    assert stage_a.acquisition == nil and stage_b.acquisition == nil

    course = elected.purchase_section.engaging_menting
    assert previous.purchase_section.engaging_menting.reference == course.reference
    assert course.content_receipt == content["id"]
    assert course.five.receipt == elected.receipt
    assert course.first_missing == "material_point"
    assert course.material_point == nil and course.mounted_e == nil and course.acquisition == nil
    attachment = elected.purchase_section.zero_i.purchasing_surface.five_mounting
    assert attachment.recipient.file == b_file["id"]
    assert attachment.recipient.file_revision == b_file["revision"]
    assert attachment.recipient.frame == content["toward"]

    gauge_b = stage_b.oag_station.gauge
    gauge_a = stage_a.oag_station.gauge
    assert gauge_b.point == stage_b.center.point
    assert gauge_b.native == stage_b.center.native
    assert gauge_b == AtRestTableGauge.station_reference(stage_b.center.point, "B")
    assert_in_delta gauge_a.distance, gauge_b.distance, @tolerance
    assert_in_delta gauge_a.control.parameter, gauge_b.control.parameter, @tolerance

    assert_in_delta gauge_b.control.parameter + gauge_b.control.reciprocal_parameter,
                    1.0,
                    @tolerance

    assert gauge_b.inverse_residual < @tolerance
    assert gauge_b.station_binding == nil and gauge_b.station_arrival == nil
    assert_inverse(gauge_b.point, gauge_a.point)
    assert_inverse(gauge_b.control.point, gauge_a.control.point)

    assert %{receiving_course: %{tf_aperture: %{square: nil, gate: %{standing: :held}}}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert {:error, :unauthorized_pathway} = center(third, packet_b, "read-five")

    assert {:error, :unauthorized_pathway} =
             center(b, Map.put(packet_b, "term", "other occurrence"), "read-center")

    assert snapshot(a) == original_a and snapshot(b) == original_b and snapshot(third) == witness

    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = cards(b)

    context =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "cr275",
        %{turn: 0},
        cards
      )

    registration = Grounding.groundward_registration(b.token, @holding, expected(b))
    assert registration.locative.sequence == attachment.seat.confirmation

    groundward = %{
      folder: %{"id" => @holding},
      file: nil,
      acquired_file: nil,
      registration: registration
    }

    basis = HelicalNext.reference()
    b_read = AtRestConjoint.read(cards, sources, "B", groundward, basis, context)
    a_read = AtRestConjoint.read(cards, sources, "A", groundward, basis, context)
    compare_axle_and_footing(b_read, a_read)
    compare_working_slices(b_read, a_read)
    compare_monitor(b_read, a_read)

    for chart <- ["B", "A"] do
      optics = ThereHereRegard.read(cards, chart)
      refute optics.eye.origin == optics.light.origin
      refute optics.eye.direction == optics.light.direction
      assert optics.engagingmenting.mounted_e3_transform == nil
      assert optics.engagingmenting.mounted_independent_receiver == nil
    end

    IO.inspect(
      {gauge_b.control.parameter, gauge_b.control.finite_parameter, gauge_b.distance,
       gauge_b.first_required},
      label: "Same B58 CENTER to finite Gauge: parameter, clamped parameter, distance and hold"
    )

    assert snapshot(b) == original_b

    assert {:ok, token} =
             CoStewardingProfile.authenticate(b.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    assert {:ok, %{ordinary_five: ^previous}} = center(%{b | token: token}, packet_a, "read-five")
    assert TheatreStanding.current_turn(cards(%{b | token: token})) == nil
    assert snapshot(a) == original_a and snapshot(third) == witness
  end

  test "operating Ribbon 27 and 28, mixing lengths, and archived /28 Gate identify separate finite sources" do
    route =
      read_json("docs/architecture/inspectioning/one-working-machine/operating-witness.json")[
        "route"
      ]

    ribbon = route["ribbon"]
    r27 = Enum.at(ribbon, 27)
    r28 = Enum.at(ribbon, 28)
    assert r27["id"] == "Above native Pan" and r28["id"] == "Far approach"
    segment = sub(r28["point"], r27["point"])
    length = norm(segment)
    assert_in_delta length, 1.218007167, @tolerance
    assert_in_delta Enum.at(segment, 1), -0.115352444, @tolerance
    incidence = Enum.map([r27, r28], &dot(unit(segment), &1["normal"]))
    assert Enum.at(incidence, 0) > Enum.at(incidence, 1)

    IO.inspect(incidence,
      label: "Operating Ribbon signed chord incidence with each own ordered source normal"
    )

    for chart <- ["B", "A"] do
      sign = &CardRelationings.point(&1, chart)
      from = sign.(r27["point"])
      toward = sign.(r28["point"])
      ray = sub(toward, from)

      for row <- [r27, r28] do
        vertices = Enum.map(row["vertices"], sign)
        hit = ProjectioningManifold.finite_incidence(vertices, from, ray)
        reverse = ProjectioningManifold.finite_incidence(vertices, toward, scale(ray, -1))
        assert hit.inside and reverse.inside
        assert_in_delta hit.parameter + reverse.parameter, 1.0, @tolerance
        assert_in_delta hit.signed, -reverse.signed, @tolerance
        assert norm(sub(hit.point, sign.(row["point"]))) < @tolerance
        outside = add(from, sub(Enum.at(vertices, 1), hd(vertices)) |> scale(5))
        assert %{inside: false} = ProjectioningManifold.finite_incidence(vertices, outside, ray)
      end
    end

    valve = ClaspedSections.valve()
    assert valve.route.addresses == ~w(/route/ribbon/15 /route/ribbon/16 /route/ribbon/17)
    mixing = NeedleMixingRegarding.read(CardMotor.initial(), "B")
    assert_in_delta mixing.chains.seventh.extent, 0.27, @tolerance
    assert_in_delta mixing.chains.sixth.extent, 0.28, @tolerance
    assert_in_delta mixing.chains.developed_mixing, 0.55, @tolerance
    assert mixing.valve.installed_actuation == nil

    workshop =
      read_json("docs/architecture/inspectioning/mixing-chamber-witness.json")["seventh_sixth"]

    refute workshop["anchor"] == r28["point"]
    assert Enum.all?(workshop["gates"], fn gate -> Enum.all?(gate["margins"], &(&1 > 0)) end)

    assert Enum.all?(workshop["narrow_gates"], fn gate ->
             Enum.all?(gate["margins"], &(&1 < 0))
           end)

    positive = Enum.map(workshop["gates"], & &1["signed_incidence"])
    assert workshop["reversed_incidence"] == Enum.map(positive, &(-&1))

    IO.inspect(
      {r27["point"], r28["point"], length,
       degrees(:math.atan2(Enum.at(segment, 1), norm(List.replace_at(segment, 1, 0)))), positive},
      label: "Operating /27 and /28 versus separate archived Gate incidence"
    )
  end

  defp compare_axle_and_footing(b, a) do
    axle_a = study(a.axle_regarding, "02")
    axle_b = study(b.axle_regarding, "02")
    [from, toward] = axle_a.yt_to_xt.course
    [[min_x, stock_lower, min_z], [max_x, stock_upper, max_z]] = axle_a.axle.a_bounds
    assert_in_delta axle_b.yt_to_xt.axial_gap, 1.46, @tolerance
    assert a.axle_regarding.motor_turned == false and b.axle_regarding.motor_turned == false
    assert axle_a.yt_to_xt.axle_intersections == [] and axle_b.yt_to_xt.axle_intersections == []
    assert axle_b.mounted_passage == nil and axle_b.same_occurrence_support == nil
    assert axle_b.yt_to_xt.inverse == Enum.reverse(axle_b.yt_to_xt.course)

    Enum.zip(axle_b.yt_to_xt.course, [from, toward])
    |> Enum.each(fn {signed, native} -> assert_inverse(signed, native) end)

    [x, y, z] = toward
    extension_endpoint = y - 1.50
    assert min_x < x and x < max_x and min_z < z and z < max_z
    assert stock_lower < extension_endpoint and extension_endpoint < stock_upper
    assert_in_delta stock_upper - extension_endpoint, 0.04, @tolerance
    assert_in_delta axle_b.retained_bore.clearance_per_side, 0.04, @tolerance
    b_landing = ClaspedSections.landing_section("B")
    a_landing = ClaspedSections.landing_section("A")
    [mix, valve, pan] = b_landing.intervals
    assert_in_delta mix.extent, 0.06, @tolerance
    assert_in_delta valve.extent, 0.04, @tolerance
    assert_in_delta pan.extent, 0.06, @tolerance
    assert mix.toward == valve.from and valve.toward == pan.from
    assert_in_delta b_landing.total_extent, 0.16, @tolerance
    assert_in_delta y - Enum.at(List.last(a_landing.intervals).toward, 1), 1.30, @tolerance
    assert b_landing.mounted_opening == nil
    assert b_landing.boundary["nativeStation24"]["occupiedPassageAvailable"] == false
    partition = ClaspedSections.valve_partition(ClaspedSections.valve(), [0, 0.04])
    [lower, upper_cut] = partition.cuts
    assert_in_delta lower.forward, 0.08 / 0.27, @tolerance
    assert_in_delta upper_cut.forward, 0.12 / 0.27, @tolerance
    assert_in_delta lower.forward + lower.returning, 1, @tolerance
    assert_in_delta upper_cut.forward + upper_cut.returning, 1, @tolerance
    assert partition.mounted == nil

    footing = ClaspedSections.footing()
    assert footing.residual < @tolerance
    [bottom, upper] = footing.mapped
    assert norm(sub(bottom, CardRelationings.native_point(mix.from, "B"))) < @tolerance
    assert norm(sub(upper, CardRelationings.native_point(valve.toward, "B"))) < @tolerance
    b_doll = b.tupleship.airiness_doll
    a_doll = a.tupleship.airiness_doll
    assert_inverse(b_doll.seat, a_doll.seat)
    assert_inverse(b_doll.up.toward, hd(footing.projection))
    refute b_doll.up.direct_cut.finite
    assert b_doll.up.mounted_transform == nil and b_doll.gauge.road_binding == nil
    assert Enum.map(b_doll.gauge.a04.addresses, & &1.address) == Enum.to_list(0..24)

    IO.inspect(
      {axle_a.yt_to_xt.course, axle_b.yt_to_xt.course, axle_a.axle.a_bounds, b_doll.up.vertical,
       b_doll.up.direct_cut.margin},
      label: "Signed YT TO XT, stock and Gauge miss"
    )
  end

  defp compare_working_slices(b, a) do
    native = a.tupleship.transverse.through
    reciprocal = b.tupleship.transverse.through
    assert reciprocal.forward == native.forward
    assert reciprocal.reciprocal == Enum.reverse(reciprocal.forward)
    assert reciprocal.seventh_receiver == nil and reciprocal.occupied_sweep == nil
    assert b.tupleship.transverse.motor_advanced == false
    assert_in_delta native.developed_centerline, reciprocal.developed_centerline, @tolerance

    for index <- [27, 28] do
      signed = Enum.at(reciprocal.sections, index)
      original = Enum.at(native.sections, index)
      assert signed.id == "snail:coil/#{index}"
      assert_inverse(signed.center, original.center)
      assert signed.inside.corners == Enum.reverse(signed.outside.corners)
      assert signed.inside.normal == scale(signed.outside.normal, -1)

      Enum.zip(signed.ordered_section, original.ordered_section)
      |> Enum.each(fn {point, from} -> assert_inverse(point, from) end)

      assert_in_delta signed.developed, original.developed, @tolerance

      IO.inspect(
        {signed.id, signed.center, signed.width, signed.prepared_section_depth, signed.developed},
        label: "Native assembly Bellows working slice B"
      )
    end
  end

  defp compare_monitor(b, a) do
    for reading <- [b, a] do
      assert reading.seam_regarding.mounted == nil
      cube = study(reading.seam_regarding, 7).cubes |> hd()
      assert_in_delta cube.edge, 0.04, @tolerance
      assert_in_delta cube.depth.signed_gap, 0.005, @tolerance
      assert cube.depth.mounted_clearance == nil
      center = CardRelationings.native_point(cube.center, reading.chart)
      evidence = study(reading.seam_regarding, 6)
      bounds = evidence.monitor.corners

      lo =
        Enum.min(Enum.map(bounds, &Enum.at(CardRelationings.native_point(&1, reading.chart), 2)))

      hi =
        Enum.max(Enum.map(bounds, &Enum.at(CardRelationings.native_point(&1, reading.chart), 2)))

      z = Enum.at(center, 2)
      overlap = min(z + 0.02, hi) - max(z - 0.02, lo)
      assert_in_delta overlap, 0.02, @tolerance
      assert study(reading.oag_regarding, "E").mounted_clearance == nil
    end
  end

  defp study(%{studies: rows}, id), do: Enum.find(rows, &(&1.id == id)).evidence
  defp study(%{plates: rows}, id), do: Enum.find(rows, &(&1.id == id)).evidence
  defp read_json(path), do: path |> File.read!() |> Jason.decode!()
  defp degrees(radians), do: radians * 180 / :math.pi()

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
