defmodule PublicSituationMachineTurnZero.Architecture.AtRestHairpin do
  @moduledoc "Ordered Arc comparisons and differentiated Tail offices inside an authorized CENTER stage."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    Bearingings,
    CardRelationings,
    FurnishingSurface,
    HeadTailRegistration,
    ProjectioningManifold,
    RoomingFashion,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @epsilon 1.0e-9

  def read(stage, %{reference: groundward, receiving: receiving}, frame, saved, cards) do
    chart = stage.chart

    %{reference: reference, excursion: excursion, sided_comparison: sided} =
      AtRestGlass.paired_arcs(cards, chart)

    workshop = stage.u13.workshop

    projectioning = RoomingFashion.read(frame, saved, cards)["projectioning"]

    {traversaling, election} =
      prepared_course(stage, get_in(receiving, [:files, :prepared]), frame, saved, cards)

    %{
      phase: "authorized CENTER PRETEND",
      chart: chart,
      grounding: groundward,
      registration: stage.registration,
      pathway: stage.path.receipt,
      receiving: %{screen: stage.center.screen, point: stage.center.point, turn: stage.turn},
      reference: Map.put(reference, :course, course(reference.points, workshop, stage.center)),
      historical_excursion: excursion,
      glass_sides:
        update_in(sided, [:table], fn table ->
          table
          |> Map.put(:prepared_aperture_center, stage.center.point)
          |> Map.put(
            :finished_to_prepared_aperture,
            norm(sub(table.finished_reference, stage.center.point))
          )
        end),
      traversaling: traversaling,
      u13: %{
        id: workshop.id,
        source: workshop.source,
        center: workshop.center,
        toward_receiving: stage.u13.center_relation,
        forward: workshop.forward,
        reverse: workshop.reverse,
        reciprocal_residual: abs(workshop.forward.parameter + workshop.reverse.parameter - 1),
        mounted_correspondence: nil
      },
      first_tail_pinning: %{
        office: projectioning["reservation"],
        locality: get_in(projectioning, ["reservedZeros", "tail"]),
        prospective_tail: if(traversaling, do: traversaling.terminal),
        opening: projectioning["firstMaterialOpening"]
      },
      second_tail_pinning: %{
        office: "INTERIM TAIL Confirmationing FROM DOWN UNDER",
        prepared_election: election,
        actual_end_of_instringing_menting: nil,
        confirmation: projectioning["secondMaterialConfirmation"]
      },
      first_missing:
        if(traversaling,
          do: "Source-appointed mounted U13 Stitch and pivot in this elected receiving frame",
          else: "Exact current authored TWO File, draft binding and receiving TURN"
        )
    }
  end

  def read(_, _, _, _, _), do: nil

  defp prepared_course(
         %{chart: chart, turn: turn} = stage,
         %{status: "registered", phase: "authored PRETEND"} = file,
         frame,
         saved,
         cards
       ) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    binding = RoomingFashion.draft_binding(cards)
    authored = FurnishingSurface.read(cards)["draftSource"]

    with %{"path" => path, "descriptor" => descriptor} <- authored,
         %{
           "id" => two,
           "digest" => digest,
           "binding" => ^binding,
           "authored" => %{"path" => ^path, "descriptor" => ^descriptor}
         } <- saved["two"],
         %{"from" => ^turn, "draftDigest" => ^digest} <- proposal do
      road = FurnishingSurface.road_registration(proposal)
      native = road["path"]
      forward = Bearingings.arc(native, chart)
      reverse = Bearingings.arc(Enum.reverse(native), chart)
      head_tail = HeadTailRegistration.read(proposal, road, TheatreStanding.current_turn(cards))
      terminal = get_in(head_tail, ["roadTerminal", "tail"]) || head_tail["tail"]
      signed_terminal = CardRelationings.point(terminal["point"], chart)
      terminal_arrival = terminal_meeting(forward["path"], stage.center.corners, signed_terminal)

      traversaling = %{
        source: road["source"],
        road: road["registration"],
        two: two,
        file: Map.take(file, [:file, :folder, :revision]),
        draft: digest,
        pocket: proposal["pocket"],
        address: proposal["address"],
        predecessor: frame["anchor"],
        head: stage.succession.head,
        interim_strings:
          head_tail
          |> HeadTailRegistration.interim_strings(chart)
          |> Map.merge(%{
            originating_turn: turn,
            authored_square: FurnishingSurface.read(cards)["square"],
            first_head_is_current:
              get_in(cards, ["inaugural_coming_aboard", "firstHead", "revision"]) == digest
          }),
        terminal: Map.put(terminal, "signedPoint", signed_terminal),
        terminal_arrival: terminal_arrival,
        forward: forward,
        reverse: reverse,
        course: course(forward["path"], stage.u13.workshop, stage.center),
        chart_inverse_residual:
          Enum.zip_with(native, forward["path"], fn original, signed ->
            norm(sub(original, CardRelationings.native_point(signed, chart)))
          end)
          |> Enum.max()
      }

      {traversaling, prepared_election(frame, saved, cards, proposal)}
    else
      _ -> {nil, nil}
    end
  end

  defp prepared_course(_, _, _, _, _), do: {nil, nil}

  defp prepared_election(frame, saved, cards, proposal) do
    ticket = %{
      "frame" => frame["identity"],
      "pending" => get_in(saved, ["pending", "id"]),
      "election" => get_in(saved, ["election", "id"]),
      "pin" => get_in(saved, ["election", "pinReference"])
    }

    case RoomingFashion.admit_sweep(frame, saved, cards, proposal, ticket) do
      {:ok, admitted} -> Map.take(admitted, ~w(pending election pin receiver))
      {:error, _} -> nil
    end
  end

  defp course(points, workshop, receiving) do
    %{
      workshop: finite_reciprocal(points, workshop.aperture),
      receiving: finite_reciprocal(points, receiving.corners)
    }
  end

  @doc "Read the registered Road terminal at the ordered receiving face and its reciprocal origin."
  def terminal_meeting(points, corners, terminal) do
    with [from, toward] <- Enum.take(points, -2),
         terminal_residual = norm(sub(toward, terminal)),
         true <- terminal_residual < @epsilon,
         %{inside: true, parameter: t} = forward <-
           ProjectioningManifold.incidence(corners, from, sub(toward, from)),
         %{inside: true, parameter: reverse_t} = reverse <-
           ProjectioningManifold.incidence(corners, toward, sub(from, toward)),
         true <- forward.signed * reverse.signed < 0,
         true <- abs(t - 1) < @epsilon and abs(reverse_t) < @epsilon,
         parameter_residual = abs(t + reverse_t - 1),
         point_residual = norm(sub(forward.point, reverse.point)),
         face_residual = norm(sub(forward.point, terminal)),
         true <-
           parameter_residual < @epsilon and point_residual < @epsilon and
             face_residual < @epsilon do
      %{
        segment: length(points) - 2,
        terminal: terminal,
        forward: forward,
        reverse: reverse,
        terminal_residual: terminal_residual,
        face_residual: face_residual,
        parameter_residual: parameter_residual,
        point_residual: point_residual
      }
    else
      _ -> nil
    end
  end

  @doc "Read paired finite interior cuts on the same ordered segment and face."
  def finite_reciprocal(points, corners) do
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index()
    |> Enum.flat_map(fn {[from, toward], segment} ->
      direction = sub(toward, from)

      with %{inside: true, parameter: t} = forward <-
             ProjectioningManifold.incidence(corners, from, direction),
           true <- t > 0 and t < 1,
           %{inside: true, parameter: reverse_t} = reverse <-
             ProjectioningManifold.incidence(corners, toward, sub(from, toward)),
           true <- reverse_t > 0 and reverse_t < 1,
           true <- forward.signed * reverse.signed < 0,
           parameter_residual = abs(t + reverse_t - 1),
           point_residual = norm(sub(forward.point, reverse.point)),
           true <- parameter_residual < @epsilon and point_residual < @epsilon do
        [
          %{
            segment: segment,
            forward: forward,
            reverse: reverse,
            parameter_residual: parameter_residual,
            point_residual: point_residual
          }
        ]
      else
        _ -> []
      end
    end)
  end
end
