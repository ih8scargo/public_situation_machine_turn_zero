defmodule PublicSituationMachineTurnZero.Repo.Migrations.CreateGroundingStands do
  use Ecto.Migration

  def change do
    create table(:grounding_stands, primary_key: false) do
      add :id, :uuid, primary_key: true
      add :standing, :map, null: false
      add :revision, :integer, null: false
      add :due_at, :utc_datetime_usec
      timestamps(type: :utc_datetime_usec)
    end

    create index(:grounding_stands, [:due_at], where: "due_at IS NOT NULL")
  end
end
