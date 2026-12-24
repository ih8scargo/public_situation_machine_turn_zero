defmodule PublicSituationMachineTurnZero.Architecture.AtRestMaterialRegard do
  @moduledoc "The current retained and prepared material evidence behind the accepted Harbor OAG."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCornering,
    AtRestRestep,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ContinuityProduction,
    FurnishingSurface,
    HeadTailRegistration,
    OperativeStringing,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, sub: 2]

  @doc "Read only within a server-revalidated, same-occurrence Harbor stage."
  def read(cards, %{holding: holding} = context, clip, stage) do
    %{chart: chart, turn: index, registration: registration} = clip

    with %{chart: ^chart, turn: ^index, registration: ^registration} <- stage,
         %{holding: ^holding, turn: ^index, course: %{} = course} = line <-
           ContinuityProduction.source_line(cards, context, chart),
         %{"index" => ^index, "ship" => ^holding, "reciprocalSuccession" => receipt} = current <-
           TheatreStanding.current_turn(cards),
         %{term: term, material: material} = frame <-
           HeadTailRegistration.acquired(current, chart),
         true <- term == line.authored_revision and material == line.material do
      road = FurnishingSurface.acquired_road(current)
      prepared = prepared(cards, holding, clip, stage, line)
      custody = receipt["stringingCustody"]

      %{
        standing: "Current owner-local material source revalidated",
        registration: registration,
        chart: chart,
        holding: holding,
        turn: index,
        receiver: clip.receiver,
        source: "ContinuityProduction.source_line/5 · authenticated /02 Line",
        recorded: %{
          phase: "recorded · qualified computational",
          turn: line.turn,
          term: line.authored_revision,
          file: Map.take(line.file, [:source, :revision]),
          road: line.registration,
          address: [line.pocket, line.address],
          interval: course.interval,
          head: recorded_head(receipt, chart),
          tail: sign(receipt["headTail"]["tail"]["point"], chart),
          pin: sign(receipt["pinning"], chart),
          frame: Map.take(frame, [:seat, :sacral, :basis, :center, :normal, :inverse_error]),
          prefix: course.intervals,
          inverse: line.inverse_residual
        },
        prepared: prepared,
        cob: %{
          up: ClaspedSections.vector(Computatorium.axes().up, chart),
          out: ClaspedSections.vector(Computatorium.axes().out, chart),
          actual_section: nil,
          prepared_section: nil,
          parameter: nil,
          cushioning: nil,
          first_missing:
            "A signed bodily BOBBINING Line section and developed address binding the acquired frame to the prepared elevation."
        },
        e_material: e_interval(line.e_appointment, course),
        finite_transition: table_boundary(clip, course, chart),
        accounting: account(line, OperativeStringing.budget(custody, road, :filed))
      }
    else
      _ ->
        %{
          standing: "Material Line held",
          recorded: nil,
          prepared: nil,
          first_missing:
            "Current recipient's authenticated /02 File, TERM, Road and acquired section."
        }
    end
  end

  defp prepared(cards, holding, %{chart: chart, turn: index}, stage, line) do
    next = index + 1

    with %{succession: %{road: road, next_turn: ^next} = succession} <- stage,
         %{"from" => ^index, "region" => %{"holding" => ^holding, "predecessor" => material}} =
           proposal <- FurnishingSurface.ordinary_proposal(cards),
         true <- material == line.material,
         {:ok, snapshot} <- AtRestRestep.interpolation_read(cards, holding, nil),
         %{turn: ^index, road: %{"registration" => ^road}, term: term, custody: custody} <-
           snapshot,
         true <- term == proposal["draftDigest"] do
      %{
        phase: "prepared · authored computational prospect",
        preceding_turn: index,
        next_turn: next,
        term: term,
        file: Map.take(custody["authoredSource"] || %{}, ~w(source revision descriptor)),
        address: [snapshot.pocket, snapshot.address],
        road: snapshot.road,
        section: Map.take(snapshot.charts[chart], [:head, :tail, :road, :incidence]),
        receiving: snapshot.purchasing,
        indexed_road_fraction: snapshot.resolutioning.prepared_fraction,
        budget: account_quantities(snapshot.budget),
        native_terminal: succession.prospective_terminal,
        acquisition: nil
      }
    else
      {:ok, %{prepared_refusal: reason}} ->
        held_prospect(stage, index, reason)

      _ ->
        held_prospect(
          stage,
          index,
          "The exact current authored successor and staged Road must agree."
        )
    end
  end

  defp held_prospect(stage, index, reason) do
    %{
      phase: "prepared · geometric stage only",
      preceding_turn: index,
      next_turn: get_in(stage, [:succession, :next_turn]),
      road: get_in(stage, [:succession, :road]),
      native_terminal: get_in(stage, [:succession, :prospective_terminal]),
      term: nil,
      acquisition: nil,
      first_missing: reason
    }
  end

  defp recorded_head(receipt, chart) do
    head = receipt["headTail"]["head"]

    %{
      source: head["source"],
      predecessor: head["authoredPredecessor"],
      head: sign(get_in(head, ["projected", "point"]), chart),
      toward: sign(get_in(head, ["projected", "toward"]), chart)
    }
  end

  defp e_interval(appointment, %{interval: [start, finish]}) do
    span = finish - start
    required = appointment.extent

    %{
      state:
        if(span < required,
          do: "interval cannot contain the appointed E extent",
          else: "ordered E segments unbound"
        ),
      unit: "EX-TENT",
      interval: [start, finish],
      required: required,
      allocation: appointment.allocation,
      shortfall: max(0, required - span),
      actual_segments: appointment.ordered_lines
    }
  end

  defp table_boundary(clip, course, chart) do
    table = AtRestCornering.water_table(chart)
    upper = table.upper.plane
    lower = table.lower.plane
    normal = table.normal
    knots = [course.zero | Enum.map(course.intervals, & &1.point)]
    highest = Enum.max_by(knots, &dot(sub(&1, lower), normal))
    upper_gap = dot(sub(highest, upper), normal)
    lower_gap = dot(sub(highest, lower), normal)

    %{
      state:
        if(lower_gap < 0,
          do: "finite centerline MISS below both Water Table planes",
          else: "Water Table encounter unqualified"
        ),
      domain: "whole acquired prefix polyline including intermediate segments",
      unit: "EX-TENT",
      road_interval: course.interval,
      support_source: table.source,
      normal: normal,
      highest_knot: highest,
      upper_signed: upper_gap,
      lower_signed: lower_gap,
      reciprocal_upper: -upper_gap,
      reciprocal_lower: -lower_gap,
      inverse: Enum.max(Enum.map(course.intervals, & &1.inverse_residual)),
      occupied_profile: nil,
      first_missing: clip.wrist_trial.first_missing
    }
  end

  defp account(line, budget) do
    %{interval: [start, finish], filed: filed} = line.course

    %{
      unit: "EX-TENT",
      origin: line.course.zero,
      road_interval: [start, finish],
      geometric_reserved: finish - start,
      geometric_prefix: finish - start,
      geometric_suffix: max(0, filed.developed - finish),
      filed_developed: filed.developed,
      mark_reservation:
        Map.take(line.mark_reservation || %{}, [
          :count,
          :next_address,
          :required_extent,
          :shortfall
        ]),
      quantities: account_quantities(budget)
    }
  end

  defp account_quantities(%{stringing: stringing, chaining: chaining}) do
    %{
      stringing:
        Map.put(
          Map.take(stringing, [
            :opening_supply,
            :issued,
            :paid_out,
            :released,
            :gathered,
            :returned,
            :secured,
            :remaining_supply
          ]),
          :outstanding,
          nil
        ),
      chaining:
        Map.take(chaining, [
          :available_allocation,
          :used,
          :returned,
          :secured,
          :remaining_allowance
        ])
    }
  end

  defp account_quantities(nil), do: nil

  defp sign(nil, _chart), do: nil
  defp sign(point, chart), do: CardRelationings.point(point, chart)
end
