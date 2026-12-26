defmodule PublicSituationMachineTurnZero.Architecture.AuthoredPlacement do
  @moduledoc "An original authored occurrence and its signed point on the owner's working plane."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    DirectedHarbor,
    FurnishingSurface,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Grounding.AuthoredOrigin

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2]

  @epsilon 1.0e-9

  def draft(cards, proposal) do
    surface = FurnishingSurface.read(cards)

    with %{"authoringFrame" => %{} = frame, "plane" => %{} = plane} <- proposal,
         %{"revision" => revision, "region" => region, "marks" => marks} = ledger <-
           surface["authoredMarks"],
         true <- frame["revision"] == revision and frame["region"] == region,
         true <- is_binary(region["holding"]) and is_list(marks),
         true <- qualified_plane?(frame, plane) do
      stamp =
        DirectedHarbor.seal({frame, ledger["source"], ledger["termOrder"], plane["corners"]})

      retained = surface["originalPlacement"]
      original = current(retained, stamp, frame, plane, ledger)

      stale =
        is_map(retained) and is_nil(original) and retained["source"] == ledger["source"] and
          get_in(retained, ["frame", "revision"]) == revision and
          get_in(retained, ["frame", "region"]) == region

      %{
        stamp: stamp,
        marks: Enum.reject(marks, &(String.trim(&1["mark"]) == "")),
        original: original,
        stale: stale,
        frame: frame,
        plane: plane,
        ledger: ledger
      }
    else
      _ -> nil
    end
  end

  def elect(cards, proposal, %{"mark" => id, "placement_stamp" => stamp, "local" => local}) do
    with %{stamp: ^stamp, marks: marks} = source <- draft(cards, proposal),
         %{"identity" => ^id} = mark <- Enum.find(marks, &(&1["identity"] == id)),
         true <- coordinates?(local),
         %{} = geometry <- geometry(local, source.frame, source.plane) do
      case source.original do
        %{"mark" => ^mark, "local" => ^local} = original ->
          {:ok, original}

        nil when not source.stale ->
          seat = get_in(cards, ["inaugural_coming_aboard", "firstTouch"])

          {:ok,
           Map.merge(geometry, %{
             "stamp" => stamp,
             "mark" => mark,
             "local" => local,
             "frame" => source.frame,
             "source" => source.ledger["source"],
             "event" => %{
               "operation" => "ordinary_regarding",
               "action" => "authored_point",
               "occasion" => cards["sequence"] + 1
             },
             "firstTouch" => if(is_map(seat), do: Map.take(seat, ~w(holding occasion turn mode)))
           })}

        nil ->
          {:error,
           "The original point belongs to an earlier signed frame. Recover that frame or furnish its qualified successor."}

        _ ->
          {:error, "This authored occurrence already has its original point and datum."}
      end
    else
      _ ->
        {:error, "Choose one current authored occurrence and a finite point on its signed face."}
    end
  end

  def elect(_, _, _),
    do: {:error, "Recover the same original authored frame before electing a point."}

  defp current(
         %{"stamp" => stamp, "local" => local, "mark" => mark} = record,
         stamp,
         frame,
         plane,
         ledger
       ) do
    with true <- record["frame"] == frame and record["source"] == ledger["source"],
         true <- mark in ledger["marks"],
         true <- coordinates?(local),
         %{} = geometry <- geometry(local, frame, plane),
         true <- record["point"] == geometry["point"] and record["datum"] == geometry["datum"] do
      record
    else
      _ -> nil
    end
  end

  defp current(_, _, _, _, _), do: nil

  defp geometry(q, %{"plane" => %{"center" => origin, "basis" => basis}}, plane) do
    point = CardThreshold.resolve(q, origin, basis)
    normal = List.last(basis)
    return = CardThreshold.chart(point, origin, basis)
    residual = norm(sub(q, return))

    with true <- residual < @epsilon,
         %{inside: true, parameter: t} <-
           ProjectioningManifold.finite_incidence(plane["corners"], sub(point, normal), normal),
         true <- abs(t - 1) < @epsilon do
      %{
        "point" => point,
        "datum" => DirectedHarbor.seal({origin, basis, plane["corners"]}),
        "inverseResidual" => residual
      }
    else
      _ -> nil
    end
  end

  defp qualified_plane?(%{"plane" => %{"center" => origin, "basis" => [u, v, n] = basis}}, plane) do
    with true <- coordinates?(origin) and Enum.all?(basis, &coordinates?/1),
         true <- Enum.all?(basis, &(abs(norm(&1) - 1) < @epsilon)),
         true <- abs(dot(u, v)) < @epsilon and norm(sub(cross(u, v), n)) < @epsilon,
         %{normal: winding} <- ProjectioningManifold.finite_basis(plane["corners"]),
         true <- abs(abs(dot(winding, n)) - 1) < @epsilon do
      true
    else
      _ -> false
    end
  end

  defp qualified_plane?(_, _), do: false

  defp coordinates?([x, y, z]),
    do: Enum.all?([x, y, z], &(is_number(&1) and abs(&1) <= 100_000))

  defp coordinates?(_), do: false

  def acquired(cards, proposal, turn, material) do
    case draft(cards, proposal) do
      %{original: %{"event" => %{"operation" => operation, "occasion" => occasion}} = record} ->
        if Enum.any?(cards["events"], fn event ->
             event["operation"] == operation and event["occasion"] == occasion and
               event["reading"] == Map.take(record, ~w(stamp mark datum))
           end) do
          Map.put(record, "acquisition", %{"turn" => turn["index"], "material" => material})
        end

      _ ->
        nil
    end
  end

  @doc "Resolve only the originally elected occurrence within this acquired and currently selected range."
  def selected(%{kind: "acquired", turn: turn, index: index, file: file, term: term}, pick, cards) do
    with %{
           "revision" => ^term,
           "material" => material,
           "authoredMarks" => %{"source" => %{"descriptor" => author_file}} = ledger,
           "authoredPlacement" =>
             %{
               "acquisition" => %{"turn" => ^index, "material" => material},
               "mark" => %{"address" => address} = mark,
               "frame" => frame,
               "stamp" => stamp
             } = record
         } <-
           turn["reciprocalSuccession"],
         %{
           "authoredRevision" => ^term,
           "material" => ^material,
           "descriptor" => descriptor,
           "originatingRegion" => region,
           "acquisition" => %{"turn" => ^index}
         } <-
           AuthoredOrigin.for_material(cards, material),
         true <- region == frame["region"] and file == Map.take(descriptor, ~w(id revision)),
         true <- turn["index"] == index and ledger["revision"] == term,
         true <-
           frame["region"]["holding"] == turn["ship"] and frame["region"]["turn"] == index - 1,
         true <- frame["address"] == turn["address"] and frame["bearing"] == turn["bearing"],
         true <- file == Map.take(author_file, ~w(id revision)),
         true <- address >= pick["start"] and address < pick["start"] + pick["count"],
         true <- Enum.at(ledger["marks"], address - 1) == mark,
         true <- qualified_plane?(frame, turn["plane"]),
         %{} = original <- current(record, stamp, frame, turn["plane"], ledger) do
      original
    else
      _ -> nil
    end
  end

  def selected(_, _, _), do: nil

  def original_reference(nil), do: nil
  def original_reference(record), do: DirectedHarbor.seal(record)

  @doc "The qualified receiving derivative excludes the original private frame and touch trace."
  def reference(%{} = original, binding, chart) when chart in ~w(A B) do
    if original_reference(original) == binding do
      point = CardRelationings.point(original["point"], chart)
      origin = CardRelationings.point([0, 0, 0], chart)
      normal = List.last(original["frame"]["plane"]["basis"])
      direction = sub(CardRelationings.point(normal, chart), origin)

      %{
        occurrence: Map.take(original["mark"], ~w(identity address)),
        point: point,
        datum: %{reference: original["datum"], normal: direction, chart: chart},
        inverse_residual:
          norm(sub(original["point"], CardRelationings.native_point(point, chart)))
      }
    end
  end

  def reference(_, _, _), do: nil
end
