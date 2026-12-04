defmodule PublicSituationMachineTurnZero.FifteenthContraptionTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{FifteenthContraption, Record, TenthMaterial}
  alias PublicSituationMachineTurnZero.Grounding.Operation

  @app :public_situation_machine_turn_zero
  @fixture_env "PSM_COMPOSITION_FIXTURE_DB"
  @path "docs/architecture/inspectioning/one-working-machine/composition.json"
  @pose %{phase: :pocketing, room: "ROOMING/01"}
  @fields %{
    "field" => "seat",
    "name" => "Seated Facing",
    "where" => "FROM the native Seat",
    "words" => "Exact private authored material",
    "region" => "center",
    "wedging" => "center"
  }

  test "the representative contact is finite and first bounds-preserving during the signed descent" do
    chart = FifteenthContraption.authority()
    assert {:ok, measured} = FifteenthContraption.terminal_contact(chart)
    assert measured["invariantCamera"] == [6, 6, -2]
    [from, incidence, under] = measured["crossCourse"]
    assert Enum.at(from, 1) > 3.02
    assert [6, 3.02, incidence_z] = incidence
    assert_in_delta incidence_z, -1.957573593, 1.0e-8
    assert_in_delta measured["boundedBoreMargin"], 0.116407108, 1.0e-8
    assert Enum.at(under, 1) < 2.98
    contact = measured["appointedContact"]
    assert contact["target"] == "cb:seat"
    assert contact["point"] == [3.175, 1.1, -3.0]
    assert_in_delta contact["travel"], 0.176568542, 1.0e-8
    assert_in_delta contact["separation"], 0.124852814, 1.0e-8
    assert contact["travel"] != abs(chart["nativeRefusal"]["margin"])

    counterfeit = %{
      "originatingTerm" => "term",
      "originatingSource" => "native",
      "appointedContact" => %{contact | "point" => [3.4, 1.1, -3.0]}
    }

    assert {:error, :pedal_contact} =
             Operation.close_from_restep(Operation.initial(), counterfeit)

    misses_lateral_support =
      chart
      |> put_in(["pedal", "shoeAnkle"], [3.4, 0.245, -2.57])
      |> put_in(["pedal", "shoeToe"], [3.4, 0.21, -2.435])

    assert {:error, :pedal_contact} =
             FifteenthContraption.terminal_contact(misses_lateral_support)

    assert {:error, :pedal_contact} =
             FifteenthContraption.terminal_contact(
               put_in(chart, ["pedal", "bearing"], [0, 1, -1])
             )

    assert {:error, :pedal_contact} =
             FifteenthContraption.terminal_contact(
               put_in(chart, ["camera", "origin"], [6, 5.8, -2])
             )
  end

  test "local rehearsal binds the elected original and refuses skipping physical order" do
    inactive = FifteenthContraption.inactive()
    exact = %{"material" => "retained-term", "source" => "the-authoritative-anchor"}
    assert {:ok, rest} = FifteenthContraption.advance(inactive, "start", exact)
    assert {:error, :pose} = FifteenthContraption.advance(rest, "lower", exact)
    assert {:ok, pivot} = FifteenthContraption.advance(rest, "pivot", exact)
    assert {:ok, crossing} = FifteenthContraption.advance(pivot, "step", exact)
    assert FifteenthContraption.readback(crossing, true).valve == "unchanged"

    assert {:ok, lowered} =
             FifteenthContraption.advance(crossing, "lower", %{"material" => "substitution"})

    assert %{contact: true, valve: "closed", material: "retained-term", receipt: nil} =
             FifteenthContraption.readback(lowered, true)

    assert {:ok, upstanding} = FifteenthContraption.advance(lowered, "regard", exact)
    assert {:ok, ^inactive} = FifteenthContraption.advance(upstanding, "return", exact)
  end

  test "the scoped incoming Valve and A-to-B transition commit together or both refuse" do
    own_fixture()
    owner = Ecto.UUID.generate()

    ground(owner, "ground", %{"scope" => "personal"})
    ground(owner, "navigate", %{"folder" => "garden"})
    ground(owner, "appoint_fountain", %{"resource" => "garden-notes"})
    ground(owner, "incoming", %{"open" => "true"})
    staged_ground = ground(owner, "receive", %{})
    assert staged_ground["lockings"]["incoming"]

    cmd = %{"action" => "prepare", "expected" => 0, "material" => @fields}
    assert {:ok, staged} = TenthMaterial.command_fourteenth(owner, :ft, cmd, @pose)

    furnish = %{
      "action" => "furnish",
      "expected" => staged["revision"],
      "term" => staged["draft"]["term"],
      "material" => staged["draft"]["material"]
    }

    assert {:error, :grounding_stale} =
             TenthMaterial.command_fifteenth(
               owner,
               :ft,
               furnish,
               @pose,
               staged_ground["revision"] - 1
             )

    assert {:ok, ^staged_ground} = Grounding.read(owner)
    assert {:ok, ^staged} = TenthMaterial.read(owner)

    assert {:error, :unauthorized} =
             TenthMaterial.command_fifteenth(
               owner,
               :tf,
               furnish,
               @pose,
               staged_ground["revision"]
             )

    assert {:error, :unrelated} =
             TenthMaterial.command_fifteenth(
               owner,
               :ft,
               %{furnish | "material" => "foreign"},
               @pose,
               staged_ground["revision"]
             )

    assert {:ok, qualified} =
             TenthMaterial.command_fifteenth(
               owner,
               :ft,
               furnish,
               @pose,
               staged_ground["revision"]
             )

    held = qualified["standing"]
    witness = held["contraption"]
    assert held["text"] == @fields["words"]
    assert held["receipt"] == nil
    assert held["physicalPassage"]["margin"] == -0.15
    assert witness["occupiedReceipt"] == nil
    assert witness["originatingTerm"] == held["term"]
    assert witness["valveClosure"]["incomingBefore"]
    assert {:ok, grounded} = Grounding.read(owner)
    refute grounded["lockings"]["incoming"]
    refute grounded["lockings"]["outgoing"]
    assert grounded["lockings"]["mixing"] == staged_ground["lockings"]["mixing"]
    assert grounded["pedalClosure"]["term"] == held["term"]
    assert grounded["pedalClosure"]["incomingAfter"] == false

    assert {:error, :stale} =
             TenthMaterial.command_fifteenth(owner, :ft, furnish, @pose, grounded["revision"])

    assert {:ok, next} =
             TenthMaterial.command_fourteenth(
               owner,
               :ft,
               %{
                 cmd
                 | "expected" => qualified["revision"],
                   "material" => %{@fields | "words" => "Next A"}
               },
               @pose
             )

    assert next["standing"] == held
    assert {:ok, ^grounded} = Grounding.read(owner)

    assert ground(owner, "incoming", %{"open" => "true"})["lockings"]["incoming"]
    assert {:ok, ^next} = TenthMaterial.read(owner)

    ground(owner, "incoming", %{"open" => "false"})
    outgoing = ground(owner, "outgoing", %{"open" => "true"})

    second_command = %{
      furnish
      | "expected" => next["revision"],
        "term" => next["draft"]["term"],
        "material" => next["draft"]["material"]
    }

    assert {:ok, received} =
             TenthMaterial.command_fifteenth(
               owner,
               :ft,
               second_command,
               @pose,
               outgoing["revision"]
             )

    assert received["earlier"] == [held]
    assert {:ok, after_second} = Grounding.read(owner)
    assert after_second["lockings"]["outgoing"]
    refute after_second["lockings"]["incoming"]
    assert after_second["lockings"]["mixing"] == staged_ground["lockings"]["mixing"]
  end

  defp ground(owner, action, fields) do
    {:ok, state} = Grounding.read(owner)

    {:ok, result} =
      Grounding.command(
        owner,
        :ft,
        Map.merge(fields, %{"action" => action, "expected" => state["revision"]})
      )

    result
  end

  defp own_fixture do
    previous_routes = Application.fetch_env(@app, :dev_routes)
    previous_db = System.get_env(@fixture_env)
    Application.put_env(@app, :dev_routes, true)
    System.put_env(@fixture_env, Repo.config()[:database])

    owner = Sandbox.start_owner!(Repo)

    on_exit(fn ->
      Sandbox.stop_owner(owner)

      case previous_routes do
        {:ok, flag} -> Application.put_env(@app, :dev_routes, flag)
        :error -> Application.delete_env(@app, :dev_routes)
      end

      if previous_db,
        do: System.put_env(@fixture_env, previous_db),
        else: System.delete_env(@fixture_env)
    end)

    fixture = @path |> File.read!() |> Jason.decode!()
    <<uuid::binary-size(16), _::binary>> = Base.decode16!(fixture["revision"], case: :lower)
    Repo.insert!(%Record{id: Ecto.UUID.load!(uuid), standing: fixture})
  end
end
