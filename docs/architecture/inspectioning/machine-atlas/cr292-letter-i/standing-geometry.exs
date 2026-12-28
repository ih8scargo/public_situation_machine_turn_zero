alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStandingGeometry,
  EncompassingCards
}

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
reference = EncompassingCards.reference(sources)

archive_path = Path.expand("../third/human/body-witness.json", __DIR__)
archive = archive_path |> File.read!() |> Jason.decode!()
current = AtRestStandingGeometry.read("A", reference.charts["A"].tenth).body.points
landmarks = archive["landmarks"]

historical = %{
  source: "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json",
  provenance: archive["sourceSHA256"],
  scope: archive["scope"],
  count: map_size(landmarks),
  reciprocal_count: map_size(archive["reciprocalLandmarks"]),
  relation: "Archived 180-degree yaw about the same Seat",
  point_association: nil,
  landmarks:
    Map.new(landmarks, fn {id, coordinate} ->
      {id,
       %{
         archived_native: coordinate,
         archived_yaw: archive["reciprocalLandmarks"][id],
         exact_coordinate_candidates:
           for(point <- current, point.native == coordinate, do: point.id),
         registered_current_identity: nil
       }}
    end)
}

data = %{
  scope: "Scoped Body and existing TWO–FIVE–TENTH readbacks",
  historical_body: historical,
  trigger: "at-rest-encompassing-read · recognized owner, signed Card TWO, FIVE or NINE",
  independent_actuarial: %{
    source:
      "54afa481a6b149b140632a47db18a5ed8d7311e4:docs/architecture/inspectioning/machine-atlas/cr290/general-geometry/actuarial.json",
    occurrence_rows: 29,
    executive_sample_rows: 12,
    body_bijection: nil,
    nil_joins: ~w(ALCOVE GLASS POINTING-BAR JOINED-I COB-RAIL)
  },
  charts: Map.new(~w(A B), &{&1, AtRestStandingGeometry.read(&1, reference.charts[&1].tenth)})
}

order = fn rec, value ->
  cond do
    is_map(value) ->
      value
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, v} -> {key, rec.(rec, v)} end)
      |> Jason.OrderedObject.new()

    is_list(value) ->
      Enum.map(value, &rec.(rec, &1))

    true ->
      value
  end
end

File.write!(
  Path.join(__DIR__, "standing-geometry.json"),
  Jason.encode!(order.(order, data), pretty: true) <> "\n"
)
