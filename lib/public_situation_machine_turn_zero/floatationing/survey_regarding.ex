defmodule PublicSituationMachineTurnZero.Floatationing.SurveyRegarding do
  @moduledoc "Filed ROOMING bearings and a read-only native lattice comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    CageCensus,
    CardRelationings,
    CivicInstrument,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2]

  @epsilon 1.0e-9
  @source "responsive-registration.json#/doors · civic-registration.json#/registration/eye"

  def read(%{eight: %{bounds: [lower, _]}}) do
    eye = CivicInstrument.source()["registration"]["eye"]
    doors = ResponsiveApproach.source()["doors"]
    [first | _] = doors

    %{
      source: @source,
      bearings: Enum.map(doors, &bearing(&1, eye, doors)),
      course: %{
        id: first["id"],
        forward: lattice(first, eye, lower),
        source: @source
      }
    }
  end

  defp bearing(door, eye, doors) do
    [x, y, z] = direction = door["bearing"]
    hit = ProjectioningManifold.incidence(door["points"], eye, direction)
    points = [eye, door["first"], door["threshold"], hit.point]

    opposite_trial =
      Enum.find_value(doors, fn other ->
        case ProjectioningManifold.incidence(other["points"], eye, scale(direction, -1)) do
          %{inside: true, parameter: t} when t > 0 -> other["id"]
          _ -> nil
        end
      end)

    %{
      id: door["id"],
      yaw: :math.atan2(x, z) * 180 / :math.pi(),
      pitch: :math.atan2(y, norm([x, z])) * 180 / :math.pi(),
      native: points,
      direction: direction,
      outline: door["points"],
      cut: hit,
      opposite_trial: opposite_trial,
      installed: door["installed"],
      signed: Map.new(["A", "B"], &{&1, signed(eye, direction, points, door["points"], &1)})
    }
  end

  defp signed(eye, direction, points, outline, chart) do
    transport = &CardRelationings.point(&1, chart)
    direction = sub(transport.(add(eye, direction)), transport.(eye))

    %{
      points: Enum.map(points, transport),
      outline: Enum.map(outline, transport),
      direction: direction,
      return_direction: scale(direction, -1),
      up: sub(transport.(add(eye, [0, 1, 0])), transport.(eye))
    }
  end

  defp lattice(door, eye, lower) do
    direction = door["bearing"]
    hit = ProjectioningManifold.incidence(door["points"], eye, direction)
    point_at = &add(eye, scale(direction, &1))

    cuts =
      for {base, axis} <- Enum.with_index(lower),
          delta = Enum.at(direction, axis),
          abs(delta) > @epsilon,
          plane <- 1..7,
          t = (base + plane - Enum.at(eye, axis)) / delta,
          t > @epsilon and t < hit.parameter - @epsilon,
          do: t

    [0.0 | Enum.sort(cuts ++ [hit.parameter])]
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [a, b] ->
      from = point_at.(a)
      toward = point_at.(b)
      indices = Enum.zip_with(point_at.((a + b) / 2), lower, &floor(&1 - &2))
      cell = CageCensus.resolve(indices)

      %{
        address: cell["id"],
        from: from,
        toward: toward,
        extent: b - a,
        entry: crossing_face(cell, from),
        exit: crossing_face(cell, toward),
        signed:
          Map.new(
            ["A", "B"],
            &{&1, Enum.map([from, toward], fn p -> CardRelationings.point(p, &1) end)}
          )
      }
    end)
  end

  defp crossing_face(cell, point) do
    Enum.find_value(cell["faces"], fn face ->
      [_, _, normal] = face["basis"]
      delta = sub(point, face["origin"])

      if abs(dot(delta, normal)) < @epsilon do
        Map.take(face, ["id", "interface", "opposite", "basis", "basisB"])
      end
    end)
  end
end
