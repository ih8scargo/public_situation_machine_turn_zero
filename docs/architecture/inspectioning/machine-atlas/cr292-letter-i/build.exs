alias PublicSituationMachineTurnZero.Architecture.{
  AtRestStanchion,
  CardMotor,
  CardRelationings,
  InscriptionResolution
}

directory = __DIR__
charts = ~w(A B)
executable = "87f1b64ca8c815d47a05ee96cc87a687d4852159"
labels = ~w(ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINE)

cards =
  for ordinal <- 0..9 do
    faces =
      Map.new(charts, fn chart ->
        face = CardMotor.face(ordinal, chart)

        {chart,
         %{
           filing: Map.take(face, ~w(id title office standing source filing boundary)),
           reading: CardMotor.nav_regard(ordinal, chart)
         }}
      end)

    %{id: "card-#{ordinal}", ordinal: ordinal, label: Enum.at(labels, ordinal), charts: faces}
  end

bindings = Map.new(charts, &{&1, CardRelationings.square_office_binding(&1)})
relation_id = fn row -> "square-#{row.from}-to-#{row.toward}" end

relations =
  for {a, b} <- Enum.zip(bindings["A"].relations, bindings["B"].relations) do
    true = relation_id.(a) == relation_id.(b)

    %{
      id: relation_id.(a),
      charts: %{"A" => a, "B" => b},
      source: bindings["A"].source,
      mounting: bindings["A"].mounting,
      material_effect: bindings["A"].material_effect,
      classifications: [:registered_read_only, :unmounted]
    }
  end

cells =
  for card <- cards, relation <- relations, chart <- charts do
    %{
      id: "#{card.id}-#{chart}-#{relation.id}",
      card: card.id,
      chart: chart,
      relation: relation.id,
      applicability: :read_only_card_response,
      material_occurrence: nil,
      reason:
        "The binding is attached to every elected signed Card reply. It is a frame comparison."
    }
  end

letters = InscriptionResolution.letters()

letter_i =
  for %{"letter" => "I", "id" => id} <- letters do
    readings =
      Map.new(charts, fn chart ->
        card = CardMotor.face(9, chart)["id"]
        regard = AtRestStanchion.regard(%{chart: chart, card: card}, nil, nil, nil, nil, id)

        {chart,
         %{
           frame: regard.frame,
           line: regard.line,
           numerical: regard.numerical,
           cage: regard.cage,
           table: regard.table.frame,
           table_receiver: regard.table.receiver,
           mounted_receiver: regard.detent.mounted_receiver,
           material_effect: regard.material_effect,
           refusal: regard.refusal
         }}
      end)

    %{id: id, charts: readings}
  end

true = length(Enum.uniq_by(relations, & &1.id)) == 16
true = length(Enum.uniq_by(cells, & &1.id)) == 320
true = length(letters) == 25 and length(letter_i) == 4

for chart <- charts do
  intervals = Enum.map(cards, & &1.charts[chart].reading.interval)
  boundaries = Enum.uniq(List.flatten(intervals))
  true = length(boundaries) == 11
  true = Enum.all?(intervals, fn [a, b] -> abs(b - a - 0.60) < 1.0e-12 end)
  true = abs(List.last(boundaries) - hd(boundaries) - 6.0) < 1.0e-12
end

data = %{
  schema: "cr292-letter-i-atlas/1",
  executable: executable,
  evidence_scope: %{
    independent_whole_machine_denominator: nil,
    independent_whole_machine_denominator_reason:
      "The cross-office inventories have not been reconciled.",
    assessed: ["Card Rail", "ordered Square bindings", "native Horse Stanchion I leaves"],
    excluded_from_the_320_count: [
      "stored historical occurrences",
      "physical transfers",
      "TURN ONE and TURN TWO"
    ]
  },
  cards: cards,
  relations: relations,
  squares: Map.new(charts, &{&1, bindings[&1].squares}),
  candidate_cells: cells,
  inscription_count: length(letters),
  letter_i: letter_i,
  appointed_extent: %{expression: "1.10(1−1/√2)", float: 1.10 * (1 - 1 / :math.sqrt(2))}
}

# sort map keys so the generated files are stable across runtime versions
ordered = fn recur, term ->
  cond do
    is_map(term) ->
      term
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, value} -> {key, recur.(recur, value)} end)
      |> Jason.OrderedObject.new()

    is_list(term) ->
      Enum.map(term, &recur.(recur, &1))

    true ->
      term
  end
end

File.write!(
  Path.join(directory, "atlas.json"),
  Jason.encode!(ordered.(ordered, data), pretty: true) <> "\n"
)

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  HelicalNext
}

coil = HelicalNext.reference()
geometry_root = Path.expand("../../one-working-machine", directory)

geometry =
  geometry_root |> Path.join("fountain-geometry-sources.json") |> File.read!() |> Jason.decode!()

camera =
  geometry_root
  |> Path.join("fifteenth-contraption-authority.json")
  |> File.read!()
  |> Jason.decode!()

u13_charts =
  Map.new(charts, fn chart ->
    card = CardMotor.face(9, chart)["id"]

    center =
      AtRestStanchion.regard(
        %{chart: chart, card: card},
        nil,
        nil,
        nil,
        nil,
        "inscription-letter-13"
      ).projectioning_center

    sign = &CardRelationings.point(&1, chart)
    table = geometry["table"]
    [x, _, z] = table["center"]

    {chart,
     %{
       center: center,
       prepared_dial: Enum.map(0..16, &HelicalNext.regarding_station(coil, chart, &1)),
       camera_comparison: %{
         source:
           "fifteenth-contraption-authority.json#/camera · fountain-geometry-sources.json#/table",
         fixed_camera: sign.(camera["camera"]["origin"]),
         structural_table: sign.(table["center"]),
         finished_table: sign.([x, table["top"], z]),
         fixed_origin_aimed_tines: Enum.map(center.tines, &List.last(&1.endpoints)),
         obstruction_qualification: nil
       }
     }}
  end)

File.write!(
  Path.join(directory, "u13-replay.json"),
  Jason.encode!(ordered.(ordered, u13_charts), pretty: true) <> "\n"
)
