defmodule PublicSituationMachineTurnZero.Architecture.AtRestOpening do
  @moduledoc "The local HERE, signed authored Road and finite empty Table at NINTH."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestApertureFacing,
    AtRestReceivingCourse,
    AtRestWallFacing,
    CardRelationings,
    DirectedHarbor,
    FurnishingSurface,
    InscriptionResolution,
    NinthPerch,
    ProjectioningManifold,
    ReceivedHailing,
    ResponsiveApproach,
    TwoArrows,
    TwoZeroLocalities
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def read(source, frame, cards, saved_revision, chart) do
    with %{side: receiver, proposal: proposal} <-
           ReceivedHailing.local_receiver(source, frame, cards, chart),
         %{"path" => [_, _ | _], "developed" => extent} = road when extent > @epsilon <-
           FurnishingSurface.road_registration(proposal) do
      project = &CardRelationings.point(&1, chart)
      vector = &sub(project.(&1), project.([0, 0, 0]))
      ninth = NinthPerch.reciprocal_regard()
      center = receiver.plane["center"]
      here_to_two = unit(sub(center, receiver.here))
      table = table(cards, receiver, here_to_two, project, vector)
      facing = AtRestApertureFacing.read(cards, receiver, road, table, chart)
      wall = AtRestWallFacing.read(source, frame, cards, receiver, proposal, facing, chart)

      opening = %{
        chart: chart,
        reference:
          DirectedHarbor.seal(
            {frame["identity"], source.id, saved_revision, road["registration"], receiver.plane,
             receiver.projection, facing.facing.degrees, facing.stock.placement_degrees}
          ),
        frame: frame["identity"],
        holding: frame["holding"],
        file: source.file,
        folder_path: source.folder,
        saved_revision: saved_revision,
        turn: receiver.turn,
        here: %{source: frame["one"]["source"], point: project.(receiver.here)},
        two: %{source: frame["two"]["source"], address: receiver.address, point: project.(center)},
        bearing: %{
          source: proposal["bearingSource"],
          degrees: proposal["bearing"],
          direction: vector.(here_to_two)
        },
        receiver: %{
          origin: project.(center),
          basis: Enum.map(receiver.plane["basis"], vector),
          corners: Enum.map(receiver.plane["corners"], project),
          inverse_residual: residual(receiver.plane["corners"], chart, project)
        },
        ninth: %{
          source: ninth.source,
          perch: project.(ninth.from),
          rail: %{
            from: project.(ninth.away),
            toward: project.(ninth.toward),
            direction: vector.(ninth.direction)
          }
        },
        seventh: %{phase: receiver.phase, corners: Enum.map(receiver.seventh, project)},
        fifth: table,
        aperture_facing: facing,
        wall_facing: wall,
        route: ~w(NINTH SEVENTH FIFTH TWO),
        road: road_read(road, chart, project, vector),
        holding_zeroes: zeroes(source.file, frame, project),
        prospective: nil,
        new_occupancy: 0,
        material_receipt: nil,
        tone: nil
      }

      Map.put(
        opening,
        :receiving_course,
        AtRestReceivingCourse.read(opening, cards, proposal, road)
      )
    else
      _ -> nil
    end
  end

  defp road_read(road, chart, project, vector) do
    sampled =
      InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])

    cages = InscriptionResolution.cages(sampled, road["fromFrame"]["basis"])

    letters =
      Enum.map(cages, fn cage ->
        %{
          id: cage["id"],
          letter: cage["letter"],
          word: cage["word"],
          address: cage["interval"],
          from: station(cage["native"]["from"], project, vector),
          toward: station(cage["native"]["toward"], project, vector)
        }
      end)

    path = road["path"]

    %{
      source: "FurnishingSurface.road_registration/1 · InscriptionResolution.transport/4",
      registration: road["registration"],
      civic_source: road["source"],
      developed: road["developed"],
      native: path,
      signed: Enum.map(path, project),
      inverse_residual: residual(path, chart, project),
      letters: letters,
      opening: Enum.map(Enum.take(letters, 9), & &1.id),
      broad: Enum.map(Enum.slice(letters, 3, 15), & &1.id),
      twist: Enum.at(letters, 17).id,
      return_line: Enum.map(Enum.drop(letters, 18), & &1.id),
      closure_gap: norm(sub(List.last(path), hd(path)))
    }
  end

  defp station(station, project, vector) do
    %{point: project.(station["origin"]), basis: Enum.map(station["basis"], vector)}
  end

  defp zeroes(file, frame, project) do
    head = TwoArrows.head(%{}, nil)["precedingPinning"]
    tail = ProjectioningManifold.prospective_tail(nil)

    %{
      frame: frame["identity"],
      head: %{
        source: head["source"],
        point: project.(head["point"]),
        crossing: project.(head["crossing"])
      },
      tail: %{
        source: tail["source"],
        point: project.(tail["center"]),
        edge: Enum.map(tail["edge"], project),
        groundward: TwoZeroLocalities.pointer(file),
        actual_pinning: nil
      },
      separation: norm(sub(head["point"], tail["center"]))
    }
  end

  defp table(
         cards,
         %{projection: projection, plane: plane, here: here},
         here_to_two,
         project,
         vector
       ) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    room = ResponsiveApproach.rooming_section(%{pose | locality: projection.door})

    %{source: source, upper: upper, lower: lower} =
      ResponsiveApproach.table_boundaries(pose, room)

    through = sub(hd(lower.outer), hd(upper.outer))
    inward = unit(through)

    with true <- norm(through) > @epsilon,
         %{} = entry <- boundary(upper, inward, plane),
         %{} = exit <- boundary(lower, inward, plane) do
      %{
        source: source,
        placed_anchor: project.(room.table_point),
        depth: norm(through),
        direction: vector.(inward),
        entry: signed_boundary(entry, project, vector.(scale(inward, -1))),
        exit: signed_boundary(exit, project, vector.(inward)),
        here_to_two_alignment: dot(here_to_two, inward),
        here_to_two_offsets: Enum.map([entry, exit], &dot(sub(here, hd(&1.outer)), inward)),
        transverse_pair: transverse_pair(plane, entry, exit, inward, project, vector),
        receiving_pair: nil
      }
    else
      _ -> nil
    end
  end

  defp boundary(%{outer: outer, inner: inner}, inward, plane) do
    outer_area = dot(inward, area_vector(outer))
    inner_area = dot(inward, area_vector(inner))

    if inner_area > @epsilon and outer_area - inner_area > @epsilon do
      %{
        outer: outer,
        inner: inner,
        area: outer_area - inner_area,
        rim_cut: rim_cut(outer, inner, plane)
      }
    end
  end

  defp signed_boundary(boundary, project, normal) do
    %{
      outer: Enum.map(boundary.outer, project),
      inner: Enum.map(boundary.inner, project),
      area: boundary.area,
      rim_cut:
        Enum.map(
          boundary.rim_cut,
          &Map.update!(&1, :ends, fn ends -> Enum.map(ends, project) end)
        ),
      outward: normal
    }
  end

  # Sweep the filed TWO face along its ordered V toward both Table faces.
  # The shared U intervals describe the entire family, and their midpoints
  # furnish finite witnesses without electing a material passage.
  defp transverse_pair(
         %{"center" => center, "basis" => [u, v, _], "corners" => [corner | _]},
         entry,
         exit,
         inward,
         project,
         vector
       ) do
    alignment = dot(v, inward)
    span = abs(dot(sub(corner, center), v))
    direction = if alignment > 0, do: v, else: scale(v, -1)

    if abs(alignment) > @epsilon and span > @epsilon do
      ordinate = fn cut -> Enum.min_max(Enum.map(cut.ends, &dot(sub(&1, center), u))) end

      plane_parameter = fn surface, from ->
        dot(sub(hd(surface.outer), from), inward) / abs(alignment)
      end

      bands =
        for first <- entry.rim_cut,
            last <- exit.rim_cut,
            {a, b} = ordinate.(first),
            {c, d} = ordinate.(last),
            lo = max(a, c),
            hi = min(b, d),
            hi - lo > @epsilon,
            from <- [add(add(center, scale(u, (lo + hi) / 2)), scale(direction, -span))],
            start = plane_parameter.(entry, from),
            stop = plane_parameter.(exit, from),
            start > @epsilon and stop - start > @epsilon and stop < 2 * span - @epsilon do
          %{
            u: [lo, hi],
            width: hi - lo,
            from: project.(from),
            entry: project.(add(from, scale(direction, start))),
            exit: project.(add(from, scale(direction, stop))),
            parameters: [start, stop],
            exit_margin: 2 * span - stop
          }
        end

      %{
        source: "Saved TWO · ordered receiver V through the filed FIFTH Table faces",
        direction: vector.(direction),
        span: 2 * span,
        bands: bands
      }
    end
  end

  defp area_vector([origin | _] = points) do
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.reduce([0, 0, 0], fn [a, b], sum ->
      add(sum, cross(sub(a, origin), sub(b, origin)))
    end)
    |> scale(0.5)
  end

  # Intersect each filed annular boundary with the receiver and clip to its
  # two finite in-plane extents. The hole may split the ordered line in two.
  defp rim_cut(outer, inner, %{"center" => center, "basis" => [u, v, n]} = plane) do
    with [_, _] = ends <- rim_crossings(outer, center, n),
         [a, b] <- Enum.sort_by(ends, &dot(&1, u)),
         true <- norm(sub(b, a)) > @epsilon do
      axis = unit(sub(b, a))

      spans =
        case Enum.sort(Enum.map(rim_crossings(inner, center, n), &dot(sub(&1, a), axis))) do
          [lo, hi] -> [{0, lo}, {hi, norm(sub(b, a))}]
          _ -> [{0, norm(sub(b, a))}]
        end

      bounds =
        for basis <- [u, v] do
          extent = abs(dot(sub(hd(plane["corners"]), center), basis))
          {dot(sub(a, center), basis), dot(axis, basis), extent}
        end

      for {start, stop} <- spans,
          {lo, hi} <- [Enum.reduce_while(bounds, {start, stop}, &clip_span/2)],
          hi - lo > @epsilon do
        %{ends: Enum.map([lo, hi], &add(a, scale(axis, &1))), length: hi - lo}
      end
    else
      _ -> []
    end
  end

  defp rim_crossings(ring, center, normal) do
    ring
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.flat_map(fn [a, b] ->
      p = dot(sub(a, center), normal)
      q = dot(sub(b, center), normal)

      cond do
        abs(p) < @epsilon -> [a]
        p * q < 0 and abs(q) >= @epsilon -> [add(a, scale(sub(b, a), p / (p - q)))]
        true -> []
      end
    end)
  end

  defp clip_span({origin, slope, extent}, {lo, hi}) do
    cond do
      abs(slope) > @epsilon ->
        [a, b] = Enum.sort([(-extent - origin) / slope, (extent - origin) / slope])
        {:cont, {max(lo, a), min(hi, b)}}

      abs(origin) <= extent + @epsilon ->
        {:cont, {lo, hi}}

      true ->
        {:halt, nil}
    end
  end

  defp residual(points, chart, project) do
    points
    |> Enum.map(&norm(sub(&1, CardRelationings.native_point(project.(&1), chart))))
    |> Enum.max()
  end
end
