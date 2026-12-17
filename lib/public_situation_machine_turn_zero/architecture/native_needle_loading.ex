defmodule PublicSituationMachineTurnZero.Architecture.NativeNeedleLoading do
  @moduledoc "Read one elected authored occurrence against its ordered prepared Cage face."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStringing,
    CardRelationings,
    FurnishingSurface,
    ProjectioningManifold,
    SameMaterialSource,
    ZerothIssuing
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, scale: 2, sub: 2]

  @pocket "rooming:pretend/01/pocketing/02"

  def read(cards, holding, binding, cages) do
    with %{source: source, marks: marks, monitor_to_seat: geometry} <-
           prepared_source(cards, holding, binding) do
      case binding[:occurrence] do
        nil ->
          Map.merge(refused("Elect one authored occurrence and its ordered Cage face."), %{
            source: source,
            marks: marks
          })

        occurrence ->
          read_occurrence(occurrence, source, marks, cages, geometry, binding)
      end
    else
      _ ->
        refused(
          "Current same-Holding authored File, mark revision, ordered Cage face, or Needle appointment did not join."
        )
    end
  end

  defp prepared_source(cards, holding, %{chart: chart, issuing: issuing} = binding)
       when chart in ~w(A B) do
    surface = FurnishingSurface.read(cards)
    ledger = surface["authoredMarks"]
    path = binding[:path]
    file = binding[:file]
    text = surface["text"]

    with true <- AtRestStringing.authorized?(cards, holding),
         true <- is_list(path) and is_map(file) and is_list(binding[:receiver]),
         %{
           binding: %{turn: index, predecessor: prior, pocket: @pocket, token: token},
           turn: %{"ship" => ^holding}
         } <- SameMaterialSource.read(cards),
         true <- index == binding[:standing],
         %{current_file: current, originating_file: previous, needle_occasion: needle} <- issuing,
         true <- current.turn == index and previous.turn == prior,
         true <- current.path == path and current.file_id == file["id"],
         true <- current.file == Map.take(file, ~w(source revision)),
         %{pointer: pointer, computer: computer, seat: seat} <- issuing,
         true <- pointer == ZerothIssuing.loading_pointer(token) and is_integer(needle),
         %{
           "source" => %{"path" => ^path, "descriptor" => descriptor} = draft,
           "revision" => revision,
           "region" => %{"holding" => ^holding, "turn" => ^index, "pocket" => @pocket},
           "marks" => marks
         } <- ledger,
         ^draft <- surface["draftSource"],
         true <- Map.take(descriptor, Map.keys(file)) == file,
         true <- is_binary(revision) and revision == FurnishingSurface.digest(text),
         true <- is_list(marks) and length(marks) > 0,
         true <- valid_marks?(marks, String.graphemes(text)) do
      %{
        source: %{
          holding: holding,
          file: Map.take(file, ~w(id source revision)),
          path: path,
          turn: index,
          preceding_turn: prior,
          authored_revision: revision,
          receiver_revision: binding.receiver,
          needle_occasion: needle,
          pointer: pointer,
          computer: computer
        },
        marks: Enum.map(marks, &Map.take(&1, ~w(identity mark address cumulativeCount))),
        monitor_to_seat: monitor_to_seat(seat, chart)
      }
    else
      _ -> nil
    end
  end

  defp prepared_source(_, _, _), do: nil

  defp valid_marks?(marks, graphemes) do
    identities = Enum.map(marks, & &1["identity"])

    ordered =
      Enum.with_index(Enum.zip(marks, graphemes), 1)
      |> Enum.all?(fn
        {{%{"mark" => glyph, "address" => ordinal, "cumulativeCount" => ordinal}, glyph}, ordinal} ->
          true

        _ ->
          false
      end)

    ordered and length(marks) == length(graphemes) and Enum.all?(identities, &is_binary/1) and
      length(Enum.uniq(identities)) == length(marks)
  end

  defp read_occurrence(
         %{
           "identity" => identity,
           "ordinal" => ordinal,
           "cage_face" => face_id,
           "cage_index" => face_index,
           "source" => expected
         },
         source,
         marks,
         cages,
         geometry,
         binding
       ) do
    with true <- expected == json_source(source),
         [%{"mark" => glyph} = mark] <-
           Enum.filter(marks, &(&1["identity"] == identity and &1["address"] == ordinal)),
         [%{"letter" => ^glyph}] <-
           Enum.filter(cages, &(&1["id"] == face_id and &1["index"] == face_index)) do
      %{
        standing: "prospective-authenticated-Needle-Loading",
        holding: source.holding,
        source_file: source.file,
        source_path: source.path,
        source_revision: source.file["revision"],
        authored_revision: source.authored_revision,
        source: source,
        mark: mark,
        cage_face: face_id,
        cage_index: face_index,
        chart: binding.chart,
        receiver_revision: source.receiver_revision,
        prepared_monitor_to_seat: geometry,
        registered_extent: nil,
        issuing: nil,
        material_transfer: nil,
        refusal: "registered-Loading-extent-unavailable"
      }
    else
      _ ->
        refused(
          "The exact authored occurrence, source revision and ordered Cage face did not join."
        )
    end
  end

  defp read_occurrence(_, _, _, _, _, _),
    do: refused("Elect the exact authored occurrence and Cage face.")

  # The event comes back through JSON, while the signed reader owns the native source.
  defp json_source(source),
    do: Map.new(source, fn {key, value} -> {Atom.to_string(key), value} end)

  defp monitor_to_seat(signed_seat, chart) do
    %{"center" => monitor, "basis" => [right, down, normal], "extent" => span} =
      ProjectioningManifold.reliable()["monitor"]

    seat = CardRelationings.native_point(signed_seat, chart)
    displacement = sub(seat, monitor)
    offset = dot(displacement, normal)
    foot = sub(seat, scale(normal, offset))
    signed = &CardRelationings.point(&1, chart)
    signed_monitor = signed.(monitor)

    %{
      chart: chart,
      normal_offset: offset,
      foot_uv: [0.5 + dot(displacement, right) / span, 0.5 + dot(displacement, down) / span],
      native: %{monitor: monitor, seat: seat, foot: foot, normal: normal},
      signed: %{
        monitor: signed_monitor,
        seat: signed_seat,
        foot: signed.(foot),
        normal: sub(signed.(add(monitor, normal)), signed_monitor)
      }
    }
  end

  defp refused(reason) do
    %{
      standing: "refused",
      source_file: nil,
      mark: nil,
      cage_face: nil,
      registered_extent: nil,
      issuing: nil,
      material_transfer: nil,
      refusal: reason
    }
  end
end
