defmodule PublicSituationMachineTurnZero.Architecture.AtRestStanchion do
  @moduledoc "Read the same ordinary Horse Stanchion and XT TOWARD YT law from either owner's HERE."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    CardRelationings,
    CollarRegistration,
    ConstitutionalAlignment,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    SameNeedleAssembly,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]

  def read(nil, _cards, _restep, _chart), do: nil

  def read(ground, cards, restep, chart) do
    sign = &CardRelationings.point(&1, chart)
    seated = FirstXtLineage.issuing_origin(cards, ground.holding)

    %{
      apparatus: "Horse Stanchion and Aperture · common ordinary law",
      occurrence: ground.occurrence,
      reference: reference_line(chart),
      own_seat: if(seated, do: sign.(seated["seat"])),
      elected_door: get_in(ground, [:locative, :door]),
      acquired: acquired(ground, cards, chart),
      prepared: prepared(ground, cards, restep, chart),
      mounted_axis: nil,
      shared_aperture: nil,
      physical_pinnings: nil
    }
  end

  @doc "The fixed source line for the ordinary Horse Stanchion comparison."
  def reference_line(chart) do
    medium = TraversalingPurchase.medium()
    Enum.map([medium["groundward"], medium["seat"]], &CardRelationings.point(&1, chart))
  end

  def prepared_source(
        %{turn: turn, folder: folder, files: %{prepared: %{status: "registered", file: file}}},
        %{
          prepared:
            %{
              preceding: turn,
              documented_source: %{"path" => path, "descriptor" => descriptor}
            } = prepared
        }
      ) do
    if file == DirectedHarbor.seal({:file_file, folder, path, descriptor}), do: prepared
  end

  def prepared_source(_, _), do: nil

  defp acquired(ground, cards, chart) do
    with %{
           turn: index,
           term: term,
           holding: holding,
           files: %{acquired: %{status: "registered"}}
         } <- ground,
         %{
           "index" => ^index,
           "ship" => ^holding,
           "reciprocalSuccession" => %{"revision" => ^term}
         } =
           current <- TheatreStanding.current_turn(cards),
         true <- AcquiredTail.valid?(cards, current),
         turns = TraversalingPurchase.course(cards)["turns"],
         %{"openedAt" => opening} = collar <- CollarRegistration.acquired(turns, current, chart),
         %{"plane" => %{"corners" => corners}} <- Enum.find(turns, &(&1["index"] == opening)) do
      signed = Enum.map(corners, &CardRelationings.point(&1, chart))
      phase = if opening == index, do: "acquired opening", else: "retained opening"

      with %{} = read <- line(collar, signed, index, term, phase, ground),
           do: Map.put(read, :opening_turn, opening)
    else
      _ -> nil
    end
  end

  defp prepared(ground, cards, restep, chart) do
    with %{draft_revision: term, preceding: turn, signed_corners: %{^chart => corners}} <-
           prepared_source(ground, restep),
         %{"draftDigest" => ^term, "from" => ^turn, "apertureOffice" => "new"} = proposal <-
           FurnishingSurface.ordinary_proposal(cards),
         %{} = collar <-
           CollarRegistration.prospective(
             proposal,
             ConstitutionalAlignment.read(cards, chart),
             chart
           ) do
      line(collar, corners, turn, term, "authored PRETEND", ground)
    else
      _ -> nil
    end
  end

  defp line(
         %{"xtTowardYt" => [xt, yt] = forward, "ytToXt" => [yt, xt] = back},
         corners,
         turn,
         term,
         phase,
         ground
       ) do
    %{
      occurrence: ground.occurrence,
      turn: turn,
      term: term,
      phase: phase,
      forward: forward,
      inverse: back,
      direction: sub(yt, xt),
      reverse_direction: sub(xt, yt),
      aperture: corners,
      local_incidence: SameNeedleAssembly.opening_incidence(forward, corners),
      inverse_incidence: SameNeedleAssembly.opening_incidence(back, corners)
    }
  end

  defp line(_, _, _, _, _, _), do: nil
end
