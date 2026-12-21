defmodule PublicSituationMachineTurnZero.Architecture.NativeNeedleLoading do
  @moduledoc "Read one elected authored occurrence against its ordered prepared Cage face."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStringing,
    CardRelationings,
    FurnishingSurface,
    ProjectioningManifold,
    SameMaterialSource,
    ZeroethIssuing
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @pocket "rooming:pretend/01/pocketing/02"

  def read(cards, holding, binding, cages) do
    with %{source: source, marks: marks, monitor_to_seat: geometry, needle: needle} <-
           prepared_source(cards, holding, binding) do
      case binding[:occurrence] do
        nil ->
          Map.merge(refused("Elect one authored occurrence and its ordered Cage face."), %{
            source: source,
            marks: marks
          })

        occurrence ->
          read_occurrence(occurrence, source, marks, cages, geometry, needle, binding)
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
           turn: %{"ship" => ^holding, "reciprocalSuccession" => %{"needleFrom" => retained}}
         } <- SameMaterialSource.read(cards),
         true <- index == binding[:standing],
         %{current_file: current, originating_file: previous, needle_occasion: needle} <- issuing,
         true <- current.turn == index and previous.turn == prior,
         true <- current.path == path and current.file_id == file["id"],
         true <- current.file == Map.take(file, ~w(source revision)),
         true <- retained["occasion"] == needle,
         %{pointer: pointer, computer: computer, seat: seat} <- issuing,
         true <- pointer == ZeroethIssuing.loading_pointer(token) and is_integer(needle),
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
        monitor_to_seat: monitor_to_seat(seat, chart),
        needle: retained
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
         needle,
         binding
       ) do
    with true <- expected == json_source(source),
         [%{"mark" => glyph} = mark] <-
           Enum.filter(marks, &(&1["identity"] == identity and &1["address"] == ordinal)),
         [%{"letter" => ^glyph} = cage] <-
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
        shaft_comparison: shaft_comparison(needle, cage, binding.chart),
        registered_extent: nil,
        issuing: nil,
        material_transfer: nil,
        refusal: "registered-Loading-extent-unavailable",
        refusal_detail: "Registered Needle Loading extent is unavailable for this occurrence."
      }
    else
      _ ->
        refused(
          "The exact authored occurrence, source revision and ordered Cage face did not join."
        )
    end
  end

  defp read_occurrence(_, _, _, _, _, _, _),
    do: refused("Elect the exact authored occurrence and Cage face.")

  defp shaft_comparison(
         %{"appointment" => %{"nativeShaft" => [from, toward | _] = shaft}} = needle,
         %{native: %{anchor: anchor, basis: [_along, across, normal]}} = cage,
         chart
       ) do
    project = &CardRelationings.point(&1, chart)
    delta = sub(toward, from)
    sign = dot(delta, normal)

    comparison =
      if abs(sign) > 1.0e-9 do
        parameter = dot(sub(anchor, from), normal) / sign
        tip = add(from, scale(delta, parameter))

        %{
          point: project.(tip),
          shaft_parameter: parameter,
          inside_filed_segment: parameter >= 0 and parameter <= 1,
          transverse_offset: dot(sub(tip, anchor), across)
        }
      end

    # Project every endpoint of the ordered materialFace strips on the
    # elected normal. A separated interval excludes the entire linear strip
    # mesh from the filed segment. Overlap alone proves no contact.
    depth = fn point -> dot(sub(point, anchor), normal) end
    {low, high} = cage.native.edges |> Enum.concat() |> Enum.map(depth) |> Enum.min_max()
    {first, last} = Enum.min_max([depth.(from), depth.(toward)])
    separation = max(low - last, first - high)

    %{
      interval: %{
        bounds: [0, 1],
        offset: sub(project.(toward), project.(from)),
        length: norm(delta),
        shaft_depth: [first, last],
        face_depth: [low, high],
        edges: length(cage.native.edges),
        minimum: endpoint_minimum(from, toward, cage.native.edges, project),
        separated_by: if(separation > 1.0e-9, do: separation),
        clearance: nil
      },
      source: needle["source"],
      cage: cage["id"],
      cage_anchor: project.(anchor),
      shaft: Enum.map(shaft, project),
      signed_depths: Enum.map(shaft, &dot(sub(&1, anchor), normal)),
      inverse_residual:
        shaft
        |> Enum.map(&norm(sub(&1, CardRelationings.native_point(project.(&1), chart))))
        |> Enum.max(),
      crossing: comparison,
      stock: nil
    }
  end

  defp shaft_comparison(_, _, _), do: nil

  # An attained endpoint distance is a global minimum only if the two
  # supporting planes separate the *whole* segment and every strip vertex.
  # A nearest point inside a triangle may need a different witness.
  defp endpoint_minimum(from, toward, edges, project) do
    axis = sub(toward, from)
    length2 = dot(axis, axis)

    if length2 > 1.0e-18 do
      trials =
        for {pair, i} <- Enum.with_index(edges, 1), {p, j} <- Enum.with_index(pair, 1) do
          t = min(1.0, max(0.0, dot(sub(p, from), axis) / length2))
          q = add(from, scale(axis, t))
          {norm(sub(p, q)), i, j, t, p, q}
        end

      {gap, i, j, t, p, q} = Enum.min(trials)

      if gap > 1.0e-9 do
        u = scale(sub(p, q), 1 / gap)

        if Enum.all?([from, toward], &(dot(sub(&1, q), u) <= 1.0e-10)) and
             Enum.all?(Enum.concat(edges), &(dot(sub(&1, p), u) >= -1.0e-10)) do
          %{
            pair: i,
            endpoint: j,
            parameter: t,
            distance: gap,
            shaft: project.(q),
            cage: project.(p),
            offset: sub(project.(p), project.(q))
          }
        end
      end
    end
  end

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
