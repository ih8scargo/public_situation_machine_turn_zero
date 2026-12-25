defmodule PublicSituationMachineTurnZero.Floatationing.FiveBend do
  @moduledoc "Finite, source-marked PRETEND FIVE locations and independently adjustable Glass halves."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ProjectioningManifold}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

  @lengths [0.25, 0.5, 0.75]
  @epsilon 1.0e-9

  def read(
        face,
        %{u: right, v: up, normal: normal},
        filed_eye,
        filed_cut,
        historic_g,
        section_depth
      ) do
    center = scale(add(hd(face), Enum.at(face, 2)), 0.5)
    turned = scale(add(up, right), :math.sqrt(0.5))
    section = Enum.map(face, &add(&1, scale(normal, section_depth)))

    %{
      angle: 45,
      signed_angle: -45,
      nominal: 1,
      allocation: 0.5,
      section_depth: section_depth,
      lengths: @lengths,
      frame:
        "PRETEND Glass frame · +V up, +U right; clockwise about +N. Native YT correspondence held.",
      source_hold:
        "Both owner-local same-B58 material FIVE, Seat/Stanchion transform and support are required.",
      candidates:
        for {id, label, entrance} <- [
              {"center", "Glass face CENTER", center},
              {"control", "Filed Glass point G · comparative", historic_g}
            ] do
          offset = sub(entrance, filed_cut.point)
          origin = add(filed_eye.origin, offset)
          hit = ProjectioningManifold.incidence(face, origin, filed_eye.direction)
          section_hit = ProjectioningManifold.incidence(section, origin, filed_eye.direction)
          pivot = section_hit.point

          %{
            id: id,
            label: label,
            pivot: pivot,
            section_hit: section_hit,
            offset: offset,
            origin: origin,
            hit: hit,
            normal: normal,
            signed:
              Map.new(["A", "B"], fn chart ->
                sign = &CardRelationings.point(&1, chart)

                {chart,
                 %{
                   origin: sign.(origin),
                   offset: sub(sign.(origin), sign.(filed_eye.origin)),
                   pivot: sign.(pivot),
                   entrance: sign.(hit.point),
                   incoming: sub(sign.(add(pivot, up)), sign.(pivot)),
                   outgoing: sub(sign.(add(pivot, turned)), sign.(pivot))
                 }}
              end),
            here: options(section, pivot, scale(up, -1)),
            across: options(section, pivot, turned)
          }
        end
    }
  end

  defp options([origin, b, _, d], pivot, direction) do
    u = sub(b, origin)
    v = sub(d, origin)

    Enum.map(@lengths, fn length ->
      tip = add(pivot, scale(direction, length))
      delta = sub(tip, origin)
      uv = [dot(delta, u) / dot(u, u), dot(delta, v) / dot(v, v)]

      %{
        extent: length,
        point: tip,
        uv: uv,
        inside: Enum.all?(uv, &(&1 >= -@epsilon and &1 <= 1 + @epsilon)),
        signed: Map.new(["A", "B"], &{&1, CardRelationings.point(tip, &1)})
      }
    end)
  end
end
