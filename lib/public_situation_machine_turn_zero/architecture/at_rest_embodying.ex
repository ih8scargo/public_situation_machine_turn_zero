defmodule PublicSituationMachineTurnZero.Architecture.AtRestEmbodying do
  @moduledoc "Finite body and Pocketing comparison for the Common Diorama PRETEND."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @body_source "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @external_resource Path.expand("../../../" <> @body_source, __DIR__)
  @landmarks @external_resource |> File.read!() |> Jason.decode!() |> Map.fetch!("landmarks")
  @pockets_source "twentieth-c-relationings.json#/pockets"

  def read(cards, medium) do
    bodily = AtRestBodilySection.read()
    [initial | _] = pockets = CardThreshold.source()["pockets"]
    key = get_in(cards || %{}, ["pocket", "key"])
    pocket = if key, do: Enum.find(pockets, &(&1["key"] == key)), else: initial
    axes = Computatorium.axes()
    monitor = medium["here"]["wedging"]
    seat = medium["seat"]
    sacral = medium["sacral"]
    optical = [medium["eye"], medium["projectioning"]]
    # Two ordered unit legs already stand in the Monitor frame. This
    # comparison does not supply a measured mounted body-to-Monitor joint.
    diagonal = add(axes.across, [0, 1, 0])
    hands = Enum.map([{"L", "XT"}, {"R", "YT"}], &hand(&1, axes.across))
    arc = SnailBody.reference_arc()
    lily = Enum.map([{12, 24}, {36, 48}], &landing(arc.samples, &1))
    [from, toward] = bodily.pointing["outComparison"]

    %{
      source: @pockets_source,
      body_source: @body_source,
      scope: if(key, do: "Current registered Pocketing", else: "Prepared reference Pocketing"),
      pocket: pocket && pocket["key"],
      half_depth: pocket && depth(pocket["footprint"]),
      body_mount: nil,
      footprint_mount: nil,
      charts:
        Map.new(~w(A B), fn chart ->
          point = &CardRelationings.point(&1, chart)

          {chart,
           %{
             seat: point.(seat),
             sacral: point.(sacral),
             monitor: point.(monitor),
             seat_to_sacral: directed(seat, sacral, chart),
             sacral_to_monitor: directed(sacral, monitor, chart),
             unit_diagonal: directed(monitor, add(monitor, diagonal), chart),
             hands: Enum.map(hands, &sign_hand(&1, point)),
             eye_light: signed_segment(optical, point),
             planes: planes(pocket, chart),
             pointer: directed(from, toward, chart),
             oag: directed(bodily.table, add(bodily.table, scale(axes.out, 0.01)), chart)
           }}
        end),
      lily: %{
        source: arc.version,
        chart: "Workshop source",
        intervals: lily,
        outgoing: "FROM HERE OVER ACROSS TOWARD THERE",
        returning: "FROM THERE OVER ACROSS TOWARD HERE",
        mapping: nil
      }
    }
  end

  def read(cards), do: read(cards, TraversalingPurchase.medium())

  defp hand({side, office}, across) do
    [elbow, wrist, grasp] = Enum.map(~w(elbow wrist fingers), &Map.fetch!(@landmarks, side <> &1))
    sign = if side == "L", do: -1, else: 1

    %{
      side: side,
      office: office,
      joints: [elbow, wrist, grasp],
      ear: Map.fetch!(@landmarks, side <> "ear"),
      # Two preview contacts on the filed aggregate finger anchor.
      index: grasp,
      thumb: add(grasp, scale(across, sign * 0.02))
    }
  end

  defp sign_hand(hand, point) do
    %{
      hand
      | joints: Enum.map(hand.joints, point),
        ear: point.(hand.ear),
        index: point.(hand.index),
        thumb: point.(hand.thumb)
    }
  end

  defp depth([a, b, _, d]), do: min(norm(sub(b, a)), norm(sub(d, a))) / 2

  defp planes(nil, _), do: []

  defp planes(%{"footprint" => [a, b, _, d] = corners}, chart) do
    u = sub(b, a)
    v = sub(d, a)
    normal = unit(cross(u, v))
    half_depth = depth(corners)

    for index <- [-1, 0, 1] do
      offset = scale(normal, half_depth * index)

      %{
        index: index,
        depth: half_depth * index,
        basis: Enum.map([unit(u), unit(v), normal], &ClaspedSections.vector(&1, chart)),
        widths: [norm(u), norm(v)],
        corners: Enum.map(corners, &CardRelationings.point(add(&1, offset), chart)),
        bounds: [[0, 1], [0, 1]]
      }
    end
  end

  defp signed_segment([from, toward], point), do: [point.(from), point.(toward)]

  defp directed(from, toward, chart) do
    [a, b] = points = Enum.map([from, toward], &CardRelationings.point(&1, chart))

    %{
      endpoints: points,
      delta: sub(b, a),
      return: sub(a, b),
      length: norm(sub(b, a)),
      inverse_residual: norm(sub(CardRelationings.native_point(b, chart), toward))
    }
  end

  defp landing(samples, {first, last}) do
    a = Enum.at(samples, first).point
    b = Enum.at(samples, last).point

    %{
      addresses: [first, last],
      reverse_addresses: [last, first],
      from: a,
      toward: b,
      delta: sub(b, a),
      return: sub(a, b),
      chord: norm(sub(b, a))
    }
  end
end
