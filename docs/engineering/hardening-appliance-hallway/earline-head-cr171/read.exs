# Run with mix run --no-start --no-compile from the sealed native checkout.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge, AtRestWedgingNeedle, CardThreshold, ClaspedSections,
  Computatorium, EmbodiedRegarding, ProjectioningManifold, ResponsiveApproach
}

refs = ProjectioningManifold.reliable()
seam = refs["seam"]
state = ResponsiveApproach.initial()

regard = fn yaw, pivot ->
  reading = %{state | yaw: yaw, human_pivot: pivot}
  %{
    yaw: yaw,
    upper_pivot: pivot,
    origin: ResponsiveApproach.origin(reading),
    seam: seam,
    projection: ResponsiveApproach.project(seam, reading),
    embodied: Map.take(EmbodiedRegarding.read(pivot, "monitorPlane", nil, "A"),
      ~w(eye light hips sacral))
  }
end

bearing = ResponsiveApproach.command(state, "roundabout", %{"delta" => 24})
returned = ResponsiveApproach.command(bearing, "roundabout", %{"delta" => -24})
selection = Enum.map_reduce(["ROOMING/06", "ROOMING/07", "ROOMING/06"], state, fn id, reading ->
  next = ResponsiveApproach.command(reading, "elect", %{"id" => id})
  {Map.take(next, [:selected, :phase, :locality, :human_pivot]), next}
end) |> elem(0)

source = CardThreshold.source()
projection = %{
  before: regard.(state.yaw, 0),
  across: regard.(bearing.yaw, 0),
  returned: regard.(returned.yaw, 0),
  upper_only: regard.(0, 24),
  command_return: Map.take(returned, [:yaw, :phase, :pointer, :locality]),
  selection: selection
}

value = %{
  regards: projection,
  gauge: AtRestTableGauge.gauge(),
  table: AtRestTableGauge.table(),
  table_marks: AtRestTableGauge.table_marks(),
  valve: ClaspedSections.valve(),
  seam: %{reliable: refs, threshold: source["seam"],
    wedging: AtRestWedgingNeedle.wedge(),
    working: Computatorium.reference().seam}
}

File.write!(System.fetch_env!("CR171_NATIVE_OUTPUT"), Jason.encode!(value, pretty: true))
