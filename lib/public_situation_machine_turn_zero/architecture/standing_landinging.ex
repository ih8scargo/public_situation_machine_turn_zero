defmodule PublicSituationMachineTurnZero.Architecture.StandingLandinging do
  @moduledoc "The ordinary presentation resolved outward from the standing Landinging."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    SheetAugmentation,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @surface_names [
    "ONE · HERE",
    "TWO · WEDGING",
    "THREE · RE-STEPPING",
    "FOUR · Reciprocal Bearing"
  ]

  def read(cards, approach, proposal, face, frozen_slot \\ nil) do
    native = CivicInstrument.source()["registration"]
    rail = Computatorium.vertical_rail()
    body = EmbodiedRegarding.read(approach.human_pivot, approach.seated_plane, nil, "A")
    [left, right] = Computatorium.reference().seam
    seam_center = scale(add(left, right), 0.5)
    pivot = body["sacral"]
    normal = native["monitor"]["normal"]
    center = add(pivot, scale(normal, dot(sub(seam_center, pivot), normal)))
    axis = unit(sub(right, left))
    radius = norm(sub(right, left)) / 2
    up = Computatorium.axes().up

    circle =
      for index <- 0..64 do
        radians = 2 * :math.pi() * index / 64

        add(
          center,
          add(scale(axis, radius * :math.cos(radians)), scale(up, radius * :math.sin(radians)))
        )
      end

    door = hd(ResponsiveApproach.source()["doors"])
    room = hd(CivicInstrument.source()["wedgings"])
    pocket = proposal["receiving"]["point"]
    section_path = Enum.map(proposal["wedgings"], & &1["center"])
    [here_a, here_b | _] = Computatorium.reference().here
    wedging = [here_a, here_b, pocket, here_a]
    table = proposal["workingTable"]["table"]
    writing = proposal["writing"]["from"]
    registered_cross = CivicInstrument.source()["cross"]["point"]
    cross = get_in(proposal, ["opticalPurchase", "target"]) || registered_cross
    current = TheatreStanding.current_turn(cards)
    receiver = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == proposal["pocket"]))
    [a, b | _] = receiver["footprint"]
    bottom = scale(add(a, b), 0.5)
    road = FurnishingSurface.road_interval(proposal)
    native_optics = ordinary_optics(receiver, proposal, approach)

    optical =
      if(face == "A",
        do: native_optics,
        else: ordinary_optics(receiver, proposal, approach, face)
      )

    reliable = ProjectioningManifold.reliable()
    monitor = reliable["monitor"]
    slate = CardThreshold.source()["slate"]
    monitor_shift = [0, 0, slate[approach.seated_plane] - slate["monitorPlane"]]
    monitor_outline = Enum.map(close(monitor["corners"]), &add(&1, monitor_shift))

    waistband =
      SheetAugmentation.waistband("A").squares
      |> Enum.zip(@surface_names)
      |> Enum.map(fn {panel, name} ->
        index = panel["index"]
        points = if index == 3, do: close(proposal["plane"]["corners"]), else: panel["waistband"]

        point =
          cond do
            index in [0, 1] ->
              hd(points)

            index == 3 && proposal["opticalPurchase"] ->
              scale(add(Enum.at(points, 2), Enum.at(points, 3)), 0.5)

            true ->
              Enum.at(points, 2)
          end

        %{
          index: index,
          name: name,
          points: points,
          address: point,
          source: if(index == 3, do: proposal["pocket"], else: "SheetAugmentation.waistband/1")
        }
      end)

    wedges =
      waistband
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.zip(["RE-CLASPING", "UN-CLASPING", "COMMON ONWARD"])
      |> Enum.map(fn {[from, toward], office} ->
        %{
          office: office,
          edges: Enum.zip_with(Enum.take(from.points, 4), Enum.take(toward.points, 4), &[&1, &2])
        }
      end)

    signing = &CardRelationings.point(&1, face)
    view = projector(center, approach, face)
    frozen = FurnishingSurface.read(cards)["regardings"] || %{}
    selected_frozen = frozen[frozen_slot]
    overlays = if(selected_frozen, do: [selected_frozen], else: proposal["regardingClasp"] || [])

    divisions =
      case approach.inscription_scale do
        "interval" -> 8
        "letter" -> 4
        _ -> 2
      end

    lettering =
      AnchoredProjectioning.lettering_chart(section_path, proposal["control"]["interpolation"])

    letters =
      InscriptionResolution.transport(section_path, road["developed"], divisions, lettering)

    selected_letter = Enum.at(letters, approach.inscription_index)
    inscription = inscription_scope(letters, selected_letter, approach.inscription_scale)
    from_there = from_there(cards["piece"])
    first = hd(section_path)
    movement = sub(List.last(section_path), first)
    axes = Computatorium.axes()

    evidence = %{
      grounding: signing.(rail.pinning),
      seat: signing.(body["seat"]),
      sacral: signing.(body["sacral"]),
      medium_fitment: TraversalingPurchase.medium_fitment(),
      central: signing.(center),
      cross: signing.(cross),
      rest_cross: signing.(registered_cross),
      here: Enum.map(Computatorium.reference().here, signing),
      wedge: Enum.map(wedging, signing),
      approach: Enum.map([center, pocket, door["threshold"]], signing),
      pocket: proposal["pocket"],
      rooming: door["id"],
      bearing: approach.yaw,
      guide: 0,
      aperture: %{
        reference: "ProjectioningManifold.reliable/0 · monitor",
        extent: monitor["extent"],
        from: signing.(reliable["guide"]["origin"]),
        monitor_displacement: sub(signing.(monitor_shift), signing.([0, 0, 0])),
        boundary: Enum.map(monitor_outline, signing),
        regarding_scale: approach.distance
      },
      squared_planes: %{
        here: Enum.map(reliable["here"]["corners"], signing),
        toward: Enum.map(monitor["corners"], signing),
        common_edge: Enum.map(reliable["seam"], signing)
      },
      fashioning: %{
        deposited_at: signing.(bottom),
        access: "TWO TOWARD THREE",
        seam: Enum.map(reliable["seam"], signing),
        road: road
      },
      standing: %{
        from: signing.(first),
        up_by: dot(movement, axes.up),
        out_by: dot(movement, axes.out),
        bearing: optical["bearing"],
        displacement: sub(signing.(add(first, movement)), signing.(first)),
        developed: road["developed"],
        motor_extent: Computatorium.measures().re_step
      },
      optics: optical,
      represented_receiver:
        if(fitment = proposal["receivingFitment"],
          do: %{
            screen: view.(fitment["tube"]["point"]),
            pocket: view.(pocket),
            point: signing.(fitment["tube"]["point"]),
            needle: signing.(fitment["needle"]["point"]),
            bearing: optical["bearing"]
          }
        ),
      inscription: %{
        source:
          "InscriptionResolution.transport/3 · typed JANUSITE addresses ALONG THROUGH the ordinary Road",
        divisions: divisions,
        scope: approach.inscription_scale,
        development: road["developed"],
        presented: lettering["presented"],
        selected:
          Map.update!(selected_letter, "samples", fn samples ->
            Enum.map(samples, fn sample ->
              sample |> Map.update!("point", signing) |> Map.update!("projected", signing)
            end)
          end),
        seven: lettering["seven"]
      },
      relation: %{
        "FROM" => get_in(optical, ["eye", "origin"]),
        "TOWARD" => optical["target"],
        "THROUGHBY" => "finite signed Pocketing · directed junction J06",
        "sourceFrame" =>
          Enum.map(reliable["here"]["basis"], &sub(signing.(&1), signing.([0, 0, 0]))),
        "receivingFrame" => Enum.map(receiver["basis"], &sub(signing.(&1), signing.([0, 0, 0]))),
        "incoming" => get_in(optical, ["eye", "direction"]),
        "companionBearing" => get_in(optical, ["projection", "direction"]),
        "entry" => get_in(optical, ["eye", "receiving"]),
        "companionEntry" => get_in(optical, ["projection", "receiving"]),
        "exit" => nil,
        "reciprocal" => CardRelationings.native_point(optical["target"], face),
        "turn" => proposal["from"],
        "revision" => proposal["draftDigest"],
        "material" => get_in(cards, ["piece", "id"]),
        "disposition" => if(optical["directedReceiving"], do: "prospective", else: "refused")
      },
      from_there: from_there,
      selected_regarding:
        selected_frozen && Map.take(selected_frozen, ~w(office turn revision bearing pocket)),
      source:
        "source-world.json#/fixed/post → /registration/hips → FurnishingSurface.geometry/1 · SEAM"
    }

    %{
      evidence: evidence,
      origin: view.(rail.pinning),
      center: view.(center),
      cross: view.(cross),
      table: view.(table),
      pocket: view.(pocket),
      pocket_ordinal: receiver["ordinal"],
      pocket_count:
        Enum.count(CardThreshold.source()["pockets"], &(&1["room"] == receiver["room"])),
      bottom: view.(bottom),
      eye_ray: Enum.map([get_in(native_optics, ["eye", "origin"]), pocket], view),
      light_ray: Enum.map([get_in(native_optics, ["projection", "origin"]), pocket], view),
      inscription:
        Enum.map(inscription, fn letter ->
          %{
            id: letter["id"],
            text: letter["letter"],
            points: Enum.map(letter["samples"], &view.(&1["projected"]))
          }
        end),
      from_there: from_there && Enum.map(from_there["alongside"], view),
      frozen_outlines:
        Enum.map(overlays, fn reading ->
          %{
            id: reading["from"]["id"],
            office: reading["office"],
            outline: Enum.map(close(reading["plane"]["corners"]), view)
          }
        end),
      monitor: Enum.map(monitor_outline, view),
      rooming: view.(door["threshold"]),
      writing: view.(writing),
      writing_reference: proposal["writing"],
      globe: view.(native["cob"]["point"]),
      circle: Enum.map(circle, view),
      post: Enum.map([rail.pinning, rail.roof], view),
      spine: Enum.map([rail.pinning, body["seat"], body["sacral"], center], view),
      globe_support: Enum.map([center, native["cob"]["point"]], view),
      hips: Enum.map(body["hipSections"], &Enum.map(&1["vertices"], view)),
      waistband:
        Enum.map(waistband, fn panel ->
          Map.merge(panel, %{
            outline: Enum.map(panel.points, view),
            mark: view.(panel.address),
            signed: Enum.map(panel.points, signing)
          })
        end),
      wedges:
        Enum.map(wedges, fn joint ->
          Map.update!(joint, :edges, &Enum.map(&1, fn line -> Enum.map(line, view) end))
        end),
      door: Enum.map(close(door["points"]), view),
      floor: Enum.map(room["floor"], view),
      wedge: Enum.map(wedging, view),
      here: Enum.map(Computatorium.reference().here, view),
      opened_here: Enum.map(FurnishingSurface.geometry(-1).pivot_upper, view),
      leading: Enum.map([cross | section_path] ++ [door["threshold"]], view),
      acquired: if(current, do: Enum.map(close(current["plane"]["corners"]), view)),
      holding: current && get_in(cards, ["piece", "id"]),
      acquired_text: current && get_in(cards, ["piece", "text"])
    }
  end

  defp inscription_scope(letters, _, "closed"), do: letters
  defp inscription_scope(letters, _, "whole"), do: letters

  defp inscription_scope(letters, selected, "word"),
    do: Enum.filter(letters, &(&1["word"] == selected["word"]))

  defp inscription_scope(_, selected, _), do: [selected]

  defp from_there(%{"ordinaryTable" => %{"table" => origin, "tablePath" => path}} = material) do
    join = Computatorium.ninth_join()
    writing = FurnishingSurface.writing_reference()
    translated = add(origin, writing["translation"])
    chart_origin = CardRelationings.point(origin, "B")

    %{
      "office" => "YT TOWARD YT FROM THERE · ALONGSIDE WITH",
      "source" => join.reference,
      "bearing" => join.down_for_regarding,
      "reciprocalBearing" => join.reciprocal,
      "elevation" => join.elevation_degrees,
      "material" => material["id"],
      "turn" => get_in(material, ["furnishing", "turn"]),
      "revision" => FurnishingSurface.digest(material["text"]),
      "origin" => origin,
      "offset" => writing["translation"],
      "reciprocalCenter" => chart_origin,
      "alongside" =>
        Enum.map(path, fn point ->
          add(translated, sub(CardRelationings.point(point, "B"), chart_origin))
        end),
      "authority" => "own Tuple Ship · reciprocal Presentationing",
      "transfer" => nil
    }
  end

  defp from_there(_), do: nil

  defp ordinary_optics(receiver, proposal, approach, face \\ "A") do
    pivot =
      if optics = proposal["opticalPurchase"] do
        # The signed purchase preserves the embodied pivot separately from the screen Bearing.
        optics["pivot"]
      end

    EmbodiedRegarding.receiving(
      receiver,
      proposal["address"],
      pivot || approach.human_pivot,
      face,
      approach.seated_plane
    )
  end

  defp projector(center, approach, face) do
    approach_angle = approach.yaw * :math.pi() / 180
    handedness = if face == "B", do: -1, else: 1
    size = 48 / approach.distance

    fn world ->
      [x, y, z] = RoomRibbon.rotate(sub(world, center), [0, 1, 0], -approach_angle)
      [275 + size * handedness * (x + 0.35 * z), 272 - size * (y - 0.31 * z)]
    end
  end

  defp close(points), do: points ++ [hd(points)]
end
