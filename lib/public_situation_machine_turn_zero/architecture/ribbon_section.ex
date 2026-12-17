defmodule PublicSituationMachineTurnZero.Architecture.RibbonSection do
  @moduledoc "The leading registered section, its alternative frames, and the five ordinary joints."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    SeatEqualization,
    TheatreStanding,
    TraversalingPurchase,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9
  @section "inscription-letter-1"
  @cage_opening_source "twentieth-c-relationings.json#/paths/c-cage/0"

  def section(road) do
    [leading | _] =
      InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])

    [cage] = InscriptionResolution.cages([leading], road["fromFrame"]["basis"])
    cage
  end

  def identity(road) do
    %{
      "road" => road["identity"],
      "roadRegistration" => road["registration"],
      "cage" => @section,
      "sourcePurchase" => [0, 1],
      "sourceInterval" => [0, 0.04],
      "developedInterval" => [0, road["developed"] * 0.04]
    }
  end

  def binding(road, holding, turn, material, revision, head) do
    Map.merge(identity(road), %{
      "holding" => holding,
      "turn" => turn,
      "material" => material,
      "revision" => revision,
      "authoredHead" => head
    })
  end

  def head(target, eye) do
    source = CardThreshold.source()
    paths = source["paths"]
    [opening] = paths["c-cage"]
    [a, b | _] = corners = Enum.take(opening, 4)
    [mouth, _slate] = hd(paths["c-mouth-to-slate"])
    [voice_from, voice_neck, voice_cup] = voice = hd(paths["c-voice"])
    medium = TraversalingPurchase.medium()
    monitor = ProjectioningManifold.reliable()["monitor"]
    opening_center = corners |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)
    direction = unit(sub(target, opening_center))
    edge = unit(sub(b, a))
    across = unit(sub(edge, scale(direction, dot(edge, direction))))
    basis = [direction, across, cross(direction, across)]
    voice_axis = unit(sub(voice_from, voice_neck))
    voice_edge = unit(sub(edge, scale(voice_axis, dot(edge, voice_axis))))
    voice_basis = [voice_axis, voice_edge, cross(voice_axis, voice_edge)]

    incoming =
      Enum.map(voice, fn point ->
        point
        |> CardThreshold.chart(voice_from, voice_basis)
        |> CardThreshold.resolve(opening_center, basis)
      end)

    civic = InscriptionResolution.leading_cage()
    source_section = civic["native"]

    local =
      &CardThreshold.chart(&1, source_section["from"]["origin"], source_section["from"]["basis"])

    toe = local.(source_section["leadingToe"])
    origin = sub(opening_center, CardThreshold.resolve(toe, [0, 0, 0], basis))
    place = &CardThreshold.resolve(local.(&1), origin, basis)
    leading = source_section["faces"] |> hd() |> Enum.map(place)
    placed_toe = place.(source_section["leadingToe"])
    opening_vertical = unit(sub(List.last(corners), a))
    opening_normal = unit(cross(edge, opening_vertical))
    span = [norm(sub(b, a)), norm(sub(List.last(corners), a))]
    opening_basis = [edge, opening_vertical, opening_normal]

    margins =
      Enum.map(leading, fn point ->
        [u, v, _] = CardThreshold.chart(point, a, opening_basis)
        Enum.zip_with([u, v], span, &min(&1, &2 - &1))
      end)

    %{
      "standing" => "reserved Head at the addressed UN-VANISHING opening",
      "qualification" =>
        "held · common mounted VOICING/Cage transform and incoming thickness unregistered",
      "cageSource" => @cage_opening_source,
      "voiceSource" => "twentieth-c-relationings.json#/paths/c-voice/0/0",
      "civicSource" => civic["source"],
      "opening" => opening,
      "openingCenter" => opening_center,
      "voiceTerminus" => voice_from,
      "bodilyOrigin" => %{
        "exactOrigin" => nil,
        "authority" => "FROM WITHIN THIS ONE CONSTITUTIONING HUMAN MACHINE PIECE",
        "source" => "TraversalingPurchase.medium/0 · Twentieth C c-voice",
        "seat" => medium["seat"],
        "sacral" => medium["sacral"],
        "hips" => medium["hips"],
        "mouth" => voice_from,
        "neck" => voice_neck,
        "rearCup" => voice_cup,
        "slate" => source["slate"]["center"],
        "monitor" => monitor,
        "cross" => CivicInstrument.source()["cross"]["point"],
        "receiver" => target,
        "qualification" => "Common source-bound bodily UN-VANISHING datum unregistered."
      },
      "voiceToOpening" => sub(opening_center, voice_from),
      "voiceToOpeningResidual" => norm(sub(opening_center, voice_from)),
      "proposedVoiceTransform" => %{
        "source" => frame(voice_from, voice_basis),
        "receiver" => frame(opening_center, basis),
        "incoming" => incoming,
        "signedDepths" => depths(incoming, opening_center, opening_normal),
        "inverseResidual" =>
          Enum.zip_with(voice, incoming, fn initial, placed ->
            ordinates = CardThreshold.chart(placed, opening_center, basis)
            norm(sub(CardThreshold.resolve(ordinates, voice_from, voice_basis), initial))
          end)
          |> Enum.max()
      },
      "capRimMargins" => margins,
      "frame" => %{"origin" => origin, "basis" => basis},
      "toe" => placed_toe,
      "toeNormalDepth" => dot(sub(placed_toe, opening_center), opening_normal),
      "toeOffset" => norm(sub(placed_toe, opening_center)),
      "leadingCap" => leading,
      "capSignedDepths" => depths(leading, opening_center, opening_normal),
      "inverseResidual" => inverse_residual(leading, origin, basis),
      "sourceInverseResidual" =>
        Enum.zip_with(leading, hd(source_section["faces"]), fn placed, original ->
          placed
          |> CardThreshold.chart(origin, basis)
          |> CardThreshold.resolve(
            source_section["from"]["origin"],
            source_section["from"]["basis"]
          )
          |> sub(original)
          |> norm()
        end)
        |> Enum.max(),
      "needle" => %{"point" => placed_toe, "toward" => target, "direction" => direction},
      "projectioningRay" => %{
        "source" => "twentieth-c-relationings.json#/paths/c-mouth-to-slate/0",
        "path" => hd(paths["c-mouth-to-slate"]),
        "slate" =>
          ClaspedSections.incidence(
            Enum.take(source["slate"]["squareWitness"], 4),
            mouth,
            unit(sub(source["slate"]["center"], mouth)),
            "A"
          )
      },
      "eyeRay" => eye
    }
  end

  @doc "Compare the retained, signed Needle shaft to the native CAGE opening."
  def needle_cage_comparison([from, toward | _], chart) when chart in ~w(A B) do
    [opening] = CardThreshold.source()["paths"]["c-cage"]
    [a, b, _, d] = face = Enum.map(Enum.take(opening, 4), &CardRelationings.point(&1, chart))
    [width, height] = dimensions = [norm(sub(b, a)), norm(sub(d, a))]
    delta = sub(toward, from)
    length = norm(delta)

    intersection =
      case ProjectioningManifold.incidence(face, from, delta) do
        %{uv: [u, v], parameter: t} = hit ->
          Map.merge(hit, %{
            edge_margin: Enum.min([u * width, (1 - u) * width, v * height, (1 - v) * height]),
            in_shaft: t >= -@tolerance and t <= 1 + @tolerance,
            signed_distance_from_tip: (t - 1) * length
          })

        nil ->
          nil
      end

    %{
      chart: chart,
      source: @cage_opening_source,
      shaft: [from, toward],
      shaft_length: length,
      opening: face,
      dimensions: dimensions,
      intersection: intersection,
      region: comparison_region(intersection),
      supported_contact: nil
    }
  end

  def needle_cage_comparison(_, _), do: nil

  defp comparison_region(%{
         in_shaft: false,
         signed_distance_from_tip: shortfall,
         edge_margin: margin
       })
       when shortfall > 0 and margin < 0,
       do: :pretending

  defp comparison_region(_), do: nil

  def read(cards, proposal, road, cage, relationings, approach, inner, eye) do
    turn = TheatreStanding.current_turn(cards)
    receipt = turn && turn["reciprocalSuccession"]
    acquired = receipt && get_in(receipt, ["road", "registration"]) == road["registration"]
    native = cage["native"]
    cap = hd(native["faces"])
    opposite = Enum.at(native["faces"], 1)
    here = ProjectioningManifold.reliable()
    wall = TransverseRegarding.waistband(Computatorium.reference(), approach, proposal)
    perch = Computatorium.ninth_join()
    valve = ClaspedSections.valve()
    station = ClaspedSections.seat_pan(valve.route.toward, "A")
    plane = road["receivingFrame"]
    view_plane = %{"center" => plane["center"], "basis" => plane["basis"]}
    footing = ProjectioningManifold.projected_footing(view_plane)
    authored = get_in(cards, ["inaugural_coming_aboard", "firstHead"])
    frame_basis = here["here"]["basis"]
    signed_bar = sub(List.last(wall.seam), hd(wall.seam))
    bar_point = add(hd(wall.seam), scale(signed_bar, 0.5))
    incoming = head(plane["center"], eye)

    inherited_contact =
      TransverseRegarding.elected_incidence(
        Computatorium.reference(),
        wall.station,
        wall.fold,
        native["centerline"],
        "A"
      )

    receiver = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == road["pocket"]))
    footprint = receiver && Map.take(receiver, ~w(key basis center footprint halfSpans signedRay))

    footing_probe =
      if footprint do
        [local_u, local_v, depth] =
          CardThreshold.chart(footing["receiving"], footprint["center"], footprint["basis"])

        [half_u, half_v] = footprint["halfSpans"]

        %{
          "receiver" => footprint,
          "local" => [local_u, local_v, depth],
          "clearances" => [half_u - abs(local_u), half_v - abs(local_v)],
          "verifiedLoad" => nil
        }
      end

    [j05, j06] = relationings["weave"]
    floor_frame = frame(j05["from"]["point"], j05["from"]["basis"])
    road_frame = frame(j06["from"]["point"], j06["from"]["basis"])
    receiver_frame = frame(j06["toward"]["point"], j06["toward"]["basis"])

    inner_rim =
      Enum.map(cap ++ opposite, fn point ->
        [u, v, depth] = CardThreshold.chart(point, inner["origin"], inner["basis"])
        %{"depth" => depth, "radialClearance" => inner["radius"] - :math.sqrt(u * u + v * v)}
      end)

    ninth_along = perch.signed_direction
    ninth_across = Computatorium.axes().across
    ninth_basis = [ninth_along, ninth_across, cross(ninth_along, ninth_across)]

    joins = [
      %{
        "joint" => "I",
        "source" =>
          "StandingLandinging inner aperture · TransverseRegarding.waistband · shared SEAM",
        "frames" => [Map.take(inner, ~w(origin basis)), frame(bar_point, frame_basis)],
        "innerRim" => inner_rim,
        "nativeAnchor" => native["from"]["origin"],
        "held" => wall.held,
        "bar" => wall.bar,
        "seam" => wall.seam,
        "nativeContact" => inherited_contact["nativeFold"],
        "electedSectionNearest" => inherited_contact["prospectiveNearest"],
        "secondContact" => nil,
        "historicalHornSeamMisses" => [0.217811440835, 0.631647616028],
        "qualification" =>
          "held · finite inner rim and second section-to-SEAM incidence unqualified"
      },
      %{
        "joint" => "II",
        "source" => perch.reference,
        "frames" => [frame(bar_point, frame_basis), frame(perch.perch, ninth_basis)],
        "mount" => perch.fitted_mount,
        "downForRegarding" => perch.down_for_regarding,
        "monitorObstruction" =>
          get_in(proposal, ["receivingFitment", "monitorObstruction"]) ||
            get_in(receipt, ["receivingFitment", "monitorObstruction"]),
        "qualification" => "held · no mounted common finite NINTH receiver and support"
      },
      %{
        "joint" => "III",
        "source" => "FurnishingSurface.ordinary_proposal/2 · signed WEDGING",
        "frames" => [
          frame(here["here"]["center"], frame_basis),
          frame(plane["center"], plane["basis"])
        ],
        "wedgings" => proposal["wedgings"],
        "address" => road["receivingAddress"],
        "bearing" => road["bearing"],
        "bearingSource" =>
          if(acquired, do: receipt["bearingSource"], else: proposal["bearingSource"]),
        "presentationExtents" => %{"there" => 4, "cross" => 2, "footing" => 2},
        "roadApertureExtents" => %{"whole" => 4, "footing" => 3},
        "qualification" => "signed computational WEDGING · swept material support unqualified"
      },
      %{
        "joint" => "IV",
        "source" => "ClaspedSections.valve/0 · HornTunneling.read/2",
        "frames" => [
          frame(valve.route.origin, frame_basis),
          frame(valve.route.toward, frame_basis)
        ],
        "station24" => station["nativeStation24"],
        "aboveClosure" => station,
        "cylinder" => ResponsiveApproach.source()["cylinder"],
        "seat" => SeatEqualization.read(cards),
        "workingTable" => proposal["workingTable"],
        "nativeValveSections" => [valve.lead_intersection, valve.station_section],
        "collar" =>
          get_in(proposal, ["receivingFitment", "collar"]) ||
            get_in(receipt, ["receivingFitment", "collar"]),
        "horn" => receipt && turn["hornTunneling"],
        "historicalFiniteEntries" => %{"valve" => 0, "collar" => 0},
        "qualification" =>
          "refused at Station 24 · ordered finite Valve exit to Collar entry missing"
      },
      %{
        "joint" => "V",
        "source" => "RoadRelationings J05/J06 · finite receiving Footing",
        "frames" => [floor_frame, road_frame, receiver_frame],
        "road" => Map.take(relationings, ~w(weave continuity)),
        "footing" => footing,
        "finiteFootingProbe" => footing_probe,
        "qualification" =>
          "signed computational Road · mounted Footing load and clearance unqualified"
      }
    ]

    tail =
      if acquired do
        %{
          "preceding" => receipt["predecessor"]["tail"],
          "current" => get_in(receipt, ["needles", "toward"]),
          "horn" => get_in(turn, ["hornTunneling", "tail"])
        }
      else
        %{
          "prospective" => native["trailingToe"],
          "aperture" => road["fromFrame"],
          "revision" => proposal["draftDigest"]
        }
      end

    %{
      "identity" =>
        if(acquired,
          do:
            receipt["ribbonSection"] ||
              binding(
                road,
                turn["holding"],
                receipt["turn"],
                receipt["material"],
                receipt["revision"],
                authored
              ),
          else:
            binding(
              road,
              proposal["holdingCourse"],
              proposal["from"],
              nil,
              proposal["draftDigest"],
              authored
            )
        ),
      "standing" =>
        cond do
          acquired -> "acquired computational receipt"
          is_binary(proposal["draftDigest"]) -> "held for material Fashioning"
          true -> "prepared"
        end,
      "reservation" => Map.put(incoming, "authored", authored),
      "section" => Map.put(native, "carrierThickness", nil),
      "sourceSpecimen" => Map.take(cage, ~w(id letter source allocation interval)),
      "ribbonWidth" => norm(sub(hd(hd(native["ribbon"])), hd(List.last(native["ribbon"])))),
      "tail" => tail,
      "joints" => Enum.map(joins, &witness_joint(&1, cap, opposite)),
      "inverseTolerance" => @tolerance
    }
  end

  defp frame(origin, basis), do: %{"origin" => origin, "basis" => basis}

  defp witness_joint(%{"frames" => frames} = joint, leading, trailing) do
    vertices = leading ++ trailing

    readings =
      Enum.map(frames, fn %{"origin" => origin, "basis" => basis} ->
        %{
          "leadingLocal" => Enum.map(leading, &CardThreshold.chart(&1, origin, basis)),
          "trailingLocal" => Enum.map(trailing, &CardThreshold.chart(&1, origin, basis)),
          "signedDepths" => depths(vertices, origin, List.last(basis)),
          "inverseResidual" => inverse_residual(vertices, origin, basis),
          "reciprocalInverseResidual" =>
            vertices
            |> Enum.map(fn point ->
              norm(
                sub(CardRelationings.native_point(CardRelationings.point(point, "B"), "B"), point)
              )
            end)
            |> Enum.max()
        }
      end)

    Map.put(joint, "sectionReadings", readings)
  end

  defp depths(points, origin, normal), do: Enum.map(points, &dot(sub(&1, origin), normal))

  defp inverse_residual(points, origin, basis) do
    points
    |> Enum.map(fn point ->
      recovered =
        point |> CardThreshold.chart(origin, basis) |> CardThreshold.resolve(origin, basis)

      norm(sub(recovered, point))
    end)
    |> Enum.max()
  end
end
