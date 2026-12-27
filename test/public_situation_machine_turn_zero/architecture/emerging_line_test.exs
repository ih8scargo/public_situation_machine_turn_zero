defmodule PublicSituationMachineTurnZero.Architecture.EmergingLineTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, EmergingLine}

  test "the four I occurrences retain exact coil points across cage resolution and chart" do
    reading = EmergingLine.reference()
    assert reading.count == 25
    assert reading.sit == "SITUATION"
    assert reading.subdivisions == [2, 4, 8]
    assert reading.tenth.normalized_to_native == nil
    assert reading.shared_course.supported_accommodation == nil
    assert reading.mounted_e == nil && reading.outgoing_course == nil

    a = reading.charts["A"]
    b = reading.charts["B"]
    assert a.stations == 144
    assert a.first_missing == :signed_material_to_coil_and_receiving_transform
    expected = %{8 => 0.30, 11 => 0.42, 16 => 0.62, 23 => 0.90}

    for {left, right} <- Enum.zip(a.rows[8], b.rows[8]) do
      assert left.id == right.id
      assert left.inverse == left.point
      assert right.residual < 1.0e-9
      assert right.point == CardRelationings.point(left.point, "B")
      assert left.face.inverse_residual < 1.0e-9
      assert length(left.face.ordered_four) == 4

      for divisions <- [2, 4] do
        same = Enum.find(a.rows[divisions], &(&1.id == left.id))
        assert_in_delta same.address, left.address, 1.0e-12
        assert_in_delta same.developed_address, left.developed_address, 1.0e-10
        assert Enum.zip_with(same.point, left.point, &abs(&1 - &2)) |> Enum.max() < 1.0e-10
      end

      if left.letter == "I", do: assert_in_delta(left.address, expected[left.ordinal], 1.0e-12)
    end

    i = Enum.filter(a.rows[8], &(&1.letter == "I"))
    [i8, i11, i16, i23] = i
    assert EmergingLine.four_frame(i) == a.four_i

    assert %{refusal: :filed_occurrence_order_or_winding} =
             EmergingLine.four_frame([i8, i11, i23, i16])

    assert %{refusal: :filed_occurrence_order_or_winding} =
             EmergingLine.four_frame([i8, i11, i16, i8])

    assert_in_delta a.four_i.departure, b.four_i.departure, 1.0e-9
  end

  test "the ring, U13 and the COB outward trial keep their separate signed references" do
    %{charts: charts} = EmergingLine.reference()

    for chart <- ["A", "B"] do
      frame = charts[chart]
      assert Enum.map(frame.ring.forward, &List.last(&1.address)) == Enum.to_list(20..26)
      assert Enum.map(frame.ring.reciprocal, &List.last(&1.address)) == Enum.to_list(32..26//-1)
      assert List.last(frame.ring.forward) == List.last(frame.ring.reciprocal)
      assert frame.ring.interval_degrees == 11.25
      assert frame.u13.purchase == 0.5
      assert frame.u13.prepared_next.dense_sample == 72
      assert frame.n18.actual_finite_opening == nil
      assert frame.u13.mounted == nil
      assert [ordinary, trial] = frame.cob
      assert_in_delta ordinary.up, 0.005, 1.0e-9
      assert_in_delta trial.up, 0.01, 1.0e-9
      assert trial.residual < 1.0e-9
      assert trial.mounted_contact == nil
    end
  end
end
