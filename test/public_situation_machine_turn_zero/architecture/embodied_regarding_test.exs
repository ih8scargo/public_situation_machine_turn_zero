defmodule PublicSituationMachineTurnZero.Architecture.EmbodiedRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEmbodiedCob,
    CardRelationings,
    ConjointZero,
    EmbodiedRegarding,
    NinthPerch,
    TraversalingPurchase,
    TwoZeroLocalities
  }

  test "the native seated model retains both offsets and independent signed Glass readings" do
    medium = TraversalingPurchase.medium()
    perch = NinthPerch.read()

    read = fn chart ->
      EmbodiedRegarding.appointed(
        medium,
        TwoZeroLocalities.read("origins", chart, nil),
        perch,
        chart
      )
    end

    a = read.("A")
    b = read.("B")

    assert a.body.seat == [3, 1, -3]
    assert a.body.sacral == medium["sacral"]
    assert a.body.hips == medium["hips"]
    assert a.body.eye == [3, 1.63, -3]
    assert_in_delta a.body.to_screen.eye.extent, 2.143105224, 1.0e-9
    assert b.body.eye == CardRelationings.point(a.body.eye, "B")
    assert b.ninth.origin == CardRelationings.point(a.ninth.origin, "B")

    assert a.letter.address == [0, 0]
    assert a.letter.orthogonal_steps == [-1, -1]
    assert_in_delta a.letter.unit_chart.extent, :math.sqrt(2), 1.0e-12
    assert_in_delta a.letter.stock.extent, 1.5, 1.0e-12
    assert_in_delta a.letter.finite_pocket.extent, 0.180277563773, 1.0e-12

    assert a.glass.issuing_hit["inside"]
    refute a.glass.fixed_eye_hit["inside"]
    assert_in_delta a.glass.issuing_hit["parameter"], 0.98525, 1.0e-12
    assert_in_delta Enum.at(a.glass.issuing_residual, 1), -0.0113575, 1.0e-12
    assert_in_delta Enum.at(b.glass.issuing_residual, 2), 0.0113575, 1.0e-12

    assert a.openings.human.issue_point == nil
    assert a.openings.machine.pupil == nil
    refute a.body.eye == a.ninth.origin
  end

  test "Seat-to-Eye preserves its signed model offset and inverse in both charts" do
    a = AtRestEmbodiedCob.seated_eye_offset("A")
    b = AtRestEmbodiedCob.seated_eye_offset("B")

    assert a.source_revision == b.source_revision
    assert a.origin == [3, 1, -3]
    assert b.origin == CardRelationings.point(a.origin, "B")
    assert b.target == CardRelationings.point(a.target, "B")
    refute a.chart_vector == b.chart_vector

    for reading <- [a, b] do
      assert [transverse, up, depth] = reading.offset
      assert_in_delta transverse, 0, 1.0e-12
      assert_in_delta depth, 0, 1.0e-12
      assert_in_delta up, 0.63, 1.0e-12
      assert reading.residual < 1.0e-12
      assert abs(reading.handedness) == 1
    end

    assert %{refusal: _} = AtRestEmbodiedCob.seated_eye_offset("C")
  end

  test "the source Eye Bar stands through bodily pivoting and Return in both charts" do
    for chart <- ~w(A B) do
      read = &EmbodiedRegarding.read(&1, "monitorPlane", nil, chart)
      resting = read.(0)
      bar = resting["eyeBar"]
      direction = if chart == "A", do: [0, 0, 1], else: [0, 1, 0]

      assert bar["origin"] == CardRelationings.point([3, 1.63, -3], chart)
      assert bar["tip"] == CardRelationings.point([3, 1.63, -1.7], chart)
      assert bar["origin"] == resting["eye"]["origin"]
      assert bar["direction"] == direction
      assert_in_delta bar["length"], 1.30, 1.0e-12
      assert bar["independentMotion"] == "HELD"

      for {degrees, expected_drift} <- [
            {45, 0.133939201},
            {-45, 0.133939201},
            {90, 0.247487373},
            {-90, 0.247487373}
          ] do
        moved = read.(degrees)
        offset = moved["eyeBar"]["poseOffset"]
        assert_in_delta :math.sqrt(Enum.sum(Enum.map(offset, &(&1 * &1)))), expected_drift, 1.0e-9
        assert Map.delete(moved["eyeBar"], "poseOffset") == Map.delete(bar, "poseOffset")
        refute moved["eye"]["direction"] == direction
        assert moved["light"] == resting["light"]
        assert moved["camera"] == resting["camera"]
        assert read.(0) == resting
      end
    end
  end

  test "Station 24 refuses on the intact Pan and reads the detached aperture independently" do
    a = ConjointZero.seat_pan("A")
    b = ConjointZero.seat_pan("B")
    assert a.invariant == "CI-123"
    assert length(a.closed_stock.face) == 4
    assert b.closed_stock.face == Enum.map(a.closed_stock.face, &CardRelationings.point(&1, "B"))

    assert b.detached_relief.aperture ==
             Enum.map(a.detached_relief.aperture, &CardRelationings.point(&1, "B"))

    assert b.closed_stock.outward == [0, 0, 1]
    assert_in_delta a.closed_stock.refusal["margin"], -0.15, 1.0e-12
    assert_in_delta a.detached_relief.margin, 0.0423678656958586, 1.0e-12
    refute a.closed_stock.refusal["occupiedPassageAvailable"]
    assert a.mounted_opening == nil
    assert a.material_release == nil
  end
end
