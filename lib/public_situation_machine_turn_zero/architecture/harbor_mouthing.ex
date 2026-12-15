defmodule PublicSituationMachineTurnZero.Architecture.HarborMouthing do
  @moduledoc "The Observationing Harbor's local Correspondencing appointment in the signed Card Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    SeatEqualization,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, unit: 1]

  @atlas Path.expand(
           "../../../docs/architecture/inspectioning/machine-atlas/third/measurements.json",
           __DIR__
         )
  @external_resource @atlas
  @survey File.read!(@atlas) |> Jason.decode!()
  @inlet get_in(@survey, ["reinspection", "localities", Access.at(15)])
  @source "machine-atlas/third/measurements.json#/reinspection/localities/15"
  @operation "appoint_harbor_mouthing"
  @pinning "reappoint_harbor_tail"

  def candidate(cards, operation \\ @operation) do
    course = TraversalingPurchase.course(cards)
    turn = TraversalingPurchase.current(course)

    with true <- FurnishingSurface.ordinary?(cards) && SeatEqualization.read(cards)["taken"],
         %{"index" => index, "succession" => %{"pin" => from}} when index > 0 <- turn,
         %{
           "id" => material,
           "text" => text,
           "ordinaryTable" => %{"door" => door},
           "furnishing" => %{"turn" => ^index}
         } = piece <- cards["piece"],
         %{} = native <- get_in(cards, ["native", "A"]),
         ^door <- native[:locality] || native["locality"],
         true <- allowed?(cards, material, operation) do
      %{
        "holding" => course["ship"],
        "material" => material,
        "digest" => FurnishingSurface.digest(text),
        "turn" => index,
        "aperture" => turn["aperture"],
        "courseAddress" => get_in(turn, ["anchored", "index"]),
        "needlePurchase" => %{"from" => from, "toward" => ConstitutionalAlignment.terminal(turn)},
        "purchaseDegrees" => turn["bearing"],
        "head" => piece["head"],
        "standingExtent" => CollarRegistration.standing_extent(piece, "A")
      }
    else
      _ -> nil
    end
  end

  def appoint(cards, %{"holding" => holding, "material" => material, "cabinet_entry" => entry}) do
    with %{"holding" => ^holding, "material" => ^material, "digest" => digest, "turn" => turn} =
           selected <- candidate(cards),
         %{
           "holding" => ^holding,
           "material" => ^material,
           "textDigest" => ^digest,
           "turn" => ^turn
         } <-
           entry do
      reading =
        Map.merge(selected, %{
          "file" => Map.take(entry, ~w(reference digest)),
          "towardHolding" => entry["towardHolding"],
          "office" => "FOR CORRESPONDENCING",
          "outing" => "requires a separate Human election",
          "receipt" => nil
        })

      {:ok, cards, "Observationing Harbor · Mouthing", reading}
    else
      _ -> {:error, "Point out the exact verified Groundward material from its acquired Seat."}
    end
  end

  def appoint(_, _),
    do: {:error, "Recover the exact acquired material and its verified Groundward File."}

  def reappoint_tail(cards, %{"holding" => holding, "material" => material, "degrees" => value})
      when is_binary(value) and byte_size(value) <= 20 do
    course = TraversalingPurchase.course(cards)
    turn = TraversalingPurchase.current(course)

    with %{"holding" => ^holding, "material" => ^material, "turn" => index} <-
           candidate(cards, @pinning),
         {degrees, ""} <- Float.parse(value),
         true <- degrees >= -180 && degrees <= 180,
         %{
           "ytTowardYt" => [from, toward] = tail,
           "cupToCollar" => %{"collarBasis" => [axis_at_rest | _]}
         } <- CollarRegistration.acquired(course["turns"], turn, "A") do
      radians = degrees * :math.pi() / 180
      axis = unit(sub(toward, from))

      twist = RoomRibbon.rotate(axis_at_rest, axis, radians)

      {:ok, cards, "RE-PINNING the interim interim Tail FOR Regarding",
       %{
         "material" => material,
         "turn" => index,
         "degrees" => degrees,
         "bearing" => "YT TOWARD YT FROM THERE",
         "tail" => tail,
         "referenceDirection" => axis_at_rest,
         "appointedDirection" => twist
       }}
    else
      _ ->
        {:error,
         "Appoint a signed Tail twist from −180° to +180° for this exact Mouthing material."}
    end
  end

  def reappoint_tail(_, _), do: {:error, "Recover the exact appointed Tail and its signed angle."}

  def read(cards, face) do
    appointment = Enum.find(cards["events"], &(&1["operation"] == @operation))
    material = appointment && appointment["reading"]["material"]
    pinning = elected(cards, material, @pinning)

    %{
      "face" => face,
      "source" => @source,
      "inlet" => CardRelationings.point(@inlet["point"], face),
      "eighthPhase" => CardThreshold.source()["seam"]["eighth"],
      "appointment" => appointment && appointment["reading"],
      "occasion" => appointment && appointment["occasion"],
      "regardedNeedle" => projected_needle(appointment, face),
      "tailPinning" => project_tail(pinning && pinning["reading"], face)
    }
  end

  def inlet_mark do
    # The survey compares an approach from the Steering Wheel.
    {@source, hd(@inlet["course"]), @inlet["point"]}
  end

  def inlet_direction do
    [approach, inlet] = Enum.take(@inlet["course"], -2)
    unit(sub(inlet, approach))
  end

  def filed_appointment(cards, entry) do
    case filed_event(cards, entry) do
      nil -> nil
      event -> event["reading"]
    end
  end

  def filed_event(cards, entry) do
    expected_file = Map.take(entry, ~w(reference digest))

    Enum.find(cards["events"] || [], fn
      %{"operation" => @operation, "reading" => %{"file" => ^expected_file} = reading} ->
        reading["material"] == entry["material"] && reading["turn"] == entry["turn"] &&
          reading["holding"] == entry["holding"]

      _ ->
        false
    end)
  end

  @doc "Read a filed local appointment in its retained signed TURN."
  def observation(cards, entry, event, face) when face in ["A", "B"] do
    course = TraversalingPurchase.course(cards)
    current = TraversalingPurchase.current(course)
    appointment = event["reading"]
    needle = appointment["needlePurchase"]

    with %{"index" => present} <- current,
         %{
           "index" => observed,
           "aperture" => aperture,
           "address" => address,
           "plane" => plane,
           "reciprocalSuccession" => %{"revision" => revision} = receipt
         } = turn <-
           Enum.find(course["turns"], &(&1["index"] == entry["turn"])),
         true <- observed <= present and aperture == appointment["aperture"],
         true <- receipt["material"] == entry["material"],
         true <- turn["succession"]["pin"] == needle["from"],
         true <- ConstitutionalAlignment.terminal(turn) == needle["toward"] do
      project = &CardRelationings.point(&1, face)
      collar = CollarRegistration.acquired(course["turns"], turn, face)
      road = FurnishingSurface.acquired_road(turn) || %{}
      groundward = receipt["groundwardCoursing"] || %{}

      {:ok,
       %{
         "file" => Map.take(entry, ~w(reference digest authoredOrigin)),
         "currentTurn" => present,
         "observedTurn" => observed,
         "phase" =>
           if(observed == present, do: "Present observation", else: "Retained observation"),
         "occasion" => event["occasion"],
         "material" => entry["material"],
         "term" => revision,
         "frame" => %{"chart" => face, "pocket" => aperture, "address" => address},
         "office" => appointment["office"],
         "inletSource" => @source,
         "inlet" => project.(@inlet["point"]),
         "outerPhase" => CardThreshold.source()["seam"]["eighth"],
         "needle" => projected_needle(event, face),
         "purchaseDegrees" => appointment["purchaseDegrees"],
         "tailPinning" => project_tail(elected(cards, entry["material"], @pinning), face),
         "secondXT" => %{
           "source" => "Acquired TURN · elected finite Pocketing polygon",
           "corners" => Enum.map(plane["corners"], project),
           "nativeCorners" => plane["corners"]
         },
         "secondYT" => %{
           "reference" => collar["ytTowardYt"],
           "source" => "CollarRegistration.acquired/3 · retained YT reference",
           "contact" => nil,
           "status" => "The distinct same-pose directed WEDGING contact is YELLOW."
         },
         "road" => Map.take(road, ~w(registration interval developed chord receivingAddress)),
         "inscription" => Map.take(receipt["authoredMarks"] || %{}, ~w(count digest revision)),
         "pointer" => groundward["pointer"],
         "fileToSegmentationingPinning" =>
           get_in(groundward, ["weaving", "file", "fittedSegmentPinning"]),
         "netting" => nil,
         "lanterning" => nil,
         "outerEncounter" => %{
           "phase" => "Filed Mouthing",
           "file" => entry["reference"],
           "term" => revision,
           "turn" => observed,
           "occasion" => event["occasion"],
           "required" => [
             "evaluated Observationary Netting",
             "Lanterning Bug activation",
             "Bell receipt"
           ],
           "limit" => "Joined outer EIGHTH Observationing is unavailable for this filed TURN."
         }
       }}
    else
      _ -> {:error, "The filed appointment has no matching retained signed TURN."}
    end
  end

  defp allowed?(cards, material, @operation) do
    is_nil(get_in(elected(cards, material, @operation), ["reading", "towardHolding"]))
  end

  defp allowed?(cards, material, @pinning), do: !is_nil(elected(cards, material, @operation))

  defp elected(cards, material, operation) do
    Enum.find(cards["events"], fn event ->
      event["operation"] == operation && get_in(event, ["reading", "material"]) == material
    end)
  end

  defp project_tail(nil, _), do: nil

  defp project_tail(
         %{"reading" => %{"tail" => tail, "appointedDirection" => direction} = reading} = event,
         face
       ) do
    project = &CardRelationings.point(&1, face)

    Map.merge(reading, %{
      "occasion" => event["occasion"],
      "regardedTail" => Enum.map(tail, project),
      "regardedDirection" => sub(project.(direction), project.([0, 0, 0]))
    })
  end

  defp projected_needle(nil, _face), do: nil

  defp projected_needle(appointment, face) do
    Map.new(appointment["reading"]["needlePurchase"], fn {end_point, point} ->
      {end_point, CardRelationings.point(point, face)}
    end)
  end
end
