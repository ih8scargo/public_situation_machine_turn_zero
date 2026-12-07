defmodule PublicSituationMachineTurnZero.Architecture.OrdinaryContext do
  @moduledoc "Prepared ordinary readings scoped to one Holding, role and presentation."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    OrdinarySurfacing,
    ResponsiveApproach,
    SensoryRegarding,
    StandingLandinging,
    UpstandingRegarding
  }

  def prepare(previous, assigns, arrival) do
    face = CardMotor.side(assigns.material_role)
    cards = assigns.cards
    ordinary = FurnishingSurface.ordinary?(cards)
    proposal = proposal(previous, cards)
    introductory = arrival && arrival.phase != "confirmed"

    central =
      ordinary && assigns.diorama_reading not in ~w(cards purchase theatre track door) &&
        (introductory || (is_nil(assigns.civic_folder) && !assigns.cob_ready) ||
           (cards["ordinary_aboard"] &&
              (assigns.responsive.locality == "ROOMING/01" ||
                 (face == "B" && is_nil(assigns.responsive.locality)))))

    view_face = if assigns.common_onward, do: "B", else: assigns.theatre_face || face

    view_approach =
      if face == "B" && assigns.civic_folder do
        native = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

        %{
          native
          | yaw: proposal["bearing"] + assigns.responsive.yaw,
            distance: assigns.responsive.distance,
            bar_scan: assigns.responsive.bar_scan
        }
      else
        assigns.responsive
      end

    key = {cards, approach(view_approach, assigns), view_face, assigns.frozen_regarding, arrival}
    view = if central, do: prepare_view(previous, key, proposal)

    reading_key = {cards, view && view.key, assigns.cage_cell, assigns.sensory_state}

    sensory =
      case previous do
        %{reading_key: ^reading_key, sensory: sensory} -> sensory
        _ -> if view, do: sensory(cards, assigns, view.middle)
      end

    surfacing_key = {view && view.key, assigns.ordinary_resource}

    surfacing =
      case previous do
        %{surfacing_key: ^surfacing_key, surfacing: surfacing} ->
          surfacing

        _ ->
          if view,
            do:
              OrdinarySurfacing.read(
                cards,
                proposal,
                arrival,
                view.middle,
                assigns.ordinary_resource,
                view_face
              )
      end

    %{
      surfacing: surfacing,
      surfacing_key: surfacing_key,
      cards: cards,
      proposal: proposal,
      arrival: arrival,
      view: view,
      sensory: sensory,
      reading_key: reading_key
    }
  end

  def upstanding_source(%{ordinary_context: context, cards: cards} = assigns) do
    approach = approach(assigns.responsive, assigns)

    case context do
      %{view: %{key: {^cards, ^approach, _, _, _}, middle: %{upstanding_source: source}}} ->
        source

      _ ->
        UpstandingRegarding.source(cards, assigns.responsive)
    end
  end

  def operation(cards, assigns) do
    context = assigns.ordinary_context
    approach = approach(assigns.responsive, assigns)

    case context.view do
      %{key: {^cards, ^approach, "A", nil, _}, middle: middle} ->
        {middle, context.sensory}

      _ ->
        middle = StandingLandinging.read(cards, approach, proposal(context, cards), "A")
        {middle, sensory(cards, assigns, middle)}
    end
  end

  def account(cards, assigns, middle, resource, arrival) do
    context = assigns.ordinary_context

    case context do
      %{
        cards: ^cards,
        arrival: ^arrival,
        view: %{key: {_, _, "A", nil, _}, middle: ^middle},
        surfacing: surfacing
      }
      when resource == assigns.ordinary_resource ->
        surfacing

      _ ->
        OrdinarySurfacing.read(cards, proposal(context, cards), arrival, middle, resource, "A")
    end
  end

  defp proposal(%{cards: cards, proposal: proposal}, cards), do: proposal
  defp proposal(_, cards), do: FurnishingSurface.ordinary_proposal(cards)

  defp approach(approach, assigns) do
    approach
    |> Map.put(:fifth_regarding, assigns.fifth_regarding)
    |> Map.put(:finite_closure, true)
    |> Map.put(:seventh_reference, true)
  end

  defp prepare_view(%{view: %{key: key} = view}, key, _proposal), do: view

  defp prepare_view(_, {cards, approach, face, frozen, arrival} = key, proposal) do
    approach = if arrival, do: Map.put(approach, :inaugural_course, arrival), else: approach
    %{key: key, middle: StandingLandinging.read(cards, approach, proposal, face, frozen)}
  end

  defp sensory(cards, assigns, middle) do
    SensoryRegarding.read(
      cards,
      middle.seventh_reference,
      middle.upstanding,
      assigns.cage_summary,
      assigns.cage_cell,
      assigns.sensory_state
    )
  end
end
