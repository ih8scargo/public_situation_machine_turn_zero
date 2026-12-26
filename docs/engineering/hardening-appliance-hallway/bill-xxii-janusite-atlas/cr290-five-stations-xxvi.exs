defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290FiveStationsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestBendingableOne,
    AtRestCenteredCourse,
    AtRestCenterRegarding,
    AtRestNativeIII,
    AtRestReadiness,
    AtRestStationRegistration,
    Bearingings,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    ConstitutionalAlignment,
    HelicalNext,
    InauguralComingAboard,
    ProjectioningLaw,
    ProjectioningManifold,
    ReceivedHailing,
    ReSeatingThroughSix,
    RetainedFifth
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @door "ROOMING/01"
  @epsilon 1.0e-9
  @departures [0, 0.0375, 0.05, 0.0375, 0]

  test "all five signed addresses return to S and the same two named hips" do
    for chart <- ~w(A B) do
      register = AtRestStationRegistration.ring(chart)
      frame = AtRestReadiness.framing(chart)
      hips = AtRestBendingableOne.references(chart).hips
      %{points: [left, right], sacral: s, hip_order: [:xt, :yt]} = hips
      body = [left, s, right]
      up = ClaspedSections.vector([0, 1, 0], chart)
      assert frame.source == "cb:EIGHT-region-7" and frame.boundary == 28
      assert Enum.map(frame.points, & &1.address) == Enum.to_list(24..28)
      assert frame.return_order == Enum.to_list(28..24//-1)
      assert length(frame.segments) == 4 and frame.up_rise == 0
      assert register.physical_join == nil

      offsets =
        for {row, rise} <- Enum.zip(frame.points, @departures) do
          assert %{id: id, point: native_point} =
                   Enum.find(register.stations, &(&1.address == ["cb:yt-pipe", row.address]))

          assert id == "cb:yt-pipe/station/#{row.address}"
          close(native_point, row.point)
          close(CardRelationings.native_point(row.point, chart), row.native)
          from_s = V.sub(row.point, s)

          for hip <- [left, right] do
            offset = V.sub(from_s, V.sub(hip, s))
            close(offset, V.sub(row.point, hip))
            close(V.add(hip, offset), row.point)
          end

          trial = V.add(row.point, V.scale(up, rise))
          close(V.sub(trial, V.scale(up, rise)), row.point)
          {row.address, V.dot(V.sub(trial, row.point), up)}
        end

      for order <- [offsets, Enum.reverse(offsets)] do
        assert {26, peak} = Enum.max_by(order, fn {_, value} -> abs(value) end)
        assert_in_delta peak, 0.050, @epsilon
      end

      l = AtRestCenteredCourse.hip_trial(%{points: body}, -45, %{}, chart)
      n = AtRestCenteredCourse.hip_trial(%{points: body}, 0, %{}, chart)
      r = AtRestCenteredCourse.hip_trial(%{points: body}, 45, %{}, chart)
      assert_in_delta l.relative_height, 0.042975731389, @epsilon
      assert_in_delta r.relative_height, -0.042975731389, @epsilon
      assert_in_delta n.relative_height, 0, @epsilon

      for trial <- [l, n, r] do
        close(trial.sacral, s)
        assert trial.physical_turn == nil
        Enum.zip_with(trial.returned, body, &close/2)
      end

      flipped = AtRestCenteredCourse.hip_trial(%{points: [right, s, left]}, 45, %{}, chart)
      assert_in_delta flipped.relative_height, -r.relative_height, @epsilon
    end
  end

  test "Find leaves a different Bar intact and the sealed held Fold still lacks its own image" do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    act = &AtRestNativeIII.operate("owner", cards, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(cards, &1, "owner", @door)

    for {first, second} <- [{"A", "B"}, {"B", "A"}] do
      proposal = %{"door" => @door, "chart" => first, "address" => [0.125, -0.10]}
      assert {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", proposal)
      original = read.(preview)
      ticket = %{"ticket" => original.bar.ticket}
      assert {:ok, bar} = act.(preview, "bar-lock", ticket)
      assert {:ok, cross} = act.(bar, "bar-cross", ticket)
      held = read.(cross)
      assert held.bar_cross.locality.fold
      assert held.bar_cross.locality.material_receipt == nil
      assert {:ok, back} = act.(cross, "bar-return", ticket)
      changed = %{proposal | "chart" => second, "address" => [0.25, -0.125]}
      assert {:ok, move} = act.(back, "bar-preview", changed)
      current = read.(move)
      assert current.bar_cross.locality.fold == nil
      assert current.bar.wobbling.square.particular
      assert current.bar_cross.held == held.bar_cross.held
      assert current.bar_cross.datum == held.bar_cross.datum

      assert current.bar_cross.locality.face.corners ==
               Enum.map(held.bar_cross.locality.face.corners, fn point ->
                 point |> CardRelationings.native_point(first) |> CardRelationings.point(second)
               end)

      assert_in_delta current.bar_cross.locality.five.residual, 0, @epsilon

      face = current.bar_cross.locality.face
      normal = List.last(face.basis)

      for amount <- [-0.020, 0.020] do
        ledge_trial = V.scale(normal, amount)
        shifted = Enum.map(face.corners, &V.add(&1, ledge_trial))
        assert %{normal: shifted_normal} = ProjectioningManifold.finite_basis(shifted)
        close(shifted_normal, normal)
        Enum.zip_with(shifted, face.corners, &close(V.sub(&1, ledge_trial), &2))
        assert current.bar_cross.locality.material_receipt == nil
      end

      assert {:error, _} = act.(move, "bar-find-cross", %{"ticket" => "stale"})
      assert {:error, _} = act.(move, "bar-preview", %{changed | "address" => [10, 0]})
      assert {:ok, ^move} = act.(move, "bar-find-cross", %{"ticket" => held.token})
      assert {:ok, ^move} = act.(move, "bar-reclasp", %{"ticket" => held.token})
      assert current.first_touch == held.first_touch
      assert current.bar.wobbling.halves.extent == 1 and current.bar.turn == 0
    end
  end

  test "the signed locating rays, conditional SIX and the two HALF pivots are separate" do
    held = [0.0375, -0.02, 0]
    preview = [0.075, -0.025, 0]
    onward = V.sub(preview, held)

    assert_in_delta Bearingings.signed_angle(V.unit(preview), V.unit(held), [0, 0, -1]),
                    9.637538,
                    1.0e-6

    assert_in_delta Bearingings.signed_angle(V.unit(onward), V.unit(held), [0, 0, -1]),
                    20.477844,
                    1.0e-6

    assert_in_delta 0.15 * Enum.at(held, 1) / hd(held), -0.08, @epsilon
    assert_in_delta 0.15 * Enum.at(preview, 1) / hd(preview), -0.05, @epsilon

    pin = [4.137189531670334, 1.61, -2.021119915893981]
    six = [0, 6, 0]
    a_target = V.add(pin, six)
    close(a_target, [4.137189531670334, 7.61, -2.021119915893981])
    b_pin = CardRelationings.point(pin, "B")
    b_target = CardRelationings.point(a_target, "B")
    close(V.sub(b_target, b_pin), [0, 0, -6])
    close(V.sub(b_target, ClaspedSections.vector(six, "B")), b_pin)
    close(CardRelationings.native_point(b_target, "B"), a_target)

    angle = 22.5 * :math.pi() / 180
    joint = [0, 0.5, 0]
    tip = [0.5, 0.5, 0]
    axis = [0, 0, 1]
    from_start = RoomRibbon.rotate(tip, axis, angle)
    from_joint = V.add(joint, RoomRibbon.rotate(V.sub(tip, joint), axis, angle))
    assert_in_delta V.norm(V.sub(from_start, tip)), 0.275899379, @epsilon
    assert_in_delta V.norm(V.sub(from_joint, tip)), 0.195090322, @epsilon
    close(RoomRibbon.rotate(from_start, axis, -angle), tip)
    close(V.add(joint, RoomRibbon.rotate(V.sub(from_joint, joint), axis, -angle)), tip)

    cards = CardMotor.initial()
    assert AcquiredTail.read(cards, "A") == nil
    assert RetainedFifth.read(cards, nil, "A") == nil
    assert ConstitutionalAlignment.read_turn(nil, nil, "A")["precedingTerminal"] == nil

    y = [0, 1, 0]
    old = [1, 0, 0]
    new = RoomRibbon.rotate(old, y, -1.25 * :math.pi() / 180)
    prior = %{"index" => 1, "origin" => pin, "plane" => %{"basis" => [old, y]}}
    calculator = ConstitutionalAlignment.purchase(prior, %{"basis" => [new, y]})

    for chart <- ~w(A B) do
      signed = calculator["charts"][chart]
      assert_in_delta signed["signedDegrees"], -1.25, @epsilon
      close(signed["from"], CardRelationings.point(pin, chart))
    end
  end

  test "U13 returns through both tines while the offering stays withheld without its qualified path" do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    assert length(law.u13.tines) == 2
    assert [center, _] = law.u13.zeroeth.line
    assert center == law.u13.center
    assert law.u13.maximum_projectioning_height == nil and law.u13.nesting_mount == nil

    for chart <- ~w(A B) do
      assert {:ok, trip} = ProjectioningLaw.workshop_projection(law, chart)
      close(trip.forward.point, trip.reverse.point)
      assert_in_delta trip.forward.parameter + trip.reverse.parameter, 1, @epsilon
      close(hd(trip.return_toward_here), trip.center)
      assert %{} = ReSeatingThroughSix.readiness(CardMotor.initial(), chart)
    end

    coil = HelicalNext.reference()
    u13 = AtRestCenterRegarding.caging_return(coil, "A").u13
    assert u13.prepared_next.dense_sample == 72 and u13.mounted == nil
    assert coil.gauge_station_binding == nil
    assert {:ok, nil} = ReceivedHailing.offer(false, nil, nil, nil, CardMotor.initial())
    assert {:error, :unauthorized_pathway} = ReSeatingThroughSix.stage(nil, nil, nil, nil, %{})
  end

  defp close(left, right), do: assert(V.norm(V.sub(left, right)) < @epsilon)
end
