defmodule PublicSituationMachineTurnZero.Architecture.DirectedHarbor do
  @moduledoc "A particular on the existing TWO, and a separate read of the appointed outer section."
  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestStorybooking,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    DirectedSleeve,
    SameMaterialCourse,
    FurnishingSurface,
    VisitingTupleShip
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, cross: 2, norm: 1, dot: 2, unit: 1]

  def seal(data), do: FurnishingSurface.digest(:erlang.term_to_binary(data, [:deterministic]))

  def source(frame, kind, draft, turn, filed \\ nil) do
    text = draft["text"]
    file = draft["authored"]["descriptor"]
    phase = AtRestStorybooking.phase(turn)

    with true <- is_binary(text) and is_binary(file["revision"]),
         true <- draft["digest"] == FurnishingSurface.digest(text),
         true <-
           is_map(frame["anchor"]) and
             (kind == "filed" or frame["two"]["source"] == draft["source"]),
         true <- kind == "filed" or frame["two"]["address"] == draft["address"],
         true <-
           is_nil(turn) or (is_map(phase) and match?({:ok, _}, AtRestStorybooking.replay(turn))) do
      id = seal({frame["identity"], kind, draft["id"], draft["digest"], file, phase, filed})

      %{
        id: id,
        kind: kind,
        text: text,
        extent: String.length(text),
        turn: turn,
        phase: phase,
        filed: filed,
        file: Map.take(file, ~w(id revision)),
        term: draft["digest"],
        folder: draft["authored"]["path"],
        pocket: frame["two"]["source"],
        index: if(turn, do: turn["index"], else: frame["antecedent"]["turn"])
      }
    else
      _ -> nil
    end
  end

  # Retain only the ordered range, never a second copy of the selected String.
  def fashion(source, %{"start" => first, "count" => count, "bearing" => bearing})
      when is_integer(first) and is_integer(count) and first > 0 and count in 1..256 and
             bearing in ["provision", "need-for-provision"] do
    if first + count - 1 <= source.extent and
         String.trim(String.slice(source.text, first - 1, count)) != "" do
      %{"source" => source.id, "start" => first, "count" => count, "bearing" => bearing}
    end
  end

  def fashion(_, _), do: nil

  def current(%{id: id} = source, %{"harborLooking" => lookings}) do
    record = lookings[id]
    occasion = record && record["occasion"]

    with true <- is_binary(occasion),
         %{} = selection <- fashion(source, record),
         true <- Map.put(selection, "occasion", occasion) == record do
      record
    else
      _ -> nil
    end
  end

  def current(_, _), do: nil

  # This allowlist is the complete private derivative. File paths, full
  # authored text, seat, history, ROOMING and invitation stay outside it.
  def metadata(source, %{"start" => first, "count" => count} = selection) do
    %{
      purpose: "harbor-regard",
      file: source.file,
      pocket: source.pocket,
      turn: source.index,
      phase: source.phase,
      extent: [first, first + count - 1],
      bearing: selection["bearing"],
      particular: String.slice(source.text, first - 1, count),
      reference: seal({source.id, selection})
    }
  end

  @doc "Outread only the staged, authorized lesson range and its agreed CENTER."
  def shared_study(source, meta, receipt) do
    %{
      phase: "staged · RE-SEATING",
      source: Map.take(meta, [:reference, :file, :extent, :particular, :turn]),
      term: source.term,
      charts:
        Map.new(receipt.projected_hailing.charts, fn {chart, view} ->
          {chart, %{center: view.own_two}}
        end)
    }
  end

  @doc "Compare the offered range with the recipient's current, explicitly elected range."
  def literal_comparison(offer, own_source, recipient_room) do
    with %{} = selection <- current(own_source, recipient_room) do
      own = metadata(own_source, selection)

      %{
        basis: "exact authored graphemes in the two elected ranges",
        offered: Map.take(offer, [:extent, :turn, :reference]),
        own: Map.take(own, [:extent, :turn, :reference]),
        same_text: own.particular == offer.particular
      }
    end
  end

  # The nonce distinguishes repeated issues for exactly the same selection.
  # Do not expose the nonce, recipient key, profile, invitation or private frame.
  def record(grant) do
    %{
      reference: seal({:outgoing, grant["from"], grant["binding"], grant["nonce"]}),
      issued: grant["issuedAt"],
      response: grant["response"] || "unreturned",
      received: is_binary(grant["acceptance"])
    }
  end

  def live?(%{"issuedAt" => t}, now, age) when is_integer(t),
    do: t * 1000 <= now and now <= (t + age) * 1000

  def live?(_, _, _), do: false

  def outgoing(saved, ref) do
    Enum.find_value(saved["pathwayOffers"] || %{}, fn
      {"harbor:" <> id, %{"recipient" => id} = g} -> if record(g).reference == ref, do: g
      _ -> nil
    end)
  end

  # This account stays with the custodian. Only metadata/2 may cross.
  def inquiry(source, frame, saved, selection) do
    receipts = saved["pathwayReceipts"] || %{}
    particular = selection && metadata(source, selection)

    # Consult only this custodian's record for this exact occasion. An old
    # entry cannot tell us whether the other Holding is still available.
    answers =
      for {_, grant} <- saved["pathwayOffers"] || %{},
          particular != nil,
          grant["from"] == frame["identity"],
          grant["binding"] == particular.reference,
          do: grant

    %{
      particular: %{
        reference: particular && particular.reference,
        extent: particular && particular.extent,
        private_regard: "available",
        replace_or_withdraw: if(selection, do: "available", else: "unavailable"),
        hailing_preview: if(selection, do: "available", else: "confirm marks first"),
        issuing: "separate election and current recipient required",
        recorded_outcomes: Enum.frequencies_by(answers, &(&1["response"] || "unanswered")),
        outgoing:
          answers
          |> Enum.filter(&is_binary(&1["nonce"]))
          |> Enum.map(&record/1)
          |> Enum.sort_by(&{&1.issued, &1.reference}, :desc),
        hailing_receipts: Enum.count(answers, &is_binary(&1["acceptance"])),
        material_receipt: "separate Cartridge required",
        relinquishment: "undetermined",
        draft_on_original: "unappointed",
        alter_or_forward: "unappointed",
        license: "undetermined"
      },
      holding: frame["holding"],
      rooming: frame["identity"],
      pocket: source.pocket,
      address: frame["two"]["address"],
      term: source.term,
      folder: source.folder,
      looking: if(selection, do: "confirmed", else: "unelected"),
      received_here: Enum.count(receipts, fn {_, r} -> r["toward"] == frame["identity"] end),
      draft_only:
        Enum.any?(saved["agentGrants"] || %{}, fn {_, g} ->
          g["rooming"] == frame["identity"] and g["draftOnly"] == true
        end)
    }
  end

  def direction, do: "YT TOWARD YT FROM HERE"

  def read(source, frame, cards, saved, face) do
    selection = current(source, saved)
    turn = source.turn
    signed = if face == "A", do: "pointA", else: "pointB"
    [one, two] = Enum.map(~w(one two), &frame[&1][signed])

    %{
      source: source.id,
      kind: source.kind,
      file: source.file,
      turn: source.index,
      phase: source.phase,
      extent: source.extent,
      chart: face,
      from: one,
      toward: two,
      bearing: sub(two, one),
      occasion: selection && selection["occasion"],
      inquiry: inquiry(source, frame, saved, selection),
      selected: selection && metadata(source, selection),
      continuity: if(source.kind == "acquired", do: AcquiredTail.course(cards, turn, face)),
      order: ~w(eye light),
      offices: if(selection && turn, do: passages(turn, cards, face)),
      direction: "YT TOWARD YT, TOWARD HERE, FROM OVER ACROSS THERE",
      appointed_bearing: direction(),
      support: if(turn, do: support(cards, source, selection, face))
    }
  end

  # The initial Regard uses this receiver's own signed TWO and actual pose.
  # Only the chosen metadata crosses. The other Human's optics stay private.
  def visitor(cards, frame) do
    alias PublicSituationMachineTurnZero.Architecture.{ResponsiveApproach, EmbodiedRegarding}
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "B")

    %{
      chart: "B",
      from: frame["one"]["pointB"],
      toward: frame["two"]["pointB"],
      bearing: frame["offsetB"],
      light: body["light"]["origin"],
      eye: body["eye"]["origin"]
    }
  end

  defp passages(turn, cards, face) do
    # Clip once in native stock. Re-clipping after sign conversion can choose
    # a different first vertex on the same polygon at roundoff.
    with %{wedging: %{offices: offices}} <-
           VisitingTupleShip.regard(cards, "A", turn["plane"], turn["deformation"]["carried"]) do
      for {key, office} <- offices, into: %{} do
        region =
          case office.sight do
            %{ordered: true, passage: %{polygon: polygon} = p} ->
              Map.put(p, :signed, Enum.map(polygon, &CardRelationings.point(&1, face)))

            _ ->
              nil
          end

        {key, region}
      end
    else
      _ -> nil
    end
  end

  defp comparison(_, _, nil, _), do: nil

  defp comparison(cards, source, selection, cloth) do
    with %{near: near, far: far} = section <-
           SameMaterialCourse.selected_faces(
             cards,
             source.turn,
             source.term,
             selection["start"],
             selection["count"]
           ) do
      traces = fn plane -> Enum.zip_with(near, far, &DirectedSleeve.trace(&1, &2, plane, "A")) end

      %{
        bounds: section.bounds,
        identities: section.identities,
        inverse: section.inverse,
        cloth: traces.(cloth),
        seventh: traces.(source.turn["deformation"]["carried"])
      }
    end
  end

  defp support(cards, source, selection, face) do
    turn = source.turn

    with %{"cupToCollar" => cup, "valve" => valve} = collar <-
           CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], turn, "A") do
      # Preserve the original ordered Cloth for all intersections with J06.
      # Sign the presentation only after measuring both in the same frame.
      sign = &CardRelationings.point(&1, face)
      [a, b, _, d] = transported = cup["transported"]
      normal = cross(sub(b, a), sub(d, a))
      route = valve["nativeThrough"]
      local = Enum.map(cup["purchases"], &CardThreshold.chart(&1, cup["cup"], cup["cupBasis"]))

      %{
        chart: face,
        comparison_chart: "A",
        yt: Enum.map(collar["ytTowardYt"], sign),
        opening: collar["openedAt"],
        sail: Enum.map(cup["purchases"], sign),
        cup: sign.(cup["cup"]),
        local: local,
        transported: Enum.map(transported, sign),
        area: norm(normal),
        inverse: cup["inverseResidual"],
        native_valve: route,
        attachment: valve["matchedAttachment"],
        signed_gap: dot(unit(normal), sub(route["collarPlane"]["origin"], a)),
        selected_section: comparison(cards, source, selection, transported),
        second_pocket_contact: nil
      }
    end
  end
end
