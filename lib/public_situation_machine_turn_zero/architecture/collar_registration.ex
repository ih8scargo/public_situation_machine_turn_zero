defmodule PublicSituationMachineTurnZero.Architecture.CollarRegistration do
  @moduledoc "Readback of the ordinary Collar through the signed aperture and the inherited Cup chart."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    ConstitutionalAlignment,
    ProjectioningManifold,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @zero [0, 0, 0]
  @basis [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
  @extent 6
  @tolerance 1.0e-10

  @doc "First filed PRETEND Pocket at zero additional bearing for the independent Collar control."
  def neutral(seat) do
    alias PublicSituationMachineTurnZero.Architecture.InauguralComingAboard

    [first | _] = InauguralComingAboard.pockets(InauguralComingAboard.prepared())

    plane =
      ProjectioningManifold.receiving(
        first,
        [0, 0],
        0,
        ProjectioningManifold.inherited_plane(nil)
      )

    prospective(%{"plane" => plane}, %{"nativePin" => seat}, "A")
  end

  def acquired(turns, turn, face) do
    with %{"succession" => %{"tunnel" => %{"openedAt" => opening}}} <- turn,
         %{"plane" => plane} = opened <- Enum.find(turns, &(&1["index"] == opening)) do
      register(plane, opened["succession"]["pin"], ConstitutionalAlignment.terminal(opened), face)
      |> Map.put("openedAt", opening)
    else
      _ -> nil
    end
  end

  def prospective(%{"apertureOffice" => "retained"}, alignment, _face), do: alignment["collar"]

  def prospective(%{"plane" => plane}, alignment, face) do
    pin =
      case alignment["terminal"] do
        nil -> alignment["nativePin"]
        terminal -> CardRelationings.native_point(terminal, face)
      end

    register(plane, pin, plane["center"], face)
  end

  def succession(turns, preceding, plane, pin) do
    receiving = register(plane, pin, plane["center"], "A")["cupToCollar"]
    acquired = acquired(turns, preceding, "A")

    {from, basis, purchases, approach} =
      case acquired do
        %{"cupToCollar" => inherited} ->
          {inherited["collar"], inherited["collarBasis"], inherited["transported"],
           inherited["approach"]}

        nil ->
          {receiving["cup"], receiving["cupBasis"], receiving["purchases"], List.last(@basis)}
      end

    toward = receiving["collar"]
    receiving_basis = receiving["collarBasis"]
    local = Enum.map(purchases, &CardThreshold.chart(&1, from, basis))
    transported = Enum.map(local, &CardThreshold.resolve(&1, toward, receiving_basis))

    recovered =
      Enum.map(transported, fn point ->
        point
        |> CardThreshold.chart(toward, receiving_basis)
        |> CardThreshold.resolve(from, basis)
      end)

    %{
      "source" => receiving["sailclothSource"],
      "openedFrom" => acquired && acquired["openedAt"],
      "from" => %{"origin" => from, "basis" => basis, "points" => purchases},
      "toward" => %{"origin" => toward, "basis" => receiving_basis, "points" => transported},
      "relativeBearing" =>
        Bearingings.signed_angle(
          approach,
          receiving["approach"],
          ProjectioningManifold.bearing_axis()
        ),
      "reciprocal" => Enum.map(transported, &CardRelationings.point(&1, "B")),
      "recovered" => recovered,
      "inverseResidual" => residual(purchases, recovered),
      "nativeTransportResidual" => residual(receiving["transported"], transported)
    }
  end

  def traversaling(reading) do
    if reading["collar"] do
      %{
        "turn" => reading["turn"],
        "from" => reading["pin"],
        "overAcross" => reading["xtTowardYt"],
        "cageSource" => "/registration/inscription/letters",
        "cages" =>
          Enum.map(CivicInstrument.source()["registration"]["inscription"]["letters"], & &1["id"])
      }
    end
  end

  def standing_extent(%{"ordinaryTable" => %{"table" => table, "tablePath" => path}}, face) do
    [_, level, _] = table
    chart = &CardRelationings.point(&1, face)

    %{
      "origin" => chart.(table),
      "outline" => Enum.map(path, chart),
      "normal" => sub(chart.([0, 1, 0]), chart.(@zero)),
      "nativeLevel" => level,
      "levelResidual" => Enum.max(Enum.map(path, &abs(Enum.at(&1, 1) - level)))
    }
  end

  def standing_extent(_, _), do: nil

  def regarding(nil, _body), do: nil

  def regarding(acquired, body) do
    cup = acquired["cupToCollar"]
    collar = cup["collar"]
    rotate = &RoomRibbon.rotate(&1, body["axis"], radians(body["degrees"]))

    %{
      "fromOpening" => acquired["openedAt"],
      "needle" => body["prospectiveNeedle"],
      "retainedTerminal" => acquired["pinning"]["terminal"],
      "approach" => rotate.(cup["approach"]),
      "collarBasis" => Enum.map(cup["collarBasis"], rotate),
      "purchasePoints" => Enum.map(cup["transported"], &add(collar, rotate.(sub(&1, collar))))
    }
  end

  def sail_cloth(face) when face in ~w(A B) do
    [a, b, _, d] = purchases = sail_purchases()
    normal = unit(cross(sub(b, a), sub(d, a)))
    project = &CardRelationings.point(&1, face)

    %{
      source: "/piece/fittings/sail/0/0–3",
      purchases: Enum.map(purchases, project),
      normal: sub(project.(normal), project.(@zero)),
      mounted_screen: nil
    }
  end

  defp sail_purchases do
    [outline] = get_in(TraversalingPurchase.medium(), ~w(machinePiece fittings sail))
    Enum.take(outline, 4)
  end

  defp register(plane, pin, terminal, face) do
    medium = TraversalingPurchase.medium()
    fittings = medium["machinePiece"]["fittings"]
    [[collar, collar_end]] = fittings["collar"]
    purchases = sail_purchases()
    cup = medium["soundCup"]

    native = plane["pocket"]
    axis = ProjectioningManifold.bearing_axis()
    approach = RoomRibbon.rotate(native["signedApproach"], axis, radians(plane["bearing"]))
    forward = List.last(@basis)
    turning_axis = cross(forward, approach)
    rotation_axis = if norm(turning_axis) < @tolerance, do: axis, else: unit(turning_axis)
    angle = :math.atan2(norm(turning_axis), dot(forward, approach))
    rotate = &RoomRibbon.rotate(&1, rotation_axis, angle)
    receiving = Enum.map(@basis, rotate)

    to_collar = &CardThreshold.resolve(CardThreshold.chart(&1, cup, @basis), collar, receiving)
    from_collar = &CardThreshold.resolve(CardThreshold.chart(&1, collar, receiving), cup, @basis)
    project = &CardRelationings.point(&1, face)
    direction = &sub(project.(&1), project.(@zero))

    transported = Enum.map(purchases, to_collar)
    recovered = Enum.map(transported, from_collar)
    fitting = ClaspedSections.valve()
    valve = fitting.flap.outline
    route = fitting.route
    local_valve = Enum.map(valve, &CardThreshold.chart(&1, collar, receiving))

    valve_normal =
      unit(cross(sub(Enum.at(valve, 1), hd(valve)), sub(List.last(valve), hd(valve))))

    [xt, yt, normal] = plane["basis"]
    xt_line = [pin, add(pin, scale(xt, @extent))]
    through_line = [pin, add(pin, scale(yt, @extent))]
    from_there = [terminal, add(terminal, scale(yt, @extent))]
    collar_through = Enum.map(through_line, &CardThreshold.chart(&1, collar, receiving))
    collar_from_there = Enum.map(from_there, &CardThreshold.chart(&1, collar, receiving))
    [through_from, through_toward] = collar_through
    [there_from, there_toward] = collar_from_there
    table = medium["tongue"]["cup"]["centers"]["tableSurface"]
    crossing = TheatreStanding.referent("crossing")

    %{
      "pocket" => Map.take(native, ~w(source sourceTurn sourceAddress)),
      "apertureBearing" => plane["bearing"],
      "xtToXt" => Enum.map(xt_line, project),
      "xtTowardYt" => Enum.map(through_line, project),
      "ytTowardYt" => Enum.map(from_there, project),
      "ytToXt" => Enum.map(Enum.reverse(through_line), project),
      "pinning" => %{
        "through" => Enum.map(through_line, &CardThreshold.chart(&1, pin, plane["basis"])),
        "fromThere" => Enum.map(from_there, &CardThreshold.chart(&1, terminal, plane["basis"])),
        "throughInCollar" => collar_through,
        "fromThereInCollar" => collar_from_there,
        "directionResidual" =>
          norm(sub(sub(through_toward, through_from), sub(there_toward, there_from))),
        "terminal" => project.(terminal),
        "terminalInDeparture" => CardThreshold.chart(terminal, pin, plane["basis"])
      },
      "crossing" => %{
        "pocket" => project.(native["crossing"]),
        "initial" => project.(crossing),
        "twoTowardThree" => Enum.map([medium["seat"], table], project),
        "threeTowardTwo" => Enum.map([table, medium["seat"]], project)
      },
      "cupToCollar" => %{
        "cupSource" => "/tongue/cup/center",
        "collarSource" => "/piece/fittings/collar/0",
        "sailclothSource" => "/piece/fittings/sail/0/0–3",
        "cup" => project.(cup),
        "collar" => project.(collar),
        "nativeCollarAxis" => direction.(unit(sub(collar_end, collar))),
        "cupBasis" => Enum.map(@basis, direction),
        "collarBasis" => Enum.map(receiving, direction),
        "approach" => direction.(approach),
        "axis" => direction.(rotation_axis),
        "signedDegrees" => Bearingings.signed_angle(forward, approach, axis),
        "purchases" => Enum.map(purchases, project),
        "transported" => Enum.map(transported, project),
        "recovered" => Enum.map(recovered, project),
        "inverseResidual" => residual(purchases, recovered),
        "apertureNormalIncidence" => dot(approach, normal)
      },
      "valve" => %{
        "source" => "/route/ribbon · Groundward Selectioning Valve flap outline",
        "section" => Enum.map(valve, project),
        "collarCoordinates" => local_valve,
        "roundTripResidual" =>
          residual(valve, Enum.map(local_valve, &CardThreshold.resolve(&1, collar, receiving))),
        "approachIncidence" => dot(approach, valve_normal),
        "nativeThrough" => %{
          "addresses" => route.addresses,
          "valve" => ClaspedSections.incidence(valve, route.origin, route.direction, face),
          "collarPlane" =>
            ClaspedSections.incidence(transported, route.origin, route.direction, face)
        },
        "matchedAttachment" => nil
      }
    }
  end

  @doc "Compare the archived directed Valve exit against the elected finite Collar in either chart."
  def ordered_comparison(%{"cupToCollar" => %{"transported" => [a, b, _, d] = section}}, face) do
    fitting = ClaspedSections.valve()
    [lead, valve, upstanding] = fitting.route.addresses
    [start, exit] = fitting.route.closure_rail
    terminal = fitting.route.toward
    direction = unit(sub(terminal, exit))
    normal = unit(cross(sub(b, a), sub(d, a)))
    hit = ProjectioningManifold.incidence(section, exit, direction)
    separation = dot(sub(exit, a), normal)
    point = &CardRelationings.point(&1, face)

    {standing, why} =
      case hit do
        nil when abs(separation) < @tolerance ->
          {"coplanar", "The archived exit lies in the face plane without a directed entry."}

        nil ->
          {"parallel-miss", "The archived exit is parallel to the transported Collar face."}

        %{parameter: parameter} when parameter <= @tolerance ->
          {"not-downstream", "The Collar plane intersection is at or behind the Valve exit."}

        %{inside: false} ->
          {"finite-miss", "The downstream intersection lies outside the open Collar face."}

        %{inside: true} ->
          {"finite-comparison", "The ray enters the face. Matched stock and support remain held."}
      end

    lead_direction = unit(sub(exit, start))
    valve_hit = ProjectioningManifold.incidence(fitting.flap.outline, start, lead_direction)
    path = Enum.map([start, exit, terminal], point)

    [projected_from, projected_toward] =
      Enum.map([exit, terminal], &sub(&1, scale(normal, dot(sub(&1, a), normal))))

    projected = Enum.map([projected_from, projected_toward], point)

    %{
      "source" => "operating-witness.json#/route/ribbon",
      "addresses" => [lead, valve, upstanding],
      "valveEntry" => valve_hit && %{valve_hit | point: point.(valve_hit.point)},
      "lineReturn" => %{
        "pretending" => %{
          "points" => path,
          "return" => Enum.reverse(path),
          "outgoingExtent" => norm(sub(terminal, exit))
        },
        "real" => nil,
        "projectedControl" => %{
          "points" => projected,
          "return" => Enum.reverse(projected),
          "signedIncidence" =>
            dot(
              scale(sub(projected_toward, projected_from), 1 / norm(sub(terminal, exit))),
              normal
            ),
          "planeGap" => dot(sub(projected_from, a), normal)
        },
        "reverseDirectionGap" => separation,
        "oppositeNormalGap" => -separation,
        "refusal" =>
          "The REAL Line needs its own authorized originating point and finite receiving joint."
      },
      "archivedExit" => point.(exit),
      "direction" => ClaspedSections.vector(direction, face),
      "valveSection" => Enum.map(fitting.flap.outline, point),
      "collarSection" => Enum.map(section, point),
      "collarNormal" => ClaspedSections.vector(normal, face),
      "planeSeparation" => separation,
      "signedIncidence" => dot(direction, normal),
      "parameter" => hit && hit.parameter,
      "localAddress" => hit && hit.uv,
      "intersection" => hit && point.(hit.point),
      "finiteParallel" =>
        parallel_offsets(section, exit, direction, fitting.route.toward, separation, point),
      "standing" => standing,
      "why" => why,
      "loadedSection" => nil,
      "support" => nil,
      "supportWhy" =>
        "This occurrence needs a signed loaded section and actual support at the ordered joint."
    }
  end

  def ordered_comparison(_, _), do: nil

  defp parallel_offsets(
         [origin, width_edge, _, height_edge],
         exit,
         direction,
         toward,
         normal,
         point
       ) do
    width = sub(width_edge, origin)
    height = sub(height_edge, origin)
    u = unit(width)
    v = unit(height)
    stretch = dot(direction, v)

    if abs(dot(u, v)) < @tolerance and abs(dot(direction, u)) < @tolerance and
         abs(abs(stretch) - 1) < @tolerance do
      w = norm(width)
      h = norm(height)
      relative = sub(exit, origin)
      x = dot(relative, u)
      y = dot(relative, v)
      span = norm(sub(toward, exit))
      [entry, leave] = Enum.sort([-y / stretch, (h - y) / stretch])
      first = min(max(entry, 0), span)
      last = min(max(leave, 0), span)
      lateral = x - min(max(x, 0), w)
      vertical = y - min(max(y, 0), h)
      local_end = y + first * stretch
      closest_v = min(max(local_end, 0), h)
      profile = :math.sqrt(normal * normal + lateral * lateral)
      segment_gap = :math.sqrt(profile * profile + (local_end - closest_v) ** 2)
      carrier = add(exit, scale(direction, first))
      receiver = add(add(origin, scale(u, x - lateral)), scale(v, closest_v))

      %{
        "faceExtents" => [w, h],
        "signedLateralExcess" => lateral,
        "signedVerticalExcess" => vertical,
        "pointDistance" => :math.sqrt(profile * profile + vertical * vertical),
        "parallelLineDistance" => profile,
        "segmentDistance" => segment_gap,
        "segmentAddress" => [first, last],
        "nearestSegment" => [point.(carrier), point.(receiver)],
        "return" => [point.(receiver), point.(carrier)]
      }
    end
  end

  defp residual(source, recovered),
    do: Enum.max(Enum.zip_with(source, recovered, &norm(sub(&1, &2))))

  defp radians(degrees), do: degrees * :math.pi() / 180
end
