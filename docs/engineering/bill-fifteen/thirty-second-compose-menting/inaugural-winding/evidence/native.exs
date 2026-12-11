alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestGlass,
  AtRestOnOn,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  InscriptionResolution,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  TransverseRegarding,
  TwoArrows,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailWeave, SnailWeaveGeometry}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{
    "holding" => "detached-winding"
  })

{:ok, cards} = CardMotor.command(cards, :ft, "ordinary_text", %{"text" => "T", "turn" => "0"})
proposed = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposed)
arrow = TwoArrows.prepare(proposed, road, nil)
reference = Computatorium.reference()
reliable = ProjectioningManifold.reliable()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
glass = AtRestGlass.read(cards)
leading = InscriptionResolution.leading_cage()["native"]
toe = leading["leadingToe"]
source_basis = leading["from"]["basis"]
glass_basis = glass.cage.glass_basis
world = Computatorium.native_world()
perch = NinthPerch.read()
chart_b = &CardRelationings.point(&1, "B")

to_glass = fn p ->
  p
  |> CardThreshold.chart(toe, source_basis)
  |> CardThreshold.resolve(glass.glass.head, glass_basis)
end

from_glass = fn p ->
  p
  |> CardThreshold.chart(glass.glass.head, glass_basis)
  |> CardThreshold.resolve(toe, source_basis)
end

[first, last] = reference.bar
bar = sub(last, first)

nearest_bar = fn point ->
  station = dot(sub(point, first), bar) / dot(bar, bar)
  finite = add(first, scale(bar, min(1, max(0, station))))

  %{
    station: station,
    finitePoint: finite,
    residual: norm(sub(point, finite))
  }
end

cages =
  Enum.map(InscriptionResolution.curved_cages(), fn row ->
    native = row["native"]
    glyph = native["glyph"]
    leading_toe = native["leadingToe"]
    placed = to_glass.(leading_toe)
    index = row["index"]

    %{
      id: row["id"],
      letter: row["letter"],
      index: index,
      allocation: row["allocation"],
      interval: row["interval"],
      from: native["from"],
      toward: native["toward"],
      glyph: glyph,
      nativeLeadingToe: leading_toe,
      nativeTrailingToe: native["trailingToe"],
      glassLeadingToe: placed,
      glassTrailingToe: to_glass.(native["trailingToe"]),
      glassGlyph: to_glass.(glyph["point"]),
      glassAcross: sub(to_glass.(add(leading_toe, Enum.at(native["from"]["basis"], 1))), placed),
      centerline: native["centerline"],
      developed:
        native["centerline"]
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.reduce(0, fn [a, b], acc -> acc + norm(sub(b, a)) end),
      inverseResidual: norm(sub(leading_toe, from_glass.(placed))),
      bar: nearest_bar.(placed),
      cells:
        if(index in 11..16,
          do:
            native["faces"]
            |> Enum.drop(2)
            |> Enum.chunk_every(4)
            |> Enum.map(fn faces ->
              faces
              |> List.flatten()
              |> then(fn values -> Enum.chunk_every(values, 3) end)
              |> Enum.uniq()
              |> Enum.map(to_glass)
            end)
        )
    }
  end)

initial = ResponsiveApproach.initial()
limit = TransverseRegarding.limit()

sweep =
  for station <- -limit..limit do
    state =
      ResponsiveApproach.command(initial, "bar-regarding", %{"station" => to_string(station)})

    native = TransverseRegarding.read(reference, state, proposed, "A")
    section = TransverseRegarding.move_section(reference, state, hd(leading["faces"]))

    %{
      station: station,
      grip: native["grip"],
      degrees: native["foldDegrees"],
      side: native["signedNormal"],
      order: native["order"],
      inverseResidual:
        Enum.zip_with(section.inverse, hd(leading["faces"]), &norm(sub(&1, &2)))
        |> Enum.max()
    }
  end

with_positive = ResponsiveApproach.command(initial, "bar-regarding", %{"station" => "1"})

true =
  with_positive == ResponsiveApproach.command(with_positive, "bar-regarding", %{"station" => "6"})

true = initial == ResponsiveApproach.command(with_positive, "return", %{})
true = initial == ResponsiveApproach.command(initial, "pivot-human", %{"delta" => 135})

body_90 = ResponsiveApproach.command(initial, "pivot-human", %{"delta" => 90})
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
held_here = instrument.from_here

pivot_readings =
  for degrees <- 0..body_90.human_pivot do
    reading = EmbodiedRegarding.read(degrees, "monitorPlane", nil, "A")

    %{
      degrees: degrees,
      eye: reading["eye"],
      light: reading["light"],
      sensorSeat: reading["seat"],
      axis: reading["axis"]
    }
  end

axes = Computatorium.axes()

purchase = fn degrees ->
  radians = degrees * :math.pi() / 180
  add(scale(axes.across, :math.cos(radians)), scale(axes.up, :math.sin(radians)))
