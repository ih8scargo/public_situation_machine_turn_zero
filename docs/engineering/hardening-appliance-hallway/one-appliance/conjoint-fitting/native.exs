alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestTableGauge,
  BoundedStageOne,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  OperativeAtRest,
  ProjectioningLaw,
  ResponsiveApproach,
  RoundaboutRegarding,
  SituatedCamera
}

build = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
stock = OperativeAtRest.prepare(build)
reference = Computatorium.reference()
phase = BoundedStageOne.phase_registration(stock.sources)
instrument = AtRestOnOn.instrument(stock.sources)
next = HelicalNext.reference()

comparisons =
  for chart <- ["A", "B"], into: %{} do
    roundabout = RoundaboutRegarding.read(next.roundabout, chart)
    helical = HelicalNext.regarding(next, chart)

    {chart,
     %{
       situated: SituatedCamera.read(reference, ResponsiveApproach.initial(), chart),
       junction: roundabout.junction,
       optical_step: helical.station_step,
       optical_first_two: Enum.take(helical.stations, 2)
     }}
  end

horn =
  Map.new(ProjectioningLaw.horn_trials(), fn {hand, trial} ->
    {Integer.to_string(hand), Enum.map([0, 4, 8], &Enum.at(trial.trace, &1))}
  end)

tamping = SituatedCamera.tamping_reference(%{}, stock.sources, nil)
{:ok, "tamp"} = SituatedCamera.tamping_step(tamping, "square", "away")
{:ok, "square"} = SituatedCamera.tamping_step(tamping, "tamp", "toward")
{:error, _} = SituatedCamera.tamping_step(tamping, "tamp", "away")

IO.puts(
  Jason.encode!(
    %{
      build: build,
      geometry: stock.scene.geometry_revision,
      bar_and_optics: instrument,
      frames: Map.take(FurnishingSurface.geometry(0), [:native_bar, :bar, :seam, :camera]),
      phase: phase,
      valve: Map.take(ClaspedSections.valve(), [:native_margin, :installed_actuation]),
      gauge: AtRestTableGauge.gauge(),
      chart_comparisons: comparisons,
      horn: horn,
      tamping: Map.take(tamping, [:here, :axis, :frames, :out_is_away])
    },
    pretty: true
  )
)
