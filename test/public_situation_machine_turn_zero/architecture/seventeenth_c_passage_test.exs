defmodule PublicSituationMachineTurnZero.SeventeenthCPassageTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{Record, TenthMaterial}
  alias TenthMaterial.Passage

  @app :public_situation_machine_turn_zero
  @fixture_env "PSM_COMPOSITION_FIXTURE_DB"
  @pose %{phase: :pocketing, room: "ROOMING/01"}
  @frame "rooming:pretend/01/pocketing/01/HERE-HERE"

  setup do
    routes = Application.fetch_env(@app, :dev_routes)
    database = System.get_env(@fixture_env)
    Application.put_env(@app, :dev_routes, true)
    System.put_env(@fixture_env, Repo.config()[:database])
    sandbox = Sandbox.start_owner!(Repo)

    on_exit(fn ->
      Sandbox.stop_owner(sandbox)

      case routes do
        {:ok, flag} -> Application.put_env(@app, :dev_routes, flag)
        :error -> Application.delete_env(@app, :dev_routes)
      end

      if database,
        do: System.put_env(@fixture_env, database),
        else: System.delete_env(@fixture_env)
    end)

    fixture =
      "docs/architecture/inspectioning/one-working-machine/composition.json"
      |> File.read!()
      |> Jason.decode!()

    <<uuid::binary-size(16), _::binary>> = Base.decode16!(fixture["revision"], case: :lower)
    Repo.insert!(%Record{id: Ecto.UUID.load!(uuid), standing: fixture})
    %{owner: Ecto.UUID.generate()}
  end

  test "two retained placements share one PITTONING and keep their exact prospective address through explicit succession",
       %{owner: owner} do
    ground(owner, "ground", %{"scope" => "personal"})
    ground(owner, "navigate", %{"folder" => "garden"})

    origin =
      ground(owner, "appoint_pittoning", %{"file" => "garden-notes", "bearing" => "XT TOWARD YT"})

    first = reference(owner, 0.18, -0.10)["particularReference"]
    source = ground(owner, "appoint_fountain", %{"resource" => "garden-notes"})
    incoming = ground(owner, "incoming", %{"open" => true})
    received = ground(owner, "receive")
    holding_record = received["lockings"]["mixing"]
    assert source["fountain"] == received["fountain"]
    assert incoming["lockings"]["outgoing"] == false
    assert holding_record["actualAcquisitionDelta"] == 0

    first_draft = prepare(owner, received, 0, "UP OVER")
    assert {:ok, first_plane} = Passage.back_plane(first_draft["draft"])
    assert first_plane["origin"] == [6.795, 3.02, -1.975]

    first_result = re_step(owner, received, first_draft)
    first_b = first_result["standing"]
    assert first_b["passage"]["backPlane"] == first_plane
    assert first_b["seventeenth"]["reference"] == first

    plate =
      "docs/architecture/inspectioning/one-working-machine/seventeenth-c-authored-witness.json"
      |> File.read!()
      |> Jason.decode!()

    assert plate["material"] == Map.take(first_b, ~w(text term turn material source revision))

    assert plate["placement"] ==
             Map.take(first_b["placement"], ~w(head tail path projected developed))

    assert plate["reference"] == Map.take(first, ~w(address anchor segmentation sourceRevision))
    assert plate["prospectiveTableB"] == first_plane["origin"]
    assert plate["qualifiedTableB"] == first_b["passage"]["backPlane"]["origin"]
    assert plate["physicalPassage"] == first_b["physicalPassage"]
    assert plate["physicalReceipt"] == first_b["receipt"]

    next = reference(owner, -0.24, 0.16)
    second = next["particularReference"]
    assert second["segmentation"] == first["segmentation"] && first["segmentation"] == @frame
    assert second["pittoning"] == first["pittoning"]
    assert second["predecessor"] == first["id"]
    assert second["anchor"] != first["anchor"]
    assert next["earlierReferences"] == [first]
    assert next["pittoning"] == origin["pittoning"]
    assert {:ok, ^first_result} = TenthMaterial.read(owner)

    second_draft = prepare(owner, next, first_result["revision"], "FROM HERE")
    assert second_draft["standing"] == first_b
    assert second_draft["seventeenthHolding"]["reference"] == second
    assert {:ok, next_plane} = Passage.back_plane(second_draft["draft"])
    assert [tx, 3.02, tz] = next_plane["origin"]
    assert_in_delta tx, 6.69, 1.0e-12
    assert_in_delta tz, -2.04, 1.0e-12
    assert next_plane != first_plane

    command = furnishing(second_draft)

    assert {:error, :unauthorized} =
             TenthMaterial.command_seventeenth(owner, :tf, command, @pose, next["revision"])

    assert {:error, :unrelated} =
             TenthMaterial.command_seventeenth(
               owner,
               :ft,
               %{command | "term" => "foreign"},
               @pose,
               next["revision"]
             )

    assert {:ok, ^second_draft} = TenthMaterial.read(owner)
    assert {:ok, ^next} = Grounding.read(owner)

    result = re_step(owner, next, second_draft)
    standing = result["standing"]
    authored = second_draft["draft"]

    for key <- ~w(term turn material source revision text room pocket pointer wedging zeroeth) do
      assert standing[key] == authored[key]
    end

    assert standing["seventeenth"]["pin"] == second_draft["seventeenthHolding"]["pin"]

    assert standing["seventeenth"]["pin"]["turnAddress"] !=
             first_b["seventeenth"]["pin"]["turnAddress"]

    assert standing["seventeenth"]["reference"] == second
    assert standing["grounding"]["appointment"] == origin["pittoning"]
    assert standing["passage"]["backPlane"] == next_plane
    assert standing["passage"]["occupiedReceipt"] == nil
    assert standing["actualAcquisitionDelta"] == 0
    assert standing["receipt"] == nil

    assert standing["physicalPassage"] == %{
             "margin" => -0.15,
             "sourceMargin" => -0.1499999999999999,
             "obstacle" => "cb:seat",
             "station" => 24
           }

    assert [^first_b] = result["earlier"]
    assert result["seventeenthHolding"] == nil
    assert {:ok, final} = Grounding.read(owner)

    assert final["lockings"] == %{
             "incoming" => false,
             "outgoing" => false,
             "mixing" => holding_record
           }

    assert {:error, :outgoing_closed} =
             Grounding.command(owner, :ft, %{
               "action" => "furnish",
               "expected" => final["revision"]
             })

    assert {:ok, ^final} = Grounding.read(owner)
    assert {:ok, ^result} = TenthMaterial.read(owner)
  end

  defp ground(owner, action, fields \\ %{}) do
    {:ok, current} = Grounding.read(owner)
    command = Map.merge(fields, %{"action" => action, "expected" => current["revision"]})
    assert {:ok, next} = Grounding.command(owner, :ft, command)
    next
  end

  defp reference(owner, u, v) do
    {:ok, current} = Grounding.read(owner)

    ground(owner, "appoint_reference", %{
      "pittoning" => current["pittoning"]["id"],
      "u" => u,
      "v" => v,
      "operativeFoot" => "left",
      "lanterning" => "Little ROUNDING Footing /12"
    })
  end

  defp prepare(owner, grounding, material_revision, words) do
    command = %{
      "action" => "prepare",
      "expected" => material_revision,
      "material" => %{
        "field" => "seat",
        "name" => "Particular authored extent",
        "where" => "HERE-HERE FROM HERE",
        "region" => "center",
        "wedging" => "above",
        "words" => words
      }
    }

    assert {:ok, next} =
             TenthMaterial.command_seventeenth(owner, :ft, command, @pose, grounding["revision"])

    next
  end

  defp furnishing(draft) do
    draft["draft"]
    |> Map.take(~w(term material))
    |> Map.merge(%{"action" => "furnish", "expected" => draft["revision"]})
  end

  defp re_step(owner, grounding, draft) do
    assert {:ok, next} =
             TenthMaterial.command_seventeenth(
               owner,
               :ft,
               furnishing(draft),
               @pose,
               grounding["revision"]
             )

    next
  end
end
