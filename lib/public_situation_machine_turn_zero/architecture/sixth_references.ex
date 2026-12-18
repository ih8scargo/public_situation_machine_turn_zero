defmodule PublicSituationMachineTurnZero.Architecture.SixthReferences do
  @moduledoc "The appointed SIXTH references and the separate evidence of a particular recorded TURN."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestStorybooking,
    Bearingings,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClosingFraming,
    ClaspedSections,
    Computatorium,
    GroundwardUpstanding,
    InscriptionResolution,
    OrdinaryFraming,
    ProjectioningManifold,
    SameMaterialSource,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @appointment "15488e85e69800a01570f8d29a753466cce55392"
  @epsilon 1.0e-9

  def read(cards, chart, workshop, reliable_six) do
    %{
      office: "THIS ONE STANDINGING LANDINGING FROM HERE",
      authority: @appointment,
      chart: chart,
      xt_to_yt: curved_reference(workshop, chart),
      yt_to_xt: wall_reference(chart),
      screen: screen_comparison(chart),
      framing: framing_comparisons(chart),
      return_reference:
        Map.merge(trace(reliable_six["path"], chart), %{
          source: "AnchoredProjectioning.tongue/2 · Return ALONG THROUGH SIX · PRETEND",
          mounted: reliable_six["engagement"]
        }),
      turn: current_turn(cards, chart)
    }
  end

  defp curved_reference(workshop, chart) do
    caging =
      InscriptionResolution.letters()
      |> Enum.slice(2, 2)
      |> Enum.map(fn letter ->
        cage = InscriptionResolution.curved_cage(letter["id"])
        native = cage["native"]

        %{
          id: cage["id"],
          interval: cage["interval"],
          source: cage["source"],
          course: trace(native["centerline"], chart),
          boundary_faces:
            Enum.take(native["faces"], 2)
            |> Enum.map(fn corners -> Enum.map(corners, &CardRelationings.point(&1, chart)) end)
        }
      end)

    %{
      inscription: "XT TO YT",
      toward: "XT TOWARD YT OVER ACROSS XT TO YT",
      appointed: "Doll Upstanding Stand source review",
      workshop: %{
        source: workshop.source,
        id: workshop.id,
        course: trace(workshop.material, chart),
        reference_arc: trace(workshop.arc, chart),
        attached: workshop.attached
      },
      letter_caging: caging,
      doll_source: GroundwardUpstanding.doll_source(),
      mounted_stand: nil,
      required: "Signed Caging and Screen placement at the Doll Stand remains due."
    }
  end

  defp wall_reference(chart) do
    wall = CardMotor.source()["wall"]
    measures = Computatorium.measures()
    collar = Enum.find(Computatorium.registration().inscriptions, &(&1.id == "yt-to-xt"))
    control = trace(collar.points, chart)
    surveyed = trace(wall["path"], chart)

    boundary = Enum.find(ClosingFraming.offices(), &(&1.key == "acquiredCeiling"))
    boundary_chart = if(chart == "A", do: boundary.a, else: boundary.b)

    %{
      inscription: "YT TO XT",
      toward: "YT TOWARD XT OVER ACROSS YT TO XT",
      identity: wall["id"],
      appointed_extent: measures.cubical,
      face_offices: ["Situationing Stage Floor", "ROUNDABOUT Gallery Ceiling"],
      surveyed: Map.put(surveyed, :source, wall["source"]),
      difference_from_appointed: measures.cubical - surveyed.developed,
      collar: Map.put(control, :source, collar.source),
      closure_control: Map.put(boundary_chart, :source, boundary.source),
      mounted_wall: nil,
      required: "The same signed SIX-extent Wall boundary with both mounted face offices."
    }
  end

  defp screen_comparison(chart) do
    sign = &CardRelationings.point(&1, chart)
    reliable = ProjectioningManifold.reliable()
    screen = reliable["monitor"]
    [a, b, c, _] = screen["corners"]
    [left, right] = Computatorium.reference().seam
    seam = scale(add(left, right), 0.5)
    center = screen["center"]

    %{
      source: "ProjectioningManifold.reliable/0 · monitor, HERE and the working SEAM",
      center: sign.(center),
      toward_here: trace([center, reliable["here"]["center"]], chart),
      corners: Enum.map(screen["corners"], sign),
      diagonal_over_edge: norm(sub(c, a)) / norm(sub(b, a)),
      seam: sign.(seam),
      center_from_seam: sub(sign.(center), sign.(seam)),
      mounted_cob_offset: nil
    }
  end

  defp framing_comparisons(chart) do
    medium = TraversalingPurchase.medium()
    [needle_from | _] = medium["needle"]
    valve = ClaspedSections.valve()
    seat = medium["seat"]
    sacral = medium["sacral"]
    up = ProjectioningManifold.bearing_axis()

    %{
      needle_from_to_valve_height: Enum.at(sub(needle_from, valve.flap.site), 1),
      needle_from_to_valve_vector:
        ClaspedSections.vector(sub(needle_from, valve.flap.site), chart),
      seat_one: trace([seat, add(seat, scale(up, Computatorium.measures().cob_up))], chart),
      sacral_from_seat_height: Enum.at(sub(sacral, seat), 1),
      sacral_from_seat: trace([seat, sacral], chart),
      working_card_extent: Computatorium.measures().working_card,
      point_fifteen_identity: nil
    }
  end

  defp current_turn(cards, chart) do
    with %{turn: turn} <- SameMaterialSource.read(cards),
         %{} = event <- OrdinaryFraming.restep_event(cards, turn),
         %{current: current, previous: previous} = tail <-
           AcquiredTail.course(cards, turn, chart),
         {:ok, deformation} <- AtRestStorybooking.replay(turn),
         %{} = quadrangling <- quadrangling(turn, chart) do
      pin = tail.pin
      address_separation = if(previous, do: norm(sub(previous.tail, pin)))

      %{
        standing: "recorded",
        index: current.turn,
        event: event,
        quadrangling: quadrangling,
        seventh: seventh(turn, deformation, current.phase, chart),
        cob: %{
          retained_reference: previous,
          traversaling: current,
          pin: pin,
          address_separation: address_separation,
          closing_segment: get_in(tail, [:roundabout, :tail_closure]),
          mounted_return: get_in(tail, [:roundabout, :supported_return])
        }
      }
    else
      _ -> unavailable_turn(TheatreStanding.current_turn(cards))
    end
  end

  defp seventh(turn, deformation, phase, chart) do
    %{"center" => center, "basis" => basis} = turn["plane"]

    {_, _, local, axes, _, carried} =
      TraversalingPurchase.seventh_transfer(center, basis, turn["regarding"])

    placed = Enum.map(local, &CardThreshold.resolve(&1, center, axes))

    %{
      phase: phase,
      source: trace(deformation["source"], chart),
      placed_without_coupling: trace(placed, chart),
      carried: trace(carried, chart),
      coupling_displacements:
        Enum.zip_with(placed, carried, &ClaspedSections.vector(sub(&2, &1), chart)),
      inverse_residual: deformation["inverse"],
      variance: get_in(turn, ["anchored", "seven"])
    }
  end

  defp unavailable_turn(nil), do: %{standing: "AT REST", index: 0, acquired: nil}

  defp unavailable_turn(turn) do
    %{
      standing: "held",
      index: turn["index"],
      required: "One source-bound ordinary RE-STEP, its signed Motor Card and replayable SEVENTH."
    }
  end

  defp quadrangling(turn, chart) do
    plane = turn["plane"]
    receipt = turn["reciprocalSuccession"]
    points = plane["corners"]

    with [_, _, _, _] <- points,
         [_, _, _, _] = restored <- receipt["inverseToA"],
         true <- points == receipt["faceA"],
         true <- Enum.map(points, &CardRelationings.point(&1, "B")) == receipt["faceB"],
         true <- Enum.zip_with(points, restored, &norm(sub(&1, &2))) |> Enum.max() < @epsilon do
      ProjectioningManifold.corner_regard(
        %{
          origin: plane["center"],
          source: "CardMotor · filed reciprocalSuccession",
          registration: plane
        },
        "lower-left",
        chart
      )
      |> Map.take([:source, :entrances, :circuit, :legs, :diagonals])
      |> Map.put(:projectionings, receipt["sequence"])
    end
  end

  defp trace(path, chart) do
    arc = Bearingings.arc(path, chart)
    signed = arc["path"]

    %{
      signed: signed,
      reciprocal: Enum.reverse(signed),
      developed: arc["developed"],
      chord: arc["chord"],
      inverse_residual:
        Enum.zip_with(path, signed, fn original, point ->
          norm(sub(original, CardRelationings.native_point(point, chart)))
        end)
        |> Enum.max()
    }
  end
end
