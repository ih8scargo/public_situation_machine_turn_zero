# Read-only export. Run on the exact CR-166 Marble seal.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestNativeIII,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  HelicalNext,
  InscriptionResolution,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance

{out, 0} = System.cmd("git", ["rev-parse", "HEAD"])
ref = String.trim(out)
true = ref == "b97e6730c5febbf6179318cc4e7e4c1e5b199d40"
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
cards = CardMotor.initial()
helix = HelicalNext.reference()

context =
  BoundedStageOne.context(ref, scene.geometry_revision, "cr167-signed-read", %{turn: 0}, cards)

conjoint =
  AtRestConjoint.read(cards, sources, "A", %{folder: nil, file: nil}, helix, context)

roomings =
  Enum.map(ResponsiveApproach.source()["doors"], fn %{"id" => id} ->
    room = ResponsiveApproach.rooming(id)
    rotation = CardThreshold.gallery_rotation(id)

    %{
      survey:
        Map.take(room, ~w(id bearing threshold first points floor thresholdSource floorSource)),
      pocket: Map.take(hd(rotation.pockets), [:antecedent, :center, :pretend]),
      door: Map.take(rotation, [:door_source, :pretend, :mounted, :signed_axis, :pivot])
    }
  end)

pane_study = Enum.find(conjoint.axle_regarding.studies, &(&1.id == "03"))
pane = Map.take(pane_study.evidence, [:source, :monitor, :aperture, :seat_back, :incidence])
j = JanusiteInheritance.model(JanusiteInheritance.new())
r = hd(j.letters)
guide = hd(j.guide_rail)
r_guide = Enum.at(j.guide_rail, 2)
medium = TraversalingPurchase.medium()
reference = Computatorium.reference()
bar = AtRestOnOn.instrument(sources)

bar_states =
  for station <- -1..1 do
    state =
      ResponsiveApproach.command(ResponsiveApproach.initial(), "bar-regarding", %{
        "station" => to_string(station)
      })

    reading = TransverseRegarding.move_section(reference, state, reference.seam)
    Map.put(reading, :station, station)
  end

sweep = %{"token" => "current", "face" => "A", "from" => [300, 60], "toward" => [302, 120]}
# Inert controls with no registered cards/owner; no admitted writer can be called.
{:error, no_lock} = AtRestRestep.sweep(nil, cards, nil, nil, sweep)
lock = %{token: "current", command: %{}, pending: nil}
{:error, wrong_face} = AtRestRestep.sweep(nil, cards, nil, lock, %{sweep | "face" => "B"})
{:error, stale} = AtRestRestep.sweep(nil, cards, nil, lock, %{sweep | "token" => "stale"})
{:error, no_source} = AtRestRestep.lock(nil, cards, nil)
empty = AtRestRestep.read(cards, nil, nil)
true = empty.prepared == nil and empty.token == nil and empty.acquired == nil

u13 = ProjectioningLaw.u13(InscriptionResolution.letters())

put_chart = fn chart ->
  reading = u13.charts[chart]
  Map.take(reading, [:center, :tines, :course, :mounting, :zeroeth])
end

IO.puts(
  Jason.encode!(%{
    build: ref,
    geometry_revision: scene.geometry_revision,
    body: Map.take(medium, ~w(zero seat sacral hips bearing eye groundward)),
    prepared_helix: Map.take(helix, [:eye, :seat, :opening, :stations, :gauge_station_binding]),
    cylinder: Map.take(ResponsiveApproach.source()["cylinder"], ~w(id threshold points source)),
    roomings: roomings,
    four: Map.take(ProjectioningManifold.reliable(), ~w(here monitor staging seam guide)),
    aperture: pane,
    bar: bar.bar,
    bar_states: bar_states,
    u13: %{a: put_chart.("A"), b: put_chart.("B")},
    native_civic:
      Enum.map(InscriptionResolution.letters(), &Map.take(&1, ~w(id word letter index))),
    specimen: %{
      id: r.id,
      toes: Enum.map(r.toes, &Map.take(&1, [:point, :address])),
      loop_stitch: r.loop.stitch,
      guide: r_guide,
      rail_start: guide,
      source_equal: j.source_line.points == j.cob_course.points
    },
    guard: %{
      accepted_shape: AtRestRestep.upper_sweep?([300, 60], [302, 120]),
      short: AtRestRestep.upper_sweep?([300, 60], [300, 91]),
      horizontal: AtRestRestep.upper_sweep?([300, 60], [350, 109]),
      below_band: AtRestRestep.upper_sweep?([300, 109], [300, 175]),
      no_lock: no_lock,
      stale: stale,
      wrong_face: wrong_face,
      no_source: no_source,
      locative: AtRestNativeIII.locative_receipts(cards),
      synthetic_release: AtRestRestep.synthetic?(),
      turn: TheatreStanding.current_turn(cards)
    },
    chart_probe:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B"))
  })
)
