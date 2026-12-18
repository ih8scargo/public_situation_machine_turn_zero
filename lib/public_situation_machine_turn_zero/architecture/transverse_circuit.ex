defmodule PublicSituationMachineTurnZero.Architecture.TransverseCircuit do
  @moduledoc "Addressed, read-only SEAM, Seat and Glass comparisons in the AT REST aperture."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    AtRestTableGauge,
    Bearingings,
    CardMotor,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClosingFraming,
    CollarRegistration,
    Computatorium,
    ConstitutionalAlignment,
    EmbodiedRegarding,
    FurnishingSurface,
    HeadTailRegistration,
    ProjectioningManifold,
    ResponsiveApproach,
    TerminalBearinging,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.GeometryExploration

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @operating "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @path Path.expand("../../../" <> @operating, __DIR__)
  @external_resource @path
  @route @path |> File.read!() |> Jason.decode!() |> Map.fetch!("route")

  @legs [
    {"tunnel", "Tunneling Regarding THROUGH XT TO XT"},
    {"flat", "Bottom Flat · YT TOWARD XT"},
    {"nozzle", "Upper XT TOWARD YT · Furnishing Nozzle"},
    {"wall", "YT TOWARD YT · Longhouse Gallery Wall"},
    {"road-return", "Right-side Return · Road through Traction"}
  ]
  @glass [
    {"from-here", "Looking Throughing-Throughing Glass FROM HERE", "FOUR FROM HERE"},
    {"over-across", "Looking Throughing-Throughing Glass Wall FROM HERE",
     "FOUR FOR OVER ACROSS FROM HERE"}
  ]
  @axes [[1, 0, 0], [0, 1, 0], [0, 0, 1]]

  def registration(build, shell) do
    seat = shell.things["seat"]

    %{
      revision: build,
      geometry_revision: shell.revision,
      seat: Map.take(seat, [:id, :source, :origin]),
      legs:
        @legs
        |> Enum.with_index(1)
        |> Enum.map(fn {{id, name}, order} -> %{id: id, name: name, order: order} end),
      glass: Enum.map(@glass, fn {id, title, four} -> %{id: id, title: title, four: four} end),
      lock_stations: [-TransverseRegarding.limit(), 0, TransverseRegarding.limit()]
    }
  end

  def read(params, %{build: build, shell: shell}) do
    with :ok <- current(params, build, shell.revision),
         chart when chart in ["A", "B"] <- params["chart"],
         {:ok, reading} <- resolve(params, shell) do
      {:ok,
       Map.merge(reading, %{revision: build, geometry_revision: shell.revision, chart: chart})}
    else
      {:error, _} = error -> error
      _ -> {:error, :unregistered_chart}
    end
  end

  @doc "Read the five filed comparisons in the elected ordinary direction."
  def ordinary(chart, direction) when chart in ~w(A B) and direction in ~w(forward reverse) do
    sources = leg_sources()
    indexed = Enum.with_index(@legs, 1)
    route = if direction == "reverse", do: Enum.reverse(indexed), else: indexed

    legs =
      Enum.map(route, fn {{id, title}, order} ->
        {source, points, _evidence, limit} =
          leg(id, sources.proposal, sources.collar, sources.neutral)

        ordered = if direction == "reverse", do: Enum.reverse(points), else: points
        %{path: signed, delta: displacement} = path(ordered, chart)

        inverse =
          Enum.zip_with(ordered, signed, fn native, shown ->
            norm(sub(native, CardRelationings.native_point(shown, chart)))
          end)
          |> Enum.max()

        %{
          id: id,
          title: title,
          order: order,
          source: source,
          from: hd(signed),
          toward: List.last(signed),
          displacement: displacement,
          span: extent(points),
          inverse_residual: inverse,
          limit: limit
        }
      end)

    %{chart: chart, direction: direction, legs: legs}
  end

  def ordinary(_, _), do: nil

  defp current(%{"revision" => build, "geometry_revision" => geometry}, build, geometry), do: :ok
  defp current(%{"revision" => build}, build, _), do: {:error, :stale_geometry_revision}
  defp current(_, _, _), do: {:error, :stale_revision}

  defp resolve(%{"office" => "seat", "id" => "seat", "source" => source}, shell) do
    seat = shell.things["seat"]

    if source == seat.source do
      neutral = neutral()

      {:ok,
       %{
         office: "seat",
         id: seat.id,
         title: "Traversaling Seat THREE",
         source: source,
         anchor: seat.origin,
         signed:
           for(side <- ["A", "B"], into: %{}, do: {side, seat_frame(neutral, seat.origin, side)}),
         seat_wedging: %{
           degrees: 135,
           a: unit([-1, 1, 0]),
           b: hd(basis([unit([-1, 1, 0])], "B"))
         },
         re_sounding: %{
           degrees: 180,
           a: unit([1, 1, 1]),
           b: hd(basis([unit([1, 1, 1])], "B"))
         },
         admission: "ADVANCING-MENTING · staged Seat read",
         limit: "The curved 135° Seat WEDGING and its NINTH mount are held."
       }}
    else
      {:error, :unregistered_source}
    end
  end

  defp resolve(%{"office" => "leg", "id" => id}, _) do
    case Enum.find_index(@legs, &(elem(&1, 0) == id)) do
      nil ->
        {:error, :unregistered_source}

      index ->
        {^id, title} = Enum.at(@legs, index)
        %{neutral: neutral, proposal: proposal, collar: collar} = leg_sources()

        {source, points, evidence, limit} = leg(id, proposal, collar, neutral)

        {:ok,
         %{
           office: "leg",
           id: id,
           title: title,
           order: index + 1,
           source: source,
           anchor: evidence[:nozzle] || evidence[:world_anchor] || hd(points),
           extent: extent(points),
           limit: limit,
           signed:
             for(
               side <- ["A", "B"],
               into: %{},
               do:
                 {side,
                  Map.merge(seat_frame(neutral, points |> List.last(), side), path(points, side))}
             ),
           evidence: evidence
         }}
    end
  end

  defp resolve(%{"office" => "glass", "id" => id}, _) do
    case List.keyfind(@glass, id, 0) do
      nil -> {:error, :unregistered_source}
      {^id, title, four} -> {:ok, glass(id, title, four)}
    end
  end

  defp resolve(%{"office" => "framing", "id" => "what-for"}, _) do
    [floor, leaving, next, ceiling] = offices = ClosingFraming.offices()

    {:ok,
     %{
       office: "framing",
       id: "what-for",
       title: "WHAT FOR UPON WHAT FOR",
       source: floor.source,
       anchor: floor.a.center,
       source_from: floor.key,
       offices: offices,
       interval: [
         norm(sub(leaving.a.center, floor.a.center)),
         norm(sub(next.a.center, leaving.a.center)),
         norm(sub(ceiling.a.center, next.a.center))
       ],
       opposed_normal_residual: norm(add(leaving.a.normal, next.a.normal)),
       receipt: nil,
       actual_acquisition: false,
       limit:
         "The former Ceiling stands as successor Flooring only after a separately qualified forward RE-STEP."
     }}
  end

  defp resolve(%{"office" => "lock", "id" => id, "station" => station}, _)
       when id in ["from", "toward"] and is_integer(station) do
    if abs(station) <= TransverseRegarding.limit() do
      {:ok, locks(id, station)}
    else
      {:error, :outside_bar}
    end
  end

  defp resolve(%{"office" => "lock"}, _), do: {:error, :unsupported_lock}

  defp resolve(%{"office" => office}, _)
       when office in ["physical-glass", "road-collapse", "re-step", "literal-face"],
       do: {:error, :held_consequential_or_unqualified}

  defp resolve(_, _), do: {:error, :unregistered_source}

  defp leg_sources do
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)

    %{
      neutral: neutral(),
      proposal: proposal,
      collar:
        CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "A"), "A")
    }
  end

  def longhouse_wall do
    center = @route["longhouse"]
    out = unit([0, 1, 1])
    basis = [[1, 0, 0], out, cross([1, 0, 0], out)]

    %{
      source: @operating <> "#/route/longhouse",
      face: ProjectioningManifold.square(center, basis, 0.90)
    }
  end

  defp leg("tunnel", _proposal, collar, _neutral) do
    a = historical("diagonal-A")

    {"CollarRegistration.prospective/3 · XT TO XT", collar["xtToXt"],
     %{
       diagonal_a: a,
       diagonal_b: GeometryExploration.current_turn_measure(),
       zeroeth: %{a: Bearingings.zeroeth("A"), b: Bearingings.zeroeth("B")},
       seam: Computatorium.reference().seam,
       bar: Computatorium.reference().bar
     }, "The canonical Diagonal A orients this read. The mounted 45° coupling remains held."}
  end

  defp leg("flat", _proposal, collar, _neutral) do
    paths = CardThreshold.source()["paths"]
    [finish, start | _] = hd(paths["c-seam-quarter"])
    direction = sub(finish, start)
    crossing = CivicInstrument.source()["cross"]["paths"] |> hd() |> Enum.take(4)
    cage = paths["c-cage"] |> hd() |> Enum.take(4)

    {"CollarRegistration.prospective/3 · YT TOWARD XT", collar["ytToXt"],
     %{
       forward: collar["xtTowardYt"],
       reversed: collar["ytToXt"],
       quarter: [start, finish],
       crossing: ProjectioningManifold.incidence(crossing, start, direction),
       crossing_source: "CivicInstrument.source/0 · cross/paths/0",
       cage: ProjectioningManifold.incidence(cage, start, direction),
       cage_source: "CardThreshold.source/0 · paths/c-cage/0"
     },
     "The bottom Flat inverse is verified. The actual bottom opening and same-surface join remain held."}
  end

  defp leg("nozzle", _proposal, _collar, _neutral) do
    origin = AtRestTableGauge.table().finished_table
    [left, right] = Computatorium.reference().bar
    bar_origin = scale(add(left, right), 0.5)
    up = add(bar_origin, Computatorium.axes().up)
    [_, _, out] = @axes
    positive = add(up, out)
    negative = sub(up, out)

    {"AtRestTableGauge.table/0 · finished Table Nozzle", [bar_origin, up, positive],
     %{
       nozzle: origin,
       bar_origin: bar_origin,
       upper: up,
       positive: %{
         a: path([bar_origin, up, positive], "A"),
         b: path([bar_origin, up, positive], "B")
       },
       negative: %{
         a: path([bar_origin, up, negative], "A"),
         b: path([bar_origin, up, negative], "B")
       },
       chord: norm(sub(positive, bar_origin)),
       developed: 2,
       stock_refusal:
         "Both prepared zero-station Handle branches intersect Monitor stock. The minus branch also intersects Glass.",
       stock_source:
         "6ccba7d0b14b3a35830acf408de7c81d756447d4 · bounded-conjoint-fitments/evidence/bar.json",
       pinning: CardThreshold.source()["seam"]["throat"]
     }, "Signed √2 Handle comparison. The common Nozzle–Handle attachment remains held."}
  end

  defp leg("wall", _proposal, collar, _neutral) do
    %{source: source, face: face} = longhouse_wall()

    {"CollarRegistration.prospective/3 · YT TOWARD YT", collar["ytTowardYt"],
     %{
       wall: face,
       wall_source: source,
       wall_signed: %{a: plane(face, "A"), b: plane(face, "B")},
       gap: sub(hd(collar["ytTowardYt"]), List.last(collar["xtTowardYt"])),
       one_overrun: 1 - face["extent"]
     }, "The native Wall has .90 of support. The common mount and the full ONE remain held."}
  end

  defp leg("road-return", proposal, _collar, _neutral) do
    a = historical("diagonal-A")
    [_, [x, y, z]] = a.points
    right = [[x, y, z], [x, 0, z]]
    across = [[0, 0, z], [x, 0, z]]
    road = FurnishingSurface.road_registration(proposal)
    prepared = HeadTailRegistration.read(proposal, road, nil)

    {"GeometryExploration.references/0 · right side of the SIX comparison", right,
     %{
       right: right,
       across: across,
       frame: GeometryExploration.current_turn_measure().frame,
       world_anchor: proposal["plane"]["center"],
       diagonal_a: a,
       diagonal_b: GeometryExploration.current_turn_measure(),
       prepared_road: Map.take(road, ~w(identity interval developed chord)),
       prepared_tail: prepared["tail"],
       terminal_transport: TerminalBearinging.read(CardMotor.initial())
     },
     "Separate right-side Return comparison. Mounted Road station, Traction and next Landinging remain held."}
  end

  defp historical(id), do: Enum.find(GeometryExploration.references(), &(&1.id == id))

  defp neutral do
    [pocket | _] = CardThreshold.source()["pockets"]

    %{
      pocket: pocket["key"],
      readings:
        Map.new(["A", "B"], fn chart ->
          {chart, EmbodiedRegarding.receiving(pocket, [0, 0], 0, chart)}
        end)
    }
  end

  defp seat_frame(neutral, point, side) do
    source = neutral.readings[side]

    %{
      point: CardRelationings.point(point, side),
      basis: basis(@axes, side),
      eye: source["eye"],
      reference_camera: source["invariantCamera"],
      light: source["projection"],
      target: source["target"],
      optical_point: CardRelationings.point(point, side),
      relative_level: neutral.readings["A"]["eye"] |> eye_height(),
      seat: source["sacral"],
      pocket: neutral.pocket,
      bearing: source["bearing"],
      monitor: source["monitorObstruction"]
    }
  end

  defp eye_height([_, y, _]), do: y
  defp eye_height(%{"origin" => [_, y, _]}), do: y

  defp path(points, side) do
    signed = Enum.map(points, &CardRelationings.point(&1, side))
    %{path: signed, reverse: Enum.reverse(signed), delta: sub(List.last(signed), hd(signed))}
  end

  defp plane(section, side) do
    %{
      center: CardRelationings.point(section["center"], side),
      basis: basis(section["basis"], side),
      corners: Enum.map(section["corners"], &CardRelationings.point(&1, side))
    }
  end

  defp basis(axes, side) do
    origin = CardRelationings.point([0, 0, 0], side)
    Enum.map(axes, &sub(CardRelationings.point(&1, side), origin))
  end

  defp extent(points) do
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)
  end

  defp glass(id, title, four) do
    native = AtRestGlass.read(CardMotor.initial())
    [low, high] = native.glass.bounds
    inward = Enum.reverse(Enum.map(native.glass.face, fn [x, y, _] -> [x, y, List.last(low)] end))
    faces = %{outward: native.glass.face, reciprocal_stock: inward}

    signed =
      for side <- ["A", "B"], into: %{} do
        {side,
         %{
           author_origin: CardRelationings.point(native.glass.head, side),
           author_basis: basis(native.glass.basis, side),
           normals:
             basis(
               [List.last(native.glass.basis), scale(List.last(native.glass.basis), -1)],
               side
             ),
           faces:
             Map.new(faces, fn {face, corners} ->
               {face, Enum.map(corners, &CardRelationings.point(&1, side))}
             end)
         }}
      end

    %{
      office: "glass",
      id: id,
      title: title,
      four: four,
      source: "cb:glass · AtRestGlass.read/1",
      source_revision: native.source,
      anchor: native.glass.head,
      bounds: native.glass.bounds,
      dimensions: sub(high, low),
      author_uv: [0, 0],
      signed: signed,
      four_corners: [[0, 0], [4, 0], [4, 4], [0, 4]],
      four_center: [2, 2],
      relay: native.addresses,
      limit:
        "Reversible inscription placement. Physical pane turn, Ribbon clearance and passage remain held."
    }
  end

  defp locks(endpoint, station) do
    reference = Computatorium.reference()
    proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())

    state =
      ResponsiveApproach.initial()
      |> ResponsiveApproach.command("curvature-lock", %{"reference" => endpoint})
      |> ResponsiveApproach.command("bar-regarding", %{"station" => Integer.to_string(station)})

    registered = ProjectioningManifold.reliable()
    a = TransverseRegarding.read(reference, state, proposal, "A")

    %{
      office: "lock",
      id: endpoint,
      title: "WAISTBAND · supported LOCKINGS",
      source: "TransverseRegarding.read/4 and locked_curve/4",
      anchor: a["grip"],
      station: station,
      holdings: a["lockings"],
      sections:
        Map.new(["here", "staging"], fn id ->
          {id, %{a: plane(registered[id], "A"), b: plane(registered[id], "B")}}
        end),
      signed:
        for(
          side <- ["A", "B"],
          into: %{},
          do: {side, TransverseRegarding.locked_curve(reference, state, proposal, side)}
        ),
      bar: Map.take(a, ~w(seam bar grip foldDegrees)),
      section: TransverseRegarding.move_section(reference, state, registered["here"]["corners"]),
      limit:
        "OUT and UP held through ACROSS. Curvature holds one endpoint. Additional lock combinations remain open."
    }
  end
end
