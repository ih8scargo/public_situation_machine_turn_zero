defmodule PublicSituationMachineTurnZero.Architecture.ConstitutionalAlignment do
  @moduledoc "Current computational correspondence of the signed return frame and its native sources."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    ConjointDiorama,
    EmbodiedRegarding,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, unit: 1, dot: 2]

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @extent 6
  @xt_stations [0, 1, 4, 5]

  def read(cards, face) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []
    turn = List.last(turns)
    preceding = Enum.at(turns, -2)
    valve = ClaspedSections.valve()
    framing = ConjointDiorama.framing(cards, face)

    reading =
      read_turn(turn, preceding, face)
      |> Map.put("collar", CollarRegistration.acquired(turns, turn, face))
      |> Map.put("discreteFraming", %{
        "maximum" => framing.maximum,
        "floor" => framing.floor,
        "ceiling" => framing.ceiling,
        "approachingFloor" => (List.last(framing.completed) || %{})[:point],
        "acquired" =>
          if(turn && Enum.any?(framing.completed, &(&1.turn == turn["index"])),
            do: turn["wholeFraming"]
          ),
        "acquiredBoundaries" => framing.completed,
        "heightDifference" =>
          Enum.at(CardRelationings.native_point(framing.ceiling, face), 1) -
            Enum.at(CardRelationings.native_point(framing.maximum.point, face), 1)
      })
      |> Map.put("groundwardValve", %{
        "posture" => ConjointDiorama.valve(cards),
        "native" => valve.references["Valve site"],
        "section" => Enum.map(valve.flap.outline, &CardRelationings.point(&1, face)),
        "upperRouteAvailable" => valve.gallery_open,
        "receiving" => receiving_fittings(turn, face)
      })

    reading = Map.put(reading, "airplane", CollarRegistration.traversaling(reading))
    piece = cards["piece"]

    if turn && get_in(piece, ["furnishing", "turn"]) == turn["index"] do
      Map.put(reading, "material", %{
        "id" => piece["id"],
        "digest" => :crypto.hash(:sha256, piece["text"]) |> Base.encode16(case: :lower),
        "standingExtent" => CollarRegistration.standing_extent(piece, face)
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
      "gearing" => arc && gearing(arc["curvature"]["path"], arc["fromFace"], face),
      "apertureMotion" => aperture_motion(turn, preceding, face),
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
        four = Enum.map(@xt_stations, &Enum.at(squares, &1))

        embodied =
          EmbodiedRegarding.read(state.human_pivot, state.seated_plane, nil, face)

        %{
          "door" => id,
          "field" => CardRelationings.point(target, face),
          "gearing" => gearing(Enum.map(squares, & &1["center"]), "A", face),
          "seatedEyeComparison" => embodied["seatedEyeComparison"],
          "bearing" => door["bearing"],
          "yaw" => state.yaw,
          "fieldImage" => field,
          "centered" => centered.([target]) |> hd(),
          "doorOutline" => centered.(door["points"]),
          "squares" => Enum.map(four, &centered.(&1["corners"] ++ [hd(&1["corners"])])),
          "wedgings" =>
            Enum.zip(@xt_stations, tl(@xt_stations))
            |> Enum.map(fn {from, toward} ->
              squares
              |> Enum.slice(from..toward)
              |> Enum.map(& &1["center"])
              |> centered.()
            end)
        }

      nil ->
        nil
    end
  end

  def door_regarding(_, _), do: nil

  def aperture_standing(state, alignment, face) do
    slate = CardThreshold.source()["slate"]
    datum = state.seated_plane
    native = ProjectioningManifold.reliable()["monitor"]
    change = [0, 0, slate[datum] - slate["monitorPlane"]]
    center = add(native["center"], change)
    seat = TraversalingPurchase.medium()["seat"]
    body = EmbodiedRegarding.read(state.human_pivot, datum, alignment["nativePin"], face)

    %{
      "datum" => datum,
      "uprightDegrees" => 90,
      "normal" => List.last(native["basis"]),
      "seatedDistance" => abs(dot(sub(center, seat), List.last(native["basis"]))),
      "seat" => seat,
      "plane" => ProjectioningManifold.square(center, native["basis"], native["extent"]),
      "apertureBearing" => state.yaw,
      "acquiredAperture" => alignment["hereFour"],
      "embodied" => body,
      "regardingCollar" => CollarRegistration.regarding(alignment["collar"], body)
    }
  end

  defp gearing([point], from, face) do
    %{
      "standing" => "coincident centers",
      "center" => CardRelationings.point(CardRelationings.native_point(point, from), face)
    }
  end

  defp gearing(path, from, face) when length(path) == 6 do
    halves = CardThreshold.source()["seam"]["halfSections"]

    points =
      Enum.map(path, &CardRelationings.point(CardRelationings.native_point(&1, from), face))

    %{
      "standing" => "registered",
      "xt" =>
        for {station, index} <- Enum.with_index(@xt_stations, 1) do
          %{"index" => index, "station" => station, "point" => Enum.at(points, station)}
        end,
      "shifts" =>
        Enum.zip(@xt_stations, tl(@xt_stations))
        |> Enum.map(fn {first, last} ->
          %{"xtStations" => [first, last], "ytStations" => Enum.to_list((first + 1)..last)}
        end),
      "yt" =>
        for {half, index} <- Enum.with_index(halves) do
          %{
            "index" => index + 1,
            "source" => "/seam/halfSections/#{index}/path/#{length(half["path"]) - 1}",
            "sourcePoint" => List.last(half["path"]),
            "sourceExtent" => half["extent"],
            "point" => Enum.at(points, index + 1)
          }
        end
    }
  end

  defp gearing(_, _, _), do: nil

  defp aperture_motion(turn, preceding, face) do
    purchase = turn && get_in(turn, ["succession", "purchase", "charts", "A"])

    if preceding && purchase && get_in(turn, ["succession", "office"]) == "new-aperture" do
      old = ProjectioningManifold.inherited_plane(preceding)
      received = ProjectioningManifold.inherited_plane(turn)
      axis = purchase["axis"]
      radians = purchase["signedDegrees"] * :math.pi() / 180
      move = &RoomRibbon.rotate(&1, axis, radians)
      translated = sub(received["center"], old["center"])

      %{
        "centerDisplacement" => vector(translated, face),
        "centerDistance" => norm(translated),
        "signedDegrees" =>
          get_in(turn, ["succession", "purchase", "charts", face, "signedDegrees"]),
        "cornerDisplacement" =>
          Enum.zip_with(old["corners"], received["corners"], fn from, toward ->
            %{
              "vector" => vector(sub(toward, from), face),
              "rotationResidual" =>
                norm(sub(sub(toward, received["center"]), move.(sub(from, old["center"]))))
            }
          end)
      }
    end
  end

  defp receiving_fittings(turn, face) do
    purchase = turn && get_in(turn, ["succession", "purchase", "charts", "A"])

    if purchase do
      medium = TraversalingPurchase.medium()
      [[collar, collar_end]] = medium["machinePiece"]["fittings"]["collar"]
      rail = medium["tongue"]["cup"]["rail"]
      sail = rail["midpoint"]
      native_direction = unit(sub(collar_end, collar))
      aim = unit(sub(collar, sail))
      radians = purchase["signedDegrees"] * :math.pi() / 180
      rotate = &RoomRibbon.rotate(&1, purchase["axis"], radians)

      %{
        "materialTurn" => turn["index"],
        "purchase" => get_in(turn, ["succession", "purchase", "charts", face]),
        "collar" => %{
          "source" => "/piece/fittings/collar/0",
          "origin" => CardRelationings.point(collar, face),
          "axis" => vector(native_direction, face)
        },
        "sailcloth" => %{
          "source" => rail["id"],
          "origin" => CardRelationings.point(sail, face),
          "railDirection" => vector(rail["direction"], face),
          "towardCollar" => vector(aim, face),
          "rotatedAim" => vector(rotate.(aim), face),
          "aimDifference" => norm(sub(rotate.(aim), aim))
        },
        "matchedAttachment" => nil
      }
    end
  end

  defp vector(direction, face),
    do: sub(CardRelationings.point(direction, face), CardRelationings.point([0, 0, 0], face))

  defp sampled_segments(points) do
    points |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)
  end

  defp sub_canvas([a, b], [x, y]), do: [a - x, b - y]
end
