defmodule PublicSituationMachineTurnZero.Architecture.AtRestCenteredPurchase do
  @moduledoc "Detached centered ONE, finite S-E-A-M and the fixed Stanchion comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStanchion,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @half 0.5
  @half_stock 0.02
  @epsilon 1.0e-9

  def read(entering, direction, touch, chart, office, pin_elevation) do
    center = List.last(entering)
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)

    here = add(center, scale(direction, -@half))
    across = add(center, scale(direction, @half))
    forward = add(center, direction)
    stanchion = AtRestStanchion.reference_line("A")
    stanchion_axis = unit(sub(List.last(stanchion), hd(stanchion)))
    seam = seam(center, here, direction, sign, vector, @half_stock)
    seated = get_in(touch, ["chaining", "A", Access.at(2)])

    %{
      source: "twentieth-c-relationings.json#/seam/halfSections/1/path · last segment",
      center: sign.(center),
      here: sign.(here),
      across: sign.(across),
      direction: vector.(direction),
      midpoint_residual: norm(sub(scale(add(here, across), 0.5), center)),
      length: norm(sub(across, here)),
      half_lengths: [norm(sub(center, here)), norm(sub(across, center))],
      comparable_forward: Enum.map([center, forward], sign),
      seated_candidate: seated && sign.(seated),
      entering_overlap: %{
        here: overlap(entering, center, direction, {-@half, 0}),
        across: overlap(entering, center, direction, {0, @half})
      },
      seam: Map.delete(seam, :native_faces),
      pin: pin(center, pin_elevation, sign),
      before: %{office: "UP FOR PRETENDING FROM THERE", line: Enum.map([here, across], sign)},
      after: %{office: "FROM DOWN UNDER", line: Enum.map([here, across], sign)},
      office: office,
      stanchion: %{
        source: "AtRestStanchion.reference_line/1 · TraversalingPurchase.medium/0",
        before: Enum.map(stanchion, sign),
        after: Enum.map(stanchion, sign),
        before_axis: vector.(stanchion_axis),
        after_axis: vector.(stanchion_axis)
      },
      reverse: %{midpoint: sign.(center), bearing_dot: dot(direction, scale(direction, -1))},
      inverse: Enum.map([across, center, here], sign),
      supported_receipt: nil,
      material_marks: nil,
      render: %{
        line: [here, across],
        forward: [center, forward],
        faces: seam.native_faces,
        stanchion: stanchion,
        pin: native_pin(center, pin_elevation)
      }
    }
  end

  @doc "Finite comparison faces parallel to the original Square, at a normal half thickness."
  def finite_stock(center, direction, chart, half_stock) do
    here = add(center, scale(direction, -@half))

    seam(
      center,
      here,
      direction,
      &CardRelationings.point(&1, chart),
      &ClaspedSections.vector(&1, chart),
      half_stock
    )
  end

  defp seam(center, line_origin, direction, sign, vector, half_stock) do
    %{"corners" => [near, _, opposite, _] = corners} = ProjectioningManifold.reliable()["here"]
    %{normal: normal} = ProjectioningManifold.finite_basis(corners)
    original_center = scale(add(near, opposite), 0.5)

    {faces, native_faces} =
      Enum.map_reduce([-1, 1], [], fn side, outlines ->
        face_center = add(center, scale(normal, side * half_stock))
        outline = Enum.map(corners, &add(face_center, sub(&1, original_center)))
        outward = scale(normal, side)
        wound = if side < 0, do: Enum.reverse(outline), else: outline
        cut = ProjectioningManifold.finite_incidence(wound, line_origin, direction)
        signed_cut = cut && %{cut | point: sign.(cut.point)}

        {%{
           offset: side * half_stock,
           center: sign.(face_center),
           normal: vector.(outward),
           boundary: Enum.map(wound, sign),
           incidence: signed_cut
         }, [wound | outlines]}
      end)

    %{
      label: "THE LAWFUL QUADRANGLING MENTING",
      source: "ProjectioningManifold.reliable/0#/here · native Square winding and dimensions",
      thickness: 2 * half_stock,
      square: Enum.map(corners, sign),
      square_normal: vector.(normal),
      faces: faces,
      native_faces: Enum.reverse(native_faces),
      mounted: nil
    }
  end

  defp overlap(entering, center, direction, {low, high}) do
    entering
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.sum_by(fn [from, toward] ->
      a = sub(from, center)
      b = sub(toward, center)

      if norm(cross(a, direction)) <= @epsilon and norm(cross(b, direction)) <= @epsilon do
        {first, last} = Enum.min_max([dot(a, direction), dot(b, direction)])
        max(0, min(last, high) - max(first, low))
      else
        0
      end
    end)
  end

  defp native_pin(_, nil), do: nil
  defp native_pin([x, _, z], elevation), do: [x, elevation, z]

  defp pin(_, nil, _), do: nil

  defp pin(center, elevation, sign) do
    %{
      point: sign.(native_pin(center, elevation)),
      origin: sign.(center),
      elevation: elevation,
      source: "Detached vertical through the curved terminal · native A UP",
      installed: nil
    }
  end
end
