defmodule PublicSituationMachineTurnZero.Workshop.GroceryFurnishing do
  @moduledoc "Read-only quantity resolution and the bounded CR-270 PRETEND appointments."

  alias PublicSituationMachineTurnZero.Architecture.DirectedHarbor

  @recipe "cr270/prepared-recipe"
  @print_revision "353a0b9da9d7148730e3ad64b22e426a7237e456"
  @mass %{"mg" => 1, "g" => 1_000, "kg" => 1_000_000}

  def preview(%{status: :ok, binding: binding, line: line}, configuration)
      when configuration in ~w(initial revised independent) do
    {owner, preparations, observations} = fixture(configuration)
    reading = resolve(owner, preparations, observations)

    Map.merge(reading, %{
      scope: :prepared_pretend,
      configuration: configuration,
      line: Map.take(line, [:reference, :revision]),
      view_revision: DirectedHarbor.seal({binding, reading.revision}),
      first_missing:
        "Current authorized typed recipe and own provision appointments UPON their Lines."
    })
  end

  def preview(_, _), do: %{status: :source_held, operation_performed: false}

  @doc "Resolve a bounded mass comparison from one owner's already selected operands."
  def resolve(owner, preparations, observations)
      when is_binary(owner) and is_list(preparations) and is_list(observations) and
             length(preparations) in 1..32 and length(observations) <= 32 do
    with {:ok, demand} <- distinct(preparations, owner),
         {:ok, stock} <- distinct(observations, owner) do
      stock_by_ingredient = Enum.group_by(stock, & &1.ingredient)

      rows =
        demand
        |> Enum.group_by(& &1.ingredient)
        |> Enum.sort_by(&elem(&1, 0))
        |> Enum.map(fn {ingredient, inputs} ->
          row(ingredient, inputs, Map.get(stock_by_ingredient, ingredient, []))
        end)

      %{
        status: :ok,
        revision: DirectedHarbor.seal({@print_revision, owner, demand, stock}),
        unit: "mg",
        rows: rows,
        operation_performed: false
      }
    else
      _ -> %{status: :input_held, operation_performed: false}
    end
  end

  def resolve(_, _, _), do: %{status: :input_held, operation_performed: false}

  defp distinct(records, owner) do
    if Enum.all?(records, &addressed?(&1, owner)) do
      rows = Enum.uniq(records)

      if length(rows) == length(Enum.uniq_by(rows, & &1.id)),
        do: {:ok, Enum.sort_by(rows, & &1.id)},
        else: :held
    else
      :held
    end
  end

  defp addressed?(
         %{
           owner: owner,
           id: id,
           ingredient: ingredient,
           source: %{id: source, revision: revision, line: line}
         },
         owner
       ) do
    Enum.all?(
      [id, ingredient, source, revision, line],
      &(is_binary(&1) and byte_size(&1) in 1..128)
    )
  end

  defp addressed?(_, _), do: false

  defp row(ingredient, inputs, observations) do
    base = %{ingredient: ingredient, preparations: inputs, provisions: observations}

    case {Enum.map(inputs, &mass/1), Enum.map(observations, &mass/1)} do
      {required, [available]} when is_integer(available) ->
        if Enum.all?(required, &is_integer/1) do
          total = Enum.sum(required)

          Map.merge(base, %{
            status: :resolved,
            required: total,
            available: available,
            unmet: max(0, total - available)
          })
        else
          Map.merge(base, %{status: :unresolved, reason: :invalid_preparation_quantity})
        end

      {_, []} ->
        Map.merge(base, %{status: :unresolved, reason: :missing_provision})

      {_, [_]} ->
        Map.merge(base, %{status: :unresolved, reason: :unknown_or_incompatible_provision})

      {_, _} ->
        Map.merge(base, %{status: :unresolved, reason: :ambiguous_provision})
    end
  end

  def valid_mass?(amount, unit), do: not is_nil(mass(%{amount: amount, unit: unit}))

  defp mass(%{amount: amount, unit: unit})
       when is_integer(amount) and amount in 0..1_000_000 and is_map_key(@mass, unit),
       do: amount * Map.fetch!(@mass, unit)

  defp mass(_), do: nil

  defp fixture("independent") do
    owner = "synthetic-b"

    {owner, [preparation(owner, "one", "tomatoes", 300)],
     [provision(owner, "tomatoes", 400, "1")]}
  end

  defp fixture(configuration) do
    owner = "synthetic-a"
    {amount, revision} = if configuration == "revised", do: {350, "2"}, else: {200, "1"}

    {owner,
     [
       preparation(owner, "one", "tomatoes", 300),
       preparation(owner, "one", "spinach", 100),
       preparation(owner, "two", "tomatoes", 200),
       preparation(owner, "two", "spinach", 150)
     ], [provision(owner, "tomatoes", amount, revision), provision(owner, "spinach", 50, "1")]}
  end

  defp preparation(owner, instance, ingredient, amount) do
    id = "preparation/#{instance}/#{ingredient}"

    %{
      owner: owner,
      id: id,
      ingredient: ingredient,
      amount: amount,
      unit: "g",
      source: %{id: @recipe, revision: @print_revision, line: id}
    }
  end

  defp provision(owner, ingredient, amount, revision) do
    id = "available/#{ingredient}"

    %{
      owner: owner,
      id: id,
      ingredient: ingredient,
      amount: amount,
      unit: "g",
      observed_as_of: "2026-12-25 · synthetic fixture",
      supersedes: if(revision == "2", do: "1"),
      source: %{id: "cr270/#{owner}/prepared-provisions", revision: revision, line: id}
    }
  end
end
