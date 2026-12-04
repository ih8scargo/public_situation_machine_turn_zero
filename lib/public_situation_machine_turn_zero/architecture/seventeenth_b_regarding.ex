defmodule PublicSituationMachineTurnZero.Architecture.SeventeenthBRegarding do
  @moduledoc """
  Read-only registration of a particular Regarding in either ordinary View.

  The reference comes from the session's existing Groundward readback. The
  resulting address identifies that same selection across independent views
  and survives re-referencing through the retained records in its own lane.
  """

  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

  @atlas "docs/architecture/inspectioning/one-working-machine/"
  @inventory Path.expand("../../../" <> @atlas <> "seventeenth-b-regarding-sources.json", __DIR__)
  @external_resource @inventory
  @data @inventory |> File.read!() |> Jason.decode!()
  @subjects Map.fetch!(@data, "subjects")
  @revision Map.fetch!(@data, "revision")
  @version Map.fetch!(@data, "schema")

  def subjects, do: Map.keys(@subjects)

  def resolve(grounding, subject, basis \\ nil, expected_address \\ nil)

  def resolve(grounding, subject, basis, expected_address) when is_map(grounding) do
    with {:ok, [path, fragment, bearing]} <- subject_source(subject),
         {:ok, elected, groundward, reference} <- basis_record(grounding, basis) do
      source = %{"path" => @atlas <> path, "fragment" => fragment, "revision" => @revision}
      address = address(subject, elected, source, bearing, groundward, reference)

      if is_nil(expected_address) or expected_address == address do
        {:ok,
         %{
           "subject" => subject,
           "basis" => elected,
           "address" => address,
           "groundward" => groundward,
           "reference" => reference,
           "scope" => if(groundward, do: groundward["scope"]),
           "source" => source,
           "bearing" => bearing,
           "authority" => "read-only Regarding Standing",
           "receipt" => nil
         }}
      else
        {:error, :regarding_address}
      end
    end
  end

  def resolve(_, _, _, _), do: {:error, :regarding_unavailable}

  defp subject_source(subject) do
    case Map.fetch(@subjects, subject) do
      {:ok, exact} -> {:ok, exact}
      :error -> {:error, :regarding_subject}
    end
  end

  defp basis_record(grounding, nil) do
    case {grounding["referenceUsable"], grounding["particularReference"], grounding["pittoning"]} do
      {true, %{"id" => id}, _} when is_binary(id) -> basis_record(grounding, id)
      {_, _, %{"id" => id}} when is_binary(id) -> basis_record(grounding, id)
      _ -> basis_record(grounding, "prepared")
    end
  end

  defp basis_record(_grounding, "prepared"), do: {:ok, "prepared", nil, nil}

  defp basis_record(grounding, "pittoning:" <> digest = id) when byte_size(digest) == 64 do
    with %{} = pittoning <- retained(grounding, "pittoning", "earlierPittonings", id) do
      {:ok, id, pittoning, nil}
    else
      _ -> {:error, :regarding_basis}
    end
  end

  defp basis_record(grounding, "here-here:" <> digest = id) when byte_size(digest) == 64 do
    with %{"pittoning" => root} = reference <-
           retained(grounding, "particularReference", "earlierReferences", id),
         %{} = pittoning <- retained(grounding, "pittoning", "earlierPittonings", root),
         true <- SeventeenthReference.current?(reference, pittoning) do
      {:ok, id, pittoning, reference}
    else
      _ -> {:error, :regarding_basis}
    end
  end

  defp basis_record(_grounding, _basis), do: {:error, :regarding_basis}

  defp retained(grounding, current, previous, id) do
    ([grounding[current]] ++ List.wrap(grounding[previous]))
    |> Enum.find(&(&1["id"] == id and &1["scope"] == grounding["scope"]))
  end

  defp address(subject, basis, source, bearing, groundward, reference) do
    digest =
      [
        @version,
        subject,
        basis,
        source["revision"],
        source["path"],
        source["fragment"],
        bearing,
        get_in(groundward, ["file", "revision"]),
        get_in(groundward, ["approach", "revision"]),
        get_in(reference, ["sourceRevision"]),
        get_in(reference, ["anchor"])
      ]
      |> Jason.encode!()
      |> then(&:crypto.hash(:sha256, &1))
      |> Base.encode16(case: :lower)

    "17b:" <> subject <> ":" <> digest
  end
end
