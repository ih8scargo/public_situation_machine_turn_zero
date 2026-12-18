defmodule PublicSituationMachineTurnZero.Architecture.PlacedInscriptions do
  @moduledoc "Source-addressed inscriptions placed on the existing NINTH geometry."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    AtRestGlass,
    BowStringRegard,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    ConjointReferenceBar,
    NinthPerch,
    ProjectioningManifold,
    RetainedFifth,
    ReciprocalOptics,
    ResponsiveApproach,
    RibbonSection,
    SameMaterialSource,
    SensoryRegarding,
    TheatreMotor,
    ThereHereRegard,
    TransverseCircuit,
    TwoArrows
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(cards, chart, sixth, turn_regard, crossing, perch \\ NinthPerch.read()) do
    contract = turn_regard.succession
    guide = sixth.return_reference
    wall = sixth.yt_to_xt
    stand = sixth.diagonals.b
    %{source: wall_source, face: wall_face} = longhouse = TransverseCircuit.longhouse_wall()
    bow = BowStringRegard.read(longhouse, chart)

    bow =
      with %{turn: index} <- contract,
           %{turn: %{"index" => ^index} = turn} <- SameMaterialSource.read(cards) do
        BowStringRegard.with_recorded(bow, turn, chart)
      else
        _ -> bow
      end

    [lower_left, _, _, upper_left] = wall_face["corners"]
    left_edge = signed([lower_left, upper_left], chart)
    midpoint = average(lower_left, upper_left)
    [voice | _] = hd(CardThreshold.source()["paths"]["c-voice"])
    caging = RibbonSection.head(crossing.origin, nil)
    nozzle = Enum.find(TransverseCircuit.ordinary(chart, "forward").legs, &(&1.id == "nozzle"))
    elected_lantern = lanterning(cards, chart, contract)
    locality = ThereHereRegard.read(cards, chart)
    wharf = NinthPerch.wharf_regard(perch, crossing, chart)
    prepared_head = TwoArrows.head(%{}, nil)["precedingPinning"]
    prepared_tail = ProjectioningManifold.prospective_tail(nil)

    fixed = [
      row(
        "xt-to-xt",
        "XT TO XT",
        :reference,
        sixth.xt_to_xt.source,
        sixth.xt_to_xt.transverse.signed,
        chart,
        measure(:chord, sixth.xt_to_xt.transverse.chord)
      ),
      row(
        "xt-to-yt",
        "XT TO YT",
        :reference,
        stand.id <> " · straight Doll Stand comparison",
        stand.course.signed,
        chart,
        nil,
        "Historical straight reference · mounted Stand held"
      ),
      row(
        "yt-to-yt",
        "YT TO YT",
        :reference,
        wall.collar.source,
        wall.collar.signed,
        chart,
        measure(:chord, wall.collar.chord),
        "Same SIX Reference as YT TO XT · separate office"
      ),
      row(
        "yt-to-xt",
        "YT TO XT",
        :reference,
        wall.collar.source,
        wall.collar.signed,
        chart,
        measure(:chord, wall.collar.chord),
        "SIX Collar reference · shared Wall mount held"
      ),
      row(
        "wall-survey",
        "Surveyed Wall",
        :dimension,
        wall.surveyed.source,
        wall.surveyed.signed,
        chart,
        measure(:developed, wall.surveyed.developed),
        "Separate 4√2 candidate"
      ),
      row(
        "transverse-one",
        "Local ONE",
        :dimension,
        sixth.xt_to_xt.local_unit.id,
        sixth.xt_to_xt.local_unit.signed,
        chart,
        measure(:chord, sixth.xt_to_xt.local_unit.chord)
      ),
      row(
        "six-arc",
        "Reference Arc OF SIX",
        :reference,
        guide.source,
        guide.signed,
        chart,
        measure(:developed, guide.developed),
        "Native Return comparison · mounted fit held"
      ),
      row(
        "four-gauge",
        "FOUR Gauge return",
        :dimension,
        turn_regard.gauge.source,
        turn_regard.gauge.section,
        chart,
        nil,
        "A04 fixed SIX radius 1.5 in its own registered chart"
      )
    ]

    holding =
      pinning_rows(
        %{
          head: %{source: prepared_head["source"], point: point(prepared_head["point"], chart)},
          tail: %{source: prepared_tail["source"], point: point(prepared_tail["center"], chart)}
        },
        chart
      )

    comparison = [
      row(
        "linchpin",
        "SIX linchpin · √2 held",
        :held,
        "CardThreshold.source/0#/paths/c-voice/0",
        [point(voice, chart)],
        chart,
        nil,
        "VOICING source · signed ONE endpoints to mounted Caging held"
      ),
      row(
        "head-corner",
        "Lower-left Regard",
        :comparison,
        "ProjectioningManifold.corner_regard/3",
        sixth.tunneling.corner_comparison,
        chart,
        nil,
        "Retained corner and its established course"
      ),
      row(
        "head-midpoint",
        "Center-left Head trial",
        :held,
        wall_source,
        left_edge,
        chart,
        nil,
        "Midpoint of registered Longhouse wall edge · mounted Head held"
      )
    ]

    %{
      chart: chart,
      scope: "Owner-local NINTH Regard",
      fixed: fixed ++ table_dimensions(chart) ++ holding ++ bow_rows(bow, chart),
      particular:
        directed(crossing, sixth.turn, chart) ++
          material(cards, contract, chart) ++
          List.wrap(elected_lantern && elected_lantern.inscription) ++
          own_screen_row(bow, chart),
      comparisons: comparison ++ there_here_rows(locality, chart) ++ wharf_rows(wharf, chart),
      wharf: wharf,
      there_here: locality,
      inaugural_points: %{
        source: "EmbodiedRegarding.read/4 · own Seat and PITTONING",
        seat: Enum.find(locality.points, &(&1.id == "seat")).point,
        named_points:
          Enum.filter(locality.points, &(&1.id in ~w(sacral-point left-hip right-hip))),
        enrolled_endpoints: nil
      },
      crossing: ProjectioningManifold.crossing_regard(crossing, chart),
      bow_string: bow,
      reference_bar: ConjointReferenceBar.proposal(),
      coiling: ConjointReferenceBar.coiling(chart),
      table_regarding: table_regarding(turn_regard, chart),
      lanterning: elected_lantern,
      head_trial: head_trial(cards, contract, wall_source, wall_face, midpoint, chart),
      linchpin: %{
        appointment: "YT TOWARD XT FROM HERE is SIX · YT TOWARD XT is √2",
        voicing: point(voice, chart),
        measured_extent: nil,
        fitted_cage_endpoint: nil,
        caging_source_comparison: %{
          source: caging["cageSource"],
          candidate: point(caging["openingCenter"], chart),
          chord: norm(sub(caging["openingCenter"], voice))
        },
        nozzle_comparison: %{
          source: nozzle.source,
          from: nozzle.from,
          toward: nozzle.toward,
          chord: norm(sub(nozzle.toward, nozzle.from))
        },
        required: "Signed ONE relation and mounted Caging emission locality."
      }
    }
  end

  def with_local(inscriptions, %{holding_zeroes: zeroes} = local) do
    fixed =
      Enum.reject(inscriptions.fixed, &(&1.id in ["reference-pinning", "traversaling-pinning"]))

    bow = BowStringRegard.with_local(inscriptions.bow_string, local)

    %{
      inscriptions
      | fixed: fixed ++ pinning_rows(zeroes, inscriptions.chart),
        particular: inscriptions.particular ++ own_screen_row(bow, inscriptions.chart),
        bow_string: bow
    }
  end

  def with_local(inscriptions, _), do: inscriptions

  defp own_screen_row(%{own_screen: %{center: center, source: source, phase: phase}}, chart) do
    [
      row(
        "own-screen-center",
        "Own Screen center",
        :comparison,
        source,
        [center],
        chart,
        nil,
        phase
      )
    ]
  end

  defp own_screen_row(_, _), do: []

  defp there_here_rows(locality, chart) do
    points =
      Enum.map(locality.points, fn mark ->
        row(mark.id, mark.label, :comparison, mark.source, [mark.point], chart, nil, mark.phase)
      end)

    points ++
      [
        row(
          "seam-up-two",
          "Projected FOUR → upper SEAM · TWO",
          :comparison,
          locality.two.source,
          locality.two.up,
          chart,
          measure(:chord, locality.two.extent),
          "Signed UP and reciprocal DOWN"
        ),
        row(
          "near-unit-corner",
          "Literal NEAR · unit-corner √2",
          :comparison,
          locality.near_corner.source,
          locality.near_corner.points,
          chart,
          measure(:chord, locality.near_corner.extent),
          "Finite plane comparison"
        ),
        row(
          "near-toward-center",
          "NEAR corner TOWARD center",
          :comparison,
          locality.near_corner.source,
          locality.near_corner.toward_center.points,
          chart,
          measure(:chord, locality.near_corner.toward_center.extent),
          "Signed P₁ TOWARD C · separate directed return comparison"
        )
      ]
  end

  defp bow_rows(%{triangle: triangle, bow_string: bow, screen: screen}, chart) do
    angle = if(abs(triangle.normalized_dot) < 1.0e-9, do: "90°", else: "Held angle")
    from = hd(triangle.upright)
    upright = List.last(triangle.upright)
    base = List.last(triangle.base)

    [
      row(
        "wall-edge",
        "Longhouse edge · .90 u",
        :dimension,
        triangle.source,
        triangle.edge,
        chart,
        measure(:chord, triangle.full_edge)
      ),
      row(
        "wall-half-edge",
        "Longhouse half-edge · .45 u",
        :dimension,
        triangle.source,
        triangle.upright,
        chart,
        measure(:chord, triangle.half_edge)
      ),
      row(
        "right-angle",
        "#{angle} · Wall reference",
        :reference,
        triangle.source,
        [from, upright, base],
        chart,
        nil,
        "Orthogonal legs in the registered Wall frame"
      ),
      row(
        "triangle-diagonal",
        "√2 · Wall comparison",
        :comparison,
        triangle.source,
        triangle.diagonal,
        chart,
        measure(:chord, triangle.diagonal_extent)
      ),
      row(
        "screen-center",
        "Longhouse Screen center",
        :reference,
        screen.source,
        [screen.center],
        chart
      ),
      row(
        "bow-sample",
        "Bow String · retained sample",
        :comparison,
        bow.source,
        bow.original_return,
        chart
      ),
      row(
        "bow-return",
        "Bow String · center Return",
        :reference,
        bow.source,
        bow.center_return,
        chart,
        nil,
        "YT TOWARD XT FROM OVER ACROSS THERE TOWARD HERE · support held"
      )
      |> Map.put(:arrow, true)
    ]
  end

  defp pinning_rows(%{head: head, tail: tail}, chart) do
    [
      row(
        "reference-pinning",
        "Reference Arc PINNING",
        :held,
        head.source,
        [head.point],
        chart,
        nil,
        "FIRST Holding ZERO · Reference Arc mount held"
      ),
      row(
        "traversaling-pinning",
        "Traversaling Arc PINNING",
        :held,
        tail.source,
        [tail.point],
        chart,
        nil,
        "SECOND Holding ZERO · Traversaling Arc mount held"
      )
    ]
  end

  defp table_dimensions(chart) do
    table = ClaspedSections.table("A")
    half = Computatorium.measures().footing_here
    [across | _] = ProjectioningManifold.reliable()["here"]["basis"]
    from = sub(table.center, scale(across, half))
    toward = add(table.center, scale(across, half))
    origin = Computatorium.registration().optics.finished_table
    source = "SeatedSection.read/1 · table halves on the retained HERE axis"

    [
      row(
        "table-three",
        "THREE · Table datum",
        :dimension,
        "Computatorium.registration/0 · finished Table",
        [point(origin, chart)],
        chart
      ),
      row(
        "table-here",
        "Table · HERE 1.5 u",
        :dimension,
        source,
        signed([from, table.center], chart),
        chart,
        measure(:chord, half)
      ),
      row(
        "table-across",
        "Table · OVER ACROSS 1.5 u",
        :dimension,
        source,
        signed([table.center, toward], chart),
        chart,
        measure(:chord, half)
      )
    ]
  end

  defp table_regarding(turn_regard, chart) do
    table = Computatorium.registration().optics
    succession = turn_regard.succession

    origin = point(table.finished_table, chart)
    basis = Enum.map([[1, 0, 0], [0, 0, -1], [0, 1, 0]], &ClaspedSections.vector(&1, chart))

    local =
      if succession do
        [first | _] = succession.road.forward
        last = List.last(succession.road.forward)
        project = fn point -> Enum.map(basis, &dot(sub(point, origin), &1)) end
        from = project.(first)
        toward = project.(last)

        %{
          from: from,
          toward: toward,
          displacement: sub(toward, from),
          development: succession.road.developed,
          road: succession.road.registration
        }
      end

    %{
      source: table.source,
      fixed_datum: point(table.structural_table, chart),
      surface_origin: origin,
      basis: basis,
      road_in_table_basis: local,
      basis_source: "A04 · Fourteenth Gauge Table plan and elevation",
      signed_displacement:
        if(succession, do: Map.take(succession, [:turn, :up_by, :out_by, :oag])),
      where_within: nil,
      stand_binding: nil,
      required: "Same-TURN Stand-to-Table transform and elected WHERE WITHIN Gauge address."
    }
  end

  defp lanterning(cards, chart, %{turn: index, road: road}) do
    rule = TheatreMotor.material_station_rule(cards)
    fields = ~w(station source count if branch then status revision antecedent)

    with %{"station" => "projectioning-cross", "antecedent" => ^index, "status" => status} <-
           rule,
         true <- status in ["satisfied", "unsatisfied"],
         %{"appointment" => appointment, "target" => target} <-
           get_in(cards, ~w(theatre_standing sensory_attention selected)),
         true <-
           Map.drop(appointment, ["status"]) == Map.drop(Map.take(rule, fields), ["status"]),
         %{binding: %{term: term, material: material}, turn: turn} <-
           SameMaterialSource.read(cards),
         %{"turn" => ^index, "revision" => ^term, "material" => ^material} <- target,
         fields <- Map.keys(target),
         stitch when is_map(stitch) <-
           Enum.find(SensoryRegarding.stitches(cards), &(Map.take(&1, fields) == target)),
         %{purchase: %{"pointingable" => pointingable}} <- RetainedFifth.read(cards, turn, chart) do
      cross = point(CivicInstrument.source()["cross"]["point"], chart)

      label =
        row(
          "lanterning",
          "Lanterning Bug · elected",
          :comparison,
          rule["source"],
          [cross],
          chart,
          nil,
          "Human Attentioning · signed Jacket stitch · extent binding held"
        )

      %{
        inscription: label,
        station: rule["station"],
        predicate: rule["if"],
        disposition: rule["status"],
        turn: index,
        road: road.registration,
        file_scoped: is_binary(rule["fileBinding"]),
        signed_needle: signed(stitch["path"], chart),
        pointingable: Map.take(pointingable, ~w(source origin)),
        material_extent: nil,
        oag_binding: nil
      }
    else
      _ -> nil
    end
  end

  defp lanterning(_, _, _), do: nil

  defp directed(_crossing, %{standing: "recorded", quadrangling: course, index: index}, chart),
    do: corner_rows(course, chart, index)

  defp directed(crossing, _, chart) do
    crossing
    |> ProjectioningManifold.corner_regard("lower-left", chart)
    |> corner_rows(chart, nil)
  end

  defp corner_rows(course, chart, index) do
    references = ~w(xt-to-xt xt-to-yt yt-to-yt yt-to-xt)
    phase = if(index, do: "Recorded TURN #{index}", else: "Prepared FOUR Crossing")

    pairs = Enum.chunk_every(course.circuit, 2, 1, :discard)

    Enum.zip_with([pairs, course.legs, references], fn [points, text, reference] ->
      row(
        reference <> "-leg",
        text,
        :directed,
        course.source,
        points,
        chart,
        measure(:chord, norm(sub(List.last(points), hd(points)))),
        phase
      )
      |> Map.put(
        :over_across,
        text <> " OVER ACROSS " <> String.replace(String.upcase(reference), "-", " ")
      )
      |> directed_components()
    end)
  end

  defp wharf_rows(%{outing: eighth, through_four: four, down_from_ninth: ninth}, chart) do
    [
      row(
        "outing-eighth",
        "OUTING AMONG WITH · FROM OUT FROM UP UPON EIGHTH",
        :held,
        eighth.source,
        [eighth.eighth],
        chart,
        nil,
        "EIGHTH reference · signed outgoing material course held"
      ),
      wharf_line(
        "regarding-through-four",
        "Regard ALONG THROUGH FOUR",
        four.face,
        four,
        chart,
        if(four.finite_forward,
          do: "Finite Eye comparison",
          else: "Finite FOUR through-course held"
        )
      ),
      wharf_line(
        "regarding-down-from-ninth",
        "FROM UP UPON NINTH · DOWN TOWARD the Snail Shell",
        ninth.source,
        ninth,
        chart,
        "Inherited downward Regard · EIGHTH boundary comparison"
      )
    ]
  end

  defp wharf_line(id, label, source, %{from: from, toward: toward}, chart, standing) do
    row(
      id,
      label,
      :comparison,
      source,
      [from, toward],
      chart,
      measure(:chord, norm(sub(toward, from))),
      standing
    )
    |> Map.put(:arrow, true)
    |> directed_components()
  end

  defp directed_components(%{native: native, chart: chart} = row) do
    %{up: up, out: out} = Computatorium.axes()
    across = unit(cross(up, out))
    delta = sub(List.last(native), hd(native))
    origin = point([0, 0, 0], chart)

    Map.put(row, :directed, %{
      basis_source: "CardThreshold.source/0 · UP and OUT, with their signed transverse normal",
      axes: Enum.map([up, out, across], &sub(point(&1, chart), origin)),
      up_by: dot(delta, up),
      out_by: dot(delta, out),
      across_by: dot(delta, across),
      unit: "u"
    })
  end

  defp material(cards, contract, chart) do
    comparison = AtRestGlass.traversaling_reservation(chart)

    held =
      row(
        "purchase-there",
        ".01 OVER ACROSS",
        :comparison,
        "AtRestGlass.traversaling_reservation/1 · glass-particular",
        [comparison.from, comparison.toward],
        chart,
        measure(:chord, comparison.extent)
      )

    with %{turn: index, road: road} <- contract,
         %{turn: %{"index" => ^index} = turn} <- SameMaterialSource.read(cards) do
      [held | recorded_material(cards, turn, road, chart)]
    else
      _ -> [held]
    end
  end

  defp recorded_material(cards, turn, road, chart) do
    phase = "Recorded TURN #{turn["index"]}"

    issued =
      case RetainedFifth.read(cards, turn, chart) do
        %{purchase: %{"xtTowardYt" => line, "opening" => at}} ->
          [
            row(
              "nozzle",
              "XT TOWARD YT · Nozzle",
              :directed,
              "RetainedFifth.read/3 · xtTowardYt",
              line,
              chart,
              nil,
              "#{phase} · opened TURN #{at}"
            )
          ]

        _ ->
          []
      end

    road_row =
      row(
        "new-material",
        "YT TOWARD YT · New Material",
        :directed,
        "FurnishingSurface.acquired_road/1 · #{road.registration}",
        road.forward,
        chart,
        measure(:developed, road.developed),
        phase
      )

    [road_row | issued] ++ here_purchase(turn, chart)
  end

  defp here_purchase(turn, chart) do
    receipt = turn["reciprocalSuccession"]
    extent = AtRestFitment.reservations().here

    with [last, before | _] <- Enum.reverse(receipt["road"]["path"]),
         %{"point" => ^last, "from" => ^before, "direction" => direction} <-
           receipt["headTail"]["tail"],
         true <- norm(sub(last, before)) >= extent,
         ^direction <- unit(sub(last, before)) do
      points = signed([sub(last, scale(direction, extent)), last], chart)

      [
        row(
          "purchase-here",
          ".01 HERE",
          :comparison,
          "SameMaterialCourse · signed authored Road Tail",
          points,
          chart,
          measure(:chord, extent)
        )
      ]
    else
      _ -> []
    end
  end

  defp head_trial(cards, contract, source, wall, midpoint, chart) do
    [corner | _] = wall["corners"]

    [lower, _, _, upper] = wall["corners"]
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    rays = ReciprocalOptics.posed_rays(pose)

    posed_hits =
      Map.new(rays, fn {key, %{"origin" => from, "direction" => direction}} ->
        {key, signed_hit(wall["corners"], from, direction, chart)}
      end)

    boundary_controls =
      Map.new([{"corner", lower}, {"midpoint", midpoint}], fn {key, point} ->
        from = rays["eye"]["origin"]
        {key, signed_hit(wall["corners"], from, sub(point, from), chart)}
      end)

    prepared = %{
      source: source,
      wall: signed(wall["corners"], chart),
      corner: point(corner, chart),
      midpoint: point(midpoint, chart),
      edge: signed([lower, upper], chart),
      displacement: norm(sub(midpoint, corner)),
      mounted_head: nil,
      withdraw_existing_transform: nil,
      posed_hits: posed_hits,
      boundary_controls: boundary_controls
    }

    with %{turn: index} <- contract,
         %{turn: %{"index" => ^index, "plane" => plane} = turn} <- SameMaterialSource.read(cards) do
      head = get_in(turn, ~w(reciprocalSuccession headTail head))
      assigned = get_in(head, ~w(projected point))
      receiver = plane["center"]
      monitor = ProjectioningManifold.reliable()["monitor"]["corners"]

      signed_hits =
        for {office, from} <- [left_corner: corner, centered: midpoint],
            into: %{} do
          direction = sub(receiver, from)

          {office,
           %{
             from: point(from, chart),
             toward: point(receiver, chart),
             monitor: signed_hit(monitor, from, direction, chart)
           }}
        end

      Map.merge(prepared, %{
        turn: index,
        retained_head: if(assigned, do: point(assigned, chart)),
        retained_source: head["source"],
        direct_candidates: signed_hits
      })
    else
      _ -> prepared
    end
  end

  defp signed_hit(face, from, direction, chart) do
    if hit = ProjectioningManifold.incidence(face, from, direction),
      do: Map.update!(hit, :point, &point(&1, chart))
  end

  defp row(id, inscription, office, source, points, chart, measured \\ nil, standing \\ nil) do
    from = hd(points)
    toward = List.last(points)
    native = Enum.map(points, &CardRelationings.native_point(&1, chart))

    %{
      id: id,
      inscription: inscription,
      office: office,
      source: source,
      chart: chart,
      points: points,
      native: native,
      from: from,
      toward: toward,
      axis: sub(toward, from),
      measure: measured,
      standing: standing
    }
  end

  defp measure(kind, value), do: %{kind: kind, value: value, unit: "u"}
  defp average(a, b), do: scale(add(a, b), 0.5)
  defp point(native, chart), do: CardRelationings.point(native, chart)
  defp signed(path, chart), do: Enum.map(path, &point(&1, chart))
end
