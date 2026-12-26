defmodule PublicSituationMachineTurnZero.Architecture.AtRestHandleTrial do
  @moduledoc "Private same-source Hold, Try There and Back Here on the signed ordinary Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestGalleryHandle,
    AtRestNeedlePurchases,
    AtRestStationRegistration,
    AuthoredPlacement,
    CardRelationings,
    DirectedHarbor,
    FurnishingSurface
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, unit: 1]

  @references ["free-edge", "fixed-post"]

  def read(cards, stage, receiver) do
    ledger = FurnishingSurface.read(cards)["authoredMarks"]
    proposal = FurnishingSurface.ordinary_proposal(cards)

    with nil <- get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease)),
         %{"revision" => term, "region" => region, "source" => source, "marks" => marks} <-
           ledger,
         %{"draftDigest" => ^term, "authoringFrame" => %{"region" => ^region} = frame} <-
           proposal,
         true <- match?(%{registration: _, chart: chart} when chart in ["A", "B"], stage),
         true <- region["turn"] == stage.turn do
      marks =
        marks
        |> Enum.reject(&(String.trim(&1["mark"]) == ""))
        |> Enum.map(&Map.take(&1, ~w(identity mark address)))

      original = get_in(AuthoredPlacement.draft(cards, proposal), [:original])

      binding =
        DirectedHarbor.seal(
          {receiver, stage.registration, stage.chart, stage.turn, term, region, source, frame,
           Enum.map(marks, & &1["identity"]), AuthoredPlacement.original_reference(original)}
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
        original_election: original,
        phase: :ready
      }
    else
      _ -> nil
    end
  end

  def appointed_choice(
        cards,
        stage,
        %{"mark" => id, "follows" => follows, "angle" => angle} = choice
      )
      when follows in @references and is_number(angle) and angle >= -90 and angle <= 90 do
    with %{stamp: stamp, marks: marks} <- read(cards, %{stage | chart: "A"}, :remembered),
         true <- choice["stamp"] in [nil, stamp],
         true <- Enum.any?(marks, &(&1["identity"] == id)) do
      %{"mark" => id, "follows" => follows, "angle" => angle, "stamp" => stamp}
    end
  end

  def appointed_choice(_, _, _), do: nil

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

  defp step(current, stage, %{"trial_action" => "reopen", "saved_choice" => choice}, nil)
       when is_map(choice) do
    selection = %{
      "trial_action" => "hold",
      "trial_stamp" => current.stamp,
      "mark" => choice["mark"]
    }

    case step(current, stage, selection, nil) do
      {%{trial: _}, held} ->
        step(
          current,
          stage,
          Map.merge(choice, %{"trial_action" => "try", "trial_stamp" => current.stamp}),
          held
        )

      refused ->
        refused
    end
  end

  defp step(current, _, %{"trial_action" => "read"} = params, held) do
    held = if matches?(held, current), do: held

    {%{
       trial: Map.take(current, [:stamp, :chart, :turn, :marks, :phase]),
       current: held,
       saved_choice: is_map(params["saved_choice"])
     }, held}
  end

  defp step(current, _, %{"trial_action" => "hold", "trial_stamp" => stamp, "mark" => id}, held)
       when stamp == current.stamp do
    cond do
      matches?(held, current) && held.mark["identity"] == id ->
        {%{trial: held}, held}

      matches?(held, current) ->
        refuse(current, held, "Come BACK HERE before holding another occurrence.")

      mark = Enum.find(current.marks, &(&1["identity"] == id)) ->
        election =
          case current.original_election do
            %{"mark" => %{"identity" => ^id}} = original -> original
            _ -> nil
          end

        original = %{
          source: current.source,
          frame: current.authoring_frame,
          mark: mark,
          authoring_frame_center:
            CardRelationings.point(current.authoring_frame["plane"]["center"], current.chart),
          actual_material_point:
            if(election, do: CardRelationings.point(election["point"], current.chart)),
          actual_material_datum: election && election["datum"],
          original_local: election && election["local"]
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
         %{"trial_action" => "fold", "trial_stamp" => stamp, "angle" => angle},
         %{stamp: stamp} = held
       )
       when stamp == current.stamp do
    with %{scope: %{five_receipt: receipt}, material_datum: %{chart: chart}} = original <-
           stage[:fold_original],
         true <- chart == current.chart,
         %{} = geometry <- AtRestBendingableOne.fold(current.chart, angle) do
      scope = %{
        source: current.source,
        screen: current.screen,
        occurrence: held.mark["identity"],
        registration: stage.registration,
        fixed_purchase: held.original,
        five_receipt: receipt,
        material_datum: original.material_datum.reference
      }

      h = held.original.actual_material_point || held.original.authoring_frame_center
      r = Enum.at(geometry.after, 2)
      delta = sub(r, h)
      distance = norm(delta)

      next =
        held
        |> Map.drop([:preview, :sweep])
        |> Map.merge(%{
          phase: :fold,
          hinge: geometry,
          bound_five:
            Map.take(original, [
              :scope,
              :material_point,
              :material_datum,
              :authored_occurrence,
              :prepared_center
            ]),
          relative: %{
            h: h,
            h_source:
              if(held.original.actual_material_point,
                do: :elected_original,
                else: :prepared_frame_center
              ),
            r: r,
            delta: delta,
            distance: distance,
            direction: if(distance > 1.0e-9, do: unit(delta)),
            roll: nil,
            mount: nil
          },
          references: AtRestBendingableOne.references(current.chart),
          out_reading:
            AtRestStationRegistration.out_read(
              scope,
              current.chart,
              :diagonal_b_pretend,
              geometry.before,
              geometry.after
            )
        })

      {%{trial: next}, next}
    else
      _ ->
        refuse(
          current,
          held,
          "Recover the original point and datum in the owner's elected FIVE. Choose a signed Diagonal B angle from −90° to +90°."
        )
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
        Map.merge(Map.drop(held, [:hinge, :references, :relative, :bound_five]), %{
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
