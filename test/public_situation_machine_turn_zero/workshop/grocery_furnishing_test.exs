defmodule PublicSituationMachineTurnZero.Workshop.GroceryFurnishingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Floatationing.GalleryFlooring
  alias PublicSituationMachineTurnZero.Workshop.GroceryFurnishing

  @line %{
    status: :ok,
    binding: "prepared-test-own-line",
    line: %{reference: "line", revision: "r1"}
  }

  test "the three prepared reads retain exact inputs and independent provision observations" do
    initial = GroceryFurnishing.preview(@line, "initial")
    assert GroceryFurnishing.preview(@line, "initial") == initial
    assert %{scope: :prepared_pretend, operation_performed: false} = initial
    assert initial.line == @line.line

    revised = GroceryFurnishing.preview(@line, "revised")
    independent = GroceryFurnishing.preview(@line, "independent")
    assert amounts(initial) == %{"tomatoes" => 300_000, "spinach" => 200_000}
    assert amounts(revised) == %{"tomatoes" => 150_000, "spinach" => 200_000}
    assert amounts(independent) == %{"tomatoes" => 0}
    refute initial.view_revision == revised.view_revision

    assert Enum.map(initial.rows, & &1.preparations) == Enum.map(revised.rows, & &1.preparations)
    assert GroceryFurnishing.preview(@line, "initial") == initial
  end

  test "re-reference is idempotent and a distinct preparation uses exact mass conversion" do
    first = input("one", "tomatoes", 1, "kg")
    second = input("two", "tomatoes", 250, "g")
    supply = input("supply", "tomatoes", 100_000, "mg")
    canonical = GroceryFurnishing.resolve("own", [first, second], [supply])
    assert GroceryFurnishing.resolve("own", [second, first, first], [supply, supply]) == canonical
    assert [%{required: 1_250_000, available: 100_000, unmet: 1_150_000}] = canonical.rows
  end

  test "missing, incompatible, foreign and conflicting inputs refuse or remain unresolved" do
    demand = input("one", "tomatoes", 300, "g")

    for {supplies, reason} <- [
          {[], :missing_provision},
          {[input("supply", "different-identity", 300, "g")], :missing_provision},
          {[input("supply", "tomatoes", nil, "g")], :unknown_or_incompatible_provision},
          {[input("supply", "tomatoes", 1, "ml")], :unknown_or_incompatible_provision},
          {[input("supply", "tomatoes", 1, "g"), input("other", "tomatoes", 1, "g")],
           :ambiguous_provision}
        ] do
      assert %{rows: [%{status: :unresolved, reason: ^reason}]} =
               GroceryFurnishing.resolve("own", [demand], supplies)
    end

    assert %{rows: [%{reason: :invalid_preparation_quantity}]} =
             GroceryFurnishing.resolve("own", [%{demand | amount: -1}], [
               input("supply", "tomatoes", 10, "g")
             ])

    assert %{status: :input_held} =
             GroceryFurnishing.resolve("own", [demand, %{demand | amount: 500}], [])

    assert %{status: :input_held} =
             GroceryFurnishing.resolve("own", [demand], [%{demand | owner: "foreign"}])
  end

  test "Gallery Line rejects a stale binding and retains the exact local state on read and Return" do
    state = %{
      binding: @line.binding,
      surfacing: PublicSituationMachineTurnZero.Workshop.Surfacing.new()
    }

    params = %{
      "election" => "grocery-regard",
      "binding" => @line.binding,
      "grocery_configuration" => "revised"
    }

    assert {%{grocery: %{status: :ok, operation_performed: false}}, ^state} =
             GalleryFlooring.operate(@line, state, params)

    assert {%{status: :source_held}, ^state} =
             GalleryFlooring.operate(@line, state, %{params | "binding" => "stale"})

    assert {%{status: :ok, placement: nil} = returned, ^state} =
             GalleryFlooring.operate(@line, state, %{"election" => "read"})

    refute Map.has_key?(returned, :grocery)
  end

  defp amounts(reading), do: Map.new(reading.rows, &{&1.ingredient, &1.unmet})

  defp input(id, ingredient, amount, unit) do
    %{
      owner: "own",
      id: id,
      ingredient: ingredient,
      amount: amount,
      unit: unit,
      source: %{id: "prepared", revision: "1", line: id}
    }
  end
end
