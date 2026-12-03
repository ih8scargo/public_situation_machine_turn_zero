defmodule PublicSituationMachineTurnZero.TwelfthMaterialTest do
  use ExUnit.Case, async: true

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.Repo
  alias PublicSituationMachineTurnZero.Architecture.Record
  alias PublicSituationMachineTurnZero.Architecture.TenthMaterial.{Authorship, Directional}

  @composition "docs/architecture/inspectioning/one-working-machine/composition.json"
  @fields %{
    "name" => "Garden chair",
    "where" => "Beside the gate",
    "words" => "  ROOM  ",
    "region" => "toward",
    "wedging" => "below"
  }

  setup do
    owner = Sandbox.start_owner!(Repo)
    on_exit(fn -> Sandbox.stop_owner(owner) end)
    fixture = File.read!(@composition) |> Jason.decode!()
    <<digest::binary-size(16), _::binary>> = Base.decode16!(fixture["revision"], case: :lower)
    Repo.insert!(%Record{id: Ecto.UUID.load!(digest), standing: fixture})
    :ok
  end

  test "a signed WEDGING preserves sources, distinct apertures and the earlier material course" do
    assert {:ok, legacy} = Authorship.build(Map.delete(@fields, "wedging"), 1, [])
    refute Map.has_key?(legacy, "wedging")
    assert {:ok, earlier} = Authorship.qualify(legacy, [])
    refute Map.has_key?(earlier, "wedging")

    assert {:ok, draft} = Authorship.build(@fields, 1, [])
    assert Map.drop(draft, ["registration", "wedging"]) == legacy
    assert draft["fieldside"]["region"]["cross"] == [3.5, 2.4, -1]
    assert draft["text"] == "  ROOM  "
    wedging = draft["wedging"]
    assert wedging["anchor"] == [3, 1.9, -1]
    assert wedging["address"] == [0, -0.5]
    assert wedging["cross"]["id"] == "eighth:TWO-projectioning-cross"
    assert wedging["cross"]["width"] == 2
    assert wedging["cross"]["revision"] == "originating-relationings/1"
    assert wedging["crossing"]["id"] == "constitutional:HERE"
    assert wedging["crossing"]["width"] == 4
    [crossing_x, crossing_y, crossing_z] = wedging["crossing"]["anchor"]
    assert crossing_x == 3
    assert_in_delta crossing_y, 1.4934779488284244, 1.0e-12
    assert_in_delta crossing_z, -2.516681124075521, 1.0e-12
    assert wedging["road"]["bearing"] == "XT TOWARD YT"
    assert wedging["road"]["from"] == [1, 2.7760882046863022, -0.37077550369791723]
    assert wedging["road"]["toward"] == [5, 0.7239117953136975, -3.8042244963020826]

    assert {:ok, qualified} = Authorship.qualify(draft, [])
    assert qualified["wedging"] == wedging
    assert qualified["placement"] == earlier["placement"]
    assert qualified["physicalPassage"]["station"] == 24
    assert qualified["physicalPassage"]["margin"] == -0.15
    assert qualified["receipt"] == nil and qualified["actualAcquisitionDelta"] == 0
  end

  test "qualifying only through A preserves B Standing while A stages another TERM" do
    assert {:ok, first} = Authorship.build(@fields, 1, [])
    staged = readback("staging", first, nil)
    assert staged["direction"] == "A→B"
    assert staged["b"]["prospective"] == staged["a"]["draft"]
    assert staged["b"]["standing"] == nil
    refute staged["b"]["projectionAvailable"]

    confirmed = readback("confirmed", first, nil)
    assert confirmed["b"]["projectionAvailable"]
    assert confirmed["b"]["standing"] == nil
    assert {:ok, held} = Authorship.qualify(first, [])
    previous = readback("qualified", nil, held)
    assert previous["b"]["standing"]["source"] == first["source"]
    assert previous["b"]["standing"]["wedging"] == first["wedging"]

    assert {:ok, second} =
             Authorship.build(%{@fields | "words" => "OVER ACROSS", "wedging" => "above"}, 2, [
               held
             ])

    continuing = readback("staging", second, held)
    assert continuing["b"]["standing"] == previous["b"]["standing"]
    assert continuing["b"]["prospective"]["wedging"]["anchor"] == [3, 2.9, -1]
    assert continuing["b"]["prospective"]["term"] != continuing["b"]["standing"]["term"]
    assert continuing["b"]["prospective"]["turn"] == continuing["b"]["standing"]["turn"]
  end

  test "missing or substituted signed appointment and fabricated receipt refuse qualification" do
    assert {:error, :wedging} = Authorship.build(%{@fields | "wedging" => "foreign"}, 1, [])
    assert {:ok, draft} = Authorship.build(@fields, 1, [])
    wedging = draft["wedging"]

    for damaged <- [
          Map.delete(draft, "wedging"),
          put_in(draft, ["wedging", "anchor"], [3, 1.9, -1.5]),
          put_in(draft, ["wedging", "crossing"], wedging["cross"]),
          put_in(draft, ["wedging", "road", "source"], "unrelated"),
          put_in(draft, ["receipt"], "counterfeit")
        ] do
      assert {:error, :source} = Authorship.qualify(damaged, [])
    end
  end

  defp readback(phase, draft, standing) do
    Directional.readback(%{
      "phase" => phase,
      "revision" => 1,
      "draft" => draft,
      "standing" => standing,
      "b" => %{"standing" => "forged independent authority"}
    })
  end
end
