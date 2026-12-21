alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection, AtRestConjoint, AtRestFootings, AtRestScene, AtRestTableGauge, BoundedStageOne,
  CardMotor, CardRelationings, CollarRegistration, ConstitutionalAlignment, FurnishingSurface, CardThreshold, EmbodiedRegarding, HelicalNext,
  InscriptionResolution, NinthPerch, ProjectioningLaw, TheatreStanding, TwoZeroLocalities
}
alias PublicSituationMachineTurnZero.Floatationing.Diorama
alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, LayeringZero, SnailBody}

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
context = BoundedStageOne.context(build, scene.geometry_revision, "fixture", %{turn: 0}, cards)
groundward = %{folder: %{"id" => "synthetic-plate-root", "label" => "Synthetic Grounding Folder"}, file: nil}
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
{output, export} = case System.argv() do
  [path] -> {path, nil}
  [path, source] -> {path, source |> File.read!() |> Jason.decode!()}
end

charts = for chart <- ~w(A B), into: %{} do
  reading = AtRestConjoint.read(cards, sources, chart, groundward, basis, context)
  packet = reading[:tupleship]
  exported = export && export["charts"][chart]
  center = packet && packet[:center]
  checks = if exported do
    %{build: build == export["build"],
      payload: Jason.decode!(Jason.encode!(packet)) == exported,
      separate_door: is_nil(get_in(packet, [:elevator, :paired_door])),
      reciprocal_grant: is_nil(get_in(packet, [:pathway, :separately_consented_return]))}
  end
  center_checks = if exported && exported["center"] do
    %{
      build: build == export["build"],
      center: Jason.decode!(Jason.encode!(center)) == exported["center"],
      zeros: Jason.decode!(Jason.encode!(packet.zeros)) == exported["inherited_zeros"],
      context: Jason.decode!(Jason.encode!(Map.take(packet.state, [:build, :turn, :geometry_revision, :card]))) == exported["context"],
      door_source_retained: (packet.gallery.address == exported["surveyed_door"]) && is_nil(center.bound_door)
    }
  end
  collar = CollarRegistration.prospective(FurnishingSurface.ordinary_proposal(cards),
    ConstitutionalAlignment.read(cards, chart), chart)
  selected = Map.take(reading, [:conjoint_zero, :ray_line, :oag_regarding])
  {chart, Map.merge(selected, %{
    exact_carryover_check: if(center, do: nil, else: checks),
    collar: Map.take(collar, ~w(cupToCollar valve xtTowardYt ytToXt)),
    computering: TwoZeroLocalities.read("computering", chart, cards),
    ordinary_groundward: groundward,
    surveyed_fixture_door: exported && exported["surveyed_door"],
    exact_center_check: center_checks,
    integrated_center: if(chart == "B", do: center),
    candidate_fields: Map.keys(reading) |> Enum.sort(),
    station: HelicalNext.regarding_station(basis, chart, 0),
    next_station: HelicalNext.regarding_station(basis, chart, 1),
    invalid_station: HelicalNext.regarding_station(basis, chart, -1),
    after_prepared_interval: HelicalNext.regarding_station(basis, chart, 17),
    grounded_center: CardRelationings.point(basis.groundward["center"], chart),
    human_center: CardRelationings.point(body["eye"]["origin"], chart)
  })}
end

{:ok, marks} = AtRestTableGauge.table_reference(cards, "table-left", "table-right")
footings = AtRestFootings.read(cards)
trials = for n <- [1, 2] do
  trial = GeometryExploration.coil(n)
  Map.take(trial, [:id, :frame, :entrance, :sections, :width, :thickness, :material_length, :minimum_center_height])
end
layer = LayeringZero.model()
coil = Enum.find(layer.pieces, &(&1.id == "snail:coil")).paths |> hd()
bunting = Diorama.build().bunting
cages = for cage <- InscriptionResolution.curved_cages() do
  Map.take(cage, ~w(id letter index word interval source))
  |> Map.put("glyph", cage["native"]["glyph"])
  |> Map.put("source_centerline", cage["native"]["centerline"])
end
phase = BoundedStageOne.phase_registration(sources)
request = for {k, v} <- context, into: %{}, do: {Atom.to_string(k), v}
request = Map.merge(request, %{"chart" => "B", "source" => phase.source, "action" => "pending"})
{:ok, pending} = BoundedStageOne.read(request, context, %{phase: phase})
# Compare three disjoint local read contexts without issuing a location or material grant.
checks = for {name, key, value} <- [
  {"independent owner", :owner_scope, "different synthetic owner"},
  {"stale geometry", :geometry_revision, "earlier synthetic geometry"},
  {"stale turn", :turn, 1}
], into: %{} do
  {:error, reason} = BoundedStageOne.read(request, Map.put(context, key, value), %{phase: phase})
  {name, reason}
end
report = %{
  quadrangling: Map.take(ProjectioningLaw.read(%{opened_yt_toward_yt: nil}), [:opening, :half_turn, :gallery]),
  authority_read: %{positive: Map.take(pending, [:phase,:turn,:opened]), refused: checks},
  bodily_section: AtRestBodilySection.read(),
  build: build,
  charts: charts,
  grounded_frame: basis.groundward,
  body: Map.take(body, ~w(eye light seat sacral)),
  voicing: hd(CardThreshold.source()["paths"]["c-voice"]),
  native_arc: SnailBody.reference_arc(),
  placed_coil: coil,
  held_table_marks: marks,
  gauge: AtRestTableGauge.gauge(),
  ninth: Map.take(NinthPerch.read(), [:readable, :origin, :reciprocal]),
  footings: %{trials: trials, interference: footings.interference, acquired: Enum.map(footings.footings, & &1.acquired)},
  bunting: Map.take(bunting, [:curvature, :stations, :upward, :return]),
  cages: cages,
  turn: get_in(TheatreStanding.current_turn(cards), ["index"]) || 0
}
File.write!(output, Jason.encode!(report))
