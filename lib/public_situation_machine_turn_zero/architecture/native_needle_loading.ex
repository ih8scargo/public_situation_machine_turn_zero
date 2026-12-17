defmodule PublicSituationMachineTurnZero.Architecture.NativeNeedleLoading do
  @moduledoc "Prospective same-Holding join from one authored mark to its existing Cage face."

  alias PublicSituationMachineTurnZero.Architecture.{AtRestStringing, FurnishingSurface}

  def read(cards, holding, binding, cages, registered_extent \\ nil) do
    surface = FurnishingSurface.read(cards)
    ledger = surface["authoredMarks"] || %{}
    source = ledger["source"] || %{}
    draft_source = surface["draftSource"] || %{}

    with true <- AtRestStringing.authorized?(cards, holding),
         true <- is_binary(holding),
         true <- is_map(binding) and is_binary(binding[:path]),
         true <- is_map(source) and is_map(source["descriptor"]),
         true <- source["path"] == binding[:path],
         true <- same_file?(source["descriptor"], binding[:file]),
         true <- draft_source["descriptor"] == source["descriptor"],
         revision when is_binary(revision) <- ledger["revision"],
         true <- revision == FurnishingSurface.digest(surface["text"]),
         [mark | _] <- Enum.filter(ledger["marks"] || [], &valid_mark?(&1, surface["text"])),
         [face] <-
           Enum.filter(cages, fn face ->
             letter = Map.get(face, :letter) || face["letter"]
             id = Map.get(face, :id) || face["id"]
             letter == mark["mark"] and is_binary(id)
           end) do
      %{
        standing: "prospective-authenticated-Needle-Loading",
        holding: holding,
        source_file: Map.take(source["descriptor"], ~w(source revision)),
        source_path: source["path"],
        source_revision: source["descriptor"]["revision"],
        authored_revision: revision,
        mark: Map.take(mark, ~w(identity mark address cumulativeCount)),
        cage_face: Map.get(face, :id) || face["id"],
        chart: binding[:chart],
        receiver_revision: binding[:receiver],
        registered_extent: registered_extent,
        issuing: nil,
        material_transfer: nil,
        refusal:
          if(is_number(registered_extent), do: nil, else: "registered-Loading-extent-unavailable")
      }
    else
      _ ->
        %{
          standing: "refused",
          source_file: nil,
          mark: nil,
          cage_face: nil,
          registered_extent: registered_extent,
          issuing: nil,
          material_transfer: nil,
          refusal:
            "Current same-Holding authored File, mark revision, ordered Cage face, or Needle appointment did not join."
        }
    end
  end

  defp valid_mark?(%{"identity" => identity, "mark" => mark, "address" => address}, text)
       when is_binary(identity) and is_binary(mark) and is_integer(address) and address > 0 do
    Enum.at(String.graphemes(text), address - 1) == mark
  end

  defp valid_mark?(_, _), do: false

  defp same_file?(source, file) when is_map(file) do
    source["source"] == file["source"] and source["revision"] == file["revision"]
  end

  defp same_file?(_, _), do: false
end
