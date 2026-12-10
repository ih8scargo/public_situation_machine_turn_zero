alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestBodilySection,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.Resources

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, dot: 2, norm: 1, scale: 2, unit: 1]

chart_b = &CardRelationings.point(&1, "B")
back_to_a = &CardRelationings.native_point(&1, "B")
origin = [0, 0, 0]
vec_b = fn direction -> sub(chart_b.(direction), chart_b.(origin)) end

ab = fn points ->
  %{
    "A" => points,
    "B" => Enum.map(points, chart_b),
    "residual" => Enum.map(points, &norm(sub(&1, back_to_a.(chart_b.(&1))))) |> Enum.max()
  }
end

stock = Computatorium.native_world()["stock"]
[lo, hi] = stock["cb:seat-back"]["bounds"]

seat_back_hit = fn from, toward ->
  delta = sub(toward, from)

  intervals =
    Enum.zip([from, delta, lo, hi])
    |> Enum.map(fn
      {q, d, lower, upper} when abs(d) < 1.0e-12 ->
        if q >= lower && q <= upper, do: [0.0, 1.0]

      {q, d, lower, upper} ->
        Enum.sort([(lower - q) / d, (upper - q) / d])
    end)

  if Enum.all?(intervals) do
    enter = Enum.max([0.0 | Enum.map(intervals, &hd/1)])
    exit = Enum.min([1.0 | Enum.map(intervals, &List.last/1)])

    if enter <= exit do
      %{
        "entry" => enter,
        "exit" => exit,
        "start" => add(from, scale(delta, enter)),
        "end" => add(from, scale(delta, exit))
      }
    end
  end
end

ref = ProjectioningManifold.reliable()
civic = CivicInstrument.source()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
first = hd(CardThreshold.source()["pockets"])
gauge = AtRestTableGauge.gauge()
five_source = TheatreStanding.five_reference()
from_two = body["eye"]["origin"]
table = Computatorium.registration().optics.structural_table
direction = unit(sub(table, from_two))
four = add(table, direction)
five = add(table, scale(direction, 1.5))
ground_foot = hd(Computatorium.native_world()["fixed"]["post"])
ground_direction = sub(body["seat"], ground_foot)
pointing = OriginatingStanding.read()["pointing"]
comparison = AtRestBodilySection.read().cob
fittings = TraversalingPurchase.medium()["machinePiece"]["fittings"]
cross = civic["cross"]["point"]
seam = Computatorium.reference().seam
[seam_start, seam_end] = seam
return_xt = sub(seam_end, seam_start)
hereward = Enum.at(ref["here"]["basis"], 1)

ray_through_plane = fn from, toward ->
  [_, _, z] = from
  dz = Enum.at(toward, 2) - z

  if abs(dz) > 1.0e-12 do
    fraction = (Enum.at(seam_start, 2) - z) / dz
    point = add(from, scale(sub(toward, from), fraction))

    %{
      "parameter" => fraction,
      "point" => point,
      "onFiniteSeam" =>
        abs(Enum.at(point, 1) - Enum.at(seam_start, 1)) < 1.0e-10 &&
          hd(point) >= hd(seam_start) && hd(point) <= hd(seam_end)
    }
  end
end

ray_positions =
  Enum.map([0, 18, 45], fn degrees ->
    a = EmbodiedRegarding.receiving(first, [0, 0], degrees, "A")
    b = EmbodiedRegarding.receiving(first, [0, 0], degrees, "B")

    residuals =
      Enum.flat_map(~w(eye projection), fn id ->
        [
          norm(sub(a[id]["origin"], back_to_a.(b[id]["origin"]))),
          norm(sub(vec_b.(a[id]["direction"]), b[id]["direction"]))
        ]
      end)

    %{"degrees" => degrees, "A" => a, "B" => b, "inverseResidual" => Enum.max(residuals)}
  end)

guard = AtRestScene.read()

native_things =
  guard.things
  |> Enum.filter(
    &(&1.id in ~w(pointingable bodily-cob regarding-eye projectioning-light projectioning-cross projectioning-crossing seat-back))
  )
  |> Enum.map(&Map.take(&1, [:id, :source, :standing, :origin]))

[near, over] = [ref["here"], ref["monitor"]]

{:ok, prepared} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

