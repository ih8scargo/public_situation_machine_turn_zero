defmodule PublicSituationMachineTurnZero.Architecture.StationingRegister do
  @moduledoc "The ordinary signed ring and the separately appointed documentary Stationings."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestPipeFaces,
    AtRestRibbonRegistration,
    CageCensus,
    CardRelationings,
    Computatorium,
    EncompassingCards,
    NinthPerch
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @documentary "correspondencing:engineering/station"
  @ring "cb:yt-pipe/station"
  @radius 1.30
  @intervals 32
  @step 360 / @intervals

  @offices [
    {24, "Constitutioning Human", "Original HERE and Particularizing"},
    {25, "Bill Green XXVI", "A-first Letter Caging and Upstanding"},
    {26, "Projectioning-er MOBS", "Lanterning and Projectioning"},
    {27, "EARLINE FROM HERE", "Head A · Human Furnishing"},
    {28, "Gobbs FROM HERE", "Conjoint Constructioning"},
    {29, "EARLINE FROM HERE, FROM HERE", "Tail B · reciprocal Human Furnishing"},
    {30, "Independent Inspectioning-er MOBS", "Purchasing Surfacing and verification"},
    {31, "Bill Green XXV", "B-first reciprocal Closure"},
    {32, "Return FOR Constitutioning Human", "8 × 4 documentary Return and EYE BAR"}
  ]

  @spans [{0, 12}, {12, 24}, {0, 16}, {0, 20}, {0, 24}, {20, 24}, {20, 32}, {24, 32}, {0, 32}]

  def read do
    ring = AtRestPipeFaces.ring_points()
    n = length(ring)
    edges = ring |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)
    tail = AtRestPipeFaces.tail_comparison()
    rail = Computatorium.vertical_rail().stations
    perch = NinthPerch.read()
    docs = Enum.map(@offices, &office/1)
    cage_addresses = CageCensus.address_ids()

    %{
      documentary: docs,
      namespace: @ring,
      revision: AtRestPipeFaces.revision(),
      intervals: n - 1,
      endpoints: n,
      radius: @radius,
      signed_axis: %{"A" => [0, 1, 0], "B" => [0, 0, -1]},
      charts: Map.new(~w(A B), &{&1, signed_ring(ring, &1)}),
      spans: Enum.map(@spans, &span(&1, edges)),
      closure_gap: norm(sub(List.last(ring), hd(ring))),
      independent_clearance: %{
        degrees: "6.872724425046429",
        scope: "Sufficient continuous bound for the fixed EIGHT slice only",
        source: "Projectioning-er CR-292 fixed SIX Return · ledger.md"
      },
      reciprocals: [
        %{
          id: "scissors",
          center: 26,
          expression: "52 − i",
          from: 20,
          toward: 32,
          effect: :scalar
        },
        %{id: "quarter", center: 28, expression: "56 − j", from: 24, toward: 32, effect: :address}
      ],
      tail: %{
        source: "cb:tail-return · CoBuilding historical_v7_points",
        approach: Enum.take(tail, 2),
        exit: Enum.drop(tail, n + 2),
        mounted: nil
      },
      relations: %{
        computatorium: %{
          box: Computatorium.native_world()["eight"],
          source: "source-world.json#/eight · native enclosure",
          rail: Enum.map(rail, &Map.take(&1, [:id, :index, :point, :source]))
        },
        cage: %{
          elected_grid: [8, 8, 8],
          cells: length(cage_addresses),
          endpoints: [hd(cage_addresses), List.last(cage_addresses)],
          source: "CageCensus.address_ids/0 · CR-282 · native EIGHT",
          address_to_ring: :unknown
        },
        cards: EncompassingCards.index(),
        inscription_offices: AtRestRibbonRegistration.offices(),
        ninth: %{
          flat: perch.readable.id,
          flat_source: perch.ancestry.flat,
          cylinder: "ProjectioningLaw.steering_column/1",
          facets: :unknown,
          mounting: :held
        },
        fifth: %{source: "AtRestPurchasingSurfacing.read/5", available: "0.01", attachment: :held},
        door: %{source: "AtRestFiveAttachment.course/3", same_occurrence_transform: :held},
        rolling: %{
          source: "recipient Arc · same owner, occurrence and direction",
          permission: :held
        }
      },
      effect: :none
    }
  end

  defp signed_ring(ring, chart) do
    Enum.with_index(ring, fn native, index ->
      ideal = if index in [0, 32], do: [3, 3.6, -1.7], else: ideal(index)
      point = CardRelationings.point(native, chart)
      returned = CardRelationings.native_point(point, chart)

      %{
        id: "#{@ring}/#{index}",
        index: index,
        point: point,
        native: native,
        ideal: CardRelationings.point(ideal, chart),
        degrees: index * @step,
        phase: phase(index),
        native_residual: norm(sub(native, ideal)),
        inverse_residual: norm(sub(returned, native)),
        scissors: reverse(index, 20, 32),
        quarter: reverse(index, 24, 32)
      }
    end)
  end

  defp office({index, role, relation}) do
    %{
      id: "#{@documentary}/#{index}",
      index: index,
      role: role,
      relation: relation,
      reciprocal: if(index in 25..31, do: "#{@documentary}/#{56 - index}"),
      occurrence: :documentary
    }
  end

  defp ideal(index) do
    angle = index * :math.pi() / 16
    [3 + @radius * :math.sin(angle), 3.6, -3 + @radius * :math.cos(angle)]
  end

  defp phase(0), do: :origin
  defp phase(32), do: :return_endpoint
  defp phase(index), do: "region/#{div(index, 4) + 1}"

  defp reverse(index, first, last) when index >= first and index <= last, do: first + last - index
  defp reverse(_, _, _), do: nil

  defp span({from, toward}, edges) do
    intervals = toward - from
    ideal_chord = 2 * @radius * intervals * :math.sin(:math.pi() / 32)
    native = edges |> Enum.slice(from, intervals) |> Enum.sum()

    %{
      from: from,
      toward: toward,
      intervals: intervals,
      degrees: intervals * @step,
      ideal_arc: @radius * intervals * :math.pi() / 16,
      ideal_chord: ideal_chord,
      native_chord: native,
      chord_residual: native - ideal_chord
    }
  end
end
