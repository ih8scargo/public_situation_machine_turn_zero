defmodule PublicSituationMachineTurnZero.Architecture.AtRestFivePocketingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestFivePocketing, CardRelationings}
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

  test "two ordered finite panes have four distinct Squares and two directed occurrence pairs" do
    a = AtRestFivePocketing.read("A")
    b = AtRestFivePocketing.read("B")

    assert [%{squares: ["G-IN", "G-OUT"]}, %{squares: ["F-OUT", "F-IN"]}] = a.panes
    assert [["G-IN", "F-OUT"], ["F-IN", "G-OUT"]] = a.courses
    assert length(Enum.uniq_by(a.squares, & &1.source)) == 4

    for {[inlet, outlet], index} <- Enum.with_index(a.courses) do
      first = Enum.find(a.squares, &(&1.id == inlet))
      second = Enum.find(a.squares, &(&1.id == outlet))
      assert first.office == "INLET" and second.office == "OUTLET"
      assert first.paired == second.id and second.paired == first.id
      assert first.direction == second.direction
      assert Vector.dot(Vector.sub(second.center, first.center), first.direction) == 1.0
      assert Enum.at(a.panes, index).physical_spacing == nil
    end

    for {as, bs} <- Enum.zip(a.squares, b.squares) do
      [origin, next, _, last] = as.corners
      cross = Vector.cross(Vector.sub(next, origin), Vector.sub(last, origin))
      assert Vector.dot(cross, as.direction) == 1.0

      for {native, signed} <- Enum.zip(as.corners, bs.corners) do
        assert Vector.norm(Vector.sub(inverse(signed), native)) < 1.0e-10
      end

      assert as.incidence == nil and as.output_receipt == nil and as.height == nil
    end

    assert a.region.center == [0, 0, 0]
    refute a.region.center == a.points["fieldward_pair"]
    assert a.region.physical_transform == nil and a.region.stock_correspondence == nil
    assert a.four_office_binding == nil
  end

  test "comparison elects a fixed particular point and two independent bounded ends" do
    study = AtRestFivePocketing.comparison("A", "fieldward_pair", 0.375, 0.375)
    here = AtRestFivePocketing.comparison("A", study.choice, 0.25, 0.375)
    across = AtRestFivePocketing.comparison("B", study.choice, 0.375, 0.5)

    assert here.point == study.point and here.across == study.across
    refute here.here == study.here
    assert Vector.norm(Vector.sub(inverse(across.point), study.point)) < 1.0e-10
    assert Vector.norm(Vector.sub(inverse(across.here), study.here)) < 1.0e-10
    assert across.actual_attachment == nil
    refute AtRestFivePocketing.comparison("A", "center", 0.505, 0.375)
    refute AtRestFivePocketing.comparison("A", "outside", 0.25, 0.25)
    refute AtRestFivePocketing.comparison("C", "center", 0.25, 0.25)
  end

  test "an arbitrary receipt without owner-local Standing supplies no Pocketing or placement" do
    assert %{status: :source_held} =
             AtRestFivePocketing.own(
               %{},
               "receiving",
               %{holding: "foreign"},
               %{receipt: "B58"},
               "A"
             )
  end

  test "the prepared CENTER half-turn preserves ordered FOUR and returns every vertex in A and B" do
    native = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      corners = Enum.map(native, sign)

      preview = %{
        status: :preview,
        binding: "current-owner-chart",
        comparison: %{choice: "center"},
        seat: %{point: sign.([1, 0, -1]), occasion: 1},
        b58: %{
          receipt: "B58",
          center: sign.([1, 1, 0]),
          corners: corners,
          seat: sign.([1, 0, -1]),
          seat_occasion: 1
        }
      }

      assert %{twist: twist} = AtRestFivePocketing.twist(preview, chart)
      assert twist.status == :pretend
      assert twist.center == preview.b58.center
      assert twist.seat == preview.seat.point
      assert twist.determinant == 1
      assert twist.material_attachment == nil
      assert twist.ordered_four == corners
      assert twist.opposed_four == Enum.map([[0, 2, 0], [2, 2, 0], [2, 0, 0], [0, 0, 0]], sign)
      assert twist.returned_four == corners
      assert twist.inverse_error < 1.0e-9
      assert [normal, opposed] = twist.normals
      assert Vector.dot(normal, opposed) == -1.0

      assert %{twist: %{status: :held}} =
               preview |> Map.put(:b58, nil) |> AtRestFivePocketing.twist(chart)

      assert %{twist: %{status: :held}} =
               preview |> put_in([:b58, :seat_occasion], 2) |> AtRestFivePocketing.twist(chart)

      assert %{twist: %{status: :held}} =
               preview
               |> put_in([:comparison, :choice], "fieldward_pair")
               |> AtRestFivePocketing.twist(chart)

      assert %{twist: %{status: :held}} =
               preview
               |> put_in([:b58, :corners], Enum.reverse(tl(corners)) ++ [hd(corners)])
               |> put_in([:b58, :center], sign.([1, 1, 1]))
               |> AtRestFivePocketing.twist(chart)
    end
  end

  defp inverse(signed) do
    signed
    |> Vector.add(CardRelationings.point([0, 0, 0], "B"))
    |> CardRelationings.native_point("B")
  end
end
