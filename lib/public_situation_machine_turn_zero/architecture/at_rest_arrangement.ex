defmodule PublicSituationMachineTurnZero.Architecture.AtRestArrangement do
  @moduledoc "The signed session owner's presentation preferences in the AT REST appliance."

  alias PublicSituationMachineTurnZero.Repo
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  def read(owner) do
    with {:ok, id} <- CoStewardingProfile.owner(owner),
         %{rows: [[state]]} <-
           Repo.query!("SELECT arrangement FROM at_rest_arrangements WHERE owner = $1", [key(id)]) do
      state
    else
      _ -> %{}
    end
  end

  def arrange(owner, address, params) when is_map(params) do
    with {:ok, id} <- CoStewardingProfile.owner(owner),
         true <- map_size(params) > 0,
         true <- Enum.all?(params, &valid?/1) do
      change(id, address, params)
      :ok
    else
      _ -> {:error, :arrangement}
    end
  end

  def elect(owner, address, source, reopen) do
    patch = if reopen, do: %{"source" => source, "hidden" => false}, else: %{"source" => source}
    with {:ok, id} <- CoStewardingProfile.owner(owner), do: change(id, address, patch)
  end

  defp change(owner, address, patch) do
    # Merge a single field patch atomically. Concurrent signs and unrelated
    # fields of the same sign retain their own saved preferences.
    Repo.query!(
      """
      INSERT INTO at_rest_arrangements (owner, arrangement)
      VALUES ($1, $4)
      ON CONFLICT (owner) DO UPDATE SET arrangement =
        jsonb_set(at_rest_arrangements.arrangement, ARRAY[$2::text],
          CASE
            WHEN $3::jsonb ? 'source' AND
                 at_rest_arrangements.arrangement->$2::text->>'source'
                   IS DISTINCT FROM ($3::jsonb->>'source')
            THEN $3::jsonb
            ELSE COALESCE(at_rest_arrangements.arrangement->$2::text, '{}'::jsonb) || $3::jsonb
          END)
      """,
      [key(owner), address, patch, %{address => patch}]
    )
  end

  defp key(owner), do: :sha256 |> :crypto.hash(owner) |> Base.encode16(case: :lower)

  defp valid?({field, value}) when field in ~w(expanded hidden retained muted),
    do: is_boolean(value)

  defp valid?({"ninth_address", address}),
    do: PublicSituationMachineTurnZero.Architecture.NinthInscription.allowed?(address)

  defp valid?({"offset", nil}), do: true
  defp valid?({"offset", [x, y]}), do: point?(x) and point?(y)
  defp valid?({"width", width}), do: is_integer(width) and width in 160..400
  defp valid?({"level", level}), do: is_integer(level) and level in 0..100
  defp valid?(_), do: false

  defp point?(value), do: is_number(value) and abs(value) <= 4096
end
