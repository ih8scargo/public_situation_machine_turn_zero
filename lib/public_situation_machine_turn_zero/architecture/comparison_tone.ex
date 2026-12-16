defmodule PublicSituationMachineTurnZero.Architecture.ComparisonTone do
  @moduledoc "Bind ON–ON comparison to the current profile without changing signed Sounding resources."

  alias PublicSituationMachineTurnZero.Architecture.{FurnishingSurface, SensoryRegarding}

  # Tone is an existing Human preference. Its use here also needs a current
  # authored draft and TURN. A second tab must re-read a changed profile.
  def tone_reference(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    profile = cards["sounding_profile"]

    %{
      guard:
        digest(
          {Map.take(proposal, ~w(from draftDigest pocket address)),
           FurnishingSurface.read(cards)["draftSource"], profile}
        ),
      hz: if(profile, do: profile["hz"], else: 440),
      level: if(profile, do: profile["level"], else: 0.10)
    }
  end

  def comparison(%{"ratio" => ratio, "eligible" => true} = measured, %{hz: hz, level: level})
      when is_number(ratio) and ratio > 0 and ratio < 1 and is_number(hz) and hz >= 80 and
             hz <= 880 and
             is_number(level) and level >= 0 and level <= 0.10 and hz * ratio >= 80 do
    {:ok,
     Map.merge(measured, %{
       "hz" => hz,
       "level" => level,
       "endpoint" => hz * ratio,
       "secure" => nil
     })}
  end

  def comparison(_, _),
    do: {:error, "No comparison within 80–880 Hz at this Tone. Secure purchase pending."}

  def appoint_profile(cards, %{"profile_guard" => guard} = data) do
    if guard == tone_reference(cards).guard do
      SensoryRegarding.appoint_profile(cards, data)
    else
      {:error, "Recover the current Tone before replacing it."}
    end
  end

  defp digest(term),
    do: term |> :erlang.term_to_binary([:deterministic]) |> FurnishingSurface.digest()
end
