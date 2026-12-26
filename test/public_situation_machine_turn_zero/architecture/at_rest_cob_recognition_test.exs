defmodule PublicSituationMachineTurnZero.Architecture.AtRestCobRecognitionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCobRecognition,
    AtRestNativeIII,
    AtRestNettingSweep,
    CardRelationings,
    CardMotor,
    InauguralComingAboard
  }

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
