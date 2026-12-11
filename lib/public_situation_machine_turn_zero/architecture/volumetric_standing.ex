defmodule PublicSituationMachineTurnZero.Architecture.VolumetricStanding do
  @moduledoc "Signed supplementary Standing within the ordinary aperture, without material authority."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    ConstitutionalAlignment,
    FurnishingSurface,
    HarborMouthing,
    ProjectioningManifold,
    ResponsiveApproach,
    RibbonOrientation,
    StringingStanding,
    TheatreStanding,
    TransverseRegarding,
    TwoArrows
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomToyBox

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @engineering "64f25aaabe55a8cc8c56ec7c4d206bc7115a7f6e"
  @appointment "sha256:7dcb62372b920ed3335752da3bbb9095486d564e42727b9c2d8b7a859a13138e"
  @up [0, 1, 0]
  @zero [0, 0, 0]
  @bore_radius 0.32

  def registration do
    world = Computatorium.native_world()
    [[lx, ly, lz] = low, [hx, hy, hz] = high] = world["six"]
    [cx, _, cz] = midpoint(low, high)
    base = [cx, ly, cz]
    top = [cx, hy, cz]
    radius = (hx - lx) / 2

    [[_, axle_bottom_y, _] = axle_low, [_, axle_top_y, _] = axle_high] =
      world["stock"]["cb:square-axle"]["bounds"]

    [ax, _, az] = midpoint(axle_low, axle_high)
    axle_base = [ax, axle_bottom_y, az]
    axle_top = [ax, axle_top_y, az]
    table = Computatorium.registration().optics.finished_table
    [tx, _, tz] = table
    [mx, _, mz] = midpoint(axle_base, table)
    [left, right] = [[mx - ax, mz - az], [tx - mx, tz - mz]]
    local_cross = CivicInstrument.source()["cross"]["point"]
    survey = ResponsiveApproach.source()
    doors = Enum.map(survey["doors"], &Map.take(&1, ~w(id threshold source)))
    lower = Map.take(survey["cylinder"], ~w(id threshold source width height installed))

    rings =
      for center <- [base, top] do
        for index <- 0..64 do
          theta = index * 2 * :math.pi() / 64
          add(center, [radius * :math.cos(theta), 0, radius * :math.sin(theta)])
        end
      end

    native = Enum.concat(rings) ++ [axle_base, axle_top, base, top]
    reciprocal = sign(native)

    %{
      "authority" => @appointment,
      "sourceRevision" => @engineering,
      "landinging" => %{
        "source" => "source-world.json#/six · Supplemental §§THREE–FOUR",
        "bounds" => [low, high],
        "base" => base,
        "top" => top,
        "axisA" => @up,
        "axisB" => sign_direction(@up),
        "diameter" => 2 * radius,
        "height" => hy - ly,
        "ringsA" => rings,
        "ringsB" => Enum.map(rings, &sign/1),
        "axisEndpointsB" => sign([base, top]),
        "inverseResidual" => inverse_residual(native, reciprocal),
        "tangencies" => [[lx, ly, cz], [hx, ly, cz], [cx, ly, lz], [cx, ly, hz]],
        "post" => world["fixed"]["post"],
        "postOffset" => norm(sub(base, axle_base)),
        "postCenteredOverrunXZ" => [lx - (ax - radius), lz - (az - radius)],
        "doors" => doors,
        "lowerThreshold" => lower,
        "mountedGroundwardBinding" => nil
      },
      "crossing" => %{
        "encompassingXZ" => [mx, mz],
        "successiveXZ" => [left, right],
        "extent" => :math.sqrt(Enum.sum_by(left, &(&1 * &1))),
        "localA" => local_cross,
        "localB" => CardRelationings.point(local_cross, "B"),
        "localToEncompassing" => nil,
        "encompassingVerticalDatum" => nil
      },
      "axial" => axial(axle_base, axle_top, local_cross, table, axle_low, axle_high)
    }
  end

  def read(cards, proposal, middle) do
    prior = TheatreStanding.current_turn(cards)
    read = registration()
    crossing = read["crossing"]["localA"]
    upstanding = get_in(middle, [:upstanding])
    arrows = get_in(middle, [:two_arrows])

    resolution =
      get_in(middle, [:regional_resolution]) ||
        FurnishingSurface.ordinary_resolution(
          proposal,
          FurnishingSurface.road_registration(proposal)
        )

    read
    |> put_in(["crossing", "opticalMeeting"], get_in(arrows, ["head", "prospectivePinning"]))
    |> put_in(["axial", "currentStanding"], current_standing(prior))
    |> Map.put("stringing", StringingStanding.read(read["axial"], read["crossing"], prior))
    |> Map.merge(%{
      "sixth" => %{
        "office" => "reliable volumetric reference",
        "landingingSource" => read["landinging"]["source"],
        "localSignedSeam" => Computatorium.reference().seam,
        "encompassingCrossing" => read["crossing"]["encompassingXZ"]
      },
      "seventh" => Map.put(seventh(proposal, prior), "regionalResolution", resolution),
      "seatedSection" => get_in(middle, [:seated_section]),
      "reservationing" => reservationing(cards, proposal, prior, crossing, arrows),
      "netting" =>
        Map.put(
          netting(crossing),
          "prospective",
          get_in(middle, [:transverse, :incidence, "netting"])
        ),
      "oag" => %{
        "source" => "UpstandingRegarding.read/2",
        "gauge" => upstanding && upstanding["gauge"],
        "readOnly" => true,
        "materialDebit" => nil
      },
      "outward" => %{
        "material" => get_in(prior, ["reciprocalSuccession", "ribbonSection", "material"]),
        "turn" => prior && prior["index"],
        "directedComparison" => RibbonOrientation.directed_history("A"),
        "productionPhase" => nil,
        "recipientGrant" => nil
      }
    })
  end

  defp current_standing(nil), do: nil

  defp current_standing(prior) do
    %{
      "turn" => prior["index"],
      "pocket" => prior["aperture"],
      "address" => prior["address"],
      "binding" => get_in(prior, ["reciprocalSuccession", "ribbonSection"])
    }
  end

  defp axial(axle_base, axle_top, crossing, table, stock_low, stock_high) do
    crossing_b = CardRelationings.point(crossing, "B")
    normal = sign_direction([0, 0, -1])
    {reach, hit} = axial_intersection(crossing_b, normal, table)

    {edge_distance, edge_hit} =
      axial_intersection(add(crossing_b, [@bore_radius + 0.01, 0, 0]), normal, table)

    {reverse_distance, reverse_hit} = axial_intersection(crossing_b, scale(normal, -1), table)
    returned = hit |> sub(scale(normal, reach)) |> CardRelationings.native_point("B")
    [side, _, _] = sub(stock_high, stock_low)
    [x, y, z] = sub(table, axle_top)

    %{
      "source" =>
        "source-world.json#/stock/cb:square-axle · Computatorium.registration/0 · Table finished",
      "stock" => [axle_base, axle_top],
      "stockAxisB" => sign_direction(unit(sub(axle_top, axle_base))),
      "centreToStock" => %{"lateral" => norm([x, 0, z]), "rise" => y},
      "table" => table,
      "tableNormal" => @up,
      "crossingNormalB" => normal,
      "boreRadius" => @bore_radius,
      "conditionalCornerMargin" => @bore_radius - side / :math.sqrt(2),
      "exteriorControl" => bore_passage?(edge_distance, edge_hit, table),
      "reverseParameter" => reverse_distance,
      "reverseControl" => bore_passage?(reverse_distance, reverse_hit, table),
      "referenceSpan" => reach,
      "ray" => [crossing_b, hit],
      "referenceRayThroughBore" => bore_passage?(reach, hit, table),
      "inverse" => returned,
      "inverseResidual" => norm(sub(returned, crossing)),
      "commonMount" => nil,
      "supportedTransfer" => "held · the reference ray enters the bore"
    }
  end

  defp axial_intersection(origin, direction, receiver) do
    distance = dot(sub(receiver, origin), @up) / dot(direction, @up)
    {distance, add(origin, scale(direction, distance))}
  end

  defp bore_passage?(distance, hit, receiver),
    do: distance > 0 && norm(sub(hit, receiver)) < @bore_radius

  defp seventh(proposal, prior) do
    reference = Computatorium.reference()
    state = ResponsiveApproach.initial()
    limit = TransverseRegarding.limit()
    legacy = Computatorium.native_world()["seventh"]
    historical = legacy |> Enum.flat_map(& &1["points"]) |> Enum.uniq()
    [hx, _, hz] = hd(historical)
    historical_radius = norm([hx - 3, 0, hz + 3])

    sections =
      for station <- [-limit, 0, limit] do
        at = %{state | bar_scan: station}
        a = TransverseRegarding.locked_curve(reference, at, proposal, "A")
        b = TransverseRegarding.locked_curve(reference, at, proposal, "B")

        %{
          "barStation" => station,
          "degrees" => a.degrees,
          "heldA" => a.held,
          "axisA" => a.axis,
          "localA" => a.approaching,
          "localB" => b.approaching,
          "developed" => a.road.source_length,
          "inverseResidual" => inverse_residual(a.approaching, b.approaching)
        }
      end

    %{
      "reliable" => "SIXTH",
      "particularized" => "SEVENTH",
      "reciprocalBearing" => proposal["bearing"],
      "precedingActualYT" => prior && TwoArrows.held(prior),
      "receivingFrame" => Map.take(proposal["plane"] || %{}, ~w(center basis corners)),
      "sections" => sections,
      "historicalArc" => %{
        "source" => "source-world.json#/seventh",
        "radius" => historical_radius
      },
      "nativeCylinder" => nil,
      "remaining" =>
        "Native SEVENTH axis, section incidence, radial law and mounted Cage legs remain open."
    }
  end

  defp reservationing(cards, proposal, prior, crossing, arrows) do
    [zero, one, c, d | _] = hd(CardThreshold.source()["paths"]["c-cage"])
    centre = [zero, one, c, d] |> Enum.reduce(@zero, &add/2) |> scale(0.25)

    %{
      "zero" => corner("c-cage/0/0", zero),
      "candidateOne" => corner("c-cage/0/1", one),
      "mouthCentre" => corner("mouth-centre", centre),
      "towardCentre" => %{"a" => sub(centre, one), "b" => sign_direction(sub(centre, one))},
      "mouthSectionLength" => norm(sub(centre, one)),
      "localCrossing" => crossing,
      "opticalMeeting" => get_in(arrows || %{}, ["head", "prospectivePinning"]),
      "confirmation" =>
        Map.take(
          get_in(cards, ["inaugural_coming_aboard", "evidence"]) || %{},
          ~w(door pocket address bearing)
        ),
      "operativeTail" => nil,
      "preceding" =>
        prior &&
          %{"turn" => prior["index"], "terminal" => ConstitutionalAlignment.terminal(prior)},
      "prospect" => Map.take(proposal, ~w(from pocket address draftDigest)),
      "stock" => %{
        "allowancePerNewPocketing" => 1.5,
        "recordedFashioningInterval" =>
          get_in(prior, ["reciprocalSuccession", "fashioningInterval", "interval"]),
        "angularTurnFraction" => Computatorium.measures().footing_turn,
        "newDebit" => nil
      },
      "tailLineControl" =>
        Map.take(
          get_in(arrows, ["tail", "closure"]) || %{},
          ~w(line comparison comparativeEnd standing refusal)
        ),
      "sameChairHalfway" => nil
    }
  end

  defp netting(crossing) do
    ribbon = RoomToyBox.model(RoomToyBox.new()).ribbon
    {source, _wheel, inlet} = HarborMouthing.inlet_mark()
    [zero, one, c, d | _] = hd(CardThreshold.source()["paths"]["c-cage"])
    origin = [zero, one, c, d] |> Enum.reduce(@zero, &add/2) |> scale(0.25)
    wheel_direction = HarborMouthing.inlet_direction()
    direction = sub(crossing, origin)
    incidence = dot(sub(inlet, origin), wheel_direction) / dot(direction, wheel_direction)

    sections =
      for index <- [54, 55, 56] do
        frame = Enum.at(ribbon.frames, index)
        vertices = Enum.at(ribbon.geometry.sections, index)

        %{
          "index" => index,
          "center" => frame.point,
          "basis" => [frame.tangent, frame.u, frame.v],
          "verticesA" => vertices,
          "verticesB" => sign(vertices),
          "windowControls" => window_controls(frame, vertices),
          "inverseResidual" => inverse_residual(vertices, sign(vertices)),
          "inletSeparation" => norm(sub(inlet, frame.point))
        }
      end

    %{
      "collarSource" => ribbon.id,
      "width" => ribbon.width,
      "thickness" => ribbon.thickness,
      "sections" => sections,
      "harborSource" => source,
      "inlet" => inlet,
      "inletPlaneParameter" => incidence,
      "fittedNet" => nil,
      "outReadingOffice" => "current Standing",
      "observationaryOffice" => "directed evaluated encounter"
    }
  end

  defp window_controls(frame, [a, b, _, d] = rectangle) do
    normal = unit(cross(sub(b, a), sub(d, a)))
    start = sub(frame.point, normal)
    exterior_origin = add(start, sub(b, a))
    forward = ProjectioningManifold.incidence(rectangle, start, normal)
    exterior = ProjectioningManifold.incidence(rectangle, exterior_origin, normal)
    reverse = ProjectioningManifold.incidence(rectangle, start, scale(normal, -1))

    %{
      "forward" => Map.take(forward, [:inside, :parameter, :uv]),
      "exterior" => Map.take(exterior, [:inside, :parameter, :uv]),
      "reverse" => Map.take(reverse, [:inside, :parameter, :uv]),
      "evaluatedTerm" => nil
    }
  end

  defp corner(id, point),
    do: %{"id" => id, "a" => point, "b" => CardRelationings.point(point, "B")}

  defp midpoint(a, b), do: scale(add(a, b), 0.5)
  defp sign(points), do: Enum.map(points, &CardRelationings.point(&1, "B"))

  defp sign_direction(vector),
    do: sub(CardRelationings.point(vector, "B"), CardRelationings.point(@zero, "B"))

  defp inverse_residual(native, reciprocal) do
    Enum.zip_with(native, reciprocal, fn a, b ->
      norm(sub(a, CardRelationings.native_point(b, "B")))
    end)
    |> Enum.max()
  end
end
