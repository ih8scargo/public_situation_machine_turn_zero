defmodule PublicSituationMachineTurnZero.Grounding.SeventeenthReference do
  @moduledoc """
  One retained HERE-HERE reference in the active private Groundward lane.

  The File File's existing PITTONING supplies its origin. The explicit FT
  command registers a finite Pointing comparison in the inherited TWO Cross.
  """

  @atlas Path.expand("../../../docs/architecture/inspectioning/one-working-machine", __DIR__)
  @chart Path.join(@atlas, "vamp-sources.json")
  @purchase Path.join(@atlas, "seventeenth-purchase-authority.json")
  @external_resource @chart
  @external_resource @purchase
  @source @chart |> File.read!() |> Jason.decode!()
  @cross Map.fetch!(@source, "cross")
  @pocket @purchase |> File.read!() |> Jason.decode!() |> Map.fetch!("pocketing")
  @limit @pocket["addressHalf"]
  @feet ["left", "right"]
  @footings Enum.map(@source["coil"]["footings"], & &1["id"])

  def footings, do: @footings

  def bounded_address?([u, v]) when is_number(u) and is_number(v) do
    [half_u, half_v] = @pocket["stockHalf"]
    abs(u) + half_u <= @limit and abs(v) + half_v <= @limit
  end

  def bounded_address?(_), do: false

  def active(%{"scope" => scope, "lanes" => lanes}),
    do: get_in(lanes, [scope, "particularReference"])

  def current?(nil, _pittoning), do: false

  def current?(%{"pittoning" => id, "file" => file}, %{"id" => id, "file" => file}), do: true
  def current?(_, _), do: false

  def appoint(lane, scope, %{"expected" => expected, "pittoning" => id} = command) do
    with %{"id" => ^id, "scope" => ^scope} = pittoning <- lane["pittoning"],
         {:ok, fields} <- placement(command) do
      previous = lane["particularReference"]
      new = record(pittoning, fields, expected + 1, previous)

      if previous && Map.take(previous, Map.keys(fields)) == fields &&
           current?(previous, pittoning) do
        {:error, :same_reference}
      else
        history = Map.get(lane, "earlierReferences", []) ++ List.wrap(previous)

        {:ok, Map.merge(lane, %{"particularReference" => new, "earlierReferences" => history})}
      end
    else
      {:error, _} = error -> error
      _ -> {:error, :reference_origin}
    end
  end

  def appoint(_lane, _scope, _command), do: {:error, :reference_origin}

  defp placement(%{"u" => u, "v" => v, "operativeFoot" => foot, "lanterning" => lamp} = cmd)
       when foot in @feet and lamp in @footings do
    with {:ok, u} <- number(u),
         {:ok, v} <- number(v),
         {:ok, scissor} <- number(Map.get(cmd, "scissor", 0)),
         {:ok, bias} <- number(Map.get(cmd, "bias", 0)),
         true <- bounded_address?([u, v]) do
      {:ok,
       %{
         "address" => [u, v],
         "scissor" => scissor,
         "bias" => bias,
         "operativeFoot" => foot,
         "restingFoot" => if(foot == "left", do: "right", else: "left"),
         "lanterning" => lamp
       }}
    else
      false -> {:error, :pocket_boundary}
      {:error, _} = error -> error
    end
  end

  defp placement(_), do: {:error, :purchase_fields}

  defp record(pittoning, %{"address" => [u, v]} = fields, revision, previous) do
    parent = if previous, do: previous["id"]
    [x, y, z] = @cross["center"]

    id =
      [
        pittoning["id"],
        revision,
        parent,
        u,
        v,
        fields["operativeFoot"],
        fields["lanterning"],
        fields["scissor"],
        fields["bias"]
      ]
      |> Jason.encode!()
      |> then(&:crypto.hash(:sha256, &1))
      |> Base.encode16(case: :lower)

    Map.merge(fields, %{
      "id" => "here-here:" <> id,
      "predecessor" => parent,
      "revision" => revision,
      "scope" => pittoning["scope"],
      "pittoning" => pittoning["id"],
      "folder" => pittoning["folder"],
      "file" => pittoning["file"],
      "hereHere" => @pocket["sourceId"],
      "sourceRevision" => @pocket["sourceRevision"],
      "segmentation" => "rooming:pretend/01/pocketing/01/HERE-HERE",
      "anchor" => [x + u, y + v, z],
      "footprintHalf" => @pocket["stockHalf"],
      "receipt" => nil,
      "disposition" => "appointed finite Pointing reference for prospective WEDGING"
    })
  end

  defp number(value) when is_number(value) and value >= -1 and value <= 1 do
    {:ok, Float.round(value * 1.0, 6)}
  end

  defp number(value) when is_binary(value) and byte_size(value) <= 12 do
    case Float.parse(value) do
      {parsed, ""} -> number(parsed)
      _ -> {:error, :purchase_fields}
    end
  end

  defp number(_), do: {:error, :purchase_fields}
end
