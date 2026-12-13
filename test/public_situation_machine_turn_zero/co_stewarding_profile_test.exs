defmodule PublicSituationMachineTurnZero.CoStewardingProfileTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: true

  alias PublicSituationMachineTurnZero.Architecture.RoomingFashion
  alias PublicSituationMachineTurnZero.Grounding.{Standing, CoStewardingProfile}
  alias PublicSituationMachineTurnZero.Repo

  test "authentication recovers custody, invalidates old entrances and never takes the Seat" do
    id = Ecto.UUID.generate()
    name = "profile-" <> binary_part(Ecto.UUID.generate(), 0, 8)
    passphrase = "fixture-only password long enough"

    lane = %{
      "folder" => %{"id" => "same-folder"},
      "cardMotor" => %{
        "seat_equalization" => %{"taken" => true, "puffTurn" => 9},
        "augmentation" => %{"appointed" => true},
        "versions" => [%{"id" => "prior"}]
      }
    }

    Repo.insert!(%Standing{
      id: id,
      standing: %{"lanes" => %{"personal" => lane}, "scope" => "personal"},
      revision: 1
    })

    assert {:ok, first} = CoStewardingProfile.claim(id, name, passphrase)
    assert {:ok, ^id} = CoStewardingProfile.owner(first)
    assert {:error, :unauthorized} = CoStewardingProfile.owner(id)

    assert {:error, :invalid_credentials} =
             CoStewardingProfile.authenticate(name, "invalid passphrase")

    original = Repo.get!(CoStewardingProfile, id)

    original
    |> Ecto.Changeset.change(expires_at: DateTime.add(DateTime.utc_now(), -1, :second))
    |> Repo.update!()

    assert {:error, :unauthorized} = CoStewardingProfile.owner(first)
    assert {:ok, fresh} = CoStewardingProfile.authenticate(name, passphrase)
    assert first != fresh
    assert {:ok, ^id} = CoStewardingProfile.owner(fresh)
    assert {:ok, _} = CoStewardingProfile.relinquish(fresh)
    assert {:error, :unauthorized} = CoStewardingProfile.owner(fresh)

    standing = Repo.get!(Standing, id).standing["lanes"]["personal"]
    assert standing["folder"] == lane["folder"]
    assert standing["cardMotor"]["versions"] == lane["cardMotor"]["versions"]
    assert standing["cardMotor"]["augmentation"]["appointed"]
    refute standing["cardMotor"]["seat_equalization"]["taken"]
    refute Map.has_key?(standing["cardMotor"]["seat_equalization"], "puffTurn")
  end

  test "authenticated historical Regarding survives renewal and relinquishment across a later occasion" do
    id = Ecto.UUID.generate()
    name = "profile-" <> binary_part(id, 0, 8)
    passphrase = "isolated verified profile passphrase"

    lane = %{
      "folder" => %{"id" => "personal"},
      "cardMotor" => %{"sequence" => 3, "seat_equalization" => %{"taken" => true}}
    }

    Repo.insert!(%Standing{
      id: id,
      standing: %{"lanes" => %{"personal" => lane}, "scope" => "personal"},
      revision: 5
    })

    assert {:ok, first} = CoStewardingProfile.claim(id, name, passphrase, preserve_standing: true)

    pose = %{
      "center" => [1, 2, 3],
      "yaw" => 1.25,
      "elevation" => 0.3,
      "range" => 6,
      "zoom" => 1.5
    }

    snapshot = %{
      "pose" => pose,
      "rooming" => "ROOMING/01",
      "chart" => "B",
      "turn" => 0,
      "focus" => "ninth-conjoint-summary"
    }

    snapshot = Map.put(snapshot, "draftBinding", RoomingFashion.draft_binding(lane["cardMotor"]))
    standing = ["personal", 5, 3]
    assert {:error, :unauthorized} = CoStewardingProfile.remember_regard(id, standing, snapshot)
    assert {:ok, retained} = CoStewardingProfile.remember_regard(first, standing, snapshot)

    row = Repo.get!(Standing, id)
    assert row.revision == 5
    later = put_in(row.standing, ~w(lanes personal cardMotor sequence), 4)
    row |> Ecto.Changeset.change(standing: later, revision: 6) |> Repo.update!()

    assert {:ok, renewed} =
             CoStewardingProfile.authenticate(name, passphrase, preserve_standing: true)

    assert {:error, :no_retained_regard} = CoStewardingProfile.retained_regard(first)

    assert {:error, :stale_regard} =
             CoStewardingProfile.remember_regard(renewed, standing, snapshot)

    assert {:ok, ^retained} = CoStewardingProfile.retained_regard(renewed)
    assert get_in(Repo.get!(Standing, id).standing, ~w(lanes personal cardMotor sequence)) == 4
    assert {:ok, _} = CoStewardingProfile.relinquish(renewed)
    assert {:error, :no_retained_regard} = CoStewardingProfile.retained_regard(renewed)

    assert {:ok, received} =
             CoStewardingProfile.authenticate(name, passphrase, preserve_standing: true)

    assert {:ok, ^retained} = CoStewardingProfile.retained_regard(received)
    assert retained["pose"] == pose
    assert retained["sequence"] == 3
    assert retained["folder"] == "personal"

    now = Repo.get!(Standing, id).standing
    assert get_in(now, ~w(lanes personal cardMotor sequence)) == 4
    refute get_in(now, ~w(lanes personal cardMotor seat_equalization taken))
  end
end
