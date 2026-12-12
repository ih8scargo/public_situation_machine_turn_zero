alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CardMotor,
  PrimitiveRegistration
}

build = "e3d22bf97811f74f8a0b211cb84d28022f126050"
scene = AtRestScene.read()
shell = ApplianceShell.read(scene)

context = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  shell: shell,
  things: Map.new(scene.things, &{&1.id, &1}),
  standing: %{identity: :fresh, holding: false, turn: 0, elected_locality: nil},
  cards: CardMotor.initial()
}

base = %{"revision" => build, "chart" => "A"}
operations = [
  {"scene only", fn -> AtRestScene.read() end},
  {"shell packet only", fn -> ApplianceShell.read(scene) end},
  {"encode existing shell packet", fn -> Jason.encode!(shell) end},
  {"manifest build and encode", fn ->
    Jason.encode!(PrimitiveRegistration.index(build, scene.geometry_revision))
  end}
]

reads =
  for {id, within} <- [
        {"G02", nil},
        {"G07", nil},
        {"inscription-letter-13", nil},
        {"inscription-letter-26", nil},
        {"EIGHT/1/0/1", "SIX"},
        {"EIGHT/1/0/1/face/X/1", nil},
        {"vertical-rail-4", nil},
        {"G26", nil},
        {"G28", nil}
      ] do
    query = Map.merge(base, %{"id" => id, "within" => within})
    {id, fn -> PrimitiveRegistration.read(query, context) end}
  end

subjects = operations ++ reads
iterations = 40

for {_, operation} <- subjects do
  operation.()
end

witness =
  for batch <- 1..3, {name, operation} <- Enum.drop(subjects, batch) ++ Enum.take(subjects, batch) do
    :erlang.garbage_collect()
    {:reductions, initial} = Process.info(self(), :reductions)
    {microseconds, _} = :timer.tc(fn -> for _ <- 1..iterations, do: operation.() end)
    {:reductions, final} = Process.info(self(), :reductions)
    %{subject: name, batch: batch, iterations: iterations,
      mean_us: microseconds / iterations, reductions_per_call: (final - initial) / iterations}
  end

IO.puts(Jason.encode!(%{build: build, geometry: scene.geometry_revision, otp: System.otp_release(),
  no_ecto_or_endpoint: true, runs: witness}, pretty: true))
