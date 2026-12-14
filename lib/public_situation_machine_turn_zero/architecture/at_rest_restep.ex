defmodule PublicSituationMachineTurnZero.Architecture.AtRestRestep do
  @moduledoc "The ordinary material Cross LOCK and its one deliberate signed Monitor sweep."

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    TerminalBearinging,
    TheatreStanding
  }

  @held "Consequential RE-STEPPING is HELD at this Appliance. The elected Cross remains prospective."
  @stale "Recover the current signed Cross LOCK on the originating Face."

  def synthetic? do
    launch = Application.get_env(:public_situation_machine_turn_zero, :private_machine, [])
    database = Repo.config()[:database]

    launch[:synthetic_restep] == true && is_binary(database) &&
      String.starts_with?(database, "psm_thirtieth_restep_") && launch[:database] == database
  end

  def upper_sweep?(from, toward),
    do:
      InauguralComingAboard.upper_rooming_origin?(from) &&
        InauguralComingAboard.downward?(from, toward)

  def lock(owner, cards, holding) do
    with {:ok, _} <- eligibility(cards, holding),
         {:ok, staged} <-
           Grounding.card_event(
             owner,
             :ft,
             "ordinary_square",
             %{
               "index" => 3,
               "expected_holding" => holding,
               "expected_sequence" => cards["sequence"]
             },
             cards
           ),
         {:ok, prospect} <- eligibility(staged, holding),
         true <- FurnishingSurface.ordinary_ready?(staged, prospect) do
      {:ok, %{token: Ecto.UUID.generate(), command: command(staged, holding, prospect)}}
    else
      {:error, _} = error -> error
      _ -> {:error, "The signed authored prospect has no eligible material approach."}
    end
  end

  def sweep(owner, cards, holding, %{token: token, command: held}, %{
        "token" => token,
        "face" => "A",
        "from" => from,
        "toward" => toward
      }) do
    if upper_sweep?(from, toward) do
      with {:ok, prospect} <- eligibility(cards, holding),
           ^held <- command(cards, holding, prospect),
           :ok <- released() do
        Grounding.card_event(owner, :ft, "surface_open", held, cards)
      else
        {:error, _} = error -> error
        _ -> {:error, @stale}
      end
    else
      {:error, "Sweep TOWARD HERE, downward from the top of the Monitor."}
    end
  end

  def sweep(_, _, _, _, _), do: {:error, @stale}

  def read(cards, holding, local) do
    turn = TheatreStanding.current_turn(cards)
    receipt = turn && turn["reciprocalSuccession"]

    {prepared, token} =
      case eligibility(cards, holding) do
        {:ok, plan} ->
          road = FurnishingSurface.road_registration(plan)
          string = HeadTailRegistration.read(plan, road, turn)

          token =
            if local && local.command == command(cards, holding, plan), do: local.token

          {%{
             pocket: plan["pocket"],
             address: plan["address"],
             preceding: plan["from"],
             draft_revision: plan["draftDigest"],
             documented_source: FurnishingSurface.read(cards)["draftSource"],
             plane: Map.take(plan["plane"], ~w(center basis corners)),
             head: string["head"],
             tail: string["tail"],
             reservation: Map.take(road, ~w(registration interval developed))
           }, token}

        _ ->
          {nil, nil}
      end

    %{
      prepared: prepared,
      token: token,
      acquired:
        if(is_map(receipt),
          do: %{
            turn: turn["index"],
            pocket: turn["aperture"],
            address: turn["address"],
            plane: Map.take(turn["plane"] || %{}, ~w(center basis corners)),
            material: receipt["material"],
            draft_revision: receipt["revision"],
            authored_origin: receipt["authoredOrigin"],
            tail: get_in(receipt, ["headTail", "tail"]),
            pointingable: get_in(receipt, ["needles", "toward"]),
            transport: TerminalBearinging.read(cards),
            reservation: Map.take(receipt["road"] || %{}, ~w(registration interval developed))
          }
        ),
      isolated: synthetic?()
    }
  end

  defp eligibility(cards, holding) do
    %{first: first, successor: successor} = AtRestNativeIII.locative_receipts(cards)

    with %{holding: ^holding} <- first,
         true <- is_binary(holding),
         %{"draftSource" => %{}, "text" => text} <- FurnishingSurface.read(cards),
         true <- String.trim(text) != "",
         %{"authoringFrame" => %{}} = prospect <- FurnishingSurface.ordinary_proposal(cards),
         true <- same_pocket?(first, successor, prospect) do
      {:ok, prospect}
    else
      _ -> {:error, "Recover the exact authored File and elected same-Pocketing prospect."}
    end
  end

  defp same_pocket?(first, nil, prospect),
    do: first.pocket == prospect["pocket"] && first.address == prospect["address"]

  defp same_pocket?(_first, successor, prospect),
    do: successor["source"] == prospect["pocket"] && successor["address"] == prospect["address"]

  defp command(cards, holding, prospect) do
    %{
      "token" => FurnishingSurface.token(cards, prospect),
      "expected_holding" => holding,
      "expected_sequence" => cards["sequence"],
      "ordinary_source" => FurnishingSurface.read(cards)["draftSource"]
    }
  end

  defp released, do: if(synthetic?(), do: :ok, else: {:error, @held})
end
