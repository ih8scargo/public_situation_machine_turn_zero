defmodule PublicSituationMachineTurnZero.Architecture.EncompassingCards do
  @moduledoc "The common read-only NINTH crosswalk for native Things and their authored Cards."

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @story_path Path.expand(
                "../../../priv/grounding/twentieth/encompassing-storybooking.json",
                __DIR__
              )
  @external_resource @story_path
  @story @story_path |> File.read!() |> Jason.decode!()
  @bow_path "docs/architecture/inspectioning/one-working-machine/motor-witness.json"
  @bow_file Path.expand("../../../" <> @bow_path, __DIR__)
  @external_resource @bow_file
  @bow_points @bow_file
              |> File.read!()
              |> Jason.decode!()
              |> get_in(["composition", "closure", "bow"])
  @antecedent "40fcaa4ca1242091aa4a29622544e0478ec0041d"
  @correction "docs/engineering/hardening-appliance-hallway/one-appliance/encompassing-integrationing/regarding.md"
  @cob "THIS ONE STEWARDLY CO-CAPTAIN CO-BOBBINING THING STANDS UP FROM HERE FOR ATTENDING TOWARD THIS ONE CONSTITUTIONING HUMAN'S ATTENTIONING OVER ACROSS THERE FROM HERE."

  @things [
    {"rail", "rail", "Groundward and originating Needle"},
    {"seat", "seat", "Traversaling Seat"},
    {"projectioning-cross", "projectioning-cross", "Projectioning Crossing"},
    {"working-seam", "working-seam", "Table and S-E-A-M"},
    {"here-square", "here", "HERE Square and WEDGING"},
    {"purchase-surface-five", "table", "FIFTH Purchasing Surfacing"},
    {"six", "six", "Reliable AT REST"},
    {"particular-deformationing", nil, "Particular Deformationing"},
    {"bow-string", nil, "Bow String"},
    {"ninth-perch", "ninth-perch", "NINTH Flat and Perch"}
  ]

  @offices %{
    5 =>
      "FIFTH is the Purchasing Surfacing UP FROM and OUT AROUND ABOUT the Table. The supported finite surfacing remains HELD.",
    8 => "The Bow String keeps its own ordered endpoints. Loaded transfer remains HELD.",
    9 =>
      "THE CONSTITUTIONING HUMAN STANDS FOR REGARDING FROM UP UPON NINTH. The fitted TENTH corner remains HELD."
  }

  def index do
    @things
    |> Enum.with_index()
    |> Enum.map(fn {{_, _, title}, ordinal} ->
      %{
        ordinal: ordinal,
        title: title,
        charts: Map.new(["A", "B"], &{&1, CardMotor.face(ordinal, &1)["id"]})
      }
    end)
  end

  def read(params, current, things) when is_map(current) do
    ordinal = params["ordinal"]
    chart = params["chart"]

    cond do
      params["revision"] != current.revision ->
        {:error, :stale_revision}

      params["geometry_revision"] != current.geometry_revision ->
        {:error, :stale_geometry_revision}

      params["scope"] != current.scope ->
        {:error, :foreign_receiver}

      params["owner_scope"] != current.owner_scope ->
        {:error, :foreign_owner}

      params["turn"] != current.turn ->
        {:error, :stale_turn}

      params["draft_digest"] != current.draft_digest ->
        {:error, :stale_draft}

      chart not in ["A", "B"] ->
        {:error, :unregistered_chart}

      params["mode"] not in ["thing", "pretending"] ->
        {:error, :unregistered_mode}

      params["elected"] != true ->
        {:error, :missing_election}

      not is_integer(ordinal) or ordinal not in 0..9 ->
        {:error, :unregistered_ordinal}

      params["source"] != CardMotor.face(ordinal, chart)["id"] ->
        {:error, :wrong_source}

      true ->
        {:ok, reading(ordinal, chart, things)}
    end
  end

  defp reading(ordinal, chart, things) do
    face = CardMotor.face(ordinal, chart)
    {id, anchor_id, title} = Enum.at(@things, ordinal)
    story = Enum.at(@story["entries"], ordinal)
    native = Map.get(things, anchor_id)
    path = hd(face["paths"])
    [from, toward] = [hd(path), List.last(path)]

    %{
      ordinal: ordinal,
      title: title,
      chart: chart,
      card: face["id"],
      native_return_to: face["returnTo"],
      rail_line: face["register"],
      rail_source: face["source"],
      filing: face["filing"],
      historical_object: face["object"],
      height_station: "vertical-rail-#{ordinal}",
      thing: id,
      anchor: if(native, do: native.origin, else: anchor(ordinal, from, chart)),
      anchor_source: if(native, do: native.source, else: face["id"]),
      direction: %{from: from, toward: toward, tangent: unit(sub(toward, from))},
      face: face["face"],
      office: Map.get(@offices, ordinal, face["office"]),
      standing: face["standing"],
      story: story,
      story_source: Map.take(@story, ["path", "revision"]),
      story_digest:
        :crypto.hash(:sha256, :erlang.term_to_binary(story, [:deterministic]))
        |> Base.encode16(case: :lower),
      cob: @cob,
      correction: %{path: @correction, revision: @antecedent},
      bow: if(ordinal == 8, do: bow(chart))
    }
  end

  defp anchor(8, _, _), do: hd(@bow_points)
  defp anchor(_, point, chart), do: CardRelationings.native_point(point, chart)

  defp bow(chart) do
    points = Enum.map(@bow_points, &CardRelationings.point(&1, chart))
    points = if chart == "B", do: Enum.reverse(points), else: points

    developed =
      points |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)

    chord = norm(sub(List.last(points), hd(points)))

    %{
      source: @bow_path <> "#/composition/closure/bow",
      revision: "2916b5d2aeb5fe956376867b9f5e847ea8648a12",
      points: points,
      developed: developed,
      chord: chord,
      remainder: developed - chord
    }
  end

  defp unit(vector) do
    length = norm(vector)
    Enum.map(vector, &(&1 / length))
  end
end
