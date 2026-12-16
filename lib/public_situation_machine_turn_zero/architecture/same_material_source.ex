defmodule PublicSituationMachineTurnZero.Architecture.SameMaterialSource do
  @moduledoc "An ordered /02 File reservation, independent of physical Road length or a mounted sleeve."
  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    CardRelationings,
    FurnishingSurface,
    OperativeStringing,
    HeadTailRegistration,
    TheatreStanding
  }

  @pocket "rooming:pretend/01/pocketing/02"

  # The existing digest is the TERM. The additional seal includes identities
  # because an equal-count edit or a repeated grapheme can keep the same span.
  def reserve(
        %{
          "source" => %{"descriptor" => %{"id" => id, "revision" => file}, "path" => path},
          "region" => %{"pocket" => @pocket},
          "revision" => term,
          "marks" => marks,
          "count" => count
        } = ledger
      )
      when is_binary(id) and is_binary(file) and is_list(path) and is_list(marks) and count > 0 do
    if length(marks) == count and
         Enum.all?(Enum.with_index(marks, 1), fn
           {%{"address" => i, "cumulativeCount" => i, "identity" => key, "mark" => ch}, i}
           when is_binary(key) and is_binary(ch) ->
             String.length(ch) == 1

           _ ->
             false
         end) and length(Enum.uniq_by(marks, & &1["identity"])) == count and
         FurnishingSurface.digest(Enum.map_join(marks, & &1["mark"])) == term do
      %{
        unit: "CUBICAL",
        extent: count,
        digest: seal(Map.take(ledger, ~w(region source revision marks)))
      }
    end
  end

  def reserve(_), do: nil

  def reservation_fields(r), do: %{"unit" => r.unit, "extent" => r.extent, "digest" => r.digest}
  defp seal(data), do: FurnishingSurface.digest(:erlang.term_to_binary(data, [:deterministic]))

  def read(cards) do
    with %{
           "index" => index,
           "preceding" => prior,
           "aperture" => @pocket,
           "address" => address,
           "reciprocalSuccession" => receipt
         } = turn <- TheatreStanding.current_turn(cards),
         true <- retained_phase?(cards, turn),
         true <- AcquiredTail.valid?(cards, turn),
         %{"id" => material} <- cards["piece"],
         %{
           "turn" => ^index,
           "aperture" => @pocket,
           "material" => ^material,
           "revision" => term,
           "authoredMarks" => ledger,
           "groundwardCoursing" => %{"weaving" => weaving},
           "stringingCustody" => custody,
           "road" => road,
           "headTail" => head_tail
         } <- receipt,
         %{extent: count} = reservation <- reserve(ledger),
         true <- valid_reservation?(ledger, reservation),
         true <-
           receipt["groundwardCoursing"]["pointer"]["cubicalReservation"] ==
             ledger["cubicalReservation"],
         %{
           "region" => %{"turn" => ^prior} = region,
           "source" => source,
           "revision" => ^term,
           "marks" => marks
         } <- ledger,
         true <- region["holding"] == turn["ship"] and prior + 1 == index,
         %{"authoredSource" => ^source, "term" => ^term, "turn" => ^index, "pocket" => @pocket} <-
           custody,
         %{"material" => ^material, "turn" => ^index, "revision" => ^term} = result <-
           head_tail["result"],
         true <- custody["result"] == result,
         expected <-
           OperativeStringing.read(
             %{"draftDigest" => term, "pocket" => @pocket},
             road,
             head_tail,
             source
           ),
         true <- custody == expected or custody == persisted(expected),
         true <-
           receipt["pinning"] == turn["succession"]["pin"] and
             receipt["bearing"] == turn["bearing"],
         true <- receipt["faceA"] == turn["plane"]["corners"],
         true <- receipt["faceB"] == Enum.map(receipt["faceA"], &CardRelationings.point(&1, "B")),
         true <- head_tail["acquisition"] == "qualified computational",
         true <-
           head_tail["receiving"]["address"] == address and
             head_tail["receiving"]["pocket"] == @pocket,
         %{
           "pocket" => @pocket,
           "address" => ^address,
           "predecessor" => ^prior,
           "turn" => ^index,
           "material" => ^material,
           "file" => %{
             "authoredRevision" => ^term,
             "entries" => entries,
             "file" => file,
             "folder" => folder
           }
         } <- weaving,
         true <-
           source["path"] == folder and
             file == Map.take(source["descriptor"], ~w(id label source revision)),
         true <- entries == Enum.map(marks, &Map.take(&1, ~w(identity address))),
         true <- ledger["reservedMarkAddresses"] == Enum.to_list(1..count),
         true <-
           ledger["priorMaterial"] == receipt["predecessor"] and
             region["predecessor"] == receipt["predecessor"]["material"],
         true <-
           road["registration"] ==
             FurnishingSurface.digest(:erlang.term_to_binary(Map.delete(road, "registration"))),
         true <- road["receivingFrame"] == head_tail["receiving"]["frame"],
         true <- head_tail["head"]["draftRevision"] == term and head_tail["nextTurn"] == index,
         true <- ledger["road"] == Map.take(road, ~w(registration interval developed)),
         true <- road["receivingAddress"] == [@pocket, address],
         true <- head_tail["receiving"]["frame"] == Map.take(turn["plane"], ~w(center basis)),
         true <- head_tail["tail"]["point"] == turn["plane"]["center"],
         %{} = frame <- HeadTailRegistration.acquired(turn, "A") do
      binding = %{
        turn: index,
        term: term,
        pocket: @pocket,
        address: address,
        material: material,
        predecessor: prior,
        file: Map.take(file, ~w(id revision)),
        folder: folder,
        reservation: reservation,
        road: ledger["road"]
      }

      %{
        binding:
          Map.put(
            binding,
            :token,
            seal(
              {binding, receipt["tailLink"], turn["plane"], turn["ship"], turn["deformation"],
               receipt["predecessor"], receipt["priorEyeToTail"], receipt["pinning"],
               receipt["conJointing"]["weave"], get_in(cards, ["native", "A"])}
            )
          ),
        frame: frame,
        turn: turn,
        marks: marks
      }
    else
      _ -> nil
    end
  end

  # The live ClosingFraming SIXTH faces have atom keys. Grounding persists
  # them as JSON. Compare the complete expected receipt in either native
  # representation, without casting any input keys to atoms.
  defp retained_phase?(cards, %{"succession" => %{"office" => "retained-tunnel"}} = turn) do
    case Enum.take(cards["traversaling_purchase"]["turns"], -2) do
      [prior, ^turn] ->
        prior["index"] == turn["preceding"] and prior["deformation"] == turn["deformation"] and
          prior["plane"] == turn["plane"] and prior["regarding"] == turn["regarding"]

      _ ->
        false
    end
  end

  defp retained_phase?(_, _), do: true

  defp persisted(expected), do: expected |> Jason.encode!() |> Jason.decode!()

  # Earlier exact receipts are readable without rewriting their historical ledger.
  defp valid_reservation?(%{"cubicalReservation" => stored} = ledger, reservation) do
    stored == reservation_fields(reservation) and
      ledger["markDerivedExtent"] == reservation.extent and ledger["extentPerMark"] == 1
  end

  defp valid_reservation?(ledger, _),
    do: is_nil(ledger["markDerivedExtent"]) and is_nil(ledger["extentPerMark"])
end
