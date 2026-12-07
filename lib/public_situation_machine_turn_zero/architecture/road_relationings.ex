defmodule PublicSituationMachineTurnZero.Architecture.RoadRelationings do
  @moduledoc "The registered Prepositionings and computational CON-Jointing-Menting of the ordinary Road."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.OneCubicalDoorway

  @atlas Path.expand("../../../docs/architecture/inspectioning/machine-atlas/second", __DIR__)
  @prepositions Path.join(@atlas, "prepositionings.md")
  @points Path.join(@atlas, "junctions.md")
  @canonical Path.expand(
               "../../../docs/architecture/constitutional-operationings/prepositioning-register.md",
               __DIR__
             )
  @external_resource @prepositions
  @external_resource @points
  @external_resource @canonical
  @preposition_rows @prepositions
                    |> File.read!()
                    |> String.split("\n")
                    |> Enum.filter(&String.match?(&1, ~r/^\| P\d\d \|/))
  @point_rows @points
              |> File.read!()
              |> String.split("\n")
              |> Enum.filter(&String.match?(&1, ~r/^\| J\d\d /))
  @canonical_rows @canonical
                  |> File.read!()
                  |> String.split("\n")
                  |> Enum.filter(&String.starts_with?(&1, "| **"))
  @office "POINT STANDING TOWARD CON-Jointing-Menting"

  def prepositionings do
    Map.new(@preposition_rows, fn row ->
      [id, office, segment, frames, disposition, reciprocal] = cells(row)

      {id,
       %{
         "office" => office,
         "segmentationings" => segment,
         "frames" => frames,
         "qualification" => disposition,
         "reciprocal" => reciprocal
       }}
    end)
  end

  def read(cards, proposal, road, face) do
    native = ProjectioningManifold.reliable()
    basis = native["here"]["basis"]
    medium = TraversalingPurchase.medium()
    rail = Computatorium.vertical_rail()
    perch = Computatorium.ninth_join()
    [floor, floor_edge | _] = hd(CivicInstrument.source()["wedgings"])["floor"]
    table = proposal["workingTable"]
    up = Computatorium.axes().up
    floor_u = unit(sub(floor_edge, floor))

    floor_frame = %{
      "point" => floor,
      "basis" => [floor_u, cross(up, floor_u), up],
      "address" => "civic-registration.json#/wedgings/0/floor/0"
    }

    doorway = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == table["door"]))
    [door_a, door_b, door_c | _] = doorway["points"]
    door_u = unit(sub(door_b, door_a))
    door_v = unit(sub(door_c, door_b))

    door_frame = %{
      "point" => doorway["threshold"],
      "basis" => [door_u, door_v, cross(door_u, door_v)],
      "address" => "responsive-registration.json#/doors/0/threshold"
    }

    receipt = get_in(TheatreStanding.current_turn(cards), ["reciprocalSuccession"])

    fitment =
      proposal["receivingFitment"] ||
        if(get_in(receipt, ["road", "registration"]) == road["registration"],
          do: receipt["receivingFitment"]
        )

    start = road["fromFrame"]
    stop = road["receivingFrame"]
    head = hd(road["addresses"])
    tail = List.last(road["addresses"])
    start = %{"point" => start["center"], "basis" => start["basis"], "address" => head}

    stop = %{
      "point" => stop["center"],
      "basis" => stop["basis"],
      "address" => road["receivingAddress"]
    }

    frame = &%{"point" => &1, "basis" => basis, "address" => &2}
    road_measure = Map.take(road, ~w(developed chord interval))
    measures = Computatorium.measures()

    grid = [
      {"J01", frame.(rail.pinning, "Groundward PINNING"), frame.(medium["seat"], "Seat ONE"),
       ~w(P01 P02 P09), %{"seatUp" => measures.cob_up}, "Existing Seat and interior Regarding",
       !!cards["ordinary_aboard"]},
      {"J02", frame.(medium["seat"], "Seat ONE"), start, ~w(P02 P11 P12 P18),
       %{"step" => measures.re_step}, "Embodied Landinging and addressable chain",
       !!cards["ordinary_aboard"]},
      {"J03", start, stop, ~w(P03 P10 P11 P12 P22), road_measure,
       "SEVEN resolution from SIX toward EIGHT", true},
      {"J04", frame.(perch.perch, "NINTH Perch"), frame.(perch.opening, "EIGHT opening"),
       ~w(P04 P05 P15 P20), %{"elevation" => perch.elevation_degrees},
       "Reciprocal Bearing and established material custody", true},
      {"J05", floor_frame, start, ~w(P02 P06 P11 P16 P17),
       %{
         "cubical" => measures.cubical,
         "carrierAllocation" => 2 * OneCubicalDoorway.unit_half_extent()
       }, "Gallery Door, below-Seat Projectioning and addressed CUBICAL cage", true},
      {"J06", start, stop, ~w(P03 P04 P09 P11 P12 P14 P20 P21 P26), road_measure,
       "JANUSITE Road and finite Pocketing receiver", receiving?(fitment, road)},
      {"J07", frame.(hd(native["seam"]), "SEAM FROM"),
       frame.(List.last(native["seam"]), "SEAM TOWARD"), ~w(P03 P07 P08 P09 P24 P25),
       %{"extent" => measures.contiguous_square}, "Reversible shared-edge frame", true},
      {"J08", start, stop, ~w(P01 P12 P13 P18 P19 P23), road_measure,
       "Retained source ordinates and acquired File File", is_map(cards["piece"])}
    ]

    forms = prepositionings()

    sources =
      Map.new(@point_rows, fn row ->
        [id, coordinates, qualification] = cells(row)

        {String.slice(id, 0, 3),
         %{
           "historicalInscription" => id,
           "registration" => coordinates,
           "qualification" => qualification
         }}
      end)

    points =
      for {id, from, toward, words, measure, mediation, available} <- grid do
        %{
          "id" => id,
          "office" => @office,
          "from" => from,
          "toward" => toward,
          "source" => Map.fetch!(sources, id),
          "prepositionings" => Enum.map(words, &%{"id" => &1, "office" => forms[&1]["office"]}),
          "measure" => measure,
          "mediation" => mediation,
          "road" => road["identity"],
          "roadRegistration" => road["registration"],
          "fromMaterial" => get_in(cards, ["piece", "id"]),
          "turn" => proposal["from"],
          "chart" => correspondence(from, toward, face, available)
        }
      end

    below_seat = ClaspedSections.valve().route.origin
    j05 = line(points, "J05", [floor, door_frame["point"], below_seat, start["point"]])
    j06 = line(points, "J06", road["path"])

    %{
      "prepositionings" => forms,
      "constitutionalRegister" => Enum.map(@canonical_rows, &cells/1),
      "points" => points,
      "weave" => [j05, j06],
      "continuity" => %{
        "sharedFrame" => j05["toward"],
        "sameFrame" => j05["toward"] == j06["from"],
        "orderedAddresses" => [head, tail],
        "belowSeat" => frame.(below_seat, "ClaspedSections.valve/0 · route.origin"),
        "belowSeatSignedHeight" => Enum.at(below_seat, 1) - Enum.at(medium["seat"], 1),
        "door" => door_frame,
        "receiver" => stop,
        "sourceBearings" => InscriptionResolution.model()["relations"]
      },
      "through" => "signed computational Projectioning",
      "occupied" => "retained finite qualifications"
    }
  end

  def correspondence(from, toward, face, available) do
    if frame?(from["basis"]) && frame?(toward["basis"]) do
      direction = sub(toward["point"], from["point"])
      local = CardThreshold.chart(toward["point"], from["point"], from["basis"])
      reciprocal = CardRelationings.point(toward["point"], face)

      %{
        "disposition" =>
          if(available,
            do: "qualified computational CON-Jointing-Menting",
            else: "standing TOWARD"
          ),
        "signedDisplacement" => direction,
        "local" => local,
        "inboundBasis" => toward["basis"],
        "reciprocal" => reciprocal,
        "recovered" => CardRelationings.native_point(reciprocal, face),
        "chartResidual" =>
          norm(sub(CardThreshold.resolve(local, from["point"], from["basis"]), toward["point"]))
      }
    else
      %{"disposition" => "refused · incompatible frame"}
    end
  end

  defp frame?([u, v, w]),
    do:
      norm(sub(cross(u, v), w)) < 1.0e-9 && Enum.all?([u, v, w], &(abs(norm(&1) - 1) < 1.0e-9)) &&
        abs(dot(u, v)) < 1.0e-9

  defp frame?(_), do: false

  defp receiving?(
         %{"directedReceiving" => true, "receivingResidual" => residual, "needle" => needle},
         road
       ),
       do: residual < 1.0e-9 && needle["address"] == road["receivingAddress"]

  defp receiving?(_, _), do: false

  defp line(points, id, path) do
    relation = Enum.find(points, &(&1["id"] == id))

    %{
      "id" => id,
      "from" => relation["from"],
      "toward" => relation["toward"],
      "path" => path,
      "chart" => relation["chart"]
    }
  end

  defp cells(row), do: row |> String.trim("|") |> String.split("|") |> Enum.map(&String.trim/1)
end
