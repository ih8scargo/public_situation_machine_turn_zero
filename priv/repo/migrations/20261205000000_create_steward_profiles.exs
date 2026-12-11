defmodule PublicSituationMachineTurnZero.Repo.Migrations.CreateStewardProfiles do
  use Ecto.Migration

  def change do
    create table(:steward_profiles, primary_key: false) do
      add :owner_id, references(:grounding_stands, type: :uuid, on_delete: :restrict), primary_key: true
      add :name, :string, null: false
      add :salt, :binary, null: false
      add :verifier, :binary, null: false
      add :session_digest, :binary
      add :expires_at, :utc_datetime_usec
    end

    create unique_index(:steward_profiles, [:name])
    create unique_index(:steward_profiles, [:session_digest], where: "session_digest IS NOT NULL")
  end
end
