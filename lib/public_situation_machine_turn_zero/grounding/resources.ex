defmodule PublicSituationMachineTurnZero.Grounding.Resources do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Grounding.Program

  @root Path.expand("../../..", __DIR__)
  @garden_notes "priv/grounding/garden-notes.txt"
  @garden_log "priv/grounding/garden-log.json"
  @work_notes "priv/grounding/work-instructions.txt"
  @work_ledger "priv/grounding/work-ledger.json"
  @callable "lib/public_situation_machine_turn_zero/grounding/program.ex"
  @folder_manifest "lib/public_situation_machine_turn_zero/grounding/resources.ex"
  @external_resource Path.join(@root, @garden_notes)
  @external_resource Path.join(@root, @garden_log)
  @external_resource Path.join(@root, @work_notes)
  @external_resource Path.join(@root, @work_ledger)
  @external_resource Path.join(@root, @callable)

  @garden_notes_bytes File.read!(Path.join(@root, @garden_notes))
  @garden_log_bytes File.read!(Path.join(@root, @garden_log))
  @work_notes_bytes File.read!(Path.join(@root, @work_notes))
  @work_ledger_bytes File.read!(Path.join(@root, @work_ledger))
  @program_bytes File.read!(Path.join(@root, @callable))
  @garden Jason.decode!(@garden_log_bytes)
  @work Jason.decode!(@work_ledger_bytes)

  @scopes [
    %{"id" => "personal", "label" => "My personal Groundward purchase"},
    %{"id" => "work", "label" => "Furnished work Groundward purchase"}
  ]

  @folders %{
    "personal" => {"personal", "My personal Folder", nil, ["garden"], []},
    "garden" => {"personal", "Garden Situationing", "personal", ["plans"], ["garden-notes"]},
    "plans" =>
      {"personal", "Garden observations", "garden", [],
       ["garden-log", "garden-bed-a", "garden-bed-b", "garden-meter"]},
    "work" => {"work", "Furnished work Folder", nil, ["accounting"], []},
    "accounting" =>
      {"work", "Accounting Laboring-ings", "work", ["records"], ["work-instructions"]},
    "records" =>
      {"work", "Ledger and receiving localities", "accounting", [],
       ["work-ledger", "work-line-1", "work-check", "hall-a-printer", "hall-c-printer"]}
  }

  def scopes, do: @scopes
  def scope?(name), do: Enum.any?(@scopes, &(&1["id"] == name))

  def folder(scope, id) do
    case Map.get(@folders, id) do
      {^scope, label, parent, folders, resources} ->
        %{
          "id" => id,
          "label" => label,
          "parent" => parent,
          "children" => Enum.map(folders, &folder_link/1) ++ Enum.map(resources, &resource_link/1)
        }

      _ ->
        nil
    end
  end

  def navigate(scope, current, id) when is_binary(id) do
    case Map.get(@folders, current) do
      {^scope, _label, parent, folders, _resources} ->
        if id in [current, parent | folders],
          do: {:ok, folder(scope, id)},
          else: {:error, :folder}

      _ ->
        {:error, :folder}
    end
  end

  def navigate(_scope, _current, _id), do: {:error, :folder}

  def select(scope, folder, id) do
    case Map.get(@folders, folder) do
      {^scope, _label, _parent, folders, resources} ->
        if id in [folder | folders ++ resources],
          do: {:ok, identity(id)},
          else: {:error, :resource}

      _ ->
        {:error, :resource}
    end
  end

  def read(%{"id" => id} = exact, turn) do
    with {_, kind, _, _, _, payload} <- descriptor(id),
         true <- exact == identity(id) do
      evaluate(kind, payload, turn)
    else
      _ -> {:error, :source}
    end
  end

  def read(_foreign, _turn), do: {:error, :source}

  @doc "An exact registered File that can be checked against an explicitly chosen local copy."
  def ordinary_file(%{"id" => id, "folder" => folder} = file)
      when id in ~w(garden-notes garden-log work-instructions work-ledger) do
    expected = identity(id)

    if Map.take(file, Map.keys(expected)) == expected do
      %{
        id: id,
        name: Path.basename(expected["source"]),
        revision: expected["revision"],
        folder: folder
      }
    end
  end

  def ordinary_file(_), do: nil

  defp identity(id) do
    {scope, kind, label, source, bytes, _} = descriptor(id)

    %{
      "id" => id,
      "kind" => kind,
      "label" => label,
      "source" => source,
      "revision" => "sha256:" <> Base.encode16(:crypto.hash(:sha256, bytes), case: :lower),
      "scope" => scope,
      "authority" =>
        if(scope == "personal",
          do: "Personal originating Standing",
          else: "Furnished work fixture authority"
        ),
      "audience" => "Only this signed private Human session"
    }
  end

  defp folder_link(id) do
    {_, label, _, _, _} = Map.fetch!(@folders, id)
    %{"id" => id, "label" => label, "kind" => "folder"}
  end

  defp resource_link(id), do: Map.take(identity(id), ~w(id label kind revision))

  defp evaluate("callable", input, turn) when is_integer(turn) do
    if turn in Program.turns() do
      observation = Program.observe(input, turn)

      {:ok,
       %{
         "input" => Map.put(input, "turn", turn),
         "output" => observation,
         "value" => observation["value"]
       }}
    else
      {:error, :turn}
    end
  end

  defp evaluate("record", record, _turn),
    do:
      {:ok,
       %{
         "input" => %{"record" => record["id"]},
         "output" => record,
         "value" => record["observed"]
       }}

  defp evaluate("text", bytes, _turn),
    do: {:ok, %{"input" => nil, "output" => bytes, "value" => nil}}

  defp evaluate("structured", data, _turn),
    do: {:ok, %{"input" => nil, "output" => data, "value" => nil}}

  defp evaluate("folder", catalogue, _turn),
    do: {:ok, %{"input" => %{"folder" => catalogue["id"]}, "output" => catalogue, "value" => nil}}

  defp evaluate("held-reference", _reference, _turn), do: {:error, :held_capability}

  defp descriptor(id) when is_map_key(@folders, id) do
    {scope, label, parent, folders, resources} = Map.fetch!(@folders, id)
    children = Enum.map(folders ++ resources, &identity/1)

    signed_members =
      Enum.map(children, fn member ->
        [member["id"], member["kind"], member["label"], member["source"], member["revision"]]
      end)

    manifest = Jason.encode!(["grounding-folder/1", scope, id, label, parent, signed_members])
    catalogue = %{"id" => id, "label" => label, "parent" => parent, "children" => children}
    {scope, "folder", label, @folder_manifest <> "#folder/" <> id, manifest, catalogue}
  end

  defp descriptor("garden-notes"),
    do:
      {"personal", "text", "Garden Notes", @garden_notes, @garden_notes_bytes,
       @garden_notes_bytes}

  defp descriptor("garden-log"),
    do:
      {"personal", "structured", "Garden observations File", @garden_log, @garden_log_bytes,
       @garden}

  defp descriptor("garden-bed-" <> _ = id),
    do: record("personal", @garden_log, @garden_log_bytes, @garden, id)

  defp descriptor("garden-meter"),
    do: callable("personal", "Garden Meter", @garden_log, @garden_log_bytes, @garden)

  defp descriptor("work-instructions"),
    do:
      {"work", "text", "Accounting Instructions", @work_notes, @work_notes_bytes,
       @work_notes_bytes}

  defp descriptor("work-ledger"),
    do: {"work", "structured", "Furnished Ledger File", @work_ledger, @work_ledger_bytes, @work}

  defp descriptor("work-line-1" = id),
    do: record("work", @work_ledger, @work_ledger_bytes, @work, id)

  defp descriptor("work-check"),
    do: callable("work", "Posted-entry comparison", @work_ledger, @work_ledger_bytes, @work)

  defp descriptor("hall-a-printer"), do: held("Printer in Hall A", "hall-a-printer")
  defp descriptor("hall-c-printer"), do: held("Printer in Hall C", "hall-c-printer")
  defp descriptor(_), do: nil

  defp record(scope, file, bytes, data, id) do
    case Enum.find(data["records"], &(&1["id"] == id)) do
      nil -> nil
      row -> {scope, "record", row["label"], file <> "#/records/id=" <> id, bytes, row}
    end
  end

  defp callable(scope, label, file, bytes, data),
    do:
      {scope, "callable", label, @callable <> " · " <> file <> "#/programInput",
       @program_bytes <> <<0>> <> bytes, data["programInput"]}

  defp held(label, id),
    do: {"work", "held-reference", label, "furnished-work-reference/" <> id, id, nil}
end
