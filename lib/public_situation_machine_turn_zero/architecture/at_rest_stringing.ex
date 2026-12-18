defmodule PublicSituationMachineTurnZero.Architecture.AtRestStringing do
  @moduledoc "The ordinary signed draft and its exact source-local material readback."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardRelationings,
    ClaspedSections,
    ClosingFraming,
    Computatorium,
    ConjointDiorama,
    FurnishingSurface,
    HeadTailRegistration,
    RibbonSection,
    SeamContacts,
    SeatEqualization,
    TerminalBearinging,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding

  def read(cards, sources, holding) do
    draft = FurnishingSurface.read(cards)["text"]
    turn = TheatreStanding.current_turn(cards)
    seam = Computatorium.reference().seam
    valve = ClaspedSections.valve()
    receipt = receipt(cards)

    %{
      draft: draft,
      draft_revision: FurnishingSurface.digest(draft),
      draft_source: get_in(FurnishingSurface.read(cards), ["draftSource", "descriptor"]),
      eligible: authorized?(cards, holding),
      turn: turn && turn["index"],
      pocket: receipt && receipt.pocket,
      section: section(cards, draft, seam),
      acquired: acquired(cards, turn),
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
        cage = RibbonSection.section(road)
        native = cage["native"]
        records = HeadTailRegistration.read(proposal, road, TheatreStanding.current_turn(cards))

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

  defp acquired(%{"piece" => %{"id" => id}}, %{"index" => index} = turn) do
    path =
      case turn["anchored"] do
        %{"fromFace" => face, "curvature" => %{"path" => points}} when face in ["A", "B"] ->
          Enum.map(points, &CardRelationings.native_point(&1, face))

        _ ->
          nil
      end

    %{material: id, turn: index, source: turn["pocket"], revision: turn["revision"], path: path}
  end

  defp acquired(_, _), do: nil
end
