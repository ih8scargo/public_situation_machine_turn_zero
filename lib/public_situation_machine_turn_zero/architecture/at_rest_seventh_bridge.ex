defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeventhBridge do
  @moduledoc "The filed SEVENTH and prepared references beside one authorized CENTER."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestStorybooking,
    AtRestWedgingNeedle,
    CardRelationings,
    ClaspedSections,
    HelicalNext,
    ReciprocalRegistration,
    SameMaterialSource,
    SeventhPivot,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  @atlas "docs/architecture/inspectioning/machine-atlas/third/joints-witness.json"
  @atlas_file Path.expand("../../../" <> @atlas, __DIR__)
  @external_resource @atlas_file
  @stock @atlas_file |> File.read!() |> Jason.decode!()

  def read(
        %{
          "index" => index,
          "preceding" => preceding,
          "reciprocalSuccession" => %{
            "revision" => term,
            "road" => %{"registration" => road, "developed" => developed, "chord" => chord},
            "authoredMarks" => %{"revision" => term, "marks" => marks} = ledger
          }
        } = turn,
        %{
          chart: chart,
          reference: gauge,
          current: %{term: term, road: road, extent: [first, last]} = selected,
          axial: %{landing: landing}
        }
      )
      when is_integer(first) and first > 0 and is_integer(last) and first <= last and
             is_number(developed) and is_number(chord) do
    with %{extent: count} <- SameMaterialSource.reserve(ledger),
         true <- last <= count,
         %{carried: fraction} <- AtRestStorybooking.phase(turn),
         {:ok,
          %{
            "fraction" => ^fraction,
            "source" => original,
            "carried" => carried,
            "inverse" => residual
          }} <-
           AtRestStorybooking.replay(turn) do
      sign = &CardRelationings.point(&1, chart)
      span = Enum.slice(marks, first - 1, last - first + 1)

      %{
        source: selected,
        gauge: gauge,
        chart: chart,
        hip: hip(chart, sign),
        seventh: %{
          source: "AtRestStorybooking.replay/1 · originating filed SEVENTH",
          preceding: preceding,
          turn: index,
          fraction: fraction,
          original_four: Enum.map(original, sign),
          ordered_four: Enum.map(carried, sign),
          variance: AnchoredProjectioning.variance(developed, chord, fraction),
          fraction_reference:
            AnchoredProjectioning.variance_reference(developed, chord, fraction),
          named_comparisons:
            Enum.map([nil, 0, 0.125, 1], fn compare ->
              AnchoredProjectioning.variance_reference(developed, chord, compare)
            end),
          inverse_residual: residual
        },
        cushioning: cushioning(landing, sign),
        caging: %{
          selected_addresses: Enum.map(span, & &1["address"]),
          ordered_toe_offices: ["leading", "trailing"],
          selected_adjacencies:
            Enum.map(Enum.chunk_every(span, 2, 1, :discard), fn [a, b] ->
              [a["address"], b["address"]]
            end),
          mounted_toes: nil
        },
        helix: helical_reference(chart),
        common_seam:
          SeventhPivot.seam_reference(chart)
          |> Map.put(
            :selected_occurrence,
            Map.take(selected, [:registration, :screen, :term, :road, :extent])
          )
      }
    else
      _ -> nil
    end
  end

  def read(_, _), do: nil

  defp hip(chart, sign) do
    %{"hips" => %{"left" => xt, "right" => yt}, "sacral" => sacral, "seat" => seat} =
      TraversalingPurchase.medium()

    here =
      Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

    delta = sub(yt, xt)
    order = [xt, sacral, yt]
    signed = Enum.map(order, sign)

    %{
      source: "TraversalingPurchase.medium/0 · Hip–Sacral THREE and held Seat",
      order: ["XT", "sacral", "YT"],
      points: signed,
      reference_seat: sign.(seat),
      neutral_up_difference: dot(delta, [0, 1, 0]),
      constitutional_v_difference: dot(delta, here["v"]),
      constitutional_normal_difference: dot(delta, here["normal"]),
      signed_up: ClaspedSections.vector([0, 1, 0], chart),
      reliable_w_seam: Enum.map(AtRestWedgingNeedle.wedge().seam, sign),
      inverse_residual:
        order
        |> Enum.zip_with(signed, fn a, b ->
          norm(sub(a, CardRelationings.native_point(b, chart)))
        end)
        |> Enum.max(),
      mounted_w_m: nil
    }
  end

  defp cushioning(landing, sign) do
    intervals = landing.intervals
    quanta = Enum.map(intervals, &round(&1.extent / 0.02))
    total = Enum.sum(quanta)

    %{
      source: @atlas,
      cushion_bounds: Enum.map(@stock["axle"]["cushion"], sign),
      table_bounds: Enum.map(@stock["stock"]["cb:table"], sign),
      axial_intervals: intervals,
      comparison_quanta: quanta,
      proportional_24: Enum.map(quanta, &div(24 * &1, total)),
      equal_pretend_24: [8, 8, 8],
      proportional_table_three: Enum.map(quanta, &(3 * &1 / total)),
      computer_offices: [
        "PRETEND PRETEND TERRESTRIAL COMPUTER",
        "THIS HERE HERE SQUARE · toward REAL REAL TERRESTRIAL COMPUTER",
        "REAL PRETEND TERRESTRIAL COMPUTER"
      ],
      common_enclosure: nil
    }
  end

  defp helical_reference(chart) do
    reading = HelicalNext.regarding(HelicalNext.reference(), chart)
    stations = Enum.filter(reading.stations, &(&1.index in [0, 2, 4, 8]))

    %{
      source: reading.source,
      stations: Enum.map(stations, &Map.take(&1, [:index, :sample, :degrees, :point, :basis])),
      section_intervals: [8, 4, 2],
      common_caging_point: nil
    }
  end
end
