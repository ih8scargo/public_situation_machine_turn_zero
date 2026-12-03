defmodule PublicSituationMachineTurnZero.Architecture.RoundaboutGallery do
  @moduledoc """
  Read-only bearings over the pinned Gallery. Physical and constitutional authority
  remains with the named records; the local classification has no material effect.
  """
  @root Path.expand("../../..", __DIR__)
  @index Path.join(@root, "priv/gallery/eleventh-roundabout.json")
  @cache {__MODULE__, :scoped_offices}
  @bearing [
    {"Workshop and activity", "activity"},
    {"Thing", "thing"},
    {"Constitutional office", "office"},
    {"Build round and commissioning", "round"},
    {"WHAT-FOR", "purpose"},
    {"Geometry and signed source chart", "geometry"},
    {"Storybooking and pose", "pose"},
    {"Coding, verification and refusal", "verification"},
    {"Historical antecedent and succession", "succession"}
  ]
  @page_size 10
  @constitutional_ledger "0c7ea82f9ac4413a1d29761fd0a0c8f8b7bd8935"

  def bearings, do: @bearing

  def initial do
    %{
      bearing: "activity",
      from: 0,
      through: length(data().occasions) - 1,
      query: "",
      related: nil,
      detail: nil,
      page: 1,
      comparison: false,
      history: []
    }
  end

  def filter(%{bearing: bearing, from: first, through: last, query: query} = state, filters) do
    maximum = length(data().occasions) - 1
    next_bearing = filters["bearing"]
    from = index(filters["from"], first, maximum)
    through = index(filters["through"], last, maximum)

    %{
      state
      | bearing: if(valid_bearing?(next_bearing), do: next_bearing, else: bearing),
        from: min(from, through),
        through: max(from, through),
        query: String.slice(filters["query"] || query, 0, 96),
        detail: nil,
        page: 1
    }
  end

  def select(state, id), do: %{state | detail: Enum.find(rows(state), &(&1.id == id))}

  def related(state, key, bearing) do
    if Map.has_key?(data().thing_names, key) and valid_bearing?(bearing) do
      previous = Map.take(state, [:detail, :bearing, :related, :query, :page, :from, :through])

      %{
        state
        | detail: nil,
          bearing: bearing,
          related: key,
          query: "",
          page: 1,
          history: Enum.take([previous | state.history], 12)
      }
    else
      state
    end
  end

  def discrete(state, value) do
    index = index(value, state.from, length(data().occasions) - 1)
    %{state | from: index, through: index, detail: nil, page: 1}
  end

  def clear_relation(state), do: %{state | related: nil, detail: nil, page: 1}

  def return(%{history: [previous | tail]} = state),
    do: state |> Map.merge(previous) |> Map.replace!(:history, tail)

  def return(state), do: %{state | detail: nil}
  def compare(state, enabled), do: %{state | comparison: enabled}
  def page(state, "next"), do: %{state | page: state.page + 1}
  def page(state, "previous"), do: %{state | page: max(1, state.page - 1)}
  def page(state, _), do: state

  def view(state) do
    source = data()
    all = rows(state)
    count = length(all)
    page = min(state.page, max(1, div(count + @page_size - 1, @page_size)))

    %{
      occasions: Enum.with_index(source.occasions),
      count: count,
      page: page,
      pages: max(1, div(count + @page_size - 1, @page_size)),
      rows: Enum.slice(all, (page - 1) * @page_size, @page_size),
      related: relationship_names(state.detail, source),
      related_name: Map.get(source.thing_names, state.related),
      prior: prior_occurrences(state.detail, source),
      from: Enum.at(source.occasions, state.from),
      through: Enum.at(source.occasions, state.through),
      census: source.census
    }
  end

  defp valid_bearing?(name), do: Enum.any?(@bearing, fn {_, key} -> key == name end)

  defp index(value, fallback, maximum) do
    case Integer.parse(value || "") do
      {number, ""} -> max(0, min(maximum, number))
      _ -> fallback
    end
  end

  defp rows(state) do
    data = data()
    needle = String.downcase(String.trim(state.query))

    for row <- Map.fetch!(data.bearings, state.bearing),
        row.start <= state.through and row.through >= state.from,
        !state.related or state.related in row.things,
        needle == "" or
          String.contains?(String.downcase(row.label <> " " <> row.summary), needle),
        do: row
  end

  defp relationship_names(nil, _), do: []

  defp relationship_names(row, source) do
    for key <- row.things, name = source.thing_names[key], do: {key, name}
  end

  defp prior_occurrences(nil, _source), do: []

  defp prior_occurrences(%{file: file, revision: revision}, source) do
    source.epochs
    |> Map.get(file, [])
    |> Enum.reject(&(&1.revision == revision))
    |> Enum.take(6)
  end

  defp data do
    case :persistent_term.get(@cache, nil) do
      nil ->
        value = load()
        :persistent_term.put(@cache, value)
        value

      value ->
        value
    end
  end

  defp load do
    index = read(@index)
    ledger = read(Path.join(@root, index["ledger"]))
    atlas = read(Path.join(@root, index["atlas"]))
    chronology = index["occasions"]
    maximum = length(chronology) - 1

    accounting_start =
      Enum.find_index(chronology, &(&1["revision"] == @constitutional_ledger)) || maximum

    thing_names =
      Map.new(ledger["thingRecords"], &{&1["thingKey"], &1["canonicalInscriptioning"]})

    renderable = MapSet.new(atlas["things"], & &1["id"])

    things =
      Enum.map(ledger["thingRecords"], fn row ->
        source = get_in(row, ["authoritativeSources", "pinned"]) || %{}
        key = row["thingKey"]

        row(row["id"], row["canonicalInscriptioning"], row["whatFor"],
          file: source["file"],
          revision: source["revision"],
          fragment: source["fragment"],
          standing: row["disposition"],
          kind: "Registered Thing · standing from architectural accounting",
          start: accounting_start,
          through: maximum,
          things: Enum.uniq([key | row["dependentThings"] || []]),
          renderable: if(MapSet.member?(renderable, key), do: key),
          office: row["constitutionalOffice"],
          geometry: row["geometricalForm"],
          provenance: source["repositoryDate"],
          source_kind: "Retained Thing source · assessed from architectural accounting"
        )
      end)

    relations =
      Enum.map(ledger["directedRelationRecords"], fn row ->
        source = row["source"] || %{}

        row(row["id"], row["from"] <> " → " <> row["toward"], row["directedOffice"],
          file: source["file"],
          revision: source["revision"],
          fragment: source["fragment"],
          standing: row["disposition"],
          kind: "Directed architectural Relationing",
          start: accounting_start,
          through: maximum,
          things: [row["from"], row["toward"]],
          geometry: row["dimensionalAndSignedCorrespondence"],
          office: row["finding"],
          provenance: source["repositoryDate"],
          source_kind: "Directed Relationing source · applicable scope recorded"
        )
      end)

    activities =
      Enum.map(index["workshops"], fn workshop ->
        historical = workshop["id"] == "eighth-ordinary"
        first_date = Enum.at(chronology, workshop["start"])["date"]

        row(workshop["id"], workshop["label"], workshop["purpose"],
          file: workshop["source"],
          revision: workshop["revision"],
          kind: if(historical, do: "Historical local PRETEND", else: "Retained Phoenix workshop"),
          start: if(historical, do: workshop["start"], else: maximum),
          through: workshop["through"],
          things: workshop["things"],
          route: workshop["path"],
          comparison: historical,
          standing:
            if(historical,
              do: "Eighth historical witness; no actual consequence",
              else: "Current readback of an earlier workshop"
            ),
          provenance: first_date,
          source_kind: "Pinned workshop source"
        )
      end)

    source_things =
      (things ++ relations ++ activities)
      |> Enum.group_by(& &1.file, & &1.things)
      |> Map.new(fn {path, related} -> {path, related |> Enum.concat() |> Enum.uniq()} end)

    artifacts =
      Enum.map(index["artifacts"], fn artifact ->
        file = artifact["path"]
        date = Enum.at(chronology, artifact["start"])["date"]

        row("#{artifact["start"]}:#{file}", artifact["label"], artifact["kind"],
          file: file,
          revision: artifact["revision"],
          blob: artifact["blob"],
          kind: artifact["kind"] <> " · Engineering classification",
          start: artifact["start"],
          through: artifact["through"],
          things: Map.get(source_things, file, []),
          standing: artifact["standing"],
          provenance: date
        )
      end)

    poses =
      Enum.map(atlas["poses"], fn pose ->
        row("pose:" <> pose["id"], pose["label"], pose["note"],
          file: index["atlas"],
          revision: index["baseline"],
          kind: "Pinned Engineering frozen pose",
          start: maximum,
          through: maximum,
          things: pose["spotlight"],
          renderable: List.first(pose["spotlight"]),
          provenance: List.last(chronology)["date"],
          source_kind: "Exact accepted pose table"
        )
      end)

    rounds =
      Enum.map(Enum.with_index(chronology), fn {event, occurrence} ->
        row(event["revision"], event["name"], event["inscription"],
          revision: event["revision"],
          kind: "Recorded build checkpoint",
          start: occurrence,
          through: occurrence,
          provenance: event["date"],
          source_kind: "Exact historical Git object"
        )
      end)

    epochs =
      Enum.reduce(artifacts, %{}, fn artifact, epochs ->
        Map.update(epochs, artifact.file, [artifact], &[artifact | &1])
      end)

    %{
      occasions: chronology,
      thing_names: thing_names,
      epochs: epochs,
      census: %{
        things: length(things),
        relations: length(relations),
        poses: length(poses),
        inherited: index["inheritedEntries"],
        variants: index["inheritedVariants"],
        paths: index["publicPaths"],
        epochs: length(artifacts)
      },
      bearings: %{
        "activity" => activities ++ kind(artifacts, ["Activity"]),
        "thing" => things,
        "office" => Enum.map(things, &%{&1 | summary: &1.office || &1.summary}),
        "round" => rounds,
        "purpose" => activities ++ things,
        "geometry" =>
          relations ++
            Enum.map(things, &%{&1 | summary: &1.geometry || &1.summary}) ++
            kind(artifacts, ["Numerical witness", "Plate", "Figure"]),
        "pose" => poses,
        "verification" => kind(artifacts, ["Verification", "Executable"]),
        "succession" => Enum.reverse(rounds) ++ Enum.filter(artifacts, &(&1.start < maximum))
      }
    }
  end

  defp kind(rows, kinds),
    do: Enum.filter(rows, fn row -> Enum.any?(kinds, &String.starts_with?(row.kind, &1)) end)

  defp read(path), do: path |> File.read!() |> Jason.decode!()

  defp row(id, label, summary, opts) do
    {office, office_scope} =
      case opts[:office] do
        %{"scopedOffice" => office, "scope" => scope} -> {office, scope}
        office -> {office, nil}
      end

    %{
      id: id,
      label: label || id,
      summary: summary || "",
      revision: opts[:revision],
      file: opts[:file],
      blob: opts[:blob],
      fragment: opts[:fragment],
      standing: opts[:standing],
      kind: opts[:kind],
      start: opts[:start],
      through: opts[:through],
      things: opts[:things] || [],
      renderable: opts[:renderable],
      office: office,
      office_scope: office_scope,
      geometry: opts[:geometry],
      comparison: opts[:comparison] == true,
      route: opts[:route],
      provenance: opts[:provenance],
      source_kind: opts[:source_kind] || "Exact public repository occurrence"
    }
  end
end
