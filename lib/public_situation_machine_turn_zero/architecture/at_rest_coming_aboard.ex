defmodule PublicSituationMachineTurnZero.Architecture.AtRestComingAboard do
  @moduledoc "Rehearsal of the inherited inaugural Motor on an unpersisted card copy."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    StandingLandinging
  }

  def initial, do: %{cards: CardMotor.initial(), step: 0, lock: nil}

  def read(state) do
    room = InauguralComingAboard.elected_rooming(state.cards)
    phase = InauguralComingAboard.phase(state.cards)

    %{
      phase: phase,
      step: state.step,
      rehearsal_only: true,
      lock: state.lock && Map.take(state.lock, ~w(door pocket address doorSource)),
      door: room && Map.take(room, ~w(id floorSource thresholdSource tableSource)),
      prepared: InauguralComingAboard.prepared(),
      reading:
        if phase == "confirmed" do
          %{rooming: state.cards["rooming"], pocket: state.cards["pocket"]["key"]}
        end
    }
  end

  def step(%{step: step}, %{"step" => step, "action" => "reset"}),
    do: {:ok, %{initial() | step: step + 1}}

  def step(%{step: step} = state, %{"step" => step, "action" => "touch"}),
    do: advance(state, "inaugural_seat", %{})

  def step(%{step: step} = state, %{"step" => step, "action" => "swirl", "samples" => samples}) do
    case InauguralComingAboard.signed_swirl(samples, StandingLandinging.aperture_origin()) do
      signed when abs(signed) == 1 ->
        advance(state, "inaugural_within", %{"direction" => if(signed < 0, do: -1, else: 1)})

      _ ->
        {:error, "The signed SWIRL stopped short of the native locative threshold."}
    end
  end

  def step(%{step: step} = state, %{"step" => step, "action" => "door", "door" => id}) do
    if InauguralComingAboard.pockets(id) == [] do
      {:error, "This surveyed Door has no signed Pocketing in the inaugural rehearsal."}
    else
      advance(%{state | lock: nil}, "inaugural_rooming", %{"door" => id})
    end
  end

  def step(%{step: step} = state, %{"step" => step, "action" => "lock", "address" => address}) do
    with "within" <- InauguralComingAboard.phase(state.cards),
         %{"id" => door} <- InauguralComingAboard.elected_rooming(state.cards),
         [pocket | _] <- InauguralComingAboard.pockets(door),
         {:ok, lock} <-
           InauguralComingAboard.prospect(
             door,
             pocket["key"],
             address,
             ResponsiveApproach.initial()
           ) do
      {:ok, %{state | step: step + 1, lock: lock}}
    else
      _ -> {:error, "LOCK needs an elected Door and a point inside the directed first Pocketing."}
    end
  end

  def step(%{step: step, lock: lock} = state, %{"step" => step, "action" => "confirm"})
      when is_map(lock) do
    with {:ok, checked} <- advance(state, "inaugural_confirm", %{"lock" => lock}) do
      {:ok, %{checked | lock: nil}}
    end
  end

  def step(%{step: step}, %{"step" => step, "action" => "confirm"}),
    do: {:error, "Confirmationing needs an unused rehearsal LOCK."}

  def step(_, _), do: {:error, "This rehearsal request belongs to an earlier step."}

  defp advance(state, operation, params) do
    # CardMotor evaluates the actual native transition, but it only receives
    # this fresh isolated copy. The rehearsal has no write path to Grounding.
    with {:ok, next} <-
           CardMotor.command(state.cards, :ft, operation, Map.put(params, "holding", "rehearsal")) do
      {:ok, %{state | cards: next, step: state.step + 1}}
    end
  end
end
