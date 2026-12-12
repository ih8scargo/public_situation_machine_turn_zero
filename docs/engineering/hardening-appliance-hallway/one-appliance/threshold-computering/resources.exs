alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach
alias PublicSituationMachineTurnZero.Grounding.Resources

walk = fn walk, scope, id ->
  %{"children" => children} = folder = Resources.folder(scope, id)
  {:ok, manifest} = Resources.select(scope, id, id)
  {:ok, %{"output" => catalogue}} = Resources.read(manifest, 0)
  true = Enum.map(children, & &1["id"]) == Enum.map(catalogue["children"], & &1["id"])

  children =
    Enum.map(children, fn
      %{"kind" => "folder", "id" => child} ->
        {:ok, %{"id" => ^child, "parent" => ^id}} = Resources.navigate(scope, id, child)
        walk.(walk, scope, child)

      %{"id" => child} ->
        {:ok, descriptor} = Resources.select(scope, id, child)

        observation =
          case Resources.read(descriptor, 1) do
            {:ok, witness} -> Map.take(witness, ["input", "value"])
            {:error, :held_capability} -> %{"result" => "held_capability"}
          end

        Map.put(descriptor, "observation", observation)
    end)

  %{folder: Map.drop(folder, ["children"]), manifest: manifest, children: children}
end

roots = Enum.map(Resources.scopes(), fn %{"id" => scope} -> walk.(walk, scope, scope) end)
{:error, :folder} = Resources.navigate("work", "work", "garden")
{:error, :resource} = Resources.select("personal", "personal", "garden-log")
{:ok, log} = Resources.select("personal", "plans", "garden-log")
{:error, :source} = Resources.read(Map.put(log, "revision", "stale"), 0)

readback = ResponsiveApproach.source()

IO.puts(
  Jason.encode!(%{
    roots: roots,
    refusals: ["cross-scope folder", "non-member selection", "stale source identity"],
    responsive_approach: %{
      rooming_doors: Enum.map(readback["doors"], &Map.take(&1, ["id", "threshold"])),
      cylinder: Map.take(readback["cylinder"], ["id", "threshold"])
    }
  })
)
