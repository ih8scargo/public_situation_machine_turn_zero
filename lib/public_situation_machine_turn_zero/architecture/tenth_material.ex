defmodule PublicSituationMachineTurnZero.Architecture.TenthMaterial do
  @moduledoc """
  One private authoritative material row for both Tenth LiveView Presentationings.

  The signed browser session identifies the row. Only FT authors or secures it.
  TF and PENDING UN-BUTTONING read the same material without changing its Standing.
  """

  alias PublicSituationMachineTurnZero.{Grounding, PubSub, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{FifteenthContraption, NinthConjoint, Record}
  alias __MODULE__.{Authorship, Passage, SeventeenthTurn}

  @version "tenth-ordinary-material/1"
  @empty %{
    "version" => @version,
    "phase" => "available",
    "draft" => nil,
    "standing" => nil,
    "earlier" => [],
    "nextTerm" => 1
  }

  def read(owner) do
    case fetch(owner) do
      {:ok, row} -> {:ok, readback(row)}
      error -> error
    end
  end

  def regions, do: Authorship.regions()

  def subscribe(owner) do
    with {:ok, id} <- Ecto.UUID.cast(owner) do
      Phoenix.PubSub.subscribe(PubSub, topic(id))
    end
  end

  def command(owner, role, command), do: transact(owner, role, command, :historical)

  def command_fourteenth(owner, role, command, pose) do
    if Passage.elected?(pose),
      do: transact(owner, role, command, {:fourteenth, pose}),
      else: {:error, :pocketing}
  end

  def command_fifteenth(owner, :ft, %{"action" => "furnish"} = command, pose, grounding_revision) do
    if Passage.elected?(pose),
      do: transact(owner, :ft, command, {:fifteenth, pose, grounding_revision}),
      else: {:error, :pocketing}
  end

  def command_fifteenth(_, _, _, _, _), do: {:error, :unauthorized}

  def command_sixteenth(owner, role, %{"action" => action} = command, pose, grounding_revision)
      when action in ["prepare", "furnish"] do
    if Passage.elected?(pose) do
      transact(owner, role, command, {:sixteenth, pose, grounding_revision})
    else
      {:error, :pocketing}
    end
  end

  def command_sixteenth(owner, role, command, pose, _grounding_revision),
    do: command_fourteenth(owner, role, command, pose)

  def command_seventeenth(owner, role, %{"action" => action} = command, pose, grounding_revision)
      when action in ["prepare", "rehearse", "furnish"] do
    if Passage.elected?(pose) do
      transact(owner, role, command, {:seventeenth, pose, grounding_revision})
    else
      {:error, :pocketing}
    end
  end

  def command_seventeenth(owner, role, command, pose, _grounding_revision),
    do: command_fourteenth(owner, role, command, pose)

  defp transact(owner, :ft, %{"action" => action, "expected" => expected} = command, context)
       when is_binary(expected) or is_integer(expected) do
    with {revision, ""} <- Integer.parse(to_string(expected)),
         {:ok, %Record{lock_version: ^revision} = previous} <- fetch(owner),
         :ok <- write(previous, action, command, context) do
      Phoenix.PubSub.broadcast(PubSub, topic(previous.id), :tenth_material_changed)

      if action == "furnish" &&
           match?({round, _, _} when round in [:fifteenth, :sixteenth, :seventeenth], context),
         do: Grounding.announce_restep(owner)

      read(owner)
    else
      {:ok, %Record{}} -> {:error, :stale}
      {:error, _} = error -> error
      _ -> {:error, :unrelated}
    end
  end

  defp transact(_owner, _role, _command, _context), do: {:error, :unauthorized}

  defp write(previous, action, command, {:seventeenth, pose, grounding_revision})
       when action in ["prepare", "rehearse"] do
    transact_custody(fn ->
      state = previous.standing

      with {:ok, snapshot} <- Grounding.capture_seventeenth(previous.id, grounding_revision),
           :ok <- SeventeenthTurn.continue(action, state, snapshot),
           command = SeventeenthTurn.appoint_input(command, snapshot),
           {:ok, next} <- authorize(state, action, command, {:fourteenth, pose}),
           {:ok, held} <- SeventeenthTurn.hold(next, snapshot, state["seventeenthHolding"]) do
        save(previous, held)
      end
    end)
  end

  defp write(previous, action, command, context) do
    with {:ok, next} <- authorize(previous.standing, action, command, context) do
      persist(previous, next, action, context)
    end
  end

  defp persist(previous, next, "prepare", {:sixteenth, _, grounding_revision}) do
    transact_custody(fn ->
      with {:ok, origin} <- Grounding.capture_pittoning(previous.id, grounding_revision) do
        save(previous, Map.put(next, "fashioningGrounding", origin))
      end
    end)
  end

  defp persist(previous, next, "furnish", {:sixteenth, _, grounding_revision}) do
    origin = previous.standing["fashioningGrounding"]
    next = next |> Map.delete("fashioningGrounding") |> register_origin(origin)
    persist_closure(previous, next, grounding_revision, {:sixteenth, origin})
  end

  defp persist(previous, next, "furnish", {:seventeenth, _, grounding_revision}) do
    origin = previous.standing["fashioningGrounding"]
    next = next |> Map.delete("fashioningGrounding") |> register_origin(origin)

    with {:ok, furnished, authority} <- SeventeenthTurn.retain(next, previous.standing) do
      persist_closure(previous, furnished, grounding_revision, authority)
    end
  end

  defp persist(previous, next, "furnish", {:fifteenth, _, grounding_revision}),
    do: persist_closure(previous, next, grounding_revision, :fifteenth)

  defp persist(previous, next, _action, _context), do: save(previous, next)

  defp persist_closure(previous, next, grounding_revision, origin) do
    transact_custody(fn ->
      witness = get_in(next, ["standing", "contraption"])

      with {:ok, closure} <-
             Grounding.close_from_restep(previous.id, grounding_revision, witness, origin) do
        save(previous, put_in(next, ["standing", "contraption", "valveClosure"], closure))
      end
    end)
  end

  defp transact_custody(operation) do
    Repo.transaction(fn ->
      case operation.() do
        :ok -> :saved
        {:error, reason} -> Repo.rollback(reason)
      end
    end)
    |> case do
      {:ok, :saved} -> :ok
      {:error, _} = error -> error
    end
  end

  defp register_origin(next, nil), do: next

  defp register_origin(%{"standing" => standing} = next, origin) do
    evidence = %{
      "appointment" => origin,
      "term" => standing["term"],
      "source" => standing["source"],
      "turn" => standing["turn"],
      "wedging" => standing["wedging"],
      "receipt" => nil
    }

    put_in(next, ["standing", "grounding"], evidence)
  end

  defp authorize(previous, "prepare", command, {:sixteenth, pose, _}),
    do: authorize(previous, "prepare", command, {:fourteenth, pose})

  defp authorize(previous, "furnish", command, {:sixteenth, pose, grounding_revision}),
    do: authorize(previous, "furnish", command, {:fifteenth, pose, grounding_revision})

  defp authorize(previous, "furnish", command, {:seventeenth, pose, grounding_revision}),
    do: authorize(previous, "furnish", command, {:fifteenth, pose, grounding_revision})

  defp authorize(
         %{"draft" => %{"term" => term, "material" => material} = draft, "phase" => phase} =
           previous,
         "furnish",
         %{"term" => term, "material" => material},
         {:fifteenth, pose, _grounding_revision}
       )
       when phase in ["staging", "confirmed"] do
    with {:ok, crossing} <- Passage.witness(draft, pose),
         {:ok, contact} <- FifteenthContraption.witness(draft),
         {:ok, next} <- qualify(previous, draft, crossing) do
      {:ok, put_in(next, ["standing", "contraption"], contact)}
    end
  end

  defp authorize(_previous, _action, _command, {:fifteenth, _, _}),
    do: {:error, :unrelated}

  defp authorize(previous, action, command, :historical), do: advance(previous, action, command)

  defp authorize(
         %{"draft" => %{"term" => term, "material" => material} = draft, "phase" => phase} =
           previous,
         "furnish",
         %{"term" => term, "material" => material},
         {:fourteenth, pose}
       )
       when phase in ["staging", "confirmed"] do
    with {:ok, crossing} <- Passage.witness(draft, pose) do
      qualify(previous, draft, crossing)
    end
  end

  defp authorize(
         previous,
         "prepare",
         %{"material" => %{"field" => "seat"}} = command,
         {:fourteenth, _}
       ),
       do: advance(previous, "prepare", command)

  defp authorize(_previous, "prepare", _command, {:fourteenth, _}), do: {:error, :field_source}

  defp authorize(previous, action, command, {:fourteenth, _})
       when action in ["rehearse", "cancel"],
       do: advance(previous, action, command)

  defp authorize(_previous, "furnish", _command, {:fourteenth, _}), do: {:error, :unrelated}
  defp authorize(_previous, _action, _command, {:fourteenth, _}), do: {:error, :seam}

  defp fetch(owner) do
    with true <- NinthConjoint.enabled?(),
         {:ok, id} <- Ecto.UUID.cast(owner) do
      case Repo.get(Record, id, log: false) do
        nil -> {:ok, %Record{id: id, lock_version: 0, standing: @empty}}
        %Record{standing: %{"version" => @version}} = row -> {:ok, row}
        _ -> {:error, :unauthorized}
      end
    else
      _ -> {:error, :unavailable}
    end
  end

  defp advance(_previous, "reverse_material", _command), do: {:error, :reverse_held}

  defp advance(%{"draft" => nil, "nextTerm" => number} = previous, "prepare", %{
         "material" => input
       }) do
    with %{"wedging" => choice} when is_binary(choice) <- input,
         {:ok, draft} <- Authorship.build(input, number, retained(previous)) do
      {:ok, %{previous | "phase" => "staging", "draft" => draft, "nextTerm" => number + 1}}
    else
      {:error, _} = error -> error
      _ -> {:error, :wedging}
    end
  end

  defp advance(
         %{"draft" => %{"term" => term, "material" => material} = draft, "phase" => phase} =
           previous,
         "rehearse",
         %{"term" => term, "material" => material, "changes" => changes}
       )
       when phase in ["staging", "confirmed"] and is_map(changes) do
    with {:ok, revised} <- Authorship.rehearse(draft, changes, retained(previous)) do
      count = get_in(previous, ["rehearsal", "count"]) || 0

      next =
        previous
        |> Map.merge(%{"phase" => "confirmed", "draft" => revised})
        |> Map.put("rehearsal", %{"count" => count + 1, "draftRevision" => revised["revision"]})

      {:ok, next}
    end
  end

  defp advance(
         %{"draft" => %{"term" => term, "material" => material} = draft, "phase" => phase} =
           previous,
         action,
         %{"term" => term, "material" => material}
       ) do
    case {action, phase} do
      {"confirm", "staging"} ->
        {:ok, %{previous | "phase" => "confirmed"}}

      {"cancel", phase} when phase in ["staging", "confirmed"] ->
        next_phase = if previous["standing"], do: "qualified", else: "available"
        next = %{previous | "phase" => next_phase, "draft" => nil}
        {:ok, Map.drop(next, ["rehearsal", "fashioningGrounding", "seventeenthHolding"])}

      {"qualify", "confirmed"} ->
        qualify(previous, draft, nil)

      {"restep", phase} when phase in ["staging", "confirmed"] ->
        qualify(previous, draft, nil)

      _ ->
        {:error, :phase}
    end
  end

  defp advance(%{"standing" => %{"term" => term, "material" => material}}, "qualify", %{
         "term" => term,
         "material" => material
       }),
       do: {:error, :phase}

  defp advance(%{"draft" => nil}, _, _), do: {:error, :phase}
  defp advance(_previous, _action, _command), do: {:error, :unrelated}

  defp qualify(previous, draft, crossing) do
    earlier = retained(previous)

    with {:ok, qualified} <- Authorship.qualify(draft, earlier) do
      qualified = if crossing, do: Map.put(qualified, "passage", crossing), else: qualified

      next = %{
        previous
        | "phase" => "qualified",
          "draft" => nil,
          "standing" => qualified,
          "earlier" => earlier
      }

      {:ok, Map.delete(next, "rehearsal")}
    end
  end

  defp retained(%{"standing" => nil, "earlier" => earlier}), do: earlier
  defp retained(%{"earlier" => earlier, "standing" => standing}), do: earlier ++ [standing]

  defp readback(%Record{standing: data, lock_version: revision}) do
    Map.put(data, "revision", revision)
  end

  defp save(%Record{id: id, lock_version: 0}, standing) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    row = %{id: id, standing: standing, lock_version: 1, inserted_at: now, updated_at: now}

    case Repo.insert_all(Record, [row], on_conflict: :nothing, log: false) do
      {1, _} -> :ok
      {0, _} -> {:error, :stale}
    end
  end

  defp save(%Record{} = old, standing) do
    old
    |> Ecto.Changeset.change(standing: standing)
    |> Ecto.Changeset.optimistic_lock(:lock_version)
    |> Repo.update(stale_error_field: :lock_version, log: false)
    |> case do
      {:ok, _} -> :ok
      {:error, _} -> {:error, :stale}
    end
  end

  defp topic(owner), do: "tenth-material:" <> owner
end
