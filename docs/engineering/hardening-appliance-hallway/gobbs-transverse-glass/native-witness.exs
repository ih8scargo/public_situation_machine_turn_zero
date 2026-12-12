alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  PrimitiveRegistration,
  TransverseCircuit
}

[build, profile] = System.argv()
shell = AtRestScene.read() |> ApplianceShell.read()
revision = shell.revision
base = %{"revision" => build, "geometry_revision" => revision, "chart" => "A"}
primitives = %{build: build, geometry_revision: revision, shell: shell, standing: %{}}

primitive = fn id ->
  {:ok, value} = PrimitiveRegistration.read(Map.put(base, "id", id), primitives)
  value
end

ids = Enum.map(primitive.("G07").geometry.cages, & &1["id"])
digests = Enum.map(ids, &{&1, primitive.(&1).digest}) |> Map.new()
letter = Enum.at(ids, 12)
_ = primitive.(letter)

times =
  for _ <- 1..5 do
    {microseconds, _} =
      :timer.tc(fn ->
        for _ <- 1..12, do: primitive.(letter).digest
      end)

    microseconds
  end

result = %{
  build: build,
  geometry_revision: revision,
  letter: letter,
  batch_12_microseconds: times,
  cage_digests: digests
}

result =
  if profile == "circuit" do
    context = %{build: build, shell: shell}
    contract = TransverseCircuit.registration(build, shell)

    read = fn office, id, extra ->
      query = Map.merge(base, Map.merge(extra, %{"office" => office, "id" => id}))
      {:ok, data} = TransverseCircuit.read(query, context)
      data
    end

    Map.merge(result, %{
      seat: read.("seat", contract.seat.id, %{"source" => contract.seat.source}),
      circuit: Enum.map(contract.legs, &read.("leg", &1.id, %{})),
      glass: Enum.map(contract.glass, &read.("glass", &1.id, %{})),
      framing: read.("framing", "what-for", %{}),
      lockings:
        for(
          endpoint <- ["from", "toward"],
          station <- contract.lock_stations,
          do: read.("lock", endpoint, %{"station" => station})
        )
    })
  else
    result
  end

IO.puts(Jason.encode!(result))
