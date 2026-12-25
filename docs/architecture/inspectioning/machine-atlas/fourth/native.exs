alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestReadiness,
  AtRestNeedlePurchases,
  CardMotor,
  CardRelationings,
  Computatorium,
  ProjectioningManifold,
  SeventhReference
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

pinning = AtRestBodilySection.pinning()
up = Computatorium.axes().up
height = pinning.face |> Enum.map(&dot(&1, up)) |> Enum.max()
[_for, four] = SeventhReference.inscription_references()

stages =
  for {offset, index} <- Enum.with_index(pinning.stations) do
    %{
      index: index,
      extent: offset,
      referenceHeight: Float.round(height + offset, 10),
      face: Enum.map(pinning.face, &add(&1, scale(up, offset)))
    }
  end

[low, high] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]
[lx, ly, near_z] = low
[hx, hy, far_z] = high
stock_face = fn z -> [[lx, ly, z], [hx, ly, z], [hx, hy, z], [lx, hy, z]] end

projected =
  Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "monitor-FOUR-projected-HERE"))

eye = [3, 1.63, -3]
target = [4.5, 6.5, 1.5]
direction = sub(target, eye)
vertical = dot(direction, up)
horizontal = sub(direction, scale(up, vertical))
normal = unit(cross(up, horizontal))
angle = :math.atan2(norm(horizontal), vertical) * 180 / :math.pi()

cuts =
  for {key, face} <- [
        projected: Enum.take(projected["sourceBoundary"] || projected["boundary"], 4),
        reliable: ProjectioningManifold.reliable()["monitor"]["corners"],
        near: stock_face.(near_z),
        far: stock_face.(far_z)
      ],
      into: %{} do
    {key, %{face: face, incidence: ProjectioningManifold.incidence(face, eye, direction)}}
  end

IO.puts(
  Jason.encode!(%{
    chart: CardRelationings.source()["chart"],
    manifold:
      for(
        chart <- ~w(A B),
        into: %{},
        do: {
          chart,
          for(
            ordinal <- 0..9,
            do:
              AtRestReadiness.projection_line(
                %{CardMotor.initial() | "ordinal" => ordinal},
                chart
              )
          )
        }
      ),
    needle_profiles:
      for(
        chart <- ~w(A B),
        into: %{},
        do: {
          chart,
          for(
            ordinal <- 0..9,
            do:
              AtRestNeedlePurchases.profile(%{CardMotor.initial() | "ordinal" => ordinal}, chart)
          )
        }
      ),
    framing: for(chart <- ~w(A B), into: %{}, do: {chart, AtRestReadiness.framing(chart)}),
    readiness: %{
      furnishing: AtRestReadiness.turn_states(1, nil),
      receiving: AtRestReadiness.turn_states(0, 1)
    },
    stages: stages,
    tail: pinning.there,
    bodyUp: up,
    locations:
      24..26
      |> Enum.map(fn index ->
        %{
          address: index,
          fourLetter: Enum.at(String.graphemes(String.replace(four["text"], " ", "")), index - 1)
        }
      end),
    optical: %{
      origin: eye,
      target: target,
      vector: direction,
      up: up,
      normal: normal,
      upLeg: vertical,
      horizontalLeg: norm(horizontal),
      difference: vertical - norm(horizontal),
      angle: angle,
      cuts: cuts
    }
  })
)
