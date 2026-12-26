defmodule PublicSituationMachineTurnZero.Architecture.ReSeatingThroughSix do
  @moduledoc "Source-bound CENTER staging within an existing authorized Hailing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestGaugeStationing,
    AtRestIncidencePlate,
    AtRestSeventhBridge,
    AtRestTableGauge,
    AtRestStorybooking,
    CardMotor,
    CardRelationings,
    DirectedHarbor,
    Computatorium,
    FurnishingSurface,
    HeadTailRegistration,
    ProjectioningLaw,
    ProjectioningManifold,
    TheatreStanding,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @epsilon 1.0e-9

  def readiness(cards, chart) when chart in ~w(A B) do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    turn = TheatreStanding.current_turn(cards)

    with {:ok, workshop} <- ProjectioningLaw.workshop_projection(law, chart) do
      pin = if turn, do: AcquiredTail.course(cards, turn, chart)
      signed = law.u13.charts[chart]

      %{
        workshop: workshop,
        source: Map.take(law.u13, [:authority, :office, :normalized_center]),
        bearing: signed.zeroeth,
        tines: signed.tines,
        turn: (turn && turn["index"]) || 0,
        acquired: if(pin, do: Map.take(pin, [:pin, :current, :previous, :purchase_from]))
      }
    end
  end

  @doc "Stage toward the receiving owner's exact current CENTER from the verified Hailing."
  def stage(
        %{registration: registration, projected_hailing: hailing, prepared_screen: screen} =
          receipt,
        %{kind: "acquired", turn: turn, term: term, file: file, folder: folder},
        origin,
        {receiver, saved, cards},
        %{"chart" => chart, "registration" => registration, "center" => elected} = request
      )
      when chart in ~w(A B) do
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)

    with true <- Map.get(request, "direction", "inward") == "inward",
         true <- Map.get(request, "term", term) == term,
         %{own_two: center, receiving_screen: corners} <- hailing.charts[chart],
         [x, y, z] when is_number(x) and is_number(y) and is_number(z) <- elected,
         true <- norm(sub(elected, center)) < @epsilon,
         true <-
           norm(sub(center, sign.(CardRelationings.native_point(screen.receiver.origin, "B")))) <
             @epsilon,
         %{"revision" => ^term, "road" => %{"registration" => road}, "material" => material} <-
           turn["reciprocalSuccession"],
         pathway <- retained_pathway(saved, cards, origin, receiver, term, road),
         true <- Map.get(request, "pathway_receipt", pathway) == pathway,
         bearing when is_number(bearing) <- turn["bearing"],
         %{turn: local_turn} = u13 <- readiness(cards, chart),
         {:ok, bar} <-
           CardMotor.regard_bar(cards, CardMotor.originating_bar(cards, chart, nil), "0") do
      card = CardMotor.face(6, chart)
      rail = Enum.map(hd(card["paths"]), sign)

      %{"landinging" => landing, "sourceRevision" => landing_revision} =
        VolumetricStanding.registration()

      six =
        case ProjectioningLaw.six_local_projection(rail, corners, chart) do
          {:ok, cut} ->
            %{card: card["id"], cut: cut}

          {:error, reason} ->
            %{card: card["id"], refusal: reason, comparisons: compare(rail, corners, chart)}
        end

      gauge = AtRestTableGauge.station_reference(center, chart)
      accepted_section = selected_section(receipt)

      stationing =
        AtRestGaugeStationing.read(chart, %{
          registration: registration,
          screen: screen.reference,
          term: term,
          road: road,
          selected_section: accepted_section
        })

      center_relation = %{
        from: u13.workshop.center,
        toward: center,
        displacement: sub(center, u13.workshop.center)
      }

      {:ok,
       %{
         office: "RE-SEATING FOR STAGING",
         chart: chart,
         registration: registration,
         direction: %{from: origin["identity"], toward: receiver["identity"]},
         supplying_here: retained_here(origin, sign),
         receiving_here: retained_here(receiver, sign),
         paired_cob: paired_cob(receipt, chart),
         center: %{
           point: center,
           native: native.(center),
           corners: corners,
           screen: screen.reference
         },
         bar: %{
           from: bar.from,
           toward: center,
           direction: sub(center, bar.from),
           held: bar.curve.held
         },
         path: %{
           receipt: pathway,
           road: road,
           file: file,
           folder: folder,
           term: term,
           material: material,
           selected_section: accepted_section,
           bearing: %{native: bearing, signed: if(chart == "A", do: bearing, else: -bearing)}
         },
         u13: Map.put(u13, :center_relation, center_relation),
         six:
           Map.put(six, :landinging, %{
             revision: landing_revision,
             base: sign.(landing["base"]),
             top: sign.(landing["top"]),
             diameter: landing["diameter"]
           }),
         oag_station: %{
           appointment: DirectedHarbor.direction(),
           registration: registration,
           phase: "RE-SEATING FOR STAGING",
           chart: chart,
           issuing: %{turn: turn["index"], term: term, road: road, file: file},
           receiving: %{turn: local_turn, own_here: retained_here(receiver, sign).center},
           pathway_receipt: pathway,
           bearing: %{from: bar.from, toward: center, vector: sub(center, bar.from)},
           gauge: gauge,
           stationing: stationing,
           pretend_three: AtRestTableGauge.pretend_three(gauge, chart)
         },
         seventh_bridge: AtRestSeventhBridge.read(turn, stationing),
         incidence_plate: AtRestIncidencePlate.read(cards, chart),
         succession: prospective_succession(cards, chart, sign),
         turn: local_turn,
         acquisition: nil
       }}
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def stage(_, _, _, _, _), do: {:error, :unauthorized_pathway}

  # The accepted Hailing carries one finite run in the two prepared frames.
  defp selected_section(%{
         bounds: [first, last],
         order: order,
         registration: registration,
         correspondence: %{offered_endpoints: [_, _, _, _, _, _, _, _] = points}
       })
       when is_integer(first) and is_integer(last) and first >= 0 and last > first and
              is_binary(order) and is_binary(registration) do
    residuals = Enum.flat_map(points, &[&1.forward_residual, &1.reverse_residual])

    if Enum.all?(residuals, &(is_number(&1) and &1 >= 0 and &1 < @epsilon)) do
      %{
        registration: registration,
        source_order: order,
        authored_extent: [first + 1, last],
        ordered_ends: %{near: Enum.take(points, 4), far: Enum.drop(points, 4)},
        inverse_residual: Enum.max(residuals),
        scope: :prepared_frame_correspondence
      }
    end
  end

  defp selected_section(_), do: nil

  defp prospective_succession(cards, chart, sign) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    current = TheatreStanding.current_turn(cards)
    continuation = HeadTailRegistration.read(proposal, road, current)
    head = continuation["head"]
    tail = get_in(current, ["reciprocalSuccession", "headTail", "tail", "point"])
    terminal = continuation["tail"]["point"]

    %{
      chart: chart,
      phase: continuation["acquisition"],
      road: road["registration"],
      head: %{source: head["source"], toward: sign.(head["projected"]["toward"])},
      retained_tail: if(tail, do: sign.(tail)),
      prospective_terminal: sign.(terminal),
      camera: sign.(Computatorium.reference().camera),
      next_turn: continuation["nextTurn"]
    }
  end

  # Only fields already presented by the accepted Hailing are carried into the pair.
  defp paired_cob(%{issuing: from, receiving: toward, reference_bar: bar}, chart) do
    %{
      ft: cob_endpoint(from, chart, "FT · Furnishing Traversaling"),
      tf: cob_endpoint(toward, chart, "TF · Traversaling Furnishing"),
      reference_course: %{
        source: bar.reference.source,
        chord: bar.reference.chord,
        points: if(chart == "A", do: bar.reference.here, else: bar.reference.over_across)
      }
    }
  end

  defp paired_cob(_, _), do: nil

  defp cob_endpoint(%{chart: prior, screen: screen} = rendered, chart, role) do
    signed =
      Enum.map(screen, fn point ->
        point |> CardRelationings.native_point(prior) |> CardRelationings.point(chart)
      end)

    Map.take(rendered, [:turn, :provenance])
    |> Map.merge(%{role: role, opening: signed, phase: rendered.phase.office})
  end

  defp retained_here(frame, sign) do
    square = ProjectioningManifold.reliable()["here"]

    %{
      grounding: frame["reservationScope"],
      holding: frame["holding"],
      origin: Map.take(frame["anchor"] || %{}, ~w(door pocket address)),
      center: sign.(square["center"]),
      corners: Enum.map(square["corners"], sign)
    }
  end

  defp retained_pathway(saved, cards, origin, receiver, term, road) do
    receipts = Map.values(saved["pathwayReceipts"] || %{})
    from = origin["identity"]
    toward = receiver["identity"]

    matches =
      for %{"from" => ^from, "toward" => ^toward, "digest" => ^term} = receipt <- receipts,
          %{road: ^road, term: ^term, id: id} <- [
            AtRestStorybooking.visit(cards, receiver, receipt)
          ],
          do: id

    case matches do
      [id] -> id
      _ -> nil
    end
  end

  defp compare(rail, corners, chart) do
    rail
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index()
    |> Enum.map(fn {[a, b], index} ->
      {from, toward} = if chart == "A", do: {a, b}, else: {b, a}

      %{
        segment: [index, index + 1],
        hit: ProjectioningManifold.incidence(corners, from, sub(toward, from))
      }
    end)
  end
end
