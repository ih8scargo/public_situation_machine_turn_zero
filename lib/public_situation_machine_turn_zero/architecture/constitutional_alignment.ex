defmodule PublicSituationMachineTurnZero.Architecture.ConstitutionalAlignment do
  @moduledoc "Current computational correspondence of the signed return frame and its native sources."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ConjointDiorama,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, unit: 1, dot: 2]

  @extent 6

  def read(cards, face) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []
    turn = List.last(turns)
    preceding = Enum.at(turns, -2)
    valve = ClaspedSections.valve()

    reading =
      read_turn(turn, preceding, face)
      |> Map.put("groundwardValve", %{
        "posture" => ConjointDiorama.valve(cards),
        "native" => valve.references["Valve site"],
        "upperRouteAvailable" => valve.gallery_open
      })

    piece = cards["piece"]

    if turn && get_in(piece, ["furnishing", "turn"]) == turn["index"] do
      Map.put(reading, "material", %{
        "id" => piece["id"],
        "digest" => :crypto.hash(:sha256, piece["text"]) |> Base.encode16(case: :lower)
      })
    else
      reading
    end
  end

  def terminal(turn), do: get_in(turn, ["plane", "needle", "toward"]) || turn["origin"]

  def read_turn(turn, preceding, face) do
    reliable = ProjectioningManifold.reliable()
    plane = ProjectioningManifold.inherited_plane(turn)
    [xt, yt | _] = plane["basis"]

    native_pin =
      get_in(turn, ["succession", "pin"]) ||
        get_in(turn, ["plane", "needle", "pin"]) ||
        get_in(turn, ["anchored", "return"]) || reliable["here"]["center"]

    chart = &CardRelationings.point(&1, face)
    frame = ProjectioningManifold.square(plane["center"], plane["basis"], @extent)
    arc = turn && turn["anchored"]
    course = (turn && turn["succession"]) || %{}
    medium = TraversalingPurchase.medium()

    %{
      "turn" => (turn && turn["index"]) || 0,
      "face" => face,
      "aperture" => turn && turn["aperture"],
      "tunnel" => course["tunnel"],
      "operation" => course["office"],
      "nativePin" => native_pin,
      "pin" => chart.(native_pin),
      "precedingTerminal" => preceding && chart.(terminal(preceding)),
      "terminal" => turn && chart.(terminal(turn)),
      "returnExtent" => @extent,
      "xtToXt" => Enum.map([native_pin, add(native_pin, scale(unit(xt), @extent))], chart),
      "xtTowardYt" => Enum.map([native_pin, add(native_pin, scale(unit(yt), @extent))], chart),
      "hereFour" => Enum.map(plane["corners"], chart),
      "framingSix" => Enum.map(frame["corners"], chart),
      "zeroeth" => Bearingings.zeroeth(face),
      "sampledChord" => arc && arc["six"],
      "sampledSegments" => arc && sampled_segments(arc["curvature"]["path"]),
      "seven" => arc && arc["seven"],
      "particularOrder" =>
        get_in(turn, ["deformation", if(face == "A", do: "ordered", else: "reciprocalOrdered")]),
      "purchase" => get_in(course, ["purchase", "charts", face]),
      "embodied" => %{
        "seat" => chart.(medium["seat"]),
        "sacral" => chart.(medium["sacral"]),
        "hips" => Map.new(medium["hips"], fn {side, point} -> {side, chart.(point)} end)
      },
      "footing" => turn && chart.(turn["projectedFooting"]),
      "retainedReceivingPurchase" => get_in(turn, ["claspedPurchaseFrom", "charts", face])
    }
  end

  def purchase(prior, plane) do
    [old | _] = prior["plane"]["basis"]
    [received | _] = plane["basis"]
    axis = ProjectioningManifold.bearing_axis()
    reference = get_in(prior, ["surface", "bearing"]) || old
    inherited = sub(reference, scale(axis, dot(reference, axis)))
    toward = sub(received, scale(axis, dot(received, axis)))

    if norm(inherited) > 1.0e-10 && norm(toward) > 1.0e-10 do
      pin = terminal(prior)

      %{
        "preceding" => prior["index"],
        "charts" =>
          Map.new(["A", "B"], fn face ->
            from = vector(unit(inherited), face)
            to = vector(unit(toward), face)
            normal = vector(axis, face)

            {face,
             %{
               "from" => CardRelationings.point(pin, face),
               "inherited" => from,
               "toward" => to,
               "axis" => normal,
               "signedDegrees" => Bearingings.signed_angle(from, to, normal)
             }}
          end)
      }
    end
  end

  def door_regarding(%{selected: id, locality: nil} = state, face) when is_binary(id) do
    case Enum.find(ResponsiveApproach.doors(state), &(&1["id"] == id)) do
      %{"threshold" => target} = door ->
        here = ProjectioningManifold.reliable()["here"]
        field = ResponsiveApproach.project([target], state) |> hd()
        offset = sub_canvas([300, 303], field)

        centered = fn points ->
          points
          |> ResponsiveApproach.project(state)
          |> Enum.map(fn [x, y] -> [x + hd(offset), y + List.last(offset)] end)
        end

        received = ProjectioningManifold.square(target, here["basis"], here["extent"])
        sections = ProjectioningManifold.wedging(here, target) |> Enum.drop(-1)
        squares = sections ++ [received]
        four = [hd(sections), Enum.at(sections, 1), List.last(sections), received]

        %{
          "door" => id,
          "field" => CardRelationings.point(target, face),
          "bearing" => door["bearing"],
          "yaw" => state.yaw,
          "fieldImage" => field,
          "centered" => centered.([target]) |> hd(),
          "doorOutline" => centered.(door["points"]),
          "squares" => Enum.map(four, &centered.(&1["corners"] ++ [hd(&1["corners"])])),
          "wedgings" =>
            Enum.map(Enum.zip(sections, Enum.drop(squares, 1)), fn {from, toward} ->
              centered.([from["center"], toward["center"]])
            end)
        }

      nil ->
        nil
    end
  end

  def door_regarding(_, _), do: nil

  def aperture_standing(state) do
    slate = CardThreshold.source()["slate"]
    datum = state.seated_plane
    native = ProjectioningManifold.reliable()["monitor"]
    change = [0, 0, slate[datum] - slate["monitorPlane"]]
    center = add(native["center"], change)
    seat = TraversalingPurchase.medium()["seat"]

    %{
      "datum" => datum,
      "uprightDegrees" => 90,
      "normal" => List.last(native["basis"]),
      "seatedDistance" => abs(dot(sub(center, seat), List.last(native["basis"]))),
      "seat" => seat,
      "plane" => ProjectioningManifold.square(center, native["basis"], native["extent"]),
      "apertureBearing" => state.yaw
    }
  end

  defp vector(direction, face),
    do: sub(CardRelationings.point(direction, face), CardRelationings.point([0, 0, 0], face))

  defp sampled_segments(points) do
    points |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)
  end

  defp sub_canvas([a, b], [x, y]), do: [a - x, b - y]
end
