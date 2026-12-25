defmodule PublicSituationMachineTurnZero.Floatationing.FiveBend do
  @moduledoc "Finite, source-marked PRETEND FIVE locations and independently adjustable Glass halves."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOagRegarding,
    CardRelationings,
    InscriptionResolution,
    NinthPerch,
    ProjectioningLaw,
    ProjectioningManifold
  }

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

  def marks do
    %{center: center, zeroeth: %{direction: bearing, source: source}} =
      ProjectioningLaw.u13(InscriptionResolution.letters())

    up = [0, 1, 0]
    lateral = unit(cross(up, bearing))
    aperture = add(center, scale(up, -0.125))
    high = add(aperture, scale(up, 0.08))
    low = add(aperture, scale(up, -0.08))
    lay = add(low, scale(bearing, 0.10))
    nominal = [high, low, lay]
    letter_o = add(center, scale(bearing, 0.125))
    numeral = add(center, scale(bearing, -0.125))
    raised = add(letter_o, scale(up, 0.01))
    displaced = Enum.map(nominal, &add(&1, scale(lateral, 0.061)))
    backwards = [low, high, add(high, scale(bearing, 0.10))]
    radius = 0.06

    %{
      source: "XXV CR-262 detached comparison · ProjectioningLaw.u13/1 · " <> source,
      radius: radius,
      native_openings:
        Enum.map(NinthPerch.read().aperture, fn opening ->
          AtRestOagRegarding.segment_opening(opening, [high, low]).phase
        end),
      charts:
        Map.new(["A", "B"], fn chart ->
          sign = &CardRelationings.point(&1, chart)

          signed = fn [from, toward, laid] = line ->
            direction = sub(toward, from)
            t = dot(sub(aperture, from), up) / dot(direction, up)
            cut = add(from, scale(direction, t))

            %{
              points: Enum.map(line, sign),
              lay: norm(sub(laid, toward)),
              cut: sign.(cut),
              fraction: t,
              inside: norm(sub(cut, aperture)) <= radius,
              down: dot(direction, up) < 0
            }
          end

          {chart,
           %{
             datum: sign.(center),
             up: sub(sign.(add(center, up)), sign.(center)),
             letter_o: sign.(letter_o),
             numeral: sign.(numeral),
             common_height:
               dot(
                 sub(sign.(letter_o), sign.(numeral)),
                 sub(sign.(add(center, up)), sign.(center))
               ),
             raised_o: sign.(raised),
             height_miss:
               dot(sub(sign.(raised), sign.(numeral)), sub(sign.(add(center, up)), sign.(center))),
             aperture: sign.(aperture),
             aperture_basis:
               Enum.map([bearing, lateral, up], &sub(sign.(add(aperture, &1)), sign.(aperture))),
             nominal: signed.(nominal),
             lateral_miss: signed.(displaced),
             backwards: signed.(backwards)
           }}
        end)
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
