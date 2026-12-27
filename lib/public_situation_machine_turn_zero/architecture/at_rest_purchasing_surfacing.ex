defmodule PublicSituationMachineTurnZero.Architecture.AtRestPurchasingSurfacing do
  @moduledoc "Read-only signed FIVE and MEDIUM seat outreading in the existing NINTH Folder."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestGroundwardGallery,
    AtRestInvoluming,
    AtRestPreparedCrossing,
    Bearingings,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    HelicalNext,
    HeldPurchase,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @extent 0.01
  @medium "TraversalingPurchase.medium/0"

  @doc "The prepared own Door ONE Line at FIVE, in the same signed frame as the Bar."
  def door_one(%{chart: chart, origin: center, point: point, datum: datum}) do
    structural = FurnishingSurface.fifth_projection(chart)
    delta = sub(point, center)

    %{
      source: datum.source,
      office: :door_one_pittoning_comparison,
      reference: center,
      point: point,
      offset: delta,
      line: datum.line,
      structural_five: structural.point,
      displaced_five: add(structural.point, delta),
      return: center,
      mounted_contact: nil
    }
  end

  def read(cards, restep, crossing \\ nil, groundward \\ nil, netting \\ nil) do
    medium = TraversalingPurchase.medium()
    five = FurnishingSurface.fifth_projection("A")
    direction = unit(five.offset)
    endpoint = add(five.point, scale(direction, @extent))
    resolution = [five.point, endpoint]
    held = HeldPurchase.current(cards, "A", restep)
    coil = HelicalNext.reference()

    rows =
      [
        relation(
          "FIVE · ultimate COB Projectioning",
          five.source,
          [resolution],
          "appointed projection"
        )
      ] ++
        medium_relations(medium) ++
        boundaries(cards, restep, coil) ++
        through_four(crossing) ++ station_section() ++ cup_outreading(medium)

    %{
      authority: "CR-197 TWO · 8ad5395afc301a53499a6cedce7aa8fc1482e6da",
      route: ["NINTH", "FIVE Purchasing Surfacing", "EN-Furnishingmentings Folder"],
      standing: medium["standing"],
      resolution: %{
        extent: @extent,
        source: five.source,
        origin_address: "structural FIVE point",
        bearing_address: "structural FIVE rotated offset",
        inverse_residual: residual(resolution),
        mounted_receiver: nil
      },
      horizons: %{
        current: HeldPurchase.describe(held),
        next:
          if(restep[:prepared],
            do: Map.take(restep.prepared, [:preceding, :pocket, :address, :draft_revision])
          ),
        following: "Requires the next qualified successor receipt"
      },
      charts:
        Map.new(~w(A B), fn chart ->
          point = &CardRelationings.point(&1, chart)
          [from, toward] = Enum.map(resolution, point)
          direction = sub(point.(direction), point.([0, 0, 0]))

          {chart,
           %{
             seat: point.(medium["seat"]),
             involuming: involuming(cards, restep, crossing, groundward, chart),
             crossing_registration: prepared_crossing(crossing, netting, groundward, chart),
             from: from,
             toward: toward,
             direction: direction,
             displacement: sub(toward, from),
             returned: sub(toward, scale(direction, @extent)),
             relations: Enum.map(rows, &signed(&1, medium["seat"], chart))
           }}
        end)
    }
  end

  defp prepared_crossing(crossing, netting, groundward, chart) do
    case AtRestPreparedCrossing.read(netting, groundward, chart) do
      nil ->
        nil

      prepared ->
        with %{registration: %{}, origin: _, source: _} <- crossing,
             %{common_square_binding: common} <-
               ProjectioningManifold.crossing_regard(crossing, chart) do
          residual =
            Enum.zip_with(common.ordered_four, prepared.ordered_four, &norm(sub(&1, &2)))
            |> Enum.max()

          comparison = %{
            reference: common.source,
            measured_corner_residual: residual,
            relation:
              if(residual < 1.0e-9, do: :same_registered_square, else: :distinct_prepared_square),
            receipt: prepared.receipt,
            originating_occurrence: prepared.originating_occurrence,
            mounted: nil
          }

          Map.put(prepared, :common_square_comparison, comparison)
        else
          _ -> prepared
        end
    end
  end

  defp involuming(cards, restep, crossing, groundward, chart) do
    case AtRestInvoluming.read(cards, restep, groundward, chart) do
      nil ->
        nil

      prepared ->
        halves = crossing && ProjectioningManifold.crossing_regard(crossing, chart).diagonals
        Map.put(prepared, :crossing_diagonals, halves)
    end
  end

  defp medium_relations(medium) do
    singles =
      for key <- ~w(zero groundward seat sacral eye projectioning soundCup) do
        relation(key, "#{@medium}#/#{key}", [[medium[key]]])
      end

    hips =
      Enum.map(medium["hips"], fn {side, point} ->
        relation("#{side} hip", "#{@medium}#/hips/#{side}", [[point]])
      end)

    triangles =
      EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["hipSections"]
      |> Enum.with_index(1)
      |> Enum.map(fn {section, i} ->
        face(
          "Hip section #{i}",
          "EmbodiedRegarding.read/4#/hipSections/#{i - 1}",
          section["vertices"]
        )
      end)

    fittings =
      for {address, paths} <- Enum.sort(medium["machinePiece"]["fittings"]) do
        relation(address, "#{@medium}#/machinePiece/fittings/#{address}", paths)
      end

    singles ++
      hips ++
      triangles ++
      fittings ++
      [
        relation("Needle shaft", "#{@medium}#/needle", [medium["needle"]]),
        relation("Footing", "#{@medium}#/footing/native", [medium["footing"]["native"]]),
        face(
          "Footing platform",
          "#{@medium}#/footing/coil/platform",
          medium["footing"]["coil"]["platform"]
        ),
        face("Slate", "#{@medium}#/slate/native/0", hd(medium["slate"]["native"])),
        relation("Tongue axle", "#{@medium}#/tongue/axle", [medium["tongue"]["axle"]]),
        relation("Gimbal axis at sacral", "#{@medium}#/gimbalizing/axis", [[medium["sacral"]]])
        |> Map.put(:axis, medium["gimbalizing"]["axis"]),
        relation("Bearinging origin", "#{@medium}#/bearing/origin", [
          [medium["bearing"]["origin"]]
        ])
        |> Map.put(:axis, medium["bearing"]["axis"]),
        relation("WEDGING center", "#{@medium}#/wedging/center", [[medium["wedging"]["center"]]]),
        relation("HERE center", "#{@medium}#/here/center", [[medium["here"]["center"]]])
      ] ++
      Enum.with_index(medium["seventh"], fn section, index ->
        face(
          "SEVENTH prepared section #{index + 1}",
          "#{@medium}#/seventh/#{index}/corners",
          section["corners"],
          "prepared reference"
        )
      end)
  end

  defp boundaries(cards, restep, coil) do
    cabinet = Computatorium.intervening()
    reference = Computatorium.reference()
    reliable = ProjectioningManifold.reliable()
    guide = Bearingings.zeroeth("A")

    joins =
      for join <- Computatorium.joining_lines(),
          do: relation(join.office, join.source, [join.points])

    faces =
      Enum.with_index(cabinet.faces, fn points, i ->
        face("CUBICAL cabinet face #{i + 1}", "#{cabinet.source}/#{i}", points)
      end)

    surveys =
      for survey <- AtRestGroundwardGallery.bellows(cards, "A").bearings do
        relation(survey.address, "ResponsiveApproach.doors/1 · #{survey.address}", [
          [survey.from, survey.toward]
        ])
        |> Map.put(:finite, survey.monitor_cut)
      end

    stations =
      Enum.with_index(coil.stations, fn station, index ->
        relation(
          "Coil station #{station.index} · #{station.degrees}°",
          "#{coil.source} · sample #{station.sample}",
          [[station.point]],
          "prepared reference"
        )
        |> Map.merge(%{axis: station.ray, station: index})
      end)

    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    pointer =
      case HeldPurchase.pointer(pose, "A") do
        %{origin: origin, tip: tip} ->
          [
            relation(
              "Pointingable Thing",
              "HeldPurchase.pointer/2 · exact current native pose",
              [[origin, tip]],
              "own native regard"
            )
          ]

        _ ->
          []
      end

    archive = AtRestBodilySection.resurfacing("A")

    body =
      for row <- archive.rows do
        relation(
          row.id,
          "#{archive.source}#/landmarks/#{row.id}",
          [[row.point]],
          "archived Body comparison"
        )
      end

    road =
      with %{reservation: %{"registration" => reference}} <- restep[:prepared],
           %{"registration" => ^reference, "path" => path} <-
             FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(cards)) do
        [
          relation(
            "Prepared Road",
            "FurnishingSurface.road_registration/1",
            [path],
            "prepared owner-local course"
          )
        ]
      else
        _ -> []
      end

    dandelion =
      relation(
        "Dandelion · finite Rooming directions and ordered Coil",
        "ResponsiveApproach.doors/1 · #{coil.source}",
        Enum.flat_map(surveys, & &1.paths) ++ [Enum.map(coil.stations, & &1.point)],
        "registered local references"
      )

    [
      dandelion,
      relation(
        "Ordered Coil",
        coil.source,
        [Enum.map(coil.stations, & &1.point)],
        "prepared reference"
      ),
      relation("Native Bar", "Computatorium.reference/0#/bar", [reference.bar]),
      relation("Guide Meridian", "ProjectioningManifold.reliable/0#/guide", [
        [guide["from"], guide["toward"]]
      ]),
      face(
        "HERE Square",
        "ProjectioningManifold.reliable/0#/here/corners",
        reliable["here"]["corners"]
      ),
      face(
        "Monitor",
        "ProjectioningManifold.reliable/0#/monitor/corners",
        reliable["monitor"]["corners"]
      ),
      face(
        "Grounded HERE",
        "HelicalNext.reference/0#/groundward/boundary",
        coil.groundward["boundary"]
      )
    ] ++ joins ++ faces ++ surveys ++ stations ++ body ++ pointer ++ road
  end

  defp station_section do
    valve = ClaspedSections.valve()
    reading = ClaspedSections.seat_pan(valve.references["Station 24"], "A")
    native = reading["nativeStation24"]
    reference = Computatorium.reference()
    rail = Computatorium.vertical_rail()

    [
      relation(
        "Station 24 · native Pan section",
        "ClaspedSections.seat_pan/2 · " <> native["source"],
        [[native["point"]]],
        "fixed native section"
      )
      |> Map.put(:pan, Map.take(native, ~w(margin occupiedPassageAvailable))),
      relation(
        "Station 24 section · Tongue and Pan axle",
        reading["source"],
        [[reading["lowerReference"], reading["upperReference"]]]
      ),
      relation(
        "Station 24 section · Groundward Post to EIGHT",
        "Computatorium.vertical_rail/0",
        [Enum.map(rail.stations, & &1.point)]
      ),
      relation(
        "Station 24 section · structural Bar",
        "Computatorium.reference/0#/bar",
        [reference.bar]
      )
    ]
  end

  defp cup_outreading(medium) do
    perch = NinthPerch.read()
    %{normal: normal, corners: [plane | _] = corners} = perch.readable
    cup = medium["soundCup"]
    incidence = ProjectioningManifold.incidence(corners, cup, scale(normal, -1))

    [
      relation(
        "NINTH CUP · finite OUT-Reading",
        "#{@medium}#/soundCup → #{perch.source}#/readable",
        [[cup, incidence.point]]
      )
      |> Map.merge(%{
        axis: normal,
        finite: Map.put(incidence, :finite, incidence.inside),
        signed_side: dot(sub(cup, plane), normal)
      })
    ]
  end

  defp through_four(%{source: source, registration: %{"corners" => corners}} = crossing) do
    wharf = NinthPerch.wharf_regard(NinthPerch.read(), crossing, "A")
    upper = wharf.down_from_ninth
    four = wharf.through_four

    [
      relation("Down from NINTH", upper.source, [[upper.from, upper.toward]]),
      face("FOUR · finite purchasing face", source, corners),
      relation("NINTH Eye through FOUR", source, [[four.from, four.toward]])
      |> Map.put(:finite, four.incidence && Map.put(four.incidence, :finite, four.finite_forward))
    ]
  end

  defp through_four(_), do: []

  defp relation(name, source, paths, phase \\ "registered reference"),
    do: %{name: name, source: source, paths: paths, phase: phase}

  defp face(name, source, [a, b, c | _] = points, phase \\ "registered reference") do
    relation(name, source, [points ++ [a]], phase)
    |> Map.put(:axis, unit(cross(sub(b, a), sub(c, a))))
  end

  defp signed(row, seat, chart) do
    point = &CardRelationings.point(&1, chart)
    paths = Enum.map(row.paths, fn path -> Enum.map(path, point) end)
    origin = paths |> hd() |> hd()
    axis = row[:axis]
    finite = row[:finite]

    Map.merge(row, %{
      paths: paths,
      origin: origin,
      seat_offset: sub(origin, point.(seat)),
      axis: axis && sub(point.(axis), point.([0, 0, 0])),
      finite: finite && Map.update!(finite, :point, point),
      extent:
        Enum.sum(
          for path <- paths, [a, b] <- Enum.chunk_every(path, 2, 1, :discard), do: norm(sub(b, a))
        ),
      inverse_residual: residual(Enum.concat(row.paths))
    })
  end

  defp residual(points) do
    points
    |> Enum.map(fn point ->
      returned = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
      norm(sub(returned, point))
    end)
    |> Enum.max()
  end
end
