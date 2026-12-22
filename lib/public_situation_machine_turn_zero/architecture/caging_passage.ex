defmodule PublicSituationMachineTurnZero.Architecture.CagingPassage do
  @moduledoc "Keep Caging, tracing and Stitching with their own source custody."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, SameMaterialSource}
  alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance

  @workshop JanusiteInheritance.model(JanusiteInheritance.new())

  def specimen, do: @workshop

  def read(cards, chart) do
    point = &CardRelationings.point(&1, chart)
    source = @workshop.source_line

    letters =
      Enum.map(@workshop.letters, fn letter ->
        %{
          identity: letter.id,
          toes:
            Enum.map(letter.toes, &%{office: &1.id, address: &1.address, point: point.(&1.point)}),
          overhead_guide_specimen: Map.take(letter.loop, [:id, :stitch])
        }
      end)

    %{
      office: "CUBICAL Letter Caging · passaging FROM HERE THROUGH INTO OVER ACROSS THERE",
      entrance: "XT TO XT RAIL LINE FROM HERE",
      exit: "XT TO YT issuing point FROM HERE",
      return: "XT TOWARD YT ALONG THROUGH YT TO XT",
      stand: "Separate straight Doll Upstanding Stand",
      trace:
        "COB traces the supplied letter extent through the Looking THROUGHING THROUGHING Glass Wall.",
      stitch:
        "The Doll stitches two Toes onto the Road through loops. The head has its own Rail guide.",
      workshop: %{
        source: "JanusiteInheritance.model/1 · R28 shared lettering and COB trace",
        line_id: source.id,
        matched_cob_source: @workshop.cob_course.points == source.points,
        xt_entrance_specimen: Enum.map(@workshop.inheritance.inaugural_xt.points, point),
        issuing_endpoint: point.(List.last(source.points)),
        letters: letters,
        guide_rail: Enum.map(@workshop.guide_rail, point)
      },
      authored: recorded(cards, point),
      required:
        "Signed Rail-to-Caging entrance and issuing face, mounted Toe loops and shared straight Wall locus."
    }
  end

  defp recorded(cards, point) do
    with %{marks: marks, turn: turn} <- SameMaterialSource.read(cards) do
      receipt = turn["reciprocalSuccession"]
      road = receipt["road"]

      toe_order =
        Enum.map(marks, fn mark ->
          %{
            address: mark["address"],
            mark_identity: mark["identity"],
            offices: ["leading", "trailing"]
          }
        end)

      adjacency =
        marks
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.map(fn [prior, next] ->
          %{trailing: prior["identity"], leading: next["identity"]}
        end)

      %{
        turn: turn["index"],
        road: road["registration"],
        boundaries: Enum.map([hd(road["path"]), List.last(road["path"])], point),
        count: length(marks),
        toe_order: toe_order,
        adjacency: adjacency,
        three_nines: three_nines(toe_order, adjacency),
        tail_of_string: point.(receipt["headTail"]["tail"]["point"]),
        mounted_stitches: nil
      }
    end
  end

  defp three_nines(occurrences, adjacency) when length(occurrences) == 27 do
    groups =
      occurrences
      |> Enum.chunk_every(9)
      |> Enum.with_index(fn group, index ->
        %{addresses: Enum.map(group, & &1.address), internal: Enum.slice(adjacency, index * 9, 8)}
      end)

    %{
      groups: groups,
      bridges:
        Enum.map([9, 18], fn trailing ->
          %{addresses: [trailing, trailing + 1], toes: Enum.at(adjacency, trailing - 1)}
        end)
    }
  end

  defp three_nines(_, _), do: nil
end
