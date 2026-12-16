defmodule PublicSituationMachineTurnZero.Architecture.ReciprocalWedging do
  @moduledoc "A seated local chart for each Human and independent finite EIGHTH sections."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ProjectioningManifold,
    StorybookingCourse
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, unit: 1, norm: 1, cross: 2]

  @order ~w(seventh near far eighth)
  @epsilon 1.0e-9

  def read(perch, body, rays, sleeve, face) do
    [[a, b, _, d] | _] = perch.aperture
    seat = perch.groundward.seat
    x = unit(sub(b, a))
    y = unit(sub(d, a))
    basis = [x, y, cross(x, y)]
    native = &CardRelationings.native_point(&1, face)
    sign = &CardRelationings.point(&1, face)
    local = &CardThreshold.chart(&1, seat, basis)
    restore = &CardThreshold.resolve(&1, seat, basis)
    sections = perch.aperture ++ [perch.eighth]
    cuts = Enum.map(sections, &Enum.map(&1, sign))
    points = Enum.concat(sections) ++ Enum.map(Map.values(rays), &native.(&1.origin))
    error = Enum.max(for p <- points, do: norm(sub(p, native.(sign.(restore.(local.(p)))))))

    if error < @epsilon and norm(sub(native.(body["seat"]), seat)) < @epsilon do
      offices =
        for {office, ray} <- rays, into: %{} do
          footprint = StorybookingCourse.wedge(ray.origin, cuts) |> Enum.map(native)
          sight = reciprocal(ray.origin, ray.visible, [sleeve | cuts], face)

          {office,
           %{
             origin: local.(native.(ray.origin)),
             wedge: StorybookingCourse.overlap(footprint, perch.eighth),
             sight: sight
           }}
        end

      %{
        here: seat,
        basis: basis,
        openings: Enum.map(sections, &Enum.map(&1, local)),
        inverse: error,
        offices: offices
      }
    end
  end

  def reciprocal(origin, sight, sections, face \\ "A")
  def reciprocal(_, nil, _, _), do: nil

  def reciprocal(
        origin,
        %{target: aim, hits: hits, order: order, boundary: polygon},
        sections,
        face
      ) do
    reverse = Enum.map(sections, &ProjectioningManifold.incidence(&1, aim, sub(origin, aim)))

    with true <- Enum.all?(reverse, &(&1 && &1.inside)),
         errors <-
           Enum.zip_with(hits, reverse, fn f, r ->
             max(abs(f.parameter + r.parameter - 1), norm(sub(f.point, r.point)))
           end),
         true <- Enum.max(errors) < @epsilon,
         back <-
           Enum.zip(@order, reverse)
           |> Enum.sort_by(fn {_, hit} -> hit.parameter end)
           |> Enum.map(&elem(&1, 0)),
         true <- back == Enum.reverse(order),
         native <- Enum.map(polygon, &CardRelationings.native_point(&1, face)),
         %{} = region <- StorybookingCourse.overlap(native, native) do
      ordered =
        StorybookingCourse.ordered_boundary(origin, sections, polygon)
        |> Enum.map(&CardRelationings.native_point(&1, face))

      %{
        forward: order,
        reverse: back,
        hits: reverse,
        inverse: Enum.max(errors),
        ordered: order == @order,
        region: region,
        passage: StorybookingCourse.overlap(ordered, native)
      }
    else
      _ -> nil
    end
  end

  def common(a, b) do
    for office <- ~w(eye light), into: %{} do
      first = a.offices[office]
      second = b.offices[office]

      {office,
       %{
         perch: intersection(first.wedge, second.wedge),
         passage: intersection(ordered(first.sight), ordered(second.sight))
       }}
    end
  end

  defp ordered(%{ordered: true, passage: region}), do: region
  defp ordered(_), do: nil
  defp intersection(%{polygon: p}, %{polygon: q}), do: StorybookingCourse.overlap(p, q)
  defp intersection(_, _), do: nil
end
