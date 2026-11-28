defmodule PublicSituationMachineTurnZero.Floatationing.Diorama.Cab do
  @moduledoc "Finite signed CAB incidence and retained stock controls."

  alias PublicSituationMachineTurnZero.Workshop.CoBuildingGeometry, as: G
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  def build(source, stock, [_, [_, _, end_z]]) do
    eye = source["eye"]
    [x0, x1] = source["aperture_x"]
    [y0, y1] = source["aperture_y"]
    [z0, z1] = source["panel_face_z"]
    [x, y, _] = destination = [0.5 * (x0 + x1), 0.5 * (y0 + y1), z1]
    widths = source["aperture_x"]
    heights = source["aperture_y"]

    sides = [
      box("cab:panel/left", [1.8, 1.5, z0], [x0, 3.3, z1]),
      box("cab:panel/right", [x1, 1.5, z0], [4.2, 3.3, z1]),
      box("cab:panel/lower", [x0, 1.5, z0], [x1, y0, z1]),
      box("cab:panel/upper", [x0, y1, z0], [x1, 3.3, z1])
    ]

    closure = box("cab:panel/closed", [x0, y0, z0], [x1, y1, z1])
    computed_panel = sides ++ [closure]
    opaque_stock = Enum.reject(stock, &Map.get(&1, :transparent, false))
    center = evaluate(eye, destination, sides, opaque_stock, end_z, widths, heights, [z0, z1])

    closed =
      evaluate(eye, destination, computed_panel, opaque_stock, end_z, widths, heights, [z0, z1])

    horizontal =
      evaluate(eye, [x, Enum.at(eye, 1), z1], sides, opaque_stock, end_z, widths, heights, [
        z0,
        z1
      ])

    bundle =
      for {dx, dy} <- [{-0.18, -0.12}, {0.18, -0.12}, {0, 0}, {-0.18, 0.12}, {0.18, 0.12}] do
        evaluate(eye, [x + dx, y + dy, z1], sides, opaque_stock, end_z, widths, heights, [z0, z1])
      end

    %{
      eye: eye,
      target: destination,
      approach_eye: [3, 1.685283049495376, -2.345],
      panels: sides,
      closure: closure,
      aperture: %{x: widths, y: heights, z: [z0, z1]},
      beam: %{center: center, closed: closed, horizontal: horizontal, bundle: bundle},
      cutaway_mask: ["cb:monitor"],
      mounted_registration: nil
    }
  end

  defp box(id, a, b), do: %{id: id, faces: G.box(a, b).faces}

  defp evaluate(eye, aim, panels, stock, end_z, xs, ys, zs) do
    direction = V.unit(V.sub(aim, eye))
    depth = Enum.at(direction, 2)
    at_z = fn z -> V.add(eye, V.scale(direction, (z - Enum.at(eye, 2)) / depth)) end

    crossings =
      for z <- zs do
        point = at_z.(z)
        [x, y, _] = point
        [x0, x1] = xs
        [y0, y1] = ys
        %{point: point, edge_margin: Enum.min([x - x0, x1 - x, y - y0, y1 - y])}
      end

    target = at_z.(end_z)
    length = V.norm(V.sub(target, eye))

    %{
      origin: eye,
      aim: aim,
      direction: direction,
      signed_positive_z: depth,
      crossings: crossings,
      minimum_margin: crossings |> Enum.map(& &1.edge_margin) |> Enum.min(),
      target: target,
      panel_hit: first_hit(eye, direction, panels, length),
      native_hit: first_hit(eye, direction, panels ++ stock, length),
      cutaway_hit:
        first_hit(eye, direction, panels ++ Enum.reject(stock, &(&1.id == "cb:monitor")), length)
    }
  end

  defp first_hit(eye, direction, parts, limit) do
    hits =
      for part <- parts,
          {face, index} <- Enum.with_index(part.faces),
          distance = G.ray(eye, direction, [face]),
          is_number(distance) and distance <= limit do
        %{
          id: "#{part.id}/face/#{index}",
          point: V.add(eye, V.scale(direction, distance)),
          distance: distance,
          signed_incidence: V.dot(direction, G.normal(face))
        }
      end

    Enum.min_by(hits, & &1.distance, fn -> nil end)
  end
end
