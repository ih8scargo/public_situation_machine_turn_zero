defmodule PublicSituationMachineTurnZero.Grounding.Standing do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: false}
  schema "grounding_stands" do
    field :standing, :map
    field :revision, :integer
    field :due_at, :utc_datetime_usec
    timestamps(type: :utc_datetime_usec)
  end
end
