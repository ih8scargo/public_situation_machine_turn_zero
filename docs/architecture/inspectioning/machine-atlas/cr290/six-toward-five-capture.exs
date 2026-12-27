# Run at the exact ordinary executable with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCenterRegarding,
  AtRestFiveStations,
  AtRestInscriptioning,
  AtRestReadiness,
  AtRestScene,
  CardThreshold,
  Computatorium,
  HelicalNext,
  GalleryInspection,
  InscriptionResolution,
  ProjectioningLaw,
  ProjectioningLawU13,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon
[output] = System.argv()
world = Computatorium.native_world()
coil = HelicalNext.reference()
path = Enum.map(coil.roundabout.spatial, & &1.a)
length = path |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> MaterialRibbon.norm(MaterialRibbon.sub(b, a)) end)
letters = for divisions <- [4, 8], into: %{}, do: {divisions, InscriptionResolution.transport(path, length, divisions)}
n18 = for chart <- ["A", "B"], divisions <- [4, 8], into: %{} do
  cage = AtRestInscriptioning.transported_cage(coil.roundabout, chart, "inscription-letter-18", divisions)
  {chart <> Integer.to_string(divisions), Map.take(cage, [:carrier, :source, :face_registration]) |> Map.update!(:face_registration, &Map.take(&1, [:toes, :faces, :occurrence, :preceding, :following]))}
end
u13 = ProjectioningLaw.u13(InscriptionResolution.letters())
workshop = for chart <- ["A", "B"], into: %{} do
  {:ok, read} = ProjectioningLawU13.project_workshop(u13, chart)
  {chart, read}
end
caging = for chart <- ["A", "B"], into: %{}, do: {chart, AtRestCenterRegarding.caging_return(coil, chart)}
gauge = for chart <- ["A", "B"], into: %{}, do: {chart, AtRestFiveStations.gauge(chart, AtRestReadiness.framing(chart), coil, caging[chart])}
profile = "docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json" |> File.read!() |> Jason.decode!()
overlay = Enum.find(profile["gauge"]["references"], &(&1["bearing"] == 6))["overlay"]
trial = "docs/architecture/inspectioning/one-working-machine/register.json" |> File.read!() |> Jason.decode!() |> Map.fetch!("deformationTrial")
doors = Enum.map(ResponsiveApproach.source()["doors"], fn door ->
  read = CardThreshold.gallery_rotation(door["id"])
  eyes = Enum.map(read.pockets, fn p ->
    a = p.optics["A"]
    [x, _, z] = door["bearing"]
    heading = :math.atan2(x, z) * 180 / :math.pi()
    ordinary = for [offset, office] <- [[0, :seated], [0.10, :raise10], [0.13, :raise13]], into: %{} do
      trial = GalleryInspection.pretend(read, %{"yaw" => heading, "pitch" => 0, "offset" => [0, offset, 0], "target" => p.ordinal})
      {office, Map.take(trial, [:first_limit, :obstruction, :charts, :receiver, :physical_support])}
    end
    %{ordinal: p.ordinal, center: p.center, ordered: p.footprint,
      eye: a["eye"]["origin"], light: a["projection"]["origin"],
      ordinary: ordinary, shell_margin: p.shell_margin, opaque_monitor: p.eye_monitor,
      light_arrival: a["projection"]["receiving"]}
  end)
  %{id: door["id"], bearing: door["bearing"], ordered: door["points"], angle: read.degrees, targets: eyes}
end)
seat_back = Enum.find(AtRestScene.read().things, &(&1.id == "seat-back"))
data = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  fixed: world["fixed"],
  stock: Map.take(world["stock"], ~w(cb:seat-back cb:monitor cb:glass cb:seat cb:square-axle)),
  eye: coil.eye, light: coil.light, seat: coil.seat, camera: Computatorium.registration().optics,
  back: Map.take(seat_back, [:id, :label, :source, :registration, :point]),
  doors: doors, coil: Map.take(coil, [:source, :radius, :station_step, :stations, :next_pitch, :opening, :mounted_wheel, :gauge_station_binding]),
  path: path, developed: length, letters: letters, n18: n18, caging: caging, gauge: gauge, trial: trial,
  u13: Map.take(u13, [:id, :locking, :center, :zeroeth, :tines, :actual_return, :nesting_mount, :historical_return]),
  workshop: workshop, frame: AtRestReadiness.framing("A"), gauge_overlay: overlay, gauge_table: profile["table"]
}
File.write!(output, Jason.encode!(data))
