defmodule PublicSituationMachineTurnZero.CR210NativeFitmentTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestLetterClosure,
    BarLettering,
    CardMotor,
    CardRelationings,
    Computatorium
  }

  # Four binary64 ULPs at the largest coordinate in the signed CR-211 fixture.
  @coordinate_tolerance 7.105427357601002e-15
  @native [[1.8, 1.1, -1.0], [4.2, 1.1, -1.0]]
  @signed_b [[4.8, 4.02, -0.70], [7.2, 4.02, -0.70]]
  @double_signed_b [[7.8, 4.32, -3.62], [10.2, 4.32, -3.62]]

  test "working Bar native endpoints have one chart owner through the closure report" do
    assert_points(Computatorium.reference().bar, @native)
    assert_points(stock("A").endpoints, @native)

    assert %{chart: "B", endpoints: endpoints, reciprocal: reciprocal, extent: extent} =
             stock("B")

    assert_points(endpoints, @signed_b)
    assert_points(reciprocal, Enum.reverse(@signed_b))
    assert_points(Enum.map(endpoints, &CardRelationings.native_point(&1, "B")), @native)

    assert_points([displacement(endpoints), displacement(reciprocal)], [[2.4, 0, 0], [-2.4, 0, 0]])

    assert_in_delta extent, 2.4, @coordinate_tolerance
  end

  test "the equal-length double projection fails the native endpoint and reverse checks" do
    assert %{endpoints: endpoints, reciprocal: reciprocal} = stock("B")
    twice = Enum.map(endpoints, &CardRelationings.point(&1, "B"))

    assert_points(twice, @double_signed_b)
    assert_points([displacement(twice)], [displacement(endpoints)])
    assert_in_delta inverse_error(twice, @native), 4.197189536, 1.0e-9
    assert_in_delta inverse_error(Enum.reverse(twice), Enum.reverse(@native)), 4.197189536, 1.0e-9
    assert inverse_error(endpoints, @native) < @coordinate_tolerance
    assert inverse_error(reciprocal, Enum.reverse(@native)) < @coordinate_tolerance
  end

  defp stock(chart) do
    cards = CardMotor.initial()
    zero = [0, 0, 0]

    clip = %{
      chart: chart,
      grounded: %{center: zero},
      surface: %{center: zero, basis: [[1, 0, 0], [0, 1, 0], [0, 0, 1]]},
      clip: %{axis: [1, 0, 0], finite_limit: 1}
    }

    room = hd(BarLettering.roomings())

    assert %{law: %{installed: :held, bar_stock: stock}} =
             AtRestLetterClosure.read(cards, %{}, clip, room, :spatial, %{})

    assert %{ordered_section_bounds: nil, ordered_cage_correspondence: nil} = stock
    stock
  end

  defp assert_points(points, expected) do
    assert length(points) == length(expected)

    for {point, reference} <- Enum.zip(points, expected),
        {actual, wanted} <- Enum.zip(point, reference) do
      assert_in_delta actual, wanted, @coordinate_tolerance
    end
  end

  defp displacement([from, toward]), do: Enum.zip_with(toward, from, &Kernel.-/2)

  defp inverse_error(points, references) do
    points
    |> Enum.zip(references)
    |> Enum.map(fn {point, reference} ->
      point
      |> CardRelationings.native_point("B")
      |> Enum.zip_with(reference, fn coordinate, native -> (coordinate - native) ** 2 end)
      |> Enum.sum()
      |> :math.sqrt()
    end)
    |> Enum.max()
  end
end
