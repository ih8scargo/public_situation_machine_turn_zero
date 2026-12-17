defmodule PublicSituationMachineTurnZero.Architecture.ZeroethIssuing do
  @moduledoc "Read the filed same-Needle occurrence back to its signed ordinary ZEROETH locality."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    Bearingings,
    CardMotor,
    CardRelationings,
    CollarRegistration,
    FirstXtLineage,
    FurnishingSurface,
    OrdinaryFraming,
    ProjectioningManifold,
    SameMaterialSource
  }

  def read(cards, holding, owner_scope, resolve) do
    with %{turn: %{"ship" => ^holding, "reciprocalSuccession" => receipt} = turn, binding: active} <-
           SameMaterialSource.read(cards),
         %{"preceding" => preceding, "occasion" => needle_occasion} = needle <-
           receipt["needleFrom"],
         true <- retained_needle?(cards, needle),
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
           computer: inaugural["computerSource"],
           pointer: loading_pointer(active.token),
           seat: CardRelationings.point(inaugural["seat"], chart),
           bearing: Bearingings.zeroeth(chart),
           here: plane(frame["here"], chart),
           monitor: plane(frame["monitor"], chart),
           originating_file: sender,
           current_file: current,
           needle_occasion: needle_occasion,
           opening: opening(cards, turn, active, chart)
         }}
      end)
    else
      _ -> %{}
    end
  end

  def loading_pointer(token), do: FurnishingSurface.digest("prepared-needle-loading:" <> token)

  defp opening(cards, turn, active, chart) do
    receipt = turn["reciprocalSuccession"]
    collar = CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], turn, chart)
    [rooming, _] = String.split(active.pocket, "/pocketing/", parts: 2)

    %{
      phase: AtRestStorybooking.phase(turn),
      rooming: rooming,
      pocket: active.pocket,
      address: active.address,
      material: active.material,
      saved_in: active.turn,
      retained_from: collar && collar["openedAt"],
      receiver: plane(turn["plane"], chart),
      authored_road: active.road["registration"],
      screen_reference:
        Map.take(receipt["opticalPurchase"] || %{}, ~w(monitorDatum bearing pivot)),
      references: collar && Map.take(collar, ~w(xtTowardYt ytToXt ytTowardYt))
    }
  end

  defp retained_needle?(cards, %{
         "occasion" => occasion,
         "appointment" => purchase,
         "source" => source
       })
       when is_integer(occasion) and occasion > 0 do
    with true <- occasion <= cards["sequence"] and cards["needle_from"] == purchase,
         %{
           "operation" => "appoint_needle_from",
           "occasion" => ^occasion,
           "side" => "A",
           "reading" => ^purchase,
           "toward" => %{"ordinal" => ordinal, "needle_from" => ^purchase}
         } = event <- Enum.at(cards["events"], cards["sequence"] - occasion),
         true <- ordinal in 0..9 do
      face = CardMotor.face(ordinal, "A")

      source == Map.take(event, ~w(reference source)) and
        source == %{"reference" => face["id"], "source" => face["source"]}
    else
      _ -> false
    end
  end

  defp retained_needle?(_, _), do: false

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
        file_id: file["id"],
        path: path,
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
