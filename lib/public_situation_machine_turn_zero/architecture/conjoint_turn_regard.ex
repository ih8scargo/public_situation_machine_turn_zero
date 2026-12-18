defmodule PublicSituationMachineTurnZero.Architecture.ConjointTurnRegard do
  @moduledoc "Read the 25-position reference and measurements on authenticated ordinary TURNs."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    AtRestTableGauge,
    CardRelationings,
    Computatorium,
    FurnishingSurface,
    OrdinaryFraming,
    RetainedFifth,
    SameMaterialSource,
    SeventhStaging
  }

  alias PublicSituationMachineTurnZero.Workshop.CubicalConstruction

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @gauges Enum.map(~w(FOUR SIX EIGHT), &CubicalConstruction.gauge/1)
  @weather_source "https://github.com/ih8scargo/esm-situation-monitor/blob/290a196eb4d859ec8d5707d6b8cc80d26c575ec3/priv/geometry/situation_families.csv"
  @weather_display_source "https://github.com/ih8scargo/esm-situation-monitor/blob/290a196eb4d859ec8d5707d6b8cc80d26c575ec3/lib/portal_esm/situational_staging/situation_shape_display.ex"
  @weather_shapes [
    {"stable_wobble", "Stable Wobble-Wobbling", 2, "#L10",
     "Diagnostic baseline with light movement"},
    {"wobble_wobble", "Free Wobble-Wobbling", 3, "#L12",
     "Alternating movement brought into regard"},
    {"directional_escalation", "Directionally Escalationing Excursioning", 4, "#L11",
     "One side increasingly outweighs the other"},
    {"repair_rebalancing",
     "Repairing-Rebalancing through Recursioning Directioning-able Escalationing Excursioning", 5,
     "#L13-L14", "Corrective support or adjustment"},
    {"regulated_wobble", "Regulationing Wobble-Wobbling", 6, "#L15",
     "Balanced XT and YT sustain output in the historical register"}
  ]

  def read(cards, chart, workshop, catalogue) do
    fixed = AtRestTableGauge.gauge()
    %{here: here, over_across: across} = AtRestFitment.reservations()

    %{
      projectioning_reference: projectioning_reference(workshop, catalogue, chart),
      gauge: %{
        office: fixed.title,
        fixed: fixed.fixed,
        source: fixed.source,
        section: Enum.map(fixed.section, &CardRelationings.point(&1, chart)),
        a04: a04()
      },
      purchases: [
        %{locality: "HERE", amount: here, source: "AtRestFitment.reservations/0"},
        %{locality: "OVER ACROSS", amount: across, source: "AtRestFitment.reservations/0"}
      ],
      scissors: %{
        through: ["Reference Arc PINNING", "Traversaling Arc PINNING"],
        bridge_binding: nil,
        required:
          "Signed bridge-to-purchase correspondence, two mounted Arc endpoints and their pivot and support through the same SEVENTH."
      },
      weather_shapes: weather_shapes(),
      succession: succession(cards, chart)
    }
  end

  defp weather_shapes do
    Enum.map(@weather_shapes, fn {id, label, line, display_lines, context} ->
      %{
        id: id,
        label: label,
        source: @weather_source <> "#L#{line}",
        display_source: @weather_display_source <> display_lines,
        context: context
      }
    end)
  end

  defp projectioning_reference(workshop, catalogue, chart) do
    positions =
      Enum.with_index(workshop.material, fn point, address ->
        %{address: address, point: CardRelationings.point(point, chart)}
      end)

    %{
      office: "25 as the Projectioning Law basis · 26 as 25 plus ONE FOR Projectioning",
      curvature: %{
        source: workshop.source,
        id: workshop.id,
        positions: positions,
        intervals:
          positions
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.map(fn [from, toward] -> [from.address, toward.address] end)
      },
      inscription: catalogue,
      correspondence: nil
    }
  end

  defp a04 do
    [_, six, _] = @gauges
    positions = six.reference.points

    %{
      source: six.source,
      frame: six.frame,
      fixed: six.reference.id,
      comparisons:
        Enum.map(@gauges, fn trial ->
          %{
            id: trial.candidate.id,
            radius: trial.candidate.radius,
            delta: trial.signed_radius_difference
          }
        end),
      addresses:
        Enum.with_index(positions, fn point, address ->
          %{
            address: address,
            degrees: 90 * address / (length(positions) - 1),
            reference: point,
            samples: Enum.map(@gauges, &Enum.at(&1.candidate.points, address))
          }
        end)
    }
  end

  defp succession(cards, chart) do
    with %{turn: turn, binding: binding} <- SameMaterialSource.read(cards),
         %{} = occurrence <- OrdinaryFraming.restep_event(cards, turn),
         %{} = current <- registered_turn(cards, turn, chart) do
      history =
        cards["traversaling_purchase"]["turns"]
        |> Enum.take(-3)
        |> Enum.drop(-1)
        |> Enum.map(&registered_turn(cards, &1, chart))

      [previous, preceding] = Enum.take(Enum.reverse(history) ++ [nil, nil], 2)
      delta = change(previous, current)
      prior_delta = change(preceding, previous)

      %{
        turn: turn["index"],
        occurrence: occurrence,
        door_sequence: door_sequence(cards, chart),
        revision: binding.term,
        road: current.road,
        authored_course: %{
          turn: binding.turn,
          preceding: binding.predecessor,
          pocket: binding.pocket,
          address: binding.address,
          file: binding.file,
          revision: binding.term,
          mark_count: binding.reservation.extent,
          retained_turns:
            Enum.reject(history, &is_nil/1)
            |> Enum.map(&Map.take(&1, [:turn, :occurrence, :shape])),
          shape: current.shape
        },
        oag: %{
          station: AtRestTableGauge.toy_station(),
          arrival: nil,
          required: "Signed Road-to-Gauge transform and elected A04 WHERE WITHIN address."
        },
        up_by: current.up_by,
        out_by: current.out_by,
        anchored_traversaling: %{
          history: Enum.reject(history, &is_nil/1) ++ [current],
          first_delta: delta,
          successive_delta:
            if(is_number(delta) and is_number(prior_delta), do: delta - prior_delta)
        },
        bar: SeventhStaging.observation(cards, turn["ship"]),
        filed_bar_history:
          Enum.flat_map(history ++ [current], fn
            %{filed_bar: %{} = filed, turn: index} -> [%{turn: index, station: filed}]
            _ -> []
          end),
        issuing: issuing_reference(cards, turn, chart),
        light_toward_here: %{
          measured: nil,
          required:
            "Ordered signed Light poses at the filed Bar stations and common Road arrival."
        }
      }
    else
      _ -> nil
    end
  end

  defp door_sequence(cards, chart) do
    Enum.flat_map(cards["traversaling_purchase"]["turns"], fn turn ->
      List.wrap(OrdinaryFraming.receiving_origin(cards, turn, chart))
    end)
  end

  defp registered_turn(cards, turn, chart) do
    with %{} = occasion <- OrdinaryFraming.restep_event(cards, turn),
         %{"six" => chord, "developed" => measure} = anchor <- turn["anchored"],
         %{"path" => [from | _] = path} = road <- FurnishingSurface.acquired_road(turn) do
      toward = List.last(path)
      displacement = sub(toward, from)
      end_chord = norm(displacement)
      %{across: across, up: up, out: out} = Computatorium.axes()
      volume = dot(across, cross(up, out))
      points = Enum.map(path, &CardRelationings.point(&1, chart))

      %{
        turn: turn["index"],
        occurrence: occasion["occasion"],
        anchored_address: anchor["index"],
        preceding_address: anchor["preceding"],
        measured: measure,
        reference_chord: chord,
        delta: measure - chord,
        up_by: dot(displacement, cross(out, across)) / volume,
        out_by: dot(displacement, cross(across, up)) / volume,
        filed_bar: filed_bar(cards, turn),
        shape: %{
          developed: road["developed"],
          end_chord: end_chord,
          excess: road["developed"] - end_chord
        },
        road: %{
          registration: road["registration"],
          interval: road["interval"],
          developed: road["developed"],
          forward: points,
          reciprocal: Enum.reverse(points)
        }
      }
    end
  end

  defp filed_bar(cards, %{"seventhStaging" => %{}, "ship" => holding} = turn) do
    material = turn["reciprocalSuccession"]["material"]

    with [%{} = piece] <- Enum.filter(cards["versions"], &(&1["id"] == material)) do
      cards
      |> Map.put("piece", piece)
      |> put_in(
        ["traversaling_purchase", "turns"],
        Enum.take(cards["traversaling_purchase"]["turns"], turn["index"])
      )
      |> SeventhStaging.observation(holding)
      |> get_in([:filed])
    end
  end

  defp filed_bar(_, _), do: nil

  defp change(
         %{turn: earlier, anchored_address: before, delta: first},
         %{turn: later, preceding_address: before, delta: second}
       )
       when later == earlier + 1,
       do: second - first

  defp change(_, _), do: nil

  defp issuing_reference(cards, turn, chart) do
    with %{purchase: %{"xtTowardYt" => [from, toward], "opening" => opening}, phase: phase} <-
           RetainedFifth.read(cards, turn, chart),
         direction <- sub(toward, from),
         length when length > 0 <- norm(direction) do
      presented = scale(direction, 1 / length)

      %{
        source: "RetainedFifth.read/3 · XT TOWARD YT",
        turn: turn["index"],
        opening: opening,
        phase: phase,
        endpoint: toward,
        forward: presented,
        reciprocal: scale(presented, -1),
        camera: nil,
        required: "Same-occasion Camera WITH Eye and Light at this endpoint and finite passage."
      }
    end
  end
end
