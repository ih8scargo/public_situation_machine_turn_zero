defmodule PublicSituationMachineTurnZero.Architecture.ReciprocalBearings do
  @moduledoc """
  Read-only NINTH comparison. Keep the World, A04 and Snail frames distinct.
  A reciprocal chart expresses the same occurrence, never a second authority.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFootings,
    AtRestHarbor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    RoundaboutRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop
  alias Workshop.{Calibration, CubicalConstruction}
  import Workshop.MaterialRibbon, only: [sub: 2, norm: 1, dot: 2, unit: 1, cross: 2]

  def valid?(nil), do: true

  def valid?(
        %{
          "line" => line,
          "from" => "computatorium/0/0",
          "table" => "table",
          "via" => "projectioning-crossing",
          "toward" => "RE-STEP-Wall-FOUR"
        } = request
      )
      when map_size(request) == 5 and line in ~w(actual pretend),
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

  # Project the actual four Table rims FROM the elected Crossing onto the
  # incumbent finite Wall. Preserve misses and the signed ray parameter.
  defp four(sources, chart, lower, actual, pretend, rims) do
    wall = AtRestHarbor.four_reference(sources["reciprocal-five"].registration.reciprocal_five)
    sign = &CardRelationings.point(&1, chart)
    crossing = sources["projectioning-crossing"]
    center = sign.(crossing.origin)
    face = Enum.map(wall.face, sign)
    square = Enum.map(crossing.registration["corners"], sign)
    hit = fn from, q -> ProjectioningManifold.incidence(face, from, sub(q, from)) end
    project = &hit.(center, &1)

    incidence = fn line ->
      %{
        crossing: ProjectioningManifold.incidence(square, line.from, line.vector),
        wall: hit.(line.from, line.toward)
      }
    end

    [p, q, _, r] = face
    [a, b, _, d] = square
    normal = unit(cross(sub(b, a), sub(d, a)))
    depth = &dot(normal, sub(&1, a))

    %{
      source: wall.source_id,
      center: center,
      crossing: square,
      wall: face,
      size: [norm(sub(q, p)), norm(sub(r, p))],
      sight: [sign.(lower), center, sign.(wall.center.point)],
      straight: hit.(sign.(lower), center),
      actual: incidence.(actual),
      pretend: incidence.(pretend),
      wall_depths: Enum.map(face, depth),
      xt_depth: depth.(sign.(lower)),
      rims: Enum.map(rims, fn points -> Enum.map(points, project) end),
      structural: project.(sign.(sources["table"].registration.structural_table)),
      finished: project.(sign.(sources["table"].registration.finished_table)),
      inverse: wall.inverse_residual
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

    actual = measure(List.last(course.spatial).a, rail.destination["point"], chart)
    pretend = measure(lower, upper, chart)
    rims = shapes.("table")

    Map.put(reading, :bearings, %{
      line: line,
      chart: chart,
      axes: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &ClaspedSections.vector(&1, chart)),
      actual: actual,
      pretend: pretend,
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
      table: rims,
      table_source: table.source,
      structural: point.(table.registration.structural_table),
      finished: point.(table.registration.finished_table),
      four: four(sources, chart, lower, actual, pretend, rims),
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
