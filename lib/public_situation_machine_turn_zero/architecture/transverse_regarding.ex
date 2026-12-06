defmodule PublicSituationMachineTurnZero.Architecture.TransverseRegarding do
  @moduledoc "Regarding on the retained transverse SEAM in the existing ordinary Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    FurnishingSurface,
    ProjectioningManifold,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-10

  def limit, do: length(CardThreshold.source()["seam"]["halfSections"])

  def read(reference, state, proposal, face) do
    [left, right] = reference.seam
    bar = sub(right, left)
    axis = unit(bar)
    center = add(left, scale(bar, 0.5))
    position = state.bar_scan
    offset = scale(bar, position / (2 * limit()))
    grip = add(center, offset)

    reliable = ProjectioningManifold.reliable()
    receiving = (proposal && proposal["plane"]) || reliable["here"]
    sections = (proposal && proposal["wedgings"]) || [receiving]
    section = Enum.at(sections, abs(position)) || receiving
    monitor = reliable["monitor"]
    slate = CardThreshold.source()["slate"]
    monitor_offset = [0, 0, slate[state.seated_plane] - slate["monitorPlane"]]
    monitor_center = add(monitor["center"], monitor_offset)
    medium = TraversalingPurchase.medium()
    upper = CardRelationings.continuing()["pivot"]["upper"]
    fold = upper["step"] * position / limit()
    rotate = &RoomRibbon.rotate(&1, axis, fold * :math.pi() / 180)
    fold_at = &add(grip, rotate.(sub(&1, center)))
    chart = &CardRelationings.point(&1, face)
    [_, _, normal] = receiving["basis"]
    normal_depth = dot(offset, normal)
    order = FurnishingSurface.normal_order(normal_depth)
    [five, here] = TheatreStanding.five_reference()
    from_five = CardThreshold.chart(sub(five, here), [0, 0, 0], reliable["here"]["basis"])
    from_five = CardThreshold.resolve(from_five, receiving["center"], receiving["basis"])
    path = Enum.map(sections, & &1["center"])
    arc = Bearingings.arc(path, face)
    outline = Enum.map(section["corners"], fold_at)

    plot = fn point ->
      [x, y, _] = CardThreshold.chart(point, monitor_center, monitor["basis"])
      [x, -y]
    end

    squares =
      if length(sections) == limit() + 1 do
        [Enum.at(sections, 0), Enum.at(sections, 1), Enum.at(sections, 4), receiving]
      else
        [receiving]
      end

    screen = Enum.map(outline, plot)

    {left_projection, right_projection} = Enum.min_max_by(screen, &hd/1)

    %{
      "position" => position,
      "seam" => Enum.map(reference.seam, chart),
      "bar" => Enum.map(reference.bar, chart),
      "grip" => chart.(grip),
      "lockings" => %{"OUT" => "held", "UP" => "held", "ACROSS" => "free"},
      "perch" => Enum.map(reference.perch, chart),
      "fromFive" => Enum.map([from_five, receiving["center"]], chart),
      "monitor" => Enum.map(monitor["corners"], &chart.(add(&1, monitor_offset))),
      "foldDegrees" => fold,
      "nativeNormal" => normal,
      "signedNormal" => normal_depth,
      "order" => if(face == "A", do: order, else: Enum.reverse(order)),
      "weightedSeven" =>
        AnchoredProjectioning.variance(
          arc["developed"],
          arc["chord"],
          get_in(proposal, ["control", "interpolation"])
        ),
      "stations" => Enum.map(path, chart),
      "squares" => Enum.map(squares, &Enum.map(&1["corners"], chart)),
      "projectedSquares" =>
        Enum.map(squares, fn plane ->
          Enum.map(plane["corners"], &plot.(fold_at.(&1)))
        end),
      "projectedWedging" => Enum.map(path, &plot.(fold_at.(&1))),
      "inner" => Enum.map(outline, chart),
      "projection" => screen,
      "width" => hd(right_projection) - hd(left_projection),
      "valve" => valve_reading(medium, receiving, fold, state.human_pivot, face)
    }
  end

  defp valve_reading(medium, plane, fold, human_pivot, face) do
    valve = ClaspedSections.valve().flap
    [a, b, _, d] = valve.outline
    normal = unit(cross(sub(b, a), sub(d, a)))
    [[collar, _]] = medium["machinePiece"]["fittings"]["collar"]
    source_axis = medium["tongue"]["needle"]["axis"]
    source_ray = plane["pocket"]
    axis = ProjectioningManifold.bearing_axis()
    [needle, needle_tip] = medium["needle"]
    chart = &CardRelationings.point(&1, face)

    horizontal =
      if source_ray do
        RoomRibbon.rotate(source_ray["signedApproach"], axis, plane["bearing"] * :math.pi() / 180)
      else
        [0, 0, 1]
      end

    aim = RoomRibbon.rotate(horizontal, source_axis, fold * :math.pi() / 180)

    held_axis = medium["gimbalizing"]["axis"]
    pivoted_approach = RoomRibbon.rotate(aim, held_axis, human_pivot * :math.pi() / 180)

    %{
      "valveSource" => "operating-witness.json#/route/ribbon · Groundward Selectioning Valve",
      "needleSource" => "/tongue/needle/shaft",
      "needleAxisSource" => "/tongue/needle/axis",
      "outline" => Enum.map(valve.outline, chart),
      "preview" =>
        Enum.map(valve.outline, fn point ->
          [x, _, z] =
            RoomRibbon.rotate(sub(point, valve.site), source_axis, fold * :math.pi() / 180)

          [x, z]
        end),
      "nativeNeedle" => incidence(needle, unit(sub(needle_tip, needle)), a, b, d, normal, chart),
      "prospective" => incidence(collar, aim, a, b, d, normal, chart),
      "humanPivotDegrees" => human_pivot,
      "embodiedComparison" => incidence(collar, pivoted_approach, a, b, d, normal, chart)
    }
  end

  defp incidence(from, toward, a, b, d, normal, chart) do
    incidence = dot(toward, normal)
    parameter = if abs(incidence) > @tolerance, do: dot(sub(a, from), normal) / incidence
    hit = if parameter, do: add(from, scale(toward, parameter))

    within =
      if hit do
        Enum.all?([sub(b, a), sub(d, a)], fn edge ->
          coordinate = dot(sub(hit, a), edge) / dot(edge, edge)
          coordinate >= 0 and coordinate <= 1
        end)
      else
        false
      end

    %{
      "origin" => chart.(from),
      "direction" => sub(chart.(add(from, toward)), chart.(from)),
      "signedIncidence" => incidence,
      "parameter" => parameter,
      "intersection" => hit && chart.(hit),
      "forwardInsideSection" => within && parameter >= 0
    }
  end
end
