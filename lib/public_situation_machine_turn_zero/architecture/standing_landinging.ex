defmodule PublicSituationMachineTurnZero.Architecture.StandingLandinging do
  @moduledoc "The ordinary presentation resolved outward from the standing Landinging."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ResponsiveApproach,
    SheetAugmentation,
    TheatreStanding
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

  def read(cards, approach, proposal, face) do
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
    cross = CivicInstrument.source()["cross"]["point"]
    current = TheatreStanding.current_turn(cards)

    waistband =
      SheetAugmentation.waistband("A").squares
      |> Enum.zip(@surface_names)
      |> Enum.map(fn {panel, name} ->
        index = panel["index"]
        points = if index == 3, do: close(proposal["plane"]["corners"]), else: panel["waistband"]

        {point, _} =
          if index in [0, 1], do: {hd(points), :from}, else: {Enum.at(points, 2), :toward}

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

    evidence = %{
      grounding: signing.(rail.pinning),
      seat: signing.(body["seat"]),
      sacral: signing.(body["sacral"]),
      central: signing.(center),
      cross: signing.(cross),
      here: Enum.map(Computatorium.reference().here, signing),
      wedge: Enum.map(wedging, signing),
      approach: Enum.map([center, pocket, door["threshold"]], signing),
      pocket: proposal["pocket"],
      rooming: door["id"],
      bearing: approach.yaw,
      guide: 0,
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
