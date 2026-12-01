defmodule PublicSituationMachineTurnZero.Architecture.Composition do
  @moduledoc """
  A pinned, public Inspectioning fixture read through the existing Repo.

  The local fixture installer provisions one immutable experimental record. Both
  Presentationings share the same record and expose readbacks only.
  """
  alias PublicSituationMachineTurnZero.Architecture.Record
  alias PublicSituationMachineTurnZero.Repo

  @snapshot_path Path.expand(
                   "../../../docs/architecture/inspectioning/one-working-machine/composition.json",
                   __DIR__
                 )
  @external_resource @snapshot_path
  @fixture File.read!(@snapshot_path) |> Jason.decode!()
  <<digest::binary-size(16), _::binary>> = Base.decode16!(@fixture["revision"], case: :lower)
  @id Ecto.UUID.load!(digest)

  def fetch do
    case Repo.get(Record, @id) do
      %Record{standing: standing, lock_version: 1} when standing == @fixture -> {:ok, standing}
      _ -> {:error, :fixture_unavailable}
    end
  end

  @doc "Provision the pinned record in a disposable, explicitly selected development database."
  def install_local_fixture do
    if Application.get_env(:public_situation_machine_turn_zero, :dev_routes, false) and
         System.get_env("PSM_COMPOSITION_FIXTURE_DB") ==
           Repo.config()[:database] and is_binary(System.get_env("PSM_COMPOSITION_FIXTURE_DB")) do
      case Repo.insert(%Record{id: @id, standing: @fixture}, on_conflict: :nothing, log: false) do
        {:ok, _} -> fetch()
        {:error, changeset} -> {:error, changeset}
      end
    else
      {:error, :disposable_database_required}
    end
  end
end
