defmodule PublicSituationMachineTurnZero.Architecture.ContinuityProduction do
  @moduledoc """
  Join the existing signed Card, surface_open and Cabinet readings on demand.
  A selection never runs a Motor command. The prospective Card and the actual
  source and destination of a purchase may be different.
  """
  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, scale: 2, sub: 2]

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCornering,
    AtRestAxleRegarding,
    AtRestBodilySection,
    AtRestFootings,
    AtRestGroundwardGallery,
    AtRestOagRegarding,
    AtRestRestep,
    AtRestStorybooking,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    FurnishingSurface,
    ClosingFraming,
    ConjointDiorama,
    ConjointRegard,
    HeldPurchase,
    InscriptionResolution,
    OrdinaryFraming,
    ProjectioningManifold,
    ResoundingReadiness,
    RetainedFifth,
    SameMaterialSource,
    SeventhStaging,
    TerminalBearinging
  }

  @bunting InscriptionResolution.model()

  def valid?(nil, _, _), do: true

  def valid?(request, ordinal, chart) do
    face = CardMotor.face(ordinal, chart)
    request == %{"from" => face["id"], "return" => face["returnTo"]}
  end

  defp face(n, chart),
    do: Map.take(CardMotor.face(n, chart), ~w(id register returnTo source anchoredTurnIndex))

  def navigation(cards, ordinal, chart) do
    selected = face(ordinal, chart)

    %{
      from: face(cards["ordinal"], chart),
      toward: selected,
      reciprocal: face(ordinal, if(chart == "A", do: "B", else: "A")),
      next:
        if("next" in CardRelationings.available(ordinal, chart, cards["piece"]),
          do: face(ordinal + 1, chart)
        ),
      station: nil
    }
  end

  def read(%{ordinal: n, chart: chart} = reading, %{cards: cards} = context, h) do
    line = navigation(cards, n, chart)
    source_line = source_line(cards, context, chart)

    line =
      Map.merge(line, %{
        source_line: source_line,
        seated: AtRestAxleRegarding.seated_reference(chart)
      })

    if n == 9 do
      projection = ConjointRegard.projection(h, chart)

      Map.merge(line, %{
        optics: Map.drop(projection, [:stations]),
        stations:
          Enum.map(projection.stations, fn station ->
            Map.put(
              station,
              :office,
              cond do
                station.index < 8 -> "retained"
                station.index == 8 -> "boundary"
                true -> "projection-both"
              end
            )
          end),
        preparation: preparation(cards, chart),
        material: standing(reading, context),
        sections: %{
          body: AtRestBodilySection.resurfacing(chart),
          bellows: AtRestGroundwardGallery.bellows(cards, chart),
          bunting: @bunting
        }
      })
    else
      line
    end
  end

  def preparation(cards, chart) do
    f = AtRestFootings.read(cards)

    trials =
      Enum.zip_with(f.footings, f.filed_trials, fn foot, file ->
        Map.take(foot, [:station, :awake, :acquired, :extent])
        |> Map.merge(Map.take(foot.trial, [:minimum_center_height, :material_length]))
        |> Map.merge(%{
          normal: file["ordered_normal_#{chart}"],
          margin: file["prepared_footprint_margin"],
          support: file["mounted_support"]
        })
      end)

    %{
      trials: trials,
      extent: f.extent,
      interference: f.interference.reason,
      intervals: Enum.map(f.signed_intervals, &Map.take(&1, [:first, :last, :developed, :chord])),
      reverse: length(f.reverse),
      wedges: length(f.intervals),
      filed: Map.take(ClosingFraming.read(chart), ~w(acquiredCeiling approachingFloor residual))
    }
  end

  @doc "Read the one acquired /02 Line through the existing ten Card Segmentations."
  def source_line(cards, %{holding: holding} = context, chart)
      when chart in ["A", "B"] and is_binary(holding) do
    owner = context[:owner]
    receiver = context[:receiver_revision] || get_in(context, [:context, :receiver_revision])
    source_line(cards, holding, chart, owner, if(is_list(receiver), do: Enum.take(receiver, 3)))
  end

  def source_line(_, _, _), do: nil

  def source_line(cards, holding, chart, owner, expected)
      when chart in ["A", "B"] and is_binary(holding) and is_binary(owner) do
    with %{binding: binding, marks: marks, turn: %{"ship" => ^holding, "index" => index} = turn} <-
           SameMaterialSource.read(cards),
         true <- binding.turn == index,
         true <- binding.material == get_in(turn, ["reciprocalSuccession", "material"]),
         true <- binding.term == get_in(turn, ["reciprocalSuccession", "revision"]),
         %{"path" => [_ | _] = path, "registration" => registration} = road <-
           FurnishingSurface.acquired_road(turn),
         %{"authoredOrigin" => origin} <- turn["reciprocalSuccession"],
         true <- origin["holding"] == holding,
         true <- origin["material"] == binding.material,
         true <- origin["authoredRevision"] == binding.term,
         true <- origin["folderPath"] == binding.folder,
         true <- origin["descriptor"]["id"] == binding.file["id"],
         true <- origin["descriptor"]["revision"] == binding.file["revision"],
         {:ok, %{"cardMotor" => ^cards, "folder" => %{"id" => ^holding}} = standing} <-
           Grounding.read(owner),
         issuing <- Grounding.zeroeth_issuing(owner, holding, cards, expected),
         issuance <- issuing[chart],
         true <-
           is_nil(issuance) or
             (issuance.current_file.source == origin["descriptor"]["source"] and
                issuance.current_file.revision == origin["descriptor"]["revision"]) do
      a = Enum.map(path, &CardRelationings.point(&1, "A"))
      b = Enum.map(path, &CardRelationings.point(&1, "B"))
      inverse_a = Enum.map(a, &CardRelationings.native_point(&1, "A"))
      inverse_b = Enum.map(b, &CardRelationings.native_point(&1, "B"))
      course = retained_course(road, chart)
      interim = interim(turn, chart)

      %{
        registration: registration,
        material: binding.material,
        turn: index,
        holding: holding,
        file: %{
          id: binding.file["id"],
          revision: binding.file["revision"],
          source: origin["descriptor"]["source"],
          path: origin["folderPath"]
        },
        authored_revision: binding.term,
        pocket: binding.pocket,
        address: binding.address,
        origin: %{
          authored_source: %{
            holding: origin["holding"],
            file_id: origin["descriptor"]["id"],
            file_revision: origin["descriptor"]["revision"],
            authored_revision: origin["authoredRevision"]
          },
          zeroeth_issuing:
            if(issuance,
              do:
                Map.take(issuance, [
                  :needle_occasion,
                  :originating_file,
                  :current_file,
                  :inaugural
                ])
            )
        },
        segmentationings: %{first: 0, last: 9, count: 10},
        addresses: segmentation_addresses(chart),
        marks: Enum.map(marks, &Map.take(&1, ~w(identity address))),
        mark_reservation: AtRestCornering.marks(cards),
        surfacing: surfacing(standing, expected, marks, course, chart),
        course: course,
        regarding: AtRestOagRegarding.acquired_line(course, chart),
        e_appointment: %{
          extent: 1,
          allocation: %{here: 0.5, over_across: 0.5},
          ordered_lines: nil
        },
        collar: collar(cards, turn, chart),
        interim: interim,
        crossing: AtRestOagRegarding.crossing_preview(cards, interim, chart),
        succession: succession(cards, turn, chart),
        resounding: Map.drop(ResoundingReadiness.cupping(cards, index), [:prepared]),
        native: path,
        projected: %{a: a, b: b},
        returned: %{a: inverse_a, b: inverse_b},
        inverse_residual: max_residual(path, inverse_a, inverse_b),
        exact_return: %{
          holding: holding,
          turn: index,
          material: binding.material,
          file_id: binding.file["id"],
          file_revision: binding.file["revision"],
          authored_revision: binding.term,
          registration: registration
        }
      }
    else
      _ -> nil
    end
  end

  def source_line(_, _, _, _, _), do: nil

  defp collar(cards, turn, chart) do
    turns = cards["traversaling_purchase"]["turns"]

    case CollarRegistration.acquired(turns, turn, chart) do
      nil ->
        nil

      reading ->
        tracks =
          for address <- ~w(xtToXt xtTowardYt ytTowardYt ytToXt) do
            [from, toward] = points = reading[address]
            native = Enum.map(points, &CardRelationings.native_point(&1, chart))
            returned = Enum.map(native, &CardRelationings.point(&1, chart))

            %{
              address: address,
              from: from,
              toward: toward,
              direction: sub(toward, from),
              extent: norm(sub(toward, from)),
              inverse_residual: Enum.zip_with(points, returned, &norm(sub(&1, &2))) |> Enum.max()
            }
          end

        %{
          opened_at: reading["openedAt"],
          cloth: reading["cupToCollar"],
          valve: reading["valve"],
          tracks: tracks,
          recurrence: reading["pinning"],
          crossing: reading["crossing"],
          successor: TerminalBearinging.read(cards) != nil,
          mounted_cavity: nil
        }
    end
  end

  # This exposes the graphemes only during the current authenticated Line read.
  # Legacy geometry-only calls without a live resource revision keep their old result.
  defp surfacing(
         %{"scope" => scope, "revision" => revision, "cardMotor" => %{"sequence" => sequence}},
         [scope, revision, sequence],
         marks,
         %{receiver_reference: receiver},
         chart
       ) do
    monitor = ProjectioningManifold.reliable()["monitor"]
    [_, _, normal] = monitor["basis"]

    %{
      marks: Enum.map(marks, &Map.take(&1, ~w(identity address mark))),
      receiver: receiver,
      glass: %{
        source: "ProjectioningManifold.reliable/0#/monitor",
        corners: Enum.map(monitor["corners"], &CardRelationings.point(&1, chart)),
        normal: ClaspedSections.vector(normal, chart),
        physical_binding: nil
      },
      e14_geometry: nil,
      mark_distance: nil
    }
  end

  defp surfacing(_, _, _, _, _), do: nil

  defp interim(%{"reciprocalSuccession" => receipt}, chart) do
    head = get_in(receipt, ~w(headTail head projected point))
    tail = get_in(receipt, ~w(headTail tail point))
    terminal = get_in(receipt, ~w(stringingCustody chaining terminal))

    if is_list(head) and is_list(tail) and terminal == tail do
      [
        %{glyph: "0", office: "HEAD OF STRING", reference: CardRelationings.point(head, chart)},
        %{glyph: "I", office: "TAIL OF STRING", reference: CardRelationings.point(tail, chart)}
      ]
    end
  end

  defp succession(cards, turn, chart) do
    pose = AtRestStorybooking.following(cards, chart)
    staging = SeventhStaging.observation(cards, turn["ship"])
    terminal = TerminalBearinging.read(cards)

    %{
      fifth: pose.fifth,
      potential_cob_mark: pose.tip,
      authored_mark_point: nil,
      phase: AtRestStorybooking.phase(turn),
      seventh: staging,
      preceding_terminal:
        if(terminal, do: Map.take(terminal, [:terminal_address, :head_address])),
      receiver_27: nil
    }
  end

  defp segmentation_addresses(chart) do
    for index <- 0..9 do
      %{
        index: index,
        address: CardMotor.face(index, chart)["id"],
        predecessor: if(index > 0, do: CardMotor.face(index - 1, chart)["id"]),
        reciprocal: CardMotor.face(index, if(chart == "A", do: "B", else: "A"))["id"]
      }
    end
  end

  defp retained_course(
         %{
           "path" => path,
           "interval" => [zero, limit],
           "receivingFrame" => %{"basis" => [_, _, normal], "center" => center}
         },
         chart
       )
       when zero == 0 and is_number(limit) and limit > 0 do
    full = Enum.dedup(path)
    knots = full |> SnailBody.prefix(limit) |> Enum.dedup()
    {intervals, end_distance} = signed_intervals(knots, chart)

    # The filed path describes the whole Road. NAV-STEP uses only its registered prefix.
    if intervals != [] and abs(end_distance - limit) <= 1.0e-9 do
      {filed, developed} = signed_intervals(full, chart)

      %{
        interval: [zero, limit],
        zero: CardRelationings.point(hd(knots), chart),
        intervals: intervals,
        filed: %{intervals: filed, developed: developed},
        receiver_reference: %{
          center: CardRelationings.point(center, chart),
          normal: ClaspedSections.vector(normal, chart)
        },
        mark_distance_binding: nil
      }
    end
  end

  defp retained_course(_, _), do: nil

  defp signed_intervals(path, chart) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index(1)
    |> Enum.map_reduce(0, fn {[from, toward], index}, distance ->
      delta = sub(toward, from)
      extent = norm(delta)
      next = distance + extent
      tangent = ClaspedSections.vector(scale(delta, 1 / extent), chart)
      signed = CardRelationings.point(toward, chart)

      row = %{
        index: index,
        predecessor: index - 1,
        from: CardRelationings.point(from, chart),
        point: signed,
        extent: extent,
        distance: next,
        tangent: tangent,
        reverse_tangent: scale(tangent, -1),
        inverse_residual: norm(sub(toward, CardRelationings.native_point(signed, chart)))
      }

      {row, next}
    end)
  end

  defp max_residual(native, a, b) do
    Enum.zip_with([native, a, b], fn [original, returned_a, returned_b] ->
      max(norm(sub(original, returned_a)), norm(sub(original, returned_b)))
    end)
    |> Enum.max(fn -> 0.0 end)
  end

  # Only the current authenticated scope supplies the lock, Motor and desk.
  # Neither the private identifiers nor the ledger leave this join.
  def standing(%{chart: chart} = reading, %{
        identity: :recognized,
        owner: owner,
        holding: holding,
        cards: cards,
        context: %{restep: restep}
      }) do
    with %{cards: ^cards, folder: %{"id" => ^holding}} <- Grounding.diorama_standing(owner) do
      %{
        staged: staged(chart, owner, holding, cards, restep),
        confirmed: confirmed(reading, owner, holding, cards, restep)
      }
    else
      _ -> nil
    end
  end

  def standing(_, _), do: nil

  defp staged(
         "A",
         owner,
         holding,
         cards,
         %{token: token, pending_buttoning: %{}, prepared: p} = restep
       )
       when is_binary(token) do
    with true <- AtRestRestep.current_buttoning?(owner, holding, cards, restep),
         %{phase: "prepared"} = local <- AtRestStorybooking.local(cards, "A", restep, nil) do
      %{
        preceding: local.turn,
        marks: local.count,
        corners: local.receiver.corners,
        fraction: p.prepared_fraction,
        following: AtRestStorybooking.following(cards, "A"),
        head: p.head["projected"]["point"],
        tail: p.tail["point"],
        interval: p.reservation["interval"]
      }
    else
      _ -> nil
    end
  end

  defp staged(_, _, _, _, _), do: nil

  defp confirmed(
         %{chart: chart, purchase: %{state: "acquired", continuity: %{} = line} = held},
         owner,
         holding,
         cards,
         %{acquired: a}
       ) do
    with %{turn: t} = source <- SameMaterialSource.read(cards),
         true <- holding == t["ship"] and held.turn == t["index"],
         %{phase: "acquired"} = local <- AtRestStorybooking.local(cards, chart, nil, source),
         true <-
           {local.term, local.pocket, local.address, local.road} ==
             {a.draft_revision, a.pocket, a.address, a.reservation["registration"]},
         %{"sameFrame" => true, "receiver" => receiver} <-
           get_in(t, ~w(reciprocalSuccession conJointing continuity)),
         true <-
           receiver["point"] == a.plane["center"] and receiver["basis"] == a.plane["basis"] and
             receiver["address"] == [a.pocket, a.address],
         {:ok, %{desk: desk}} <- Grounding.cabinet(owner, :ft),
         %{} = receipt <- receipt(cards, desk, t),
         %{tunnel: %{} = tunnel, buttoning: %{} = button, paired: %{} = pair} <-
           ConjointRegard.section_at(cards, t, chart, HeldPurchase.signed_cap(source, chart)) do
      framing = ConjointDiorama.framing(cards, chart)

      %{
        turn: local.turn,
        marks: local.count,
        receipt: receipt,
        cob: AtRestStorybooking.cob(cards, chart),
        tail: line,
        phase: held.phase,
        opening: button.opened,
        tunnel: tunnel.opened,
        sixth: tunnel.invariant,
        frame: Map.take(framing, [:floor, :ceiling, :approaching_floor, :completed]),
        receiver: Map.take(local.receiver, [:axes, :corners]),
        fifth: RetainedFifth.read(cards, t, chart),
        bodily: Map.take(local.optics, [:sections, :pivot, :sacral]) |> Map.put(:hip_update, nil),
        cup: pair.origin,
        collar: pair.receiving,
        independent_cup: pair.independent_cup,
        cage: pair.cage.id,
        letter_phase: pair.letter_phase
      }
    else
      _ -> nil
    end
  end

  defp confirmed(_, _, _, _, _), do: nil

  def receipt(cards, desk, t) do
    index = t["index"]
    holding = t["ship"]
    material = get_in(t, ~w(reciprocalSuccession material))

    with true <- desk.scope == holding and desk.turn == index,
         [event] <-
           Enum.filter(
             cards["events"],
             &(&1["operation"] == "surface_open" and &1["reading"]["index"] == index)
           ),
         true <-
           event["side"] == "A" and
             OrdinaryFraming.opening?(cards, t, event, material),
         n when n in 0..9 <- event["toward"]["ordinal"],
         from when from in 0..9 <- event["from"]["ordinal"],
         true <- from == n,
         face = face(n, "A"),
         true <- event["reference"] == face["id"] and event["source"] == face["source"],
         [file] <-
           Enum.filter(
             desk.files,
             &(&1["turn"] == index and &1["holding"] == holding and &1["material"] == material)
           ),
         true <- file["availability"] == "verified" and is_binary(file["reference"]),
         [move, save] <-
           Enum.filter(
             desk.events,
             &(&1["turn"] == index and &1["operation"] in ["surface_open", "preserve"])
           ),
         true <-
           {move["kind"], save["kind"]} == {"trajectory", "custody"} and
             save["occasion"] == move["occasion"] + 1,
         true <- save["secureReference"] == file["reference"],
         true <-
           Enum.all?([move, save], fn row ->
             row["operationOccasion"] == event["occasion"] and row["face"] == "A" and
               row["holding"] == holding and
               row["origin"] == t["origin"] and row["aperture"] == t["aperture"] and
               row["source"] == face["source"] and row["material"] == material
           end) do
      %{
        approach: approach(cards, event, n),
        occasion: event["occasion"],
        trajectory: move["occasion"],
        custody: save["occasion"],
        from: face(from, "A")["id"],
        toward: face["id"]
      }
    else
      _ -> nil
    end
  end

  # Look back only as far as the last face change. Selection establishes
  # navigation provenance, never the authority to open a surface.
  defp approach(cards, event, n) do
    previous =
      Enum.find(cards["events"], fn e ->
        e["occasion"] < event["occasion"] and
          (e["operation"] == "surface_open" or e["from"]["ordinal"] != e["toward"]["ordinal"])
      end)

    with %{
           "operation" => op,
           "side" => "A",
           "from" => %{"ordinal" => old},
           "toward" => %{"ordinal" => ^n}
         }
         when op in ["card", "next"] and old in 0..9 <- previous,
         true <-
           previous["reference"] == event["reference"] and previous["source"] == event["source"],
         true <-
           op == "card" or
             (old + 1 == n and previous["reading"]["fromFace"] == face(old, "A")["id"]) do
      %{occasion: previous["occasion"], from: face(old, "A")["id"], toward: previous["reference"]}
    else
      _ -> nil
    end
  end
end
