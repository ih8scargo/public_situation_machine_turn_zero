alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  TerminalBearinging
}

alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, RoomRibbon}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)

read = fn face ->
  CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, face), face)
end

a = read.("A")
b = read.("B")
to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
direction = fn [start, finish] -> V.sub(finish, start) end

lines =
  for id <- ~w(xtToXt xtTowardYt ytTowardYt ytToXt), into: %{} do
    true = Enum.zip_with(a[id], b[id], &V.norm(V.sub(to_b.(&1), &2))) |> Enum.max() < 1.0e-12
    true = Enum.zip_with(a[id], b[id], &V.norm(V.sub(&1, to_a.(&2)))) |> Enum.max() < 1.0e-12

    {id,
     %{
       A: a[id],
       B: b[id],
       delta_A: direction.(a[id]),
       delta_B: direction.(b[id]),
       extent: V.norm(direction.(a[id]))
     }}
  end

true = a["ytToXt"] == Enum.reverse(a["xtTowardYt"])
true = V.norm(V.sub(direction.(a["xtTowardYt"]), direction.(a["ytTowardYt"]))) < 1.0e-12
nil = TerminalBearinging.read(cards)

r05 = GeometryExploration.current_turn_measure()
[glass_lower, glass_upper] = [a, b] = AtRestGlass.read(cards).glass.bounds
[lo_x, lo_y, z_from] = glass_lower
[hi_x, hi_y, z_toward] = glass_upper
glass = AtRestGlass.read(cards)

toward_face = [
  [lo_x, lo_y, z_toward],
  [hi_x, lo_y, z_toward],
  [hi_x, hi_y, z_toward],
  [lo_x, hi_y, z_toward]
]

true = glass.glass.face == toward_face
from_face = Enum.map(toward_face, fn [x, y, _] -> [x, y, z_from] end) |> Enum.reverse()

glass_faces =
  for {role, vertices} <- [source_far: toward_face, source_near_geometric_reverse: from_face],
      into: %{} do
    [p0, p1, p2 | _] = vertices
    normal = V.unit(V.cross(V.sub(p1, p0), V.sub(p2, p1)))
    reciprocal = Enum.map(vertices, to_b)
    [q0, q1, q2 | _] = reciprocal
    normal_b = V.unit(V.cross(V.sub(q1, q0), V.sub(q2, q1)))

    true =
      Enum.zip_with(vertices, reciprocal, &V.norm(V.sub(&1, to_a.(&2)))) |> Enum.max() < 1.0e-12

    {role, %{A: vertices, B: reciprocal, normal_A: normal, normal_B: normal_b}}
  end

[pocket | _] = CardThreshold.source()["pockets"]

reading =
  for face <- ["A", "B"], into: %{} do
    eye = EmbodiedRegarding.receiving(pocket, [0, 0], 0, face)

    {face,
     Map.take(
       eye,
       ~w(eye projection invariantCamera target sacral bearing includedAngle directedReceiving monitorObstruction)
     )}
  end

rotation_t = V.unit([1, 1, 1])
rotation_u = V.unit([-1, 1, 0])
rolled_u = RoomRibbon.rotate(rotation_u, rotation_t, :math.pi())
true = V.norm(V.add(rotation_u, rolled_u)) < 1.0e-12
true = abs(V.dot(rotation_u, rotation_t)) < 1.0e-12

{:error, missing_holding} =
  FurnishingSurface.ordinary_draft(cards, %{"text" => "TEST", "turn" => "0"})

result = %{
  native_collar: lines,
  collar_yt_start_gap: V.sub(hd(lines["ytTowardYt"][:A]), List.last(lines["xtTowardYt"][:A])),
  prepared_only_terminal_transport: nil,
  zeroeth: %{A: Bearingings.zeroeth("A"), B: Bearingings.zeroeth("B")},
  R05_B: r05,
  working_seam: ProjectioningManifold.reliable()["seam"],
  glass: %{
    bounds_A: [a, b],
    dimensions: V.sub(b, a),
    zero_A: glass.glass.head,
    zero_B: glass.glass.head_b,
    faces: glass_faces,
    computational_relay: glass.addresses,
    supported_cage_attachment: glass.cage.support,
    finite_eye: glass.eye,
    projection_light: glass.light
  },
  invariant_read: reading,
  opening_slice: %{
    prepared_tangent_A: rotation_t,
    prepared_transverse_A: rotation_u,
    roll_degrees: 180,
    rolled_transverse_A: rolled_u,
    mounted_successor: nil
  },
  unheld_ordinary_draft_refusal: missing_holding
}

IO.puts(Jason.encode!(result))
