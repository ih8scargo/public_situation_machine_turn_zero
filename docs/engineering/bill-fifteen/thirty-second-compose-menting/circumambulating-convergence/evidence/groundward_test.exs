defmodule BillFifteenthCircumambulatingGroundwardTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.SteeringAccount
  alias PublicSituationMachineTurnZeroWeb.{AtRestLive, Endpoint}

  import Phoenix.LiveViewTest

  @moduletag :tmp_dir

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)

    keys = %{
      "PSM_COMPOSITION_FIXTURE_DB" => Repo.config()[:database],
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet
    }

    previous = Map.new(keys, fn {k, _} -> {k, System.get_env(k)} end)
    routes = Application.fetch_env(:public_situation_machine_turn_zero, :dev_routes)
    System.put_env(keys)
    Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

    on_exit(fn ->
      Enum.each(previous, fn
        {key, nil} -> System.delete_env(key)
        {key, value} -> System.put_env(key, value)
      end)

      case routes do
        {:ok, value} ->
          Application.put_env(:public_situation_machine_turn_zero, :dev_routes, value)

        :error ->
          Application.delete_env(:public_situation_machine_turn_zero, :dev_routes)
      end
    end)

    %{owner: Ecto.UUID.generate()}
  end

  test "authorized Groundward descriptor stays read-only until one explicit guarded TURN and Return",
       %{conn: conn, owner: owner} do
    assert {:ok, %{"id" => root}} = Grounding.open_personal(owner, :ft)
    aboard = event!(owner, "ordinary_aboard", %{})
    assert {:ok, before_read} = Grounding.read(owner)
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)

    assert {:ok, folder, nil} =
             Grounding.ordinary_resources(owner, root, ["garden"], nil, 0)

    assert folder["id"] == "garden"

    assert {:ok, ^folder, source} =
             Grounding.ordinary_resources(owner, root, ["garden"], "garden-notes", 0)

    assert source["folder"] == "garden"
    assert source["source"] == "priv/grounding/garden-notes.txt"
    assert source["revision"] =~ ~r/^sha256:[0-9a-f]{64}$/
    refute Map.has_key?(source, "content")
    assert {:ok, ^before_read} = Grounding.read(owner)

    assert {:error, :resource} =
             Grounding.ordinary_resources(owner, root, ["accounting"], "work-instructions", 0)

    assert {:error, :resource} =
             Grounding.ordinary_resources(
               Ecto.UUID.generate(),
               root,
               ["garden"],
               "garden-notes",
               0
             )

    point = %{
      "action" => "point",
      "along" => 0,
      "pivot" => 25,
      "address" => [0, 0],
      "occasion" => FurnishingSurface.ordinary_occasion(aboard)
    }

    _regarded = event!(owner, "ordinary_regarding", point)

    _draft =
      event!(owner, "ordinary_text", %{"text" => "Synthetic sectional witness", "turn" => "0"})

    elected = event!(owner, "ordinary_square", %{"index" => 3})
    approach = FurnishingSurface.ordinary_proposal(elected)
    token = FurnishingSurface.token(elected, approach)

    operation = %{
      "token" => token,
      "expected_holding" => root,
      "expected_sequence" => elected["sequence"],
      "ordinary_source" => %{"descriptor" => source, "path" => ["garden"]}
    }

    assert {:ok, prior} = Grounding.read(owner)
    stale = put_in(operation, ["ordinary_source", "descriptor", "revision"], "sha256:earlier")
    assert {:error, mismatch} = run(owner, "surface_open", stale)
    assert mismatch =~ "originating revision"
    assert {:error, _} = run(owner, "surface_open", %{operation | "expected_sequence" => -1})

    assert {:error, _} =
             run(owner, "surface_open", %{operation | "token" => "cancelled-confirmation"})

    assert {:ok, ^prior} = Grounding.read(owner)
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)

    assert {:ok, acquired} = run(owner, "surface_open", operation)
    turn = TheatreStanding.current_turn(acquired)
    assert turn["index"] == 1
    assert get_in(turn, ["reciprocalSuccession", "ordinaryResource"]) == source
    assert {:ok, %{files: [%{entry: file, status: :verified}]}} = Grounding.cabinet(owner, :ft)
    assert file["holding"] == root && file["turn"] == 1
    assert file["material"] == acquired["piece"]["id"]

    # A repeated pre-commit packet refuses without creating a second file or changing TURN.
    assert {:ok, held} = Grounding.read(owner)
    assert {:error, _} = run(owner, "surface_open", operation)
    assert {:ok, ^held} = Grounding.read(owner)

    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "circumambulating-detached",
      "tenth_machine_owner" => owner
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    render_hook(view, "at-rest-regard", %{"address" => "ninth-perch"})
    assert_reply view, %{context: %{selected: %{groundward: found}, standing: %{turn: 1}}}
    assert found.file == Map.take(file, ~w(reference material turn digest))
    refute Map.has_key?(found.file, "text")
    assert {:ok, ^held} = Grounding.read(owner)

    assert {:ok, identity} = Grounding.steering_identity(owner, root)
    assert identity["turn"] == 1 && is_binary(identity["receipt"])
    assert identity["cabinet"] == Map.take(file, ~w(reference digest))

    reading = %{
      "ordinaryContext" => [
        %{"id" => "tunnel", "forward" => %{"resource" => source, "filedResource" => source}}
      ]
    }

    schema = SteeringAccount.contemporary_schema()
    assert {:ok, docs} = SteeringAccount.snapshot(Endpoint, identity, reading, "primary", schema)

    assert {:ok, %{"identity" => ^identity, "operation" => %{"ordinaryContext" => restored}}} =
             SteeringAccount.restore(Endpoint, identity, docs, "primary")

    assert restored == reading["ordinaryContext"]

    assert {:error, _} =
             SteeringAccount.restore(
               Endpoint,
               %{identity | "audience" => "other"},
               docs,
               "primary"
             )

    altered = Map.update!(docs, "RE-Relationings", &(&1 <> "\n"))
    assert {:error, _} = SteeringAccount.restore(Endpoint, identity, altered, "primary")
    assert {:ok, ^held} = Grounding.read(owner)
  end

  defp event!(owner, op, data) do
    {:ok, result} = run(owner, op, data)
    result
  end

  defp run(owner, op, data), do: Grounding.card_event(owner, :ft, op, data, CardMotor.initial())
end
