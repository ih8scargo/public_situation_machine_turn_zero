defmodule PublicSituationMachineTurnZero.Workshop.GroceryLine do
  @moduledoc "Typed preparation and provision elections in the current owner-local Line ledger."

  alias PublicSituationMachineTurnZero.Architecture.{DirectedHarbor, FurnishingSurface}
  alias PublicSituationMachineTurnZero.Workshop.{GroceryFurnishing, SnailBody}

  @typed_line ~r/\A([a-z][a-z0-9-]{0,31}) ([a-z][a-z0-9-]{0,31}) ([0-9]{1,7}) ([a-z]{1,6})\z/

  def source(%{binding: binding, author: author}, text)
      when is_binary(text) and byte_size(text) in 1..16_384 do
    if String.valid?(text) do
      filed = %{
        id: DirectedHarbor.seal({binding, FurnishingSurface.digest(text)}),
        extent: String.length(text),
        text: text
      }

      {lines, _} =
        text
        |> String.split(~r/\r\n|\n/)
        |> Enum.map_reduce(1, &typed_line(filed, &1, &2))

      typed = Enum.reject(lines, &is_nil/1)

      if length(typed) in 1..32 do
        %{
          reference: filed.id,
          file_revision: author["file_revision"],
          file_occurrence: author["file"],
          selection_occurrence: author["file_selection_revision"],
          recipes: Enum.group_by(typed, & &1.recipe)
        }
      end
    end
  end

  def source(_, _), do: nil

  @doc "Resolve only content already received in this exact ROOMING."
  def cartridge(
        %{binding: own_binding, author: %{"frame" => receiving}} = own,
        %{
          "id" => occurrence,
          "toward" => receiving,
          "from" => issuing,
          "text" => text,
          "digest" => term,
          "file" => %{"revision" => file_revision}
        } = receipt
      )
      when is_binary(occurrence) and byte_size(occurrence) == 64 and
             is_binary(issuing) and issuing != receiving and
             is_binary(text) and byte_size(text) in 1..16_384 and
             is_binary(file_revision) do
    with true <- is_nil(receipt["condition"]),
         true <- FurnishingSurface.digest(text) == term,
         %{} = typed <- source(%{own | binding: occurrence}, text) do
      content = DirectedHarbor.seal({:cartridge_recipe, issuing, occurrence, term, file_revision})

      text_source =
        typed
        |> Map.merge(%{
          reference: content,
          file_revision: file_revision,
          file_occurrence: occurrence,
          selection_occurrence: occurrence,
          mode: :received_cartridge
        })

      %{
        own
        | binding: DirectedHarbor.seal({own_binding, :received_cartridge, content}),
          text_source: text_source
      }
    end
  end

  def cartridge(_, _), do: nil

  defp typed_line(source, line, start) do
    count = String.length(line)

    result =
      with [_, recipe, ingredient, amount, unit] <- Regex.run(@typed_line, line),
           %{} = selection <-
             DirectedHarbor.fashion(source, %{
               "start" => start,
               "count" => count,
               "bearing" => "need-for-provision"
             }) do
        %{
          recipe: recipe,
          ingredient: ingredient,
          amount: String.to_integer(amount),
          unit: unit,
          extent: [start, start + count - 1],
          reference: DirectedHarbor.seal({source.id, selection})
        }
      else
        _ -> nil
      end

    {result, start + count + 1}
  end

  def read(%{text_source: %{recipes: recipes} = text_source} = source, state) do
    stock = state |> provisions() |> Map.values()
    preparations = state["groceryPreparations"] || []
    reading = reading(source, preparations, stock)

    Map.merge(reading, %{
      scope: :own_authored,
      authored: Map.delete(text_source, :recipes),
      recipes: recipes |> Map.keys() |> Enum.sort(),
      ingredients:
        recipes
        |> Map.values()
        |> List.flatten()
        |> Enum.map(& &1.ingredient)
        |> Enum.uniq()
        |> Enum.sort(),
      history: state["groceryProvisions"] || [],
      view_revision: DirectedHarbor.seal({source.binding, state["revision"]})
    })
  end

  def read(_, _), do: %{status: :authored_line_held, operation_performed: false}

  def preview(%{text_source: %{recipes: recipes}} = source, state, request) do
    with true <- request["expected"] == state["revision"],
         %{"ingredient" => ingredient, "amount" => amount, "unit" => unit} <- request,
         true <-
           Enum.any?(recipes, fn {_key, lines} ->
             Enum.any?(lines, &(&1.ingredient == ingredient))
           end),
         true <- GroceryFurnishing.valid_mass?(amount, unit) do
      prior = provisions(state)[ingredient]
      observation = %{"ingredient" => ingredient, "amount" => amount, "unit" => unit}
      proposed_stock = Map.put(provisions(state), ingredient, observation)
      preparations = state["groceryPreparations"] || []
      proposed = reading(source, preparations, Map.values(proposed_stock))

      {:ok,
       %{
         reference: DirectedHarbor.seal({source.binding, state["revision"], prior, observation}),
         prior: prior,
         proposed: observation,
         rows: Enum.filter(proposed.rows, &(&1.ingredient == ingredient)),
         operation_performed: false
       }}
    else
      _ -> {:error, :grocery_preview_held}
    end
  end

  def preview(_, _, _), do: {:error, :authored_line_held}

  def elect(
        %{text_source: %{recipes: recipes} = recipe_source},
        state,
        %{"election" => "grocery-prepare", "recipe" => recipe},
        revision
      ) do
    preparations = state["groceryPreparations"] || []

    with [_ | _] = lines <- recipes[recipe],
         true <- length(preparations) + length(lines) <= 32 do
      intent = DirectedHarbor.seal({recipe_source.reference, recipe, revision})

      additions =
        Enum.map(lines, fn line ->
          %{
            "id" => DirectedHarbor.seal({intent, line.reference}),
            "intent" => intent,
            "recipe" => recipe,
            "ingredient" => line.ingredient,
            "amount" => line.amount,
            "unit" => line.unit,
            "source" => %{
              "id" => recipe_source.reference,
              "revision" => recipe_source.file_revision,
              "line" => line.reference,
              "extent" => line.extent
            }
          }
        end)

      event = %{"office" => "own_preparation", "intent" => intent, "operation_performed" => false}

      {:ok, Map.put(state, "groceryPreparations", preparations ++ additions), event}
    else
      _ -> {:error, :grocery_preparation_held}
    end
  end

  def elect(
        source,
        state,
        %{"election" => "grocery-elect", "preview" => reference} = request,
        revision
      ) do
    with {:ok, %{reference: ^reference, prior: prior, proposed: proposed}} <-
           preview(source, state, request),
         false <- Map.take(prior || %{}, Map.keys(proposed)) == proposed,
         text = "#{proposed["ingredient"]} #{proposed["amount"]} #{proposed["unit"]}",
         {:ok, held} <- SnailBody.operate(SnailBody.new(), :take),
         {:ok, quilled} <- SnailBody.operate(held, {:quill, text}),
         {:ok, %{"needle" => "inkwell"}} <- SnailBody.operate(quilled, :return) do
      now = DateTime.utc_now() |> DateTime.to_iso8601()
      ingredient = proposed["ingredient"]
      line = DirectedHarbor.seal({source.binding, :provision, ingredient})
      id = DirectedHarbor.seal({line, revision})
      quilling = List.last(quilled["material"])["id"]

      observation =
        Map.merge(proposed, %{
          "id" => id,
          "office" => "own_provision",
          "text" => text,
          "observed_as_of" => now,
          "supersedes" => prior["id"],
          "operation_performed" => false,
          "needle" => %{"quilling" => quilling, "returned" => true},
          "source" => %{"id" => source.binding, "revision" => id, "line" => line}
        })

      next = Map.update(state, "groceryProvisions", [observation], &(&1 ++ [observation]))
      {:ok, next, observation}
    else
      _ -> {:error, :grocery_preview_held}
    end
  end

  def elect(_, _, _, _), do: {:error, :authored_line_held}

  defp provisions(state) do
    Map.new(state["groceryProvisions"] || [], &{&1["ingredient"], &1})
  end

  defp reading(_, [], _) do
    %{status: :ok, demand: :none, rows: [], unit: "mg", operation_performed: false}
  end

  defp reading(source, preparations, observations) do
    owner = source.author["owner"]

    inputs = fn items ->
      Enum.map(items, fn item ->
        address =
          item["source"] ||
            %{"id" => source.binding, "revision" => "preview", "line" => item["ingredient"]}

        %{
          owner: owner,
          id: item["id"] || address["line"],
          intent: item["intent"],
          ingredient: item["ingredient"],
          amount: item["amount"],
          unit: item["unit"],
          observed_as_of: item["observed_as_of"],
          supersedes: item["supersedes"],
          source: %{
            id: address["id"],
            revision: address["revision"],
            line: address["line"],
            extent: address["extent"]
          }
        }
      end)
    end

    owner
    |> GroceryFurnishing.resolve(inputs.(preparations), inputs.(observations))
    |> Map.put(:demand, :appointed)
  end
end
