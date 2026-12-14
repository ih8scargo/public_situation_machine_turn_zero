defmodule PublicSituationMachineTurnZero.Architecture.AtRestDocentingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDocenting,
    AtRestScene,
    CardRelationings,
    HelicalNext
  }

  test "the native helical station has exact inverse independent of the read phase" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    helix = HelicalNext.reference()

    plane = %{
      "center" => [3.0, 1.0, -2.0],
      "corners" => [[2.0, 0.0, -2.0], [4.0, 0.0, -2.0], [4.0, 2.0, -2.0], [2.0, 2.0, -2.0]],
      "basis" => [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    }

    staged = %{
      pocket: "receiver",
      address: [0, 0],
      preceding: 1,
      draft_revision: "draft-revision",
      documented_source: %{
        "descriptor" => %{"id" => "draft-file", "revision" => "draft-file-revision"}
      },
      groundward: %{"receiving" => %{"chart" => "B"}},
      plane: plane
    }

    acquired = %{
      pocket: "receiver",
      address: [0, 0],
      turn: 1,
      material: "acquired-material",
      draft_revision: "acquired-revision",
      authored_origin: %{
        "descriptor" => %{"id" => "acquired-file", "revision" => "file-revision"}
      },
      plane: plane
    }

    state = %{prepared: staged, acquired: acquired}

    assert {:ok, a} = AtRestDocenting.read(sources, state, helix, "six", "A", 1)
    assert {:ok, b} = AtRestDocenting.read(sources, state, helix, "six", "B", 1)

    assert a.stand == b.stand
    assert a.stand.number == 6
    assert a.station.point.a == b.station.point.a
    assert b.station.point.inverse == a.station.point.inverse
    assert a.bearing.material.file["id"] == "draft-file"
    assert b.bearing.material.file["id"] == "acquired-file"
    assert b.bearing.material.id == "acquired-material"

    assert Enum.map(b.bearing.material.plane.corners, &CardRelationings.native_point(&1, "B")) ==
             plane["corners"]

    assert a.prepared_receiving == b.prepared_receiving

    assert {:error, _} =
             AtRestDocenting.read(sources, %{state | acquired: nil}, helix, "six", "B", 1)

    assert {:error, _} = AtRestDocenting.read(sources, state, helix, "six", "A", -1)
    assert {:error, _} = AtRestDocenting.read(sources, state, helix, "table", "A", 1)
  end
end
