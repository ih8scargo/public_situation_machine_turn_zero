defmodule PublicSituationMachineTurnZero.Architecture.TransverseRegarding do
  @moduledoc "Regarding on the retained transverse SEAM in the existing ordinary Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    FurnishingSurface,
    HarborMouthing,
    ProjectioningManifold,
    ResponsiveApproach,
    SeamContacts,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailBody}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, scale: 2, sub: 2, unit: 1]

  def limit, do: length(CardThreshold.source()["seam"]["halfSections"])

  @doc "Resolve a fixed source section and its inverse through the signed Bar pose."
  def move_section(reference, state, points) do
    %{center: center, grip: grip, fold: fold, axis: axis} = bar_pose(reference, state.bar_scan)
    radians = fold * :math.pi() / 180
    moved = Enum.map(points, &add(grip, RoomRibbon.rotate(sub(&1, center), axis, radians)))
    inverse = Enum.map(moved, &add(center, RoomRibbon.rotate(sub(&1, grip), axis, -radians)))
    %{grip: grip, fold: fold, points: moved, inverse: inverse}
  end

  def locked_curve(reference, state, proposal, face) do
    path = Enum.map(proposal["wedgings"], & &1["center"])
    [a, b] = reference.seam
    axis = unit(sub(b, a))
    endpoint = if state.curvature_lock == "toward", do: List.last(path), else: hd(path)
    degrees = CardRelationings.continuing()["pivot"]["upper"]["step"] * state.bar_scan / limit()
    signed = &CardRelationings.point(&1, face)

    resolved =
      Enum.map(path, fn point ->
        add(endpoint, RoomRibbon.rotate(sub(point, endpoint), axis, degrees * :math.pi() / 180))
      end)

    road = Bearingings.arc(resolved, face)
    fraction = abs(state.bar_scan) / limit()
    issued = road["developed"] * fraction

    ordered =
      if state.curvature_lock == "toward", do: Enum.reverse(road["path"]), else: road["path"]

    prefix = if issued > 0, do: SnailBody.prefix(Enum.dedup(ordered), issued), else: [hd(ordered)]

    %{
      lock: state.curvature_lock,
      station: state.bar_scan,
      road: %{
        source: "Bearingings.arc/2 · SEVENTH reference arc",
        source_length: road["developed"],
        unscrolled: issued,
        re_rolled: road["developed"] - issued,
        path: prefix,
        fraction: fraction
      },
      source: "FurnishingSurface.ordinary_proposal/2 · wedgings",
      axis_source: "FurnishingSurface.geometry/1 · seam",
      axis: sub(signed.(add(endpoint, axis)), signed.(endpoint)),
      degrees: degrees,
      held: signed.(endpoint),
      approaching: Enum.map(resolved, signed),
      returning: Enum.map(Enum.reverse(resolved), signed),
      antecedent: proposal["from"],
      revision: proposal["draftDigest"],
      pinning: proposal["pinning"]
    }
  end

  def read(reference, state, proposal, face) do
    resolved = resolve(reference, state, proposal)
    %{seam: seam, grip: grip, fold: fold, fold_at: fold_at, offset: offset} = resolved
    %{receiving: receiving, outline: outline, squares: squares, path: path} = resolved
    reliable = ProjectioningManifold.reliable()
    monitor = reliable["monitor"]
    slate = CardThreshold.source()["slate"]
    monitor_offset = [0, 0, slate[state.seated_plane] - slate["monitorPlane"]]
    monitor_center = add(monitor["center"], monitor_offset)
    medium = TraversalingPurchase.medium()
    chart = &CardRelationings.point(&1, face)
    [_, _, normal] = receiving["basis"]
    normal_depth = dot(offset, normal)
    order = FurnishingSurface.normal_order(normal_depth)
    [five, here] = TheatreStanding.five_reference()
    from_five = CardThreshold.chart(sub(five, here), [0, 0, 0], reliable["here"]["basis"])
    from_five = CardThreshold.resolve(from_five, receiving["center"], receiving["basis"])
    arc = Bearingings.arc(path, face)

    plot = fn point ->
      [x, y, _] = CardThreshold.chart(point, monitor_center, monitor["basis"])
      [x, -y]
    end

    screen = Enum.map(outline, plot)

    {left_projection, right_projection} = Enum.min_max_by(screen, &hd/1)

    %{
      "position" => state.bar_scan,
      "seam" => Enum.map(seam, chart),
      "bar" => Enum.map(reference.bar, chart),
      "grip" => chart.(grip),
      "lockings" => %{"OUT" => "held", "UP" => "held", "ACROSS" => "free"},
      "perch" => Enum.map(reference.perch, chart),
      "fromFive" => Enum.map([from_five, receiving["center"]], chart),
      "monitor" => Enum.map(monitor["corners"], &chart.(add(&1, monitor_offset))),
      "foldDegrees" => fold,
      "nativeNormal" => normal,
      "seamContacts" => SeamContacts.read(reference.seam, face),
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

  @doc "The native prospective Waistband carried into the ordinary aperture."
  def waistband(reference, state, proposal) do
    resolved = resolve(reference, state, proposal)
    %{center: center, grip: grip, fold_at: fold_at, section: section} = resolved
    curve = locked_curve(reference, %{state | curvature_lock: "from"}, proposal, "A")
    reliable = ProjectioningManifold.reliable()
    [a, b, c, d] = Enum.map(resolved.receiving["corners"], fold_at)
    arc = Bearingings.arc(curve.approaching, "A")

    %{
      station: state.bar_scan,
      limit: limit(),
      fold: resolved.fold,
      held: %{out: Enum.at(center, 2), up: Enum.at(center, 1)},
      seam: reference.seam,
      bar: reference.bar,
      grip: grip,
      here_direction: [center, add(center, Enum.at(reliable["here"]["basis"], 1))],
      outline: resolved.outline,
      squares: Enum.map(resolved.squares, &Enum.map(&1["corners"], fold_at)),
      crossing: [[a, c], [b, d]],
      comparison: %{from: hd(resolved.receiving["corners"]), toward: a},
      target: fold_at.(section["center"]),
      available: curve.approaching,
      issued: curve.road.path,
      fraction: curve.road.fraction,
      remaining: curve.road.re_rolled,
      developed: curve.road.source_length,
      bearing_from_guide: arc["bearingFromGuide"],
      reference: Map.take(proposal, ~w(from pocket address pinning draftDigest)),
      sources: %{
        seam: "twentieth-c-relationings.json#/seam/halfSections",
        sections: "FurnishingSurface.ordinary_proposal/2 · wedgings",
        fold: "continuing-relationings.json#/pivot/upper/step"
      }
    }
  end

  def prospective_incidence(waistband, approach, proposal, body, face) do
    optical = proposal["opticalPurchase"]
    sign = &CardRelationings.point(&1, face)

    rays = %{
      "eye" => (optical && optical["eye"]) || body["eye"],
      "projection" => (optical && optical["projection"]) || body["light"]
    }

    planes =
      waistband.squares
      |> Enum.with_index(1)
      |> Enum.map(fn {corners, station} ->
        %{
          "station" => station,
          "corners" => Enum.map(corners, sign),
          "rays" => plane_rays(corners, rays, sign)
        }
      end)

    %{
      "face" => face,
      "foldDegrees" => if(face == "A", do: waistband.fold, else: -waistband.fold),
      "planes" => planes,
      "tamping" => prospective_tamping(approach, proposal["plane"], sign),
      "netting" => prospective_net(optical, proposal["plane"], rays, sign),
      "seatedCeiling" => nil
    }
  end

  defp prospective_tamping(approach, %{"center" => center, "basis" => basis}, sign) do
    reference = ResponsiveApproach.tamping(approach)
    origin = sign.(center)

    %{
      "source" => "ResponsiveApproach.tamping/1 · elected receiving basis",
      "reading" => sub(sign.(CardThreshold.resolve(reference.reading, center, basis)), origin),
      "transverse" =>
        sub(sign.(CardThreshold.resolve(reference.transverse, center, basis)), origin),
      "degrees" => reference.degrees
    }
  end

  defp prospective_net(
         %{"directedReceiving" => true},
         %{"center" => center, "basis" => basis},
         rays,
         sign
       ) do
    corners =
      Enum.map(
        [[-0.15, -0.10, 0], [0.15, -0.10, 0], [0.15, 0.10, 0], [-0.15, 0.10, 0]],
        &CardThreshold.resolve(&1, center, basis)
      )

    {source, _, inlet} = HarborMouthing.inlet_mark()
    [opening | _] = CivicInstrument.source()["cross"]["paths"]
    crossing = Enum.take(opening, 4)
    seat = TraversalingPurchase.medium()["seat"]
    closing = %{"origin" => center, "direction" => sub(seat, center)}

    %{
      "office" => "Prospective Observationary Netting",
      "corners" => Enum.map(corners, sign),
      "rays" => plane_rays(corners, rays, sign),
      "towardHERE" => Enum.map([center, seat], sign),
      "crossing" => %{
        "source" => "civic-registration.json#/cross/paths/0",
        "corners" => Enum.map(crossing, sign),
        "readings" => plane_rays(crossing, Map.put(rays, "towardHERE", closing), sign)
      },
      "survey" => %{"source" => source, "inlet" => sign.(inlet)},
      "mountedReceiver" => nil,
      "evaluatedTerm" => nil
    }
  end

  defp prospective_net(_, _, _, _), do: nil

  defp plane_rays(corners, rays, sign) do
    Map.new(rays, fn {name, %{"origin" => origin, "direction" => direction}} ->
      hit = ProjectioningManifold.incidence(corners, origin, direction)

      {name,
       if(hit,
         do: %{
           "parameter" => hit.parameter,
           "point" => sign.(hit.point),
           "facing" => hit.signed,
           "interior" => hit.inside,
           "illuminated" => hit.inside && hit.parameter > 1.0e-9
         }
       )}
    end)
  end

  defp resolve(reference, state, proposal) do
    %{center: center, grip: grip, fold: fold, axis: axis, offset: offset} =
      bar_pose(reference, state.bar_scan)

    rotate = &RoomRibbon.rotate(&1, axis, fold * :math.pi() / 180)
    fold_at = &add(grip, rotate.(sub(&1, center)))
    receiving = (proposal && proposal["plane"]) || ProjectioningManifold.reliable()["here"]
    sections = (proposal && proposal["wedgings"]) || [receiving]
    section = Enum.at(sections, abs(state.bar_scan)) || receiving

    squares =
      if length(sections) == limit() + 1 do
        [Enum.at(sections, 0), Enum.at(sections, 1), Enum.at(sections, 4), receiving]
      else
        [receiving]
      end

    %{
      seam: reference.seam,
      center: center,
      grip: grip,
      offset: offset,
      fold: fold,
      fold_at: fold_at,
      receiving: receiving,
      section: section,
      squares: squares,
      outline: Enum.map(section["corners"], fold_at),
      path: Enum.map(sections, & &1["center"])
    }
  end

  defp bar_pose(reference, position) do
    [left, right] = reference.seam
    bar = sub(right, left)
    center = add(left, scale(bar, 0.5))
    offset = scale(bar, position / (2 * limit()))
    fold = CardRelationings.continuing()["pivot"]["upper"]["step"] * position / limit()
    %{center: center, grip: add(center, offset), fold: fold, axis: unit(bar), offset: offset}
  end

  def elected_incidence(reference, position, fold, path, face) do
    [left, right] = reference.seam
    bar = sub(right, left)
    axis = unit(bar)
    center = add(left, scale(bar, 0.5))
    grip = add(center, scale(bar, position / (2 * limit())))
    transform = &add(grip, RoomRibbon.rotate(sub(&1, center), axis, fold * :math.pi() / 180))

    %{
      "nativeFold" => SeamContacts.read(reference.seam, face, transform),
      "prospectiveNearest" => SeamContacts.course(reference.seam, Enum.map(path, transform), face)
    }
  end

  defp valve_reading(medium, plane, fold, human_pivot, face) do
    valve = ClaspedSections.valve().flap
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
      "atRestPreview" =>
        Enum.map(valve.outline, fn point ->
          [x, _, z] = sub(point, valve.site)
          [x, z]
        end),
      "preview" =>
        Enum.map(valve.outline, fn point ->
          [x, _, z] =
            RoomRibbon.rotate(sub(point, valve.site), source_axis, fold * :math.pi() / 180)

          [x, z]
        end),
      "nativeNeedle" =>
        ClaspedSections.incidence(valve.outline, needle, unit(sub(needle_tip, needle)), face),
      "prospective" => ClaspedSections.incidence(valve.outline, collar, aim, face),
      "humanPivotDegrees" => human_pivot,
      "embodiedComparison" =>
        ClaspedSections.incidence(valve.outline, collar, pivoted_approach, face)
    }
  end
end
