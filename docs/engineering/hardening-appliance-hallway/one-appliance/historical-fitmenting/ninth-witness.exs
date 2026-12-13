# Read-only comparisons from the compiled ordinary baseline. No Material is issued.
alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  Computatorium,
  NinthPerch,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.RailRecovery

build = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
{actual, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(actual)

wall = Enum.find(RailRecovery.apparatus(), &(&1.id == "RE-STEP-Wall-FOUR"))
[_, _, near_z] = hd(wall.points)
[_, _, far_z] = List.last(wall.points)

perch = NinthPerch.read()
inherited = Computatorium.ninth_join()
table = Computatorium.registration().optics
prepared = UpstandingRegarding.prepared()

%{
  build: build,
  wall: %{
    stock: wall,
    near_face: %{z: near_z, normal: [0, 0, -1]},
    far_face: %{z: far_z, normal: [0, 0, 1]}
  },
  ninth: %{
    flat_a: perch.origin,
    flat_b: CardRelationings.point(perch.origin, "B"),
    aperture_a: perch.aperture,
    aperture_b:
      Enum.map(perch.aperture, &Enum.map(&1, fn p -> CardRelationings.point(p, "B") end)),
    inherited: inherited
  },
  table: %{
    structural_a: table.structural_table,
    finished_a: table.finished_table,
    finished_b: CardRelationings.point(table.finished_table, "B"),
    normal_a: [0, 1, 0],
    normal_b: [0, 0, -1]
  },
  prepared_stage: Map.take(prepared, ~w(source stageSignedDepths upByOne qualification))
}
|> Jason.encode!()
|> IO.puts()
