defmodule PublicSituationMachineTurnZero.Architecture.RoomingFashionTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    AtRestRestep,
    CardMotor,
    CardRelationings,
    CardThreshold,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    RoomingFashion,
    TheatreStanding
  }

  setup do
    app = :public_situation_machine_turn_zero
    prior_routes = Application.fetch_env(app, :dev_routes)
    prior_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case prior_routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if prior_db,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", prior_db),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  test "inaugural confirmation preserves the ordered first opening and its own successor" do
    door = InauguralComingAboard.prepared()
    owner = elect_opening(door)
    [one, two] = InauguralComingAboard.pockets(door)
    approach = ResponsiveApproach.initial()
    assert {:ok, first} = InauguralComingAboard.prospect(door, one["key"], [0, 0], approach)
    assert {:ok, second} = InauguralComingAboard.prospect(door, two["key"], [0, 0], approach)
    before = Grounding.diorama_standing(owner).cards

    assert {:error, _} = operate(owner, "inaugural_confirm", %{"lock" => second})
    assert Grounding.diorama_standing(owner).cards == before

    assert {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => first})
    seated = Grounding.diorama_standing(owner).cards
    binding = InauguralComingAboard.successor_candidate(seated)
    assert binding["source"] == two["key"]

    assert {:ok, successor} =
             InauguralComingAboard.successor_prospect(
               seated,
               Map.merge(binding, %{"address" => [0.12, -0.08], "placement" => "from-within"})
             )

    params = %{
      "lock" => successor,
      "face" => "A",
      "expected_sequence" => seated["sequence"],
      "expected_holding" => "personal"
    }

    other = seat()
    other_cards = Grounding.diorama_standing(other).cards
    assert other_cards["inaugural_coming_aboard"]["evidence"] == first
    assert {:error, _} = operate(other, "inaugural_successor", params)
    assert Grounding.diorama_standing(other).cards == other_cards

    assert {:ok, scope} = Grounding.locative_owner_scope(owner)
    assert successor["ownerScope"] == scope
    legacy = update_in(seated["inaugural_coming_aboard"], &Map.delete(&1, "ownerScope"))
    assert {:ok, ^successor} = InauguralComingAboard.successor_prospect(legacy, successor, scope)

    assert {:error, _} =
             operate(owner, "inaugural_successor", %{params | "expected_sequence" => -1})

    assert {:ok, _} = operate(owner, "inaugural_successor", params)
    after_successor = Grounding.diorama_standing(owner).cards
    assert after_successor["inaugural_coming_aboard"]["evidence"] == first
    assert after_successor["inaugural_coming_aboard"]["successor"] == successor
    assert successor["materialReceipt"] == nil
  end

  test "interpolation keeps the two signed departures and the conditional Landing at the same ROOMING" do
    owner = seat()
    assert {:ok, _} = operate(owner, "ordinary_aboard", %{})
    draft(owner, ["garden"], "garden-notes", "A signed Rooming measurement")
    cards = Grounding.diorama_standing(owner).cards
    assert {:ok, _} = AtRestRestep.regard(owner, cards, "personal", 9)
    cards = Grounding.diorama_standing(owner).cards
    current = read(owner)
    frame = current["frame"]
    request = %{"frame" => frame["identity"], "digest" => current["stringRevision"]}

    assert {:ok, reading} =
             Grounding.rooming_fashion(owner, "personal", {:interpolation_read, request}, nil)

    assert reading.two_froms.frame == frame["identity"]
    assert reading.two_froms.opening_slice == frame["room"]["thresholdSource"]
    assert reading.two_froms.rooming == frame["room"]["id"]
    assert reading.two_froms.pocket == reading.pocket
    assert reading.two_froms.antecedent == frame["antecedent"]

    assert %{for_here: 6, for_over_across: 6, through: 4, supported_accommodation: nil} =
             reading.resolutioning

    a = reading.two_froms.charts["A"]
    b = reading.two_froms.charts["B"]
    assert a.seat.from == [3, 1, -3]
    assert a.ground.from == [3, 0, -3]
    assert a.seat.occasion == 1
    assert a.ground.source == "TraversalingPurchase.medium/0 · Groundward ZERO"
    assert a.seat.toward == a.ground.toward

    for departure <- [:seat, :ground] do
      assert b[departure].from == CardRelationings.point(a[departure].from, "B")
      assert b[departure].toward == CardRelationings.point(a[departure].toward, "B")
      assert_in_delta b[departure].length, a[departure].length, 1.0e-12

      for chart <- [a, b] do
        assert chart[departure].return_components == Enum.map(chart[departure].components, &(-&1))
        assert chart[departure].inverse_residual < 1.0e-12
      end
    end

    assert reading.charts["A"].conditional_landing.above["projectedContinuationAvailable"]

    refute reading.charts["A"].conditional_landing.boundary["nativeStation24"][
             "occupiedPassageAvailable"
           ]

    assert is_nil(reading.acquired)
    assert Grounding.diorama_standing(owner).cards == cards

    stale = %{request | "digest" => "unrelated"}

    assert {:error, _} =
             Grounding.rooming_fashion(owner, "personal", {:interpolation_read, stale}, nil)
  end

  test "interpolation reads the filed Table and Pocketing settings in the elected signed occurrence" do
    owner = seat()
    assert {:ok, _} = operate(owner, "ordinary_aboard", %{})
    cards = Grounding.diorama_standing(owner).cards
    address = [0.25, -0.25]
    binding = InauguralComingAboard.successor_candidate(cards)

    assert {:ok, prospect} =
             InauguralComingAboard.successor_prospect(
               cards,
               Map.merge(binding, %{"address" => address, "placement" => "from-within"})
             )

    assert {:ok, _} =
             operate(owner, "inaugural_successor", %{
               "lock" => prospect,
               "face" => "A",
               "expected_sequence" => cards["sequence"],
               "expected_holding" => "personal"
             })

    draft(owner, ["garden"], "garden-notes", "Measure the current signed receiver")
    cards = Grounding.diorama_standing(owner).cards

    assert {:ok, _} =
             operate(owner, "ordinary_regarding", %{
               "action" => "point",
               "along" => 0,
               "address" => address,
               "pivot" => 9,
               "occasion" => FurnishingSurface.ordinary_occasion(cards)
             })

    cards = Grounding.diorama_standing(owner).cards
    current = read(owner)
    request = %{"frame" => current["frame"]["identity"], "digest" => current["stringRevision"]}

    assert {:ok, reading} =
             Grounding.rooming_fashion(owner, "personal", {:interpolation_read, request}, nil)

    settings = reading.out_by_settings
    assert settings.frame == reading.two_froms.frame
    assert settings.opening_slice == reading.two_froms.opening_slice
    assert settings.road == reading.two_froms.road
    assert settings.turn == reading.turn
    assert settings.revision == reading.term
    assert settings.address == address
    assert settings.receiver == reading.two_froms.pocket
    assert settings.native_ordinates == [0.075, -0.05, 0]
    assert is_nil(settings.mounted)

    circuit = reading.seated_circuit

    assert {circuit.frame, circuit.road, circuit.pocket, circuit.address, circuit.term} ==
             {settings.frame, settings.road, settings.receiver, address, settings.revision}

    assert is_nil(circuit.material_transfer)

    native_circuit = circuit.charts["A"]
    reciprocal_circuit = circuit.charts["B"]
    assert native_circuit.origin == [3, 0, -3]
    assert_vectors(reciprocal_circuit.origin, [6, 2.02, 0.40])

    native_places = Map.new(native_circuit.places, &{&1.id, &1})
    assert native_places["World ZERO"].offset == [0, 0, 1]
    assert native_places["Seat ONE"].offset == [0, 1, 0]
    assert_vectors(native_places["Sacral PITTONING"].offset, [0, 1.10, -0.175])
    assert_vectors(native_places["K"].offset, [0, 1.10, 2])
    assert native_places["Structural Table"].offset == [3, 3, 1]
    assert native_places["Elected Pocketing"].point == reading.two_froms.charts["A"].seat.toward
    assert length(native_circuit.approaches) == 8
    assert [%{id: "ROOMING/01"}] = Enum.filter(native_circuit.approaches, & &1.elected)
    assert circuit.longhouse.authorized == false
    assert circuit.longhouse.receipt == nil
    assert_in_delta circuit.longhouse.level["fromLonghouse"], -0.598198052, 1.0e-9
    [here_crossings, monitor_crossings, staging_crossings] = native_circuit.longhouse_crossings
    assert [%{finite: true, point: here_point, segment: 8}] = here_crossings.crossings
    assert_vectors(here_point, [3, 2.4, -1.035])
    assert [%{finite: false, parameter: monitor_parameter}] = monitor_crossings.crossings
    assert_in_delta monitor_parameter, 0.099094544, 1.0e-9
    assert [%{finite: false}, %{finite: false}] = staging_crossings.crossings

    here_a = native_circuit.here_to_guide
    here_b = reciprocal_circuit.here_to_guide
    assert_vectors(here_a.from_guide, [0, 0, -0.035])
    assert_vectors(here_b.from_guide, [0, -0.035, 0])
    assert_vectors(here_b.return, [0, 0.035, 0])
    assert_in_delta here_a.from_seam_extent, 1.300471068, 1.0e-9
    assert_in_delta here_a.reference_extent, 1.30, 1.0e-12
    assert is_nil(here_a.support)

    for {native, reciprocal} <- Enum.zip(native_circuit.places, reciprocal_circuit.places) do
      assert reciprocal.point == CardRelationings.point(native.point, "B")
      [x, y, z] = native.offset
      assert_vectors(reciprocal.offset, [x, z, -y])
    end

    for {native, reciprocal} <-
          Enum.zip(native_circuit.workshop_crossings, reciprocal_circuit.workshop_crossings) do
      assert reciprocal.point == CardRelationings.point(native.point, "B")
      assert native.station == reciprocal.station
      assert native.return_station == reciprocal.return_station
    end

    assert reading.budget.phase == :prepared
    assert reading.budget.stringing.paid_out == nil
    assert reading.budget.chaining.used == nil
    assert reading.budget.holds.wall_pin =~ "last toe and Road"

    extent = reading.road_extent
    assert extent.interval == reading.road["interval"]
    assert extent.returning == Enum.reverse(extent.interval)
    assert_in_delta extent.reserved + extent.remaining, extent.developed, 1.0e-12
    assert_in_delta extent.fraction, 0.125, 1.0e-12
    assert_in_delta extent.source_fraction, extent.fraction, 1.0e-12

    regarding = reading.reciprocal_regarding

    assert {regarding.frame, regarding.road, regarding.pocket, regarding.address, regarding.term} ==
             {settings.frame, settings.road, settings.receiver, address, settings.revision}

    assert regarding.material_contact == nil
    forward = regarding.charts["A"]
    reciprocal = regarding.charts["B"]

    assert forward.table.marks == [
             [4.5, 3.02, -2],
             [5.5, 3.02, -2],
             [6.5, 3.02, -2],
             [7.5, 3.02, -2]
           ]

    assert forward.table.returning == Enum.reverse(forward.table.marks)

    assert reciprocal.table.marks ==
             Enum.map(forward.table.marks, &CardRelationings.point(&1, "B"))

    assert reciprocal.table.returning == Enum.reverse(reciprocal.table.marks)
    assert forward.cob_rise == [[6, 3, -2], [6, 4, -2]]
    assert reciprocal.cob_rise == Enum.map(forward.cob_rise, &CardRelationings.point(&1, "B"))
    assert forward.transverse.returning == Enum.reverse(forward.transverse.approaching)

    assert reciprocal.transverse.approaching ==
             Enum.map(forward.transverse.approaching, &CardRelationings.point(&1, "B"))

    assert length(forward.filed_circuit) == 5
    assert Enum.all?(forward.filed_circuit, &(&1.returning == Enum.reverse(&1.outbound)))
    assert forward.optical.eye.addressed_face["inside"]
    assert forward.optical.light.addressed_face["inside"]
    assert forward.optical.source_separation > 0
    assert forward.optical.physical_passage == nil
    assert forward.optical.target == reading.two_froms.charts["A"].seat.toward
    assert forward.optical.angle > 0

    assert [yt_from, yt_toward] = forward.material_yt.outbound
    assert yt_from == forward.optical.target
    assert_vectors(yt_toward, List.update_at(yt_from, 1, &(&1 + 6)))
    assert forward.material_yt.returning == [yt_toward, yt_from]

    assert reciprocal.material_yt.outbound ==
             Enum.map([yt_from, yt_toward], &CardRelationings.point(&1, "B"))

    assert is_nil(forward.material_yt.mounted)

    joint_a = forward.attachment.comparison
    joint_b = reciprocal.attachment.comparison
    assert_vectors(joint_a["archivedExit"], [3.18, 1.19, -3.02])
    assert_vectors(joint_b["archivedExit"], CardRelationings.point(joint_a["archivedExit"], "B"))
    assert_vectors(joint_a["direction"], [0, 1, 0])
    assert_vectors(joint_b["direction"], [0, 0, -1])
    assert joint_b["planeSeparation"] == joint_a["planeSeparation"]
    refute joint_a["standing"] == "finite-comparison"
    assert is_nil(joint_a["support"])
    assert is_nil(forward.attachment.matched)
    assert forward.attachment.transport_residual < 1.0e-12

    pull = regarding.pulling
    triangle = regarding.purchase_comparison
    assert is_nil(pull.actual_pull)
    assert pull.elected_reference["sourceAddress"] == address
    assert pull.neutral_reference["sourceAddress"] == [0, 0]
    assert_in_delta triangle.one.shortfall, 0.009766013, 1.0e-9
    assert_in_delta triangle.seventh.shortfall, 0.069971861, 1.0e-9
    assert_in_delta triangle.difference, 0.060205848, 1.0e-9
    assert_in_delta triangle.residual, 0.000205848, 1.0e-9
    assert_in_delta triangle.inclination, 20.048424860, 1.0e-8
    assert_in_delta triangle.reliable_inclination, 19.471220634, 1.0e-9
    p_a = pull.charts["A"]
    p_b = pull.charts["B"]
    assert_in_delta p_a.neutral["planeSeparation"], -0.490233987, 1.0e-9
    n = p_a.neutral["finiteParallel"]
    assert_in_delta abs(n["signedLateralExcess"]), 1.343373037, 1.0e-9
    assert_in_delta n["signedVerticalExcess"], -0.085, 1.0e-9
    assert_in_delta n["parallelLineDistance"], 1.430028139, 1.0e-9
    assert_in_delta n["segmentDistance"], n["parallelLineDistance"], 1.0e-12
    assert n["pointDistance"] > n["segmentDistance"]
    assert_vectors(n["segmentAddress"], [0.085, 0.28])
    assert p_a.elected["planeSeparation"] > 0

    assert p_b.neutral["finiteParallel"]["return"] ==
             Enum.map(n["return"], &CardRelationings.point(&1, "B"))

    assert p_a.toward_here_return == Enum.reverse(p_a.toward_here)

    assert p_b.toward_here_return ==
             Enum.map(p_a.toward_here_return, &CardRelationings.point(&1, "B"))

    assert p_b.zero == CardRelationings.point(p_a.zero, "B")
    assert_in_delta p_a.bar_extent, 2.40, 1.0e-12
    assert is_nil(p_a.material_five)

    locative = regarding.terminal_succession
    assert locative.standing == "registered locative comparison"
    assert locative.rooming["thresholdSource"] == settings.opening_slice
    assert locative.address == address
    assert locative.receiver == settings.receiver
    assert is_nil(locative.material_receipt)
    a = locative.charts["A"]
    b = locative.charts["B"]
    assert a.toward == yt_from
    assert a.return == [a.toward, a.from]
    assert b.return == Enum.map(a.return, &CardRelationings.point(&1, "B"))
    assert_vectors(b.threshold_in_terminal, a.threshold_in_terminal)
    assert_vectors(a.terminal_axis, [0, 1, 0])
    assert_vectors(b.terminal_axis, [0, 0, -1])
    assert a.inverse_residual < 1.0e-12
    assert b.inverse_residual < 1.0e-12

    road = FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(cards))
    wrong_road = Map.put(road, "receivingAddress", [settings.receiver, [0, 0]])

    assert %{standing: "receiver mismatch"} =
             InauguralComingAboard.terminal_succession(cards, "personal", wrong_road, [
               yt_from,
               yt_toward
             ])

    assert %{standing: "unregistered"} =
             InauguralComingAboard.terminal_succession(cards, "different", road, [
               yt_from,
               yt_toward
             ])

    for office <- [:eye, :light] do
      assert reciprocal.optical[office].path ==
               Enum.map(forward.optical[office].path, &CardRelationings.point(&1, "B"))

      assert reciprocal.optical[office].returning == Enum.reverse(reciprocal.optical[office].path)
    end

    assert forward.seventh.aperture != forward.eighth.points
    assert forward.eighth.phase == -45
    assert forward.eighth.returning == Enum.reverse(forward.eighth.points)
    assert is_nil(forward.seventh.mounted)

    pivoted = put_in(cards, ["native", "A", "bar_scan"], 2)

    assert {:ok, altered} =
             AtRestRestep.interpolation_read(pivoted, "personal", nil, current["frame"])

    pivoted_regarding = altered.reciprocal_regarding.charts["A"]
    altered_pull = altered.reciprocal_regarding.pulling
    assert altered_pull.grip_station == 2
    assert altered_pull.grip_degrees == 18
    refute altered_pull.charts["A"].grip == p_a.grip
    assert altered.reciprocal_regarding.purchase_comparison == triangle
    assert_in_delta pivoted_regarding.transverse.degrees, 18, 1.0e-12
    assert pivoted_regarding.transverse.approaching != forward.transverse.approaching
    assert pivoted_regarding.table == forward.table
    assert pivoted_regarding.cob_rise == forward.cob_rise
    assert pivoted_regarding.eighth == forward.eighth
    assert_in_delta pivoted_regarding.transverse.developed, forward.transverse.developed, 1.0e-12

    a = settings.charts["A"]
    b = settings.charts["B"]
    [x, y, z] = a.reliable.from
    assert {x, z} == {3, -1}
    assert_in_delta y, 1.10, 1.0e-12
    assert a.reliable.toward == [3, 2.40, -1]
    assert_vectors(a.reliable.components, [0, 1.30, 0])
    assert_vectors(b.reliable.components, [0, 1.30, -1.30 * :math.sqrt(2)])

    assert Enum.map(a.table, &{&1.office, &1.tilt}) ==
             [{"F", 0}, {"F", 45}, {"F", 90}, {"Seat ONE", 90}, {"Seat ONE", 45}, {"Seat ONE", 0}]

    assert Enum.all?(a.table, &(abs(&1.radius - 1.5) < 1.0e-12))
    assert_vectors(Enum.at(a.table, 3).step.components, [-3, -1.02, -:math.sqrt(2)])
    assert_vectors(List.last(a.table).accumulated.components, [-3, -1.02, -:math.sqrt(2)])

    [first, second] = CardThreshold.source()["pockets"]
    assert Enum.map(a.settings, & &1.source) == [first["key"], second["key"]]
    assert settings.receiver == second["key"]
    [_, next] = a.settings
    assert next.center == second["center"]
    assert next.footprint == second["footprint"]
    assert next.axes == second["basis"]
    assert_vectors(next.step.components, [1.337425367, -1.094257119, 1.547513258])
    assert_in_delta next.step.length, 1.728035085, 1.0e-9
    assert a.elected_address.toward == reading.two_froms.charts["A"].seat.toward
    assert a.pointing.toward == a.elected_address.toward
    assert settings.receiving_fitment.collar_source
    assert settings.receiving_fitment.collar_residual < 1.0e-12
    assert settings.receiving_fitment.needle_residual < 1.0e-12

    wedging = reading.inaugural_wedging
    assert wedging.frame == settings.frame
    assert wedging.trial.thickness == 0.04
    assert wedging.succeeding_confirmation["source"] == settings.receiver
    assert wedging.succeeding_confirmation["address"] == address
    assert wedging.first_confirmation < wedging.succeeding_confirmation["occasion"]
    assert is_nil(wedging.mounted)
    triangle = wedging.charts["A"].triangle
    assert triangle == [[3, 0, -4], [3, 1, -4], [3, 1, -3]]
    assert wedging.charts["B"].triangle == Enum.map(triangle, &CardRelationings.point(&1, "B"))
    assert wedging.charts["A"].seat == reading.two_froms.charts["A"].seat.from

    setoff = reading.projectioning_setoff
    assert_vectors(setoff.table_interval, [2.98, 3.02])
    assert_in_delta setoff.table_thickness, 0.04, 1.0e-12
    assert_vectors(setoff.shortfalls, [0.30, 0.32])
    assert_in_delta setoff.midpoint, 0.31, 1.0e-12
    assert_vectors(setoff.offsets, [-0.01, 0.01])
    assert_in_delta setoff.intermediate_level, 3.01, 1.0e-12
    assert_in_delta setoff.structural_rise, 1.0, 1.0e-12
    assert_in_delta setoff.finished_rise, 0.98, 1.0e-12
    assert_in_delta setoff.rise_difference, 0.02, 1.0e-12
    assert is_nil(setoff.mounted_centerline)

    purchases = reading.paired_projectioning

    assert {purchases.frame, purchases.opening_slice, purchases.road, purchases.pocket,
            purchases.address} ==
             {settings.frame, settings.opening_slice, settings.road, settings.receiver, address}

    assert purchases.revision == reading.term
    assert_vectors(purchases.scalar_partition, [0, 0.01, 0.02, 0.03, 0.04])
    assert_vectors(purchases.valve_interval, [1, 1.04])
    assert is_nil(purchases.mounted)

    here = purchases.charts["A"].here
    across = purchases.charts["A"].over_across
    assert here.toward == a.elected_address.toward
    assert_vectors(across.toward, [2.080761184, 3.6, -2.080761184])
    assert here.table_height_gap < 0
    assert across.table_height_gap > 0
    assert here.valve_height_gap > 0
    assert across.valve_height_gap > 0
    assert purchases.terminal_separation > 4
    assert purchases.total_table_normal_extent < setoff.rise_difference
    assert purchases.charts["A"].upstanding_to_collar.length > 0

    cuts = purchases.charts["A"].valve_cuts
    reciprocal_cuts = purchases.charts["B"].valve_cuts
    assert_vectors(Enum.map(cuts, & &1.forward), [8 / 27, 1 / 3, 10 / 27, 11 / 27, 4 / 9])

    assert_vectors(Enum.map(Enum.reverse(cuts), & &1.returning), [
      5 / 9,
      16 / 27,
      17 / 27,
      2 / 3,
      19 / 27
    ])

    assert_vectors(purchases.pan_rail_interval, [4 / 9, 2 / 3])

    for {native, reciprocal} <- Enum.zip(cuts, reciprocal_cuts) do
      assert reciprocal.point == CardRelationings.point(native.point, "B")
      assert_in_delta reciprocal.forward + reciprocal.returning, 1, 1.0e-12
    end

    for office <- [:here, :over_across] do
      native = purchases.charts["A"][office]
      reciprocal = purchases.charts["B"][office]
      assert_in_delta native.length, 0.01, 1.0e-12
      assert_in_delta native.length, reciprocal.length, 1.0e-12
      assert reciprocal.from == CardRelationings.point(native.from, "B")
      assert reciprocal.toward == CardRelationings.point(native.toward, "B")
      assert reciprocal.return_from == reciprocal.toward
      assert reciprocal.return_toward == reciprocal.from
      assert reciprocal.return_components == Enum.map(reciprocal.components, &(-&1))
    end

    miss = reading.pretend_miss

    assert {miss.frame, miss.road, miss.pocket, miss.address, miss.revision} ==
             {settings.frame, settings.road, settings.receiver, address, settings.revision}

    assert is_nil(miss.consequential)
    assert miss.interval == [[-0.15, 0.15], [-0.10, 0.10]]
    eye = miss.charts["A"].rays.eye
    light = miss.charts["A"].rays.light
    refute eye.received
    assert eye.aimed_received
    assert light.aimed_received
    refute eye.origin == light.origin
    reciprocal_eye = miss.charts["B"].rays.eye
    assert eye.deviation == reciprocal_eye.deviation
    assert eye.offset.from == a.elected_address.toward
    assert reciprocal_eye.offset.toward == CardRelationings.point(eye.offset.toward, "B")
    assert eye.offset.return_from == eye.offset.toward
    assert eye.offset.return_toward == eye.offset.from
    assert_in_delta eye.offset.length, reciprocal_eye.offset.length, 1.0e-12

    a_courses =
      [a.reliable, a.elected_address, a.pointing, a.collar] ++
        Enum.map(a.table ++ a.settings, & &1.step)

    b_courses =
      [b.reliable, b.elected_address, b.pointing, b.collar] ++
        Enum.map(b.table ++ b.settings, & &1.step)

    for {direct, reciprocal} <- Enum.zip(a_courses, b_courses) do
      assert reciprocal.from == CardRelationings.point(direct.from, "B")
      assert reciprocal.toward == CardRelationings.point(direct.toward, "B")
      assert_in_delta direct.length, reciprocal.length, 1.0e-12

      for course <- [direct, reciprocal] do
        assert course.return_from == course.toward
        assert course.return_toward == course.from
        assert course.return_components == Enum.map(course.components, &(-&1))
        assert course.inverse_residual < 1.0e-12
      end
    end

    assert Grounding.diorama_standing(owner).cards == cards
  end

  test "the terminal HERE reservation requires the filed tangent and enough actual Road" do
    tip = [0, 0, 0]
    preceding = [-0.02, 0, 0]
    tail = %{"from" => preceding, "point" => tip, "direction" => [1.0, 0.0, 0.0]}
    road = %{"path" => [preceding, tip]}

    assert %{from: start, toward: ^tip} = AtRestFitment.road_reservation(road, tail)
    assert_vectors(start, [-0.01, 0.0, 0.0])
    assert is_nil(AtRestFitment.road_reservation(road, %{tail | "direction" => [-1.0, 0.0, 0.0]}))

    short = [-0.005, 0, 0]

    assert is_nil(
             AtRestFitment.road_reservation(%{"path" => [short, tip]}, %{tail | "from" => short})
           )
  end

  defp assert_vectors(actual, expected) do
    for {a, b} <- Enum.zip(actual, expected), do: assert_in_delta(a, b, 1.0e-9)
  end

  test "the one Groundward writer saves both localities, keeps distinct correspondence and refuses material Confirmationing" do
    owner = seat()
    empty = read(owner)
    zeros = get_in(empty, ~w(projectioning reservedZeros))
    assert zeros["head"]["standing"] == "reserved"
    assert zeros["head"]["replacement"] == nil
    assert zeros["tail"]["standing"] == "reserved"
    assert zeros["tail"]["reference"]["actualPinning"] == nil

    assert zeros["head"]["arc"] == %{
             "office" => "Reference Arc",
             "circle" => "XT",
             "fittedLocality" => nil
           }

    assert zeros["tail"]["arc"] == %{
             "office" => "Traversaling Arc",
             "circle" => "right-hand YT",
             "fittedLocality" => nil
           }

    refute zeros["head"]["identity"] == zeros["tail"]["identity"]

    for key <- ~w(head tail), chart <- ~w(A B) do
      source = zeros[key]["directions"]
      assert source["source"]

      assert %{"forward" => forward, "reciprocal" => reciprocal, "inverseResidual" => residual} =
               source["charts"][chart]

      assert forward["from"] == reciprocal["toward"]
      assert forward["toward"] == reciprocal["from"]
      assert is_number(forward["signedBearing"]) and is_number(reciprocal["signedBearing"])
      assert_in_delta abs(forward["signedBearing"] - reciprocal["signedBearing"]), 180, 1.0e-9
      assert residual < 1.0e-9
    end

    assert zeros["head"]["scope"]["identity"] == empty["frame"]["identity"]
    assert zeros["tail"]["scope"] == zeros["head"]["scope"]
    other = get_in(read(seat()), ~w(projectioning reservedZeros))
    refute other["head"]["identity"] == zeros["head"]["identity"]
    refute other["tail"]["identity"] == zeros["tail"]["identity"]
    one = draft(owner, ["garden"], "garden-notes", "First authorized String")
    initial = read(owner)
    assert get_in(initial, ~w(projectioning reservedZeros)) == zeros
    assert initial["frame"]["one"]["constituted"] == nil
    assert initial["frame"]["two"]["constituted"] == nil
    refute initial["frame"]["offsetA"] == [0, 0, 0]
    assert initial["frame"]["one"]["pointA"] == initial["frame"]["one"]["inverseA"]
    assert {:error, _} = Grounding.rooming_fashion(owner, "personal", "poof", nil)

    assert {:error, :cancelled} =
             Repo.transaction(fn ->
               assert {:ok, _} =
                        action(owner, initial, "save", %{
                          "locality" => "one",
                          "digest" => initial["stringRevision"]
                        })

               Repo.rollback(:cancelled)
             end)

    assert read(owner) == initial
    first_patch = %{"locality" => "one", "digest" => initial["stringRevision"]}
    assert {:ok, first} = action(owner, initial, "save", first_patch)
    assert {:ok, %{"replayed" => true}} = action(owner, initial, "save", first_patch)
    assert first["record"]["one"]["authored"]["descriptor"] == one
    assert first["record"]["pending"] == nil
    assert {:ok, ^first} = Grounding.rooming_fashion(owner, "personal", "poof", nil)

    two = draft(owner, ["garden", "plans"], "garden-log", "Second authorized String")
    second_entry = read(owner)

    assert {:ok, second} =
             action(owner, second_entry, "save", %{
               "locality" => "two",
               "digest" => second_entry["stringRevision"]
             })

    assert second["record"]["two"]["authored"]["descriptor"] == two
    assert second["record"]["one"] == first["record"]["one"]

    assert {:ok, %{"framing" => framing}} =
             Grounding.rooming_fashion(owner, "personal", "rooming", nil)

    assert Map.keys(framing) |> Enum.sort() == ["one", "two"]

    assert {:ok, %{"constituted" => native}} =
             Grounding.rooming_fashion(owner, "personal", "pocketing", nil)

    assert native == first["frame"]["anchor"]
    refute native["pocket"] == second["frame"]["two"]["source"]

    assert {:error, _} =
             action(owner, second, "pending", %{
               "locality" => "one",
               "draft" => second["record"]["one"]["id"]
             })

    assert {:ok, pending} =
             action(owner, second, "pending", %{
               "locality" => "two",
               "draft" => second["record"]["two"]["id"]
             })

    request = pending["record"]["pending"]
    assert request["mountedPin"] == nil

    assert {:ok, elected} =
             action(owner, pending, "elect", %{
               "pending" => request["id"],
               "receiver" => request["preparedReceiver"]
             })

    election = elected["record"]["election"]
    head = request["headComputation"]
    tail = election["tailComputation"]
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(owner)

    legacy = %{
      "revision" => pending["revision"],
      "two" => pending["record"]["two"],
      "pending" => Map.delete(request, "headComputation")
    }

    assert {:error, "Re-appoint PENDING UN-BUTTONING at TWO to close its Head comparison first."} =
             RoomingFashion.change(
               pending["frame"],
               legacy,
               cards,
               %{
                 "action" => "elect",
                 "frame" => pending["frame"]["identity"],
                 "expected" => pending["revision"],
                 "pending" => request["id"],
                 "receiver" => request["preparedReceiver"]
               },
               nil
             )

    assert {:ok, %{"pending" => %{"id" => prior_id, "headComputation" => ^head}}} =
             RoomingFashion.change(
               pending["frame"],
               legacy,
               cards,
               %{
                 "action" => "pending",
                 "frame" => pending["frame"]["identity"],
                 "expected" => pending["revision"],
                 "locality" => "two",
                 "draft" => request["draft"]
               },
               nil
             )

    assert prior_id == request["id"]
    assert head["materialConfirmation"] == nil
    assert tail["materialTailReceipt"] == nil
    assert tail["materialTailAngle"] == nil
    assert tail["headComparison"] == head["comparisonReceipt"]
    refute head["comparisonReceipt"] == tail["comparisonReceipt"]
    assert read(owner)["record"]["pending"]["headComputation"] == head
    assert read(owner)["record"]["election"]["tailComputation"] == tail
    assert get_in(read(owner), ~w(projectioning reservedZeros)) == zeros

    command = %{
      "election" => election["id"],
      "receiver" => election["receiver"],
      "pin" => election["pinReference"]
    }

    assert {:error, reason} = action(owner, elected, "confirm", command)
    assert reason =~ "loaded Cushion"

    for forged <- [
          Map.put(command, "receiver", native["pocket"]),
          Map.put(command, "pin", "stale")
        ] do
      assert {:error, reason} = action(owner, elected, "confirm", forged)
      assert reason =~ "stale PINNING"
    end

    assert {:error, reason} =
             operate(owner, "ordinary_release", %{"turn" => "0", "digest" => request["digest"]})

    assert reason =~ "premature"

    assert {:error, :unauthorized} =
             Grounding.rooming_operation(owner, :tf, "personal", nil, command)

    assert {:error, _} = action(seat(), elected, "confirm", command)
    assert read(owner) == elected
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(owner)
    assert TheatreStanding.current_turn(cards) == nil

    draft(owner, ["garden"], "garden-notes", "Second authorized String")
    same_text_other_file = read(owner)
    assert {:error, reason} = action(owner, same_text_other_file, "confirm", command)
    assert reason =~ "changed authored revision"
    assert read(owner)["record"]["two"]["authored"]["descriptor"] == two
  end

  test "a separately credentialed agent only saves authored material within the Human-appointed ROOMING" do
    human = seat()
    agent = seat()
    stranger = seat()
    draft(human, ["garden"], "garden-notes", "Human retained String")

    frame = read(human)["frame"]["identity"]

    [human_name, agent_name, stranger_name] =
      Enum.map([human, agent, stranger], &("test-" <> binary_part(&1, 0, 18)))

    passphrase = "isolated writer passphrase"

    assert {:ok, authorized} =
             CoStewardingProfile.claim(human, human_name, passphrase, preserve_standing: true)

    assert {:ok, agent_entrance} =
             CoStewardingProfile.claim(agent, agent_name, passphrase, preserve_standing: true)

    assert {:ok, stranger_entrance} =
             CoStewardingProfile.claim(stranger, stranger_name, passphrase,
               preserve_standing: true
             )

    assert {:error, :unappointed_rooming} =
             Grounding.appoint_rooming_agent(authorized, "personal", "other-rooming", agent_name)

    assert {:ok, grant} =
             Grounding.appoint_rooming_agent(authorized, "personal", frame, agent_name)

    assert grant["draftOnly"]
    assert {:ok, _} = CoStewardingProfile.relinquish(authorized)

    command = %{"grant" => grant["receipt"], "expected" => 0, "text" => "Agent contribution"}

    assert {:error, :unauthorized} =
             Grounding.rooming_agent_draft(stranger_entrance, human, "personal", frame, command)

    assert {:error, :unappointed_rooming} =
             Grounding.rooming_agent_draft(
               agent_entrance,
               human,
               "personal",
               "other-rooming",
               command
             )

    assert {:ok, saved} =
             Grounding.rooming_agent_draft(agent_entrance, human, "personal", frame, command)

    assert {:ok, ^saved} =
             Grounding.rooming_agent_draft(agent_entrance, human, "personal", frame, command)

    assert saved["author"] == agent
    assert saved["custodian"] == human
    assert saved["rooming"] == frame
    assert saved["revision"] == 1

    assert {:error, :stale_agent_draft} =
             Grounding.rooming_agent_draft(
               agent_entrance,
               human,
               "personal",
               frame,
               Map.put(command, "text", "Stale revision replacement")
             )

    assert {:error, _} =
             Grounding.rooming_operation(agent_entrance, :ft, "personal", nil, %{
               "action" => "confirm",
               "frame" => frame
             })

    assert {:ok, returned} =
             CoStewardingProfile.authenticate(human_name, passphrase, preserve_standing: true)

    assert {:ok, standing} = Grounding.read(returned)
    assert standing["cardMotor"]["furnishing_surface"]["text"] == "Human retained String"
    assert TheatreStanding.current_turn(standing["cardMotor"]) == nil
    assert [shown] = read(returned)["record"]["agentDrafts"]
    assert shown["text"] == "Agent contribution"
    assert shown["custodian"] == human
    refute Map.has_key?(shown, "grant")

    assert {:ok, next_grant} =
             Grounding.appoint_rooming_agent(returned, "personal", frame, agent_name)

    refute next_grant["receipt"] == grant["receipt"]

    assert {:error, :unauthorized} =
             Grounding.rooming_agent_draft(
               agent_entrance,
               human,
               "personal",
               frame,
               Map.put(command, "expected", 1)
             )
  end

  defp seat do
    door = InauguralComingAboard.prepared()
    owner = elect_opening(door)
    [source | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, source["key"], [0, 0], ResponsiveApproach.initial())

    assert {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => prospect})
    owner
  end

  defp elect_opening(door) do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    assert {:ok, _} = operate(owner, "inaugural_seat", %{})
    assert {:ok, _} = operate(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = operate(owner, "inaugural_rooming", %{"door" => door})
    owner
  end

  defp draft(owner, path, id, text) do
    assert {:ok, _, exact} = Grounding.ordinary_resources(owner, "personal", path, id, 0)

    assert {:ok, _} =
             operate(owner, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => exact}
             })

    exact
  end

  defp read(owner) do
    assert {:ok, reading} = Grounding.rooming_fashion(owner, "personal", "read", nil)
    reading
  end

  defp action(owner, current, action, params) do
    guard = %{
      "action" => action,
      "frame" => current["frame"]["identity"],
      "expected" => current["revision"]
    }

    Grounding.rooming_operation(owner, :ft, "personal", nil, Map.merge(guard, params))
  end

  defp operate(owner, operation, data),
    do: Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
end
