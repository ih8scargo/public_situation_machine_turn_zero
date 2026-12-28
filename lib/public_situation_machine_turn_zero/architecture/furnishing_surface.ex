defmodule PublicSituationMachineTurnZero.Architecture.FurnishingSurface do
  @moduledoc "Signed Table particularization, reciprocal Regarding and the retained PRETEND resolution."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AuthoredMarkAddresses,
    AuthoredPlacement,
    Bearingings,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedPassage,
    ClaspedSections,
    ConjointDiorama,
    Computatorium,
    EmbodiedRegarding,
    InscriptionResolution,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    SeatEqualization,
    SheetAugmentation,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @body_path Path.expand(
               "../../../docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json",
               __DIR__
             )
  @external_resource @body_path
  @body File.read!(@body_path) |> Jason.decode!() |> Map.fetch!("landmarks")
  @axes ~w(out up across)
  @pairs ~w(out-up up-across across-out)
  @squares [
    {"ONE", "CLASPING", "#8393A7"},
    {"TWO", "UN-CLASPING", "#D3A348"},
    {"THREE", "RE-STEPPING", "#3989E8"},
    {"FOUR", "Reciprocal Bearing", "#36A77B"}
  ]
  @occasions %{
    "ninth" => "FROM NINTH AWAY FROM TWO TOWARD ZERO",
    "two" => "FROM TWO TOWARD THREE AT FOUR"
  }

  def squares, do: @squares

  def appointed_posture(office) when office in ["CLASPING", "CLASPED"], do: "RE-CLASPING"
  def appointed_posture(office), do: office

  def read(cards) do
    saved = cards["furnishing_surface"] || %{}

    Map.merge(
      %{
        "text" => "",
        "square" => 0,
        "pair" => "out-up",
        "order" => "up-out",
        "out" => 0,
        "up" => 0,
        "across" => 0,
        "step" => 2,
        "pivot" => 0
      },
      saved
    )
  end

  def eligible?(cards, holding) do
    ConjointDiorama.available?(cards) && is_binary(holding) &&
      TraversalingPurchase.course(cards)["ship"] == holding
  end

  def ordinary?(cards), do: is_map(cards) && cards["developed_pretend"] != true

  def ordinary_table(cards \\ %{}) do
    door =
      get_in(cards, ["rooming", "door"]) ||
        get_in(InauguralComingAboard.elected_rooming(cards), ["id"]) || "ROOMING/01"

    room = ResponsiveApproach.rooming(door)

    room
    |> Map.take(
      ~w(source threshold thresholdSource floor floorSource bearing table tablePath tableSource)
    )
    |> Map.merge(%{
      "door" => door,
      "sourceTable" => TheatreStanding.referent("table"),
      "reciprocal" => CardRelationings.point(room["table"], "B")
    })
  end

  def ordinary_draft(cards, %{"text" => text, "turn" => turn} = data)
      when is_binary(text) and byte_size(text) <= 4096 do
    if ordinary?(cards) && at_working_table?(cards, ordinary_table(cards)["door"]) &&
         to_string(SeatEqualization.read(cards)["turn"]) == turn &&
         (is_nil(data["expected_occasion"]) ||
            ordinary_occasion(cards) == data["expected_occasion"]) do
      state = read(cards)
      square = if state["text"] == "" && text != "", do: 1, else: state["square"]

      next =
        state
        |> Map.put("text", text)
        |> Map.put("square", square)
        |> Map.put_new_lazy("workingTable", fn -> ordinary_table(cards) end)
        |> bind_ordinary_draft(cards, state["text"])
        |> bind_draft_source(data)

      ledger =
        AuthoredMarkAddresses.revise(
          text,
          state["authoredMarks"],
          next["draftRegion"],
          next["draftSource"]
        )

      ledger = order_revision(ledger, state["authoredMarks"], text)
      furnished = store(cards, Map.put(next, "authoredMarks", ledger))

      furnished =
        if get_in(cards, ["inaugural_coming_aboard", "phase"]) == "confirmed" &&
             semantical?(text),
           do:
             update_in(furnished, ["inaugural_coming_aboard"], fn standing ->
               standing
               |> Map.put("authored", true)
               |> Map.put_new("firstHead", %{
                 "character" => String.first(text),
                 "revision" => digest(text)
               })
             end),
           else: furnished

      {:ok, furnished}
    else
      {:error, "Return to the exact working Table and material TURN."}
    end
  end

  def ordinary_draft(_, _),
    do: {:error, "Furnish a String within the existing 4096-byte Staging extent."}

  # Keep one bounded chain of accepted changes in this authored occurrence.
  # A revision is neither an aperture timestamp nor a new TURN.
  defp order_revision(ledger, prior, text) do
    if semantical?(text) and is_map(ledger["region"]) and is_map(ledger["source"]) do
      same = prior && prior["region"] == ledger["region"] && prior["source"] == ledger["source"]
      previous = same && prior["termOrder"]

      order =
        if previous && prior["revision"] == ledger["revision"] do
          previous
        else
          count = if previous, do: previous["count"] + 1, else: 1
          chain = {ledger["region"], ledger["source"], previous || nil, ledger["revision"]}
          %{"count" => count, "digest" => digest(:erlang.term_to_binary(chain, [:deterministic]))}
        end

      Map.put(ledger, "termOrder", order)
    else
      ledger
    end
  end

  defp bind_draft_source(%{"text" => text} = state, data) do
    cond do
      not semantical?(text) -> Map.delete(state, "draftSource")
      is_map(data["draft_source"]) -> Map.put(state, "draftSource", data["draft_source"])
      true -> state
    end
  end

  defp bind_ordinary_draft(%{"text" => text} = state, _, text), do: state

  defp bind_ordinary_draft(state, cards, previous_text) do
    turn = TheatreStanding.current_turn(cards)
    from = (turn && turn["index"]) || 0
    revision = digest(state["text"])
    prospect = matching_prospect(state["prospect"], from, digest(previous_text))
    held_pocket = get_in(cards, ["pocket", "key"]) || hd(CardThreshold.source()["pockets"])["key"]
    pocket = (prospect && prospect["pocket"]) || held_pocket
    region = ordinary_region(cards, from, pocket)
    previous_region = draft_region(state, region, held_pocket)

    authored_here =
      semantical?(state["text"]) &&
        ((semantical?(previous_text) && previous_region == region) ||
           String.trim(state["text"]) != String.trim(previous_text))

    state
    |> Map.put("prospect", prospect && Map.put(prospect, "revision", revision))
    |> Map.put("draftRegion", if(authored_here, do: region))
    |> Map.delete("interpolation")
  end

  defp semantical?(text), do: String.trim(text) != ""

  def ordinary_image(cards, %{"revision" => digest, "image_digest" => image_digest})
      when is_binary(digest) and is_binary(image_digest) do
    state = read(cards)

    if cards["ordinary_aboard"] && digest(state["text"]) == digest &&
         Regex.match?(~r/\A[0-9a-f]{64}\z/, image_digest) do
      appointed = %{
        "digest" => image_digest,
        "revision" => digest,
        "office" => "Local Camera Appointmenting"
      }

      {:ok, store(cards, Map.put(state, "image", appointed))}
    else
      {:error, "Recover the exact authored String before appointing an image."}
    end
  end

  def ordinary_image(_, _), do: {:error, "An image Appointmenting requires a current String."}

  def writing_reference do
    reliable = ProjectioningManifold.reliable()
    center = CivicInstrument.source()["cross"]["point"]
    xt = reliable["guide"]["axis"]
    offset = scale(xt, -reliable["monitor"]["extent"] / 2)

    %{
      "source" =>
        "civic-registration.json#/cross · ProjectioningManifold.reliable/0 · monitor XT",
      "center" => center,
      "from" => add(center, offset),
      "translation" => offset,
      "signedXT" => xt
    }
  end

  def ordinary_square(cards, index, bearing \\ nil)

  def ordinary_square(cards, index, bearing) when index in 0..3 do
    if ordinary?(cards) do
      surface = %{read(cards) | "square" => index}

      elected =
        if index == 3 && cards["ordinary_aboard"] && is_number(bearing) && abs(bearing) <= 180 do
          %{"bearing" => bearing, "revision" => digest(surface["text"])}
        end

      stored(cards, Map.put(surface, "fourElection", elected), "Square election FOR Regarding")
    else
      {:error, "Regard the Square through its signed Sheet."}
    end
  end

  def ordinary_square(_, _, _), do: {:error, "Elect one of the FOUR Squares."}

  def ordinary_occasion(cards) do
    surface = read(cards)
    turn = SeatEqualization.read(cards)["turn"]

    value =
      {turn, cards["sequence"], get_in(cards, ["piece", "id"]), digest(surface["text"]),
       surface["prospect"], surface["regardings"], surface["clasp"], surface["draftRegion"],
       surface["interpolation"], surface["draftSource"]}

    :crypto.hash(:sha256, :erlang.term_to_binary(value)) |> Base.url_encode64(padding: false)
  end

  def ordinary_regarding(cards, %{"occasion" => occasion, "action" => action} = data) do
    surface = read(cards)
    proposal = ordinary_proposal(cards)

    if ordinary?(cards) && cards["ordinary_aboard"] &&
         SeatEqualization.read(cards)["taken"] &&
         at_working_table?(cards, proposal["workingTable"]["door"]) &&
         ordinary_occasion(cards) == occasion do
      regard(cards, surface, proposal, action, data)
    else
      {:error, "Recover the exact ordinary TURN and current signed Regarding occasion."}
    end
  end

  def ordinary_regarding(_, _), do: {:error, "Select the current Regarding occasion."}

  defp regard(cards, surface, proposal, "authored_point", data) do
    with {:ok, original} <- AuthoredPlacement.elect(cards, proposal, data) do
      {:ok, store(cards, Map.put(surface, "originalPlacement", original))}
    end
  end

  defp regard(cards, surface, proposal, "point", %{"along" => along, "pivot" => degrees} = data)
       when along in [-1, 0, 1] and is_number(degrees) and degrees >= 0 and degrees <= 90 do
    pocket = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == proposal["pocket"]))
    ordinal = pocket["ordinal"] + along

    target = Enum.find(CardThreshold.source()["pockets"], &(&1["ordinal"] == ordinal))
    address = data["address"] || proposal["address"]
    datum = monitor_datum(data["view"])

    with true <- is_map(target) && target["room"] == pocket["room"],
         [u, v] when is_number(u) and is_number(v) <- address,
         {:ok, _, _, _} <-
           CardThreshold.change(%{"pocket" => target}, "A", "particularize", %{"u" => u, "v" => v}),
         %{"directedReceiving" => true} = optical <-
           EmbodiedRegarding.receiving(target, address, degrees, "A", datum) do
      saved = %{
        "pocket" => target["key"],
        "address" => address,
        "pivot" => degrees,
        "optical" => optical,
        "turn" => proposal["from"],
        "revision" => proposal["draftDigest"]
      }

      {:ok, store(cards, Map.merge(surface, %{"prospect" => saved, "clasp" => nil}))}
    else
      _ -> {:error, "The requested Bearing or WEDGING lies outside the finite Pocketing."}
    end
  end

  defp regard(cards, surface, proposal, "freeze", %{"slot" => slot} = data)
       when is_map_key(@occasions, slot) do
    rail = Computatorium.vertical_rail().stations

    {origin, target, station, direction} =
      case slot do
        "ninth" ->
          regard = NinthPerch.reciprocal_regard()

          origin = %{
            id: "ninth-perch",
            ordinal: "NINTH",
            point: regard.from,
            source: regard.source
          }

          {origin, Enum.at(rail, 0), Enum.at(rail, 2), regard.direction}

        "two" ->
          [origin, target, station] = Enum.map(2..4, &Enum.at(rail, &1))
          {origin, target, station, unit(sub(target.point, origin.point))}
      end

    registration = %{
      "office" => @occasions[slot],
      "from" => string_keys(origin),
      "toward" => string_keys(target),
      "at" => string_keys(station),
      "turn" => proposal["from"],
      "revision" => proposal["draftDigest"],
      "material" => get_in(cards, ["piece", "id"]),
      "pocket" => proposal["pocket"],
      "address" => proposal["address"],
      "bearing" => proposal["bearing"],
      "regarding" => data["view"],
      "directedStationing" => direction,
      "plane" => proposal["plane"],
      "optical" => proposal["opticalPurchase"]
    }

    saved = Map.put(surface["regardings"] || %{}, slot, registration)
    {:ok, store(cards, Map.merge(surface, %{"regardings" => saved, "clasp" => nil}))}
  end

  defp regard(cards, surface, proposal, "clasp", _) do
    with %{"ninth" => ninth, "two" => two} <- surface["regardings"],
         true <- is_binary(proposal["draftDigest"]),
         true <-
           Enum.all?([ninth, two], fn frozen ->
             frozen["turn"] == proposal["from"] && frozen["revision"] == proposal["draftDigest"]
           end) do
      {:ok, store(cards, Map.put(surface, "clasp", [ninth, two]))}
    else
      _ -> {:error, "Freeze both Regardings on the same held TURN and authored revision."}
    end
  end

  defp regard(cards, surface, %{"authoringFrame" => frame}, "interpolate", %{"index" => index})
       when is_map(frame) and index in 0..4 do
    {:ok, _, _, projection} = CardThreshold.change(cards, "A", "interpolate", %{"index" => index})

    witness = %{
      "turn" => frame["region"]["turn"],
      "revision" => frame["revision"],
      "fraction" => projection["fraction"],
      "frame" => frame
    }

    {:ok, store(cards, Map.merge(surface, %{"interpolation" => witness, "clasp" => nil}))}
  end

  defp regard(_, _, _, "interpolate", _),
    do: {:error, "Furnish a fresh String in this Pocketing before particularizing its SEVENTH."}

  defp regard(cards, surface, _, "return", _) do
    {:ok, store(cards, Map.drop(surface, ~w(prospect clasp interpolation)))}
  end

  defp regard(_, _, _, _, _), do: {:error, "Elect an appointed ordinary Regarding."}

  defp string_keys(map), do: Map.new(map, fn {key, value} -> {Atom.to_string(key), value} end)

  def normal_order(depth) when depth < 0, do: ["FOUR", "THREE"]
  def normal_order(_), do: ["THREE", "FOUR"]

  def standing_posture(cards) do
    current = TheatreStanding.current_turn(cards)
    text = read(cards)["text"]

    cond do
      String.trim(text) != "" ->
        "UN-CLASPING"

      current && (current["surface"] || ordinary_registered?(cards, current["index"])) ->
        "COMMON ONWARD"

      true ->
        "CLASPING"
    end
  end

  defp ordinary_registered?(cards, turn) do
    Enum.any?(cards["versions"] || [], fn piece ->
      is_map(piece["ordinaryTable"]) && get_in(piece, ["furnishing", "turn"]) == turn
    end)
  end

  def ordinary_proposal(cards, bearing \\ nil) do
    current = TheatreStanding.current_turn(cards)
    state = read(cards)
    table = state["workingTable"] || ordinary_table(cards)
    pockets = CardThreshold.source()["pockets"]

    from = (current && current["index"]) || 0
    draft = digest(state["text"])
    prospect = matching_prospect(state["prospect"], from, draft)
    held_pocket = get_in(cards, ["pocket", "key"]) || hd(pockets)["key"]
    pocket_key = (prospect && prospect["pocket"]) || held_pocket
    pocket = Enum.find(pockets, &(&1["key"] == pocket_key)) || hd(pockets)

    address =
      cond do
        prospect ->
          prospect["address"]

        pocket["key"] == get_in(cards, ["pocket", "key"]) ->
          get_in(cards, ["pocket_reference", "address"]) || [0, 0]

        true ->
          [0, 0]
      end

    elected =
      case state["fourElection"] do
        %{"bearing" => degrees, "revision" => ^draft} -> degrees
        _ -> nil
      end

    optical =
      if prospect do
        datum = get_in(prospect, ["optical", "monitorDatum"])

        EmbodiedRegarding.receiving(
          pocket,
          address,
          prospect["pivot"],
          "A",
          datum || "monitorPlane"
        )
      end

    confirmed = get_in(cards, ["inaugural_coming_aboard", "evidence"])

    inherited =
      if from == 0 && confirmed && confirmed["pocket"] == pocket["key"] &&
           confirmed["address"] == address do
        confirmed["bearing"]
      end

    {bearing_source, bearing} =
      cond do
        optical -> {"directed optical election", optical["bearing"]}
        inherited -> {"signed inaugural Pocketing Confirmationing", inherited}
        bearing != nil -> {"current Regarding", bearing}
        elected != nil -> {"FOUR election", elected}
        current -> {"preceding material TURN", current["bearing"]}
        true -> {"native view", get_in(cards, ["views", "A", "bearing_offset"]) || 0}
      end

    {office, plane} = TraversalingPurchase.ordinary_projection(cards, pocket, address, bearing)
    correspondence = TraversalingPurchase.correspondence(pocket, address, cards)

    region = ordinary_region(cards, from, pocket["key"])

    authoring_frame =
      if semantical?(state["text"]) && draft_region(state, region, held_pocket) == region do
        %{
          "region" => region,
          "revision" => draft,
          "address" => address,
          "bearing" => bearing,
          "plane" => Map.take(plane, ~w(center basis)),
          "optical" => optical && Map.take(optical, ~w(pivot monitorDatum))
        }
      end

    interpolation =
      case state["interpolation"] do
        %{"frame" => ^authoring_frame} = witness when is_map(authoring_frame) -> witness
        _ -> nil
      end

    control = Map.take(cards["views"]["A"], ~w(cross waist bearing_offset interpolation))

    control =
      if ordinary?(cards),
        do: Map.put(control, "interpolation", interpolation && interpolation["fraction"]),
        else: control

    %{
      "from" => from,
      "pocket" => pocket["key"],
      "address" => address,
      "bearing" => bearing,
      "bearingSource" => bearing_source,
      "apertureOffice" => Atom.to_string(office),
      "workingTable" => table,
      "draftDigest" => digest(state["text"]),
      "opticalPurchase" => optical,
      "receivingFitment" =>
        TraversalingPurchase.receiving_fitment(
          cards,
          plane,
          optical,
          correspondence["particular"]
        ),
      "regardingClasp" => matching_clasp(state["clasp"], from, draft),
      "ordinaryInterpolation" => interpolation,
      "writing" => writing_reference(),
      "image" =>
        if(get_in(state, ["image", "revision"]) == digest(state["text"]), do: state["image"]),
      "holdingCourse" => region["holding"],
      "region" => region,
      "authoringFrame" => authoring_frame,
      "receiving" => correspondence["receiving"],
      "plane" => plane,
      "wedgings" => correspondence["sections"],
      "tail" => correspondence["tail"],
      "pinning" => correspondence["pinning"],
      "footing" => ProjectioningManifold.projected_footing(plane),
      "control" => control
    }
  end

  defp ordinary_region(cards, turn, pocket) do
    %{
      "holding" =>
        get_in(cards, ["traversaling_purchase", "ship"]) ||
          get_in(cards, ["inaugural_coming_aboard", "holding"]),
      "turn" => turn,
      "predecessor" => get_in(cards, ["piece", "id"]),
      "pocket" => pocket
    }
  end

  # Only the inherited native Pocketing can own a draft written before regional binding.
  defp draft_region(state, region, held_pocket),
    do: Map.get(state, "draftRegion", %{region | "pocket" => held_pocket})

  defp matching_prospect(%{"turn" => from, "revision" => draft} = prospect, from, draft),
    do: prospect

  defp matching_prospect(_, _, _), do: nil

  defp monitor_datum(%{"monitor" => datum}) when datum in ~w(nearPlane monitorPlane farPlane),
    do: datum

  defp monitor_datum(_), do: "monitorPlane"

  defp matching_clasp(
         [%{"from" => %{"id" => "ninth-perch"}, "turn" => from, "revision" => draft} | _] = clasp,
         from,
         draft
       ),
       do: clasp

  defp matching_clasp(_, _, _), do: nil

  def road_interval(proposal) do
    path = Enum.map(proposal["wedgings"], & &1["center"])
    arc = Bearingings.arc(path, "A")
    fraction = Computatorium.measures().footing_turn

    %{
      "road" => proposal["receiving"]["road"],
      "turn" => proposal["from"],
      "revision" => proposal["draftDigest"],
      "fraction" => fraction,
      "developed" => arc["developed"],
      "interval" => [0, arc["developed"] * fraction],
      "chord" => arc["chord"],
      "path" => path
    }
  end

  @doc "Preview an EX-TENT on the current authored Road using its native projectioning capacity."
  def gallery_extent(%{"authoringFrame" => %{} = frame, "control" => control} = proposal, extent)
      when is_number(extent) and extent >= 0 do
    road = road_registration(proposal)
    available = get_in(road, ~w(projection seven available))

    if is_number(available) && available >= extent && available > 0 do
      fraction = extent / available

      viewed =
        proposal
        |> Map.put("control", Map.put(control, "interpolation", fraction))
        |> Map.put("ordinaryInterpolation", %{
          "turn" => proposal["from"],
          "revision" => proposal["draftDigest"],
          "frame" => frame,
          "fraction" => fraction
        })

      {:ok, viewed,
       %{extent: extent, available: available, originating_road: road["registration"]}}
    else
      {:error, "The EX-TENT must be within the available signed Road projectioning extent."}
    end
  end

  def gallery_extent(_, _),
    do: {:error, "Enter a finite nonnegative EX-TENT for the current authored Road."}

  def road_registration(proposal) do
    interval = road_interval(proposal)
    departure = hd(proposal["wedgings"])
    receiver = proposal["plane"]

    projection =
      AnchoredProjectioning.lettering_chart(
        interval["path"],
        proposal["control"]["interpolation"]
      )

    record =
      interval
      |> Map.drop(~w(turn revision))
      |> Map.merge(%{
        "identity" => InscriptionResolution.road_identity(),
        "source" => "InscriptionResolution · twenty-five inherited JANUSITE addresses",
        "addresses" => Enum.map(InscriptionResolution.letters(), & &1["id"]),
        "fromFrame" => Map.take(departure, ~w(center basis)),
        "receivingFrame" => Map.take(receiver, ~w(center basis)),
        "bearing" => proposal["bearing"],
        "projection" => projection,
        "pocket" => proposal["pocket"],
        "address" => proposal["address"],
        "receivingAddress" => [receiver["pocket"]["source"], receiver["pocket"]["sourceAddress"]]
      })

    Map.put(record, "registration", digest(:erlang.term_to_binary(record)))
  end

  def ordinary_resolution(proposal, road) do
    interpolation = proposal["ordinaryInterpolation"]

    variance =
      AnchoredProjectioning.lettering_variance(
        road["path"],
        road["developed"],
        road["projection"]
      )

    framing = prospective_frame(proposal["plane"], proposal["opticalPurchase"])
    yt = List.last(road["receivingFrame"]["basis"])
    variance = Map.put(variance, "signedYTAtAddress", dot(variance["deltaA"], yt))

    %{
      "region" => proposal["region"],
      "authoringFrame" => proposal["authoringFrame"],
      "fraction" => interpolation && interpolation["fraction"],
      "road" => road["registration"],
      "variance" => variance,
      "prospectiveFrame" => framing,
      "differentiatedAxle" =>
        if(interpolation && !variance["coincident"] && framing,
          do:
            Map.merge(framing["seatedLine"], %{
              "standing" => "prospective",
              "roadAddress" => variance["roadAddress"],
              "mounted" => nil
            })
        )
    }
  end

  defp prospective_frame(
         %{"center" => there, "basis" => basis},
         %{"directedReceiving" => true} = optical
       ) do
    seat = TraversalingPurchase.medium()["seat"]
    pin = CardThreshold.chart(seat, there, basis)
    local = [0.18, 0.02, 0.10]
    span = [0, 0, 0.15]
    from = CardThreshold.resolve(local, there, basis)
    toward = CardThreshold.resolve(add(local, span), there, basis)
    sign = &CardRelationings.point(&1, "B")
    from_b = sign.(from)
    toward_b = sign.(toward)

    %{
      "source" => Map.take(optical, ~w(source pocket address pivot monitorDatum)),
      "seatedLine" => %{"A" => [seat, there], "B" => Enum.map([seat, there], sign)},
      "seatLocal" => pin,
      "basisA" => basis,
      "bearing" => %{"A" => optical["bearing"], "B" => -optical["bearing"]},
      "span" => %{
        "localFrom" => local,
        "localDelta" => span,
        "A" => [from, toward],
        "B" => [from_b, toward_b],
        "returnedLocal" =>
          Enum.map([from_b, toward_b], fn point ->
            CardThreshold.chart(CardRelationings.native_point(point, "B"), there, basis)
          end),
        "mountedFace" => nil
      }
    }
  end

  defp prospective_frame(_, _), do: nil

  def acquired_road(nil), do: nil

  def acquired_road(%{"reciprocalSuccession" => %{"road" => road}}), do: road

  def acquired_road(
        %{"reciprocalSuccession" => %{"fashioningInterval" => interval} = receipt} = turn
      ) do
    frame = turn["plane"]
    departure = turn["precedingPlane"] || ProjectioningManifold.inherited_plane(nil)
    path = interval["path"]

    projection =
      receipt["lettering"] ||
        AnchoredProjectioning.lettering_chart(path, turn["deformation"]["fraction"])

    record =
      interval
      |> Map.drop(~w(turn revision))
      |> Map.merge(%{
        "identity" => InscriptionResolution.road_identity(),
        "source" => "inherited reciprocalSuccession.fashioningInterval",
        "addresses" => Enum.map(InscriptionResolution.letters(), & &1["id"]),
        "fromFrame" => Map.take(departure, ~w(center basis)),
        "receivingFrame" => Map.take(frame, ~w(center basis)),
        "bearing" => turn["bearing"],
        "projection" => projection,
        "pocket" => turn["aperture"],
        "address" => turn["address"],
        "receivingAddress" => [frame["pocket"]["source"], frame["pocket"]["sourceAddress"]]
      })

    Map.put(record, "registration", digest(:erlang.term_to_binary(record)))
  end

  def acquired_road(_), do: nil

  def ordinary_ready?(cards, proposal) do
    state = read(cards)

    ordinary?(cards) && state["square"] == 3 && is_map(proposal["authoringFrame"]) &&
      at_working_table?(cards, proposal["workingTable"]["door"]) &&
      SeatEqualization.read(cards)["equalized"] && is_map(proposal["plane"]) &&
      fitment_ready?(proposal["receivingFitment"])
  end

  defp fitment_ready?(nil), do: true

  defp fitment_ready?(fitment) do
    fitment["projectedContinuationAvailable"] && fitment["monitorObstruction"]["verified"] &&
      fitment["receivingResidual"] < 1.0e-9 && fitment["tube"]["residual"] < 1.0e-9 &&
      fitment["collar"]["inverseResidual"] < 1.0e-9 &&
      fitment["collar"]["nativeTransportResidual"] < 1.0e-9
  end

  defp at_working_table?(cards, door) do
    case get_in(cards, ["native", "A"]) do
      %{"locality" => locality} -> locality == door
      %{locality: locality} -> locality == door
      _ -> false
    end
  end

  def draft(cards, %{"holding" => holding, "text" => text, "turn" => matched})
      when is_binary(text) and byte_size(text) <= 4096 do
    if eligible?(cards, holding) && is_nil(ClaspedPassage.active(cards)) &&
         to_string(SeatEqualization.read(cards)["turn"]) == matched do
      surface = read(cards)
      square = if surface["text"] == "" && text != "", do: 1, else: surface["square"]
      {:ok, store(cards, %{surface | "text" => text, "square" => square})}
    else
      {:error, "Recover the uncommitted STAGING occasion at the current TURN."}
    end
  end

  def draft(_, _), do: {:error, "Furnish a String within the existing 4096-byte Staging extent."}

  def command(cards, operation, %{"holding" => holding} = data) do
    if eligible?(cards, holding),
      do: change(cards, read(cards), operation, data),
      else: {:error, "Return to the signed developed Holding FOR Furnishing."}
  end

  defp change(cards, surface, "surface_square", %{"index" => index}) when index in 0..3 do
    {:ok, next, _, _} =
      SheetAugmentation.command(cards, "A", "sheet_panel", %{
        "holding" => TraversalingPurchase.course(cards)["ship"],
        "index" => index
      })

    stored(next, %{surface | "square" => index}, "Square election FOR Regarding")
  end

  defp change(cards, surface, "surface_pair", %{"pair" => pair}) when pair in @pairs,
    do: stored(cards, %{surface | "pair" => pair}, "Two coordinates held in the Table chart")

  defp change(cards, surface, "surface_order", %{"order" => order})
       when order in ~w(up-out out-up),
       do: stored(cards, %{surface | "order" => order}, "Ordered Table particularization")

  defp change(cards, surface, "surface_seven", %{"index" => index}) when index in 0..4,
    do:
      stored(
        cards,
        %{surface | "step" => index},
        "SEVEN particularization for both sides of the SEAM"
      )

  defp change(cards, surface, "surface_pivot", %{"index" => index}) when index in [-1, 0, 1],
    do: stored(cards, %{surface | "pivot" => index}, "Two-Square PIVOTING through the common bar")

  defp change(cards, surface, "surface_extent", %{
         "value" => value,
         "axis" => axis,
         "pair" => pair
       }) do
    if pair == surface["pair"] && axis == free_axis(surface) && is_number(value) &&
         abs(value) <= 1 do
      stored(cards, Map.put(surface, axis, value), "Equalizable Table particularization")
    else
      {:error, "Fashion through the single coordinate left free by the current pair LOCK."}
    end
  end

  defp change(cards, surface, "surface_refashion", %{"id" => id}) do
    with nil <- ClaspedPassage.active(cards),
         %{} = piece <- Enum.find(cards["versions"], &(&1["id"] == id && &1["conjoint"])),
         {:ok, referenced, _, _} <- ConjointDiorama.re_reference(cards, "A", id) do
      next = Map.merge(surface, %{"text" => piece["text"], "square" => 1, "sourceMaterial" => id})
      stored(referenced, next, "Refashion the exact retained Understage String")
    else
      _ -> {:error, "Recover a confirmed String at rest before refashioning it."}
    end
  end

  defp change(_, _, _, _),
    do: {:error, "Recover the appointed Square or bounded Table reference."}

  def free_axis(surface), do: Enum.find(@axes, &(&1 not in String.split(surface["pair"], "-")))

  def clear_text(cards),
    do:
      store(
        cards,
        Map.merge(read(cards), %{
          "text" => "",
          "authoredMarks" => nil,
          "sourceMaterial" => nil,
          "image" => nil,
          "fourElection" => nil,
          "draftRegion" => nil,
          "draftSource" => nil,
          "prospect" => nil,
          "clasp" => nil,
          "interpolation" => nil
        })
      )

  defp store(cards, surface), do: Map.put(cards, "furnishing_surface", surface)

  defp stored(cards, surface, thing),
    do:
      {:ok, store(cards, surface), thing, Map.take(surface, ["square", "pair", "order" | @axes])}

  def proposal(cards) do
    surface = read(cards)
    preceding = TheatreStanding.current_turn(cards)
    pocket = List.first(ClaspedPassage.elected_pockets(cards))
    material = ClaspedPassage.active(cards)
    inherited = ConjointDiorama.reference(cards)

    if pocket && inherited do
      [first, second] = String.split(surface["order"], "-")
      origin = TheatreStanding.referent("table")
      axes = axes()
      displacement = Map.new(@axes, &{&1, scale(axes[&1], surface[&1])})
      joint = add(displacement["out"], displacement["up"])
      full = add(joint, displacement["across"])
      path = [origin, add(origin, displacement[first]), add(origin, joint), add(origin, full)]
      [x, y, depth] = CardThreshold.chart(full, [0, 0, 0], pocket["basis"])
      wall = wall_reference(surface["pivot"], inherited["pin"], [x, y])
      [wx, wy, _] = CardThreshold.chart(wall["terminus"], wall["center"], wall["basis"])
      [hu, hv] = pocket["halfSpans"]
      half = wall["extent"] / 2
      {:ok, u} = CardThreshold.ordinate(wx * hu / half)
      {:ok, v} = CardThreshold.ordinate(wy * hv / half)
      address = [u, v]
      # OUT and UP can be zero independently. The ordered chart axes still furnish Bearing.
      direction = scale(axes[second], if(surface[second] < 0, do: -1, else: 1))

      %{
        "from" => preceding["index"],
        "pocket" => pocket["key"],
        "address" => address,
        "order" => surface["order"],
        "pair" => surface["pair"],
        "free" => free_axis(surface),
        "extents" => Map.take(surface, @axes),
        "tablePath" => path,
        "wall" => wall,
        "draftDigest" => digest(surface["text"]),
        "depth" => depth,
        "partition" => seven_partition(depth, surface["step"]),
        "arrow" => CardThreshold.chart(direction, [0, 0, 0], pocket["basis"]),
        "step" => surface["step"],
        "waistband" => get_in(cards, ["augmentation", "panel"]) || 0,
        "optics" => Map.take(cards["views"]["A"], ~w(waist cross bearing_offset)),
        "projectionFrom" => cards["projection_from"],
        "pivot" => surface["pivot"],
        "material" => material && material["material"],
        "reference" => inherited,
        "sourceMaterial" => surface["sourceMaterial"],
        "locks" => get_in(cards, ["theatre_standing", "lock"]) || %{}
      }
    end
  end

  def ready?(cards) do
    surface = read(cards)
    seat = SeatEqualization.read(cards)

    surface["square"] == 3 && seat["equalized"] &&
      case ClaspedPassage.active(cards) do
        nil ->
          String.trim(surface["text"]) != ""

        %{"material" => id, "purchaseTaken" => true} ->
          Enum.any?(cards["versions"], &(&1["id"] == id && is_map(&1["surface"])))

        _ ->
          false
      end
  end

  def digest(""), do: nil
  def digest(text), do: :crypto.hash(:sha256, text) |> Base.encode16(case: :lower)

  def token(cards, proposal) do
    value = {proposal, read(cards)["text"]}
    :crypto.hash(:sha256, :erlang.term_to_binary(value)) |> Base.url_encode64(padding: false)
  end

  def presentation(cards, face) do
    current = TheatreStanding.current_turn(cards)
    surface = read(cards)
    proposal = proposal(cards)
    preview = if proposal, do: preview(cards, proposal)
    acquired = current["surface"]
    geometry = geometry(surface["pivot"])
    signed = &CardRelationings.point(&1, face)

    displayed =
      if surface["square"] in [2, 3] && preview,
        do: preview.surface,
        else: acquired

    paths = [
      line("ninth-region", geometry.upper, "#9cadc1", true),
      line("pivoted-monitor", geometry.pivot_upper, "#8393A7", true),
      line("wall", geometry.pivot_lower, "#6e8294", true),
      line("bar", geometry.bar, "#e1bf71"),
      line("native-ninth", geometry.old_ninth, "#608394"),
      line("body", geometry.body, "#a8907a"),
      line("ground-arc", geometry.ground_arc, "#ab8f78"),
      line("wall-origin", geometry.wall, "#9e8f82"),
      line("eighth", geometry.eighth, "#8393A7"),
      line("ninth", geometry.ninth, "#6888a4")
    ]

    paths =
      if preview do
        paths ++
          [
            line("table-ordered", preview.surface["tablePath"], "#e9b879"),
            line("receiving", preview.plane["corners"], "#3989E8", true),
            line("wall-terminus", preview.surface["wall"]["line"], "#3989E8"),
            line("pinning", [preview.plane["needle"]["pin"], preview.surface["four"]], "#3989E8")
          ]
      else
        paths
      end

    paths =
      if acquired do
        paths ++ [line("four-acquired", acquired["line"], "#36A77B")]
      else
        paths
      end

    paths =
      if displayed do
        paths ++
          [
            line("four-bearing", displayed["line"], "#36A77B"),
            line("ninth-regarding", [NinthPerch.origin(), displayed["four"]], "#95d7b7")
          ]
      else
        paths
      end

    marks =
      [
        {"crossing", TheatreStanding.referent("crossing")},
        {"projectioning-cross", TheatreStanding.referent("projectioning-cross")},
        {"bar", geometry.seam_center},
        {"camera", geometry.camera},
        {"aperture", geometry.aperture},
        {"ninth", geometry.ninth_origin}
      ] ++
        if(displayed, do: [{"four", displayed["four"]}, {"five", displayed["five"]}], else: [])

    %{
      state: surface,
      posture: standing_posture(cards),
      current: current["index"],
      face: face,
      proposal: proposal,
      preview: preview,
      acquired: acquired,
      token: if(proposal, do: token(cards, proposal)),
      ready: !!(proposal && ready?(cards)),
      free: free_axis(surface),
      geometry: geometry,
      marks: Map.new(marks, fn {id, point} -> {id, signed.(point)} end),
      paths: Enum.map(paths, &Map.update!(&1, :points, fn points -> Enum.map(points, signed) end))
    }
  end

  defp line(office, points, color, outline \\ false) do
    %{office: office, points: if(outline, do: points ++ [hd(points)], else: points), color: color}
  end

  def preview(cards, proposal) do
    prior = TheatreStanding.current_turn(cards)
    pocket = Enum.find(CardThreshold.source()["pockets"], &(&1["key"] == proposal["pocket"]))
    optics = optics(cards, proposal)
    plane = ConjointDiorama.receiving(pocket, proposal["address"], optics, prior["plane"])
    anchored = AnchoredProjectioning.registration(prior["index"] + 1, prior, plane, optics)
    surface = register(proposal, plane)

    %{plane: plane, anchored: anchored, surface: surface}
  end

  def optics(cards, proposal) do
    index = proposal["waistband"]
    application = Enum.at(CardThreshold.source()["material"], proposal["step"])
    from = cards["projection_from"]
    face = if from && from["turn"] == proposal["from"], do: from["face"], else: "A"

    cards["views"]["A"]
    |> Map.merge(%{
      "fromFace" => face,
      "conjoint" => proposal["reference"],
      "waistband" => Enum.at(SheetAugmentation.panels("A"), index),
      "interpolation" => application["fraction"],
      "surfacing" => proposal
    })
  end

  def register(proposal, plane) do
    origin = plane["center"]
    [u, v, normal] = plane["basis"]
    [x, y, z] = proposal["arrow"]
    resolved = add(scale(u, x), scale(v, y))
    bearing = if norm(resolved) > 1.0e-10, do: unit(resolved), else: v
    [five, previous] = TheatreStanding.five_reference()

    local =
      CardThreshold.chart(
        sub(five, previous),
        [0, 0, 0],
        ProjectioningManifold.reliable()["here"]["basis"]
      )

    Map.merge(proposal, %{
      "four" => origin,
      "five" => CardThreshold.resolve(local, origin, plane["basis"]),
      "line" => [origin, add(origin, bearing)],
      "normal" => normal,
      "bearing" => bearing,
      "normalProjection" => z
    })
  end

  defp seven_partition(depth, step) do
    fraction = Enum.at(CardThreshold.source()["material"], step)["fraction"]
    furnished = depth * fraction
    %{"interpolation" => furnished, "projection" => depth - furnished}
  end

  def coupled_corner([_, v, _] = local, point, basis, delta) do
    [_, _, normal] = basis
    CardThreshold.resolve(local, point, basis) |> add(scale(normal, coupled_depth(v, delta)))
  end

  # Both acquisition and its inverse use the same signed offset from the SEAM.
  def coupled_depth(v, delta) do
    half = ProjectioningManifold.reliable()["here"]["extent"] / 2
    (delta || 0) * v / half
  end

  defp wall_reference(pivot, pin, [u, v]) do
    frame = geometry(pivot)
    [a, b, c, _] = frame.pivot_lower
    across = unit(sub(b, a))
    up = unit(sub(c, b))
    basis = [across, up, cross(across, up)]
    center = scale(add(a, c), 0.5)
    terminus = CardThreshold.resolve([u, v, 0], center, basis)

    %{
      "center" => center,
      "basis" => basis,
      "terminus" => terminus,
      "extent" => norm(sub(b, a)),
      "pitch" => frame.pivot,
      "line" => [pin, terminus]
    }
  end

  def chest_reference, do: @body["chest"]

  def geometry(pivot) do
    atlas = TraversalingPurchase.medium()
    reliable = ProjectioningManifold.reliable()
    historic_seam = reliable["guide"]["origin"]
    pitton = atlas["sacral"]
    seam = put_y(historic_seam, Enum.at(pitton, 1))
    axis = reliable["guide"]["axis"]
    up = [0, 1, 0]
    basis = [axis, up, cross(axis, up)]
    extent = reliable["here"]["extent"]
    centers = Enum.map([extent / 2, -extent / 2], &add(seam, scale(up, &1)))

    [upper, lower] =
      Enum.map(centers, &ProjectioningManifold.square(&1, basis, extent)["corners"])

    turn = CardRelationings.continuing()["pivot"]["upper"]["step"] * pivot
    swing = fn p -> add(seam, RoomRibbon.rotate(sub(p, seam), axis, turn * :math.pi() / 180)) end
    ground = put_y(pitton, 0)
    hips = atlas["hips"]
    knees = [@body["Lknee"], @body["Rknee"]]
    ground_arc = splay(ground, hips["left"], hips["right"])
    camera = get_in(atlas, ["tongue", "cup", "centers", "camera"])
    projection = fifth_projection(atlas["zero"], axis)
    aperture = projection.table.center
    outward = projection.outward
    span = norm(sub(aperture, seam))
    ninth_from = NinthPerch.origin()
    difference = sub(seam, historic_seam)

    %{
      upper: upper,
      lower: lower,
      pivot_upper: Enum.map(upper, swing),
      pivot_lower: Enum.map(lower, swing),
      bar: Enum.map(TheatreStanding.bar_reference(), &add(&1, difference)),
      native_bar: TheatreStanding.bar_reference(),
      seam: Enum.map(reliable["seam"], &add(&1, difference)),
      chest: chest_reference(),
      seam_center: seam,
      axis: axis,
      pivot: turn,
      ground_arc: ground_arc,
      body: [hd(knees), hips["left"], pitton, hips["right"], List.last(knees)],
      wall: [ground, pitton, seam],
      camera: camera,
      ground: ground,
      eighth: [add(aperture, scale(outward, span)), aperture, atlas["zero"]],
      ninth: [ninth_from, aperture],
      ninth_origin: ninth_from,
      fifth: projection.point,
      aperture: aperture,
      old_ninth: TheatreStanding.ninth_reference()
    }
  end

  @doc "Read the operands of the structural FIFTH Projectioning in its native A chart."
  def fifth_projection do
    fifth_projection(
      TraversalingPurchase.medium()["zero"],
      ProjectioningManifold.reliable()["guide"]["axis"]
    )
  end

  @doc "The signed FIVE Purchasing Surfacing shared by local Regarding and addressed Hailing."
  def fifth_projection(chart) when chart in ~w(A B) do
    five = fifth_projection()
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)

    %{
      source: "FurnishingSurface.fifth_projection/0",
      zero: point.(five.zero),
      table: point.(five.table.center),
      outward: vector.(five.outward),
      axis: vector.(five.axis),
      angle: five.angle,
      offset: vector.(five.offset),
      point: point.(five.point)
    }
  end

  defp fifth_projection(zero, axis) do
    table = ClaspedSections.table("A")
    outward = unit(sub(table.center, zero))
    angle = :math.pi() / 4
    direction = RoomRibbon.rotate(outward, axis, angle)
    [from, toward] = TheatreStanding.five_reference()
    offset = scale(direction, norm(sub(from, toward)))

    %{
      table: table,
      outward: outward,
      axis: axis,
      angle: angle,
      offset: offset,
      point: add(table.center, offset),
      zero: zero
    }
  end

  defp splay(pitton, left, right) do
    [lx, _, lz] = sub(put_y(left, 0), pitton)
    [rx, _, rz] = sub(put_y(right, 0), pitton)
    angle = :math.atan2(lx, lz)
    delta = :math.atan2(rx, rz) - angle
    start = norm([lx, lz])
    finish = norm([rx, rz])

    for k <- 0..12 do
      t = k / 12
      bearing = angle + t * delta
      radius = start + t * (finish - start)
      add(pitton, [radius * :math.sin(bearing), 0, radius * :math.cos(bearing)])
    end
  end

  defp put_y([x, _, z], y), do: [x, y, z]

  defp axes do
    direction = CardThreshold.source()["direction"]

    %{
      "out" => direction["out"]["bearing"],
      "up" => direction["up"]["bearing"],
      "across" => ProjectioningManifold.reliable()["guide"]["axis"]
    }
  end
end
