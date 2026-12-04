defmodule PublicSituationMachineTurnZero.SeventeenthGroundingTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{Record, TenthMaterial}
  alias TenthMaterial.SeventeenthTurn

  @app :public_situation_machine_turn_zero
  @fixture_env "PSM_COMPOSITION_FIXTURE_DB"
  @path "docs/architecture/inspectioning/one-working-machine/composition.json"
  @pose %{phase: :pocketing, room: "ROOMING/01"}
  @selected %{
    "u" => "0.18",
    "v" => "-0.10",
    "scissor" => "0.4",
    "bias" => "-0.1",
    "operativeFoot" => "right",
    "lanterning" => "Little ROUNDING Footing /24"
  }
  @authored %{
    "field" => "seat",
    "name" => "Seated Bearing",
    "where" => "FROM the native Seat",
    "region" => "center",
    "wedging" => "above",
    "words" => "The particular held words"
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

  test "finite HERE-HERE accepts an exact File lineage and preserves signed predecessors", %{
    owner: owner
  } do
    advance(owner, "ground", %{"scope" => "personal"})
    chosen = advance(owner, "navigate", %{"folder" => "garden"})
    missing = appointment(chosen, %{"pittoning" => "unissued"})
    assert {:error, :reference_origin} = Grounding.command(owner, :ft, missing)
    assert {:ok, ^chosen} = Grounding.read(owner)

    origin = ground_file(owner)
    valid = appointment(origin)
    assert {:error, :unauthorized} = Grounding.command(owner, :tf, valid)
    assert {:error, :stale} = Grounding.command(owner, :ft, %{valid | "expected" => 0})
    assert {:error, :pocket_boundary} = Grounding.command(owner, :ft, %{valid | "u" => "0.49"})

    assert {:error, :purchase_fields} =
             Grounding.command(owner, :ft, %{valid | "lanterning" => "detached"})

    assert {:ok, ^origin} = Grounding.read(owner)

    assert {:ok, appointed} = Grounding.command(owner, :ft, valid)
    first = appointed["particularReference"]
    assert first["predecessor"] == nil
    assert first["hereHere"] == "eighth:TWO-projectioning-cross"
    assert first["address"] == [0.18, -0.10]
    assert first["anchor"] == [3.18, 2.3, -1]
    assert first["file"] == origin["pittoning"]["file"]
    assert first["restingFoot"] == "left"
    assert appointed["referenceUsable"]
    assert {:error, :same_reference} = Grounding.command(owner, :ft, appointment(appointed))

    next = elect(owner, %{"u" => "-0.25", "operativeFoot" => "left"})
    assert next["earlierReferences"] == [first]
    assert next["particularReference"]["predecessor"] == first["id"]
    assert next["pittoning"] == origin["pittoning"]
    assert next["lockings"] == origin["lockings"]
    assert {:ok, %{"standing" => nil, "draft" => nil}} = TenthMaterial.read(owner)
  end

  test "the signed Wall pins the actual staged Tail and closure furnishes B atomically", %{
    owner: owner
  } do
    equipped(owner)
    given = advance(owner, "receive", %{})
    held_source = given["lockings"]["mixing"]
    draft = prepare(owner, 0, given["revision"])
    holding = draft["seventeenthHolding"]
    pin = holding["pin"]
    assert holding["reference"] == given["particularReference"]
    assert holding["source"] == draft["draft"]["source"]
    assert holding["region"] == "AI:mixing"
    assert holding["state"] == "held within Mixing Region"
    assert holding["physicalSeal"] == nil
    assert pin["line"] == "XT TOWARD YT TOWARD YT TOWARD YT"
    assert pin["id"] == "tuple:re-step-wall"
    assert pin["tail"] == get_in(draft, ["draft", "accounts", "stringing", "terminalTail"])

    assert pin["tailAddress"] ==
             List.last(get_in(draft, ["draft", "accounts", "chaining", "reservations"]))[
               "trailingToe"
             ]["id"]

    assert pin["finiteContinuation"] == nil
    assert {:ok, ^given} = Grounding.read(owner)

    changes =
      Map.merge(material_command(draft, "rehearse"), %{
        "changes" => %{"words" => "Longer particular words now"}
      })

    assert {:error, :reference_changed} =
             run(owner, %{changes | "changes" => %{"wedging" => "from"}}, given["revision"])

    assert {:ok, restaged} = run(owner, changes, given["revision"])
    pin2 = get_in(restaged, ["seventeenthHolding", "pin"])
    assert pin2["tail"] != pin["tail"]
    assert pin2["turnAddress"] == pin["turnAddress"]
    assert get_in(restaged, ["seventeenthHolding", "earlierPins"]) == [pin]
    assert {:ok, ^given} = Grounding.read(owner)

    furnish = material_command(restaged, "furnish")
    assert {:error, :grounding_stale} = run(owner, furnish, given["revision"] - 1)

    assert {:error, :unauthorized} =
             TenthMaterial.command_seventeenth(owner, :tf, furnish, @pose, given["revision"])

    assert {:error, :unrelated} = run(owner, %{furnish | "term" => "foreign"}, given["revision"])
    assert {:ok, ^restaged} = TenthMaterial.read(owner)
    assert {:ok, ^given} = Grounding.read(owner)

    assert {:ok, result} = run(owner, furnish, given["revision"])
    secured = result["standing"]
    assert secured["grounding"]["appointment"] == given["pittoning"]
    assert secured["seventeenth"]["pin"] == pin2
    assert secured["seventeenth"]["consequent"]["delta"] == [0, 1, 1]
    assert [out, up, from] = secured["seventeenth"]["consequent"]["return"]
    [x, y, z] = from
    assert up == [x, y + 1, z]
    assert out == [x, y + 1, z + 1]
    assert secured["seventeenth"]["consequent"]["receipt"] == nil

    assert {:ok,
            %{"lockings" => %{"incoming" => false, "outgoing" => false, "mixing" => ^held_source}}} =
             Grounding.read(owner)

    assert {:ok, ^result} = TenthMaterial.read(owner)

    altered = put_in(restaged, ["seventeenthHolding", "pin", "id"], "fabricated-wall")
    assert {:error, :wall_pin} = SeventeenthTurn.retain(result, altered)
    advance(owner, "outgoing", %{"open" => true})
    furnished = advance(owner, "furnish", %{})
    assert furnished["lockings"]["mixing"] == nil
    assert [same] = furnished["harbor"]
    assert same["id"] == held_source["id"]
    assert same["actualAcquisitionDelta"] == 0
    assert {:ok, ^result} = TenthMaterial.read(owner)
  end

  test "new reference or scoped source cannot move the current pinned Holding", %{owner: owner} do
    source = equipped(owner)
    staged = prepare(owner, 0, source["revision"])
    cmd = material_command(staged, "furnish")

    new_source =
      advance(owner, "appoint_fountain", %{
        "resource" => "garden-notes",
        "name" => "Reappointed resource"
      })

    assert {:error, :holding_source_changed} = run(owner, cmd, new_source["revision"])
    assert {:ok, ^new_source} = Grounding.read(owner)
    assert {:ok, ^staged} = TenthMaterial.read(owner)

    successor = elect(owner, %{"v" => "0.21"})
    assert {:error, :reference_changed} = run(owner, cmd, successor["revision"])
    assert {:ok, ^successor} = Grounding.read(owner)
    assert {:ok, ^staged} = TenthMaterial.read(owner)

    assert {:ok, withdrawn} =
             run(owner, material_command(staged, "cancel"), successor["revision"])

    refute withdrawn["seventeenthHolding"]
    refute withdrawn["standing"]
    fresh = prepare(owner, withdrawn["revision"], successor["revision"])
    assert fresh["seventeenthHolding"]["reference"] == successor["particularReference"]

    assert fresh["seventeenthHolding"]["pin"]["turnAddress"] !=
             staged["seventeenthHolding"]["pin"]["turnAddress"]
  end

  test "rehearsing an inherited draft cannot silently replace its bound originating PITTONING", %{
    owner: owner
  } do
    advance(owner, "ground", %{"scope" => "personal"})
    advance(owner, "navigate", %{"folder" => "garden"})
    origin = ground_file(owner)
    draft = prepare(owner, 0, origin["revision"])
    assert draft["fashioningGrounding"] == origin["pittoning"]
    refute draft["seventeenthHolding"]

    next =
      advance(owner, "appoint_pittoning", %{"file" => "garden-notes", "bearing" => "OVER ACROSS"})

    rehearsal =
      Map.put(material_command(draft, "rehearse"), "changes", %{"words" => "A further prospect"})

    assert {:error, :pittoning_changed} = run(owner, rehearsal, next["revision"])
    assert {:ok, ^draft} = TenthMaterial.read(owner)
    assert {:ok, ^next} = Grounding.read(owner)
  end

  defp ground_file(owner) do
    advance(owner, "appoint_pittoning", %{"file" => "garden-notes", "bearing" => "XT TOWARD YT"})
  end

  defp equipped(owner) do
    advance(owner, "ground", %{"scope" => "personal"})
    advance(owner, "navigate", %{"folder" => "garden"})
    ground_file(owner)
    elect(owner)
    advance(owner, "appoint_fountain", %{"resource" => "garden-notes"})
    advance(owner, "incoming", %{"open" => true})
  end

  defp appointment(state, fields \\ %{}) do
    @selected
    |> Map.merge(%{
      "action" => "appoint_reference",
      "expected" => state["revision"],
      "pittoning" => get_in(state, ["pittoning", "id"])
    })
    |> Map.merge(fields)
  end

  defp elect(owner, fields \\ %{}) do
    {:ok, state} = Grounding.read(owner)
    {:ok, next} = Grounding.command(owner, :ft, appointment(state, fields))
    next
  end

  defp advance(owner, action, fields) do
    {:ok, state} = Grounding.read(owner)

    {:ok, next} =
      Grounding.command(
        owner,
        :ft,
        Map.merge(fields, %{"action" => action, "expected" => state["revision"]})
      )

    next
  end

  defp prepare(owner, revision, grounding_revision) do
    {:ok, next} =
      run(
        owner,
        %{"action" => "prepare", "expected" => revision, "material" => @authored},
        grounding_revision
      )

    next
  end

  defp run(owner, command, revision),
    do: TenthMaterial.command_seventeenth(owner, :ft, command, @pose, revision)

  defp material_command(state, action) do
    state["draft"]
    |> Map.take(~w(term material))
    |> Map.merge(%{"action" => action, "expected" => state["revision"]})
  end
end
