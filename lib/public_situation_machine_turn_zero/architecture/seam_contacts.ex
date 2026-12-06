defmodule PublicSituationMachineTurnZero.Architecture.SeamContacts do
  @moduledoc "Directed incidence of the source SEAM samples and Bellows comparisons with the held Bar."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-10

  def read([left, right] = bar, face) do
    source = CardThreshold.source()
    guide = ProjectioningManifold.reliable()["guide"]["origin"]
    shift = sub(scale(add(left, right), 0.5), guide)
    axis = unit(sub(right, left))
    project = &CardRelationings.point(&1, face)

    segment = fn from, toward, address ->
      a = add(from, shift)
      b = add(toward, shift)
      projected_contact(a, b, address, left, right, axis)
    end

    quarter =
      for {section, i} <- Enum.with_index(source["seam"]["halfSections"]),
          {[from, toward], j} <-
            section["path"] |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index() do
        segment.(from, toward, "/seam/halfSections/#{i}/path/#{j}→#{j + 1}")
      end

    bellows =
      for {sample, i} <- Enum.with_index(source["bellows"]),
          channel <- ["sight", "comparator"],
          [from, toward] = Map.fetch!(sample, channel) do
        segment.(from, toward, "/bellows/#{i}/#{channel}")
      end

    contacts = Enum.filter(quarter ++ bellows, &(&1.residual < @tolerance))

    separate =
      Enum.reduce(contacts, [], fn witness, witnesses ->
        if Enum.any?(witnesses, &(norm(sub(witness.point, &1.point)) < @tolerance)),
          do: witnesses,
          else: [witness | witnesses]
      end)

    %{
      "bar" => Enum.map(bar, project),
      "quarterSegmentCount" => length(quarter),
      "bellowsSegmentCount" => length(bellows),
      "distinctContacts" => length(separate),
      "contacts" => Enum.map(contacts, &chart(&1, project)),
      "closestSubsequentQuarterSegment" =>
        quarter |> tl() |> Enum.min_by(& &1.residual) |> chart(project)
    }
  end

  defp projected_contact(a, b, address, left, right, axis) do
    off_axis = &sub(&1, scale(axis, dot(&1, axis)))
    offset = off_axis.(sub(a, left))
    tangent = off_axis.(sub(b, a))
    square = dot(tangent, tangent)

    parameter = if square > 0, do: min(1, max(0, -dot(offset, tangent) / square)), else: 0
    point = add(a, scale(sub(b, a), parameter))
    along = dot(sub(point, left), axis)
    closest = add(left, scale(axis, min(norm(sub(right, left)), max(0, along))))

    %{
      address: address,
      from: a,
      toward: b,
      point: point,
      closest: closest,
      residual: norm(sub(point, closest)),
      parameter: parameter
    }
  end

  defp chart(witness, project) do
    Enum.reduce([:from, :toward, :point, :closest], witness, &Map.update!(&2, &1, project))
  end
end
