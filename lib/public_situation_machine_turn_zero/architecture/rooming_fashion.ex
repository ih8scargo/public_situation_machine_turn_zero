defmodule PublicSituationMachineTurnZero.Architecture.RoomingFashion do
  @moduledoc "Persistent authored Fashioning in a signed ROOMING, with a separately elected and held material receiver."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestGlass,
    AtRestNativeIII,
    AtRestRestep,
    AtRestReceivingCourse,
    AtRestFiveStations,
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    ConjointZero,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    NeedleMixingRegarding,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    RibbonSection,
    TheatreStanding,
    TransverseCircuit
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2]

  @road "THIS ONE LONGHOUSE GALLERY ROAD STANDING UP FROM HERE BY WAY OF STANDING OUT FROM HERE UP UPON THIS ONE ROOMING FROM HERE STANDING UP POCKETINGS TOWARD HERE FROM HERE FOR HERE."
  @poof "THIS ONE LITTLE POCKETING POOFING NEEDLE THING"
  @held "Consequential Confirmationing is HELD. The loaded Cushion, mounted Needle and both physical XT PINNINGS must qualify first."
  @authority "cf32945f4f4cbc1e0430f1fe5deedda1859e0c0c"

  def frame(cards, holding, owner_scope) do
    with %{holding: ^holding, door: door, pocket: first, address: address, sequence: sequence} =
           origin
         when is_integer(sequence) <- AtRestNativeIII.locative_receipts(cards).first,
         %{} = room <- ResponsiveApproach.rooming(door),
         [%{"key" => ^first} = from, toward] <- InauguralComingAboard.pockets(door) do
      anchor = Map.new(origin, fn {k, v} -> {Atom.to_string(k), v} end)
      one = locality("ONE", from, address)
      two = locality("TWO", toward, address)
      material = TheatreStanding.current_turn(cards)

      antecedent = %{
        "turn" => (material && material["index"]) || 0,
        "material" => get_in(cards, ["piece", "id"]),
        "revision" => get_in(material, ["reciprocalSuccession", "revision"])
      }

      {:ok,
       %{
         "identity" => key([owner_scope, holding, anchor, antecedent]),
         "reservationScope" => key([owner_scope, holding, anchor]),
         "holding" => holding,
         "anchor" => anchor,
         "antecedent" => antecedent,
         "room" => Map.take(room, ~w(id thresholdSource floorSource tableSource)),
         "one" => one,
         "two" => two,
         "offsetA" => Enum.zip_with(two["pointA"], one["pointA"], &Kernel.-/2),
         "offsetB" => Enum.zip_with(two["pointB"], one["pointB"], &Kernel.-/2)
       }}
    else
      _ -> {:error, "Recover the exact signed ROOMING and first locative receipt."}
    end
  end

  def read(frame, saved, cards) do
    ribbon = ProjectioningManifold.prospective_tail(frame["antecedent"]["material"])
    text = FurnishingSurface.read(cards)["text"]
    head = RibbonSection.head(frame["two"]["pointA"], nil)

    %{
      "frame" => frame,
      "galleryLocality" => gallery_locality(cards, frame),
      "revision" => saved["revision"] || 0,
      "stringRevision" => FurnishingSurface.digest(text),
      "road" => %{
        "text" => @road,
        "source" => @authority,
        "placement" => frame["room"]["floorSource"],
        "wall" => "RE-STEPPING Wall",
        "purchasing" => "Purchasing Surfacing · LONGHOUSE Gallery Wall",
        "reciprocal" => "RE-STOMPING · Regarding FROM UP UPON NINTH"
      },
      "poofing" => @poof,
      "fromWithin" => "PUFFING remains FROM WITHIN and FROM GROUNDWARD FROM HERE.",
      "record" => %{
        "one" => saved["one"],
        "two" => saved["two"],
        "pending" => saved["pending"],
        "election" => saved["election"],
        "lastAcquisition" => saved["lastAcquisition"],
        "agentDrafts" =>
          saved
          |> Map.get("agentDrafts", %{})
          |> Map.values()
          |> Enum.sort_by(& &1["author"])
          |> Enum.map(&Map.drop(&1, ["grant"]))
      },
      "projectioning" => %{
        "reservedZeros" => reserved_zeros(frame, cards, head, ribbon),
        "head" => %{
          "office" => "Head of String UP FROM HERE",
          "reference" => Map.take(head, ~w(needle cageSource civicSource frame))
        },
        "tail" => %{
          "office" => "Prospective INTERIM TAIL",
          "reference" => Map.take(ribbon, ~w(source center edge actualPinning))
        },
        "reservation" => "INTERIM INTERIM TAIL PINNING",
        "floorToDoor" => Map.take(frame["room"], ~w(floorSource thresholdSource)),
        "firstMaterialOpening" => nil,
        "secondMaterialConfirmation" => nil
      },
      "standing" => %{"office" => "Standing FOR Standing", "antecedent" => frame["antecedent"]},
      "regarding" => %{
        "office" => "Regarding TOWARD Standing",
        "caging" => "CardThreshold.pocket_reference/3 · native signed CUBICAL addresses",
        "helical" => "RoundaboutRegarding · native placed course"
      }
    }
  end

  defp gallery_locality(cards, frame) do
    case AtRestNativeIII.locative_receipts(cards).successor do
      %{"source" => pocket, "address" => address} ->
        [%{}, %{"key" => second} = source] =
          InauguralComingAboard.pockets(frame["anchor"]["door"])

        if pocket == second, do: Map.put(locality("TWO", source, address), "key", "two")

      _ ->
        Map.put(frame["one"], "key", "one")
    end
  end

  defp reserved_zeros(frame, cards, head, tail) do
    scope = Map.take(frame, ~w(identity holding anchor antecedent))
    replacement = adopted_head(cards, frame)
    edge = tail["edge"]
    %{"origin" => origin, "basis" => basis} = head["frame"]
    %{"point" => head_point, "toward" => target} = head["needle"]
    guide = ProjectioningManifold.reliable()["guide"]
    conditioning = %{"phase" => "AT REST", "source" => "SIXTH · Standinging Landinging"}

    %{
      "head" => %{
        "identity" => key([frame["reservationScope"], "interim-head-zero"]),
        "office" => "FIRST ZERO · Interim Head of String",
        "arc" => %{
          "office" => "Reference Arc",
          "circle" => "XT",
          "fittedLocality" => nil
        },
        "conditioning" => conditioning,
        "arcPinning" => %{"office" => "Reference Arc PINNING", "mounted" => nil},
        "directions" => two_directions(head["cageSource"], [head_point, target]),
        "standing" => if(replacement, do: "authored Head adopted", else: "reserved"),
        "scope" => scope,
        "reference" =>
          Map.take(head, ~w(cageSource voiceSource civicSource frame needle))
          |> Map.put("frameB", %{
            "origin" => CardRelationings.point(origin, "B"),
            "basis" => Enum.map(basis, &ClaspedSections.vector(&1, "B"))
          }),
        "replacement" => replacement
      },
      "tail" => %{
        "identity" => key([frame["reservationScope"], "interim-tail-zero"]),
        "office" => "SECOND ZERO · Interim Tail of String PINNING",
        "arc" => %{
          "office" => "Traversaling Arc",
          "circle" => "right-hand YT",
          "fittedLocality" => nil
        },
        "conditioning" => conditioning,
        "arcPinning" => %{"office" => "Traversaling Arc PINNING", "mounted" => nil},
        "directions" => two_directions(tail["source"], edge),
        "standing" => "reserved",
        "scope" => scope,
        "reference" =>
          Map.take(tail, ~w(source center edge actualPinning))
          |> Map.put("edgeB", Enum.map(edge, &CardRelationings.point(&1, "B")))
          |> Map.put("guide", %{
            "source" => "ProjectioningManifold.reliable/0#/guide",
            "axisA" => guide["axis"],
            "axisB" => ClaspedSections.vector(guide["axis"], "B")
          })
      }
    }
  end

  defp two_directions(source, [first, last] = points) do
    %{
      "source" => source,
      "standing" => "signed source segment",
      "charts" =>
        Map.new(~w(A B), fn chart ->
          [from, toward] = signed = Enum.map(points, &CardRelationings.point(&1, chart))
          axis = ClaspedSections.vector(ProjectioningManifold.bearing_axis(), chart)
          guide = Bearingings.zeroeth(chart)["axis"]
          across = cross(axis, guide)

          read = fn start, finish ->
            direction = sub(finish, start)
            along = dot(direction, guide)
            side = dot(direction, across)

            %{
              "from" => start,
              "toward" => finish,
              "direction" => direction,
              "signedBearing" =>
                if(abs(along) + abs(side) > 1.0e-9,
                  do: :math.atan2(side, along) * 180 / :math.pi()
                )
            }
          end

          {chart,
           %{
             "forward" => read.(from, toward),
             "reciprocal" => read.(toward, from),
             "bearingGuide" => guide,
             "bearingAxis" => axis,
             "inverseResidual" =>
               [first, last]
               |> Enum.zip_with(signed, &norm(sub(&1, CardRelationings.native_point(&2, chart))))
               |> Enum.max()
           }}
        end)
    }
  end

  defp adopted_head(cards, %{"holding" => holding, "antecedent" => antecedent}) do
    with %{"ship" => ^holding} = turn <- TheatreStanding.current_turn(cards),
         true <- AcquiredTail.valid?(cards, turn),
         ^antecedent <- get_in(turn, ~w(reciprocalSuccession headTail result)) do
      Map.put(antecedent, "prior", get_in(turn, ~w(reciprocalSuccession predecessor)))
    else
      _ -> nil
    end
  end

  def interpolation_read(frame, cards, %{"frame" => identity, "digest" => digest} = request) do
    text = FurnishingSurface.read(cards)["text"]

    with true <- identity == frame["identity"] and digest == FurnishingSurface.digest(text),
         {:ok, setting} <- measuring_setting(request) do
      AtRestRestep.interpolation_read(cards, frame["holding"], setting, frame)
    else
      {:error, refusal} -> {:error, refusal}
      _ -> {:error, "Recover the current ROOMING Framing and signed String before measuring."}
    end
  end

  def interpolation_read(_, _, _), do: {:error, "Elect the current signed ROOMING and String."}

  defp measuring_setting(%{"gallery_extent" => extent, "gallery_locality" => locality})
       when is_binary(extent) and locality in ~w(one two) do
    case Float.parse(String.trim(extent)) do
      {value, ""} when value >= 0 -> {:ok, {:gallery, value, locality}}
      _ -> {:error, "Enter a finite nonnegative EX-TENT."}
    end
  end

  defp measuring_setting(%{"gallery_extent" => _}),
    do: {:error, "Elect a current Gallery Pocketing and enter a finite nonnegative EX-TENT."}

  defp measuring_setting(request), do: {:ok, request["index"]}

  @doc "Return a disposable Gallery appointment and its output in the existing signed ROOMING."
  def gallery_read(appointment, frame, plan, road, preceding, string, froms, custody) do
    stations = Map.new(Computatorium.stations(Computatorium.reference()), &{&1.id, &1})
    wall = TransverseCircuit.longhouse_wall()
    ninth = Computatorium.ninth_join()
    downward = NinthPerch.reciprocal_regard()
    [first | _] = path = road["path"]
    [before, last] = Enum.take(path, -2)
    receiving = road["receivingFrame"]
    carrier = string["carrier"]
    file = get_in(custody, ["authoredSource", "descriptor"])
    [voice] = CardThreshold.source()["paths"]["c-voice"]
    projection = road["projection"]["seven"]

    Map.merge(appointment, %{
      room: frame["room"]["id"],
      floor_source: frame["room"]["floorSource"],
      threshold_source: frame["room"]["thresholdSource"],
      frame: frame["identity"],
      pocket: plan["pocket"],
      address: plan["address"],
      source: Map.take(plan["authoringFrame"], ~w(revision region)),
      phase: :prospective,
      turn: plan["from"],
      bearing: plan["bearing"],
      first_purchase: %{
        source: "AtRestNativeIII.locative_receipts/1 · originating Pocketing",
        receipt: Map.take(frame["anchor"], ~w(door pocket address sequence)),
        preceding: if(preceding, do: Map.take(preceding, ~w(index aperture address)))
      },
      authored_file: if(file, do: Map.take(file, ~w(id source revision))),
      receiver_hold: :authorized_same_occurrence_supported_receiver,
      road_source: road["source"],
      receiving: road["receivingAddress"],
      output: %{
        particular: projection["particular"],
        projected: projection["three"]["projected"],
        return: projection["four"]["return"],
        remaining: projection["remaining"],
        inverse_residual: projection["reciprocalResidual"]
      },
      mounted: nil,
      material_effect: :none,
      charts:
        Map.new(~w(A B), fn chart ->
          sign = &CardRelationings.point(&1, chart)
          vector = &ClaspedSections.vector(&1, chart)
          corners = Enum.map(wall.face["corners"], sign)
          offices = ~w(stage flat-ninth cob-consoling gallery table)

          reading = %{
            stations: for(id <- offices, do: signed_station(stations[id], sign)),
            human: signed_station(stations["human-consoling"], sign),
            upstaging: %{
              voice: %{
                source: "twentieth-c-relationings.json#/paths/c-voice/0",
                line: Enum.map(voice, sign)
              },
              cage: %{
                identity: carrier["identity"],
                toes: Enum.map(carrier["nativeToes"], sign),
                projected_toes: Enum.map(carrier["projectedToes"], sign),
                inverse_residual: carrier["chartInverseResidual"]
              },
              strings: HeadTailRegistration.interim_strings(string, chart),
              six: gallery_six(froms, chart),
              framing: AtRestFiveStations.prospective_framing(chart),
              five: gallery_five(plan, receiving, before, last, chart),
              sail: CollarRegistration.sail_cloth(chart)
            },
            route: Enum.map([first, last], sign),
            return: Enum.map([last, first], sign),
            ninth: %{
              source: ninth.reference,
              forward: Enum.map(ninth.down_for_regarding, sign),
              reverse: Enum.map(ninth.reciprocal, sign),
              downward: %{
                source: downward.source,
                origin: sign.(downward.from),
                direction: vector.(downward.direction),
                toward: sign.(downward.toward)
              }
            },
            wall: %{
              source: wall.source,
              basis: Enum.map(wall.face["basis"], vector),
              corners: corners,
              contact:
                ProjectioningManifold.finite_incidence(
                  corners,
                  sign.(first),
                  vector.(sub(last, first))
                )
            },
            optics: AtRestGlass.screen_incidence(chart),
            terminal: NeedleMixingRegarding.terminal_orientation(chart)
          }

          {chart, reading}
        end)
    })
  end

  defp gallery_six(froms, chart) do
    case get_in(froms, [:charts, "A", :seat]) do
      %{from: seat, occasion: occasion} ->
        if reference = AtRestReceivingCourse.tongue_reference(seat, chart),
          do: Map.put(reference, :seat_occasion, occasion)

      _ ->
        nil
    end
  end

  defp gallery_five(plan, receiving, before, last, chart) do
    sign = &CardRelationings.point(&1, chart)
    origin = sign.(receiving["center"])
    basis = Enum.map(receiving["basis"], &ClaspedSections.vector(&1, chart))
    source = sign.(before)
    toward = sign.(last)
    corners = Enum.map(plan["plane"]["corners"], sign)
    local = CardThreshold.chart(toward, origin, basis)
    returned = CardThreshold.resolve(local, origin, basis)
    hit = ProjectioningManifold.finite_incidence(corners, source, sub(toward, source))

    %{
      source: "FurnishingSurface.road_registration/1 · current signed receiving frame",
      structural: FurnishingSurface.fifth_projection(chart),
      origin: origin,
      basis: basis,
      ordered_face: corners,
      from: source,
      toward: toward,
      local: local,
      return: returned,
      inverse_residual: norm(sub(returned, toward)),
      finite: hit,
      fifth_point: nil,
      mounted_transform: nil
    }
  end

  defp signed_station(station, sign) do
    %{
      id: station.id,
      source: station.source,
      point: sign.(station.point),
      origin: sign.(station.origin)
    }
  end

  def change(frame, saved, cards, %{"action" => action} = params, resolve) do
    text = FurnishingSurface.read(cards)["text"]
    revision = saved["revision"] || 0
    digest = FurnishingSurface.digest(text)

    with true <- frame["identity"] == params["frame"],
         true <- params["expected"] == revision do
      operation(action, frame, saved, params, cards, text, digest, resolve)
    else
      _ ->
        {:error,
         "The exact ROOMING Framing revision changed. Recover the current signed occasion."}
    end
  end

  def draft_binding(cards) do
    cards |> FurnishingSurface.read() |> Map.take(~w(text draftSource draftRegion)) |> key()
  end

  def admit_sweep(frame, saved, cards, proposal, ticket) do
    binding = draft_binding(cards)
    authored = FurnishingSurface.read(cards)["draftSource"]
    prior = frame["antecedent"]
    pocket = proposal["pocket"]
    address = proposal["address"]

    with %{
           "pending" => %{
             "id" => pending,
             "binding" => ^binding,
             "turn" => turn,
             "digest" => digest,
             "preparedReceiver" => ^pocket,
             "address" => ^address,
             "headComputation" => %{"comparisonReceipt" => head}
           },
           "two" => %{
             "binding" => ^binding,
             "authored" => %{"path" => path, "descriptor" => descriptor}
           },
           "election" => %{
             "id" => election,
             "receiver" => ^pocket,
             "address" => ^address,
             "predecessor" => predecessor,
             "pinReference" => pin,
             "materialConfirmation" => nil,
             "tailComputation" => %{"headComparison" => compared_head}
           }
         } <- saved,
         %{"path" => ^path, "descriptor" => ^descriptor} <- authored,
         true <-
           ((is_binary(head) and compared_head == head and turn == prior["turn"] and
               turn == proposal["from"]) &&
              digest == proposal["draftDigest"]) and predecessor == frame["anchor"],
         %{"frame" => identity, "pending" => ^pending, "election" => ^election, "pin" => ^pin} <-
           ticket,
         true <- identity == frame["identity"] do
      {:ok,
       %{
         "frame" => identity,
         "pending" => pending,
         "election" => election,
         "pin" => pin,
         "head" => head,
         "receiver" => pocket,
         "address" => address,
         "authoredRevision" => digest,
         "holding" => frame["holding"],
         "predecessor" => prior
       }}
    else
      _ ->
        {:error,
         "Recover the matching saved ROOMING election, Head, File and signed material LOCK."}
    end
  end

  def consume_sweep(lane, %{"frame" => identity, "pending" => pending} = admission, turn) do
    consumed_at = Map.take(turn, ~w(index aperture address))

    update_in(lane, ["roomingFashion", identity], fn saved ->
      saved
      |> Map.drop(~w(pending election))
      |> Map.update("revision", 1, &(&1 + 1))
      |> Map.update("consumed", %{pending => consumed_at}, &Map.put(&1, pending, consumed_at))
      |> Map.put("lastAcquisition", Map.put(admission, "turn", turn["index"]))
    end)
  end

  def consume_sweep(lane, nil, _turn), do: lane

  def pending_release?(saved, command) do
    case saved["pending"] do
      %{"digest" => digest, "turn" => turn} ->
        command["digest"] == digest and command["turn"] == to_string(turn)

      _ ->
        false
    end
  end

  def view("rooming", frame, saved) do
    %{
      "office" => "Correspondencing toward THIS ONE ROOMING",
      "room" => frame["room"],
      "framing" => Map.take(saved, ~w(one two)),
      "source" => @authority
    }
  end

  def view("pocketing", frame, _saved) do
    %{
      "office" => "Correspondencing toward THIS ONE POCKETING WITHIN THIS ONE ROOMING FROM HERE",
      "room" => frame["room"],
      "constituted" => frame["anchor"],
      "source" => @authority
    }
  end

  defp operation(
         "save",
         frame,
         saved,
         %{"locality" => office, "digest" => digest},
         cards,
         text,
         digest,
         resolve
       )
       when office in ["one", "two"] and is_binary(digest) do
    draft = FurnishingSurface.read(cards)

    with true <- String.trim(text) != "",
         true <- office == "one" or is_map(saved["one"]),
         {:ok, origin} <- authored(draft["draftSource"], resolve) do
      snapshot = %{
        "source" => frame[office]["source"],
        "address" => frame[office]["address"],
        "text" => text,
        "digest" => digest,
        "authored" => origin,
        "draftRegion" => draft["draftRegion"],
        "binding" => draft_binding(cards),
        "id" => key([frame["identity"], office, digest, origin, draft["draftRegion"]])
      }

      if snapshot == saved[office] do
        {:ok, saved}
      else
        next = Map.put(saved, office, snapshot)

        next =
          if office == "two" do
            # The content identifier can recur after A → B → A. Retain the
            # actual save occasion without making a no-op a new election.
            next
            |> Map.drop(~w(pending election undertakingNext))
            |> Map.put("twoOccurrence", (saved["revision"] || 0) + 1)
          else
            next
          end

        revised(next)
      end
    else
      _ ->
        {:error,
         "Save the exact authored String and its current Groundward source at the appointed locality."}
    end
  end

  defp operation(
         "pending",
         frame,
         saved,
         %{"locality" => "two", "draft" => id},
         cards,
         _text,
         digest,
         _resolve
       ) do
    binding = draft_binding(cards)

    case saved["two"] do
      %{"id" => ^id, "digest" => ^digest, "binding" => ^binding} = draft ->
        pending = %{
          "id" => key([frame["identity"], "pending", id]),
          "digest" => digest,
          "turn" => frame["antecedent"]["turn"],
          "draft" => id,
          "binding" => binding,
          "preparedReceiver" => draft["source"],
          "address" => draft["address"],
          "mountedPin" => nil,
          "headComputation" => ConjointZero.head_comparison(frame, draft)
        }

        if pending == saved["pending"],
          do: {:ok, saved},
          else: revised(saved |> Map.put("pending", pending) |> Map.delete("election"))

      _ ->
        {:error, "Save this exact String at locality TWO before electing PENDING UN-BUTTONING."}
    end
  end

  defp operation(
         "elect",
         frame,
         saved,
         %{"pending" => id, "receiver" => receiver},
         cards,
         _text,
         digest,
         _resolve
       ) do
    binding = draft_binding(cards)

    case saved["pending"] do
      %{
        "id" => ^id,
        "preparedReceiver" => ^receiver,
        "digest" => ^digest,
        "binding" => ^binding,
        "headComputation" => %{"comparisonReceipt" => head_receipt}
      } = pending
      when is_binary(head_receipt) ->
        election = %{
          "id" => key([frame["identity"], "election", id, receiver]),
          "receiver" => receiver,
          "address" => pending["address"],
          "predecessor" => frame["anchor"],
          "pinReference" => key([frame["anchor"], pending["address"], digest]),
          "materialConfirmation" => nil,
          "tailComputation" => ConjointZero.tail_comparison(frame, pending)
        }

        if election == saved["election"],
          do: {:ok, saved},
          else: revised(Map.put(saved, "election", election))

      %{"id" => ^id, "preparedReceiver" => ^receiver, "digest" => ^digest, "binding" => ^binding} ->
        {:error, "Re-appoint PENDING UN-BUTTONING at TWO to close its Head comparison first."}

      _ ->
        {:error, "Recover the same elected Pocketing and exact pending String."}
    end
  end

  defp operation(
         "confirm",
         _frame,
         saved,
         %{"election" => id, "receiver" => receiver, "pin" => pin},
         cards,
         _text,
         digest,
         _resolve
       ) do
    binding = draft_binding(cards)

    if match?(%{"id" => ^id, "receiver" => ^receiver, "pinReference" => ^pin}, saved["election"]) &&
         match?(%{"digest" => ^digest, "binding" => ^binding}, saved["pending"]) do
      {:error, @held}
    else
      {:error, "Refused substituted Pocketing, stale PINNING or changed authored revision."}
    end
  end

  defp operation("unbutton", _frame, _saved, _params, _cards, _text, _digest, _resolve),
    do: {:error, "UN-BUTTONING is premature before the particular Pocketing Confirmationing."}

  defp operation(_, _, _, _, _, _, _, _),
    do: {:error, "Elect a current ROOMING Fashioning office."}

  defp authored(nil, _), do: {:ok, %{"kind" => "local-string"}}

  defp authored(%{"path" => path, "descriptor" => descriptor}, resolve) do
    with {:ok, ^descriptor} <- resolve.(path, descriptor) do
      {:ok, %{"kind" => "groundward-file", "path" => path, "descriptor" => descriptor}}
    end
  end

  defp authored(_, _), do: {:error, :authored}

  defp locality(office, source, address) do
    ref = CardThreshold.pocket_reference(source, address, "A")

    %{
      "office" => office,
      "source" => ref["source"],
      "address" => address,
      "pointA" => ref["point"],
      "pointB" => CardRelationings.point(ref["point"], "B"),
      "inverseA" => ref["reciprocalReturn"],
      "constituted" => nil
    }
  end

  defp revised(saved), do: {:ok, Map.update(saved, "revision", 1, &(&1 + 1))}
  defp key(term), do: FurnishingSurface.digest(:erlang.term_to_binary(term, [:deterministic]))
end
