defmodule PublicSituationMachineTurnZero.Architecture.AtRestFivePocketing do
  @moduledoc "The appointed two-pane FIVE and owner-local finite Pocketing comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    DirectedHarbor,
    FirstXtLineage,
    InauguralComingAboard,
    RoomingFashion
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

  @source "CR-264 · d6cf45014d16e12008f59420eeef49c948fb849e · ZEROETH–THREE"
  @revision "cr264/two-panes-five/1"
  @squares [
    {"G-IN", "Groundward", "INLET", "F-OUT", -0.5, -0.5, 1},
    {"F-OUT", "Fieldside", "OUTLET", "G-IN", -0.5, 0.5, 1},
    {"F-IN", "Fieldside", "INLET", "G-OUT", 0.5, 0.5, -1},
    {"G-OUT", "Groundward", "OUTLET", "F-IN", 0.5, -0.5, -1}
  ]
  @boundaries {"Groundward", "Fieldside"}
  @points %{"center" => [0, 0, 0], "fieldward_pair" => [-0.5, 0, 0]}
  @lengths [0.25, 0.375, 0.5]

  def read(chart) when chart in ~w(A B) do
    squares = Enum.map(@squares, &square(&1, chart))
    {groundward, fieldside} = @boundaries

    panes =
      Enum.map([groundward, fieldside], fn name ->
        [first, second] = Enum.filter(squares, &(&1.pane == name))

        %{
          id: @revision <> "/" <> name,
          name: name,
          squares: [first.id, second.id],
          boundary:
            Enum.map(
              [left(first, 0), left(first, 1), right(second, 1), right(second, 0)],
              &sign(&1, chart)
            ),
          physical_spacing: nil
        }
      end)

    %{
      id: @revision,
      source: @source,
      chart: chart,
      panes: panes,
      squares: squares,
      courses: [["G-IN", "F-OUT"], ["F-IN", "G-OUT"]],
      region: %{
        id: @revision <> "/BETWEEN",
        office: "Interpolationing and Cushioning AS the Purchasing Surfacing at FIVE",
        unit: "dimensionless PRETEND",
        domain: [[-1, -0.5, -0.5], [1, 0.5, 0.5]],
        center: sign(@points["center"], chart),
        center_source:
          "Midpoint of corresponding ordered boundary corners in the normalized construction",
        physical_transform: nil,
        stock_correspondence: nil
      },
      points: Map.new(@points, fn {id, point} -> {id, sign(point, chart)} end),
      allowed_lengths: @lengths,
      four_office_binding: nil
    }
  end

  # The two normalized lanes abut. These are neither measured spans nor
  # transported copies of the earlier Glass stock or the accepted Screen.
  defp left(square, edge), do: raw_corner(square, -0.5, edge)
  defp right(square, edge), do: raw_corner(square, 0.5, edge)
  defp raw_corner(%{lane: x, depth: z}, offset, edge), do: [x + offset, edge - 0.5, z]

  defp square({id, pane, office, paired, x, z, direction}, chart) do
    normal = [0, 0, direction]
    v = [0, direction, 0]
    endpoints = [[x - 0.5, -0.5, z], [x + 0.5, -0.5, z], [x + 0.5, 0.5, z], [x - 0.5, 0.5, z]]
    corners = if direction == 1, do: endpoints, else: Enum.reverse(endpoints)

    %{
      id: id,
      source: @revision <> "/" <> pane <> "/" <> id,
      pane: pane,
      office: office,
      paired: paired,
      lane: x,
      depth: z,
      center: sign([x, 0, z], chart),
      corners: Enum.map(corners, &sign(&1, chart)),
      basis: Enum.map([[1, 0, 0], v, normal], &sign(&1, chart)),
      direction: sign(normal, chart),
      incidence: nil,
      height: nil,
      elevation_datum: nil,
      output_receipt: nil,
      aperture: "finite normalized Square",
      status: "PRETEND boundary · actual occurrence held"
    }
  end

  def comparison(chart, choice, here, across)
      when chart in ~w(A B) and is_map_key(@points, choice) and here in @lengths and
             across in @lengths do
    [x, y, _] = point = @points[choice]

    %{
      choice: choice,
      point: sign(point, chart),
      native: point,
      here: sign([x, y, -here], chart),
      across: sign([x, y, across], chart),
      lengths: [here, across],
      unit: "dimensionless PRETEND",
      actual_attachment: nil
    }
  end

  def comparison(_, _, _, _), do: nil

  @doc "Check the current signed first Pocketing. The admitted domain is planar."
  def own(cards, holding, registration, purchasing, chart)
      when chart in ~w(A B) and is_binary(holding) do
    with %{holding: ^holding, owner_scope: scope, occurrence: occurrence, locative: locative}
         when is_binary(scope) and is_binary(occurrence) <- registration,
         %{door: door, pocket: pocket, address: address, sequence: sequence} <- locative,
         {:ok,
          %{
            "anchor" => %{
              "door" => ^door,
              "pocket" => ^pocket,
              "address" => ^address,
              "sequence" => ^sequence
            }
          } = frame} <-
           RoomingFashion.frame(cards, holding, scope),
         [%{"key" => ^pocket} = source | _] <- InauguralComingAboard.pockets(door),
         %{
           "seat" => seat,
           "seatOccasion" => seat_event,
           "pocket" => ^pocket,
           "address" => ^address
         } <-
           FirstXtLineage.issuing_origin(cards, holding),
         %{} = footprint <- footprint(source, address, chart) do
      receipt = receipt(purchasing, holding, registration.turn, chart)
      road = registration.files.acquired
      file = road || registration.files.prepared

      binding =
        DirectedHarbor.seal(
          {@revision, occurrence, frame["identity"],
           receipt &&
             {receipt.receipt, receipt.provenance, get_in(receipt, [:material_datum, :reference])},
           file, source["key"]}
        )

      %{
        status: :ready,
        binding: binding,
        pocket: %{
          id: pocket,
          room: door,
          source: frame["one"]["source"],
          occasion: sequence,
          address: address
        },
        cob: %{count: 1, anchor: footprint.point, envelope: nil, support: nil},
        footprint: footprint,
        phase: registration.phase,
        turn: registration.turn,
        term: registration.term,
        seat: %{point: CardRelationings.point(seat, chart), occasion: seat_event},
        b58: receipt,
        file: if(file, do: Map.take(file, [:file, :folder, :revision, :status, :phase])),
        acquired_file: if(road, do: Map.take(road, [:file, :revision, :status])),
        first_missing:
          if(receipt,
            do: receipt.first_missing,
            else:
              "Reopen the owner's already-elected B58 through the exact authorized Harbor. The first Pocketing has its own planar preview."
          )
      }
    else
      _ ->
        %{
          status: :source_held,
          first_missing:
            "Recover this owner's authenticated inaugural Seat and signed first Pocketing."
        }
    end
  end

  def own(_, _, _, _, _), do: %{status: :source_held}

  @doc "Project the selected normalized point onto the signed first Pocketing plane."
  def place(%{pocket: %{id: pocket, room: door, address: [u, v]}} = read, comparison, chart)
      when chart in ~w(A B) do
    span = CardThreshold.source()["address"]["addressHalf"]
    [x, y, _] = comparison.native
    target = [u + x * span / 2, v + y * span]

    with [%{"key" => ^pocket} = source | _] <- InauguralComingAboard.pockets(door),
         %{} = section <- footprint(source, target, chart) do
      Map.merge(read, %{
        status: :preview,
        comparison: comparison,
        within: %{
          source: section.source,
          construction:
            "At the first locative address, add normalized X × addressHalf/2 to U and Y × addressHalf to V. Depth remains in the normalized FIVE domain.",
          from: read.cob.anchor,
          toward: section.point,
          address: target,
          inverse: section.inverse,
          margin: section.margin,
          envelope: nil,
          actual_transform: nil
        }
      })
    else
      _ ->
        %{
          status: :outside_footprint,
          first_missing:
            "The selected PRETEND address must lie within the signed first Pocketing boundary."
        }
    end
  end

  @doc "Compare a half-turn on the prepared FOUR after the current own B58 has been reread."
  def twist(
        %{
          status: :preview,
          binding: binding,
          comparison: %{choice: "center"},
          seat: %{point: seat, occasion: occasion},
          b58: %{
            receipt: receipt,
            center: center,
            corners: [a, b, c, d] = corners,
            seat: seat,
            seat_occasion: occasion
          }
        } = preview,
        chart
      )
      when chart in ~w(A B) and is_binary(receipt) and not is_nil(occasion) do
    first = Vector.sub(b, a)
    side = Vector.sub(d, a)
    tolerance = 1.0e-9

    with true <- Vector.norm(first) > tolerance and Vector.norm(side) > tolerance,
         true <- abs(Vector.dot(Vector.unit(first), Vector.unit(side))) < tolerance,
         true <- Vector.norm(Vector.sub(Vector.add(a, c), Vector.add(b, d))) < tolerance,
         true <- Vector.norm(Vector.sub(center, Vector.scale(Vector.add(a, c), 0.5))) < tolerance do
      axis = Vector.unit(first)
      normal = Vector.unit(Vector.cross(first, side))

      rotate = fn vector ->
        Vector.sub(Vector.scale(axis, 2 * Vector.dot(axis, vector)), vector)
      end

      turn = fn point -> Vector.add(center, rotate.(Vector.sub(point, center))) end
      opposed = Enum.map(corners, turn)
      returned = Enum.map(opposed, turn)

      inverse_error =
        Enum.zip_with(corners, returned, fn original, recovered ->
          Vector.norm(Vector.sub(original, recovered))
        end)
        |> Enum.max()

      if inverse_error <= tolerance do
        Map.put(preview, :twist, %{
          status: :pretend,
          source_revision: DirectedHarbor.seal({binding, receipt, chart, corners, center, seat}),
          center: center,
          axis: axis,
          degrees: 180,
          determinant: 1,
          ordered_four: corners,
          opposed_four: opposed,
          normals: [normal, rotate.(normal)],
          seat: seat,
          seat_to_center: Vector.sub(center, seat),
          returned_four: returned,
          inverse_error: inverse_error,
          material_attachment: nil
        })
      else
        twist_held(preview)
      end
    else
      _ -> twist_held(preview)
    end
  end

  def twist(%{status: :preview} = preview, _), do: twist_held(preview)
  def twist(read, _), do: read

  defp twist_held(preview) do
    Map.put(preview, :twist, %{
      status: :held,
      reason:
        "Elect CENTER on the current own B58 with a finite ordered prepared FOUR and authenticated Seat."
    })
  end

  defp footprint(source, [u, v] = address, chart) do
    span = CardThreshold.source()["address"]["addressHalf"]

    if abs(u) <= span and abs(v) <= span do
      point = CardThreshold.pocket_reference(source, address, chart)
      native = point["point"]
      signed = point["localView"]

      %{
        source: source["key"],
        signed_ordered_boundary:
          Enum.map(source["footprint"], &CardRelationings.point(&1, chart)),
        point: signed,
        inverse: CardRelationings.native_point(signed, chart),
        inverse_error:
          Vector.norm(Vector.sub(CardRelationings.native_point(signed, chart), native)),
        native_ordinates: point["nativeOrdinates"],
        margin:
          Enum.zip_with(
            source["halfSpans"],
            Enum.take(point["nativeOrdinates"], 2),
            &(&1 - abs(&2))
          ),
        volume: nil
      }
    end
  end

  defp receipt(
         %{receipt: id, provenance: %{holding: holding, turn: turn} = provenance} = read,
         holding,
         turn,
         chart
       )
       when is_binary(id) do
    datum =
      case read[:material_datum] do
        %{chart: ^chart, reference: reference, normal: [_, _, _]} = value
        when is_binary(reference) ->
          value

        _ ->
          nil
      end

    point = if read[:chart] == chart, do: read[:material_point]

    Map.merge(
      Map.take(read, [
        :receipt,
        :corners,
        :center,
        :seat,
        :seat_occasion,
        :first_missing,
        :ordered_vertices,
        :seat_transform,
        :support
      ]),
      %{
        material_point: point,
        material_datum: datum,
        source_material_faces: if(point && datum, do: read[:source_material_faces]),
        provenance:
          Map.take(provenance, [:screen, :file, :file_revision, :term, :turn, :registration])
      }
    )
  end

  defp receipt(_, _, _, _), do: nil

  # A/B transport the axes only. The normalized model has its own origin,
  # and no map to physical spacing or the owner's first Pocketing.
  defp sign(point, chart) do
    Vector.sub(CardRelationings.point(point, chart), CardRelationings.point([0, 0, 0], chart))
  end
end
