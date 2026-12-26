defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR289SourcesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestCobRecognition,
    AtRestCornering,
    AtRestDocenting,
    AtRestNativeIII,
    AtRestReadiness,
    AtRestStagePlate,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    GroundwardUpstanding,
    InauguralComingAboard,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @door "ROOMING/01"
  @epsilon 1.0e-12

  test "three bridge verticals reach the Water Table plane outside its finite rim in both charts" do
    for chart <- ~w(A B) do
      table = AtRestCornering.water_table(chart)
      bridge = AtRestReadiness.framing(chart)
      assert Enum.map(bridge.points, & &1.address) == [24, 25, 26, 27, 28]
      assert bridge.return_order == [28, 27, 26, 25, 24]
      assert bridge.up_rise == 0 and bridge.qualified_corner == nil
      assert table.contact == nil
      assert table.normal == ClaspedSections.vector([0, 1, 0], chart)
      radius = V.norm(V.sub(hd(table.upper.rim), table.finished))
      assert_in_delta radius, 1.5, @epsilon

      [first, middle, last] = Enum.slice(bridge.points, 1, 3)

      margins =
        for row <- [first, middle, last] do
          rise = V.dot(V.sub(row.point, table.finished), table.normal)
          vertical = V.scale(table.normal, rise)
          foot = V.sub(row.point, vertical)
          assert_in_delta rise, 0.58, @epsilon
          assert_in_delta V.dot(V.sub(foot, table.finished), table.normal), 0, @epsilon
          close(V.add(foot, vertical), row.point)

          native_foot = Enum.zip_with(row.native, [0, -0.58, 0], &Kernel.+/2)
          close(CardRelationings.native_point(foot, chart), native_foot)
          margin = radius - V.norm(V.sub(foot, table.finished))
          assert margin < -2.5
          margin
        end

      assert Enum.sort(margins) == margins

      # The predecessor edge addresses retain their order when the framing is read back.
      assert bridge.allocation == %{interpolationing: 3, projectioning: 1, binding: nil}
      assert List.last(bridge.segments).from == 27
      assert List.last(bridge.segments).toward == 28
    end
  end

  test "the signed prepared ONE and root-two candidate keep their endpoints through the glass adverse" do
    [_zero, foot, one] = Computatorium.native_world()["fixed"]["zero_one"]
    up = V.unit(V.sub(one, foot))
    out = [0, 0, 1]
    offset = V.add(up, out)
    [low, high] = Computatorium.native_world()["stock"]["cb:glass"]["bounds"]
    [x, y, z] = low
    [right, top, far_z] = high
    monitor = AtRestStagePlate.first_touch_monitor()

    assert one == [3, 1, -3]
    assert_in_delta V.norm(offset), :math.sqrt(2), @epsilon
    assert V.add(one, offset) == [3, 2, -2]

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      vector = &ClaspedSections.vector(&1, chart)
      [start, join, finish] = step = GroundwardUpstanding.plate(chart).prepared_step.points
      assert_in_delta V.norm(V.sub(join, start)), 0.5, @epsilon
      assert_in_delta V.norm(V.sub(finish, join)), 0.5, @epsilon
      assert_in_delta V.norm(V.sub(finish, start)), :math.sqrt(0.5), @epsilon
      assert step == [sign.(one), sign.([3, 1, -3.5]), sign.([3.5, 1, -3.5])]

      section = AtRestBendingableOne.references(chart).sections
      assert_in_delta section.monitor.extent, 0.020, @epsilon
      assert_in_delta section.glass.extent, 0.009, @epsilon
      assert_in_delta V.norm(section.pretend.offset), 0.010, @epsilon
      [first, _, meeting, _, last] = section.pretend.after
      assert_in_delta V.norm(V.sub(meeting, first)), 0.02, @epsilon
      assert_in_delta V.norm(V.sub(last, meeting)), 0.02, @epsilon
      assert section.pretend.mounted_joint == nil
      close(section.tip.second.delta, V.scale(section.tip.first.delta, 2))
      close(section.tip.first.delta, vector.([0, -0.00207106781186539, 0.005]))

      assert_in_delta V.norm(V.sub(section.tip.first.rotated, section.tip.first.from)),
                      0.010,
                      @epsilon

      assert_in_delta V.norm(V.sub(section.tip.first.unrotated, section.tip.first.from)),
                      0.010,
                      @epsilon

      face = Enum.map([[x, y, z], [right, y, z], [right, top, z], [x, top, z]], sign)

      far_face =
        Enum.map([[x, y, far_z], [right, y, far_z], [right, top, far_z], [x, top, far_z]], sign)

      aim = vector.(monitor.centerward)
      eye = sign.(monitor.eye)

      assert %{inside: true, parameter: near_t, point: near} =
               ProjectioningManifold.finite_incidence(face, eye, aim)

      assert %{inside: true, parameter: far_t, point: far} =
               ProjectioningManifold.finite_incidence(far_face, eye, aim)

      assert near_t < far_t and far_t < 1
      close(near, sign.([3, 2.38691, -1.034]))
      close(far, sign.([3, 2.390375, -1.025]))
      reverse = V.scale(aim, -1)

      assert %{inside: true, parameter: reverse_near, point: reversed_near} =
               ProjectioningManifold.finite_incidence(face, sign.(monitor.center), reverse)

      assert %{inside: true, parameter: reverse_far} =
               ProjectioningManifold.finite_incidence(far_face, sign.(monitor.center), reverse)

      assert reverse_far < reverse_near
      close(reversed_near, near)

      assert %{inside: true, parameter: parameter, point: at_glass} =
               ProjectioningManifold.finite_incidence(face, sign.(one), vector.(offset))

      assert parameter > 1
      close(at_glass, sign.([3, 2.966, -1.034]))

      straight = ProjectioningManifold.finite_incidence(face, sign.([3, 1.63, -3]), vector.(out))
      assert straight.parameter > 0
      refute straight.inside

      lateral = ProjectioningManifold.finite_incidence(face, sign.([4.1, 1, -3]), vector.(offset))
      assert_in_delta lateral.parameter, parameter, @epsilon
      refute lateral.inside
      close(V.sub(sign.(V.add(one, offset)), vector.(offset)), sign.(one))
    end
  end

  test "the four signed axial offices retain their common lateral course and exact E inverse" do
    for chart <- ~w(A B) do
      signed = &CardRelationings.point(&1, chart)
      comparison = AtRestCobRecognition.through_alongs(chart)
      normal = ClaspedSections.vector([0, 0, 1], chart)
      [near, center, far] = Enum.map([-1.01, -0.99, -0.97], &signed.([3, 2.4, &1]))

      assert Enum.map(comparison.courses, & &1.id) ==
               ~w(XT-first XT-second YT-first YT-second)

      for {leg, {from, to}} <-
            Enum.zip(comparison.courses, [
              {near, center},
              {center, far},
              {near, center},
              {center, far}
            ]) do
        close(leg.from, from)
        close(leg.to, to)
        close(V.sub(leg.to, leg.from), V.scale(normal, 0.02))
      end

      route = comparison.return_course
      assert_in_delta route.developed_to_e, 2 - :math.sqrt(2), @epsilon
      assert_in_delta route.remaining_at_zero, :math.sqrt(2), @epsilon
      assert route.lifted_chord_to_e > route.developed_to_e
      close(route.e, [2.7653668647301797, 1.2346331352698203, 0])
      assert route.signed_inverse == Enum.reverse(route.signed)
      assert route.detent == nil and route.predecessor_pin == nil and route.succeeding_xt == nil
    end
  end

  test "the same off-center prepared Bar can be cancelled, deliberately held and returned in either chart" do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    initial = AtRestNativeIII.initial()
    holding = cards["inaugural_coming_aboard"]["firstTouch"]

    for chart <- ~w(A B) do
      packet = %{
        "action" => "bar-preview",
        "door" => @door,
        "chart" => chart,
        "address" => [0.125, -0.1]
      }

      assert {:ok, prepared} = AtRestNativeIII.operate("owner", cards, initial, packet, @door)

      assert %{
               bar: %{point: point, origin: origin, native_inverse: inverse, ticket: stamp},
               token: nil
             } =
               AtRestNativeIII.read(cards, prepared, "owner", @door)

      assert V.norm(V.sub(point, origin)) > 0.04
      close(CardRelationings.point(inverse, chart), point)

      guard = %{"action" => "bar-return", "ticket" => stamp}
      assert {:ok, back} = AtRestNativeIII.operate("owner", cards, prepared, guard, @door)

      assert %{bar: %{phase: :returned, exact_return: ^origin}, token: nil} =
               AtRestNativeIII.read(cards, back, "owner", @door)

      assert {:ok, reopened} = AtRestNativeIII.operate("owner", cards, back, packet, @door)

      assert %{bar: %{phase: :preview, ticket: new_stamp, point: ^point}} =
               AtRestNativeIII.read(cards, reopened, "owner", @door)

      refute new_stamp == stamp

      assert {:error, _} =
               AtRestNativeIII.operate(
                 "owner",
                 cards,
                 reopened,
                 %{guard | "action" => "bar-lock"},
                 @door
               )

      lock = %{"action" => "bar-lock", "ticket" => new_stamp}
      assert {:error, _} = AtRestNativeIII.operate("other", cards, reopened, lock, @door)
      assert {:ok, held} = AtRestNativeIII.operate("owner", cards, reopened, lock, @door)

      assert %{
               bar: %{phase: :locked, mounted_bar: nil, restep_inheritance: nil, turn: 0},
               token: nil
             } =
               AtRestNativeIII.read(cards, held, "owner", @door)

      assert {:ok, returned} =
               AtRestNativeIII.operate(
                 "owner",
                 cards,
                 held,
                 %{lock | "action" => "bar-return"},
                 @door
               )

      assert %{bar: %{phase: :returned, exact_return: ^origin}} =
               AtRestNativeIII.read(cards, returned, "owner", @door)

      assert %{bar: nil} = AtRestNativeIII.read(cards, initial, "owner", @door)
      assert cards["inaugural_coming_aboard"]["firstTouch"] == holding
      assert %{bar: nil} = AtRestNativeIII.read(cards, held, "other", @door)
    end

    assert %{bell: %{qualified_session: nil}, lanterning: nil, internal_resounding: "HELD"} =
             AtRestDocenting.sounding(cards, "prepared comparison")
  end

  defp close(left, right), do: assert(V.norm(V.sub(left, right)) < @epsilon)
end
