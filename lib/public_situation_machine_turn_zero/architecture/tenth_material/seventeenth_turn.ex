defmodule PublicSituationMachineTurnZero.Architecture.TenthMaterial.SeventeenthTurn do
  @moduledoc """
  The optional Seventeenth Holding uses the same authored row and signed
  Groundward lane. Its Wall pin binds the native Tail for this discrete TURN.
  The R62 mount and the three physical YT continuations retain their own scope.
  """

  @wall "tuple:re-step-wall"
  @region "AI:mixing"
  @ordered ["XT", "YT", "YT", "YT"]
  @operating Path.expand(
               "../../../../docs/architecture/inspectioning/one-working-machine/operating-witness.json",
               __DIR__
             )
  @external_resource @operating
  @native @operating |> File.read!() |> Jason.decode!() |> Map.fetch!("assembly")
  @transition hd(@native["transitions"])

  def appoint_input(%{"material" => fields} = command, %{reference: reference})
      when is_map(fields) and is_map(reference) do
    authorized =
      fields |> Map.put("wedging", "particular") |> Map.put(:registered_purchase, reference)

    %{command | "material" => authorized}
  end

  def appoint_input(command, _snapshot), do: command

  def continue("prepare", _previous, _snapshot), do: :ok

  def continue("rehearse", previous, %{origin: origin, reference: reference, source: source}) do
    case previous["seventeenthHolding"] do
      %{"origin" => ^origin, "reference" => ^reference, "fountainSource" => ^source} ->
        :ok

      %{"origin" => other} when other != origin ->
        {:error, :pittoning_changed}

      %{"reference" => other} when other != reference ->
        {:error, :reference_changed}

      nil when is_nil(reference) ->
        if previous["fashioningGrounding"] == origin, do: :ok, else: {:error, :pittoning_changed}

      nil ->
        {:error, :reference_changed}

      _ ->
        {:error, :holding_source_changed}
    end
  end

  def hold(next, %{origin: origin, reference: nil}, _prior),
    do: {:ok, Map.put(next, "fashioningGrounding", origin)}

  def hold(%{"draft" => draft} = next, snapshot, prior) do
    with {:ok, account} <- account(draft, snapshot, prior) do
      {:ok,
       Map.merge(next, %{
         "fashioningGrounding" => snapshot.origin,
         "seventeenthHolding" => account
       })}
    end
  end

  def retain(%{"standing" => standing} = next, %{"draft" => draft, "seventeenthHolding" => hold}) do
    %{"reference" => reference, "origin" => origin, "fountainSource" => source} = hold

    with {:ok, ^hold} <-
           account(draft, %{reference: reference, origin: origin, source: source}, hold),
         {:ok, consequent} <- consequent(standing, reference) do
      furnished =
        Map.merge(hold, %{"state" => "furnished to reciprocal B", "consequent" => consequent})

      next =
        next |> Map.delete("seventeenthHolding") |> put_in(["standing", "seventeenth"], furnished)

      {:ok, next, {:seventeenth, origin, reference, source}}
    else
      _ -> {:error, :wall_pin}
    end
  end

  def retain(next, previous),
    do: {:ok, next, {:seventeenth, previous["fashioningGrounding"], nil, nil}}

  defp account(draft, %{origin: origin, reference: reference, source: source}, prior) do
    with ^reference <- get_in(draft, ["wedging", "purchase"]),
         {:ok, pin} <- pin(draft) do
      pins = prior_pins(prior, pin)

      {:ok,
       %{
         "term" => draft["term"],
         "material" => draft["material"],
         "source" => draft["source"],
         "pin" => pin,
         "earlierPins" => pins,
         "region" => @region,
         "reference" => reference,
         "origin" => origin,
         "fountainSource" => source,
         "state" => "held within Mixing Region",
         "physicalSeal" => nil,
         "receipt" => nil
       }}
    else
      _ -> {:error, :wall_pin}
    end
  end

  defp prior_pins(nil, _pin), do: []
  defp prior_pins(%{"pin" => pin, "earlierPins" => earlier}, pin), do: earlier
  defp prior_pins(%{"pin" => prior, "earlierPins" => earlier}, _pin), do: earlier ++ [prior]

  defp pin(
         %{
           "term" => term,
           "turn" => turn,
           "material" => material,
           "revision" => revision,
           "source" => source,
           "pointer" => %{"head" => head, "tail" => tail}
         } = draft
       ) do
    stringing = get_in(draft, ["accounts", "stringing"])
    reservations = get_in(draft, ["accounts", "chaining", "reservations"]) || []

    with %{"head" => ^head, "terminalTail" => ^tail, "originatingLine" => ^source} <- stringing,
         %{"trailingToe" => %{"source" => ^tail, "id" => tail_id, "road" => tail_road}} <-
           List.last(reservations) do
      {:ok,
       %{
         "id" => @wall,
         "line" => Enum.join(@ordered, " TOWARD "),
         "ordered" => @ordered,
         "source" => "R62 and Seventeenth §§22–24 · authored Stringing and last reserved cell",
         "turn" => turn,
         "turnAddress" => term <> "/TURN",
         "term" => term,
         "material" => material,
         "materialSource" => source,
         "revision" => revision,
         "head" => head,
         "tail" => tail,
         "tailAddress" => tail_id,
         "tailRoad" => tail_road,
         "road" => Map.take(draft["road"], ~w(id revision origin axis interval)),
         "finiteContinuation" => nil,
         "mount" => nil
       }}
    else
      _ -> {:error, :wall_pin}
    end
  end

  defp pin(_), do: {:error, :wall_pin}

  defp consequent(
         %{"turn" => turn, "term" => term, "material" => material, "rezippered" => true},
         reference
       ) do
    %{"displacement" => [0, 1, 1] = displacement, "receiver" => receiving} = @transition
    [x, y, z] = from = reference["anchor"]
    up = [x, y + 1, z]
    out = [x, y + 1, z + 1]

    {:ok,
     %{
       "office" => "UP ONE, THROUGHBY, OUT BY ONE",
       "source" => "operating-witness.json#/assembly/transitions/0 · same registered TURN",
       "nativeFrom" => hd(@native["frames"])["origin"],
       "nativeToward" => receiving,
       "from" => from,
       "through" => up,
       "toward" => out,
       "return" => [out, up, from],
       "turn" => turn,
       "term" => term,
       "material" => material,
       "reZippering" => "COB RE-ZIPPERING · bounded computational succession",
       "delta" => displacement,
       "occupied" => false,
       "receipt" => nil
     }}
  end

  defp consequent(_, _), do: {:error, :wall_pin}
end
