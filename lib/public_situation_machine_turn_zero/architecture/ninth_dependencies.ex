defmodule PublicSituationMachineTurnZero.Architecture.NinthDependencies do
  @moduledoc "Local NINTH inquiry. A receipt permits one comparison in the entering browser."

  @assets Path.expand("../../../assets", __DIR__)
  for root <- [@assets, Path.join(@assets, "manifold-service")],
      file <- ["package.json", "package-lock.json"] do
    @external_resource Path.join(root, file)
  end

  @packages (for {name, dir, consumer, license} <- [
                   {"three", "", "Aperture · signed presentation", "MIT"},
                   {"paper", "", "Table plane and section adapter", "MIT"},
                   {"manifold-3d", "manifold-service", "readNinthPerch · finite solid via WASM",
                    "Apache-2.0"},
                   {"tone", "", "local SOUNDING · Gain and Meter", "MIT"},
                   {"astronomy-engine", "manifold-service",
                    "celestial worker · private coordinates and time", "MIT"}
                 ],
                 into: %{} do
               read = fn file ->
                 Path.join([@assets, dir, file]) |> File.read!() |> Jason.decode!()
               end

               version = read.("package.json")["dependencies"][name]
               locked = read.("package-lock.json")["packages"]["node_modules/" <> name]["version"]

               {name,
                %{
                  version: version,
                  locked: locked,
                  source: Path.join("assets", dir),
                  consumer: consumer,
                  license: license
                }}
             end)

  @sections ["three", "paper", "manifold-3d"]

  def read(purpose) do
    case purpose do
      "solid" ->
        plate(
          @sections,
          "Measure the elected finite NINTH solid locally. No mounting or passage.",
          :prepare
        )

      "sound" ->
        plate(
          ["tone"],
          "Elect SOUNDING separately with a user gesture and permitted audio context. No audio starts here.",
          :optional
        )

      "sky" ->
        plate(
          ["astronomy-engine"],
          "Elect private celestial Regarding separately with a worker, position and time. No location access here.",
          :optional
        )

      "missing" ->
        plate(
          @sections,
          "Example · WASM absent. Restore the matching local Manifold binary before sectioning.",
          :missing
        )

      "incompatible" ->
        plate(
          @sections,
          "Example · an incompatible binary cannot run. Match the locked Manifold adapter and WASM.",
          :incompatible
        )

      "cycle" ->
        plate(
          @sections,
          "Example · section requires adapter which requires that section. Supply an independent adapter first.",
          :cycle
        )

      _ ->
        nil
    end
  end

  defp plate(names, effect, state) do
    rows = Enum.map(names, &Map.put(Map.fetch!(@packages, &1), :name, &1))

    if Enum.all?(rows, &(is_binary(&1.version) and &1.version == &1.locked)) do
      %{packages: rows, effect: effect, state: state}
    else
      %{
        packages: rows,
        effect: "Restore matching manifest and lock versions for this election.",
        state: :incompatible
      }
    end
  end

  def reply("prepare", %{"purpose" => purpose}, binding, _) do
    case read(purpose) do
      %{state: :prepare} = plate ->
        ticket = Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)
        {%{plate: plate, ticket: ticket}, {binding, purpose, plate, ticket}}

      nil ->
        refused()

      plate ->
        {%{plate: plate}, nil}
    end
  end

  def reply(
        "confirm",
        %{"purpose" => purpose, "ticket" => ticket},
        binding,
        {binding, purpose, plate, ticket}
      ) do
    if read(purpose) == plate, do: {%{approved: true}, nil}, else: refused()
  end

  def reply(_, _, _, _), do: refused()

  def refused,
    do: {%{refusal: "Recover the current signed NINTH and regard this election again."}, nil}
end