end

# Compare rotations about explicit distinct native axes. These are free vectors.
axis_for = body["axis"]
rot45 = &RoomRibbon.rotate(&1, axes.across, :math.pi() / 4)
rot90 = &RoomRibbon.rotate(&1, axis_for, :math.pi() / 2)
first45 = rot90.(rot45.([0, 0, 1]))
first90 = rot45.(rot90.([0, 0, 1]))
angle = fn a, b -> :math.atan2(norm(cross(a, b)), dot(a, b)) * 180 / :math.pi() end

gauge = AtRestTableGauge.gauge()
[gauge_from, gauge_to] = gauge.section
back = sources["seat-back"].registration.corners
gauge_hit = ClaspedSections.incidence(back, gauge_from, sub(gauge_to, gauge_from), "A")
needle = CardThreshold.source()["tongue"]["needle"]
archaic = SnailWeaveGeometry.model(SnailWeave.new())

arches =
  archaic.lines
  |> Enum.filter(&String.starts_with?(&1.id, "zeroeth-"))
  |> Enum.map(&Map.take(&1, [:id, :points]))

{executable, 0} = System.cmd("git", ["rev-parse", "HEAD"])

IO.puts(
  Jason.encode!(
    %{
      executable: String.trim(executable),
      letterCages: cages,
      glass: Map.take(glass.glass, [:head, :post, :basis, :bounds]),
      ribbonProfile: Map.take(glass.ribbon, [:width, :thickness, :comparison_thickness]),
      glassCageTransport: %{
        basis: glass_basis,
        origin: glass.glass.head,
        sourceToe: toe,
        sourceBasis: source_basis
      },
      stock:
        Map.merge(
          Map.new(world["stock"], fn {id, item} -> {id, item["bounds"]} end),
          Map.new(perch.supports ++ [perch.plate], fn section ->
            {"ninth:" <> section.id, section.bounds}
          end)
        ),
      arches: arches,
      extents: %{
        roadMeasures: Computatorium.ordinary_road_measures(road),
        tableHalfAandB: AtRestTableGauge.signed_half(),
        seat: body["seat"],
        groundward: reference.ground
      },
      projectedChecking:
        Enum.map(
          glass.addresses,
          &Map.take(&1, [:label, :address, :status, :margin, :eligible, :rays, :receiving])
        ),
      bar: %{
        endpoints: reference.bar,
        heldHere: held_here,
        nativeAxis: axes.across,
        stations: sweep,
        refusedSix: true,
        exactReturn: true
      },
      optics: %{
        eye: instrument.eye,
        light: instrument.light,
        aimedLight: perch.optics.aimed_light,
        crossing: instrument.crossing.corners,
        pivot: pivot_readings,
        maxReciprocal: %{from: List.last(sweep).grip, toward: held_here}
      },
      tables: %{
        physical:
          Map.take(AtRestTableGauge.table(), [
            :structural_table,
            :finished_table,
            :structural_table_path,
            :finished_table_path
          ]),
        flatHere: reliable["here"],
        flatMonitor: reliable["monitor"],
        outComparison: reliable["staging"],
        authoredThere: UpstandingRegarding.prepared()["originatingThere"],
        liftedThere: UpstandingRegarding.prepared()["preparedThere"],
        hinge: reliable["guide"],
        heldSix: world["six"],
        stagingFromHeldSix: AnchoredProjectioning.variance(road["developed"], road["chord"], 0.5)
      },
      purchaseTrial: %{
        directionAt135: purchase.(135),
        reciprocal: scale(purchase.(135), -1),
        primaryPlaneBasis: [axes.across, axes.up],
        distinctAxis45Then90: first45,
        distinctAxis90Then45: first90,
        separationDegrees: angle.(first45, first90),
        inheritedUpperPivot: CardRelationings.continuing()["pivot"]["upper"],
        nativeAxis: axis_for
      },
      gauge: %{
        source: gauge,
        seatBackHit: gauge_hit,
        signedReferences: [gauge_from, gauge_to],
        finiteBack: back,
        returnB: Enum.map([gauge_from, gauge_to], chart_b)
      },
      order:
        Enum.map([-0.1, 0.0, 0.1], fn depth ->
          native = FurnishingSurface.normal_order(depth)
          %{depth: depth, orderA: native, orderB: Enum.reverse(native)}
        end),
      partition: %{
        sourceFractions: Enum.map(CardThreshold.source()["material"], & &1["fraction"]),
        nativeOrdinaryDraftPresent: is_binary(proposed["draftDigest"]),
        qualifyingSurface: FurnishingSurface.proposal(cards)
      },
      needle: %{native: needle, head: arrow["head"], tail: arrow["tail"]},
      noMaterialAcquired: is_nil(cards["piece"])
    },
    pretty: true
  )
)
