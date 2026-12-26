defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR289SupplementTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDocenting,
    AtRestNativeIII,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    InauguralComingAboard
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @door "ROOMING/01"
  @held [0.125, -0.10]
  @other [0.25, -0.125]
  @epsilon 1.0e-9

  test "a held off-center Cross keeps its original occurrence while the live Bar explores the other chart" do
    cards = seated()
    first_touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))

    for {first, other} <- [{"A", "B"}, {"B", "A"}] do
      start = AtRestNativeIII.initial()
      assert read(cards, start).bar == nil
      assert {:ok, center} = preview(cards, start, first, [0, 0])
      assert center_bar = read(cards, center).bar
      assert center_bar.address == [0, 0]
      close(center_bar.point, center_bar.origin)
      assert read(cards, center).bar_cross == nil

      assert {:ok, trial} = preview(cards, center, first, @held)
      original = read(cards, trial).bar
      assert_in_delta V.norm(V.sub(original.point, original.origin)), 0.0425, @epsilon
      original_ticket = %{"ticket" => original.ticket}
      assert {:ok, bar} = act(cards, trial, "bar-lock", original_ticket)
      assert read(cards, bar).bar_cross == nil
      assert {:ok, crossed} = act(cards, bar, "bar-cross", original_ticket)
      lock = read(cards, crossed)
      assert lock.bar_cross.address == @held
      assert lock.bar_cross.datum == original.datum.reference
      assert lock.bar_cross.occasion == first_touch["occasion"]
      assert lock.bar_cross.chart == first
      assert lock.token

      assert {:ok, back} = act(cards, crossed, "bar-return", original_ticket)
      back_read = read(cards, back)
      assert back_read.bar.exact_return == original.origin
      assert back_read.bar.datum.four == original.datum.four
      assert back_read.bar_cross == lock.bar_cross

      assert {:ok, regained} = act(cards, back, "bar-regard", original_ticket)
      regained_read = read(cards, regained)
      assert regained_read.bar.point == original.point
      assert regained_read.bar.ticket != original.ticket
      assert {:error, _} = act(cards, regained, "bar-lock", original_ticket)

      assert {:ok, moved} = preview(cards, back, other, @other)
      current = read(cards, moved)
      assert current.bar.phase == :preview
      assert current.bar.address == @other and current.bar_cross.address == @held
      assert current.bar.chart == other and current.bar_cross.chart == other
      assert current.bar_cross.datum == lock.bar_cross.datum
      assert current.bar_cross.occasion == lock.bar_cross.occasion
      assert current.token == lock.token
      close(current.bar_cross.point, CardRelationings.point(original.native_point, other))
      close(CardRelationings.native_point(current.bar_cross.point, other), original.native_point)

      assert_in_delta V.norm(V.sub(current.bar.point, current.bar.origin)),
                      0.079056941504,
                      @epsilon

      assert {:error, _} = preview(cards, moved, other, [8, 0])
      assert read(cards, moved).bar_cross == current.bar_cross
      moved_ticket = %{"ticket" => current.bar.ticket}
      assert {:error, _} = act(cards, moved, "bar-lock", moved_ticket, "other")
      assert {:ok, canceled} = act(cards, moved, "bar-return", moved_ticket)
      assert read(cards, canceled).bar_cross == current.bar_cross
      assert {:error, _} = act(cards, canceled, "bar-regard", moved_ticket)

      assert {:ok, same} = preview(cards, canceled, other, @held)
      same_read = read(cards, same)
      close(same_read.bar.point, current.bar_cross.point)
      assert same_read.bar.datum.reference == lock.bar_cross.datum
      assert {:ok, released} = act(cards, same, "unlock", %{})
      assert %{bar_cross: nil, token: nil, first_touch: ^first_touch} = read(cards, released)
      assert %{bar: nil, bar_cross: nil, first_touch: ^first_touch} = read(cards, start)
      assert same_read.bar.turn == 0
    end
  end

  test "the two Lines, opposed fold angles and distinct Table boundaries close in each signed chart" do
    cards = seated()
    [[left, table_y, _], _] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]
    assert_in_delta table_y, 2.98, @epsilon

    for chart <- ~w(A B) do
      initial = AtRestNativeIII.initial()
      assert {:ok, centered} = preview(cards, initial, chart, [0, 0])
      center = read(cards, centered).bar
      assert {:ok, elected} = preview(cards, centered, chart, @held)
      selected = read(cards, elected).bar
      flat = selected.wobbling
      assert center.datum.line != selected.datum.line
      assert center.comparison == selected.comparison
      assert center.wobbling.netting.stationary_aim == flat.netting.stationary_aim
      assert center.wobbling.netting.light_line != flat.netting.light_line
      assert flat.five.line == selected.datum.line
      assert flat.netting.pocketing.cut.finite
      assert flat.netting.pocketing.return == Enum.reverse(flat.netting.pocketing.ray)

      ticket = %{"ticket" => selected.ticket}
      assert {:ok, dipped} = act(cards, elected, "bar-fold", Map.put(ticket, "sense", -1))
      assert {:ok, raised} = act(cards, elected, "bar-fold", Map.put(ticket, "sense", 1))
      down = read(cards, dipped).bar.wobbling
      up = read(cards, raised).bar.wobbling
      assert down.netting.light_line != up.netting.light_line

      for {reading, degrees} <- [{down, -0.438527192741}, {up, 0.438527192741}] do
        close(reading.five.point, selected.point)
        close(reading.square.inverse, flat.square.particular)
        assert_in_delta reading.square.angle_degrees, degrees, @epsilon
        assert_in_delta reading.square.pinch.span.extent, 0.020, @epsilon
        assert reading.square.diagonal_b == flat.square.diagonal_b
        assert reading.square.diagonal_a_reverse == Enum.reverse(flat.square.diagonal_a)
        assert reading.netting.stationary_aim == flat.netting.stationary_aim
        assert reading.netting.faces == flat.netting.faces
        assert reading.square.mounted == nil
      end

      assert {:ok, restored} = act(cards, raised, "bar-fold", Map.put(ticket, "sense", 0))
      assert read(cards, restored).bar.wobbling.square == flat.square
      assert flat.netting.eye_courses.forward.opaque_stop == :monitor_near
      assert flat.netting.eye_courses.reverse.opaque_stop == :monitor_far

      for key <- [:near, :far, :monitor_near, :monitor_far] do
        [a, b, c, _] = flat.netting.faces[key].corners
        close(V.unit(V.cross(V.sub(b, a), V.sub(c, a))), ClaspedSections.vector([0, 0, 1], chart))
      end

      bounds = [
        {25, 2.775020865, 2.839687817},
        {26, 2.701043392, 2.730990833},
        {27, 2.580910496, 2.590352108}
      ]

      for {row, {station, left_miss, rim_miss}} <- Enum.zip(flat.seventh.groundward_feet, bounds) do
        [native_x, y, _] = CardRelationings.native_point(row.from, chart)
        assert row.station == station and row.reverse == [row.up, row.from]
        assert_in_delta y, 3.02, @epsilon
        assert_in_delta row.height, 0.58, @epsilon
        assert_in_delta left - native_x, left_miss, @epsilon
        assert_in_delta -row.rim_margin, rim_miss, @epsilon
        assert row.table_detent == nil and row.support == nil
      end

      assert length(flat.seventh.table_references) == 4
      assert flat.seventh.native_receipt_slots == [nil, nil]
      assert flat.seventh.unsupported_transfer == [27, 28]
      assert flat.halves.extent == 1
    end

    assert %{bell: %{qualified_session: nil}, lanterning: nil, internal_resounding: "HELD"} =
             AtRestDocenting.sounding(cards, "prepared comparison")
  end

  defp seated do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    cards
  end

  defp preview(cards, local, chart, address),
    do:
      act(cards, local, "bar-preview", %{"chart" => chart, "door" => @door, "address" => address})

  defp act(cards, local, action, params, owner \\ "owner"),
    do: AtRestNativeIII.operate(owner, cards, local, Map.put(params, "action", action), @door)

  defp read(cards, local), do: AtRestNativeIII.read(cards, local, "owner", @door)

  defp close(left, right), do: assert(V.norm(V.sub(left, right)) < @epsilon)
end
