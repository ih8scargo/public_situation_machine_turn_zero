defmodule PublicSituationMachineTurnZero.Architecture.AtRestHandleTrial do
  @moduledoc "Private same-source Hold, Try There and Back Here on the signed ordinary Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGalleryHandle,
    AtRestNeedlePurchases,
    AtRestStationRegistration,
    CardRelationings,
    DirectedHarbor,
    FurnishingSurface
  }

  @references ["free-edge", "fixed-post"]

  def read(cards, stage, receiver) do
    ledger = FurnishingSurface.read(cards)["authoredMarks"]
    proposal = FurnishingSurface.ordinary_proposal(cards)

    with %{"revision" => term, "region" => region, "source" => source, "marks" => marks} <-
           ledger,
         %{"draftDigest" => ^term, "authoringFrame" => %{"region" => ^region} = frame} <-
           proposal,
         true <- match?(%{registration: _, chart: chart} when chart in ["A", "B"], stage),
         true <- region["turn"] == stage.turn do
      marks =
        marks
        |> Enum.reject(&(String.trim(&1["mark"]) == ""))
        |> Enum.map(&Map.take(&1, ~w(identity mark address)))

      binding =
        DirectedHarbor.seal(
          {receiver, stage.registration, stage.chart, stage.turn, term, region, source, frame,
           Enum.map(marks, & &1["identity"])}
        )

      %{
        stamp: binding,
        chart: stage.chart,
        turn: stage.turn,
        screen: stage.center.screen,
        exact_four: stage.center.corners,
        marks: marks,
        source: %{revision: term, region: region, identity: source},
        authoring_frame: frame,
        original_material_point: nil,
        original_material_datum: nil,
        phase: :ready
      }
    else
      _ -> nil
    end
  end

  def operate(cards, stage, receiver, params, held) do
    with %{} = current <- read(cards, stage, receiver) do
      step(current, stage, params, held)
    else
      _ ->
        {%{
           refusal:
             "Recover the current owner's authorized Line and its original Authoring Frame."
         }, nil}
    end
  end

  defp step(current, _, %{"trial_action" => "read"}, held) do
    held = if matches?(held, current), do: held
    {%{trial: Map.take(current, [:stamp, :chart, :turn, :marks, :phase]), current: held}, held}
  end

  defp step(current, _, %{"trial_action" => "hold", "trial_stamp" => stamp, "mark" => id}, held)
       when stamp == current.stamp do
    cond do
      matches?(held, current) && held.mark["identity"] == id ->
        {%{trial: held}, held}

      matches?(held, current) ->
        refuse(current, held, "Come BACK HERE before holding another occurrence.")

      mark = Enum.find(current.marks, &(&1["identity"] == id)) ->
        original = %{
          source: current.source,
          frame: current.authoring_frame,
          mark: mark,
          authoring_frame_center:
            CardRelationings.point(current.authoring_frame["plane"]["center"], current.chart),
          actual_material_point: nil,
          actual_material_datum: nil
        }

        next =
          Map.merge(Map.take(current, [:stamp, :chart, :turn, :screen, :exact_four]), %{
            mark: mark,
            original: original,
            phase: :held,
            effect: :none
          })

        {%{trial: next}, next}

      true ->
        refuse(current, held, "The mark has no current owner-local authored address.")
    end
  end

  defp step(
         current,
         stage,
         %{
           "trial_action" => "try",
           "trial_stamp" => stamp,
           "follows" => reference,
           "angle" => angle
         },
         %{stamp: stamp, original: original} = held
       )
       when stamp == current.stamp and reference in @references do
    stock = get_in(stage, [:station_registration, :fore_edge, :stock])

    with %{} <- stock,
         %{} = sweep <- AtRestGalleryHandle.axial_sweep(stock, current.chart, angle) do
      {before, after_read, facing} =
        case reference do
          "free-edge" ->
            {List.last(sweep.corners), List.last(sweep.current_corners), sweep.current_basis}

          "fixed-post" ->
            {sweep.origin, sweep.origin, sweep.basis}
        end

      scope = %{source: current.source, screen: current.screen, mark: original.mark}

      next =
        Map.merge(held, %{
          phase: :preview,
          follows: reference,
          notice: original.mark["mark"],
          premise: "Same authored notice follows the declared prepared reference.",
          preview: %{face: sweep.corners, before: before, point: after_read, basis: facing},
          sweep: sweep,
          separate_needle_section: AtRestNeedlePurchases.prepared_section(current.chart),
          out_reading:
            AtRestStationRegistration.out_read(scope, current.chart, :try_there, [before], [
              after_read
            ])
        })

      {%{trial: next}, next}
    else
      _ ->
        refuse(
          current,
          held,
          "Try a finite sweep between −90 and +90 degrees on this signed Handle."
        )
    end
  end

  defp step(
         current,
         _,
         %{"trial_action" => "back", "trial_stamp" => stamp},
         %{stamp: stamp} = held
       )
       when stamp == current.stamp do
    reply = %{
      trial: %{
        phase: :returned,
        original: held.original,
        exact_four: current.exact_four,
        chart: current.chart,
        turn: current.turn,
        effect: :none
      }
    }

    {reply, nil}
  end

  defp step(current, _, _, held) do
    refuse(
      current,
      held,
      "Recover the exact held occurrence, frame and signed receipt before trying another reference."
    )
  end

  defp matches?(%{stamp: stamp}, %{stamp: stamp}), do: true
  defp matches?(_, _), do: false

  defp refuse(current, held, reason) do
    still_current = if matches?(held, current), do: held

    read =
      AtRestStationRegistration.held_read(
        %{screen: current.screen},
        current.chart,
        :handle_trial,
        current.exact_four,
        reason
      )

    {%{refusal: reason, out_reading: read}, still_current}
  end
end
