defmodule PublicSituationMachineTurnZero.CoStewardingProfileTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: true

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
end
