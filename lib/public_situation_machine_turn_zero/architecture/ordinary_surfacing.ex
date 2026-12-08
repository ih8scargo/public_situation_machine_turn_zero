defmodule PublicSituationMachineTurnZero.Architecture.OrdinarySurfacing do
  @moduledoc "The directed read alongside the existing ordinary aperture and its exact Return."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    Computatorium,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @authority "87064d73c3117bfad1cab4241f8b56ac51c7b52c"
  @source "c785cd4f95f10d829dca9dc2e544bdff63ffaa86"

  def read(cards, proposal, arrival, middle, resource, face) do
    current = TheatreStanding.current_turn(cards)
    draft = FurnishingSurface.read(cards)
    door = (arrival && arrival.door) || proposal["workingTable"]["door"]
    registered = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == door))
    prospect = (arrival && arrival.prospect) || proposal["opticalPurchase"]
    receiver = (prospect && prospect["pocket"]) || proposal["pocket"]
    axes = Computatorium.axes()
    direction = registered && registered["bearing"]
    census = middle.seventh_reference
    paper = census["table"]
    pinning = get_in(middle.two_arrows, ["head", "prospectivePinning", "point"])
    reference = Computatorium.reference()
    ninth = Computatorium.ninth_join()
    cylinder = ResponsiveApproach.source()["cylinder"]
    [consoling] = Enum.filter(Computatorium.joining_lines(), &(&1.id == "consoling"))
    stations = Map.new(Computatorium.stations(reference), &{&1.id, &1})

    [
      office(
        "approaching",
        "THIS HERE / NEXT APPROACHING LANDINGING",
        "InauguralComingAboard.prospect/4 · responsive-registration.json#/doors",
        "Stand the prepared approach",
        door,
        face,
        %{
          "door" => door,
          "phase" => arrival && arrival.phase,
          "angleDegrees" => direction && Bearingings.signed_angle(axes.out, direction, axes.up),
          "angleFrame" => "native Groundward OUT, about signed UP",
          "doorDirection" => direction,
          "pocket" => receiver,
          "signedRegarding" => prospect && prospect["bearing"],
          "preparedDoor" => InauguralComingAboard.prepared()
        },
        nil,
        if(is_nil(registered), do: "No registered Door angle at this locality.")
      ),
      office(
        "situation",
        "Situationing STAGING",
        "FurnishingSurface.ordinary_proposal/2 · SeventhReference.read/6",
        "Situation through the Crossing with the Bearing held",
        receiver,
        face,
        %{
          "bearing" => proposal["bearing"],
          "bearingSource" => proposal["bearingSource"],
          "aperture" => proposal["apertureOffice"],
          "address" => proposal["address"],
          "cage" => get_in(census, ["prospect", "placement"]),
          "headOffice" => get_in(middle.two_arrows, ["head", "office"]),
          "tailOffice" => get_in(middle.two_arrows, ["tail", "office"]),
          "headStanding" => get_in(middle.two_arrows, ["head", "prospectivePinning", "standing"]),
          "prospectivePinning" => if(pinning, do: CardRelationings.point(pinning, face)),
          "heldTail" => get_in(middle.two_arrows, ["tail", "held"]),
          "closureStanding" => get_in(middle.two_arrows, ["tail", "closure", "standing"]),
          "closureRefusal" => get_in(middle.two_arrows, ["tail", "closure", "refusal"]),
          "reZippering" => get_in(middle.acquired_two_arrows, ["tail", "reZippering"]),
          "tailPurchase" => get_in(middle.head_tail, ["receiving", "signedTailPurchase", face]),
          "tailContact" => get_in(middle.head_tail, ["receiving", "finite", "standing"]),
          "tailRefusal" => get_in(middle.head_tail, ["receiving", "finite", "refusal"]),
          "seamRefusal" => get_in(middle.head_tail, ["seam", "refusal"]),
          "resource" => resource
        },
        nil,
        nil
      ),
      office(
        "fresh",
        "New Material STAGING FOR UP OVER",
        "FurnishingSurface.read/1",
        "Fashion fresh material UP OVER the situated material",
        receiver,
        face,
        %{
          "revision" => proposal["draftDigest"],
          "ready" => String.trim(draft["text"]) != "",
          "prospective" => get_in(census, ["prospect", "status"]),
          "precedingTurn" => proposal["from"],
          "activeTurn" => current && current["index"],
          "acquired" => get_in(census, ["acquired", "turn"])
        },
        nil,
        nil
      ),
      chart(
        "groundward",
        "Groundward cylinder",
        "responsive-registration.json#/cylinder",
        "Groundward access at the Stage Apron",
        "lower-door",
        face,
        [reference.ground, cylinder["threshold"]],
        "Actual local device/application authority remains separately held."
      ),
      office(
        "rr-computer",
        "THIS ONE REAL REAL TERRESTRIAL COMPUTER FROM HERE",
        "Grounding.Resources.folder/2 · navigate/3 · select/3 · read/2",
        "Regard the resource in the originating Groundward scope",
        "Groundward Holding",
        face,
        %{"resource" => resource},
        nil,
        "The REAL PRETEND and PRETEND PRETEND instruments have independent offices."
      ),
      station(stations, "here-square", "Regard HERE before election and WEDGING", face),
      office(
        "ring",
        "HERE Square WEDGING Ring",
        "Computatorium.stations/1 · here-square",
        "Select and release the Ring through its native receiver",
        "HERE Square",
        face,
        %{"here" => CardRelationings.point(stations["here-square"].origin, face)},
        nil,
        "Exact Ring mount and directed receiving/release remain unregistered."
      ),
      office(
        "tunnel",
        "Fashioned Tunnel",
        "Grounding.steering_snapshot/2 · ordinary Road",
        "Read resource, authored revision and signed Cabinet custody together",
        receiver,
        face,
        %{
          "resource" => resource,
          "revision" => proposal["draftDigest"],
          "predecessor" => get_in(census, ["preceding", "turn"]),
          "acquiredTurn" => current && current["index"],
          "filedResource" => get_in(current, ["reciprocalSuccession", "ordinaryResource"])
        },
        nil,
        "The Tunnel resource mount and any material transfer remain held."
      ),
      chart(
        "consoling",
        "Interchanging Consoling Surface",
        consoling.source,
        "Regard FROM DOWN UNDER toward the HERE Square",
        "HERE Square",
        face,
        consoling.points,
        "Native mount and continuous DRAW OUT through Seat WEDGING and LONGHOUSE are open."
      ),
      station(stations, "gallery", "Regard the LONGHOUSE Wall antecedent", face),
      station(stations, "waistband", "Hold the Transverse Bar and its independent handle", face),
      station(
        stations,
        "projectioning-cross",
        "Regard the PINNING toward the stable middle",
        face
      ),
      chart(
        "ninth",
        "NINTH Perch",
        ninth.reference,
        "Regard through its independent optical opening",
        "NINTH",
        face,
        ninth.down_for_regarding,
        "Occupied support and loaded passage are open."
      ),
      office(
        "paper",
        "Paper.js billboard Sheet / Road",
        paper["tableSource"],
        "Fashion UP UPON the Table chart",
        "RE-Surfacing Table",
        face,
        %{"table" => paper["table"], "turn" => proposal["from"]},
        nil,
        "The signed Table comparison has no qualified ordinary billboard mount."
      ),
      station(stations, "stage", "PRETENDING FOR REAL through the ordinary aperture", face),
      station(stations, "understage", "PRETENDING FOR PRETENDING through the Stage Apron", face),
      office(
        "return",
        "Groundward Return",
        "Grounding.SteeringAccount.restore/4",
        "Return with the original source, material and receipt",
        "Groundward Holding",
        face,
        %{"turn" => proposal["from"]},
        nil,
        nil
      )
    ]
  end

  defp station(stations, id, purpose, face) do
    station = Map.fetch!(stations, id)

    chart(
      id,
      station.label,
      station.source,
      purpose,
      station.label,
      face,
      [station.origin, station.point],
      nil
    )
  end

  defp chart(id, name, source, purpose, toward, face, points, refusal) do
    projected = Enum.map(points, &CardRelationings.point(&1, face))
    returned = Enum.map(projected, &CardRelationings.native_point(&1, face))
    residual = Enum.zip_with(returned, points, &norm(sub(&1, &2))) |> Enum.max()

    office(
      id,
      name,
      source,
      purpose,
      toward,
      face,
      %{"home" => hd(points), "hereHere" => hd(projected), "points" => projected},
      %{"points" => returned, "frame" => "native", "maximumResidual" => residual},
      refusal
    )
  end

  defp office(id, name, source, purpose, toward, face, forward, inverse, refusal) do
    {source, revision} = source_reference(source)

    %{
      "id" => id,
      "office" => name,
      "authority" => @authority,
      "source" => source,
      "sourceRevision" => revision,
      "for" => purpose,
      "toward" => toward,
      "fromFrame" => if(inverse, do: "native", else: "local office"),
      "towardFrame" => face,
      "forward" => forward,
      "inverse" => inverse,
      "disposition" => if(refusal, do: "bounded with refusal", else: "read-only"),
      "refusal" => refusal
    }
  end

  defp source_reference(%{"path" => path, "entry" => entry, "revision" => revision}),
    do: {path <> "#/" <> entry, revision}

  defp source_reference(source), do: {source, @source}
end
