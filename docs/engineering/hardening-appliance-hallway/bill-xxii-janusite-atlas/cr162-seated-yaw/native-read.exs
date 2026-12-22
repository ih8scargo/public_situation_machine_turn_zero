# Read invariant geometry and the registered optical comparison. No Motor or database.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestTableGauge,
  Computatorium,
  EmbodiedRegarding,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach
}

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(head)
true = executable == "10429fed8203683229db68378c7488942164ef42"
p = NinthPerch.read()

{:ok, diameter} =
  AtRestTableGauge.table_reference(
    PublicSituationMachineTurnZero.Architecture.CardMotor.initial(),
    "table-left",
    "table-right"
  )

IO.puts(
  Jason.encode!(%{
    executable: executable,
    view_source: Map.take(AtRestScene.read(), [:center, :world_bounds, :things]),
    eyes:
      Map.new(~w(A B), fn f ->
        {f,
         for degrees <- [0, 12] do
           body = EmbodiedRegarding.read(degrees, "monitorPlane", nil, f)
           Map.take(body, ~w(face degrees axis seat sacral eye light camera))
         end}
      end),
    optical: p.optics,
    perch: p.origin,
    diameter: diameter.charts,
    axes: Computatorium.axes(),
    measures: Computatorium.measures(),
    doors:
      Enum.map(
        ResponsiveApproach.source()["doors"],
        &Map.take(&1, ~w(id first threshold bearing))
      ),
    seam: ProjectioningManifold.reliable()["seam"]
  })
)
