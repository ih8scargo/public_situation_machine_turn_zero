alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestBoundedFurnishing,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  Computatorium,
  NinthPerch,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

build = "ab0888fa756bf6980055af78964d3b9283e9502a"
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(sha)
scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
sources = Map.new(scene.things, &{&1.id, &1})
initial = CardMotor.initial()
registration = BoundedStageOne.registration(build, shell, sources)
perch = NinthPerch.read()
stationing = Computatorium.vertical_rail().stations
toy = AtRestBoundedFurnishing.read("toy", initial, sources, nil)
epsilon = 1.0e-10

face = fn view ->
  half = norm(sub(view.cob.upon, view.cob.toward))
  true = abs(half - 0.5) < epsilon

  roundtrip = view.cob.toward |> CardRelationings.point("B") |> CardRelationings.native_point("B")
  residual = norm(sub(roundtrip, view.cob.toward))
  true = residual < epsilon

  view.card
  |> Map.take(~w(id returnTo object source))
  |> Map.merge(%{paired_eye: view.from.eye, half_length: half, inverse_residual: residual})
end

pairs =
  for ordinal <- 0..9 do
    {:ok, state} = CardMotor.command(initial, :ft, "card", %{"ordinal" => ordinal})
    a = CardMotor.view(state, "A")
    b = CardMotor.view(state, "B")
    true = a.card["returnTo"] == b.card["id"] and b.card["returnTo"] == a.card["id"]
    true = a.from.seat == b.from.seat and a.authority == "HELD" and b.authority == "HELD"
    true = TheatreStanding.current_turn(state) == TheatreStanding.current_turn(initial)

    %{ordinal: ordinal, a: face.(a), b: face.(b), height_station: Enum.at(stationing, ordinal)}
  end

four_connected_draft_controls = [:ceiling, :ground, :seat, :table]
^four_connected_draft_controls = Enum.sort(Map.keys(registration.cards))
true = Enum.at(pairs, 8).a["object"] == Enum.at(pairs, 9).a["object"]
true = Enum.at(pairs, 8).a["id"] != Enum.at(pairs, 9).a["id"]
true = Enum.at(stationing, 9).point != perch.origin

IO.puts(
  Jason.encode!(%{
    build: build,
    geometry: scene.geometry_revision,
    pairs: pairs,
    current_draft_controls: registration.cards,
    needle_route: %{
      a: registration.wedging.needle.route,
      b: Enum.map(registration.wedging.needle.route, &CardRelationings.point(&1, "B"))
    },
    seat: registration.seat,
    fifth_and_ninth: %{
      structural_five: sources["reciprocal-five"].registration,
      ninth_flat: Map.take(perch.readable, [:id, :corners, :normal, :thickness]),
      ninth_origin: perch.origin,
      ninth_eighth: perch.eighth_reference,
      finite_optics: Map.take(perch.optics, [:eye, :aimed_light, :reciprocal_eye, :five_control]),
      ordinary_rail_three: Map.take(toy.rail, [:station, :sight, :table, :mounted_rail_transfer])
    }
  })
)
