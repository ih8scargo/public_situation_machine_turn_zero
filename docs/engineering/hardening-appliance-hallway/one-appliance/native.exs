alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestRecursive,
  AtRestScene,
  AtRestStringing,
  AtRestTableGauge,
  Bearingings,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  InscriptionResolution,
  ProjectioningManifold,
  SeventhReference,
  TraversalingPurchase,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.{
  LetterTransformInspection,
  MaterialRibbon,
  RoomFromHere,
  RoomRibbon
}

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
initial = CardMotor.initial()
geometry = Computatorium.native_world()
things = Map.new(scene.things, &{&1.id, &1})
recursive = AtRestRecursive.read(initial, things, nil)
letters = InscriptionResolution.letters()
cages = InscriptionResolution.curved_cages()
model = InscriptionResolution.model()
stock = Map.take(geometry["stock"], ~w(cb:table cb:seat cb:seat-back cb:square-axle cb:monitor cb:glass))
cells = CageCensus.inventory()
interfaces = cells |> Enum.flat_map(& &1["faces"]) |> Enum.group_by(& &1["interface"])
lookup = Map.new(cells, &{&1["id"], &1})
inverse = fn p -> p |> CardRelationings.point("B") |> CardRelationings.native_point("B") end

true = length(cells) == 512
true = Enum.count(interfaces, fn {_, v} -> length(v) == 2 end) == 1344
true = Enum.count(interfaces, fn {_, v} -> length(v) == 1 end) == 384
true = is_nil(CageCensus.resolve("EIGHT/8/0/0"))
true = Enum.all?(cells, fn c -> String.starts_with?(c["id"], "EIGHT/") and length(c["faces"]) == 6 end)

face_inverse =
  for {_key, faces} <- interfaces, face <- faces, point <- face["corners"], reduce: 0.0 do
    residual -> max(residual, MaterialRibbon.distance(point, inverse.(point)))
  end

true = face_inverse < 1.0e-9

for {_, [a, b]} <- interfaces do
  true = a["opposite"] == b["id"] and b["opposite"] == a["id"]
  true = a["origin"] == b["origin"]
  true = a["corners"] |> Enum.sort() == b["corners"] |> Enum.sort()
  true = MaterialRibbon.norm(MaterialRibbon.add(List.last(a["basis"]), List.last(b["basis"]))) < 1.0e-9
end

letter_rows =
  Enum.zip([letters, cages, model["letters"]])
  |> Enum.map(fn {letter, cage, drawing} ->
    true = letter["id"] == cage["id"] and letter["id"] == drawing["id"]
    true = letter["letter"] == drawing["letter"]
    native = cage["native"]
    projected = cage["projection"]
    true = native["centerline"] == projected["centerline"]
    true = Enum.all?(native["centerline"], fn p -> MaterialRibbon.distance(p, inverse.(p)) < 1.0e-9 end)
    %{
      id: letter["id"],
      ordinal: letter["index"],
      grapheme: letter["letter"],
      group: letter["word"],
      relations: drawing["relations"],
      source_register: cage["source"],
      allocation: cage["allocation"],
      interval: cage["interval"],
      source_purchases: Enum.map(letter["samples"], & &1["purchase"]),
      native: Map.take(native, ~w(from toward leadingToe trailingToe glyph)),
      centerline_in_letter_source_chart: native["centerline"],
      face_count: length(native["faces"])
    }
  end)

true = length(letter_rows) == 25
"THEPUBLICSITUATIONMACHINE" = Enum.map_join(letter_rows, & &1.grapheme)
[1, 25] = [hd(letter_rows).ordinal, List.last(letter_rows).ordinal]

[[low_x, low_y, low_z], [high_x, high_y, high_z]] = geometry["six"]
inside = fn [x, y, z] -> x > low_x and x < high_x and y > low_y and y < high_y and z > low_z and z < high_z end
six_cells = Enum.filter(cells, &inside.(&1["center"]))
216 = length(six_cells)
axial = VolumetricStanding.registration()
reference = ProjectioningManifold.reliable()
flats = AtRestTableGauge.flats()
[hinge, _] = reference["seam"]
axis_point = reference["guide"]["origin"]
sample = [4.0, 2.4, -2.0]
wrapped = RoomRibbon.rotate(MaterialRibbon.sub(sample, axis_point), [1, 0, 0], -:math.pi() / 2)
toward = MaterialRibbon.add(axis_point, wrapped)
round_trip = MaterialRibbon.add(axis_point, RoomRibbon.rotate(wrapped, [1, 0, 0], :math.pi() / 2))
true = MaterialRibbon.distance(sample, round_trip) < 1.0e-9
true = MaterialRibbon.distance(toward, [4, 1.4, -1]) < 1.0e-9
true = Enum.all?(flats.points, &(&1.residual < 1.0e-9))

