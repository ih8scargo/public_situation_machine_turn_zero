defmodule PublicSituationMachineTurnZero.Architecture.OriginatingStandingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    InauguralComingAboard,
    OriginatingStanding,
    ResponsiveApproach
  }

  test "the signed origins recover the Eye and finite Square comparisons without admitting P1" do
    reading = OriginatingStanding.read()
    assert reading["appointments"]["bodyHeight"] == 2
    assert reading["appointments"]["landingingAcross"] == 6
    assert reading["appointments"]["legacyCircularDiameter"] == 4
    assert reading["human"]["approachWithinNearSquare"]
    assert_in_delta reading["human"]["sharedEyeWorldHeight"], 1.63, 1.0e-9
    assert abs(reading["human"]["eyeHeightResidual"]) < 1.0e-9
    assert reading["human"]["bodyInverseResidual"] < 1.0e-9
    assert reading["squares"]["foldInverseResidual"] < 1.0e-9
    assert reading["squares"]["foldEdgeLengthResidual"] < 1.0e-9
    assert reading["squares"]["crossingToStageEdge"] < 1.0e-9
    assert_in_delta Enum.at(reading["squares"]["foldedNormal"], 1), -1, 1.0e-9
    assert reading["charts"]["B"]["inverseResidual"] < 1.0e-9
    assert reading["eighthDoor"]["survey"]["id"] == "ROOMING/08"
    pointing = reading["pointing"]
    assert pointing["origin"] == reading["charts"]["A"]["landmarks"]["crossing"]
    assert pointing["extent"] == 0.5
    assert List.last(pointing["outComparison"]) == pointing["cobAtTerminalComparison"]
    assert is_nil(pointing["tenthSeamMount"])
    assert is_nil(reading["eighthDoor"]["mount"])
    refute reading["p1"]["originatingToCage"].inside
    assert reading["p1"]["originatingToCage"].parameter < 0
  end

  test "signed swirl reverses the survey and room closure leaves the material branch alone" do
    origin = [275, 272]

    samples =
      for step <- 0..12 do
        radians = step * :math.pi() / 6
        [275 + 80 * :math.cos(radians), 272 + 80 * :math.sin(radians)]
      end

    assert InauguralComingAboard.signed_swirl(samples, origin) == 1
    assert InauguralComingAboard.signed_swirl(Enum.reverse(samples), origin) == -1
    doors = ResponsiveApproach.source()["doors"]

    assert Enum.map(Enum.take(InauguralComingAboard.door_order(doors, -1), 3), & &1["id"]) ==
             ~w(ROOMING/01 ROOMING/08 ROOMING/07)

    cards = CardMotor.initial()
    {:ok, seated, _, _} = InauguralComingAboard.seat(cards)
    {:ok, within, _, _} = InauguralComingAboard.within(seated)

    {:ok, opened, _, _} =
      InauguralComingAboard.elect_rooming(within, %{"door" => "ROOMING/01"})

    {:ok, closed, _, _} = InauguralComingAboard.close_rooming(opened)
    assert closed == within
    assert {:error, _} = InauguralComingAboard.close_rooming(closed)

    prepared = OriginatingStanding.table(closed, FurnishingSurface.ordinary_proposal(closed))
    assert prepared["acquired"] == []
    assert prepared["prospective"]["head"]["display"] == "0"
    assert prepared["prospective"]["tail"]["display"] == "0"
    assert prepared["prospective"]["head"]["id"] != prepared["prospective"]["tail"]["id"]
    assert is_nil(FurnishingSurface.ordinary_proposal(closed)["draftDigest"])
  end
end
