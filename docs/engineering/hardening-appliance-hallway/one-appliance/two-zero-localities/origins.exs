alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold,
  StringingStanding,
  TerminalBearinging,
  TheatreStanding,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"ed022d8fb2aca38362112f00965df7c17d71f17c" = build = String.trim(head)
scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
atlas = VolumetricStanding.registration()
stringing = StringingStanding.read(atlas["axial"], atlas["crossing"], nil)
b = &CardRelationings.point(&1, "B")
bv = &sub(b.(&1), b.([0, 0, 0]))
inverse = &CardRelationings.native_point(&1, "B")
chest = FurnishingSurface.chest_reference()
seam = atlas["crossing"]["localA"]
nozzle_reference = AtRestTableGauge.table().finished_table
source = CardThreshold.source()
[pocket | _] = source["pockets"]
pocket_center = CardThreshold.pocket_reference(pocket, [0, 0], "A")["point"]
full_corner = CardThreshold.resolve([-1, -1, 0], pocket_center, pocket["basis"])
finite_corner = shell.wedging_needle.localities.finite.point.a
[lower, upper] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]
monitor_stock_center = scale(add(lower, upper), 0.5)
monitor_lower_left = [hd(lower), Enum.at(lower, 1), Enum.at(monitor_stock_center, 2)]
[edge0, edge1, _, edge3] = cage = Enum.take(hd(source["paths"]["c-cage"]), 4)
cage_center = scale(Enum.reduce(cage, [0, 0, 0], &add/2), 0.25)
cage_u = unit(sub(edge1, edge0))
cage_v = unit(sub(edge3, edge0))
cage_basis = [cage_u, cage_v, cross(cage_u, cage_v)]

segment = fn a, z ->
  %{
    a: [a, z],
    b: [b.(a), b.(z)],
    signed_a: sub(z, a),
    signed_b: sub(b.(z), b.(a)),
    length: norm(sub(z, a)),
    inverse: Enum.max(Enum.map([a, z], &norm(sub(&1, inverse.(b.(&1))))))
  }
end

true = abs(norm(sub(full_corner, pocket_center)) - :math.sqrt(2)) < 1.0e-14
nil = stringing["unVanishing"]["originCoordinate"]
nil = stringing["axialPresentation"]["embodiedToAxialTransform"]
true = atlas["axial"]["referenceRayThroughBore"]
false = atlas["axial"]["exteriorControl"]
false = atlas["axial"]["reverseControl"]

command = fn cards, operation, params ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "test"))
  next
end

draft = fn cards, text, turn ->
  staged = command.(cards, "ordinary_text", %{"text" => text, "turn" => to_string(turn)})
  command.(staged, "ordinary_square", %{"index" => 3})
end

first_draft =
  draft.(command.(CardMotor.initial(), "ordinary_aboard", %{}), "FIRST · detached comparison", 0)

first_proposal = FurnishingSurface.ordinary_proposal(first_draft)

first =
  command.(first_draft, "surface_open", %{
    "token" => FurnishingSurface.token(first_draft, first_proposal)
  })

before = draft.(first, "SECOND · detached comparison", 1)
prior = TheatreStanding.current_turn(before)
nil = TerminalBearinging.read(before)
bearing = prior["bearing"] - 1.25
prospect = FurnishingSurface.ordinary_proposal(before, bearing)
token = FurnishingSurface.token(before, prospect)
after_step = command.(before, "surface_open", %{"token" => token, "bearing" => bearing})
later = TheatreStanding.current_turn(after_step)
transfer = TerminalBearinging.read(after_step)

%{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil, landing_receipt: nil} =
  transfer

{:error, stale_token} =
  CardMotor.command(after_step, :ft, "surface_open", %{"token" => token, "holding" => "test"})

wrong =
  put_in(later, ["reciprocalSuccession", "needles", "toward", "address"], [
    2,
    "wrong-aperture",
    [0, 0]
  ])

nil = TerminalBearinging.between("test", prior, wrong)
nil = TerminalBearinging.between("other", prior, later)

simulate = fn face ->
  frame = transfer.charts[face]

  apply_columns = fn v, columns ->
    columns |> Enum.zip(v) |> Enum.reduce([0, 0, 0], fn {c, k}, p -> add(p, scale(c, k)) end)
  end

  before_probe = add(frame.terminal, hd(frame.terminal_basis))

  moved =
    add(frame.head, apply_columns.(sub(before_probe, frame.terminal), frame.forward_columns))

  restored = add(frame.terminal, apply_columns.(sub(moved, frame.head), frame.inverse_columns))
  true = norm(sub(restored, before_probe)) < 1.0e-12
  true = abs(dot(sub(moved, frame.head), sub(moved, frame.head)) - 1) < 1.0e-12
  %{probe: [before_probe, moved, restored], return_residual: norm(sub(restored, before_probe))}
end

IO.puts(
  Jason.encode!(%{
    executable: build,
    geometry: scene.geometry_revision,
    origins: %{
      body:
        Map.take(stringing["unVanishing"], ~w(chestLandmark originCoordinate seat sacralPivot)),
      nozzle_reference: %{
        a: nozzle_reference,
        b: b.(nozzle_reference),
        mounted_aperture_and_camera: nil
      },
      axial:
        Map.take(
          atlas["axial"],
          ~w(ray boreRadius referenceSpan referenceRayThroughBore exteriorControl reverseParameter reverseControl commonMount)
        ),
      monitor_stock_center: monitor_stock_center,
      seam: ProjectioningManifold.reliable()["seam"],
      reliable_monitor_center: ProjectioningManifold.reliable()["monitor"]["center"],
      ninth_flat: %{center: NinthPerch.origin(), corners: NinthPerch.read().readable.corners},
      cage: %{
        center: cage_center,
        a_corners: cage,
        b_corners: Enum.map(cage, b),
        basis_a: cage_basis,
        basis_b: Enum.map(cage_basis, bv)
      }
    },
    signed: %{
      chest_to_seam: segment.(chest, seam),
      seat_to_chest: segment.(stringing["unVanishing"]["seat"]["a"], chest),
      chest_to_cage: segment.(chest, cage_center),
      chest_to_nozzle_reference: segment.(chest, nozzle_reference),
      cage_to_nozzle_reference: segment.(cage_center, nozzle_reference),
      nozzle_reference_to_seam: segment.(nozzle_reference, seam),
      monitor_center_to_stock_lower_left: segment.(monitor_stock_center, monitor_lower_left),
      full_two_center_to_lower_left: segment.(pocket_center, full_corner),
      finite_center_to_lower_left: segment.(pocket_center, finite_corner)
    },
    before_after: %{
      before_turn: prior["index"],
      after_turn: later["index"],
      before_acquired_transport: nil,
      fixed_chest: chest,
      fixed_nozzle_reference: nozzle_reference,
      registered_transport: transfer,
      carried_unmounted_probe: %{"A" => simulate.("A"), "B" => simulate.("B")},
      refusal: %{stale_or_duplicate_token: stale_token, wrong_holding_or_receiver: true}
    }
  })
)
