defmodule PublicSituationMachineTurnZero.Architecture.SeventhReference do
  @moduledoc "The ordinary prepared reference and signed Bar comparisons through SEVEN."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardRelationings,
    CardThreshold,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    SeventhPivot,
    SheetAugmentation,
    TheatreStanding,
    TransverseRegarding,
    TraversalingPurchase,
    UpstandingRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, RoomToyBox}

  @source "d5b92a090f9445bc3e6ed4582a6ef26dc2ef038f"
  @appointment "twenty-sixth-seven-re-referencing.md"
  @native_inverse_tolerance 1.0e-9

  @composition Path.expand(
                 "../../../docs/architecture/inspectioning/one-working-machine/composition.json",
                 __DIR__
               )
  @external_resource @composition
  @things @composition
          |> File.read!()
          |> Jason.decode!()
          |> Map.fetch!("things")
          |> Map.new(&{&1["id"], &1})

  def read(cards, approach, proposal, face, ribbon, upstanding) do
    reliable = ProjectioningManifold.reliable()
    prepared = UpstandingRegarding.prepared()
    reference = Computatorium.reference()
    curve = TransverseRegarding.locked_curve(reference, approach, proposal, face)
    fold = TransverseRegarding.read(reference, approach, proposal, face)
    arm = TransverseRegarding.waistband(reference, approach, proposal)
    medium = TraversalingPurchase.medium()
    body = EmbodiedRegarding.read(approach.human_pivot, approach.seated_plane, nil, "A")
    current = TheatreStanding.current_turn(cards)
    receipt = current && current["reciprocalSuccession"]
    turns = TraversalingPurchase.course(cards)["turns"] || []
    predecessor = get_in(Enum.at(turns, -2), ["reciprocalSuccession"])
    draft = FurnishingSurface.read(cards)["text"]
    native_path = Enum.map(curve.approaching, &CardRelationings.native_point(&1, face))
    arc = Bearingings.arc(native_path, "A")
    base_path = Enum.map(proposal["wedgings"], & &1["center"])
    bar_fold = seated_fold(arm, body)
    road = FurnishingSurface.road_interval(proposal)
    gauge = get_in(upstanding, ["gauge"])
    guide = reliable["guide"]
    half_sections = CardThreshold.source()["seam"]["halfSections"]
    [middle | _] = hd(half_sections)["path"]
    seams = SeventhPivot.seam_reference(face)

    %{
      "appointment" => @appointment,
      "sourceRevision" => @source,
      "inherited" => Map.take(medium, ~w(standing seat sacral zero groundward)),
      "seat" => Map.take(body, ~w(seat sacral hipRegistration axis sacralRay cross)),
      "receivingPan" => %{
        "appointedExtent" => 0.15,
        "source" => @appointment,
        "mountedDatum" => nil,
        "signedDirection" => nil
      },
      "acquired" => receipt && acquired_reference(receipt),
      "preceding" => predecessor && acquired_reference(predecessor),
      "bearingDelta" =>
        if(receipt && predecessor, do: receipt["bearing"] - predecessor["bearing"]),
      "prospect" => Map.take(proposal, ~w(from draftDigest pocket address bearing bearingSource)),
      "cageOccupancy" => %{
        "curvedPosition" => ribbon["sourceSpecimen"]["id"],
        "firstHead" => ribbon["reservation"]["authored"],
        "draftHead" => if(proposal["draftDigest"], do: String.first(draft)),
        "acquiredHead" => if(receipt, do: String.first(cards["piece"]["text"])),
        "acquiredMaterial" => receipt && receipt["material"],
        "materialRevision" => receipt && receipt["revision"],
        "latticeAddress" => nil,
        "required" =>
          "Exact correspondence from the signed inscription position to a mounted EIGHT cell"
      },
      "three" => %{
        "office" => "THREE · reliable reference",
        "source" => "ProjectioningManifold.reliable/0",
        "plane" => reliable["here"],
        "carrier" => carrier(guide, RoomRibbon.width())
      },
      "four" => %{
        "office" => "FOUR · THERE Square FROM HERE",
        "source" => prepared["source"],
        "plane" => prepared["preparedThere"],
        "depths" => prepared["stageSignedDepths"],
        "carrier" => carrier(guide, ribbon["ribbonWidth"]),
        "stitch" => nil
      },
      "seams" => %{
        "reliable" => reliable["seam"],
        "mountedBar" => arm.bar,
        "nativeQuarterStart" => middle,
        "cageMouth" => ribbon["reservation"]["opening"],
        "cageChart" => ribbon["reservation"]["frame"],
        "sixth" => seams.sixth,
        "seventh" => seams.seventh,
        "commonPoint" => seams.common_point,
        "purchaseReference" => seams.purchase,
        "mountedCommonPoint" => seams.mounted_common_point,
        "triangleRequired" => ["directedSixthLeg", "directedSeventhLeg", "mountedCageCommonPoint"]
      },
      "bar" => %{
        "coordinate" => curve.station,
        "lock" => curve.lock,
        "degrees" => curve.degrees,
        "held" => curve.held,
        "axis" => curve.axis,
        "approaching" => curve.approaching,
        "returning" => curve.returning,
        "source" => curve.source,
        "axisSource" => curve.axis_source,
        "zeroReproducesReference" =>
          ordered_zero(curve.station, native_path, base_path).qualified,
        "grip" => arm.grip,
        "order" => fold["order"],
        "signedNormal" => fold["signedNormal"],
        "seatedToFold" => bar_fold,
        "valve" => fold["valve"],
        "road" => %{
          "source" => curve.road.source,
          "developed" => arc["developed"],
          "chord" => arc["chord"],
          "unscrolled" => curve.road.unscrolled,
          "seven" => AnchoredProjectioning.variance(arc["developed"], arc["chord"], nil),
          "enteredGaugeExtent" => gauge && gauge["entered"],
          "gaugeRoad" => gauge && gauge["source"],
          "prospectiveRoad" => road["registration"],
          "barAndRoadShareOrderedSource" => base_path == road["path"],
          "sharedVarianceLaw" =>
            "AnchoredProjectioning.variance/3 · developed length minus chord length"
        }
      },
      "table" => table_comparison(cards, proposal),
      "inscriptions" => inscription_references(),
      "inscriptionAncestry" => inscription_ancestry(),
      "additionalU" => %{"office" => "U · ZERO WITH BEARINGING", "signedBarCorrespondence" => nil}
    }
  end

  def registered_zero(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    reference = Computatorium.reference()
    base = Enum.map(proposal["wedgings"], & &1["center"])
    arc = Bearingings.arc(base, "A")
    cubical = RoomToyBox.body_bearing()

    Map.new(["A", "B"], fn face ->
      approach =
        cards
        |> get_in(["native", face])
        |> ResponsiveApproach.restore()
        |> ResponsiveApproach.command("bar-regarding", %{"station" => "0"})

      curve = TransverseRegarding.locked_curve(reference, approach, proposal, face)
      returned = Enum.map(curve.approaching, &CardRelationings.native_point(&1, face))
      zero = ordered_zero(curve.station, returned, base)
      point = &CardRelationings.point(&1, face)
      up = sub(point.([0, 1, 0]), point.([0, 0, 0]))
      endpoints = Enum.map(cubical.endpoints, point)

      {face,
       %{
         zero: zero,
         bar: %{source: curve.source, points: curve.approaching, inverse: returned},
         cubical: %{
           source: "room-from-axle-v1",
           endpoints: endpoints,
           up: up,
           horizontal_run: 6 * :math.sqrt(2),
           length: cubical.length,
           elevation: cubical.elevation,
           flat_appearance: cubical.flat_appearance,
           differential: cubical.flat_appearance - cubical.elevation
         },
         remainder: AnchoredProjectioning.variance(arc["developed"], arc["chord"], nil)
       }}
    end)
  end

  def ordered_zero(station, returned, reference) do
    residual =
      if length(returned) == length(reference) and length(reference) > 1 do
        returned
        |> Enum.zip_with(reference, &norm(sub(&1, &2)))
        |> Enum.max()
      end

    %{
      station: station,
      residual: residual,
      qualified: station == 0 and is_number(residual) and residual <= @native_inverse_tolerance
    }
  end

  defp acquired_reference(receipt) do
    receipt
    |> Map.take(
      ~w(turn material revision bearing bearingSource predecessor pinning needles ribbonSection)
    )
    |> Map.put("road", get_in(receipt, ["road", "registration"]))
  end

  defp carrier(guide, width) do
    center = guide["origin"]
    axis = guide["axis"]

    %{
      "width" => width,
      "guide" => guide,
      "edgeMiddleEdge" => Enum.map([-width / 2, 0, width / 2], &add(center, scale(axis, &1)))
    }
  end

  defp seated_fold(arm, body) do
    [a, b] = arm.seam
    axis = unit(sub(b, a))
    center = scale(add(a, b), 0.5)
    radians = arm.fold * :math.pi() / 180

    forward = &add(arm.grip, RoomRibbon.rotate(sub(&1, center), axis, radians))
    inverse = &add(center, RoomRibbon.rotate(sub(&1, arm.grip), axis, -radians))
    points = [body["sacral"], body["seat"]]

    %{
      "axis" => axis,
      "origin" => center,
      "toward" => arm.grip,
      "signedDegrees" => arm.fold,
      "inverseDegrees" => -arm.fold,
      "seatAndSacral" => points,
      "forward" => Enum.map(points, forward),
      "inverse" => Enum.map(points, &inverse.(forward.(&1))),
      "constituents" =>
        Map.new(["voice", "wind-bag", "cage"], fn id ->
          thing = @things[id]
          source_points = thing["paths"] |> Enum.flat_map(& &1) |> Enum.uniq()
          resolved = Enum.map(source_points, forward)
          anchor = thing["anchor"]

          residual =
            Enum.zip_with(source_points, resolved, &norm(sub(&1, inverse.(&2))))
            |> Enum.max(fn -> 0 end)

          {id,
           %{
             "source" => "composition.json#/things/" <> id,
             "office" => thing["office"],
             "sourceFrame" => thing["frame"],
             "anchor" => anchor,
             "comparedAnchor" => forward.(anchor),
             "inverseAnchor" => inverse.(forward.(anchor)),
             "points" => resolved,
             "maximumInverseResidual" => residual,
             "actualMount" => nil
           }}
        end),
      "mountedVoiceToCage" => nil,
      "mountedWindbagDock" => nil
    }
  end

  @doc "Transport the same elected native panel into its signed working Table plane."
  def table_comparison(cards, proposal) do
    table = proposal["workingTable"]
    panel = Enum.at(SheetAugmentation.panels("A"), FurnishingSurface.read(cards)["square"] || 0)
    [a, b, _, d | _] = panel["native"]
    [p, q, _, s | _] = table["tablePath"]
    panel_basis = basis(a, b, d)
    table_basis = basis(p, q, s)
    origin = table["table"]
    center = panel["center"]
    native = panel["waistband"]

    local = Enum.map(native, &CardThreshold.chart(&1, center, panel_basis))
    placed = Enum.map(local, &CardThreshold.resolve(&1, origin, table_basis))

    inverse =
      Enum.map(placed, fn point ->
        point
        |> CardThreshold.chart(origin, table_basis)
        |> CardThreshold.resolve(center, panel_basis)
      end)

    table
    |> Map.take(~w(door table tablePath tableSource))
    |> Map.put("panelComparison", %{
      "source" => "SheetAugmentation.panels/1 · signed native panel and ordinary working Table",
      "panelIndex" => panel["index"],
      "panelBasis" => panel_basis,
      "tableBasis" => table_basis,
      "local" => local,
      "forward" => placed,
      "inverse" => inverse,
      "maximumInverseResidual" =>
        Enum.zip_with(native, inverse, &norm(sub(&1, &2))) |> Enum.max(),
      "appointedMaterialPlacement" => nil
    })
  end

  defp basis(origin, along, across) do
    u = unit(sub(along, origin))
    n = unit(cross(u, sub(across, origin)))
    [u, cross(n, u), n]
  end

  @doc "Read the paired Bar inscriptions as lexical references in their filed order."
  def inscription_references do
    Enum.map(
      ["THIS ONE MACHINE FOR EVERY ONE", "THIS ONE MACHINE FOUR EVERY ONE"],
      &inscription/1
    )
  end

  def inscription_ancestry, do: inscription("THE PUBLIC SITUATION MACHINE")

  defp inscription(text) do
    letters = text |> String.replace(" ", "") |> String.graphemes()
    count = length(letters)
    middle = div(count, 2)
    center_length = rem(count, 2)
    words = String.split(text)

    word_addresses =
      words
      |> Enum.with_index(1)
      |> Enum.map_reduce(1, fn {word, ordinal}, first ->
        last = first + String.length(word) - 1
        {%{"word" => word, "ordinal" => ordinal, "letters" => [first, last]}, last + 1}
      end)
      |> elem(0)

    counts = Enum.map(words, &String.length/1)

    %{
      "text" => text,
      "wordCounts" => counts,
      "letters" => count,
      "spaces" => Enum.count(String.graphemes(text), &(&1 == " ")),
      "wordAddresses" => word_addresses,
      "centering" => [
        letters |> Enum.take(middle) |> Enum.join(),
        letters |> Enum.slice(middle, center_length) |> Enum.join(),
        letters |> Enum.drop(middle + center_length) |> Enum.join()
      ],
      "geometry" => nil,
      "source" => @appointment
    }
  end
end
