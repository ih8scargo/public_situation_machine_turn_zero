defmodule PublicSituationMachineTurnZero.Architecture.ReciprocalBearings do
  @moduledoc """
  Read-only NINTH comparison. Keep the World, A04 and Snail frames distinct.
  A reciprocal chart expresses the same occurrence, never a second authority.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFootings,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    RoundaboutRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop
  alias Workshop.{Calibration, CubicalConstruction}
  import Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  def valid?(nil), do: true

  def valid?(%{"line" => line, "from" => "computatorium/0/0", "table" => "table"} = request)
      when map_size(request) == 3 and line in ~w(actual pretend),
      do: true

  def valid?(_), do: false

  def out do
    [lower, _, upper | _] = hd(Computatorium.world_paths())
    [lower, upper]
  end

  # Measures are signed on the original World axes, including in Chart B.
  def measure(from, toward, chart) do
    [x, y, z] = delta = sub(toward, from)
    run = :math.sqrt(x * x + z * z)

    %{
      from: CardRelationings.point(from, chart),
      toward: CardRelationings.point(toward, chart),
      vector: ClaspedSections.vector(delta, chart),
      world: delta,
      run: run,
      rise: y,
      extent: norm(delta),
      elevation: degrees(y, run),
      azimuth: degrees(z, x)
    }
  end

  defp degrees(a, b), do: :math.atan2(a, b) * 180 / :math.pi()

  defp workshop do
    registry = Calibration.registry(Calibration.new(), Workshop.new())
    two = Enum.find(registry["items"], &(&1["id"] == "camera-two"))
    six = CubicalConstruction.gauge("SIX")
    four = CubicalConstruction.gauge("FOUR")

    %{
      frame: six.frame,
      six: six.candidate,
      four: four.candidate,
      two: Map.take(two, ~w(id points kind)),
      source_to_cubical: six.source_to_cubical,
      interpolation_formula: six.interpolation_formula
    }
  end

  def attach(reading, %{"line" => line}, sources, helix, cards) do
    chart = reading.chart
    point = &CardRelationings.point(&1, chart)
    path = &Enum.map(&1, point)
    shapes = fn id -> Enum.map(sources[id].shapes, &path.(&1.points)) end
    [lower, upper] = out()
    course = helix.roundabout
    roundabout = RoundaboutRegarding.read(course, chart)
    gallery = Enum.map(roundabout.stations, & &1.regarded)
    rail = course.rail
    body = TraversalingPurchase.medium()
    table = sources["table"]
    [[_, _, rear], [right, top, _]] = Computatorium.native_world()["stock"]["cb:seat"]["bounds"]
    footings = AtRestFootings.read(cards)

    reading
    |> Map.put(:bearings, %{
      line: line,
      chart: chart,
      axes: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &ClaspedSections.vector(&1, chart)),
      actual: measure(List.last(course.spatial).a, rail.destination["point"], chart),
      pretend: measure(lower, upper, chart),
      gallery: gallery,
      developed: Enum.map(roundabout.stations, & &1.developed),
      gallery_source: helix.source,
      rail: RoundaboutRegarding.rail_path(chart),
      rail_source: rail.source,
      destination: rail.destination["id"],
      ground: path.(helix.groundward["boundary"]),
      here: path.(ProjectioningManifold.reliable()["here"]["corners"]),
      mouth: shapes.("letter-cage"),
      cob: shapes.("bodily-cob"),
      table: shapes.("table"),
      table_source: table.source,
      structural: point.(table.registration.structural_table),
      finished: point.(table.registration.finished_table),
      crossing: path.(sources["projectioning-crossing"].registration["corners"]),
      seat_xt: point.([right, top, rear]),
      pan: point.(sources["left-xt-hip"].registration.pan_trial),
      hips: path.([sources["left-xt-hip"].origin, sources["right-yt-hip"].origin]),
      sacral: point.(body["sacral"]),
      rays:
        for(
          id <- ~w(regarding-eye projectioning-light),
          do: %{
            origin: point.(sources[id].origin),
            direction: ClaspedSections.vector(sources[id].registration["direction"], chart)
          }
        ),
      workshop: workshop(),
      arc: Enum.map(footings.native, & &1.point),
      footings: Enum.map(footings.footings, &Map.take(&1, [:station, :id, :native, :acquired])),
      gauge_station_binding: helix.gauge_station_binding,
      receiving_rail: roundabout.next_landing.receiving
    })
  end
end
