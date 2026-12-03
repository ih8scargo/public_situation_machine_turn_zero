defmodule PublicSituationMachineTurnZero.Architecture.InauguralInspectioning do
  @moduledoc """
  Executable inaugural Inspectioning of a disposable constitutional artifice.

  This witness evaluates only the named PRETEND requests. Its local inscription
  has no application permissioning, network, production or material effects.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    MorphologicalInspectioning,
    NinthConjoint,
    Record
  }

  alias PublicSituationMachineTurnZero.Repo

  @version "tenth-inaugural-inspectioning/1"
  @scope "One disposable Tenth artifice"
  @authority "Tenth Human Appointmenting §FOURTEEN · PRETEND Human fixture"
  @checkpoint "b60ecd085ee24e704ce25ad5482bafcc2cb7a4f3"
  @root Path.expand("../../..", __DIR__)
  @required_sources %{
    "docs/architecture/inspectioning/one-working-machine/composition.json" =>
      "ac8b8e2976d03893c1c14f19b2c1421ccbcc23250faaf72b16a118c8d1f36bf9",
    "docs/architecture/constitutional-invariants/ninth-protection-register.json" =>
      "924ebd38490bd93fb5cd2957a47f3dbed89fabb108abdd5d592709e2c206755f",
    "docs/architecture/constitutional-invariants/ninth-relationing-review.json" =>
      "257959766baefb2f6277f03d87044472cb723c5de6de1b2ef81f775b4393b54e",
    "docs/architecture/constitutional-operationings/round-nine-appointmenting.txt" =>
      "efcc4d3ac565fee508fe476032a17cf787c6fbe81c71e14f222e21dbcc429d22"
  }
  @required_evidence "Verify the exact Ninth Appointmenting, 145-identity Protection Register succession, 57 directed Relationings and registered AT REST composition from the inherited checkpoint."
  @requests %{
    "commission" => "Furnish the appointed PRETEND commissioning",
    "labor" => "Undertake the corresponding PRETEND laboring",
    "incoming" => "Furnish PRETEND commissioning as incoming Correspondencing Mobs",
    "external" => "Start external Observationing"
  }

  def source_expectations, do: @required_sources

  def empty do
    %{"version" => @version, "inspection" => nil, "decision" => nil, "overrides" => []}
  end

  def fetch(owner) do
    with true <- NinthConjoint.enabled?(),
         {:ok, owner} <- Ecto.UUID.cast(owner),
         {:ok, id} <- record_id(owner) do
      case Repo.get(Record, id, log: false) do
        nil -> {:ok, %Record{id: id, lock_version: 0, standing: empty()}}
        %Record{standing: %{"version" => @version}} = record -> {:ok, record}
        _ -> {:error, :outside_witness}
      end
    else
      _ -> {:error, :outside_witness}
    end
  end

  def readback(%Record{standing: standing, lock_version: revision}) do
    Map.put(standing, "revision", revision)
  end

  def command(owner, expected, change)
      when (is_binary(expected) or is_integer(expected)) and is_function(change, 1) do
    with {revision, ""} <- Integer.parse(to_string(expected)),
         {:ok, %Record{lock_version: ^revision} = previous} <- fetch(owner),
         {:ok, next} <- change.(previous.standing) do
      save(previous, next)
    else
      {:ok, %Record{}} -> {:error, :stale}
      {:error, _} = failure -> failure
      _ -> {:error, :stale}
    end
  end

  def command(_owner, _expected, _change), do: {:error, :stale}

  def inspect_sources(root \\ @root) do
    evidence =
      @required_sources
      |> Enum.sort()
      |> Enum.map(fn {path, expected} ->
        actual =
          case File.read(Path.join(root, path)) do
            {:ok, source} -> :crypto.hash(:sha256, source) |> Base.encode16(case: :lower)
            {:error, _} -> nil
          end

        %{"path" => path, "sha256" => actual, "verified" => actual == expected}
      end)

    %{"checkpoint" => @checkpoint, "sources" => evidence}
  end

  def inspect_inherited(state, root \\ @root) do
    evidence = inspect_sources(root)

    standing =
      evidence
      |> Map.put("standing", if(complete?(evidence), do: "complete", else: "incomplete"))

    {:ok, refresh_decision(%{state | "inspection" => standing})}
  end

  def inspect_morphologies(state) do
    evidence = MorphologicalInspectioning.inspect_morphologies()
    {:ok, refresh_decision(Map.put(state, "morphology", evidence))}
  end

  def request(state, work) when is_map_key(@requests, work) do
    {:ok, %{state | "decision" => decide(state, work)}}
  end

  def request(_state, _work), do: {:error, :unrelated_request}

  def inscribe_fixture_override(state, work, original_reference, :appointed_fixture_human) do
    case state["decision"] do
      %{
        "reference" => ^original_reference,
        "work" => ^work,
        "standing" => "objection",
        "overrideable" => true
      } = original ->
        {authority, scope, checkpoint} = override_scope(work)

        inscription = %{
          "reference" => "IA-02",
          "authority" => authority,
          "scope" => scope,
          "work" => work,
          "checkpoint" => checkpoint,
          "original_objection" => original,
          "inspection_standing" => "incomplete"
        }

        {:ok, refresh_decision(%{state | "overrides" => state["overrides"] ++ [inscription]})}

      _ ->
        {:error, :unavailable_override}
    end
  end

  def inscribe_fixture_override(_state, _work, _original, _actor),
    do: {:error, :unavailable_override}

  defp refresh_decision(%{"decision" => %{"work" => work}} = state) do
    %{state | "decision" => decide(state, work)}
  end

  defp refresh_decision(state), do: state

  defp decide(_state, "external") do
    %{
      "work" => "external",
      "laboring" => @requests["external"],
      "reference" => "Tenth §EIGHT · external Observationing HELD",
      "required_evidence" =>
        "An explicit separate Human Appointmenting and applicable access permission.",
      "inspection_standing" => "outside this witness",
      "continuation" =>
        "Remain in the local PRETEND witness. System security and access permission remain independently governed.",
      "standing" => "objection",
      "overrideable" => false
    }
  end

  defp decide(state, "incoming" = work) do
    inherited = complete?(state["inspection"])
    morphological = MorphologicalInspectioning.complete?(state["morphology"])
    inspected = inherited and morphological
    overridden = overridden?(state, work)

    %{
      "work" => work,
      "laboring" => @requests[work],
      "reference" => "IA-03 · Eleventh §TWENTY-ONE",
      "required_evidence" =>
        "Complete IA-01 and verify both exact morphology registers, their appointed and historical sources, and the differentiated recognizable specimens.",
      "inspection_standing" => if(inspected, do: "complete", else: "incomplete"),
      "inherited_standing" => if(inherited, do: "complete", else: "incomplete"),
      "morphological_standing" => if(morphological, do: "complete", else: "incomplete"),
      "continuation" =>
        cond do
          inspected ->
            "The scoped incoming PRETEND commissioning is available through completed IA-01 and IA-03."

          overridden ->
            "The scoped incoming PRETEND commissioning is available under its recorded IA-02 override. Unfinished Inspectioning retains its Standing."

          true ->
            "Execute the inherited source checks and Morphological Inspectioning. An expressly bounded IA-02 Human fixture override can continue only the named PRETEND request."
        end,
      "standing" => if(inspected or overridden, do: "available", else: "objection"),
      "overrideable" => not (inspected or overridden)
    }
  end

  defp decide(state, work) do
    inspected = complete?(state["inspection"])
    overridden = overridden?(state, work)

    %{
      "work" => work,
      "laboring" => @requests[work],
      "reference" => "IA-01 · Tenth §FOURTEEN",
      "required_evidence" => @required_evidence,
      "inspection_standing" => if(inspected, do: "complete", else: "incomplete"),
      "continuation" =>
        cond do
          inspected ->
            "The named PRETEND laboring is available through completed local source checks."

          overridden ->
            "The named PRETEND laboring is available under the recorded IA-02 scope."

          true ->
            "Execute the local Inspectioning or inscribe the explicit bounded PRETEND Human override."
        end,
      "standing" => if(inspected or overridden, do: "available", else: "objection"),
      "overrideable" => not (inspected or overridden)
    }
  end

  defp overridden?(state, work) do
    {_authority, _scope, checkpoint} = override_scope(work)

    Enum.any?(state["overrides"], fn inscription ->
      inscription["work"] == work and inscription["checkpoint"] == checkpoint
    end)
  end

  defp override_scope("incoming") do
    {"Eleventh Human §TWENTY-ONE · PRETEND Human fixture",
     "One disposable Eleventh incoming Correspondencing Mobs commissioning",
     MorphologicalInspectioning.checkpoint()}
  end

  defp override_scope(_work), do: {@authority, @scope, @checkpoint}

  defp complete?(%{"checkpoint" => @checkpoint, "sources" => sources}) when is_list(sources) do
    measured = Map.new(sources, fn source -> {source["path"], source["sha256"]} end)
    length(sources) == map_size(@required_sources) and measured == @required_sources
  end

  defp complete?(_evidence), do: false

  defp record_id(owner) do
    bytes = :crypto.hash(:sha256, @version <> ":" <> owner) |> binary_part(0, 16)
    Ecto.UUID.load(bytes)
  end

  defp save(%Record{id: id, lock_version: 0}, standing) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    row = %{id: id, standing: standing, lock_version: 1, inserted_at: now, updated_at: now}

    case Repo.insert_all(Record, [row], on_conflict: :nothing, log: false) do
      {1, _} -> fetch_saved(id)
      {0, _} -> {:error, :stale}
    end
  end

  defp save(%Record{} = previous, standing) do
    previous
    |> Ecto.Changeset.change(standing: standing)
    |> Ecto.Changeset.optimistic_lock(:lock_version)
    |> Repo.update(stale_error_field: :lock_version, log: false)
    |> case do
      {:ok, updated} -> {:ok, updated}
      {:error, _} -> {:error, :stale}
    end
  end

  defp fetch_saved(id), do: {:ok, Repo.get!(Record, id, log: false)}
end
