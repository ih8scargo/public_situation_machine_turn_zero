defmodule PublicSituationMachineTurnZero.Architecture.AtRestStringing do
  @moduledoc "The ordinary signed draft and its exact source-local material readback."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AnchoredProjectioning,
    AtRestNativeIII,
    AuthoredPlacement,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    ClosingFraming,
    CollarRegistration,
    InauguralComingAboard,
    ResponsiveApproach,
    Computatorium,
    ConjointDiorama,
    ConstitutionalAlignment,
    FirstXtLineage,
    FurnishingSurface,
    HeadTailRegistration,
    RetainedFifth,
    RibbonSection,
    SameMaterialSource,
    SeamContacts,
    SeatEqualization,
    TerminalBearinging,
    TheatreMotor,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon
  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

  def read(cards, sources, holding) do
    draft = FurnishingSurface.read(cards)["text"]
    turn = TheatreStanding.current_turn(cards)
    seam = Computatorium.reference().seam
    valve = ClaspedSections.valve()
    receipt = receipt(cards)
    returned = returned_section(cards, holding)

    %{
      draft: draft,
      draft_revision: FurnishingSurface.digest(draft),
      draft_source: get_in(FurnishingSurface.read(cards), ["draftSource", "descriptor"]),
      eligible: authorized?(cards, holding),
      turn: turn && turn["index"],
      pocket: receipt && receipt.pocket,
      section: section(cards, draft, seam),
      acquired: acquired(cards, turn, returned),
      returned_section: returned,
      wall_election: wall_election(cards, holding),
      terminal_transport: TerminalBearinging.read(cards),
      table: FurnishingSurface.ordinary_table(cards),
      mixing: sources["mixing-down-under"].shapes,
      floor: sources["gallery-floor"].shapes,
      body: Enum.map(sources["seated-human"].shapes, & &1.points),
      valve: Map.take(valve, [:native_margin, :relieved_margin, :installed_actuation]),
      seams: SeamContacts.read(seam, "A"),
      lineage: %{
        from: "traversaling furnishing tuple ship",
        toward: "furnishing traversaling tuple ship",
        mounted: false
      }
    }
  end

  def original_point(cards, holding) do
    if authorized?(cards, holding) do
      proposal = FurnishingSurface.ordinary_proposal(cards)

      accepted =
        get_in(TheatreStanding.current_turn(cards), ["reciprocalSuccession", "authoredPlacement"])

      case AuthoredPlacement.draft(cards, proposal) do
        %{stamp: stamp, marks: marks, original: original, stale: stale} ->
          %{
            stamp: stamp,
            marks: Enum.map(marks, &Map.take(&1, ~w(identity mark address))),
            original: original,
            stale: stale,
            accepted: accepted,
            occasion: FurnishingSurface.ordinary_occasion(cards)
          }

        nil ->
          if accepted, do: %{accepted: accepted}
      end
    end
  end

  def elect_original_point(owner, cards, holding, expected, params) do
    with true <- authorized?(cards, holding),
         true <- params["occasion"] == FurnishingSurface.ordinary_occasion(cards),
         {:ok, original} <-
           AuthoredPlacement.elect(cards, FurnishingSurface.ordinary_proposal(cards), params) do
      if FurnishingSurface.read(cards)["originalPlacement"] == original do
        {:ok, cards}
      else
        data = Map.take(params, ~w(occasion mark placement_stamp local))

        Grounding.card_event(
          owner,
          :ft,
          "ordinary_regarding",
          Map.merge(data, %{
            "action" => "authored_point",
            "expected_standing" => expected,
            "expected_sequence" => cards["sequence"],
            "expected_holding" => holding
          }),
          cards
        )
      end
    else
      {:error, _} = error -> error
      _ -> {:error, "Recover the same current signed authored source and Holding."}
    end
  end

  def save(owner, cards, %{"text" => text, "occasion" => occasion} = params)
      when is_binary(text) and byte_size(text) <= 4096 do
    with {:ok, %{"folder" => %{"id" => holding}}} <- Grounding.read(owner),
         true <- authorized?(cards, holding),
         true <- FurnishingSurface.ordinary_occasion(cards) == occasion do
      Grounding.card_event(
        owner,
        :ft,
        "ordinary_text",
        %{
          "text" => text,
          "turn" => to_string(SeatEqualization.read(cards)["turn"]),
          "expected_holding" => holding,
          "expected_sequence" => cards["sequence"],
          "expected_occasion" => occasion,
          "draft_source" => params["draft_source"]
        },
        cards
      )
    else
      _ ->
        {:error,
         "Recover the same signed Holding, confirmed Pocketing and current authored revision before Fashioning."}
    end
  end

  def save(_, _, _),
    do: {:error, "Recover an appointed local text draft and its current revision."}

  def ceiling_prospect(cards, sources, holding, %{
        "text" => text,
        "target" => "nextApproachingCeiling",
        "occasion" => occasion
      })
      when is_binary(text) and byte_size(text) <= 4096 do
    with true <- authorized?(cards, holding),
         true <- FurnishingSurface.ordinary_occasion(cards) == occasion,
         true <- String.trim(text) != "",
         {:ok, prospective} <-
           FurnishingSurface.ordinary_draft(cards, %{
             "text" => text,
             "turn" => to_string(SeatEqualization.read(cards)["turn"]),
             "expected_occasion" => occasion
           }),
         %{section: %{} = section, draft_revision: revision, turn: turn} <-
           read(prospective, sources, holding) do
      {:ok,
       %{
         target: cards |> ConjointDiorama.framing("A") |> ClosingFraming.current() |> List.last(),
         occasion: occasion,
         revision: revision,
         turn: turn,
         section:
           section
           |> Map.take([:road, :registration, :interval, :path, :head, :tail])
           |> Map.put(:path_b, Enum.map(section.path, &CardRelationings.point(&1, "B"))),
         closure: nil,
         receipt: nil
       }}
    else
      _ -> {:error, "Fashion a String at this signed Table and current material revision."}
    end
  end

  def ceiling_prospect(_, _, _, _),
    do: {:error, "Elect THIS NEXT APPROACHING CEILING FROM HERE and recover its current draft."}

  def authorized?(cards, holding) do
    case receipt(cards) do
      %{holding: ^holding} when is_binary(holding) -> FurnishingSurface.ordinary?(cards)
      _ -> false
    end
  end

  defp receipt(cards), do: AtRestNativeIII.read(cards, AtRestNativeIII.initial()).receipt

  defp section(_cards, "", _seam), do: nil

  defp section(cards, _text, seam) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)

    case road do
      %{"path" => [_, _ | _] = path} ->
        {records, cage} =
          HeadTailRegistration.read_with_section(
            proposal,
            road,
            TheatreStanding.current_turn(cards)
          )

        native = cage["native"]

        %{
          road: road["identity"],
          registration: road["registration"],
          path: path,
          interval: road["interval"],
          developed: road["developed"],
          addresses: road["addresses"],
          head: records["head"],
          tail: records["tail"],
          receiver: records["receiving"],
          toes: [native["leadingToe"], native["trailingToe"]],
          ribbon: native["ribbon"],
          cage: cage["id"],
          contact: SeamContacts.finite_course(seam, path, "A")
        }

      _ ->
        nil
    end
  end

  # Read the filed carrier independently of the prospective draft. The next
  # AcquiredTail.previous check consumes this terminal only on a later TURN.
  def returned_section(cards, holding) do
    with true <- authorized?(cards, holding),
         %{turn: %{"ship" => ^holding, "reciprocalSuccession" => r} = t, frame: frame, binding: b} <-
           SameMaterialSource.read(cards),
         %{"current" => occurrence} when is_binary(occurrence) <- r["tailLink"],
         %{"path" => [_, _ | _]} = road <- r["road"],
         %{} = head <- get_in(cards, ["inaugural_coming_aboard", "firstHead"]),
         true <-
           r["ribbonSection"] ==
             RibbonSection.binding(road, holding, b.turn, b.material, b.term, head),
         %{current: current, purchase_from: prior} <- AcquiredTail.course(cards, t, "A"),
         %{phase: phase, purchase: purchase, tail: terminal} when phase in ~w(confirmed retained) <-
           RetainedFifth.read(cards, t, "A"),
         true <- terminal == current.tail and terminal == ConstitutionalAlignment.terminal(t),
         [_, _, _] = filed <- t["return"],
         true <- filed == t["anchored"]["return"] and filed == road["fromFrame"]["center"],
         %{
           "A" => %{"point" => ^terminal, "direction" => [_, _, _]},
           "B" => %{"direction" => [_, _, _]}
         } = directions <- r["headTail"]["tail"]["charts"],
         true <- directions["B"]["point"] == CardRelationings.point(terminal, "B"),
         %{"native" => native} <- RibbonSection.section(road),
         [lead, trail] = toes <- List.last(frame.faces_and_toes),
         true <- lead != trail and toes == r["headTail"]["carrier"]["nativeToes"],
         true <- frame.registration == r["stringingCustody"]["sourceLetter"] do
      charts =
        for chart <- ~w(A B), into: %{} do
          point = &CardRelationings.point(&1, chart)

          vector =
            &PublicSituationMachineTurnZero.Workshop.MaterialRibbon.sub(
              point.(&1),
              point.([0, 0, 0])
            )

          {chart,
           %{
             basis: Enum.map(road["receivingFrame"]["basis"], vector),
             direction: directions[chart]["direction"],
             section_end: point.(native["toward"]["origin"]),
             leading: point.(lead),
             trailing: point.(trail),
             filed_return: point.(filed),
             terminal: point.(terminal),
             inherited_from: prior && point.(prior)
           }}
        end

      %{
        section: frame.registration,
        wall_calibration:
          wall_calibration(cards, t, road, r["headTail"]["carrier"]["projectedToes"]),
        holding: holding,
        file: b.file,
        pocket: b.pocket,
        address: b.address,
        turn: b.turn,
        material: b.material,
        revision: b.term,
        occurrence: occurrence,
        predecessor: r["tailLink"]["prior"],
        inherited_occurrence:
          if(prior,
            do:
              get_in(
                Enum.at(cards["traversaling_purchase"]["turns"], -2),
                ~w(reciprocalSuccession tailLink current)
              )
          ),
        opening: purchase["opening"],
        phase: phase,
        head: r["authoredHead"]["identity"],
        charts: charts,
        landing_receipt: nil,
        next_origin: nil,
        next_toe: nil,
        debit: nil
      }
    else
      _ -> nil
    end
  end

  # A Theatre election belongs to the next prospective office. Never infer one
  # from an acquired anchor, an ordinary saved TWO or the other owner's FOUR.
  def wall_election(cards, holding) when is_binary(holding) do
    with true <- cards["developed_pretend"],
         %{"ship" => ^holding, "index" => index, "anchored" => %{"index" => anchor}} <-
           TheatreStanding.current_turn(cards),
         %{
           "from" => ^index,
           "preceding" => ^anchor,
           "surface" => "table",
           "wall" => "wall",
           "pocket" => id,
           "address" => [_, _] = address,
           "origin" => origin,
           "fraction" => f
         } = e <-
           get_in(cards, ~w(theatre_standing election)),
         [%{"key" => ^id} = pocket | _] <- ClaspedPassage.elected_pockets(cards),
         true <-
           cards["pocket"] == pocket and
             cards["pocket_reference"] == %{"pocket" => id, "address" => address},
         true <- SeventeenthReference.bounded_address?(address),
         true <- Enum.any?(CardThreshold.source()["material"], &(&1["fraction"] == f)),
         %{"point" => ^origin, "reciprocal" => other} <-
           CardThreshold.pocket_reference(pocket, address, "A"),
         %{"ready" => true, "election" => ^e} <- TheatreMotor.read_rule(cards),
         :ok <- TheatreMotor.qualify(cards, %{"id" => id}) do
      %{
        from: index,
        preceding: anchor,
        pocket: id,
        address: address,
        fraction: f,
        origin: %{"A" => origin, "B" => other},
        acquired: false
      }
    else
      _ -> nil
    end
  end

  def wall_election(_, _), do: nil

  # A retained tunnel carries its opening's calibration. Replaying it as a
  # fresh aperture from the last terminal would change the departure frame.
  defp wall_calibration(cards, turn, road, projected_toes) do
    turns = cards["traversaling_purchase"]["turns"]
    index = turn["index"]
    pocket = turn["aperture"]
    address = turn["address"]
    wall = CardMotor.source()["wall"]

    with %{"openedAt" => n, "pocket" => ^pocket} when is_integer(n) and n > 0 and n <= index <-
           turn["succession"]["tunnel"],
         %{"index" => ^n, "ship" => ship, "plane" => plane, "regarding" => regarding} = opening <-
           Enum.at(turns, n - 1),
         true <- ship == turn["ship"] and plane == turn["plane"],
         previous = if(n > 1, do: Enum.at(turns, n - 2)),
         base = AnchoredProjectioning.registration(n, previous, plane, regarding),
         true <- base == opening["anchored"],
         true <- turn["anchored"] == carried_anchor(base, turn, Enum.at(turns, -2)),
         true <- base["developed"] == road["developed"] and base["six"] == road["chord"],
         true <- turn["groundwardZero"] == TraversalingPurchase.medium()["zero"],
         true <- turn["sacral"] == CardRelationings.continuing()["pivot"]["sacral"],
         true <- base["index"] == [n, pocket, address],
         [lead, trail] <- projected_toes do
      anchor = turn["anchored"]

      signed =
        for chart <- ~w(A B), into: %{} do
          point = &CardRelationings.point(&1, chart)

          {chart,
           %{
             card: CardMotor.face(6, chart)["id"],
             path: Enum.map(wall["path"], point),
             projected_leading: point.(lead),
             projected_trailing: point.(trail),
             inherited: point.(anchor["inheritedProjectioning"]),
             zero: point.(turn["groundwardZero"]),
             sacral: point.(turn["sacral"])
           }}
        end

      %{
        receiver: opening_receiver(cards, turns, opening),
        wall: Map.take(wall, ~w(id bearing legs source alignment)),
        charts: signed,
        index: [index, pocket, address],
        preceding: anchor["preceding"],
        opened_at: n,
        from_face: anchor["fromFace"],
        calibration: anchor["calibrationing"],
        developed: anchor["developed"],
        chord: anchor["six"],
        seven: anchor["seven"]
      }
    else
      _ -> nil
    end
  end

  # A FROM WITHIN successor changes the pocket, never the issuing Seat.
  defp opening_lock(cards, ship, pocket, address, origin) do
    first = cards["inaugural_coming_aboard"]["evidence"]
    door = first["door"]

    approach =
      ResponsiveApproach.restore(%{
        yaw: first["regarding"],
        human_pivot: first["pivot"],
        seated_plane: first["monitor"]
      })

    # Replay optics with the original input ordinates. Filing may normalize
    # integer coordinates to floats even though the address is unchanged.
    input = get_in(cards, ~w(inaugural_coming_aboard successor address)) || address

    with true <- input == address,
         {:ok, lock} <- InauguralComingAboard.prospect(door, pocket, input, approach) do
      case cards["inaugural_coming_aboard"]["successor"] do
        nil when lock == first ->
          {lock, origin["confirmation"]}

        %{
          "holding" => ^ship,
          "door" => ^door,
          "source" => ^pocket,
          "address" => assigned,
          "receiver" => signed,
          "placement" => "from-within",
          "materialReceipt" => nil,
          "predecessor" => prior
        } = successor
        when assigned == address and signed == lock ->
          with %{"reference" => reference, "reading" => ^first} <-
                 Enum.find(cards["events"], &(&1["operation"] == "inaugural_confirm")),
               true <-
                 prior == %{
                   "occasion" => origin["confirmation"],
                   "reference" => reference,
                   "pocket" => first["pocket"],
                   "commitment" =>
                     FurnishingSurface.digest(:erlang.term_to_binary(first, [:deterministic]))
                 },
               %{"reading" => ^successor, "occasion" => n, "side" => "A"} = event <-
                 Enum.find(cards["events"], &(&1["operation"] == "inaugural_successor")),
               sequence when is_integer(sequence) <- successor["sequence"],
               true <-
                 n > origin["confirmation"] and n == sequence + 1 and n <= cards["sequence"],
               ^event <- Enum.at(cards["events"], cards["sequence"] - n) do
            {lock, n}
          else
            _ -> nil
          end

        _ ->
          nil
      end
    else
      _ -> nil
    end
  end

  # The first Door lock can only attest its own opening. A retained TURN
  # inherits that registration, never another Cup placement or Screen mount.
  defp opening_receiver(
         cards,
         turns,
         %{"index" => 1, "ship" => ship, "aperture" => pocket, "address" => address} = opening
       ) do
    with %{} = origin <- FirstXtLineage.issuing_origin(cards, ship),
         %{"inaugural" => ^origin, "receiver" => [^pocket, ^address]} =
           purchase <- get_in(opening, ~w(reciprocalSuccession fifth purchase)),
         {%{"door" => door} = lock, occasion} <-
           opening_lock(cards, ship, pocket, address, origin),
         true <- occasion < purchase["establishedAt"],
         %{"cupToCollar" => cup} = collar <- CollarRegistration.acquired(turns, opening, "A"),
         true <-
           purchase["cloth"] == cup["transported"] and
             purchase["clothSource"] == cup["sailclothSource"] and
             purchase["openingTail"] == collar["pinning"]["terminal"] and
             purchase["four"] == opening["plane"]["corners"],
         true <- opening["groundwardZero"] == TraversalingPurchase.medium()["zero"] do
      plane = opening["plane"]
      normal = List.last(plane["basis"])
      offset = MaterialRibbon.sub(opening["groundwardZero"], plane["center"])

      charts =
        for side <- ~w(A B), into: %{} do
          signed = CollarRegistration.acquired(turns, opening, side)

          {side,
           %{
             aperture: Enum.map(purchase["four"], &CardRelationings.point(&1, side)),
             tail: signed["pinning"]["terminal"],
             lines: Map.take(signed, ~w(xtTowardYt ytTowardYt ytToXt xtToXt)),
             registration:
               Map.take(
                 signed["cupToCollar"],
                 ~w(cupSource cup collarSource collar sailclothSource purchases transported signedDegrees inverseResidual)
               )
           }}
        end

      %{
        zero_plane_depth: MaterialRibbon.dot(offset, normal),
        door: door,
        confirmation: occasion,
        pivot: lock["pivot"],
        bearing: lock["bearing"],
        charts: charts,
        cup_placement: nil,
        elected_receiver: nil,
        rear_frame: nil,
        resounding: nil,
        unbuttoning: nil,
        material_acceptance: nil
      }
    else
      _ -> nil
    end
  end

  defp opening_receiver(_, _, _), do: nil

  defp carried_anchor(base, %{"succession" => %{"office" => "retained-tunnel"}} = turn, prior)
       when is_map(prior) do
    Map.merge(base, %{
      "index" => [turn["index"], turn["aperture"], turn["address"]],
      "preceding" => [prior["index"], prior["aperture"], prior["address"]],
      "office" => "Accumulationing ALONG the acquired tunnel"
    })
  end

  defp carried_anchor(base, _, _), do: base

  defp acquired(%{"piece" => %{"id" => id}}, %{"index" => index} = turn, returned) do
    path =
      case turn["anchored"] do
        %{"fromFace" => face, "curvature" => %{"path" => points}} when face in ["A", "B"] ->
          Enum.map(points, &CardRelationings.native_point(&1, face))

        _ ->
          nil
      end

    # The acquired revision belongs to the receipt, even after drafting again.
    revision = if returned, do: returned.revision, else: turn["revision"]
    %{material: id, turn: index, source: turn["pocket"], revision: revision, path: path}
  end

  defp acquired(_, _, _), do: nil
end
