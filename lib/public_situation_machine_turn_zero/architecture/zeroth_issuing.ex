defmodule PublicSituationMachineTurnZero.Architecture.ZerothIssuing do
  @moduledoc "Read the filed same-Needle occurrence back to its signed ordinary ZEROTH locality."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    FirstXtLineage,
    OrdinaryFraming,
    ProjectioningManifold,
    SameMaterialSource
  }

  def read(cards, holding, owner_scope, resolve) do
    with %{turn: %{"ship" => ^holding, "reciprocalSuccession" => receipt} = turn} <-
           SameMaterialSource.read(cards),
         %{"preceding" => preceding, "occasion" => needle_occasion} <- receipt["needleFrom"],
         [prior, ^turn] <- Enum.take(cards["traversaling_purchase"]["turns"], -2),
         ^preceding <- Map.take(prior["reciprocalSuccession"], ~w(turn material revision)),
         %{current: current, predecessor: sender} <-
           files(cards, prior, turn, holding, owner_scope, resolve),
         %{} = inaugural <- FirstXtLineage.issuing_origin(cards, holding) do
      Map.new(~w(A B), fn chart ->
        frame = ProjectioningManifold.reliable()

        {chart,
         %{
           source: "Grounding · authenticated Phoenix Profile and ordinary LiveView",
           inaugural:
             Map.take(inaugural, ~w(seatOccasion confirmation pocket address pocketSource)),
           seat: CardRelationings.point(inaugural["seat"], chart),
           bearing: Bearingings.zeroeth(chart),
           here: plane(frame["here"], chart),
           monitor: plane(frame["monitor"], chart),
           originating_file: sender,
           current_file: current,
           needle_occasion: needle_occasion
         }}
      end)
    else
      _ -> %{}
    end
  end

  defp files(cards, previous, current, holding, owner_scope, resolve) do
    with %{} = sender <- filed(cards, previous, holding, owner_scope, resolve),
         %{} = current <- filed(cards, current, holding, owner_scope, resolve) do
      %{current: current, predecessor: sender}
    end
  end

  defp filed(cards, turn, holding, owner_scope, resolve) do
    receipt = turn["reciprocalSuccession"]

    with %{
           "material" => material,
           "revision" => term,
           "authoredMarks" => %{"source" => %{"descriptor" => file, "path" => path}}
         } <- receipt,
         %{
           "kind" => "groundward-file",
           "holding" => ^holding,
           "ownerScope" => ^owner_scope,
           "descriptor" => ^file,
           "folderPath" => ^path,
           "material" => ^material,
           "authoredRevision" => ^term,
           "acquisition" => %{"turn" => index, "identity" => identity}
         } <- receipt["authoredOrigin"],
         true <- index == turn["index"] and is_binary(identity),
         %{"occasion" => occasion} <- Enum.find(cards["versions"], &(&1["id"] == material)),
         true <- is_integer(occasion) and occasion > 0 and occasion <= cards["sequence"],
         %{"occasion" => ^occasion, "operation" => "surface_open", "side" => "A"} = event <-
           Enum.at(cards["events"], cards["sequence"] - occasion),
         true <- OrdinaryFraming.opening?(cards, turn, event, material),
         {:ok, ^file} <- resolve.(path, file, index) do
      %{
        turn: index,
        occasion: occasion,
        term: term,
        file: Map.take(file, ~w(source revision))
      }
    else
      _ -> nil
    end
  end

  defp plane(frame, chart) do
    point = &CardRelationings.point(&1, chart)
    origin = point.([0, 0, 0])

    %{
      center: point.(frame["center"]),
      basis:
        Enum.map(frame["basis"], fn axis ->
          Enum.zip_with(point.(axis), origin, &Kernel.-/2)
        end),
      corners: Enum.map(frame["corners"], point)
    }
  end
end
