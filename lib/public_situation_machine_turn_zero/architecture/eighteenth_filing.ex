defmodule PublicSituationMachineTurnZero.Architecture.EighteenthFiling do
  @moduledoc """
  The inaugural read-only filing. Explicit source files and their registered
  geometry supply one immutable material record to both Phoenix offices.
  """

  @app :public_situation_machine_turn_zero
  @directory "priv/grounding/eighteenth"
  @pack "configurationings.json"
  @source_files ~w(bookshelf.json gardening.json)
  @source_path Path.expand("../../../" <> @directory <> "/" <> @pack, __DIR__)
  @external_resource @source_path
  @pack_digest :crypto.hash(:sha256, File.read!(@source_path))

  def fetch do
    with {:ok, bytes} <- File.read(path(@pack)),
         true <- :crypto.hash(:sha256, bytes) == @pack_digest,
         {:ok, %{"schema" => "eighteenth-theatre/1"} = record} <- Jason.decode(bytes),
         {:ok, source} <- source_files(record["sourceFiles"]),
         true <- valid?(record),
         {:ok, materials} <- material_readbacks(record["materials"], source) do
      {:ok,
       record
       |> Map.put("materials", materials)
       |> update_in(["things", "cross", "affordments"], fn affordments ->
         Enum.map(affordments, fn
           "regard-five" -> "regard-ninth"
           retained -> retained
         end)
       end)}
    else
      _ -> {:error, :filing_unavailable}
    end
  end

  def initial(record) do
    %{
      clock: 0,
      course: "here",
      configuration: 9,
      subject: "ninth",
      file: nil,
      stage: "centered",
      apron: "folded",
      door: false,
      cabinet: false,
      room: nil,
      recovered: nil,
      returnTo: nil,
      lanterns: [true, true],
      reading: "transverse",
      sheet: 0,
      registration: record["revision"],
      authority: record["fixing"]["readOnly"]
    }
  end

  def inspect(state, record, %{"operation" => operation} = data) do
    transition(operation, data, state, record)
  end

  def inspect(_, _, _), do: {:error, "A named read-only operation is required."}

  defp transition("configuration", %{"course" => course, "ordinal" => ordinal}, state, record) do
    case Enum.find(record["configuration"], &(&1["course"] == course && &1["ordinal"] == ordinal)) do
      %{"object" => subject} ->
        {:ok,
         %{
           state
           | course: course,
             configuration: ordinal,
             subject: subject,
             file: nil,
             recovered: nil,
             returnTo: nil,
             sheet: 0
         }}

      nil ->
        {:error, "Elect a registered Configurationing."}
    end
  end

  defp transition("point", %{"id" => id}, state, record) when is_binary(id) do
    cond do
      thing = record["things"][id] ->
        ap = String.split(thing["registeredAddress"], "/") |> List.last() |> String.to_integer()
        {:ok, %{state | subject: id, configuration: ap}}

      material = Enum.find(record["materials"], &(&1["id"] == id)) ->
        exact = %{state | subject: id, file: material["id"], configuration: 2}

        if state.file == id,
          do: {:ok, exact},
          else: {:ok, %{exact | recovered: nil, returnTo: nil, sheet: 0}}

      state.stage != "centered" and Enum.any?(record["theatre"]["rooms"], &(&1["id"] == id)) ->
        {:ok, %{state | room: id, subject: id}}

      true ->
        {:error, "This identity has no available registered Bearing."}
    end
  end

  defp transition("fold", %{"direction" => direction}, state, _record)
       when direction in ["down", "up", "folded"] do
    {:ok, %{state | apron: direction, subject: "apron"}}
  end

  defp transition("door", _, state, _record),
    do: {:ok, %{state | door: not state.door, subject: "rp-computer"}}

  defp transition("cabinet", _, state, _record),
    do: {:ok, %{state | cabinet: not state.cabinet, subject: "pp-computer"}}

  defp transition("puff", _, %{stage: "centered"} = state, _record),
    do: {:ok, %{state | stage: "within", subject: "cob", room: nil}}

  defp transition("poof", _, %{stage: "within", room: room} = state, _record)
       when is_binary(room),
       do: {:ok, %{state | stage: "pocketing", subject: "cross", configuration: 2}}

  defp transition("puff", _, _, _record),
    do: {:error, "This PRETEND PUFFING has already furnished Standing FROM WITHIN."}

  defp transition("poof", _, _, _record),
    do: {:error, "Stand WITHIN and elect a registered ROOMING before PRETEND POOFING."}

  defp transition("ninth", _, state, _record),
    do: {:ok, %{state | subject: "ninth", configuration: 9}}

  defp transition("hold", %{"id" => id, "locus" => locus}, state, record) do
    case Enum.find(record["materials"], &(&1["id"] == id && id == state.file)) do
      %{"id" => ^id, "recovery" => %{"retained" => retained}}
      when locus == id <> "/two-through-seven" ->
        from = state.returnTo || Map.take(state, [:file, :subject, :course, :configuration])
        {:ok, %{state | recovered: retained, returnTo: from, subject: id}}

      _ ->
        {:error, "TWO THROUGHBY SEVEN must recover the elected Pocketing and its own locus."}
    end
  end

  defp transition("return", _, %{returnTo: return} = state, _record) when is_map(return),
    do: {:ok, state |> Map.merge(return) |> Map.merge(%{returnTo: nil, recovered: nil})}

  defp transition("return", _, _state, record), do: {:ok, initial(record)}

  defp transition("lantern", %{"index" => index}, state, _record) when index in [0, 1],
    do: {:ok, %{state | lanterns: List.update_at(state.lanterns, index, &(!&1))}}

  defp transition("sheet", %{"angle" => angle}, %{file: file} = state, _record)
       when is_binary(file) and angle in [-15, 0, 15],
       do: {:ok, %{state | sheet: angle}}

  defp transition("reading", %{"bearing" => value}, state, _record)
       when value in ["transverse", "registered"],
       do: {:ok, %{state | reading: value}}

  defp transition(_, _, _, _),
    do:
      {:error,
       "This inauguration affords read-only Regarding. Consequential material operations remain HELD."}

  defp source_files(sources) do
    result =
      Enum.reduce_while(@source_files, %{}, fn filename, files ->
        case File.read(path(filename)) do
          {:ok, bytes} ->
            with {:ok, %{"id" => id, "filename" => ^filename} = file} <- Jason.decode(bytes),
                 revision =
                   "sha256:" <> Base.encode16(:crypto.hash(:sha256, bytes), case: :lower),
                 true <-
                   Enum.any?(
                     sources,
                     &(&1["entry"] == id && &1["path"] == @directory <> "/" <> filename &&
                         &1["revision"] == revision)
                   ) do
              {:cont, Map.put(files, id, file)}
            else
              _ -> {:halt, :error}
            end

          _ ->
            {:halt, :error}
        end
      end)

    if is_map(result), do: {:ok, result}, else: :error
  end

  defp valid?(record) do
    length(record["configuration"]) == 20 and length(record["materials"]) == 2 and
      length(record["theatre"]["rooms"]) == 8 and
      record["fixing"]["readOnly"] == %{
        "acquisition" => false,
        "receipt" => nil,
        "writes" => false
      }
  end

  defp material_readbacks(materials, files) do
    Enum.reduce_while(materials, {:ok, []}, fn record, {:ok, result} ->
      id = record["id"]

      with %{"id" => ^id} = file <- files[id],
           true <- record["address"] == file["address"] and record["term"] == file["term"],
           [^id, "groundward-folder", "bridge", "rail", "cage", _] <- record["bridge"]["ordered"],
           %{"source" => ^id, "receipt" => nil} <- record["recovery"]["retained"] do
        filed = Map.merge(record, Map.take(file, ~w(inscription orientation)))
        {:cont, {:ok, [filed | result]}}
      else
        _ -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, terms} -> {:ok, Enum.reverse(terms)}
      :error -> :error
    end
  end

  defp path(name), do: Application.app_dir(@app, @directory <> "/" <> name)
end
