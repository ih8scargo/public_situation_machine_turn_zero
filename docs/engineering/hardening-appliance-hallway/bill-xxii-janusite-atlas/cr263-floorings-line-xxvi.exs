defmodule CR263XXVISource do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    HelicalNext,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, Surfacing}

  @needle "THIS ONE QUILLING STITCHING NEEDLE"

  def run do
    reference = HelicalNext.reference()
    gallery = gallery(reference)
    source = %{line: :offered_gallery_line, revision: 3, length: 12, common_revision: 3}

    own_a = owner(:A, "A", reference.seat)
    own_b = owner(:B, "B", [3, 1, -3])
    true = own_a.binding != own_b.binding
    {%{placement: placement_a}, draft_a} = placed = regard_and_place(own_a, source, :B)
    {%{placement: placement_b}, draft_b} = regard_and_place(own_b, source, :A)
    true = placement_a.author != placement_b.author
    true = placement_a.binding != placement_b.binding
    true = draft_a["id"] != draft_b["id"]
    true = elem(placed, 0).binding == own_a.binding

    {%{binding: binding_a}, _} = regard_and_place(%{own_a | chart: "B"}, source, :B)
    {%{binding: binding_b}, _} = regard_and_place(%{own_b | chart: "A"}, source, :A)
    true = binding_a == own_a.binding and binding_b == own_b.binding

    IO.puts(Jason.encode!(%{gallery: gallery, owners: ["A", "B"], common_revision: 3}))
  end

  defp gallery(reference) do
    initial = ResponsiveApproach.initial()
    rotated = ResponsiveApproach.command(initial, "roundabout", %{"delta" => 24})
    base = ResponsiveApproach.fixed_gallery_plan(initial, reference.seat)
    turned = ResponsiveApproach.fixed_gallery_plan(rotated, reference.seat)
    true = length(base.doors) == 8
    true = Enum.map(base.doors, & &1.threshold) == Enum.map(turned.doors, & &1.threshold)

    true =
      Enum.map(base.doors, & &1.surveyed_bearing) == Enum.map(turned.doors, & &1.surveyed_bearing)

    true = Enum.all?(turned.doors, &(&1.inverse_residual < 1.0e-9))

    true =
      Enum.any?(Enum.zip(base.doors, turned.doors), fn {a, b} -> a.presented != b.presented end)

    [first | _] = base.doors
    inside = ResponsiveApproach.command(rotated, "arrive", %{"id" => first.id})
    room = ResponsiveApproach.rooming(first.id)
    [_, _, jamb_a, jamb_b, _, _] = room["floor"]
    [first_jamb, second_jamb | _] = room["points"]
    true = Enum.sort([jamb_a, jamb_b]) == Enum.sort([first_jamb, second_jamb])
    returned = ResponsiveApproach.command(inside, "return", %{})

    true =
      Map.take(returned, [:yaw, :distance, :locality, :seated_plane]) ==
        Map.take(rotated, [:yaw, :distance, :locality, :seated_plane])

    station_a = HelicalNext.regarding(reference, "A")
    station_b = HelicalNext.regarding(reference, "B")
    true = length(station_a.stations) == 17
    true = length(station_b.stations) == 17
    nil = HelicalNext.regarding_station(reference, "A", 17)
    nil = station_a.mounted_wheel
    nil = station_b.gauge_station_binding
    true = chart_inverse?(reference.seat, station_b.fixed_seat.regarded)

    for {a, b} <- Enum.zip(station_a.stations, station_b.stations) do
      true = a.index == b.index and chart_inverse?(a.point.a, b.point.regarded)
    end

    %{
      fixed_seat: %{"A" => station_a.fixed_seat.regarded, "B" => station_b.fixed_seat.regarded},
      pitch: %{"A" => station_a.next_pitch, "B" => station_b.next_pitch},
      door_bearings: Enum.map(base.doors, & &1.surveyed_bearing),
      selected_room: first.id,
      threshold: room["threshold"],
      floor: room["floor"],
      maximum_plan_inverse_residual: Enum.max(Enum.map(turned.doors, & &1.inverse_residual))
    }
  end

  defp chart_inverse?(a, b) do
    MaterialRibbon.distance(a, CardRelationings.native_point(b, "B")) < 1.0e-9
  end

  defp owner(id, chart, seat) do
    %{
      binding: %{owner: id, receipt: {id, :existing_synthetic_receipt}, term: {id, :term}},
      chart: chart,
      seat: seat,
      turn: 0,
      view: %{flooring: "flooring:0", inward: []},
      conditioning: :ordinary,
      placement: nil,
      audience: :own_here,
      common_proposal: nil
    }
  end

  defp regard_and_place(owner, source, entitled) do
    # Prepared sparse selection. No installed Flooring transform is claimed.
    floors = %{"flooring:0" => :furnished, "flooring:2" => :prepared_comparison}
    {:error, :unavailable} = select(owner, floors, "flooring:1")
    {:ok, up} = select(owner, floors, "flooring:2")
    true = up.view.inward == owner.view.inward
    inward = put_in(up.view.inward, [:rooming, :pocketing, source.line, {2, 6}])
    true = inward.view.flooring == up.view.flooring
    true = inward.binding == owner.binding and inward.seat == owner.seat and inward.turn == 0
    ^owner = %{inward | view: owner.view}

    fresh = Surfacing.new()

    {:ok, quilled} =
      Surfacing.operate(fresh, 0, {:quill, "Let the COB stand quietly until asked."})

    {:error, :stale} = Surfacing.operate(quilled, 0, {:route, "staging"})
    {:ok, draft} = Surfacing.operate(quilled, 1, {:route, "staging"})
    true = Surfacing.valid?(draft)
    [%{"id" => record, "operation_performed" => false}] = draft["records"]

    request = %{
      binding: owner.binding,
      chart: owner.chart,
      line: source.line,
      revision: source.revision,
      span: {2, 6},
      tool: @needle,
      record: record
    }

    {:error, :source} = place(inward, source, %{request | revision: 2})
    {:error, :source} = place(inward, source, %{request | chart: "C"})
    {:error, :source} = place(inward, source, %{request | tool: "PUFFING"})
    {:error, :source} = place(inward, source, %{request | line: :other_line})
    {:error, :source} = place(up, source, request)
    {:error, :source} = place(inward, source, %{request | span: {2, 13}})

    {:error, :source} =
      place(inward, source, %{request | binding: Map.put(owner.binding, :owner, entitled)})

    {:ok, changed} = place(inward, source, request)
    {:error, :duplicate} = place(changed, source, request)
    :wait = changed.conditioning
    :own_here = changed.audience
    0 = changed.turn
    :withheld = visible(changed, entitled)
    :withheld = visible(changed, :public)
    {:error, :audience} = elect_visibility(changed, entitled, :public)
    {:error, :audience} = elect_visibility(changed, entitled, :unentitled)
    {:ok, elected} = elect_visibility(changed, entitled, entitled)
    %{span: {2, 6}, revision: 3} = visible(elected, entitled)
    :withheld = visible(elected, :unentitled)
    {:ok, private_again} = elect_visibility(elected, entitled, :own_here)
    :withheld = visible(private_again, entitled)
    true = elected.conditioning == changed.conditioning
    nil = changed.common_proposal
    {:error, :stale_target} = propose(changed, %{source | revision: 4})
    {:ok, proposed} = propose(changed, source)

    %{kind: :proposed_common_revision, placement: ^record, target_revision: 3} =
      proposed.common_proposal

    true = %{proposed | common_proposal: nil} == changed
    3 = source.common_revision
    {changed, draft}
  end

  defp select(owner, floors, id) do
    if Map.has_key?(floors, id),
      do: {:ok, put_in(owner.view.flooring, id)},
      else: {:error, :unavailable}
  end

  defp place(%{placement: %{record: record}}, _, %{record: record}), do: {:error, :duplicate}

  defp place(
         owner,
         source,
         %{
           binding: binding,
           chart: chart,
           line: line,
           revision: revision,
           span: {first, last},
           tool: @needle
         } = request
       )
       when binding == owner.binding and chart == owner.chart and line == source.line and
              revision == source.revision and first >= 0 and first < last and
              last <= source.length do
    if owner.view.inward == [:rooming, :pocketing, line, {first, last}] do
      placement = Map.put(request, :author, owner.binding.owner)
      {:ok, %{owner | placement: placement, conditioning: :wait}}
    else
      {:error, :source}
    end
  end

  defp place(_, _, _), do: {:error, :source}

  defp elect_visibility(owner, _, :own_here), do: {:ok, %{owner | audience: :own_here}}

  defp elect_visibility(owner, entitled, entitled),
    do: {:ok, %{owner | audience: {:offered, entitled}}}

  defp elect_visibility(_, _, _), do: {:error, :audience}

  defp propose(%{placement: %{record: record, revision: revision}} = owner, %{revision: revision}),
    do:
      {:ok,
       %{
         owner
         | common_proposal: %{
             kind: :proposed_common_revision,
             placement: record,
             target_revision: revision
           }
       }}

  defp propose(_, _), do: {:error, :stale_target}

  defp visible(%{audience: {:offered, recipient}, placement: placement}, recipient),
    do: Map.take(placement, [:line, :revision, :span])

  defp visible(_, _), do: :withheld
end

CR263XXVISource.run()
