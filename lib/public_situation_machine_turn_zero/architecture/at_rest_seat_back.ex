defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeatBack do
  @moduledoc "Signed Seat-back Regarding through the two finite ROOMING receivers."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    FirstXtLineage,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [norm: 1, sub: 2, dot: 2, cross: 2]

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
