alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBendingableOne,
  AtRestCubicalRegarding,
  AtRestGoldRing,
  AtRestScene,
  AtRestRibbonRegistration,
  CardMotor,
  CardRelationings,
  ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
[expected] = System.argv()
true = build == expected

face_limit = fn chart, angle ->
  AtRestBendingableOne.fold(chart, angle)
end

folds =
  for chart <- ~w(A B), into: %{} do
    nil = face_limit.(chart, 90.01)
    nil = face_limit.(chart, -90.01)

    states =
      for angle <- [-1, 0, 1] do
        fold = face_limit.(chart, angle)
        true = length(fold.cells) == 16
        true = length(fold.vertices) == 25
        true = fold.inverse_residual < 1.0e-10
        true = fold.unit_edge_error < 1.0e-10
        nil = fold.mounted_hinge
        nil = fold.acquired_face

        Map.take(fold, [
          :source,
          :frame,
          :chart,
          :angle,
          :bounds,
          :origin,
          :basis,
          :before,
          :after,
          :exact_return,
          :cells,
          :diagonals,
          :upper_right,
          :inverse_residual,
          :unit_edge_error,
          :material_effect,
          :mounted_hinge,
          :acquired_face
        ])
      end

    {chart, states}
  end

cards =
  for ordinal <- 0..9 do
    signed =
      for chart <- ~w(A B), into: %{} do
        rail = CardMotor.nav_regard(ordinal, chart)
        nil = rail.cob_course
        true = abs(norm(sub(List.last(rail.path), hd(rail.path))) - 0.6) < 1.0e-10
        {chart, rail}
      end

    %{ordinal: ordinal, signed: signed}
  end

true =
  Enum.all?(cards, fn %{signed: %{"A" => a, "B" => b}} ->
    Enum.zip(a.path, b.path)
    |> Enum.all?(fn {from, toward} ->
      norm(sub(CardRelationings.native_point(toward, "B"), from)) < 1.0e-10
    end)
  end)

cubical =
  for chart <- ~w(A B), into: %{} do
    manifold = ProjectioningManifold.crossing_regard(AtRestScene.projectioning_crossing(), chart)
    circuit = AtRestCubicalRegarding.quadrangling(manifold)
    true = circuit.intervals == 16
    nil = circuit.mounted_crossing
    {chart, circuit}
  end

section =
  for chart <- ~w(A B), into: %{} do
    stops =
      for angle <- [-90, -60, -45, -30, 0, 30, 45, 60, 90] do
        fold = face_limit.(chart, angle)
        Map.take(fold, [:angle, :before, :after, :upper_right, :exact_return, :inverse_residual])
      end

    {chart, stops}
  end

IO.puts(
  Jason.encode!(%{
    build: build,
    folds: folds,
    cards: cards,
    cubical: cubical,
    relationings: Map.new(~w(A B), &{&1, CardRelationings.square_office_binding(&1)}),
    section: section,
    tails: Map.new(~w(A B), &{&1, AtRestGoldRing.pre_reference(&1)}),
    crossings: Map.new(~w(A B), &{&1, AtRestRibbonRegistration.crossing(&1)})
  })
)
