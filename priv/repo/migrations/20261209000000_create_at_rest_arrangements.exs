defmodule PublicSituationMachineTurnZero.Repo.Migrations.CreateAtRestArrangements do
  use Ecto.Migration

  def change do
    create table(:at_rest_arrangements, primary_key: false) do
      add :owner, :string, primary_key: true
      add :arrangement, :map, null: false
    end
  end
end
