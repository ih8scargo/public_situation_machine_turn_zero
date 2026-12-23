defmodule PublicSituationMachineTurnZero.Architecture.AtRestExtent do
  @moduledoc """
  A bounded synthetic account per locked Groundward lane. No client amount,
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
      case launch[:fixture_extents] do
        2 ->
          if String.starts_with?(launch[:database], "psm_thirtieth_restep_gobbs_bars_yt_"),
            do: 2,
            else: :missing

        value ->
          value || :missing
      end
    end
  end

  # Called inside change_cards, after the Motor has produced its candidate and
  # before pending consumption, continuity, preservation or the sole row save.
  def bind(:ordinary_sweep, lane, cards, command) do
    case {opening(), Map.has_key?(lane, @account)} do
      {nil, false} -> {:ok, lane, cards}
      {amount, _} when amount in [0, 1, 2] -> issue(lane, cards, command, amount)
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
         {:ok, balance} <- available(lane, amount, receipt) do
      issue = %{
        "opening" => balance,
        "issued" => 1,
        "remaining" => balance - 1,
        "unit" => "EX-TENT",
        "physicalPayout" => nil,
        "turn" => index,
        "prepared" => prepared,
        "carried" => carried,
        "office" => office
      }

      issue = if amount == 2, do: Map.put(issue, "receipt", pending), else: issue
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

  defp available(lane, 1, _) when not is_map_key(lane, @account), do: {:ok, 1}

  # Only a fresh chain may open. The second issue must continue the exact
  # filed whole in the locked lane, including its consumed ticket.
  defp available(lane, 2, %{"turn" => 1}) when not is_map_key(lane, @account) do
    if is_nil(TheatreStanding.current_turn(lane["cardMotor"])), do: {:ok, 2}, else: empty()
  end

  defp available(lane, 2, %{"turn" => 2, "savedRooming" => saved}) do
    with %{"reciprocalSuccession" => prior} <- TheatreStanding.current_turn(lane["cardMotor"]),
         %{"turn" => 1, "opening" => 2, "issued" => 1, "remaining" => 1, "receipt" => id} = issue <-
           prior[@account],
         true <-
           is_binary(id) and id == prior["savedRooming"]["pending"] and id != saved["pending"],
         true <-
           Map.take(saved["predecessor"], ~w(turn material revision)) ==
             prior["headTail"]["result"],
         true <-
           lane[@account] ==
             Map.merge(issue, %{
               "pending" => id,
               "term" => prior["revision"],
               "material" => prior["material"]
             }) do
      {:ok, 1}
    else
      _ -> empty()
    end
  end

  defp available(_, _, _), do: empty()
  defp empty, do: {:error, "Insufficient isolated EX-TENT balance."}
end
