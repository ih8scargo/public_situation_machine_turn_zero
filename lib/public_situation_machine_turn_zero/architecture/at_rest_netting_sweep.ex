defmodule PublicSituationMachineTurnZero.Architecture.AtRestNettingSweep do
  @moduledoc "The appointed finite PRETEND comparison of the retained Crossing and Groundward edge."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ProjectioningManifold,
    ReceivedHailing,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  # The same native finite-opening precision used by ProjectioningManifold.incidence/3.
  @epsilon 1.0e-9

  def references(ground, chart) do
    [from, toward | _] = ground.grounded_here.corners
    [_, _, up] = ground.grounded_here.basis
    sign = &CardRelationings.point(&1, chart)
    survey = ResponsiveApproach.source()
    eye = survey["pointer"]["from"]

    %{
      edge: %{
        source: ground.grounded_here.source,
        endpoints: [from, toward],
        down: scale(up, -1),
        up: up,
        extent: norm(sub(toward, from))
      },
      axle: %{
        source: "responsive-registration.json#/pointer/from",
        ground: ground.grounded_here.center,
        eye: sign.(eye),
        points:
          for {door, index} <- Enum.with_index(survey["doors"]) do
            %{
              id: door["id"],
              source: "responsive-registration.json#/doors/#{index}/threshold",
              first: sign.(door["first"]),
              point: sign.(door["threshold"]),
              bearing: ClaspedSections.vector(door["bearing"], chart),
              radius: norm(sub(door["threshold"], eye)),
              inverse: sign.(door["threshold"]) |> CardRelationings.native_point(chart)
            }
          end
      }
    }
  end

  def comparison(%{edge: edge} = references, crossing, %{corners: locked}, chart) do
    screens = ResponsiveApproach.source()["screens"]
    sign = &CardRelationings.point(&1, chart)
    filed_cross = Enum.map(Enum.take(screens["here"], 4), sign)
    filed_perch = Enum.map(screens["perch"], sign)
    [from, toward] = edge.endpoints
    tangent = unit(sub(toward, from))
    entering = frame(filed_cross)
    target = frame(filed_perch)
    original = frame(locked)
    down = edge.down

    # The filed here and perch screens give corresponding ordered bases. Carry
    # the actual selected HERE surface through that rigid map, with the current
    # locked frame seated in the same comparison using its own ordered basis.
    with true <-
           Enum.zip(crossing, filed_cross)
           |> Enum.all?(fn {actual, filed} -> norm(sub(actual, filed)) <= @epsilon end),
         true <- norm(sub(hd(target.basis), tangent)) <= @epsilon,
         true <- norm(add(Enum.at(target.basis, 1), down)) <= @epsilon,
         true <- abs(dot(sub(from, target.center), List.last(target.basis))) <= @epsilon do
      compared = Enum.map(crossing, &transpose(&1, entering, target))
      carried = Enum.map(locked, &transpose(&1, original, target))
      ordered = compared ++ carried
      scores = Enum.map(ordered, &dot(sub(&1, from), down))
      longitudinal = Enum.map(ordered, &dot(sub(&1, from), tangent))
      {trailing, leading} = Enum.min_max(scores)

      %{
        source:
          "responsive-registration.json#/screens/here → /screens/perch · rigid signed PRETEND",
        original: original,
        entering: entering,
        receiver: target,
        crossing: compared,
        framing: carried,
        finite: Enum.all?(longitudinal, &(&1 >= -@epsilon and &1 <= edge.extent + @epsilon)),
        scores: scores,
        last_contact: -trailing,
        # Use only the filed framing span to supply view travel beyond contact.
        travel: max(0, -trailing) + leading - trailing,
        references: references
      }
    else
      _ -> nil
    end
  end

  def comparison(_, _, _, _), do: nil

  @doc "Register both ordered source frames before any affine displacement."
  def centered(%{entering: centered, original: locked}, reading, elected) do
    corners = reading.crossing.corners
    seat = reading.seat
    toward = sub(centered.center, seat)

    %{
      crossing: source_frame(centered, corners),
      locked: source_frame(locked, elected.corners),
      ordered_face_references: length(corners) + length(elected.corners),
      signed_normal_dot: dot(List.last(centered.basis), List.last(locked.basis)),
      seated_to_regarding: %{
        from: seat,
        toward: centered.center,
        direction: toward,
        reverse_endpoints: [centered.center, seat],
        reverse_direction: sub(seat, centered.center),
        seat_in_centered_basis: CardThreshold.chart(seat, centered.center, centered.basis)
      },
      opposite_face_correspondence: opposite_faces(centered, locked, reading, elected)
    }
  end

  def centered(_, _, _), do: nil

  defp opposite_faces(near, rear, reading, elected) do
    near_frame = %{"center" => near.center, "basis" => near.basis}
    rear_frame = %{"center" => rear.center, "basis" => rear.basis}
    [a, b, c, d] = reading.crossing.corners
    [e, f, g, h] = elected.corners

    %{
      qualification: :registered_face_comparison,
      near: %{
        source: reading.crossing.source,
        ordered_four: [a, b, c, d],
        center: near.center,
        normal: List.last(near.basis)
      },
      rear: %{
        source: elected.reference,
        ordered_four: [e, f, g, h],
        center: rear.center,
        normal: List.last(rear.basis)
      },
      near_toward_rear: %{
        direction: sub(rear.center, near.center),
        boundary: ReceivedHailing.face_coordinates([a, b, c, d], near_frame, rear_frame)
      },
      rear_toward_near: %{
        direction: sub(near.center, rear.center),
        boundary: ReceivedHailing.face_coordinates([h, g, f, e], rear_frame, near_frame)
      },
      opposite_regard: %{degrees: 180, ordered_local_signs: [-1, 1, -1]},
      common_mounted_boundary: nil,
      first_missing: :same_occurrence_finite_opposite_face_mate
    }
  end

  defp source_frame(%{center: center, basis: basis} = frame, [a, b, c, d] = corners) do
    offsets =
      for point <- corners do
        local = CardThreshold.chart(point, center, basis)
        inverse = CardThreshold.resolve(local, center, basis)

        %{
          point: point,
          outward: sub(point, center),
          extent: norm(sub(point, center)),
          local: local,
          returned: inverse,
          residual: norm(sub(point, inverse))
        }
      end

    Map.merge(frame, %{
      corners: offsets,
      ordered_edges: Enum.zip_with(corners, [b, c, d, a], &norm(sub(&2, &1))),
      diagonals: [norm(sub(c, a)), norm(sub(d, b))]
    })
  end

  @doc "Test one affine interval of a live, fixed-frame PRETEND sweep."
  def sample(%{finite: true, travel: travel, scores: scores, last_contact: last}, previous, next)
      when is_number(previous) and is_number(next) and previous >= 0 and previous <= travel and
             next >= 0 and next <= travel do
    %{
      clearance: Enum.min(scores) + next,
      full: Enum.min(scores) + next > @epsilon,
      meeting: next > previous and previous - last <= @epsilon and next - last > @epsilon
    }
  end

  def sample(_, _, _), do: nil

  def receipt_geometry(%{references: references, framing: framing}, displacement, chart) do
    %{edge: edge, axle: axle} = references
    moved = translate(framing, edge.down, displacement)
    segments = Enum.zip(moved, tl(moved) ++ [hd(moved)])
    native = &CardRelationings.native_point(&1, chart)

    %{
      threshold: Enum.map(edge.endpoints, native),
      framing: Enum.map(moved, native),
      quadrangling:
        for {from, toward} <- segments, index <- 0..3 do
          native.(add(from, scale(sub(toward, from), index / 4)))
        end,
      roomings:
        for row <- axle.points do
          ray = sub(row.point, axle.eye)
          hit = ProjectioningManifold.incidence(moved, axle.eye, ray)

          %{
            id: row.id,
            source: row.source,
            threshold: row.inverse,
            incidence:
              if(hit,
                do: %{point: native.(hit.point), parameter: hit.parameter, finite: finite?(hit)}
              )
          }
        end
    }
  end

  @doc "Read the actual directed source leg independently of the eight ROOMING probes."
  def pointing(corners, from, toward) do
    direction = sub(toward, from)
    span = norm(direction)
    cut = ProjectioningManifold.incidence(corners, from, direction)
    finite = cut && finite?(cut)

    %{
      from: from,
      toward: toward,
      direction: direction,
      aim_span: span,
      incidence: cut,
      finite: finite == true,
      pointed_extent: if(finite, do: norm(sub(cut.point, from)))
    }
  end

  def translate(points, down, distance), do: Enum.map(points, &add(&1, scale(down, distance)))

  def finite?(%{inside: inside, parameter: parameter}) do
    inside and parameter >= 0 and parameter <= 1 + @epsilon
  end

  defp frame([a, b, _, d] = corners) do
    x = unit(sub(b, a))
    y = unit(sub(d, a))
    %{center: center(corners), basis: [x, y, cross(x, y)]}
  end

  defp center(corners), do: scale(Enum.reduce(corners, &add/2), 0.25)

  defp transpose(point, source, target) do
    point
    |> sub(source.center)
    |> then(fn offset ->
      Enum.zip_reduce(source.basis, target.basis, target.center, fn from, toward, current ->
        add(current, scale(toward, dot(from, offset)))
      end)
    end)
  end
end
