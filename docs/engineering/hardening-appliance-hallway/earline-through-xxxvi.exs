# ee09d447. Native read only. Pipe JSON to the adjacent Python verifier.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestRecursive,
  HelicalNext,
  ConjointRegard,
  CardMotor,
  ContinuityProduction,
  CardRelationings
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]
a = AtRestRecursive.atlas(Map.new(AtRestScene.read().things, &{&1.id, &1}))

for {c, i} <- Enum.with_index(a.cards), side <- ~w(A B) do
  nav = ContinuityProduction.navigation(CardMotor.initial(), i, side)
  true = nav.toward["id"] == c[side].id
  true = nav.toward["returnTo"] == nav.reciprocal["id"]
  true = if i < 9, do: nav.next["id"] == Enum.at(a.cards, i + 1)[side].id, else: is_nil(nav.next)
  nil = nav.station
end

for p <- a.seating.point_course do
  true = norm(sub(p.b, CardRelationings.point(p.a, "B"))) < 1.0e-9
  true = abs(norm(sub(p.tip, a.seating.issuing)) - 6) < 1.0e-9
end

h = HelicalNext.reference()
coil = for side <- ~w(A B), into: %{}, do: {side, ConjointRegard.projection(h, side).stations}

IO.puts(
  Jason.encode!(%{
    coil: coil,
    cards: a.cards,
    bearings: a.bearings,
    targets: a.seating.point_course,
    origin: a.seating.issuing
  })
)

for door <- ConjointRegard.doors() do
  req = %{"door" => door.id, "index" => door.index, "source" => door.source, "extent" => ""}
  true = ConjointRegard.valid?(req, 9)
  false = ConjointRegard.valid?(Map.put(req, "source", "other"), 9)

  [left, right] =
    for chart <- ["A", "B"] do
      c = ConjointRegard.attach(%{chart: chart}, req, %{}, h).conjoint.camera
      true = c.opening.inside
      false = c.prepared.inside
      nil = c.mounted
      nil = c.tuple_segment
      c
    end

  for {p, q} <- Enum.zip([left.from | left.face], [right.from | right.face]),
      do: true = norm(sub(CardRelationings.point(p, "B"), q)) < 1.0e-9

  true = abs(left.opening.parameter - right.opening.parameter) < 1.0e-9
end
