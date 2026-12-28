alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGroundwardReciprocal,
  AtRestRoomingSurvey,
  AtRestRoomingSequence,
  AtRestScene,
  AtRestStandingGeometry,
  CardThreshold,
  EncompassingCards
}

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
reference = EncompassingCards.reference(sources)

charts = Map.new(~w(A B), &{&1, AtRestStandingGeometry.read(&1, reference.charts[&1].tenth)})
historical = charts["A"].groundward_reciprocal.historical_body
eye = charts["A"].groundward_reciprocal.symmetric_references.eye
plan = AtRestGroundwardReciprocal.survey(eye)
reciprocal = AtRestGroundwardReciprocal.roomings(plan)

assembly_source = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
assembly_path = Path.expand("../../../../../" <> assembly_source, __DIR__)
assembly = assembly_path |> File.read!() |> Jason.decode!()
stations = Enum.filter(assembly["assembly"]["ribbon"], &(&1["station"] in [24, 27, 30]))
[first, _, last] = stations
[x, _, z] = first["point"]
[sx, _, sz] = charts["A"].groundward_reciprocal.symmetric_references.seat
[x2, _, z2] = last["point"]
yaw = [2 * sx - x, Enum.at(first["point"], 1), 2 * sz - z]

yaw_miss =
  PublicSituationMachineTurnZero.Workshop.MaterialRibbon.norm(
    PublicSituationMachineTurnZero.Workshop.MaterialRibbon.sub(yaw, last["point"])
  )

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
  charts: charts,
  material_comparison: %{
    source: assembly_source <> "#/assembly/ribbon",
    sections: stations,
    plan_separation_about_h_from_positive_x:
      (:math.atan2(z2 - sz, x2 - sx) - :math.atan2(z - sz, x - sx)) * 180 / :math.pi(),
    plan_bearing_30_to_24_from_positive_x: :math.atan2(z - z2, x - x2) * 180 / :math.pi(),
    historical_yaw_of_24: yaw,
    mismatch_to_30: yaw_miss,
    installed_twist: nil
  },
  seated_rooming_routes: AtRestRoomingSequence.all(plan),
  seated_rooming_transitions: AtRestRoomingSequence.transitions(plan),
  reciprocal_roomings: reciprocal,
  door_height_trials:
    Enum.map(plan.doors, &AtRestGroundwardReciprocal.door_height_trial(plan, &1.door)),
  scissoring: AtRestGroundwardReciprocal.scissoring(reciprocal.adjustments),
  ordered_rooming_inverse:
    Map.new(plan.doors, fn row ->
      read = row.door |> CardThreshold.gallery_rotation() |> AtRestRoomingSurvey.read()
      {row.door, %{opening: read.opening, charts: read.charts}}
    end)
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
