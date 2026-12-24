defmodule PublicSituationMachineTurnZero.Architecture.AtRestPreparedCrossingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestPreparedCrossing, CardRelationings}

  @four [[1, 2.4, -1], [5, 2.4, -1], [5, 2.4, -5], [1, 2.4, -5]]

  test "prepared signed cycle makes a reciprocal return while acquired and mounted claims stay held" do
    identity = %{
      "crossing" => "cross/1",
      "folder" => "folder",
      "file" => "file",
      "term" => "draft",
      "turn" => 0
    }

    receipt = %{
      "identity" => identity,
      "prepared_four" => %{"ordered_four" => @four},
      "selection" => %{
        "source" => "filed Crossing",
        "reference" => "cross/1",
        "road" => "prepared"
      },
      "reference" => "locative-receipt",
      "originating_occurrence" => "issuing occasion",
      "phase" => "locative PRETEND"
    }

    current = %{
      folder: "folder",
      turn: 0,
      files: %{prepared: %{status: "registered", file: "file"}}
    }

    for chart <- ~w(A B) do
      reading = AtRestPreparedCrossing.read(receipt, current, chart)
      assert reading.center == CardRelationings.point([3, 2.4, -3], chart)
      assert reading.binding["prepared_road"] == "prepared"
      assert reading.inverse_residual < 1.0e-9
      refute reading.acquired_ordered_lines
      refute reading.mounted_crossing

      for {_, diagonal} <- reading.diagonals do
        [here, across] = diagonal.halves
        assert diagonal.return == [across.toward, reading.center, here.from]
        assert_in_delta here.extent, 2 * :math.sqrt(2), 1.0e-9
      end
    end

    refute AtRestPreparedCrossing.read(receipt, %{current | folder: "foreign"}, "A")
    refute AtRestPreparedCrossing.read(receipt, %{current | turn: 1}, "A")

    refute AtRestPreparedCrossing.read(
             put_in(receipt, ["selection", "reference"], "stale"),
             current,
             "A"
           )

    refute AtRestPreparedCrossing.read(Map.delete(receipt, "prepared_four"), current, "A")
  end

  test "unjoined ordered diagonals do not give a prepared four registration" do
    [a, b, c, d] = @four
    refute AtRestPreparedCrossing.registration([a, c, b, d])
    refute AtRestPreparedCrossing.registration([a, b, c])
  end
end
