defmodule PublicSituationMachineTurnZero.Grounding.CabinetTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardThreshold}

  @tag :tmp_dir
  test "owned physical file, consented reciprocal G, access and integrity refusal", %{
    tmp_dir: root
  } do
    File.chmod!(root, 0o700)

    keys = ["PSM_GROUNDWARD_CABINET_ROOT", "PSM_COMPOSITION_FIXTURE_DB"]
    original = Map.new(keys, &{&1, System.get_env(&1)})
    routes = Application.fetch_env(:public_situation_machine_turn_zero, :dev_routes)

    on_exit(fn ->
      for {key, value} <- original do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      case routes do
        {:ok, setting} ->
          Application.put_env(:public_situation_machine_turn_zero, :dev_routes, setting)

        :error ->
          Application.delete_env(:public_situation_machine_turn_zero, :dev_routes)
      end
    end)

    System.put_env("PSM_GROUNDWARD_CABINET_ROOT", root)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])
    Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

    owner = Ecto.UUID.generate()
    assert {:ok, _} = ground(owner, "personal", 0)
    [pocket | _] = CardThreshold.source()["pockets"]

    for {operation, params} <- [
          {"originate_rooming", %{"name" => "Bounded"}},
          {"elect_pocket", %{"id" => pocket["key"]}},
          {"open_pocket", %{"id" => pocket["key"], "preceding" => 0}},
          {"fashion", %{"text" => "G", "door" => "ROOMING/01"}}
        ] do
      assert {:ok, _} = Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
    end

    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)

    assert {:error, :unauthorized} =
             Grounding.cabinet(owner, :tf, "preserve", "card-pretend/1", "personal")

    assert {:error, :cabinet_unavailable} = Grounding.cabinet(Ecto.UUID.generate(), :ft)

    assert {:ok, %{"cardMotor" => card}} = Grounding.read(owner)
    material = CardMotor.rooming_piece(card)

    assert {:ok, %{files: [%{status: :verified, entry: entry, material: %{"text" => "G"}}]}} =
             Grounding.cabinet(owner, :ft, "preserve", material["id"], "personal")

    assert {:ok, %{files: [%{entry: ^entry}]}} =
             Grounding.cabinet(owner, :ft, "preserve", material["id"], "personal")

    reference = entry["reference"]
    assert {:error, _} = Grounding.cabinet(owner, :ft, "horn", reference, "personal")
    assert {:ok, _} = ground(owner, "work", 1)
    assert {:ok, _} = Grounding.cabinet(owner, :ft, "consent", nil, "work")
    assert {:ok, _} = ground(owner, "personal", 2)
    assert {:ok, _} = Grounding.cabinet(owner, :ft, "horn", reference, "personal")
    assert {:ok, _} = ground(owner, "work", 3)

    assert {:ok, %{files: [%{entry: delivered, status: :verified, material: %{"text" => "G"}}]}} =
             Grounding.cabinet(owner, :tf)

    assert delivered["receivedAt"] == "work"
    assert delivered["digest"] == entry["digest"]
    assert delivered["reference"] == reference
    assert delivered["orientation"]["face"] == "B"

    [physical] = Path.wildcard(Path.join([root, "*", "*.json"]))

    assert {:ok, %{"text" => "G", "via" => "constitutional:HERE"}} =
             physical |> File.read!() |> Jason.decode()

    File.write!(physical, "altered outside the Machine")

    assert {:ok, %{files: [%{status: :unavailable, material: nil}]}} =
             Grounding.cabinet(owner, :tf)
  end

  defp ground(owner, scope, revision),
    do:
      Grounding.command(owner, :ft, %{
        "action" => "ground",
        "expected" => revision,
        "scope" => scope
      })
end
