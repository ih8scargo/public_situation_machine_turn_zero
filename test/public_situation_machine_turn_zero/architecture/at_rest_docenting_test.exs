defmodule PublicSituationMachineTurnZero.Architecture.AtRestDocentingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestConjoint,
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
      head: %{"source" => "cage"},
      tail: %{"charts" => %{"A" => %{"point" => [1, 2, 3]}}},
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
      pointingable: %{"point" => [1, 2, 3]},
      plane: plane
    }

    state = %{prepared: staged, acquired: acquired}

    assert {:ok, a} = AtRestDocenting.read(sources, state, helix, "ninth-perch", "A", 1)
    assert {:ok, b} = AtRestDocenting.read(sources, state, helix, "ninth-perch", "B", 1)

    assert a.stand == b.stand
    assert a.station == Enum.at(HelicalNext.regarding(helix, "A").stations, 1)
    assert b.station == Enum.at(HelicalNext.regarding(helix, "B").stations, 1)

    for {here, there} <- Enum.zip(a.seat_back.corners, b.seat_back.corners),
        {native, inverse} <- Enum.zip(here, CardRelationings.native_point(there, "B")) do
      assert_in_delta native, inverse, 1.0e-12
    end

    assert a.stand.number == 9
    assert a.reliable_six == b.reliable_six
    assert a.reliable_six.source == sources["six"].source
    assert a.reliable_six.framing == AtRestConjoint.reliable_six(AtRestBodilySection.read().seat)

    endpoints = a.reliable_six.return_endpoints.charts

    assert [first, last] = endpoints["A"].endpoints
    assert first == hd(a.reliable_six.framing["path"])

    for {coordinate, seat} <- Enum.zip(last, a.reliable_six.framing["seat"]) do
      assert_in_delta coordinate, seat, 1.0e-12
    end

    assert endpoints["B"].endpoints ==
             Enum.map(endpoints["A"].endpoints, &CardRelationings.point(&1, "B"))

    assert endpoints["B"].inverse_residual < 1.0e-9
    assert {:error, _} = AtRestDocenting.read(sources, state, helix, "six", "A", 1)
    assert a.station.point.a == b.station.point.a
    assert b.station.point.inverse == a.station.point.inverse
    assert a.bearing.material.file["id"] == "draft-file"
    assert b.bearing.material.file["id"] == "acquired-file"
    assert b.bearing.material.id == "acquired-material"

    assert Enum.map(b.bearing.material.plane.corners, &CardRelationings.native_point(&1, "B")) ==
             plane["corners"]

    assert a.prepared_receiving == b.prepared_receiving
    assert a.framing.succeeding == a.prepared_receiving
    assert a.string_offices.material.interim_tail == %{"point" => [1, 2, 3]}
    assert a.string_offices.interim_head_reappointment == nil
    assert b.string_offices.material.terminal == acquired.pointingable
    refute Map.has_key?(b.string_offices.material, :interim_tail)

    assert {:error, _} =
             AtRestDocenting.read(sources, %{state | acquired: nil}, helix, "ninth-perch", "B", 1)

    assert {:error, _} = AtRestDocenting.read(sources, state, helix, "ninth-perch", "A", -1)
    assert {:error, _} = AtRestDocenting.read(sources, state, helix, "table", "A", 1)
  end

  test "the Bell caption retains its signed cause without manufacturing a qualified session" do
    assert %{
             lanterning: nil,
             prepared_locality: %{crossing: [0, 0, 0]},
             bell: %{
               title: "THE OBSERVATIONING CLASS BELL IS IN SESSIONING",
               qualified_session: nil
             },
             internal_resounding: "HELD"
           } = AtRestDocenting.sounding(%{}, "signed-source", %{crossing: [0, 0, 0]})
  end
end