{:error, unheld_draft} = FurnishingSurface.ordinary_draft(initial, %{"text" => "scope witness", "turn" => "0"})
{:error, stale_draft} = FurnishingSurface.draft(initial, %{"holding" => "scope witness", "text" => "scope witness", "turn" => "-1"})
{:error, open_refusal} = TraversalingPurchase.open(initial, %{"id" => "scope witness", "preceding" => -1, "holding" => "scope witness"})
{:error, :unit_letter_puffing_acceptance_unbound} = LetterTransformInspection.change(LetterTransformInspection.new(), :puff)

room = RoomFromHere.model(RoomFromHere.new())
r = LetterTransformInspection.record(room, LetterTransformInspection.new())
janusite = MaterialRibbon.prism("native-source-inspection", MaterialRibbon.triangle(0, :outgoing), 0.04)
seventh = SeventhReference.registered_zero(initial)

instance_summary = fn object ->
  %{id: object.id, label: object.label, source: object.source, standing: object.standing,
    origin: object.origin, kinds: Enum.frequencies_by(object.shapes, & &1.kind),
    registration_keys: Map.keys(object.registration) |> Enum.sort()}
end

result = %{
  geometry_revision: scene.geometry_revision,
  world: Map.take(geometry, ~w(eight six fixed)),
  stock: stock,
  native_chart: CardRelationings.source()["chart"],
  zeroeth: %{a: Bearingings.zeroeth("A"), b: Bearingings.zeroeth("B")},
  native_eyes: shell.wedging_needle.optics,
  doors: shell.theatre.doors,
  EIGHT: %{cells: Enum.map(cells, &Map.take(&1, ~w(id indices center frameB))),
     stats: CageCensus.summary(), keyed_pairs: map_size(lookup), maximum_face_inverse_error: face_inverse},
  SIX: Enum.map(six_cells, & &1["id"]),
  letters: %{cages: letter_rows, model_source: model["source"], twist: model["twist"],
      order: model["relations"], outside_unit_address: CageCensus.resolve("EIGHT/8/0/0"),
      normalized_road: InscriptionResolution.road_identity(), unit_letter_transform_keys: Map.keys(r) |> Enum.sort(),
      original_R_source: Map.take(r, [:issuing, :Regarding, :Door, :material_pose]),
      R_transform: Map.take(r, [:toe, :source_identity, :inscription_source, :allocation, :contract, :gate, :rays])},
  shell_packet_keys: Map.keys(shell) |> Enum.sort(),
  shell_thing_ids: Map.keys(shell.things) |> Enum.sort(),
  native_things: Enum.map(scene.things, instance_summary),
  ordinary_recursive_keys: Map.keys(recursive) |> Enum.sort(),
  ordinary_material: Map.take(recursive.material, [:eligible, :draft_revision, :draft_source, :turn, :section, :acquired]),
  table: AtRestTableGauge.table(),
  paired_flats: %{source: reference, common_edge_start: hinge, points: flats.points,
      invertible_trial: %{a_from: sample, a_toward: toward, a_return: round_trip, b_pair: Enum.map([sample,toward], &CardRelationings.point(&1,"B"))}},
  rail: shell.line,
  upper_join: Computatorium.ninth_join(),
  perch: Map.take(shell.perch, [:source, :origin, :readable, :aperture, :eighth, :reciprocal]),
  groundward_cylinder: Map.take(axial["landinging"], ~w(lowerThreshold mountedGroundwardBinding)),
  SIX_rings: Map.take(axial["landinging"], ~w(source base top axisA axisB diameter height post postOffset tangencies)),
  crossing: axial["crossing"], axle: axial["axial"],
  seventh: Map.new(seventh, fn {view, data} -> {view, data.zero} end),
  needle: shell.wedging_needle.needle,
  prepared_pocket: hd(CardThreshold.source()["pockets"]) |> Map.take(~w(key center basis footprint)),
  janusite: Map.take(janusite, [:points, :area, :thickness, :hinge, :normal, :status, :source]),
  scoped_refusals: %{no_ordinary_draft: unheld_draft, stale_unheld_furnishing: stale_draft,
    wrong_turn: open_refusal, trial_R_puff: :unit_letter_puffing_acceptance_unbound}
}
true = not AtRestStringing.authorized?(initial, nil)

IO.puts(Jason.encode!(result))
