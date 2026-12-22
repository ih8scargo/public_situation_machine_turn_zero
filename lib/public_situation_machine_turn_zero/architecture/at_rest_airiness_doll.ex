defmodule PublicSituationMachineTurnZero.Architecture.AtRestAirinessDoll do
  @moduledoc "The reversible Sixth and Bearinging Regards from the ordinary Ninth Perch."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    GroundwardUpstanding,
    NinthPerch,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @authority "8a2a40d681fa7465a3b8ec575e527b8a015d8b70"
  @card_source "priv/grounding/eighteenth/configurationings.json"

  def read(%{chart: chart, sixth_to: sixth, turn_regard: %{gauge: gauge}}, four) do
    sign = &CardRelationings.point(&1, chart)
    perch = NinthPerch.read()
    landing = CardMotor.native_subject(%{"object" => "landinging"})
    [wall] = CardMotor.native_subject(%{"object" => "wall"})["paths"]
    [_, _, upper_right, upper_left | _] = wall
    bearing = midpoint(upper_right, upper_left)

    [low, high] = GroundwardUpstanding.doll_bounds()
    doll = midpoint(low, high)
    [x, y, z] = doll
    [_, base_y, _] = low
    [right, top, face_z] = high
    [left, bottom, _] = low

    doll_face = [
      [left, bottom, face_z],
      [right, bottom, face_z],
      [right, top, face_z],
      [left, top, face_z]
    ]

    aim = sub(bearing, perch.origin)
    cut = ProjectioningManifold.incidence(doll_face, perch.origin, aim)

    %{
      authority: @authority,
      chart: chart,
      perch: sign.(perch.origin),
      seat: sign.(perch.groundward.seat),
      eye: sign.(perch.groundward.eye),
      seam: sixth.xt_to_xt.seated_bar.signed,
      seventh: seventh(sixth.turn),
      down: %{
        principal: sixth.office,
        counterpart: "Bearinging UP OVER ACROSS",
        alongside: "Seated S-E-A-M, the independent circular Landinging and its Groundward base",
        source: @card_source <> "#/things/landinging",
        support_source: sixth.xt_to_xt.source,
        from: sign.(perch.origin),
        toward: sign.(landing["point"]),
        support: Enum.map([perch.groundward.origin, perch.groundward.seat], sign),
        boundary: Enum.map(landing["paths"], fn path -> Enum.map(path, sign) end),
        vertical: Enum.at(landing["point"], 1) - Enum.at(perch.origin, 1)
      },
      up: %{
        principal: "Bearinging standing UP OVER ACROSS FROM HERE",
        counterpart: sixth.office,
        alongside: "THIS ONE CO-SITUATIONING DOLL FROM HERE · independent PRETEND housing",
        source: @card_source <> "#/things/wall/paths/0",
        support_source: GroundwardUpstanding.doll_source(),
        from: sign.(doll),
        toward: sign.(bearing),
        support: Enum.map([[x, base_y, z], [x, y, z]], sign),
        boundary: [Enum.map(wall, sign), Enum.map(doll_face ++ [hd(doll_face)], sign)],
        direct: Enum.map([perch.origin, bearing], sign),
        direct_cut:
          cut &&
            %{
              parameter: cut.parameter,
              point: sign.(cut.point),
              between: cut.parameter >= 0 and cut.parameter <= 1,
              finite: cut.inside,
              margin: finite_margin(cut.uv, right - left, top - bottom)
            },
        vertical: Enum.at(bearing, 1) - y,
        link_residual: norm(sub(doll, perch.origin)),
        mounted_transform: nil
      },
      gauge: %{
        office: gauge.office,
        fixed: gauge.fixed,
        source: gauge.source,
        section: gauge.section,
        a04: gauge.a04,
        road_binding: nil
      },
      five: %{
        target: four.upper.cases.five.target.point,
        resolved: four.upper.cases.five.resolve.point,
        cuts: four.upper.cases.five.screen
      }
    }
  end

  defp seventh(%{standing: "recorded", seventh: seventh, index: index}) do
    %{
      phase: "Recorded SEVENTH",
      turn: index,
      fractions: seventh.phase,
      source: seventh.source,
      carried: seventh.carried
    }
  end

  defp seventh(turn) do
    %{phase: turn.standing, turn: turn.index, source: nil, carried: nil}
  end

  defp finite_margin([u, v], width, height) do
    Enum.min([u * width, (1 - u) * width, v * height, (1 - v) * height])
  end

  defp midpoint(left, right), do: scale(add(left, right), 0.5)
end
