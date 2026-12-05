defmodule PublicSituationMachineTurnZero.Architecture.TwentyThirdTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ProjectioningManifold,
    RailContinuity,
    ResponsiveApproach,
    SeatEqualization
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  test "the universal arc carries the fixed Zeroeth Bearing and closes independently on each Face" do
    [pocket | _] = CardThreshold.source()["pockets"]
    a = AnchoredProjectioning.preview(nil, pocket, [0, 0], %{"interpolation" => 0.5})

    b =
      AnchoredProjectioning.preview(nil, pocket, [0, 0], %{
        "interpolation" => 0.5,
        "fromFace" => "B"
      })

    assert a["curvature"]["zeroeth"] == Bearingings.zeroeth("A")
    assert b["curvature"]["zeroeth"] == Bearingings.zeroeth("B")
    assert a["curvature"]["rest"] == ["SIX", "EIGHT"]
    assert a["curvature"]["developed"] > a["curvature"]["chord"]
    assert_in_delta a["developed"], b["developed"], 1.0e-10
    assert_in_delta a["curvature"]["alongGuide"], b["curvature"]["alongGuide"], 1.0e-10
    assert_in_delta a["seven"]["three"]["projected"], b["seven"]["four"]["return"], 1.0e-10
    assert_in_delta a["seven"]["reciprocalResidual"], 0, 1.0e-10
    assert Bearingings.zeroeth("A")["width"] == 0

    assert CardRelationings.native_point(Bearingings.zeroeth("B")["from"], "B") ==
             ProjectioningManifold.reliable()["guide"]["origin"]

    words = a["wordStanding"]
    assert words["A"]["HERE"] == words["A"]["FROM HERE"]
    assert words["B"]["THERE"] == words["B"]["FROM THERE"]
    assert_in_delta V.norm(words["A"]["OVER ACROSS"]), V.norm(words["B"]["OVER ACROSS"]), 1.0e-10

    assert CardRelationings.native_point(words["B"]["HERE"], "B") ==
             words["A"]["THERE"]
  end

  test "both orders prepare precisely one synthetic successor and a new tunnel retains its first opening" do
    [first, second] = CardThreshold.source()["pockets"]

    for [head, tail] <- [["take_seat", "puff_seat"], ["puff_seat", "take_seat"]] do
      initial = CardMotor.initial() |> Map.put("developed_pretend", true)
      start = command(initial, "originate_rooming", %{"name" => "PRETEND"})
      elected = command(start, "elect_pocket", %{"id" => first["key"]})
      data = %{"id" => first["key"], "preceding" => 0}

      assert {:error, _} =
               CardMotor.command(elected, :ft, "open_pocket", Map.put(data, "holding", "test"))

      half = command(elected, head)
      assert SeatEqualization.read(half)["prepared"] == nil
      prepared = command(half, tail)

      assert SeatEqualization.read(prepared)["prepared"] == %{
               "towardTurn" => 1,
               "wheelExtent" => 1
             }

      advanced = command(prepared, "open_pocket", data)
      assert SeatEqualization.read(advanced)["qualified"]["turn"] == 1
      assert SeatEqualization.read(advanced)["prepared"] == nil
      assert SeatEqualization.read(advanced)["panRefusal"]["margin"] == -0.15
      assert get_in(advanced, ["open_tunnels", first["key"], "openedAt"]) == 1

      assert CardMotor.view(advanced, "A").equalization ==
               CardMotor.view(advanced, "B").equalization

      {:ok, viewed} = CardMotor.command(advanced, :tf, "regard", %{"delta" => 15})
      assert RailContinuity.read(viewed, "B").current == 1
      assert viewed["needle_from"] == advanced["needle_from"]

      second_turn =
        viewed
        |> command("puff_seat")
        |> command("elect_pocket", %{"id" => second["key"]})
        |> command("open_pocket", %{"id" => second["key"], "preceding" => 1})

      assert RailContinuity.read(second_turn, "B", 1).selected["index"] == 1
      assert RailContinuity.read(second_turn, "B", 1).current == 2
      assert length(RailContinuity.read(second_turn, "B").cards) == 10
    end
  end

  test "Table tilt carries its native paths about the fixed Guide and COB projects half an extent ahead" do
    state = ResponsiveApproach.initial()
    pointed = ResponsiveApproach.command(state, "point", %{"x" => 425, "y" => 340})
    fixed = ResponsiveApproach.table_section(pointed, nil)
    downward = ResponsiveApproach.command(pointed, "tip-table", %{"delta" => 45})
    turned = ResponsiveApproach.table_section(downward, nil)
    assert turned.point == fixed.point
    assert turned.axis == Bearingings.zeroeth("A")["axis"]
    refute turned.path == fixed.path
    assert pointed.yaw == downward.yaw

    assert_in_delta V.norm(
                      V.sub(ResponsiveApproach.cob_base(pointed, true), pointed.pointer.cob)
                    ),
                    0.5,
                    1.0e-10
  end

  defp command(cards, name, input \\ %{}) do
    {:ok, next} = CardMotor.command(cards, :ft, name, Map.put(input, "holding", "test"))
    next
  end
end
