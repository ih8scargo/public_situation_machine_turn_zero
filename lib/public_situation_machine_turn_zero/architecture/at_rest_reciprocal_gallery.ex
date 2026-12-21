defmodule PublicSituationMachineTurnZero.Architecture.AtRestReciprocalGallery do
  @moduledoc "Both prepared approaches through the fixed ordinary Gallery Plan Door."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    InauguralComingAboard,
    InscriptionResolution,
    NeedleMixingRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @authority "eda487d73622e5f40c1675b0078068526b8adb29"
  @views %{"A" => "View A · UP THROUGH TENTH", "B" => "View B · OUT FROM TENTH"}
  @letter InscriptionResolution.curved_cage("inscription-letter-18")
  @doors Map.new(1..8, fn index ->
           id = "ROOMING/0#{index}"
           {id, CardThreshold.gallery_rotation(id)}
         end)

  def read(reading, tuple) do
    chart = tuple.chart
    gallery = tuple.gallery_handle
    local = &CardRelationings.native_point(&1, chart)

    plans =
      Map.new(@views, fn {view, label} ->
        from_native = &CardRelationings.point(&1, view)
        sign = fn point -> point |> local.() |> from_native.() end

        {view,
         %{
           label: label,
           here: Map.new(gallery.bodies.a.here, fn {key, point} -> {key, sign.(point)} end),
           orientation: NeedleMixingRegarding.terminal_orientation(view),
           prepared_head: %{
             origin: signed_optional(tuple.reseating_purchase.prepared.origin, sign),
             target: signed_optional(tuple.reseating_purchase.prepared.eye_target, sign),
             bearing: tuple.reseating_purchase.prepared.bearing,
             physical_viewpoint: nil
           },
           fixed: %{
             table: sign.(gallery.handle.placement.toward_table),
             crossing: sign.(gallery.handle.placement.origin),
             handle:
               Enum.map(
                 [gallery.handle.ordered_line.from, gallery.handle.ordered_line.toward],
                 sign
               ),
             receivers: Enum.map(InauguralComingAboard.pockets("ROOMING/01"), &receiver(&1, view))
           },
           doors: Enum.map(gallery.gallery.surveyed, &door(&1, view, sign))
         }}
      end)

    %{
      authority: @authority,
      current_chart: chart,
      order: ["B", "A"],
      relationship_terms: ["Furnishing Traversaling", "Traversaling Furnishing"],
      viewing_positions: [
        %{originator: "B", viewer: "B", role: "originating"},
        %{originator: "B", viewer: "A", role: "regarding"},
        %{originator: "A", viewer: "A", role: "originating"},
        %{originator: "A", viewer: "B", role: "regarding"}
      ],
      views: plans,
      fixed: %{
        source: gallery.gallery.source,
        frame: gallery.bodies.chart_transform,
        body_models: gallery.bodies,
        ninth_clearance: tuple.ninth_crossing.aperture,
        closing_reference:
          Map.take(tuple.cage_ray.ray, [:appointed_closure, :seam, :optical_closure]),
        table: gallery.handle.placement.toward_table,
        crossing:
          Map.take(gallery.handle.placement, [:origin, :at_1_50, :distinct_footing_purchase]),
        handle: Map.take(gallery.handle, [:ordered_line, :issuing_yt, :retained_yt_offset]),
        ordinary_receivers:
          Enum.map(InauguralComingAboard.pockets("ROOMING/01"), &receiver(&1, chart)),
        fifth: reading.placed_inscriptions.wharf,
        restep: AtRestRestep.wharf_receiving()
      },
      letter: letter(),
      local: %{
        turn: tuple.state.turn,
        card: tuple.state.card,
        prepared_head: tuple.reseating_purchase.prepared,
        filed_tail: tuple.reseating_purchase.acquired,
        ordinary_originating_face: "A",
        cross_owner_receiver: nil
      }
    }
  end

  defp door(row, chart, sign) do
    trial = @doors[row.id]
    points = row.outward ++ [row.finite.point]
    path = Enum.map(points, sign)
    [eye, first, threshold, entry] = path
    native_receivers = InauguralComingAboard.pockets(row.id)

    arc =
      for i <- 0..12 do
        rotation = trial.degrees * i * :math.pi() / (180 * 12)

        around =
          RoomRibbon.rotate(
            scale(trial.source_bearing, row.eye_to_first),
            trial.signed_axis,
            rotation
          )

        CardRelationings.point(add(trial.pivot, around), chart)
      end

    %{
      id: row.id,
      source: row.source,
      floor: Enum.map(row.floor, sign),
      jamb: Enum.map(row.opening, sign),
      from_here: path,
      toward_here: Enum.reverse(path),
      extent_order: [0, row.eye_to_first, row.eye_to_threshold, norm(sub(entry, eye))],
      signed_bearing: ClaspedSections.vector(trial.bearing, chart),
      roundabout: %{
        source: "CardThreshold.gallery_rotation/1",
        pivot: CardRelationings.point(trial.pivot, chart),
        axis: ClaspedSections.vector(trial.signed_axis, chart),
        signed_degrees: trial.degrees,
        return_degrees: trial.inverse_degrees,
        prepared_sightline_arc: arc,
        first: first,
        threshold: threshold,
        finite_door_contact: entry,
        rotated_antecedent_outline_residual: trial.outline_residual,
        intersection: Map.take(row.finite, [:uv, :inside]),
        mounted: trial.mounted
      },
      reception: %{
        native_prospects: Enum.map(native_receivers, & &1["key"]),
        cross_owner_acceptance: nil,
        reason:
          if(native_receivers == [],
            do:
              "The selected surveyed Door has no native Pocketing. Recover the signed receiver and elected predecessor.",
            else:
              "Two native locative prospects are addressable. The independent recipient, finite contact and consent remain separately elected."
          )
      },
      nearest_opposite: row.nearest_opposite,
      returned_eye: CardRelationings.native_point(eye, chart)
    }
  end

  defp receiver(pocket, chart) do
    sign = &CardRelationings.point(&1, chart)

    %{
      id: pocket["key"],
      center: sign.(pocket["center"]),
      corners: Enum.map(pocket["footprint"], sign),
      basis: Enum.map(pocket["basis"], &ClaspedSections.vector(&1, chart))
    }
  end

  defp letter do
    native = @letter["native"]
    %{"origin" => origin, "basis" => [axis | _] = basis} = native["from"]
    [face | _] = native["faces"]
    marked_edge = Enum.take(face, 2)

    charts =
      Map.new(@views, fn {chart, _} ->
        sign = &CardRelationings.point(&1, chart)
        signed_basis = Enum.map(basis, &ClaspedSections.vector(&1, chart))

        trials =
          Map.new([90, -90, 180], fn degrees ->
            rotate = &RoomRibbon.rotate(&1, axis, degrees * :math.pi() / 180)
            move = fn p -> add(origin, rotate.(sub(p, origin))) end

            {Integer.to_string(degrees),
             %{
               face: Enum.map(face, &sign.(move.(&1))),
               marked_edge: Enum.map(marked_edge, &sign.(move.(&1))),
               basis:
                 Enum.map(basis, fn vector -> ClaspedSections.vector(rotate.(vector), chart) end)
             }}
          end)

        {chart,
         %{
           origin: sign.(origin),
           face: Enum.map(face, sign),
           marked_edge: Enum.map(marked_edge, sign),
           basis: signed_basis,
           handedness: handedness(signed_basis),
           inverse_residual:
             Enum.map(face, &norm(sub(CardRelationings.native_point(sign.(&1), chart), &1)))
             |> Enum.max(),
           detached_rolls: trials
         }}
      end)

    %{
      id: @letter["id"],
      glyph: @letter["letter"],
      interval: @letter["interval"],
      source: @letter["source"],
      office: "Same source order in either chart · outgoing PRETEND roll independently compared",
      charts: charts,
      applied_roll: nil,
      mounted_receiver: nil
    }
  end

  defp signed_optional(nil, _sign), do: nil
  defp signed_optional(point, sign), do: sign.(point)

  defp handedness([a, b, c]), do: dot(cross(a, b), c)
end
