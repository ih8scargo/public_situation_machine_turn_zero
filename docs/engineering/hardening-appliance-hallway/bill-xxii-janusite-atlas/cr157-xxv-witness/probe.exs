alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestScene, BoundedStageOne, CardMotor, CardRelationings,
  CardThreshold, EmbodiedRegarding, HelicalNext, InscriptionResolution, NinthPerch, ProjectioningManifold,
  ResponsiveApproach, TheatreStanding
}
alias PublicSituationMachineTurnZero.Workshop.{LayeringZero, SnailBody, StringRibbonGeometry}

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(revision)
cards = CardMotor.initial()
scene = AtRestScene.read()
objects = Map.new(scene.things, &{&1.id, &1})
context = BoundedStageOne.context(build, scene.geometry_revision, "synthetic-holding", %{turn: 0}, cards)
groundward = %{folder: %{"id" => "synthetic-plate-root", "label" => "Synthetic Grounding Folder"}, file: nil}

readings = for chart <- ~w(A B), into: %{} do
  r = AtRestConjoint.read(cards, objects, chart, groundward, HelicalNext.reference(), context)
  fixed = Map.take(r, [:ray_line, :phase, :material, :conjoint_zero, :caging_passage, :indexing, :string_regarding])
  additions = Map.take(r, [:tupleship_regarding, :tuple_ship_regarding, :readiness_regarding,
                          :readiness, :crystal_regarding, :composition_regarding, :tupleship_readiness])
  {chart, Map.merge(fixed, additions) |> Map.put(:available_keys, Map.keys(r) |> Enum.sort())}
end

faces = for i <- 0..9 do
  %{
    ordinal: i,
    chart_a: Map.update!(Map.take(CardMotor.face(i, "A"), ~w(id ordinal paths)), "paths", &hd/1),
    chart_b: Map.update!(Map.take(CardMotor.face(i, "B"), ~w(id ordinal paths)), "paths", &hd/1),
    b_signed_path: Enum.map(hd(CardMotor.face(i, "B")["paths"]), &CardRelationings.point(&1, "B")),
    moves_a: Enum.map(CardMotor.regarding_controls(i, "A").moves, & &1.operation),
    moves_b: Enum.map(CardMotor.regarding_controls(i, "B").moves, & &1.operation)
  }
end

cages = Enum.map(InscriptionResolution.curved_cages(), fn cage ->
  refs = Enum.into(~w(native projection), %{}, fn key ->
    form = cage[key]
    {key, Map.take(form, ~w(from toward centerline materialFace glyph))}
  end)
  Map.merge(Map.take(cage, ~w(id letter word index interval source allocation)), refs)
end)

arc = SnailBody.reference_arc()
perch = NinthPerch.read()
pose = ResponsiveApproach.initial()
pivot = ResponsiveApproach.command(pose, "pivot-human", %{"delta" => 24})
embodied = for p <- [pose, pivot] do
  r = EmbodiedRegarding.read(p.human_pivot, p.seated_plane, nil, "A")
  Map.take(r, ~w(eye light mouth voicing seat sacral))
end
coil = Enum.find(LayeringZero.model().pieces, &(&1.id == "snail:coil")).paths |> hd()
workshop = StringRibbonGeometry.pocketing()
front_back = StringRibbonGeometry.faces(%{id: "pocketing", trace: workshop}, "flat") |> Enum.at(144)
doors = Enum.map(ResponsiveApproach.source()["doors"], &Map.take(&1, ~w(id threshold source points bearing)))
turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0
prepared = for chart <- ~w(A B), into: %{} do
  {chart, Enum.map([-1, 0, 1, 145], &HelicalNext.regarding_station(HelicalNext.reference(), chart, &1))}
end
reliable = ProjectioningManifold.reliable()
references = Map.take(reliable, ~w(here monitor seam))

# These are deterministic read-contract unit inputs. No session or grant is created.
phase = BoundedStageOne.phase_registration(objects)
declared = for {key, value} <- context, into: %{}, do: {Atom.to_string(key), value}
ordinary = Map.merge(declared, %{"source" => phase.source, "chart" => "B", "action" => "pending"})
{:ok, accepted} = BoundedStageOne.read(ordinary, context, %{phase: phase})
refused =
  for {label, key, value} <- [
        {"foreign fixture", :owner_scope, "independent synthetic standing"},
        {"older build", :revision, "prior revision"},
        {"older geometry", :geometry_revision, "prior geometry"},
        {"older draft", :draft_digest, "prior draft"},
        {"different turn", :turn, 1}
      ], into: %{} do
    {:error, reason} = BoundedStageOne.read(ordinary, Map.put(context, key, value), %{phase: phase})
    {label, reason}
  end
{:error, wrong_source} = BoundedStageOne.read(Map.put(ordinary, "source", "other comparison"), context, %{phase: phase})


[path] = System.argv()
File.write!(path, Jason.encode!(%{
  build: build, geometry_revision: scene.geometry_revision,
  readings: readings, ordinary_read_contract: %{
    phase: Map.take(accepted, [:phase, :opened, :turn]), refused: Map.put(refused, "wrong source", wrong_source)
  }, initial: %{turn: turn, sequence: cards["sequence"], selected_card: cards["ordinal"]},
  card_faces: faces, cages: cages, cage_refusal: InscriptionResolution.curved_cage("not-a-cage"),
  human_pivots: [pose.human_pivot, pivot.human_pivot], body: embodied,
  voicing: hd(CardThreshold.source()["paths"]["c-voice"]),
  flat: Map.take(perch, [:readable, :reciprocal, :origin, :ancestry, :aperture]),
  doors: doors, arc: arc, placed_coil: coil, native_station_previews: prepared, separate_flat_references: references,
  workshop_station_144: Enum.at(workshop, 144), same_sheet: Map.take(front_back, [:world, :back_world])
}))
