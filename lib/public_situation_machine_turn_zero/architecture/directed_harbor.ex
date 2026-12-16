defmodule PublicSituationMachineTurnZero.Architecture.DirectedHarbor do
  @moduledoc "A particular on the existing TWO, and a separate read of the appointed outer section."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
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
      selected: selection && metadata(source, selection),
      order: ~w(eye light),
      offices: if(selection && turn, do: passages(turn, cards, face)),
      direction: "YT TOWARD YT, TOWARD HERE, FROM OVER ACROSS THERE",
      support: if(turn, do: support(cards, turn, face))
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

  defp support(cards, turn, face) do
    with %{"cupToCollar" => cup, "valve" => valve} = collar <-
           CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], turn, face) do
      [a, b, _, d] = transported = cup["transported"]
      normal = cross(sub(b, a), sub(d, a))
      route = valve["nativeThrough"]
      local = Enum.map(cup["purchases"], &CardThreshold.chart(&1, cup["cup"], cup["cupBasis"]))

      %{
        yt: collar["ytTowardYt"],
        opening: collar["openedAt"],
        sail: cup["purchases"],
        cup: cup["cup"],
        local: local,
        transported: transported,
        area: norm(normal),
        inverse: cup["inverseResidual"],
        valve: route,
        attachment: valve["matchedAttachment"],
        signed_gap: dot(unit(normal), sub(route["collarPlane"]["origin"], a)),
        second_pocket_contact: nil
      }
    end
  end
end
