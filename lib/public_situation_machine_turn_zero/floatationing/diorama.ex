defmodule PublicSituationMachineTurnZero.Floatationing.Diorama do
  @moduledoc "The source-addressed, read-only Round ONE World."

  alias PublicSituationMachineTurnZero.Architecture.{InscriptionResolution, ProjectionBody}

  alias PublicSituationMachineTurnZero.Workshop.{
    CoBuilding,
    GalleryCourse,
    LayeringZero,
    Steeling
  }

  alias PublicSituationMachineTurnZero.Workshop.CoBuildingGeometry, as: G
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
  alias __MODULE__.Cab

  @source Path.expand("../../../priv/floatationing/round-one-sources.json", __DIR__)
  @external_resource @source
  @inspection_source Path.expand(
                       "../../../priv/floatationing/corrective-inspection-sources.json",
                       __DIR__
                     )
  @external_resource @inspection_source
  @eight [[0.5, 0, -6.5], [8.5, 8, 1.5]]
  @six [[1.5, 0, -5.5], [7.5, 6, 0.5]]
  @foot [3, 0, -3]
  @post [@foot, [3, 6, -3]]
  @wall [[2.94, 0, -3.06], [2.94, 0.94, -3.06], [3.06, 0.94, -3.06], [3.06, 0, -3.06]]
  @stock ~w(cb:zero cb:pivot-one cb:square-axle cb:seat cb:seat-back cb:table cb:monitor cb:glass cb:slate cb:wedge-A cb:wedge-B)

  def build do
    inherited = CoBuilding.model(CoBuilding.new())
    source = @source |> File.read!() |> Jason.decode!()
    layer = LayeringZero.model()
    zero_one = [inherited.zero, @foot, inherited.one]
    pipe = CoBuilding.selected(inherited, "cb:yt-pipe")
    stock = Enum.map(@stock, &stock(inherited, &1)) ++ [computer(source)]
    facets = outer_facets(pipe, 28..31)
    room = %{id: "room:SIX", bounds: @six, edges: box_edges(@six)}
    regions = for i <- 6..7, do: region(pipe, i)
    rail = source["rail"]
    sail = source["sail"]
    wedges = wedges(stock)
    shell = shell(layer)

    world = %{
      id: "floatationing-diorama-at-rest-v1",
      native_commit: "448ee16c7c2d900b6601d6893bda05ced0f9f921",
      standing: "FROM ZERO",
      coordinates: %{up: [0, 1, 0], depth: [0, 0, 1], ground_y: 0},
      eight: %{id: "atlas:EIGHT", bounds: @eight, edges: box_edges(@eight), address_count: 512},
      six: Map.put(room, :digest, CoBuilding.digest(room)),
      seventh: %{
        low_margin: V.sub(hd(@six), hd(@eight)),
        high_margin: V.sub(List.last(@eight), List.last(@six)),
        regions: regions,
        common_station: 28,
        trial: source["seventh_trial"],
        historical_sixth_target: [3, 6, 3],
        comparison: %{
          id: "room:SIX/translation-x",
          source: room.id,
          offset: [0.25, 0, 0],
          inverse: [-0.25, 0, 0],
          receiving: ["atlas:EIGHT/face/-X", "atlas:EIGHT/face/+X"],
          rest_clearances: [1, 1],
          compared_clearances: [1.25, 0.75],
          first_contact: "Y=0 ground contact persists from rest"
        }
      },
      shell: shell,
      facets: facets,
      facet_registration: %{
        active_frame: "frame",
        retained_frame: "original.frame",
        scope: "EIGHTH pipe-local geometric witness",
        embodied_correspondence: "YELLOW"
      },
      segmentationing_material:
        "100% JANUSITE RIBBONATING SUBSTRATIONING INFRASTRUCTIONING MATERIAL.",
      fixed: %{
        zero_one: zero_one,
        post: @post,
        wall: %{id: "projectioning-wall:axle-rear", points: @wall, normal: [0, 0, -1]},
        flat: %{wall: [3, 2.4, -1], signed_distance: [-3, 3], endpoints: source["flat"]},
        longhouse: %{origin: source["cab"]["eye"], endpoint: source["longhouse"], distance: 1.50}
      },
      stock: stock,
      wedges: wedges,
      rail: %{samples: rail, visible_interval: [0, 40]},
      inspection: inspection(rail),
      bunting: %{
        stations: Steeling.model(Steeling.defaults())["stations"],
        curvature: InscriptionResolution.model(),
        upward: 13,
        return: [18, 19]
      },
      sail: %{id: "sail:four-point-trial", mesh: sail, purchases: source["sail_purchases"]},
      squares: squares(),
      sections: sections(),
      ball: ball(),
      cab: Cab.build(source["cab"], stock ++ shell.stock, @six),
      sources: source["source_sha256"]
    }

    Map.put(world, :digest, CoBuilding.digest(world))
  end

  def address([x, y, z] = indices) when x in 0..7 and y in 0..7 and z in 0..7 do
    low = V.add(hd(@eight), indices)
    %{id: "EIGHT/#{x}/#{y}/#{z}", indices: indices, center: V.add(low, [0.5, 0.5, 0.5])}
  end

  def address(_), do: nil

  defp inspection(rail) do
    witnesses = @inspection_source |> File.read!() |> Jason.decode!()
    comparison = witnesses["flat_to_gallery"]
    ninety = :math.sqrt(0.5)
    offices = ["XT FROM HERE", "YT THROUGH", "XT AROUND ABOUT", "YT INHERITANCE"]

    corners =
      for {office, i} <- Enum.with_index(offices) do
        first = i * 10
        last = first + 10
        entry = Enum.at(rail, first)
        exit = Enum.at(rail, last)

        %{
          id: "aperture:wedge/#{i + 1}",
          office: office,
          order: i + 1,
          interval: [first, last],
          entries: [entry["id"], exit["id"]],
          signed_tangent: entry["tangent"],
          status: "YELLOW · candidate rail correspondence"
        }
      end

    %{
      axis: %{
        id: "fixed:post",
        origin: @foot,
        direction: [0, 1, 0],
        status: "YELLOW · turning-axis candidate"
      },
      wedges: corners,
      wedge_order_source: "room-from-here-v12-2026-11-17#stage-three",
      near_section: witnesses["fixed_eye"],
      up_over: %{
        id: "guide:longhouse-up-over",
        points: [comparison["origin"], V.add(comparison["origin"], [0, ninety, ninety])],
        gallery: %{
          id: "gallery-course:gallery-departure",
          points: GalleryCourse.model().departure
        },
        flat: [comparison["origin"], V.add(comparison["origin"], comparison["flat_up"])],
        flat_id: "whole-tuple:flat-upper-edge",
        comparison: comparison,
        status: "YELLOW · PITTONING guide; placement and optical handoff unregistered"
      }
    }
  end

  defp stock(model, id) do
    part = CoBuilding.selected(model, id)

    %{
      id: id,
      label: part.name,
      faces: part.source_geometry.faces,
      hash: part.source_hash,
      transparent: id == "cb:glass"
    }
  end

  defp computer(source) do
    stock = source["real_pretend_tc"]

    %{
      id: "cabinet",
      label: stock["label"],
      faces: stock["faces"],
      hash: CoBuilding.digest(stock["faces"]),
      transparent: false
    }
  end

  defp region(pipe, index) do
    first = index * 4
    points = Enum.slice(pipe.points, first, 5)

    %{
      id: "cb:EIGHT-region-#{index + 1}",
      stations: [first, first + 4],
      points: points,
      within_six: Enum.all?(points, &inside?(&1, @six))
    }
  end

  @doc "Read the filed circumferential sectors and their original frames on existing pipe segments."
  def outer_facets(pipe, segments) do
    sections = G.pipe(pipe.points, pipe.outer_radius, pipe.inner_radius, 8).sections

    for i <- segments, j <- 0..7 do
      k = rem(j + 1, 8)
      a = Enum.at(sections, i)
      b = Enum.at(sections, i + 1)
      face = [Enum.at(a, j), Enum.at(a, k), Enum.at(b, k), Enum.at(b, j)]
      [first, across, _, along] = face
      basis = V.unit(V.sub(along, first))
      normal = V.unit(V.cross(V.sub(along, first), V.sub(across, first)))
      axis_midpoint = V.scale(V.add(Enum.at(pipe.points, i), Enum.at(pipe.points, i + 1)), 0.5)
      origin = face |> Enum.reduce([0, 0, 0], &V.add/2) |> V.scale(0.25)

      outward =
        if V.dot(normal, V.sub(origin, axis_midpoint)) < 0, do: V.scale(normal, -1), else: normal

      %{
        id: "cb:yt-pipe/outer/#{i}-#{i + 1}/#{j}-#{k}",
        material: "cb:yt-pipe",
        revision: pipe.source_hash,
        stations: [i, i + 1],
        sectors: [j, k],
        face: face,
        original: original_facet([first, along, Enum.at(b, k), across]),
        frame: %{origin: origin, u: basis, v: V.cross(outward, basis), normal: outward}
      }
    end
  end

  # Preserve the first issued candidate's vertex order, corner origin and basis.
  defp original_facet([origin, along, _, across] = face) do
    u = V.unit(V.sub(along, origin))
    side = V.sub(across, origin)
    v = V.unit(V.sub(side, V.scale(u, V.dot(side, u))))

    %{face: face, frame: %{origin: origin, u: u, v: v, normal: V.cross(u, v)}}
  end

  defp shell(layer) do
    coil = Enum.find(layer.pieces, &(&1.id == "snail:coil"))

    stock =
      for piece <- layer.pieces, piece.kind in ~w(upper lower) do
        Map.take(piece, [:id, :label, :faces])
      end

    points = Enum.flat_map(stock, &Enum.concat(&1.faces))

    %{
      version: layer.version,
      coil: coil,
      stock: stock,
      circumferential_cells: 64,
      omissions: [[16, 31], [48, 55]],
      ground_crossings: %{
        coil_min_y: coil.paths |> Enum.concat() |> Enum.map(&Enum.at(&1, 1)) |> Enum.min(),
        stock_min_y: points |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
      }
    }
  end

  defp wedges(stock) do
    for part <- stock, part.id in ["cb:wedge-A", "cb:wedge-B"] do
      [a, b | _] = face = hd(part.faces)

      %{
        id: "#{part.id}/face/0",
        material: part.id,
        face: face,
        edge: [a, b],
        bearing: V.unit(V.sub(b, a)),
        normal: G.normal(face),
        receiving: "room:SIX/face/-Y",
        receiving_point: List.replace_at(b, 1, 0),
        endpoint_datum_y: 0,
        signed_endpoint_offset: Enum.at(b, 1),
        constitutional_square: nil
      }
    end
  end

  defp squares do
    [
      %{id: "square:here", name: "HERE Square", office: "Stands in the middle."},
      %{id: "square:there-for", name: "THERE Square · FOR", office: "Stages FOR standing."},
      %{
        id: "square:there-down-under",
        name: "THERE Square · FROM DOWN UNDER",
        office: "Stages FROM DOWN UNDER."
      }
    ]
    |> Enum.map(&Map.merge(&1, %{assigned_section: nil, stages: stages(&1.id)}))
  end

  defp stages("square:here"), do: []
  defp stages(_), do: ["UP", "OVER ACROSS", "ALONGSIDE WITH the other THERE Square"]

  defp sections do
    center = V.scale(V.add(hd(@six), List.last(@six)), 0.5)

    for %{"id" => id, "u" => u, "v" => v, "normal" => normal} <-
          ProjectionBody.seed()["planes"] do
      at = fn a, b -> V.add(center, V.add(V.scale(u, a), V.scale(v, b))) end

      %{
        id: "section:#{String.upcase(id)}",
        source: "paired-sections-v1/#{id}",
        center: center,
        u: u,
        v: v,
        normal: normal,
        corners: [at.(-3, -3), at.(3, -3), at.(3, 3), at.(-3, 3)],
        quadrants:
          for(
            {name, a, b} <- [
              {"S1", -1.5, -1.5},
              {"S2", 1.5, -1.5},
              {"S3", 1.5, 1.5},
              {"S4", -1.5, 1.5}
            ],
            do: %{id: name, center: at.(a, b)}
          ),
        circle:
          for(i <- 0..48, a = i * :math.pi() / 24, do: at.(3 * :math.cos(a), 3 * :math.sin(a))),
        constitutional_square: nil
      }
    end
  end

  defp ball do
    for {text, angle} <- Enum.with_index(["CLASPED", "UN-CLASPED", "COMMON ONWARD"]) do
      %{
        id: "regarding-ball/patch/#{angle + 1}",
        inscription: text,
        yaw: angle * 120,
        up: [0, 1, 0]
      }
    end
  end

  defp inside?(point, [low, high]) do
    Enum.zip([point, low, high])
    |> Enum.all?(fn {value, lower, upper} -> value >= lower and value <= upper end)
  end

  defp box_edges([low, high]) do
    for bit <- 0..2, other <- 0..3 do
      point =
        0..2
        |> Enum.reject(&(&1 == bit))
        |> Enum.with_index()
        |> Enum.reduce(low, fn {axis, index}, acc ->
          if Bitwise.band(other, Bitwise.bsl(1, index)) == 0 do
            acc
          else
            List.replace_at(acc, axis, Enum.at(high, axis))
          end
        end)

      [point, List.replace_at(point, bit, Enum.at(high, bit))]
    end
  end
end
