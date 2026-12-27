defmodule PublicSituationMachineTurnZero.Architecture.AtRestCobRecognitionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCobRecognition,
    AtRestGoldRing,
    AtRestNativeIII,
    AtRestNettingSweep,
    CardRelationings,
    CardMotor,
    InauguralComingAboard
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @door "ROOMING/01"

  defp standing do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    cards
  end

  test "a recognized owner's finite Door CENTER has separate preview, Bar LOCK and exact return" do
    cards = standing()
    local = AtRestNativeIII.initial()
    preview = %{"action" => "bar-preview", "door" => @door, "chart" => "B", "address" => [0, 0]}

    refute AtRestNativeIII.read(cards, local).bar_available
    assert AtRestNativeIII.read(cards, local, "owner", @door).bar_available

    assert {:error, _} =
             AtRestNativeIII.operate("owner", cards, local, preview, "ROOMING/02")

    assert {:error, _} =
             AtRestNativeIII.operate(
               "owner",
               cards,
               local,
               %{preview | "address" => [8, 0]},
               @door
             )

    assert {:ok, prepared} = AtRestNativeIII.operate("owner", cards, local, preview, @door)
    draft = AtRestNativeIII.read(cards, prepared, "owner", @door)
    assert draft.bar.phase == :preview
    assert draft.bar.point == CardRelationings.point(draft.bar.native_return, "B")
    assert draft.bar.native_inverse == draft.bar.native_return
    assert draft.token == nil and draft.receipt == nil
    assert AtRestNativeIII.read(cards, prepared, "another", @door).bar == nil

    lock = %{"action" => "bar-lock", "ticket" => draft.bar.ticket}
    assert {:error, _} = AtRestNativeIII.operate("another", cards, prepared, lock, @door)

    assert {:error, _} =
             AtRestNativeIII.operate("owner", %{cards | "sequence" => 1}, prepared, lock, @door)

    assert {:ok, locked} = AtRestNativeIII.operate("owner", cards, prepared, lock, @door)
    assert {:error, _} = AtRestNativeIII.operate("owner", cards, locked, lock, @door)
    assert {:error, _} = AtRestNativeIII.operate("owner", cards, locked, preview, @door)

    assert %{bar: %{phase: :locked, turn: 0, restep_inheritance: nil}, token: nil} =
             AtRestNativeIII.read(cards, locked, "owner", @door)

    assert {:ok, returned} =
             AtRestNativeIII.operate(
               "owner",
               cards,
               locked,
               %{lock | "action" => "bar-return"},
               @door
             )

    assert %{bar: %{phase: :returned, exact_return: point}, token: nil} =
             AtRestNativeIII.read(cards, returned, "owner", @door)

    assert point == draft.bar.point
  end

  test "the same off-center point is recovered through a pinch, independent Cross and reciprocal Regard" do
    cards = standing()

    act = fn state, name, extra ->
      AtRestNativeIII.operate("owner", cards, state, Map.put(extra, "action", name), @door)
    end

    read = &AtRestNativeIII.read(cards, &1, "owner", @door)
    proposal = %{"door" => @door, "chart" => "A", "address" => [0.4, 0]}

    assert {:ok, trial} = act.(AtRestNativeIII.initial(), "bar-preview", proposal)
    %{bar: original, token: nil} = read.(trial)
    w = original.wobbling
    assert w.five.reference != w.five.point
    assert w.five.point == original.point
    assert w.netting.pocketing.cut.finite
    assert w.netting.eye_courses.forward.opaque_stop == :monitor_near
    assert w.netting.eye_courses.reverse.opaque_stop == :monitor_far
    assert :monitor_near in w.netting.lateral_miss.misses
    assert Enum.map(w.halves.offices, & &1.extent) == [0.5, 0.5]
    assert w.halves.extent == 1
    assert length(w.seventh.bridge.points) == 5
    assert length(w.seventh.bridge.segments) == 4

    for {foot, expected} <-
          Enum.zip(w.seventh.groundward_feet, [-2.839687817, -2.730990833, -2.590352108]) do
      assert_in_delta foot.height, 0.58, 1.0e-9
      assert_in_delta foot.rim_margin, expected, 1.0e-9
      assert foot.support == nil
    end

    for {foot, expected} <-
          Enum.zip(w.seventh.groundward_feet, [2.775020865, 2.701043392, 2.580910496]) do
      assert_in_delta foot.left_edge_margin, -expected, 1.0e-9
    end

    assert %{bell: nil, lanterning: nil} = w.seventh.re_standing
    assert_in_delta w.seventh.bridge_landing.rim_margin, -2.420070824, 1.0e-9
    assert_in_delta w.netting.offset_from_one.extent, :math.sqrt(2), 1.0e-9
    assert w.netting.offset_from_one.segment_hits == []
    assert Enum.any?(w.netting.offset_from_one.extension.hits, &(&1.face == :near))
    assert :near in w.netting.level_eye.misses
    assert length(w.seventh.helix.stations) == 17
    assert w.seventh.helix.interval_count == 16

    ticket = %{"ticket" => original.ticket}

    assert {:ok, pinched} = act.(trial, "bar-fold", Map.put(ticket, "sense", 1))
    changed = read.(pinched)
    assert changed.bar.point == original.point
    assert changed.bar.wobbling.square.particular != w.square.particular
    assert changed.bar.wobbling.netting.projectioning != w.netting.projectioning
    assert changed.bar.wobbling.netting.stationary_aim == w.netting.stationary_aim
    assert_in_delta changed.bar.wobbling.square.pinch.span.extent, 0.02, 1.0e-9
    assert changed.token == nil
    assert changed.bar.wobbling.square.diagonal_a == w.square.diagonal_a

    assert {:ok, locked} = act.(pinched, "bar-lock", ticket)
    assert {:ok, crossed} = act.(locked, "bar-cross", ticket)
    assert {:ok, lifted} = act.(crossed, "bar-fold", Map.put(ticket, "sense", 0))
    assert read.(lifted).bar.wobbling.square == w.square
    assert {:ok, back} = act.(lifted, "bar-return", ticket)
    returned = read.(back)
    assert returned.bar.wobbling.exact_return == w.exact_return
    assert returned.bar_cross.point == original.point
    assert returned.bar_cross.datum == original.datum.reference
    assert returned.token == read.(crossed).token
    assert returned.receipt == nil

    assert {:ok, regarded} = act.(back, "bar-regard", ticket)
    same = read.(regarded)
    assert same.bar.point == original.point
    assert same.bar.phase == :regarded
    assert {:error, _} = act.(regarded, "bar-lock", ticket)
    now = %{"ticket" => same.bar.ticket}

    assert {:ok, reciprocal} = act.(regarded, "bar-chart", Map.put(now, "chart", "B"))
    b = read.(reciprocal)
    assert b.bar.native_inverse == original.native_inverse
    assert b.bar.datum.reference == original.datum.reference
    assert b.bar_cross.point == b.bar.point
    assert b.bar_cross.held == %{chart: "A", point: original.point}
    assert b.bar_cross.chart == "B"
    assert b.bar_cross.center == b.bar.origin
    assert b.bar_cross.native_point == original.native_point

    assert %{bar: nil, bar_cross: nil, token: nil} =
             AtRestNativeIII.read(cards, reciprocal, "someone-else", @door)

    assert {:error, _} =
             AtRestNativeIII.operate(
               "someone-else",
               cards,
               reciprocal,
               %{"action" => "unlock"},
               @door
             )

    assert {:ok, different} =
             act.(reciprocal, "bar-preview", %{proposal | "address" => [0.25, -0.125]})

    during = read.(different)
    assert during.bar.point != during.bar_cross.point
    assert during.bar_cross.point == original.point
    assert during.bar_cross.held == b.bar_cross.held
    assert during.token == b.token

    assert {:error, _} =
             act.(different, "bar-preview", %{proposal | "address" => [10, 0]})

    assert {:error, _} =
             act.(different, "bar-preview", %{"chart" => "B", "cross_token" => "stale"})

    assert {:error, _} = act.(different, "unlock", %{"cross_token" => "stale"})

    assert {:ok, resumed} =
             act.(different, "bar-preview", %{"chart" => "B", "cross_token" => during.token})

    assert read.(resumed).bar.point == b.bar_cross.point
    assert read.(resumed).token == during.token

    assert {:ok, away} = act.(reciprocal, "unlock", %{})
    assert %{bar: %{phase: :regarded}, bar_cross: nil, token: nil, receipt: nil} = read.(away)

    assert {:ok, oblique} = act.(away, "bar-preview", %{proposal | "address" => [0.125, -0.1]})
    oblique_bar = read.(oblique).bar
    assert oblique_bar.wobbling.five.point == oblique_bar.point
    assert oblique_bar.datum.line != original.datum.line
    assert oblique_bar.wobbling.netting.pocketing.cut.finite
    assert {:ok, _} = act.(oblique, "bar-fold", %{"ticket" => oblique_bar.ticket, "sense" => 1})
  end

  test "Find and PRETEND RE-CLASP read the retained ring without changing either election" do
    cards = standing()
    act = fn local, fields -> AtRestNativeIII.operate("owner", cards, local, fields, @door) end
    read = &AtRestNativeIII.read(cards, &1, "owner", @door)

    assert {:ok, preview} =
             act.(AtRestNativeIII.initial(), %{
               "action" => "bar-preview",
               "door" => @door,
               "chart" => "B",
               "address" => [0.125, -0.1]
             })

    ticket = read.(preview).bar.ticket
    assert {:ok, bar} = act.(preview, %{"action" => "bar-lock", "ticket" => ticket})
    assert {:ok, held} = act.(bar, %{"action" => "bar-cross", "ticket" => ticket})
    assert {:ok, back} = act.(held, %{"action" => "bar-return", "ticket" => ticket})

    assert {:ok, alternate} =
             act.(back, %{
               "action" => "bar-preview",
               "door" => @door,
               "chart" => "A",
               "address" => [0.25, -0.125]
             })

    %{bar: current, bar_cross: cross, token: cross_token, receipt: nil} = read.(alternate)
    assert cross.locality.five.point == cross.point
    assert cross.locality.five.point != current.point
    assert cross.locality.five.residual < 1.0e-9
    assert cross.locality.prepared_ray.incidence.inside
    assert length(cross.locality.face.corners) == 4
    refute Map.has_key?(cross.locality.ten, :point)
    assert cross.locality.material_receipt == nil
    assert length(current.wobbling.body_from_one.landmarks) == 29
    assert current.wobbling.seventh.helix.placed_sample_count == 145
    assert Enum.map(current.wobbling.scissoring.samples, & &1.degrees) == [11.25, 22.5, 33.75]

    stations = current.wobbling.five_stations
    assert stations.maximum == 26
    assert Enum.map(stations.rows, & &1.station) == Enum.to_list(24..28)
    assert stations.return_order == Enum.to_list(28..24//-1)
    assert length(stations.intervals) == 4

    assert Enum.map(stations.rows, &Float.round(&1.signed_up, 4)) == [
             0.0,
             0.0375,
             0.05,
             0.0375,
             0.0
           ]

    assert Enum.all?(stations.rows, fn row ->
             norm(sub(row.from_left.inverse, row.reference)) < 1.0e-9 and
               norm(sub(row.from_right.inverse, row.reference)) < 1.0e-9
           end)

    assert stations.four == current.datum.four
    assert is_nil(stations.mounted_strokes)
    assert Enum.map(stations.hip_pitches, & &1.pitch) == [0, 45, -45]
    gauge = current.wobbling.seventh.gauge
    assert Enum.map(gauge.comparisons, & &1.address) == [3, 6, 9]
    assert Enum.all?(gauge.comparisons, &(abs(&1.radial_gap - 0.2) < 1.0e-9))
    assert Enum.all?(gauge.comparisons, &(&1.bearing_residual < 1.0e-9))
    assert gauge.sample_42.bearing_residual < 1.0e-9
    sector = gauge.sector
    assert sector.chord_count == 144
    assert Enum.map(sector.rows, & &1.sample) == [48, 45, 42, 39, 36]
    assert Enum.map(sector.rows, & &1.letter) == ~w(C I I L L)

    assert Enum.map(sector.rows, &Float.round(&1.relative_up, 5)) == [
             0.0,
             0.03125,
             0.0625,
             0.09375,
             0.125
           ]

    assert Enum.all?(sector.rows, &(abs(&1.radial_gap - 0.2) < 1.0e-9))
    assert sector.address_26.occurrence == "inscription-letter-8"
    assert_in_delta sector.address_26.fraction, 7 / 24, 1.0e-12
    [lower, upper] = sector.address_26.resolutions[8].bracket
    assert_in_delta lower, 0.29, 1.0e-12
    assert_in_delta upper, 0.295, 1.0e-12
    assert sector.address_26.resolutions[8].snapped_offset > 0
    assert sector.address_26.resolutions[8].interpolated_offset > 0
    assert sector.address_26.resolutions[8].faces > sector.address_26.resolutions[4].faces

    assert Enum.map(sector.seams, & &1.descending_into) ==
             ~w(inscription-letter-8 inscription-letter-7)

    assert gauge.u13.dense_sample == 72
    assert length(gauge.tines) == 2
    assert abs(cross.locality.line_comparison.bisector - 23.253718) < 1.0e-6
    assert norm(sub(cross.locality.conditional_six.inverse, cross.point)) < 1.0e-9
    assert Enum.map(cross.locality.groundward_sources.frames, & &1.id) == ~w(here monitor staging)
    assert Enum.all?(cross.locality.groundward_sources.frames, &(length(&1.corners) == 4))
    tips = cross.locality.structural_comparison
    assert tips.legs == [0.01, 0.01]
    assert tips.developed == 0.02
    assert norm(sub(tips.delta, [0, -0.00207106781186548, 0.005])) < 1.0e-9
    assert norm(sub(tips.inverse, [0, 0.00207106781186548, -0.005])) < 1.0e-9
    assert abs(tips.below_positive_z - 22.5) < 1.0e-9
    assert abs(tips.separation - 0.005411961001) < 1.0e-9
    assert tips.monitor.x_span == [1.8, 4.2]
    assert Enum.all?(tips.perpendicular_drops, &(!&1.inside and &1.inverse == &1.source))

    fold_ticket = %{"action" => "bar-fold", "ticket" => current.ticket}
    assert {:ok, up} = act.(alternate, Map.put(fold_ticket, "sense", 1))
    assert {:ok, down} = act.(up, Map.put(fold_ticket, "sense", -1))
    assert {:ok, flat} = act.(down, Map.put(fold_ticket, "sense", 0))
    %{bar: up_bar, bar_cross: up_cross, token: ^cross_token} = read.(up)
    %{bar_cross: down_cross, token: ^cross_token} = read.(down)
    %{bar_cross: flat_cross, token: ^cross_token} = read.(flat)
    assert up_cross.held == cross.held and down_cross.held == cross.held
    assert up_cross.locality.fold.image != up_bar.wobbling.square.particular
    assert up_cross.locality.fold.image != down_cross.locality.fold.image
    assert flat_cross.locality.fold == cross.locality.fold
    assert norm(sub(up_cross.locality.fold.inverse, cross.locality.fold.inverse)) < 1.0e-9
    assert is_nil(up_bar.wobbling.square.normals.elected)

    assert {:ok, reciprocal} =
             act.(alternate, %{
               "action" => "bar-chart",
               "ticket" => current.ticket,
               "chart" => "B"
             })

    %{bar: %{wobbling: %{five_stations: signed}}, bar_cross: reciprocal_cross} = read.(reciprocal)
    assert signed.chart == "B"
    assert {signed.maximum, signed.return_order} == {stations.maximum, stations.return_order}
    assert reciprocal_cross.held == cross.held

    for {a, b} <- Enum.zip(stations.rows, signed.rows) do
      assert norm(sub(a.reference, b.native_inverse)) < 1.0e-9
      assert norm(sub(b.delta, [0, 0, -a.signed_up])) < 1.0e-9
    end

    for action <- ~w(bar-find-cross bar-reclasp) do
      assert {:ok, ^alternate} = act.(alternate, %{"action" => action, "ticket" => cross_token})
      assert {:error, _} = act.(alternate, %{"action" => action, "ticket" => "stale"})
    end
  end

  test "synthetic ring incidence distinguishes size, projection, occlusion and solid overlap" do
    trials = Map.new(AtRestGoldRing.synthetic(), &{&1.id, &1})
    near = trials["same-size-near"]
    far = trials["same-size-far"]
    unequal = trials["unequal-same-image"]

    assert near.ring_diameter == far.ring_diameter
    assert hd(near.projected) > hd(far.projected)
    assert near.ring_diameter != unequal.ring_diameter
    assert_in_delta hd(near.projected), hd(unequal.projected), 1.0e-9
    assert_in_delta near.inverse_residual, 0, 1.0e-9
    assert [horizontal, vertical] = trials["tilted"].projected
    assert horizontal < vertical
    assert trials["oblique"].ring_center == trials["changed-eye"].ring_center
    refute trials["oblique"].point == trials["changed-eye"].point
    assert trials["outside"].miss.edge < 0

    for {id, expected} <- %{
          "parallel" => :parallel,
          "backward" => :backward,
          "interpenetration" => :interpenetration,
          "covered-corner" => :covered_corner
        } do
      assert %{result: ^expected, point: nil} = trials[id]
    end
  end

  test "signed .02 courses and the prepared E kink stay distinct from strict last-point passage" do
    a = AtRestCobRecognition.through_alongs("A")
    b = AtRestCobRecognition.through_alongs("B")
    assert Enum.map(a.courses, & &1.id) == ~w(XT-first XT-second YT-first YT-second)

    for {left, right} <- Enum.zip(a.courses, b.courses) do
      assert CardRelationings.point(left.from, "B") == right.from
      assert CardRelationings.point(left.to, "B") == right.to
    end

    course = a.return_course
    assert [x, y, 0] = course.e
    assert_in_delta x, 2.765366865, 1.0e-9
    assert_in_delta y, 1.234633135, 1.0e-9
    assert_in_delta course.halfway |> List.last(), 0.002071068, 1.0e-9
    assert_in_delta course.developed_to_e, 0.585786438, 1.0e-9
    assert_in_delta course.lifted_chord_to_e, 0.585801082, 1.0e-9
    assert_in_delta a.upright_axle.extent, 0.10, 1.0e-9
    assert Enum.map(course.signed, &CardRelationings.point(&1, "B")) == b.return_course.signed
    assert course.signed_inverse == Enum.reverse(course.signed)
    assert course.incoming_tangent != course.outgoing_tangent
    assert course.inverse == [course.to, course.e, course.from]
    assert course.detent == nil and course.predecessor_pin == nil and course.succeeding_xt == nil
    sweep = %{finite: true, travel: 1, scores: [-0.5], last_contact: 0.5}
    refute AtRestNettingSweep.sample(sweep, 0.4, 0.5).meeting
    refute AtRestNettingSweep.sample(sweep, 0.51, 0.52).meeting
    refute AtRestNettingSweep.sample(sweep, 0.6, 0.4).meeting
    assert AtRestNettingSweep.sample(sweep, 0.5, 0.6).meeting
  end
end
