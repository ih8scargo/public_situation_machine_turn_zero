# Run from exact d4c0654 with MIX_ENV=test mix run --no-start /absolute/path/to/witness.exs.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, sub: 2, unit: 1]

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
model = OriginatingStanding.read()
axes = Computatorium.axes()
measures = Computatorium.ordinary_road_measures(road)
[table, cob] = measures.cob.rise
[_, ahead] = measures.cob.prospective
assert_in_delta norm(sub(cob, table)), 1, 1.0e-9
assert_in_delta norm(sub(ahead, cob)), 0.5, 1.0e-9

[here_a, here_b] = ProjectioningManifold.reliable()["seam"]
axis = unit(sub(here_b, here_a))
# Detached trial of camera-relative readback about a held line.
# No pose, working-Machine state or material geometry is changed by this probe.
view = fn point, radians ->
  add(here_a, RoomRibbon.rotate(sub(point, here_a), axis, radians))
end

charts =
  for deg <- [0, 30, 60, 90] do
    angle = deg * :math.pi() / 180
    points = [here_a, here_b, table, cob, ahead]
    projected = Enum.map(points, &view.(&1, angle))
    returned = Enum.map(projected, &view.(&1, -angle))
    residual = Enum.zip_with(points, returned, &norm(sub(&1, &2))) |> Enum.max()
    assert residual < 1.0e-9
    assert norm(sub(view.(here_b, angle), here_b)) < 1.0e-9
    %{angle: deg, projected: projected, residual: residual}
  end

ninth = Computatorium.ninth_join()
[consoling] = Enum.filter(Computatorium.joining_lines(), &(&1.id == "consoling"))
door = hd(ResponsiveApproach.source()["doors"])

IO.puts(
  Jason.encode!(
    %{
      "heldLine" => [here_a, here_b],
      "bRead" => Enum.map([here_a, here_b, table, cob, ahead], &CardRelationings.point(&1, "B")),
      "detachedRegard" => charts,
      "cobMeasures" => measures.cob,
      "axes" => axes,
      "separateRestAndNinthAntecedents" => %{"underBarRead" => consoling, "perch" => ninth},
      "nativeDoorExample" => Map.take(door, ~w(id points source threshold bearing)),
      "interveningPretendRegion" => Computatorium.intervening(),
      "candidateBody" => get_in(model, ["charts", "A", "landmarks", "seatedEye"])
    },
    pretty: true
  )
)
