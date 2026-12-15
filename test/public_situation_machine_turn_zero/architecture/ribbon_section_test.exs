defmodule PublicSituationMachineTurnZero.Architecture.RibbonSectionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    InauguralComingAboard,
    OutingProjection,
    ResponsiveApproach,
    RibbonSection
  }

  test "eight distinct surveyed ROOMINGS are retained at TURN zero without creating receivers" do
    {:ok, seated, _, _} = InauguralComingAboard.seat(CardMotor.initial())
    {:ok, within, _, _} = InauguralComingAboard.within(seated)

    final =
      Enum.reduce(ResponsiveApproach.source()["doors"], within, fn door, cards ->
        {:ok, elected, _, frame} =
          InauguralComingAboard.elect_rooming(cards, %{"door" => door["id"]})

        assert frame["id"] == door["id"]
        assert frame["floor"] |> length() == 6
        assert frame["thresholdSource"] =~ "/threshold"
        assert elected["pocket"] == nil
        assert FurnishingSurface.ordinary_proposal(elected)["from"] == 0
        elected
      end)

    assert InauguralComingAboard.elected_rooming(final)["id"] == "ROOMING/08"
    assert length(InauguralComingAboard.pockets("ROOMING/01")) == 2
    assert InauguralComingAboard.pockets("ROOMING/08") == []
  end

  test "a separately appointed receiver takes a transverse read with signed inverse and finite occlusion" do
    proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())
    road = FurnishingSurface.road_registration(proposal)
    section = RibbonSection.section(road)["native"]
    file = %{"holding" => "origin", "turn" => 1, "reference" => "file/1", "material" => "piece/1"}
    receipt = %{"turn" => 1, "material" => "piece/1", "revision" => "revision/1", "road" => road}
    [x, y, z] = CardRelationings.point(section["from"]["origin"], "B")
    basis = [[-1, 0, 0], [0, 0, -1], [0, -1, 0]]

    frame = %{
      "source" => "synthetic/common/chart/1",
      "eye" => [x, y + 2, z],
      "basis" => basis,
      "occluders" => []
    }

    grant = %{
      "origin" => "origin",
      "audience" => "receiver",
      "reference" => "file/1",
      "revision" => "revision/1",
      "comparison" => frame
    }

    assert {:ok, first} = OutingProjection.read(file, receipt, grant, "receiver", "A", 0)
    assert {:ok, second} = OutingProjection.read(file, receipt, grant, "receiver", "A", 24)
    assert first["file"] == second["file"]
    assert first["receiverBinding"] == second["receiverBinding"]
    assert first["receipt"] == nil
    assert first["bearing"] == second["bearing"]
    assert first["bearing"]["toward"] == frame["eye"]

    assert first["bearing"]["receiverReturn"] ==
             Enum.map(first["bearing"]["direction"], &(-&1))

    assert Enum.map(first["points"], & &1["origin"]) == Enum.map(second["points"], & &1["origin"])
    assert Enum.map(first["points"], & &1["local"]) != Enum.map(second["points"], & &1["local"])
    assert Enum.all?(first["points"] ++ second["points"], &(&1["inverseResidual"] < 1.0e-9))

    pane = [
      [x - 10, y + 1, z - 10],
      [x + 10, y + 1, z - 10],
      [x + 10, y + 1, z + 10],
      [x - 10, y + 1, z + 10]
    ]

    obstructed = put_in(grant, ["comparison", "occluders"], [pane])
    assert {:ok, blocked} = OutingProjection.read(file, receipt, obstructed, "receiver", "A", 0)
    refute blocked["receiverBinding"] == first["receiverBinding"]

    assert Enum.any?(
             blocked["points"],
             &(&1["occluded"] && &1["limitation"] == "finite obstruction")
           )

    refute Enum.any?(blocked["points"], & &1["visible"])

    assert {:error, _} = OutingProjection.read(file, receipt, grant, "other", "A", 0)
    assert {:error, _} = OutingProjection.read(file, receipt, nil, "receiver", "A", 0)

    assert {:error, message} =
             OutingProjection.read(
               file,
               receipt,
               Map.delete(grant, "comparison"),
               "receiver",
               "A",
               0
             )

    assert message =~ "lack a registered common receiver"

    assert {:error, message} =
             OutingProjection.read(
               file,
               receipt,
               put_in(grant, ["comparison", "basis"], Enum.reverse(basis)),
               "receiver",
               "A",
               0
             )

    assert message =~ "incompatible"

    assert {:error, message} =
             OutingProjection.read(
               file,
               receipt,
               %{grant | "revision" => "old"},
               "receiver",
               "A",
               0
             )

    assert message =~ "no longer addresses"
  end
end
