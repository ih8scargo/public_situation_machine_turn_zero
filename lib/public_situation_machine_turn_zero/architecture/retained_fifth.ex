defmodule PublicSituationMachineTurnZero.Architecture.RetainedFifth do
  @moduledoc "The signed opening purchase and the preceding authored Head of each ordinary TURN."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    CardMotor,
    CardRelationings,
    CollarRegistration,
    OrdinaryFraming,
    OriginatingStanding,
    TheatreStanding
  }

  def prospective(
        cards,
        %{
          "apertureOffice" => "new",
          "opticalPurchase" => %{"pivot" => pivot, "directedReceiving" => true} = optical
        } = proposal
      )
      when is_number(pivot) and pivot != 0 do
    prior = TheatreStanding.current_turn(cards)

    %{
      "phase" => "prospective",
      "fromHead" => authored_head(prior),
      "receiver" => [proposal["pocket"], proposal["address"]],
      "four" => proposal["plane"]["corners"],
      "regarding" => regarding(optical),
      "pointingable" => pointingable(),
      "fifthPoint" => nil
    }
  end

  def prospective(_, _), do: nil

  def bind(
        %{"authoredHead" => %{}, "authoredMarks" => %{"source" => %{"descriptor" => %{}}}} =
          receipt,
        cards,
        prior,
        turn
      ) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []
    tail = get_in(receipt, ~w(headTail tail point))

    with %{"openedAt" => opened_at} <- get_in(turn, ~w(succession tunnel)),
         {phase, %{} = purchase} <-
           source_purchase(cards, turns, turn, prior, receipt, opened_at),
         true <- phase == "confirmed" or retained_tail?(prior, receipt, purchase) do
      Map.put(receipt, "fifth", %{
        "phase" => phase,
        "purchase" => purchase,
        "fromHead" => authored_head(prior),
        "tail" => tail,
        "pinning" => turn["succession"]["pin"],
        "stitching" => %{
          "occasion" => cards["sequence"] + 1,
          "head" => receipt["authoredHead"],
          "source" => receipt["authoredMarks"]["source"],
          "extent" => get_in(receipt, ~w(authoredMarks cubicalReservation extent)),
          "receiving" => get_in(receipt, ~w(groundwardCoursing receiving)),
          "road" => receipt["road"]["registration"],
          "needleFrom" => get_in(receipt, ~w(needleFrom occasion))
        }
      })
    else
      _ -> receipt
    end
  end

  def bind(receipt, _, _, _), do: receipt

  def read(cards, turn, chart) when chart in ["A", "B"] do
    with %{"reciprocalSuccession" => %{"fifth" => fifth}} <- turn,
         true <- AcquiredTail.valid?(cards, turn) do
      purchase =
        fifth["purchase"]
        |> Map.update!("four", &signed(&1, chart))
        |> Map.update!("cloth", &signed(&1, chart))
        |> Map.update!("xtTowardYt", &signed(&1, chart))
        |> Map.update!("ytTowardYt", &signed(&1, chart))
        |> Map.update!("twoTowardThree", &signed(&1, chart))
        |> Map.update!("openingTail", &CardRelationings.point(&1, chart))
        |> update_in(~w(pointingable origin), &CardRelationings.point(&1, chart))
        |> update_in(~w(pointingable outComparison), &signed(&1, chart))

      %{
        phase: fifth["phase"],
        purchase: purchase,
        from_head: fifth["fromHead"],
        tail: CardRelationings.point(fifth["tail"], chart),
        pinning: CardRelationings.point(fifth["pinning"], chart)
      }
    else
      _ -> nil
    end
  end

  defp source_purchase(cards, turns, %{"index" => opening} = turn, prior, receipt, opening) do
    with %{} = collar <- CollarRegistration.acquired(turns ++ [turn], turn, "A") do
      {"confirmed", purchase(turn, prior, receipt, cards["sequence"] + 1, collar)}
    end
  end

  defp source_purchase(cards, turns, turn, prior, _receipt, opening) do
    with %{"index" => ^opening, "aperture" => aperture, "address" => address} = opened <-
           Enum.find(turns, &(&1["index"] == opening)),
         true <- turn["aperture"] == aperture and turn["address"] == address,
         %{"occasion" => occasion} <- opening_event(cards, opened),
         %{} = collar <- CollarRegistration.acquired(turns, opened, "A") do
      at_opening = opened["reciprocalSuccession"]
      predecessor = Enum.at(turns, opening - 2)
      retained = get_in(prior, ~w(reciprocalSuccession fifth purchase))

      recovered =
        purchase(opened, if(opening > 1, do: predecessor), at_opening, occasion, collar)

      if is_nil(retained) or retained == recovered, do: {"retained", recovered}
    end
  end

  defp purchase(opened, prior, receipt, occasion, collar) do
    %{
      "opening" => opened["index"],
      "establishedAt" => occasion,
      "openingMaterial" => Map.take(receipt, ~w(turn material revision)),
      "openingHead" => receipt["authoredHead"],
      "fromHead" => authored_head(prior),
      "inaugural" => if(is_nil(prior), do: get_in(receipt, ~w(firstXt origin))),
      "receiver" => [opened["aperture"], opened["address"]],
      "four" => opened["plane"]["corners"],
      "cloth" => collar["cupToCollar"]["transported"],
      "clothSource" => collar["cupToCollar"]["sailclothSource"],
      "openingTail" => collar["pinning"]["terminal"],
      "xtTowardYt" => collar["xtTowardYt"],
      "ytTowardYt" => collar["ytTowardYt"],
      "twoTowardThree" => collar["crossing"]["twoTowardThree"],
      "regarding" => regarding(receipt["opticalPurchase"]),
      "pointingable" => pointingable(),
      "fifthPoint" => nil
    }
  end

  defp opening_event(cards, turn) do
    material = turn["reciprocalSuccession"]["material"]

    with true <- AcquiredTail.filed?(cards, turn),
         %{"occasion" => n} when is_integer(n) and n > 0 <-
           Enum.find(cards["versions"], &(&1["id"] == material)),
         true <- n <= cards["sequence"],
         %{
           "occasion" => ^n,
           "operation" => "surface_open",
           "side" => "A",
           "toward" => %{"ordinal" => ordinal}
         } = event <-
           Enum.at(cards["events"], cards["sequence"] - n),
         true <- ordinal in 0..9,
         face = CardMotor.face(ordinal, "A"),
         true <- event["source"] == face["source"] and event["reference"] == face["id"],
         true <- OrdinaryFraming.opening?(cards, turn, event, material) do
      event
    else
      _ -> nil
    end
  end

  defp authored_head(turn) do
    receipt = turn && turn["reciprocalSuccession"]

    with %{"identity" => id, "material" => material, "revision" => term} = head <-
           get_in(receipt, ["authoredHead"]),
         %{"material" => ^material, "revision" => ^term, "turn" => index} <- receipt,
         [%{"address" => 1, "identity" => ^id} | _] <- receipt["authoredMarks"]["marks"] do
      Map.put(head, "turn", index)
    else
      _ -> nil
    end
  end

  defp retained_tail?(prior, receipt, purchase) do
    tail = purchase["openingTail"]
    registration = get_in(receipt, ~w(headTail tail))

    registration == get_in(prior, ~w(reciprocalSuccession headTail tail)) and
      tail == registration["point"] and tail == receipt["pinning"]
  end

  defp pointingable do
    OriginatingStanding.read()["pointing"] |> Map.take(~w(source origin outComparison extent))
  end

  defp regarding(optical) when is_map(optical),
    do: Map.take(optical, ~w(source pivot target bearing invariantCamera))

  defp regarding(_), do: nil

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
