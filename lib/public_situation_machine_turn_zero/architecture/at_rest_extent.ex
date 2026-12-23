defmodule PublicSituationMachineTurnZero.Architecture.AtRestExtent do
  @moduledoc """
  A one-issue synthetic account per locked Groundward lane. No client amount,
  physical payout, separate writer or second charge for the reciprocal chart.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStorybooking,
    CardRelationings,
    TheatreStanding
  }

  @account "isolatedExtent"
  @pocket "rooming:pretend/01/pocketing/02"

  def opening do
    launch = Application.get_env(:public_situation_machine_turn_zero, :private_machine, [])

    if AtRestRestep.synthetic?() and
         String.starts_with?(launch[:database], "psm_thirtieth_restep_gobbs_bars_") do
      launch[:fixture_extents] || :missing
    end
  end

  # Called inside change_cards, after the Motor has produced its candidate and
  # before pending consumption, continuity, preservation or the sole row save.
  def bind(:ordinary_sweep, lane, cards, command) do
    case {opening(), Map.has_key?(lane, @account)} do
      {nil, false} -> {:ok, lane, cards}
      {amount, _} when amount in [0, 1] -> issue(lane, cards, command, amount)
      _ -> {:error, "Recover the original isolated EX-TENT fixture."}
    end
  end

  def bind(_, lane, cards, _), do: {:ok, lane, cards}

  defp issue(lane, cards, command, amount) do
    with %{
           "index" => index,
           "aperture" => @pocket,
           "address" => address,
           "plane" => %{"corners" => a} = plane,
           "reciprocalSuccession" => receipt
         } = turn <-
           TheatreStanding.current_turn(cards),
         %{
           "from" => prior,
           "plane" => ^plane,
           "pocket" => @pocket,
           "address" => ^address,
           "draftDigest" => term
         } <- command["expected_elected_line"],
         true <- index == prior + 1,
         b = Enum.map(a, &CardRelationings.point(&1, "B")),
         %{
           "turn" => ^index,
           "revision" => ^term,
           "faceA" => ^a,
           "faceB" => ^b,
           "predecessor" => %{"turn" => ^prior},
           "material" => material,
           "savedRooming" => %{"receiver" => @pocket, "address" => ^address, "pending" => pending},
           "headTail" => %{
             "result" => %{"turn" => ^index, "material" => material, "revision" => ^term}
           }
         } <- receipt,
         %{prepared: prepared, carried: carried, office: office} <-
           AtRestStorybooking.phase(turn),
         {:ok, _} <- AtRestStorybooking.replay(turn),
         :ok <- available(lane, amount) do
      issue = %{
        "opening" => amount,
        "issued" => 1,
        "remaining" => amount - 1,
        "unit" => "EX-TENT",
        "physicalPayout" => nil,
        "turn" => index,
        "prepared" => prepared,
        "carried" => carried,
        "office" => office
      }

      account = Map.merge(issue, %{"pending" => pending, "term" => term, "material" => material})

      updated =
        update_in(cards, ["traversaling_purchase", "turns"], fn turns ->
          List.update_at(turns, -1, &put_in(&1, ["reciprocalSuccession", @account], issue))
        end)

      {:ok, Map.put(lane, @account, account), updated}
    else
      {:error, _} = error -> error
      _ -> {:error, "Recover the single signed /02 SEVENTH election and both filed faces."}
    end
  end

  defp available(lane, 1) when not is_map_key(lane, @account), do: :ok
  defp available(_, _), do: {:error, "Insufficient isolated EX-TENT balance."}
end
