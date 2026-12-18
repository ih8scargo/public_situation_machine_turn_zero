defmodule PublicSituationMachineTurnZero.Architecture.AtRestSuccessor do
  @moduledoc "Separate Ceiling and successor Flooring conditions for a prepared recursive ROOMING."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFootings,
    AtRestNativeIII,
    CardRelationings,
    CardThreshold,
    ClosingFraming,
    ConjointDiorama,
    InauguralComingAboard,
    OrdinaryFraming,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomFromHere

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, scale: 2, sub: 2, unit: 1]

  def read(cards, holding) do
    course = TraversalingPurchase.course(cards) || %{}
    turns = course["turns"] || []
    current = if course["ship"] == holding, do: cards, else: []
    frame = ConjointDiorama.framing(current, "A")
    [_floor, ceiling, opening, next_ceiling] = offices = ClosingFraming.current(frame)
    completed = List.last(frame.completed)
    staircase = RoomFromHere.staircase()
    receipts = AtRestNativeIII.locative_receipts(cards)
    preceding = TheatreStanding.current_turn(cards)

    pockets =
      for pocket <- InauguralComingAboard.pockets(InauguralComingAboard.prepared()) do
        key = pocket["key"]

        %{
          key: key,
          center: pocket["center"],
          ordinal: pocket["ordinal"],
          native_receipt:
            key in [
              receipts.first && receipts.first.pocket,
              receipts.successor && receipts.successor["source"]
            ],
          material:
            Enum.filter(turns, &(&1["pocket"] == key))
            |> Enum.map(&Map.take(&1, ~w(index revision material)))
        }
      end

    %{
      frame:
        Map.take(frame, [:floor, :ceiling, :approaching_floor, :approaching_ceiling, :completed]),
      offices: offices,
      recorded_landing:
        if(completed, do: %{turn: completed.turn, point: completed.point, physical_receipt: nil}),
      next_footings: next_footings(cards, frame, completed, turns),
      local_out: Enum.at(staircase.references, 2),
      local_up: %{extent: 1, mounted: nil},
      ceiling: %{
        a: ceiling.a.center,
        b: ceiling.b.center,
        normal: [0, 1, 0],
        facing: %{a: ceiling.a.normal, b: ceiling.b.normal},
        qualification: closure(cards, holding)
      },
      opening: %{
        a: opening.a.center,
        b: opening.b.center,
        normal: [0, -1, 0],
        facing: %{a: opening.a.normal, b: opening.b.normal},
        next_approaching_ceiling: next_ceiling.a.center,
        eligible_native: course["ship"] == holding && OrdinaryFraming.available?(cards),
        mounted_entry: nil
      },
      inherited_room: InauguralComingAboard.prepared(),
      receipt_present: is_map(receipts.first),
      pockets: pockets,
      prior_turn: preceding && preceding["index"],
      prior_boundary_b: CardRelationings.point(frame.ceiling, "B"),
      computational_framing:
        Map.take(
          if(preceding && Enum.any?(frame.completed, &(&1.turn == preceding["index"])),
            do: preceding["wholeFraming"],
            else: %{}
          ),
          ~w(standing actualAcquired receipt)
        ),
      acquired: false
    }
  end

  def inlet(%{floor: floor, ceiling: ceiling}, footings, pocket) do
    up = unit(sub(ceiling, floor))
    [pocket_xt | _] = pocket["basis"]
    xt = unit(sub(pocket_xt, scale(up, dot(pocket_xt, up))))
    basis = [up, xt, cross(up, xt)]

    carriers =
      for foot <- footings do
        vertices =
          Enum.map(foot.trial.entry_sections, fn section ->
            Enum.map(section.corners, &sub(&1, foot.trial.entrance))
          end)

        %{
          address: foot.id,
          source: foot.trial.id <> ":segment-0",
          interval: Enum.map(foot.trial.entry_sections, & &1.address),
          vertices: vertices,
          section:
            Enum.map(vertices, fn face ->
              Enum.map(face, &CardThreshold.resolve(&1, ceiling, basis))
            end)
        }
      end

    {basis, carriers}
  end

  defp next_footings(_cards, _frame, nil, _turns), do: []

  defp next_footings(cards, frame, landing, turns) do
    turn = Enum.find(turns, &(&1["index"] == landing.turn))
    %{"door" => door, "entryAperture" => aperture} = turn["wholeFraming"]
    pocket = Enum.find(InauguralComingAboard.pockets(door), &(&1["key"] == aperture))

    with %{} <- pocket do
      {_basis, carriers} = inlet(frame, AtRestFootings.read(cards).footings, pocket)

      for carrier <- carriers do
        %{
          address: carrier.address,
          source: carrier.source,
          pocket: pocket["key"],
          a: carrier.section,
          b:
            Enum.map(carrier.section, fn face ->
              Enum.map(face, &CardRelationings.point(&1, "B"))
            end),
          receipt: nil
        }
      end
    else
      _ -> []
    end
  end

  defp closure(cards, holding) do
    case OrdinaryFraming.inspect(cards, holding) do
      {:ok, _, _, record} -> %{qualified: true, source: record["source"]}
      {:error, reason} -> %{qualified: false, refusal: reason}
    end
  end
end
