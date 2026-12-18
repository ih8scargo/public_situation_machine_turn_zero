defmodule PublicSituationMachineTurnZero.Architecture.PlacedInscriptions do
  @moduledoc "Source-addressed inscriptions placed on the existing NINTH geometry."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    AtRestGlass,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    RetainedFifth,
    RibbonSection,
    SameMaterialSource,
    TransverseCircuit,
    TwoArrows
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(cards, chart, sixth, turn_regard, crossing) do
    contract = turn_regard.succession
    guide = sixth.return_reference
    wall = sixth.yt_to_xt
    stand = sixth.diagonals.b
    %{source: wall_source, face: wall_face} = TransverseCircuit.longhouse_wall()
    [lower_left, _, _, upper_left] = wall_face["corners"]
    left_edge = signed([lower_left, upper_left], chart)
    midpoint = average(lower_left, upper_left)
    [voice | _] = hd(CardThreshold.source()["paths"]["c-voice"])
    caging = RibbonSection.head(crossing.origin, nil)
    nozzle = Enum.find(TransverseCircuit.ordinary(chart, "forward").legs, &(&1.id == "nozzle"))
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
      fixed: fixed ++ table_dimensions(chart) ++ holding,
      particular: directed(crossing, sixth.turn, chart) ++ material(cards, contract, chart),
      comparisons: comparison,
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

  def with_local(inscriptions, %{holding_zeroes: zeroes}) do
    fixed =
      Enum.reject(inscriptions.fixed, &(&1.id in ["reference-pinning", "traversaling-pinning"]))

    %{inscriptions | fixed: fixed ++ pinning_rows(zeroes, inscriptions.chart)}
  end

  def with_local(inscriptions, _), do: inscriptions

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
        signed([table.center, from], chart),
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
    end)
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

    prepared =
      %{
        source: source,
        wall: signed(wall["corners"], chart),
        corner: point(corner, chart),
        midpoint: point(midpoint, chart),
        displacement: norm(sub(midpoint, corner)),
        mounted_head: nil,
        withdraw_existing_transform: nil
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
          hit = ProjectioningManifold.incidence(monitor, from, direction)

          {office,
           %{
             from: point(from, chart),
             toward: point(receiver, chart),
             monitor: hit && Map.update!(hit, :point, &point(&1, chart))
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
