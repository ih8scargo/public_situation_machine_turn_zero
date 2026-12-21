defmodule PublicSituationMachineTurnZero.Architecture.SeatedWedging do
  @moduledoc """
  Read the one RE-STEP from the seated end. No operation, stored pose or receipt.
  The two XT courses are ordered computational references. A stock edge needs its
  own support assignment before it can stand for either course.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestRegarding,
    AtRestRecursive,
    AtRestStorybooking,
    AtRestTableGauge,
    AtRestWall,
    CardRelationings,
    CardThreshold,
    Computatorium,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    ProjectioningManifold,
    ReciprocalRegistration,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @face_tolerance 1.0e-9

  # The elected occurrence belongs to a new draft at the retained TURN.
  # Compare its existing shaft to the elected anchor, never to an infinite
  # extension of the shaft. An anchor distance is not a face contact.
  def pointing(
        %{
          mark: %{"identity" => id},
          source: source,
          chart: chart,
          shaft_comparison: %{shaft: [a, b | _], cage_anchor: anchor} = shaft
        } = loading,
        %{binding: %{phase: "filed"} = binding} = w
      ) do
    axis = V.sub(b, a)

    with true <- binding.holding == source.holding and binding.turn == source.turn,
         true <-
           binding.file == source.file["id"] and
             binding.receiver_revision == source.receiver_revision,
         true <- shaft.cage == loading.cage_face and shaft.inverse_residual < 1.0e-9,
         length2 when length2 > 1.0e-18 <- V.dot(axis, axis) do
      t = (V.dot(V.sub(anchor, a), axis) / length2) |> max(0.0) |> min(1.0)
      nearest = V.add(a, V.scale(axis, t))
      local = CardRelationings.native_point(nearest, chart)

      %{
        reference: w.reference,
        turn: binding.turn,
        mark: id,
        occasion: source.needle_occasion,
        second_xt: w.charts[chart].second,
        parameter: t,
        nearest: nearest,
        delta: V.sub(anchor, nearest),
        gap: V.norm(V.sub(anchor, nearest)),
        inverse: V.norm(V.sub(nearest, CardRelationings.point(local, chart))),
        interval: shaft[:interval],
        crossing: shaft.crossing,
        pan_underside: pan_underside(a, b, chart),
        oag_minimum: oag_minimum(get_in(shaft, [:interval, :minimum]), chart),
        prepared_stock_contacts: AtRestRecursive.prepared_stock_contacts(chart),
        ordered_xt_stock: Map.get(w, :comparison, []),
        support: nil,
        load: nil,
        consequential_turn: nil
      }
    else
      _ -> nil
    end
  end

  def pointing(_, _), do: nil

  defp pan_underside(a, b, chart) do
    [[xl, underside, zl], [xh, _, zh]] =
      Computatorium.native_world()["stock"]["cb:seat"]["bounds"]

    [_, y, _] = from = CardRelationings.native_point(a, chart)
    [_, yy, _] = toward = CardRelationings.native_point(b, chart)
    depth = underside - y
    change = y - yy
    face_origin = [xl, underside, zl]
    signed_origin = CardRelationings.point(face_origin, chart)

    base = %{
      face: "Seat Pan underside",
      bounds: [0, 1],
      origin: signed_origin,
      outward: V.sub(CardRelationings.point([xl, underside - 1, zl], chart), signed_origin),
      depth_at_start: depth,
      depth_change: change
    }

    if abs(change) <= @face_tolerance do
      standing = if(abs(depth) <= @face_tolerance, do: :coplanar, else: :miss)
      Map.merge(base, %{standing: standing, parameter: nil, point: nil})
    else
      parameter = -depth / change
      [x, _, z] = point = V.add(from, V.scale(V.sub(toward, from), parameter))

      standing =
        if parameter >= 0 and parameter <= 1 and x >= xl and x <= xh and z >= zl and z <= zh,
          do: :intersection,
          else: :miss

      Map.merge(base, %{
        standing: standing,
        parameter: parameter,
        point: CardRelationings.point(point, chart)
      })
    end
  end

  defp oag_minimum(%{shaft: from, cage: toward}, chart) do
    [dx, dy, dz] =
      native =
      V.sub(
        CardRelationings.native_point(toward, chart),
        CardRelationings.native_point(from, chart)
      )

    diagonal = :math.sqrt(2)
    up_by = dy - dz
    out_by = diagonal * dz
    restored_z = out_by / diagonal
    restored = [dx, up_by + restored_z, restored_z]

    %{
      along: dx,
      up_by: up_by,
      out_by: out_by,
      physical_length: V.norm(restored),
      inverse_residual: V.norm(V.sub(restored, native))
    }
  end

  defp oag_minimum(_, _), do: nil

  def read(cards, holding, revision, reading) do
    with true <- is_binary(holding) and not is_nil(revision),
         %{} = origin <- FirstXtLineage.issuing_origin(cards, holding),
         %{receiver: receiver} = selected <- selected(cards, holding, reading),
         %{"seat" => seat, "sacral" => sacral} = m <- TraversalingPurchase.medium(),
         %{"seat" => ^seat, "sacral" => ^sacral} = source <- origin,
         [a, b | _] = corners <- receiver.corners,
         true <- receiver.second_xt == [a, b] do
      frame = FurnishingSurface.geometry(0)
      axes = receiver.axes
      basis = [axes.xt, axes.yt, axes.receipt_normal]
      center = selected.center
      [from, toward] = source["cylinderToComputer"]
      courses = [from, toward, a, b]
      local = Enum.map(courses, &CardThreshold.chart(&1, center, basis))
      restored = Enum.map(local, &CardThreshold.resolve(&1, center, basis))
      residual = Enum.zip_with(restored, courses, &V.norm(V.sub(&1, &2))) |> Enum.max()

      binding =
        Map.take(selected, [
          :phase,
          :turn,
          :pocket,
          :address,
          :term,
          :road,
          :file,
          :occasion,
          :material
        ])
        |> Map.merge(%{
          holding: holding,
          receiver_revision: revision,
          sequence: cards["sequence"],
          seated: origin["seatOccasion"],
          confirmation: origin["confirmation"]
        })

      reference = DirectedHarbor.seal({binding, corners, source["cylinderToComputer"]})

      # Compare ordered endpoints without rotating or translating either stock
      # part into a convenient fit. Stock labels are independent of hand IDs.
      stock = AtRestWall.xt_stock() |> Enum.sort_by(& &1["id"])

      gaps =
        Enum.zip_with(stock, Enum.chunk_every(courses, 2), fn part, line ->
          edge = Enum.map(Enum.take(part["points"], 2), &V.add(&1, part["actual_mount_offset"]))
          %{id: part["id"], edge: edge, gaps: Enum.zip_with(edge, line, &V.norm(V.sub(&1, &2)))}
        end)

      if residual < 1.0e-9 do
        %{
          reference: reference,
          comparison: gaps,
          sections: selected.sections,
          binding: binding,
          seat: %{
            human: seat,
            sacral: sacral,
            hips: m["hips"],
            ground: m["groundward"],
            machine_piece: m["machinePiece"]["id"],
            axle: Map.take(AtRestAxleSection.read(), [:origin, :width, :bore, :axial_interval]),
            contraption: Computatorium.native_world()["six"]
          },
          cubicle: cubicle(),
          charts:
            Map.new(~w(A B), fn chart ->
              project = &CardRelationings.point(&1, chart)

              {chart,
               %{
                 first: Enum.map([from, toward], project),
                 second: Enum.map([a, b], project),
                 seat: project.(seat),
                 sacral: project.(sacral),
                 center: project.(center),
                 corners: Enum.map(corners, project),
                 fifth: project.(selected.fifth)
               }}
            end),
          local: local,
          inverse: residual,
          cob: selected.cob,
          pointingable: if(binding.phase == "filed", do: reading.acquired.pointingable),
          stock:
            AtRestWall.xt_stock()
            |> Enum.map(&Map.take(&1, ~w(id office points pivot actual_mount_offset))),
          surfacing: %{
            wall: frame.lower,
            seam: frame.seam,
            bar: frame.bar,
            native_bar: frame.native_bar,
            gauge: Map.take(AtRestTableGauge.gauge(), [:office, :section, :source])
          },
          support: %{
            ordered_stock_contacts: nil,
            loaded_axle: nil,
            flap_transport: nil,
            gauge_mount: nil,
            width: nil,
            window: nil,
            arrival: nil
          }
        }
      end
    else
      _ -> nil
    end
  end

  # The caller has checked both touch IDs, finite opposite halves, the exact
  # subject, active side and socket revision. Keep this comparison ephemeral.
  def pair(cards, holding, revision, subject, preview) do
    with %{receiver_revision: ^revision, contacts: [left, right]} <- preview,
         %{reference: ref, binding: binding, charts: charts} <-
           read(cards, holding, revision, %{paired: subject}) do
      chart = charts[preview.side]

      %{
        reference: ref,
        binding: binding,
        first: chart.first,
        second: chart.second,
        contacts:
          Enum.map([left, right], fn c ->
            %{id: c.id, point: CardRelationings.point(c.point, preview.side)}
          end),
        stock_contact: nil,
        separation: 4 * abs(:math.sin(:math.pi() * (right.delta - left.delta) / 20)),
        receipt: nil
      }
    else
      _ -> nil
    end
  end

  defp selected(cards, _, %{paired: subject}) do
    with %{} = receiver <- AtRestRegarding.receiver(%{plane: subject.receiver}, "A") do
      %{
        phase: "regarding",
        turn: subject.turn,
        pocket: subject.pocket,
        address: subject.address,
        term: subject.revision,
        road: subject.source,
        file: subject.file["id"],
        occasion: cards["sequence"],
        sections: subject.course,
        receiver: receiver,
        center: subject.receiver["center"],
        fifth: AtRestStorybooking.following(cards, "A").fifth,
        cob: nil
      }
    end
  end

  # A LOCK may expose a prospect alongside the previous TURN. Never take the
  # latter's receiver for the proposed WEDGE or fall back after a refused LOCK.
  defp selected(cards, _, %{token: token, prepared: p} = r) when is_binary(token) do
    with %{receiver: receiver, road: road} = locked <-
           AtRestStorybooking.local(cards, "A", r, nil) do
      %{
        phase: "locked",
        sections:
          Enum.map(FurnishingSurface.ordinary_proposal(cards)["wedgings"], & &1["center"]),
        turn: locked.turn,
        pocket: locked.pocket,
        address: locked.address,
        term: locked.term,
        road: road,
        file: p.documented_source["descriptor"]["id"],
        occasion: cards["sequence"],
        receiver: receiver,
        center: p.plane["center"],
        fifth: AtRestStorybooking.following(cards, "A").fifth,
        cob: nil
      }
    end
  end

  defp selected(cards, holding, %{
         acquired: %{turn: index, pocket: pocket, address: address, material: material} = r
       }) do
    with %{
           "ship" => ^holding,
           "index" => ^index,
           "aperture" => ^pocket,
           "address" => ^address,
           "reciprocalSuccession" => %{"material" => ^material} = receipt
         } = turn <- TheatreStanding.current_turn(cards),
         %{turn: ^index, first_xt_lineage: %{receiver_occasion: occasion} = first} = cob <-
           AtRestStorybooking.cob(cards, "A"),
         %{second_xt: edge, corners: corners} = receiver <- AtRestRegarding.receiver(r, "A"),
         true <-
           edge == cob.second_xt and corners == first.receiver_corners and
             turn["seat"] == first.seat and turn["sacral"] == first.sacral do
      %{
        phase: "filed",
        sections:
          Enum.map(
            ProjectioningManifold.wedging(turn["precedingPlane"], r.plane["center"]),
            & &1["center"]
          ),
        turn: index,
        pocket: pocket,
        address: address,
        material: material,
        file: get_in(receipt, ~w(authoredMarks source descriptor id)),
        term: receipt["revision"],
        road: receipt["road"]["registration"],
        occasion: occasion,
        receiver: receiver,
        center: r.plane["center"],
        fifth: cob.following.fifth,
        cob:
          Map.take(cob, [
            :turn,
            :preceding,
            :opening,
            :pin,
            :rise,
            :division,
            :xt_to_xt,
            :xt_toward_yt,
            :yt_toward_yt,
            :phase
          ])
      }
    else
      _ -> nil
    end
  end

  defp selected(_, _, _), do: nil

  # Corner correspondence only. No physical relocation of either support.
  defp cubicle do
    apron = TheatreStanding.stage_apron()
    ground = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))
    floor = Enum.take(ground["boundary"], 4)
    [a, b, _, d] = apron.corners
    basis = [V.unit(V.sub(b, a)), V.unit(V.sub(d, a)), V.unit(V.cross(V.sub(b, a), V.sub(d, a)))]
    [g | _] = floor
    target = Enum.map(~w(u v normal), &ground[&1])

    projected =
      Enum.map(apron.corners, fn p ->
        CardThreshold.resolve(CardThreshold.chart(p, a, basis), g, target)
      end)

    residual = Enum.zip_with(projected, floor, &V.norm(V.sub(&1, &2))) |> Enum.max()

    %{
      extent: [1, 1, 1],
      purchases: [
        %{office: "HERE", half: 0.5, fold: 0.01, signed_endpoints: nil},
        %{office: "Projectioning", half: 0.5, fold: 0.01, signed_endpoints: nil}
      ],
      apron: apron.corners,
      source: apron.source,
      ground: floor,
      ordered_error: residual,
      mount: nil
    }
  end
end