{:ok, elected} =
  CardMotor.command(prepared, :ft, "ordinary_regarding", %{
    "action" => "point",
    "along" => 0,
    "pivot" => 25,
    "address" => [0, 0],
    "occasion" => FurnishingSurface.ordinary_occasion(prepared)
  })

proposal = FurnishingSurface.ordinary_proposal(elected)
fold = %{ResponsiveApproach.initial() | bar_scan: TransverseRegarding.limit()}
waistband = TransverseRegarding.waistband(Computatorium.reference(), fold, proposal)
fold_body = EmbodiedRegarding.read(25, "monitorPlane", nil, "A")
fold_a = TransverseRegarding.prospective_incidence(waistband, fold, proposal, fold_body, "A")
fold_b = TransverseRegarding.prospective_incidence(waistband, fold, proposal, fold_body, "B")

{:ok, folder} = Resources.navigate("personal", "personal", "garden")
{:ok, resource} = Resources.select("personal", folder["id"], "garden-notes")
resource_readable = match?({:ok, _}, Resources.read(resource, 0))

out = %{
  "native" => Map.take(body, ~w(eye light camera seat sacral cross)),
  "nativeFittings" => Map.take(fittings, ~w(human-bearing main-projection)),
  "nativeSourceSegmentsAtMonitor" =>
    Map.new(~w(human-bearing main-projection), fn key ->
      [from, toward] = hd(fittings[key])
      {key, ProjectioningManifold.incidence(ref["monitor"]["corners"], from, sub(toward, from))}
    end),
  "thisLivePacket" => native_things,
  "directedReceiverComparisons" => ray_positions,
  "fourFoldedWEDGINGS" => %{
    "A" => fold_a,
    "B" => fold_b,
    "materialTurn" => TheatreStanding.current_turn(elected)
  },
  "syntheticGroundwardCatalogue" => %{
    "folder" => Map.take(folder, ~w(id label parent)),
    "resource" => Map.take(resource, ~w(id name label kind source)),
    "readable" => resource_readable,
    "contentPublished" => false
  },
  "FIVE" => %{
    "orderedR59" => ab.([from_two, table, four, five]),
    "twoTowardThree" => direction,
    "fiveThroughFourTowardThree" => scale(direction, -1),
    "theatreSourceSegment" => ab.(five_source),
    "FIVEToTHREEHitsSeatBack" => seat_back_hit.(five, table),
    "TWOToTHREEHitsSeatBack" => seat_back_hit.(from_two, table),
    "gaugeReturnSection" => ab.(gauge.section),
    "gaugeHitsSeatBack" => apply(seat_back_hit, gauge.section),
    "nativeSeatBackBounds" => [lo, hi]
  },
  "hereSquares" => %{
    "reliableHERE" => near,
    "reliableTOWARD" => over,
    "reliableHEREAndTOWARDReciprocal" => [ab.(near["corners"]), ab.(over["corners"])],
    "historicalSeparateFOUR" => CardThreshold.source()["here"] |> Map.take(~w(center basis)),
    "workingSEAM" => ab.(seam),
    "seamVectorA" => return_xt,
    "groundwardUp" => ab.([ground_foot, body["seat"]]),
    "groundwardDirectionA" => ground_direction,
    "hereDirectedA" => hereward,
    "hereDirectedB" => vec_b.(hereward),
    "anchoredOfficeReadbackExample" =>
      AnchoredProjectioning.append(%{
        "origin" => table,
        "seat" => body["seat"],
        "return" => near["center"]
      })
  },
  "COBTowardHERE" => %{
    "measuredCenter" => comparison,
    "fromMeasuredCenterToCross" => ab.([comparison, cross]),
    "measuredCenterToCrossAtWorkingSeamZ" => ray_through_plane.(comparison, cross),
    "pointingOUTcomparison" => pointing["outComparison"],
    "pointingReciprocalComparison" => pointing["reciprocalComparison"],
    "reciprocalAtWorkingSeamZ" => apply(ray_through_plane, pointing["reciprocalComparison"]),
    "tenthMount" => pointing["tenthSeamMount"],
    "candidateHereSideOfPlane" => dot(hereward, sub(from_two, seam_start)),
    "candidateHereSideFromCOBCenter" => dot(hereward, sub(comparison, seam_start)),
    "certifiedCOBTransfer" => nil
  }
}

IO.puts(Jason.encode!(out, pretty: true))
