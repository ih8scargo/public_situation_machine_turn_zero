defmodule PublicSituationMachineTurnZero.Architecture.AtRestStagePlateTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestScene,
    AtRestStagePlate,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    HelicalNext
  }

  setup_all do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = CardMotor.initial()

    context =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "test",
        %{turn: 0},
        cards
      )

    groundward = %{folder: nil, file: nil, acquired_file: nil}

    tuples =
      Map.new(["A", "B"], fn chart ->
        {chart,
         AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship}
      end)

    %{
      "A" => tuples["A"].stage_plate,
      "B" => tuples["B"].stage_plate,
      akimbo_a: tuples["A"].akimbo,
      akimbo_b: tuples["B"].akimbo
    }
  end

  test "carries unequal ROOMING bearings and only the existing native Stage prospects", %{
    "A" => a,
    "B" => b
  } do
    assert length(a.stage.doors) == 8
    assert Enum.uniq(Enum.map(a.stage.doors, & &1.sector.span)) |> length() == 8
    assert_in_delta Enum.sum(Enum.map(a.stage.doors, & &1.sector.span)), 360, 1.0e-9
    assert length(hd(a.stage.doors).prospects) == 2
    assert Enum.all?(tl(a.stage.doors), &(&1.prospects == []))

    for {first, reciprocal} <- Enum.zip(a.stage.doors, b.stage.doors) do
      assert first.id == reciprocal.id
      assert first.sector == reciprocal.sector

      assert CardRelationings.point(Enum.at(first.from_here, 2), "B") ==
               Enum.at(reciprocal.from_here, 2)
    end

    assert a.computers.real_real.point == nil
    assert a.computers.real_pretend.point.signed != a.computers.pretend_pretend.point.signed
  end

  test "retains distinct Bearing, aperture, guide and reciprocal Bar dispositions", %{
    "A" => a,
    "B" => b
  } do
    assert a.guide.unsigned_normal_angle == 90
    assert a.guide.historical_comparison_angle > 90
    refute a.opening.eye.finite.inside
    assert a.guide.whole_guide_to_material == nil
    assert a.guide.toe_roll > 1.2
    assert a.guide.existing_doll_miss.margin < -3
    assert length(a.courses.vertical.path) == length(a.courses.lateral.path)
    assert a.courses.vertical.length > a.courses.lateral.length
    assert_in_delta a.courses.vertical.length, b.courses.vertical.length, 1.0e-9
    assert a.reciprocal.ordered == [4, 3, 3, 4]
    assert a.reciprocal.directions_dot > 0.999
    assert a.reciprocal.opposed_dot < -0.999
    assert a.reciprocal.filed_for != a.reciprocal.filed_four
    assert a.reciprocal.actual_binding == nil
  end

  test "recovers two independent origins, eight offers and one detached finite cut", %{
    "A" => %{pretending: a},
    "B" => %{pretending: b}
  } do
    assert a.centers.seat_ground == [3, 0, -3]
    assert a.centers.monitor == [3, 2.4, -1.0]
    assert a.centers.monitor_ground == [3, 0, -1.0]
    assert a.centers.separation == 2
    assert a.centers.ring_radius == 1.5
    assert Enum.map(a.centers.ring, & &1.address) == Enum.to_list(1..8)
    assert Enum.at(a.purchases, 5).nearest_ring == 2
    assert Enum.at(a.purchases, 6).nearest_ring == 2
    assert Enum.all?(a.purchases, &(abs(&1.ground_distance - 4.6) < 1.0e-10))
    assert Enum.all?(tl(a.purchases), &is_nil(&1.finite_extrapolation))
    cut = hd(a.purchases).finite_extrapolation
    assert_in_delta cut.parameter, 1.941067286, 1.0e-8
    assert_in_delta cut.from_down_degrees, 44.460822822, 1.0e-8
    assert_in_delta cut.turn_to_upward_post, 135.539177178, 1.0e-8
    assert CardRelationings.point(cut.entry, "B") == hd(b.purchases).finite_extrapolation.entry
    assert_in_delta a.station_24["margin"], -0.15, 1.0e-12
    refute a.station_24["occupiedPassageAvailable"]
    assert a.bar.forward == [24, 25, 26, 27]
    assert a.bar.return == [27, 26, 25, 24]
    assert a.bar.within_six
    assert a.bar.mounted == nil
    assert a.bar.occurrence_binding == nil
    assert_in_delta a.bar.sampled_length, 0.764533695, 1.0e-9
    assert_in_delta a.bar.circular_length, 0.765763209, 1.0e-9
    assert Enum.map(a.bar.points, &CardRelationings.point(&1, "B")) == b.bar.points
    assert_in_delta a.two_halves.developed, 1.0, 1.0e-10
    assert_in_delta a.two_halves.chord, :math.sqrt(0.5), 1.0e-10
    assert_in_delta a.remainders.seat_back.length, 0.066900188, 1.0e-9
    assert_in_delta a.remainders.table_plane_parameter, -12.9, 1.0e-9
    assert_in_delta a.remainders.seventh_departure, -9.735610317, 1.0e-9
    assert a.gauge.road_binding == nil
    assert a.detents == %{first: nil, second: nil, paired: nil, tone: nil}
  end

  test "keeps the native Monitor face, fixed center and bodily Eye distinct" do
    monitor = AtRestStagePlate.first_touch_monitor()
    assert monitor.eye == [3, 1.63, -3]
    assert monitor.center == [3, 2.4, -1.0]
    assert monitor.faces["A"].origin == [3, 2.4, -1.01]
    assert_in_delta Enum.at(monitor.centerward, 1), 0.77, 1.0e-12
    assert CardRelationings.point(monitor.faces["A"].origin, "B") == monitor.faces["B"].origin
  end

  test "places eight signed radial Regardings at the fixed W without moving Groundward Posts", %{
    "A" => %{pretending: a, turn_references: []},
    "B" => %{pretending: b, turn_references: []}
  } do
    am = a.monitor_reference
    bm = b.monitor_reference
    assert am.center == a.centers.monitor
    assert am.eye == [3, 1.63, -3]
    assert_in_delta am.degrees, 21.056705591, 1.0e-7
    assert length(Enum.uniq_by(am.regardings, & &1.outward)) == 8
    assert length(Enum.uniq_by(am.regardings, & &1.screen.point)) == 8

    for {ar, br} <- Enum.zip(am.regardings, bm.regardings) do
      assert ar.screen.inside
      assert ar.screen.uv == br.screen.uv
      assert Enum.at(ar.screen.point, 2) == -1.01

      for {left, right} <-
            Enum.zip(CardRelationings.point(ar.screen.point, "B"), br.screen.point),
          do: assert_in_delta(left, right, 1.0e-10)
    end

    for {ar, br} <- Enum.zip(am.regardings, bm.regardings),
        {ac, bc} <- Enum.zip(ar.extents, br.extents) do
      assert ac.length == bc.length

      for {left, right} <- Enum.zip(CardRelationings.point(ac.out, "B"), bc.out),
          do: assert_in_delta(left, right, 1.0e-10)

      for {left, right} <- Enum.zip(CardRelationings.point(ac.toward, "B"), bc.toward),
          do: assert_in_delta(left, right, 1.0e-10)

      for {near, {center, far}} <- Enum.zip(ac.toward, Enum.zip(am.center, ac.out)),
          do: assert_in_delta((far + near) / 2, center, 1.0e-10)
    end

    assert a.detent_reference.furnishing == Enum.reverse(a.detent_reference.traversaling)
    assert a.detent_reference.stations == [0, 1, 4, 5]
    assert [8.0, y, z] = a.five.center
    assert_in_delta y, 4.414213562, 1.0e-9
    assert_in_delta z, -0.585786438, 1.0e-9
    assert length(a.five.courses) == 8
    assert length(Enum.uniq_by(a.five.courses, & &1.plan.bearing)) == 8
    assert Enum.map(a.five.courses, & &1.pin) == Enum.map(a.purchases, & &1.nearest_ring)

    for {ac, bc} <- Enum.zip(a.five.courses, b.five.courses) do
      assert ac.mounted == nil
      assert ac.inverse == Enum.reverse(ac.forward)
      assert ac.groundward.elevation < 0
      assert_in_delta ac.groundward.elevation, -ac.upper.elevation, 1.0e-10
      assert_in_delta ac.plan.bearing, bc.plan.bearing, 1.0e-10

      for {ap, bp} <- Enum.zip(ac.forward, bc.forward),
          {left, right} <- Enum.zip(CardRelationings.point(ap, "B"), bp),
          do: assert_in_delta(left, right, 1.0e-10)
    end
  end

  test "keeps the standing COB Mark through withheld or opposed independent Human Bar readbacks" do
    read = fn station ->
      pose = %{"bar_scan" => station}

      CardMotor.initial()
      |> Map.put("native", %{"A" => pose})
      |> AtRestStagePlate.marks("A")
    end

    zero = read.(0)
    toward = read.(2)
    reverse = read.(-2)
    assert zero.cob == toward.cob
    assert toward.cob == reverse.cob
    refute zero.cob.pointer_elected
    assert zero.acquired == nil
    assert toward.acquired == nil
    assert zero.bar.measure["ratio"] == 1
    refute zero.bar.measure["eligible"]
    assert toward.bar.station == -reverse.bar.station
    assert toward.bar.grip != reverse.bar.grip
    refute toward.bar.path == reverse.bar.path
    assert_in_delta toward.bar.measure["entered"], reverse.bar.measure["entered"], 1.0e-10
    assert_in_delta toward.bar.measure["entered"], toward.bar.measure["inverse_entered"], 1.0e-10
  end

  test "keeps U13, Hip and COB readings fixed through two independent single-edge trials", %{
    akimbo_a: a,
    akimbo_b: b
  } do
    assert a.seam.w == [3.0, 2.4, -1.0]
    assert a.seam.working_waistband != a.seam.w_seam
    assert a.seam.hip_offices.points.xt == hd(a.body.points)
    assert a.seam.hip_offices.points.yt == List.last(a.body.points)
    assert a.seam.hip_offices.coupled_bar_purchase == nil
    assert a.seam.bar_course.push.station == 1
    assert a.seam.bar_course.pull.station == -1
    assert a.seam.bar_course.push.lock == "from"
    assert a.seam.bar_course.pull.lock == "toward"
    assert a.seam.bar_course.exchanged_end_residual > 0
    assert a.seam.bar_course.push.residual < 1.0e-10
    assert a.seam.bar_course.pull.residual < 1.0e-10
    assert a.seam.registry.normalized_center == 0.50
    assert a.seam.registry.outgoing_boundary == 0.52
    assert a.seam.registry.mounted_stitch == nil
    assert a.seam.registry.civic_comparison.separation > 0
    assert length(a.seam.registry.civic_comparison.toes) == 4
    assert length(a.seam.squares) == 4
    assert length(a.seam.diagonals) == 2
    assert Enum.map(a.seam.netting.sections, & &1.angle) == [0, 12, 24, 36]
    assert a.seam.netting.fitted_clearance == nil
    assert a.seam.netting.civic_control.first_ground.segment == 6
    assert a.seam.netting.inverse_tip == Enum.reverse(a.seam.netting.directed_tip)
    assert Enum.at(a.seam.marks.cob.tip, 1) > 0

    for side <- [:left, :right] do
      trial = a.elections[side]
      assert hd(trial.sweep).stations == [0.0, 0] or hd(trial.sweep).stations == [0, 0.0]
      assert hd(trial.sweep).corners == trial.restored
      assert List.last(trial.sweep).corners == trial.corners
      assert Enum.at(trial.sweep, 1).finite_cut == nil
      assert trial.inverse_residual < 1.0e-10

      for {point, inverse} <- Enum.zip(trial.corners, b.elections[side].corners),
          {left, right} <- Enum.zip(CardRelationings.point(point, "B"), inverse),
          do: assert_in_delta(left, right, 1.0e-10)
    end

    assert a.elections.left.stations == [1, 0]
    assert a.elections.right.stations == [0, 1]
    assert Enum.take(a.elections.left.corners, 3) != Enum.take(a.elections.right.corners, 3)
  end
end
