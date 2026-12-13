defmodule PublicSituationMachineTurnZero.Grounding.CoStewardingProfile do
  @moduledoc "Persistent private identity over one existing Groundward Standing."

  use Ecto.Schema
  import Ecto.Query

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, RoomingFashion, SeatEqualization}
  alias PublicSituationMachineTurnZero.Grounding.{Operation, Standing}
  alias PublicSituationMachineTurnZero.Repo

  @ttl 86_400
  @primary_key {:owner_id, :binary_id, autogenerate: false}
  schema "steward_profiles" do
    field :name, :string
    field :salt, :binary, redact: true
    field :verifier, :binary, redact: true
    field :session_digest, :binary, redact: true
    field :expires_at, :utc_datetime_usec
  end

  def owner("steward:" <> _ = entrance) do
    case active(entrance) do
      %__MODULE__{owner_id: id} -> {:ok, id}
      _ -> {:error, :unauthorized}
    end
  end

  def owner(entrance) do
    with {:ok, id} <- Ecto.UUID.cast(entrance),
         nil <- Repo.get(__MODULE__, id, log: false) do
      {:ok, id}
    else
      _ -> {:error, :unauthorized}
    end
  end

  def active("steward:" <> raw) when byte_size(raw) == 43 do
    now = DateTime.utc_now()

    Repo.one(
      from(p in __MODULE__, where: p.session_digest == ^digest(raw) and p.expires_at > ^now),
      log: false
    )
  end

  def active(_), do: nil

  def claim(anonymous, name, password, opts \\ [])

  def claim(anonymous, name, password, opts) when is_binary(name) and is_binary(password) do
    name = canonical_name(name)

    with {:ok, owner_id} <- Ecto.UUID.cast(anonymous),
         true <- name =~ ~r/\A[a-z0-9][a-z0-9_-]{2,39}\z/ and byte_size(password) in 12..256 do
      salt = :crypto.strong_rand_bytes(24)
      verifier = password_key(password, salt)

      Repo.transaction(fn ->
        with %Standing{} = standing <- lock_standing(owner_id),
             nil <- Repo.get(__MODULE__, owner_id, log: false),
             {:ok, profile} <-
               %__MODULE__{}
               |> Ecto.Changeset.change(
                 owner_id: owner_id,
                 name: name,
                 salt: salt,
                 verifier: verifier
               )
               |> Ecto.Changeset.unique_constraint(:name)
               |> Repo.insert(log: false) do
          issue(profile, standing, opts)
        else
          _ -> Repo.rollback(:profile_unavailable)
        end
      end)
    else
      _ -> {:error, :invalid_credentials}
    end
  end

  def claim(_, _, _, _), do: {:error, :invalid_credentials}

  def authenticate(name, password, opts \\ [])

  def authenticate(name, password, opts)
      when is_binary(name) and is_binary(password) and byte_size(name) <= 64 and
             byte_size(password) <= 256 do
    name = canonical_name(name)
    profile = Repo.get_by(__MODULE__, [name: name], log: false)
    salt = if profile, do: profile.salt, else: <<0::192>>
    actual = password_key(password, salt)
    expected = if profile, do: profile.verifier, else: <<0::256>>

    if Plug.Crypto.secure_compare(actual, expected) && profile do
      Repo.transaction(fn ->
        standing = lock_standing(profile.owner_id)
        fresh = Repo.get!(__MODULE__, profile.owner_id, log: false)
        issue(fresh, standing, opts)
      end)
    else
      {:error, :invalid_credentials}
    end
  end

  def authenticate(_, _, _), do: {:error, :invalid_credentials}

  def relinquish("steward:" <> raw) do
    key = digest(raw)

    case active("steward:" <> raw) do
      %__MODULE__{owner_id: owner_id} ->
        Repo.transaction(fn ->
          standing = lock_standing(owner_id)
          profile = Repo.get!(__MODULE__, owner_id, log: false)

          if profile.session_digest == key do
            profile
            |> Ecto.Changeset.change(session_digest: nil, expires_at: nil)
            |> Repo.update!(log: false)

            clear_seat(standing)
          end
        end)

      _ ->
        :ok
    end
  end

  def relinquish(_), do: :ok

  @doc "Keep the elected Human Regard in the same authenticated Groundward Standing."
  def remember_regard(entrance, [scope, revision, sequence], snapshot) do
    case active(entrance) do
      %__MODULE__{owner_id: owner} = authorized ->
        Repo.transaction(fn ->
          with %Standing{revision: ^revision} = row <- lock_standing(owner),
               %__MODULE__{session_digest: digest, expires_at: expires} <-
                 Repo.get(__MODULE__, owner, log: false),
               true <-
                 digest == authorized.session_digest and
                   DateTime.compare(expires, DateTime.utc_now()) == :gt,
               %{"scope" => ^scope, "folder" => %{} = folder} = lane <-
                 Operation.readback(row.standing, row.revision),
               cards = lane["cardMotor"] || CardMotor.initial(),
               true <- cards["sequence"] == sequence,
               true <- snapshot["draftBinding"] == RoomingFashion.draft_binding(cards) do
            retained =
              Map.merge(snapshot, %{
                "scope" => scope,
                "folder" => folder["id"],
                "revision" => revision,
                "sequence" => sequence
              })

            row
            |> Ecto.Changeset.change(
              standing: Map.put(row.standing, "authenticatedRegard", retained)
            )
            |> Repo.update!(log: false)

            retained
          else
            _ -> Repo.rollback(:stale_regard)
          end
        end)

      _ ->
        {:error, :unauthorized}
    end
  end

  @doc "Read the historical Regard without resuming any of its prior operations."
  def retained_regard(entrance) do
    with %__MODULE__{owner_id: owner} <- active(entrance),
         %Standing{standing: standing} <- Repo.get(Standing, owner, log: false),
         %{} = retained <- standing["authenticatedRegard"] do
      {:ok, retained}
    else
      _ -> {:error, :no_retained_regard}
    end
  end

  defp issue(profile, standing, opts) do
    raw = Base.url_encode64(:crypto.strong_rand_bytes(32), padding: false)
    expires = DateTime.add(DateTime.utc_now(), @ttl, :second)

    profile
    |> Ecto.Changeset.change(session_digest: digest(raw), expires_at: expires)
    |> Repo.update!(log: false)

    unless opts[:preserve_standing], do: clear_seat(standing)
    "steward:" <> raw
  end

  defp clear_seat(standing) do
    next =
      Map.update!(standing.standing, "lanes", fn lanes ->
        Map.new(lanes, fn {scope, lane} ->
          cards = lane["cardMotor"]

          if is_map(cards) && is_map(cards["seat_equalization"]) do
            next_cards =
              cards
              |> SeatEqualization.command("leave_seat")
              |> update_in(["seat_equalization"], &Map.delete(&1, "puffTurn"))

            {scope, Map.put(lane, "cardMotor", next_cards)}
          else
            {scope, lane}
          end
        end)
      end)

    if next != standing.standing do
      standing
      |> Ecto.Changeset.change(standing: next, revision: standing.revision + 1)
      |> Repo.update!(log: false)
    end
  end

  defp lock_standing(id),
    do: Repo.one(from(s in Standing, where: s.id == ^id, lock: "FOR UPDATE"), log: false)

  defp canonical_name(name), do: name |> String.trim() |> String.downcase()
  defp digest(raw), do: :crypto.hash(:sha256, raw)
  defp password_key(password, salt), do: :crypto.pbkdf2_hmac(:sha256, password, salt, 600_000, 32)
end
