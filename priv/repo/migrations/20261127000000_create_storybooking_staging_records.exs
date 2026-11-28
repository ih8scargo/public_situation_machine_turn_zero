defmodule PublicSituationMachineTurnZero.Repo.Migrations.CreateStorybookingStagingRecords do
  use Ecto.Migration

  def change do
    create table(:storybooking_staging_records, primary_key: false) do
      add :id, :string, primary_key: true
      add :revision, :integer, null: false
      add :standing, :map, null: false
    end
  end
end
