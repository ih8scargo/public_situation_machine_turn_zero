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

  def read(bar, face, transform \\ &Function.identity/1)

  def read([left, right] = bar, face, transform) do
    source = CardThreshold.source()
    guide = ProjectioningManifold.reliable()["guide"]["origin"]
    shift = sub(scale(add(left, right), 0.5), guide)
    axis = unit(sub(right, left))
    project = &CardRelationings.point(&1, face)

    segment = fn from, toward, address ->
      a = transform.(add(from, shift))
      b = transform.(add(toward, shift))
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

  def course([left, right], path, face) do
    finite_course([left, right], path, face)["nearest"]
  end

  def finite_course([left, right], path, face) do
    axis = unit(sub(right, left))
    project = &CardRelationings.point(&1, face)

    samples =
      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.with_index()
      |> Enum.map(fn {[a, b], index} ->
        projected_contact(a, b, "/stations/#{index}→#{index + 1}", left, right, axis)
      end)

    contacts = Enum.filter(samples, &(&1.residual < @tolerance))

    distinct =
      Enum.reduce(contacts, [], fn reading, seen ->
        if Enum.any?(seen, &(norm(sub(&1.point, reading.point)) < @tolerance)),
          do: seen,
          else: [reading | seen]
      end)

    %{
      "nearest" => if(samples != [], do: chart(Enum.min_by(samples, & &1.residual), project)),
      "distinctContacts" => length(distinct),
      "contacts" => Enum.map(contacts, &chart(&1, project))
    }
  end

  defp projected_contact(a, b, address, left, right, axis) do
    off_axis = &sub(&1, scale(axis, dot(&1, axis)))
    offset = off_axis.(sub(a, left))
    segment = sub(b, a)
    tangent = off_axis.(segment)
    square = dot(tangent, tangent)
    segment_square = dot(segment, segment)

    parameters =
      if segment_square > 0 do
        infinite = if square > 0, do: -dot(offset, tangent) / square, else: 0

        [
          infinite,
          dot(sub(left, a), segment) / segment_square,
          dot(sub(right, a), segment) / segment_square
        ]
      else
        [0]
      end

    Enum.map(parameters, fn parameter ->
      parameter = min(1, max(0, parameter))
      point = add(a, scale(segment, parameter))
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
    end)
    |> Enum.min_by(& &1.residual)
  end

  defp chart(witness, project) do
    Enum.reduce([:from, :toward, :point, :closest], witness, &Map.update!(&2, &1, project))
  end
end
