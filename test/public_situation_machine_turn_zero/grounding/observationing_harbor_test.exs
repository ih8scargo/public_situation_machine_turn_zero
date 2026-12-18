Code.require_file("../../browser/appliance_observationing_harbor_fixture.exs", __DIR__)

defmodule PublicSituationMachineTurnZero.Grounding.ObservationingHarborTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings, HarborMouthing}
  alias PublicSituationMachineTurnZero.Grounding.Standing

  @moduletag :tmp_dir

  setup %{tmp_dir: root} do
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

    :ok
  end

  test "present and retained signed observations read exact Screens without restoring the earlier TURN" do
    human = CR058HarborFixture.profile()
    stranger = CR058HarborFixture.profile()
    assert {:ok, %{observations: [], currentTurn: 0}} = read(human.token, nil)

    first = CR058HarborFixture.acquire(human.token, 0, "A filed synthetic String")
    CR058HarborFixture.appoint(human.token, first)

    assert {:ok, %{observations: [%{"reference" => reference, "turn" => 1}]}} =
             read(human.token, nil)

    assert {:ok, %{reading: present}} = read(human.token, reference)
    assert present["phase"] == "Present observation"

    second = CR058HarborFixture.acquire(human.token, 1, "The continuing synthetic String")
    assert first["piece"]["id"] != second["piece"]["id"]
    start = Repo.get!(Standing, human.owner)
    assert {:ok, %{reading: earlier}} = read(human.token, reference)
    assert {:ok, %{reading: reciprocal}} = read(human.token, reference, "B")
    assert earlier["phase"] == "Retained observation"
    assert earlier["currentTurn"] == 2
    assert earlier["observedTurn"] == 1
    assert earlier["file"] == present["file"]
    assert earlier["term"] == present["term"]
    assert earlier["needle"] == present["needle"]
    assert earlier["secondYT"]["contact"] == nil
    assert earlier["netting"] == nil && earlier["lanterning"] == nil
    assert earlier["secondXT"]["corners"] != []

    assert Enum.map(earlier["secondXT"]["corners"], &CardRelationings.point(&1, "B")) ==
             reciprocal["secondXT"]["corners"]

    assert reference == earlier["file"]["reference"]
    assert {:error, _} = read(stranger.token, reference)
    assert {:error, _} = read(human.token, Ecto.UUID.generate())

    assert {:error, _} =
             Grounding.harbor_observation(human.token, "work", guard(human.token), reference, "A")

    assert {:error, _} =
             Grounding.harbor_observation(
               human.token,
               "personal",
               ["personal", -1, -1],
               reference,
               "A"
             )

    assert Repo.get!(Standing, human.owner) == start

    updated = Grounding.cabinet(human.token, :ft)
    assert {:ok, %{files: files}} = updated
    old = Enum.find(files, &(&1.entry["reference"] == reference)).entry
    root = System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT")
    File.write!(Path.join([root, old["directory"], old["file"]]), "Synthetic integrity failure")
    assert {:error, _} = read(human.token, reference)
    assert Repo.get!(Standing, human.owner) == start
  end

  test "live Harbor projects the elected Tail event into either chart without changing Standing" do
    human = CR058HarborFixture.profile()
    first = CR058HarborFixture.acquire(human.token, 0, "A signed synthetic Tail")
    CR058HarborFixture.appoint(human.token, first)
    material = first["piece"]["id"]
    params = %{"material" => material, "degrees" => "9"}

    %{cards: unpinned} = Grounding.diorama_standing(human.token)
    assert HarborMouthing.read(unpinned, "A")["tailPinning"] == nil

    assert {:error, _} =
             Grounding.card_event(human.token, :tf, "reappoint_harbor_tail", params, unpinned)

    assert {:ok, pinned} = CR058HarborFixture.event(human.token, "reappoint_harbor_tail", params)

    assert {:ok, %{observations: [%{"reference" => reference}], currentTurn: 1}} =
             read(human.token, nil)

    standing = Repo.get!(Standing, human.owner)
    assert {:ok, %{reading: filed_a}} = read(human.token, reference, "A")
    assert {:ok, %{reading: filed_b}} = read(human.token, reference, "B")
    live_a = HarborMouthing.read(pinned, "A")["tailPinning"]
    live_b = HarborMouthing.read(pinned, "B")["tailPinning"]

    assert live_a == filed_a["tailPinning"]
    assert live_b == filed_b["tailPinning"]
    assert %{"degrees" => 9.0, "material" => ^material, "turn" => 1} = live_a
    event = Enum.find(pinned["events"], &(&1["operation"] == "reappoint_harbor_tail"))
    assert live_a["occasion"] != nil
    assert live_a["occasion"] == event["occasion"]
    assert live_b["occasion"] == event["occasion"]

    assert Enum.map(live_b["regardedTail"], &CardRelationings.native_point(&1, "B"))
           |> List.flatten()
           |> Enum.zip(List.flatten(live_a["regardedTail"]))
           |> Enum.all?(fn {actual, expected} -> abs(actual - expected) < 1.0e-9 end)

    assert Repo.get!(Standing, human.owner) == standing
    assert HarborMouthing.read(CardMotor.initial(), "B")["tailPinning"] == nil
  end

  defp read(token, reference, face \\ "A"),
    do: Grounding.harbor_observation(token, "personal", guard(token), reference, face)

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end
end
