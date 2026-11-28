defmodule PublicSituationMachineTurnZero.Floatationing.StorybookingStaging do
  @moduledoc "Browser-local custody of sealed Slate revisions for the isolated workshop."
  import Ecto.Query

  alias PublicSituationMachineTurnZero.Repo

  @table "storybooking_staging_records"

  def fetch(id) do
    id
    |> latest()
    |> case do
      nil -> %{"revision" => 0}
      standing -> standing
    end
  end

  def save(id, prior, standing) do
    case fetch(id) do
      %{"revision" => ^prior} ->
        {count, _} =
          Repo.insert_all(@table, [%{id: id, revision: prior + 1, standing: standing}],
            on_conflict: :nothing
          )

        if count == 1, do: :ok, else: {:stale, fetch(id)}

      latest ->
        {:stale, latest}
    end
  end

  defp latest(id) do
    Repo.one(
      from r in @table,
        where: r.id == ^id,
        order_by: [desc: r.revision],
        limit: 1,
        select: r.standing
    )
  end
end
