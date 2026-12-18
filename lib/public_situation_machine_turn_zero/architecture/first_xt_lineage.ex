defmodule PublicSituationMachineTurnZero.Architecture.FirstXtLineage do
  @moduledoc """
  Retain the signed inaugural antecedent at the existing File-bound opening.
  This identifies the computational course. The physical Tip attachment
  requires its own ordered source section and signed fold.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    Computatorium,
    EighteenthFiling,
    InauguralComingAboard,
    OrdinaryFraming,
    ResponsiveApproach
  }

  @pocket "rooming:pretend/01/pocketing/02"

  def bind(cards, %{"ship" => holding, "aperture" => @pocket}, receipt) do
    with %{"authoredMarks" => %{"source" => %{"descriptor" => %{"id" => id, "revision" => rev}}}} <-
           receipt,
         true <- is_binary(id) and is_binary(rev),
         %{} = origin <- issuing_origin(cards, holding) do
      Map.put(receipt, "firstXt", %{
        "origin" => origin,
        "occasion" => cards["sequence"] + 1
      })
    else
      _ -> receipt
    end
  end

  def bind(_, _, receipt), do: receipt

  # Called only after the signed File source, current TURN and receiver have
  # been validated by Storybooking.
  def read(cards, %{"ship" => holding, "aperture" => @pocket} = turn, receiver, chart) do
    receipt = turn["reciprocalSuccession"]

    with %{"origin" => saved, "occasion" => occasion} <- receipt["firstXt"],
         ^saved <- issuing_origin(cards, holding),
         %{"operation" => "surface_open"} = event <- event_at(cards, occasion),
         true <- saved["confirmation"] < occasion,
         true <- OrdinaryFraming.opening?(cards, turn, event, receipt["material"]) do
      sign = &CardRelationings.point(&1, chart)

      %{
        seat_occasion: saved["seatOccasion"],
        confirmation: saved["confirmation"],
        first_pocket: saved["pocket"],
        first_address: saved["address"],
        first_xt: Enum.map(saved["cylinderToComputer"], sign),
        zero_to_one: Enum.map(saved["zeroToOne"], sign),
        seat: sign.(saved["seat"]),
        sacral: sign.(saved["sacral"]),
        receiver_occasion: occasion,
        receiver_corners: receiver.corners,
        receiver_inverse: receiver.inverse,
        fold: nil
      }
    else
      _ -> nil
    end
  end

  def read(_, _, _, _), do: nil

  @doc "Read the exact inaugural Seat and Pocketing events for this Holding."
  def issuing_origin(cards, holding) do
    with %{"holding" => ^holding, "evidence" => lock} <- cards["inaugural_coming_aboard"],
         [confirm, taken] <-
           Enum.filter(
             cards["events"],
             &(&1["operation"] in ~w(inaugural_confirm inaugural_seat))
           ),
         %{"occasion" => confirmation, "reading" => ^lock} <- confirm,
         %{
           "occasion" => seat_occasion,
           "reading" => %{"taken" => true, "puffed" => true, "turn" => 0}
         } = taken_event <- taken,
         true <- seat_occasion < confirmation,
         ^confirm <- event_at(cards, confirmation),
         ^taken_event <- event_at(cards, seat_occasion),
         true <- signed_pocket?(lock),
         {:ok, %{"things" => %{"computer" => computer}}} <- EighteenthFiling.fetch() do
      %{
        "seatOccasion" => seat_occasion,
        "confirmation" => confirmation,
        "pocket" => lock["pocket"],
        "address" => lock["address"],
        "pocketSource" => lock["reference"],
        "cylinderToComputer" => [ResponsiveApproach.source()["origin"], computer["point"]],
        "computerSource" => Map.take(computer, ~w(filing registeredAddress)),
        "zeroToOne" => Enum.take(Computatorium.native_world()["fixed"]["zero_one"], 2),
        "seat" => taken["reading"]["seat"],
        "sacral" => taken["reading"]["sacral"]
      }
    else
      _ -> nil
    end
  end

  @doc "Read the ordered owner-local Cushion occasions from the signed inaugural history."
  def cushion_phases(cards) do
    with %{"holding" => holding, "evidence" => %{"door" => door}}
         when is_binary(holding) <- cards["inaugural_coming_aboard"],
         %{"seatOccasion" => first, "confirmation" => confirmed} = origin <-
           issuing_origin(cards, holding) do
      %{
        first_puffing: %{occasion: first, relation: "FROM WITHIN", fitted_footprint: nil},
        second_xt: rooming_selection(cards, door, first, confirmed, origin)
      }
    else
      _ -> nil
    end
  end

  defp rooming_selection(cards, door, first, confirmed, origin) do
    selection =
      Enum.find(cards["events"], fn
        %{"operation" => action, "occasion" => i} when i > first and i < confirmed ->
          action in ~w(inaugural_rooming inaugural_rooming_close)

        _ ->
          false
      end)

    with %{"operation" => "inaugural_rooming", "occasion" => i, "reading" => %{"id" => ^door}} <-
           selection,
         ^selection <- event_at(cards, i) do
      %{
        occasion: i,
        relation: "TOWARD ROOMING FROM HERE",
        door: door,
        confirmed_occasion: confirmed,
        pocket: origin["pocket"],
        address: origin["address"],
        fitted_footprint: nil
      }
    else
      _ -> nil
    end
  end

  defp signed_pocket?(%{"door" => door, "pocket" => pocket, "address" => address} = lock) do
    approach =
      ResponsiveApproach.restore(%{
        yaw: lock["regarding"],
        human_pivot: lock["pivot"],
        seated_plane: lock["monitor"]
      })

    InauguralComingAboard.prospect(door, pocket, address, approach) == {:ok, lock}
  end

  defp signed_pocket?(_), do: false

  defp event_at(%{"sequence" => count, "events" => events}, occasion)
       when is_integer(occasion) and occasion > 0 and occasion <= count do
    case Enum.at(events, count - occasion) do
      %{"occasion" => ^occasion, "side" => "A", "toward" => %{"ordinal" => ordinal}} = event
      when ordinal in 0..9 ->
        face = CardMotor.face(ordinal, "A")
        if event["source"] == face["source"] and event["reference"] == face["id"], do: event

      _ ->
        nil
    end
  end

  defp event_at(_, _), do: nil
end
