defmodule PublicSituationMachineTurnZero.SixteenthGroundingTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{Record, TenthMaterial}
  alias PublicSituationMachineTurnZero.Grounding.SixteenthApproach

  @app :public_situation_machine_turn_zero
  @fixture_env "PSM_COMPOSITION_FIXTURE_DB"
  @path "docs/architecture/inspectioning/one-working-machine/composition.json"
  @pose %{phase: :pocketing, room: "ROOMING/01"}
  @fields %{
    "field" => "seat",
    "name" => "Seated Facing",
    "where" => "FROM the native Seat",
    "region" => "center",
    "wedging" => "center"
  }

  setup do
    previous_routes = Application.fetch_env(@app, :dev_routes)
    previous_db = System.get_env(@fixture_env)
    Application.put_env(@app, :dev_routes, true)
    System.put_env(@fixture_env, Repo.config()[:database])
    sandbox = Sandbox.start_owner!(Repo)

    on_exit(fn ->
      Sandbox.stop_owner(sandbox)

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
    %{owner: Ecto.UUID.generate()}
  end

  test "the opening is conjoint and only the explicit private office appoints a particular File File",
       %{owner: owner} do
    approach = SixteenthApproach.approach()

    assert %{"zero" => [3, 0, -2], "one" => [3, 1, -3], "segmentation" => ["T", "H", "E"]} =
             approach

    assert {:ok, %{"revision" => 0, "approach" => ^approach, "pittoning" => nil}} =
             Grounding.read(owner)

    registered = advance(owner, "ground", %{"scope" => "personal"})
    assert registered["pittoning"] == nil
    assert registered["fileChoices"] == []
    garden = advance(owner, "navigate", %{"folder" => "garden"})
    assert [%{"id" => "garden-notes"}] = garden["fileChoices"]
    assert garden["pittoning"] == nil

    command = %{
      "expected" => garden["revision"],
      "action" => "appoint_pittoning",
      "file" => "garden-notes",
      "bearing" => "XT TOWARD YT"
    }

    assert {:error, :unauthorized} = Grounding.command(owner, :tf, command)
    assert {:error, :stale} = Grounding.command(owner, :ft, %{command | "expected" => 0})

    assert {:error, :pittoning_file} =
             Grounding.command(owner, :ft, %{command | "file" => "work-ledger"})

    assert {:error, :pittoning_file} =
             Grounding.command(owner, :ft, %{command | "file" => "garden"})

    assert {:error, :pittoning_bearing} =
             Grounding.command(owner, :ft, %{command | "bearing" => "invented"})

    assert {:ok, ^garden} = Grounding.read(owner)

    assert {:ok, %{"pittoning" => first}} = Grounding.command(owner, :ft, command)
    assert first["predecessor"] == nil
    assert %{"id" => "garden", "kind" => "folder", "revision" => "sha256:" <> _} = first["folder"]

    assert %{"id" => "garden-notes", "kind" => "text", "revision" => "sha256:" <> _} =
             first["file"]

    assert %{"zero" => [3, 0, -2], "one" => [3, 1, -3]} = first["approach"]

    assert {:error, :same_pittoning} =
             Grounding.command(owner, :ft, %{command | "expected" => first["revision"]})

    plans = advance(owner, "navigate", %{"folder" => "plans"})
    assert plans["pittoning"] == first
    next = appoint(owner, "garden-log", "OVER ACROSS")
    assert [^first] = next["earlierPittonings"]
    assert next["pittoning"]["predecessor"] == first["id"]
    assert next["pittoning"]["id"] != first["id"]
    assert next["pittoning"]["approach"] == first["approach"]
    assert {:ok, %{"pittoning" => nil}} = Grounding.read(Ecto.UUID.generate())
  end

  test "ordinary staging binds a particular originating Standing and a changed appointment refuses both writes",
       %{owner: owner} do
    advance(owner, "ground", %{"scope" => "personal"})
    advance(owner, "navigate", %{"folder" => "garden"})
    first = appoint(owner, "garden-notes", "XT TOWARD YT")["pittoning"]
    advance(owner, "appoint_fountain", %{"resource" => "garden-notes"})
    valve = advance(owner, "incoming", %{"open" => true})
    stage = prepare(owner, 0, valve["revision"], "The first particular words")
    assert stage["fashioningGrounding"] == first
    assert {:ok, ^valve} = Grounding.read(owner)

    cmd = furnish(stage)

    assert {:error, :grounding_stale} =
             TenthMaterial.command_sixteenth(owner, :ft, cmd, @pose, valve["revision"] - 1)

    assert {:ok, ^stage} = TenthMaterial.read(owner)
    assert {:ok, ^valve} = Grounding.read(owner)

    assert {:ok, received} =
             TenthMaterial.command_sixteenth(owner, :ft, cmd, @pose, valve["revision"])

    held = received["standing"]
    assert held["grounding"]["appointment"] == first
    assert held["grounding"]["term"] == held["term"]
    assert held["grounding"]["source"] == held["source"]
    assert held["grounding"]["wedging"] == held["wedging"]
    assert held["grounding"]["receipt"] == nil
    assert {:ok, %{"lockings" => %{"incoming" => false}}} = Grounding.read(owner)

    valve = advance(owner, "incoming", %{"open" => true})
    stage = prepare(owner, received["revision"], valve["revision"], "The second particular words")
    assert stage["standing"] == held
    next = appoint(owner, "garden-notes", "OVER ACROSS")
    assert next["lockings"]["incoming"]

    assert {:error, :pittoning_changed} =
             TenthMaterial.command_sixteenth(owner, :ft, furnish(stage), @pose, next["revision"])

    assert {:ok, ^stage} = TenthMaterial.read(owner)
    assert {:ok, ^next} = Grounding.read(owner)
  end

  defp advance(owner, action, fields) do
    {:ok, state} = Grounding.read(owner)
    command = Map.merge(fields, %{"action" => action, "expected" => state["revision"]})
    {:ok, next} = Grounding.command(owner, :ft, command)
    next
  end

  defp appoint(owner, file, bearing) do
    advance(owner, "appoint_pittoning", %{"file" => file, "bearing" => bearing})
  end

  defp prepare(owner, revision, grounding_revision, words) do
    command = %{
      "action" => "prepare",
      "expected" => revision,
      "material" => Map.put(@fields, "words", words)
    }

    {:ok, next} = TenthMaterial.command_sixteenth(owner, :ft, command, @pose, grounding_revision)
    next
  end

  defp furnish(state) do
    draft = state["draft"]

    %{
      "action" => "furnish",
      "expected" => state["revision"],
      "term" => draft["term"],
      "material" => draft["material"]
    }
  end
end
