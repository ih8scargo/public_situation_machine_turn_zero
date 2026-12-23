defmodule PublicSituationMachineTurnZero.Architecture.BarLettering do
  @moduledoc "Read-only source lettering on the existing signed working Bar."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    ReciprocalRegistration,
    ResponsiveApproach,
    SameMaterialSource,
    SameNeedleAssembly,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.CoBuilding

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @font "assets/js/workshop/inspection.js"
  @font_path Path.expand("../../../" <> @font, __DIR__)
  @external_resource @font_path
  @font_data File.read!(@font_path)
  @provisional %{
    "W" => [[[0, 0.5], [0.12, 0], [0.25, 0.3], [0.38, 0], [0.5, 0.5]]],
    "V" => [[[0, 0.5], [0.25, 0], [0.5, 0.5]]]
  }
  @letters ~w(C I T M W V R)

  def letters, do: @letters

  def roomings, do: Enum.map(ResponsiveApproach.doors(%{locality: nil}), & &1["id"])

  def read(cards, %{chart: chart} = origin, letter, rooming) do
    with true <- letter in ["" | @letters],
         {door, index} <-
           Enum.find(Enum.with_index(ResponsiveApproach.doors(%{locality: nil})), fn {door, _} ->
             door["id"] == rooming
           end),
         {:ok, bar} <- CardMotor.regard_bar(cards, origin, "0") do
      signed = &CardRelationings.point(&1, chart)
      vector = &ClaspedSections.vector(&1, chart)
      [left, right] = origin.bar.working.endpoints
      up = vector.(hd(ReciprocalRegistration.source()["planes"])["normal"])
      across = unit(sub(right, left))
      plane_basis = [across, up, unit(cross(across, up))]

      frame = %{
        origin: bar.from,
        basis: plane_basis,
        chart: chart,
        source: origin.bar.working.source
      }

      view = vector.(door["bearing"])
      view_basis = [unit(cross(up, view)), up, view]
      definition = definition(letter)
      shape = geometry(definition, frame, view_basis)
      [x, y, z] = door["bearing"]

      {:ok,
       %{
         letter: letter,
         definition: Map.delete(definition, :paths),
         frame: frame,
         geometry: shape,
         regarding: %{
           source: "priv/grounding/eighteenth/responsive-registration.json#/doors",
           index: index,
           rooming: rooming,
           first: signed.(door["first"]),
           threshold: signed.(door["threshold"]),
           bearing: view,
           bearing_a: :math.atan2(x, z) * 180 / :math.pi(),
           elevation_a: :math.atan2(y, :math.sqrt(x * x + z * z)) * 180 / :math.pi(),
           corners: Enum.map(door["points"], signed),
           basis: view_basis,
           finite:
             SameNeedleAssembly.opening_incidence(
               Enum.map([door["first"], door["threshold"]], signed),
               Enum.map(door["points"], signed)
             ),
           six: sixth_reference(door, signed)
         },
         purchasing: purchasing(cards, origin),
         guide: %{
           source: bar.curve.source,
           station: bar.curve.station,
           developed: bar.curve.road.source_length,
           held: bar.curve.held,
           curvature: native_curvature(bar.curve.approaching)
         },
         material_deformation: nil
       }}
    else
      _ -> {:error, :unregistered_letter_or_rooming}
    end
  end

  defp sixth_reference(door, signed) do
    %{"landinging" => source, "sourceRevision" => revision} = VolumetricStanding.registration()
    %{"base" => [x, y, z] = base, "top" => top, "diameter" => diameter} = source
    [start, finish] = [door["first"], door["threshold"]]
    direction = sub(finish, start)
    [dx, _, dz] = direction
    [sx, _, sz] = start
    transverse = [dx, 0, dz]
    relative = [sx - x, 0, sz - z]

    parameter =
      if norm(transverse) > 1.0e-9,
        do: -dot(relative, transverse) / dot(transverse, transverse),
        else: 0.0

    parameter = max(0.0, min(1.0, parameter))
    closest = add(start, scale(direction, parameter))
    [cx, cy, cz] = closest

    %{
      source: source["source"],
      revision: revision,
      base: signed.(base),
      top: signed.(top),
      diameter: diameter,
      registered_threshold:
        Enum.any?(source["doors"], &(&1["id"] == door["id"] and &1["threshold"] == finish)),
      closest: %{
        parameter: parameter,
        point: signed.(closest),
        height: cy - y,
        radial_clearance: diameter / 2 - norm([cx - x, 0, cz - z])
      },
      disposition:
        "Signed survey comparison. A receiving occurrence needs its own current receipt."
    }
  end

  defp purchasing(cards, %{chart: chart} = origin) do
    case SameMaterialSource.read(cards) do
      %{binding: binding, turn: turn} ->
        signed = &CardRelationings.point(&1, chart)
        road = turn["reciprocalSuccession"]["road"]
        ordered = road["path"]
        tangent = terminal_bearing(ordered)

        %{
          custody: Map.take(binding, [:file, :folder, :term, :turn, :material]),
          road: road["registration"],
          from: signed.(hd(ordered)),
          toward: signed.(List.last(ordered)),
          approach:
            tangent &&
              Map.put(
                tangent,
                :signed_vector,
                ClaspedSections.vector(tangent.native_vector, chart)
              ),
          working_frame_camera: %{
            point: signed.(Computatorium.reference().camera),
            source: "Computatorium.reference/0 · working frame Camera"
          },
          stanchion_mount: nil,
          authored_bearing: turn["bearing"],
          signed_bearing: if(chart == "A", do: turn["bearing"], else: -turn["bearing"]),
          ground_zero: origin.zero.ground,
          traversaling_zero: origin.five.zero
        }

      _ ->
        %{refusal: "Recover the same owner's qualified acquired Road and File for Purchasing."}
    end
  end

  defp terminal_bearing(ordered) do
    case ordered |> Enum.reverse() |> Enum.dedup() do
      [toward, from | _] ->
        [x, y, z] = native = sub(toward, from)
        horizontal = :math.sqrt(x * x + z * z)

        %{
          native_vector: native,
          horizontal_a: if(horizontal > 1.0e-9, do: :math.atan2(x, z) * 180 / :math.pi()),
          elevation_a: :math.atan2(y, horizontal) * 180 / :math.pi(),
          source: "Retained authored Road · last distinct ordered segment"
        }

      _ ->
        nil
    end
  end

  defp definition(""), do: %{family: "No-letter control", source: nil, paths: []}

  defp definition(letter) when letter in ~w(R M) do
    paths = Enum.map(CoBuilding.letter_strokes(letter), &Enum.map(&1, fn [x, y] -> [x, y, 0] end))

    %{
      family: "Workshop source strokes",
      source: "CoBuilding.letter_strokes/1",
      paths: paths,
      stock_study: %{strap_width: 0.035, strap_depth: 0.012}
    }
  end

  defp definition(letter) when is_map_key(@provisional, letter) do
    paths = Enum.map(@provisional[letter], &Enum.map(&1, fn [x, y] -> [x, y, 0] end))

    %{
      family: "Provisional PRETEND strokes",
      source: "CR-188 exploratory ordered strokes · " <> letter,
      paths: paths
    }
  end

  defp definition(letter) do
    [_, encoded] = Regex.run(~r/\b#{letter}:\[([^\]]+)\]/, @font_data)
    rows = Regex.scan(~r/[01]{5}/, encoded) |> List.flatten()
    cell = 0.5 / 7
    depth = 0.08

    paths =
      for {row, y} <- Enum.with_index(rows),
          {"1", x} <- Enum.with_index(String.graphemes(row)),
          z <- [-depth / 2, depth / 2] do
        u = (x - 2.5) * cell
        v = (2.5 - y) * cell
        [[u, v, z], [u + cell, v, z], [u + cell, v + cell, z], [u, v + cell, z], [u, v, z]]
      end

    %{
      family: "Workshop display cell faces",
      source: @font <> "#letterBodies · " <> letter,
      paths: paths,
      height: 0.5,
      depth: depth
    }
  end

  defp geometry(definition, frame, view_basis) do
    transported =
      Enum.map(
        definition.paths,
        &Enum.map(&1, fn point -> CardThreshold.resolve(point, frame.origin, frame.basis) end)
      )

    returned =
      Enum.map(
        transported,
        &Enum.map(&1, fn point -> CardThreshold.chart(point, frame.origin, frame.basis) end)
      )

    residual =
      Enum.zip_with(Enum.concat(definition.paths), Enum.concat(returned), &norm(sub(&1, &2)))
      |> Enum.max(fn -> 0.0 end)

    projected =
      Enum.map(
        transported,
        &Enum.map(&1, fn point ->
          [u, v, _] = CardThreshold.chart(point, frame.origin, view_basis)
          [u, -v]
        end)
      )

    %{
      ordered_source: definition.paths,
      transported: transported,
      projected: projected,
      projection: %{source_width: width(definition.paths), apparent_width: width(projected)},
      inverse_residual: residual
    }
  end

  defp width([]), do: nil

  defp width(paths) do
    {lo, hi} = paths |> Enum.concat() |> Enum.map(&hd/1) |> Enum.min_max()
    hi - lo
  end

  defp native_curvature(points) do
    turns =
      points
      |> Enum.dedup()
      |> Enum.chunk_every(3, 1, :discard)
      |> Enum.map(fn [a, b, c] ->
        inbound = sub(b, a)
        outbound = sub(c, b)
        chord = norm(sub(c, a))
        angle = :math.atan2(norm(cross(inbound, outbound)), dot(inbound, outbound))

        %{
          angle_radians: angle,
          chord: chord,
          radians_per_ex_tent: if(chord > 1.0e-9, do: angle / chord)
        }
      end)

    %{method: "Discrete tangent change divided by outer chord", samples: turns}
  end
end
