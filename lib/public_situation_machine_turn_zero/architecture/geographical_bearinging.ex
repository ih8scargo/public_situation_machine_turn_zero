defmodule PublicSituationMachineTurnZero.Architecture.GeographicalBearinging do
  @moduledoc "Private manual regions and a purpose-bound read of a public PRETEND undertaking."

  @rule "geographical-bearinging/0.1"
  @purpose "visit-public-garden"
  @regions ~w(synthetic-coast synthetic-inland)
  @destination_id "synthetic-public-garden"
  @destination_region "synthetic-coast"
  @destination %{
    id: @destination_id,
    label: "Public demonstration garden",
    region: @destination_region,
    revision: "1",
    purpose: @purpose
  }

  @actions ~w(geo-read geo-region geo-regard geo-withdraw-region geo-withdraw-regard geo-availability geo-furnish)
  @envelope ~w(action source scope generation revision level room kind chart visibility)

  def action?(action), do: action in @actions
  defguard is_action(action) when action in @actions

  def apply(%{binding: binding} = source, saved, params) do
    %{"revision" => revision} =
      state =
      get_in(saved, ["ownGeographicalBearinging", binding]) || %{"revision" => 0}

    request = Map.drop(params, @envelope)

    case request do
      %{"election" => "geo-read"} when map_size(request) == 1 ->
        {:ok, saved, read(source, state)}

      %{"election" => office} when office in ~w(geo-availability geo-furnish) ->
        {:error, :geographical_scope_held}

      %{"binding" => ^binding, "expected" => ^revision} ->
        case elect(state, Map.drop(request, ~w(binding expected))) do
          {:ok, ^state} ->
            {:ok, saved, read(source, state)}

          {:ok, next} ->
            next = Map.put(next, "revision", revision + 1)
            ledgers = Map.put(saved["ownGeographicalBearinging"] || %{}, binding, next)
            {:ok, Map.put(saved, "ownGeographicalBearinging", ledgers), read(source, next)}

          {:error, :geographical_scope_held} = refusal ->
            refusal
        end

      %{"binding" => ^binding, "expected" => _} ->
        {:error, :geographical_revision_held}

      _ ->
        {:error, :geographical_scope_held}
    end
  end

  defp elect(state, %{"election" => "geo-region", "region" => region} = request)
       when map_size(request) == 2 and region in @regions,
       do: {:ok, Map.put(state, "region", region)}

  defp elect(
         state,
         %{"election" => "geo-regard", "purpose" => @purpose, "destination" => @destination_id} =
           request
       )
       when map_size(request) == 3 do
    appointment = %{"purpose" => @purpose, "destination" => @destination_id, "version" => @rule}
    {:ok, Map.put(state, "regard", appointment)}
  end

  defp elect(state, %{"election" => "geo-withdraw-region"} = request)
       when map_size(request) == 1,
       do: {:ok, Map.delete(state, "region")}

  defp elect(state, %{"election" => "geo-withdraw-regard"} = request)
       when map_size(request) == 1,
       do: {:ok, Map.delete(state, "regard")}

  defp elect(_, _), do: {:error, :geographical_scope_held}

  defp read(source, state) do
    %{
      status: :ok,
      binding: source.binding,
      revision: state["revision"],
      rule: @rule,
      source: Map.take(source.line, ["address", "revision"]),
      permissions: %{
        own_material: state["region"],
        regard: if(state["regard"], do: @purpose),
        availability: :held,
        furnishing: :held
      },
      result: result(state["regard"], state["region"])
    }
  end

  defp result(
         %{"purpose" => @purpose, "version" => @rule, "destination" => @destination_id},
         region
       ) do
    relation =
      case region do
        nil -> :unknown
        @destination_region -> :same_region
        _ -> :different_region
      end

    %{
      destination: @destination,
      relation: relation,
      basis: :public_undertaking_region,
      effect: :regard_only
    }
  end

  defp result(_, _), do: nil
end
