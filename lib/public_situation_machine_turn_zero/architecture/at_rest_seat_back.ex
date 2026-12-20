defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeatBack do
  @moduledoc "Signed Seat-back Regarding through the two finite ROOMING receivers."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardRelationings,
    CardThreshold,
    TraversalingPurchase,
    Computatorium,
    EmbodiedRegarding,
    FirstXtLineage,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, scale: 2, norm: 1, sub: 2, dot: 2, cross: 2]

  def read(cards, sources) do
    seat = sources["seat-back"]
    [a, b, c, _] = seat.registration.corners
    receipts = AtRestNativeIII.locative_receipts(cards)
    first = receipts.first
    successor = receipts.successor
    perch = NinthPerch.read()
    here = perch.groundward.here["center"]
    door = (first && first.door) || InauguralComingAboard.prepared()
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    receivers =
      Enum.map(InauguralComingAboard.pockets(door), &receiver(&1, seat, here, receipts, approach))

    current_key = (successor && successor["source"]) || (first && first.pocket)
    current = Enum.find(receivers, hd(receivers), &(&1.key == current_key))

    %{
      source: seat.source,
      from_here: here,
      groundward: perch.groundward.origin,
      over_across: seat.origin,
      wedgings: triangles(seat.registration.corners),
      toward_wedgings: triangles(current.corners),
      here_here: current.target,
      pocket: current.key,
      seat_chord: norm(sub(c, a)),
      seat_edge: norm(sub(b, a)),
      monitor_stock: perch.protected.boxes["cb:monitor"],
      table: perch.protected.table.center,
      receivers: receivers,
      reference: nil,
      wall: nil,
      mounted: false
    }
  end

  def elect(cards, sources, holding, id) do
    with %{holding: ^holding, door: door} when is_binary(holding) <-
           AtRestNativeIII.locative_receipts(cards).first,
         %{} <- FirstXtLineage.issuing_origin(cards, holding),
         %{} = pocket <- Enum.find(InauguralComingAboard.pockets(door), &(&1["key"] == id)),
         source = read(cards, sources),
         %{directed: true} = elected <- Enum.find(source.receivers, &(&1.key == id)),
         true <-
           PublicSituationMachineTurnZero.Grounding.SeventeenthReference.bounded_address?(
             elected.address
           ),
         %{} = reference <- reference(cards, pocket, elected, source.from_here) do
      {:ok,
       %{
         source
         | pocket: elected.key,
           reference: reference,
           wall:
             PublicSituationMachineTurnZero.Architecture.AtRestWall.read(
               sources,
               reference,
               ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
             )
             |> PublicSituationMachineTurnZero.Architecture.AtRestWall.bind(
               cards,
               sources,
               holding
             ),
           here_here: elected.target,
           toward_wedgings: triangles(elected.corners)
       }}
    else
      _ -> {:error, "Recover a directed Pocketing in the signed ROOMING for Seat-back Regarding."}
    end
  end

  # Only an explicit Pocketing choice supplies a finite plane. The Monitor
  # image alone has no distance along its ray. Keep the Eye with its Camera.
  defp reference(cards, pocket, elected, here) do
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    charts =
      for side <- ~w(A B), into: %{} do
        optical =
          EmbodiedRegarding.receiving(
            pocket,
            elected.address,
            approach.human_pivot,
            side,
            approach.seated_plane
          )

        origin = optical["target"]
        inverse = CardRelationings.native_point(origin, side)

        {side,
         %{
           cup_reference: cup_reference(approach.seated_plane, side),
           origin: origin,
           inverse: inverse,
           residual: norm(sub(inverse, elected.target)),
           here: CardRelationings.point(here, side),
           eye: optical["eye"],
           camera: optical["invariantCamera"],
           sacral: optical["sacral"],
           bearing: optical["bearing"],
           pivot: optical["pivot"],
           monitor: optical["monitorDatum"],
           directed: optical["directedReceiving"],
           eye_range: norm(sub(origin, optical["eye"]["origin"]))
         }}
      end

    %{across: a, up: u, out: o} = Computatorium.axes()
    volume = dot(a, cross(u, o))
    delta = sub(elected.target, here)

    if abs(volume) > 1.0e-10 and
         Enum.all?(charts, fn {_, c} -> c.directed and c.residual < 1.0e-9 and c.eye_range > 0 end) do
      %{
        charts: charts,
        pocket: elected.key,
        address: elected.address,
        source: if(elected.native_receipt, do: "locative address", else: "prepared center"),
        across: dot(delta, cross(u, o)) / volume,
        up_by: dot(delta, cross(o, a)) / volume,
        out_by: dot(delta, cross(a, u)) / volume,
        monitor_depth: nil,
        mounted: false,
        acquired: false
      }
    end
  end

  # The Human supplies the length of the entire SIX, never a guessed unit.
  # Frame axes stay parallel to the native frame, with the Eye at room zero.
  def measure(%{charts: %{"A" => a}} = ref, %{"unit" => unit, "six" => length, "range" => range})
      when unit in ~w(m ft yd) do
    with {:ok, six} <- positive(length),
         scale = six / 6,
         true <- invertible?(scale),
         {:ok, distance} <-
           if(range == "", do: {:ok, a.eye_range * scale}, else: positive(range)),
         true <- distance <= a.eye_range * scale do
      fraction = distance / (a.eye_range * scale)
      native = add(a.eye["origin"], scale(sub(a.origin, a.eye["origin"]), fraction))

      charts =
        for side <- ~w(A B), into: %{} do
          point = CardRelationings.point(native, side)
          eye = ref.charts[side].eye["origin"]
          local = scale(sub(point, eye), scale)
          inverse = CardRelationings.native_point(add(eye, scale(local, 1 / scale)), side)

          {side,
           %{native: point, room: local, inverse: inverse, residual: norm(sub(inverse, native))}}
        end

      # An inverse of a rounded zero displacement would agree with itself.
      # Independently require the requested range along each signed Eye ray.
      if Enum.all?(charts, fn {side, c} ->
           expected = ref.charts[side].eye["direction"]

           c.residual < 1.0e-9 and
             norm(sub(Enum.map(c.room, &(&1 / distance)), expected)) < 1.0e-9
         end) do
        {:ok,
         %{
           unit: unit,
           six: six,
           half: six / 2,
           eight: scale * 8,
           range: distance,
           plane: range == "",
           charts: charts
         }}
      else
        {:error, "The signed inverse could not be recovered."}
      end
    else
      _ ->
        {:error,
         "Use a positive SIX length and a positive Eye range no farther than the elected plane. Leave range empty for the plane."}
    end
  end

  def measure(_, _), do: {:error, "Choose a unit and elect a finite Pocketing first."}

  defp invertible?(scale) when 1 / scale > 0, do: true
  defp invertible?(_), do: false

  defp positive(value) when is_binary(value) and byte_size(value) <= 32 do
    case Float.parse(value) do
      {v, ""} when v > 0 and v / 6 > 0 and v * 8 > 0 -> {:ok, v}
      _ -> :error
    end
  end

  defp positive(_), do: :error

  defp cup_reference(datum, side) do
    medium = TraversalingPurchase.medium()
    seat = medium["seat"]
    cup = medium["soundCup"]
    slate = CardThreshold.source()["slate"]
    shift = [0, 0, slate[datum] - slate["monitorPlane"]]
    corners = Enum.map(ProjectioningManifold.reliable()["monitor"]["corners"], &add(&1, shift))
    delta = sub(cup, seat)
    %{across: a, up: u, out: o} = Computatorium.axes()
    volume = dot(a, cross(u, o))
    signed = &CardRelationings.point(&1, side)

    %{
      seat: signed.(seat),
      cup: signed.(cup),
      monitor: Enum.map(corners, signed),
      hit:
        ProjectioningManifold.incidence(
          Enum.map(corners, signed),
          signed.(seat),
          sub(signed.(cup), signed.(seat))
        ),
      up_by: dot(delta, cross(o, a)) / volume,
      out_by: dot(delta, cross(a, u)) / volume,
      placement: nil
    }
  end

  defp receiver(pocket, seat, here, receipts, approach) do
    center = pocket["center"]
    key = pocket["key"]
    address = signed_address(receipts, key)
    corners = ProjectioningManifold.square(center, pocket["basis"], 2)["corners"]

    optical =
      EmbodiedRegarding.receiving(
        pocket,
        address || [0, 0],
        approach.human_pivot,
        "A",
        approach.seated_plane
      )

    target = optical["target"]
    direction = sub(target, here)
    forward = ProjectioningManifold.incidence(seat.registration.corners, here, direction)

    reverse =
      ProjectioningManifold.incidence(seat.registration.corners, target, sub(here, target))

    %{
      key: key,
      ordinal: pocket["ordinal"],
      address: address || [0, 0],
      center: center,
      corners: corners,
      corners_b: Enum.map(corners, &CardRelationings.point(&1, "B")),
      footprint: pocket["footprint"],
      target: target,
      target_b: CardRelationings.point(target, "B"),
      target_return: target |> CardRelationings.point("B") |> CardRelationings.native_point("B"),
      signed_seat_depth: dot(sub(target, seat.origin), seat.registration.normal),
      flat_diagonal: norm(sub(center, hd(corners))),
      flat_offset: sub(center, hd(corners)),
      seat_forward: forward,
      seat_return: reverse,
      monitor: optical["monitorObstruction"],
      monitor_through: optical["monitorThrough"],
      directed: optical["directedReceiving"],
      native_receipt: is_list(address)
    }
  end

  defp signed_address(%{successor: %{"source" => key, "address" => address}}, key), do: address
  defp signed_address(%{first: %{pocket: key, address: address}}, key), do: address
  defp signed_address(_, _), do: nil

  defp triangles([a, b, c, d]), do: [[a, b, c], [a, c, d]]
end
