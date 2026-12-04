defmodule PublicSituationMachineTurnZero.ThirteenthPretendingTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.Repo
  alias PublicSituationMachineTurnZero.Architecture.{Record, TenthMaterial}

  @composition "docs/architecture/inspectioning/one-working-machine/composition.json"
  @fields %{
    "name" => "Chair at the opening",
    "where" => "From the retained Seat",
    "words" => "First appointed expression",
    "region" => "toward",
    "wedging" => "below"
  }

  setup do
    otp = :public_situation_machine_turn_zero
    previous_routes = Application.fetch_env(otp, :dev_routes)
    previous_fixture = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(otp, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case previous_routes do
        {:ok, flag} -> Application.put_env(otp, :dev_routes, flag)
        :error -> Application.delete_env(otp, :dev_routes)
      end

      if previous_fixture,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", previous_fixture),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)

    owner = Sandbox.start_owner!(Repo)
    on_exit(fn -> Sandbox.stop_owner(owner) end)
    fixture = File.read!(@composition) |> Jason.decode!()
    <<digest::binary-size(16), _::binary>> = Base.decode16!(fixture["revision"], case: :lower)
    Repo.insert!(%Record{id: Ecto.UUID.load!(digest), standing: fixture})
    %{owner: Ecto.UUID.generate()}
  end

  test "direct RE-STEP and repeated rehearsal share one authority while prior Standing holds", %{
    owner: owner
  } do
    assert {:ok, first} = prepare(owner, 0, @fields)
    assert first["phase"] == "staging" and first["standing"] == nil
    assert {:error, :phase} = act(owner, first, "qualify")
    assert {:ok, qualified} = act(owner, first, "restep")
    held = qualified["standing"]
    assert held["text"] == @fields["words"]
    assert held["receipt"] == nil and held["actualAcquisitionDelta"] == 0
    assert held["physicalPassage"]["station"] == 24
    assert held["physicalPassage"]["margin"] == -0.15
    refute Map.has_key?(qualified, "rehearsal")

    assert {:ok, next} =
             prepare(owner, qualified["revision"], %{@fields | "words" => "Another expression"})

    assert {:ok, first_rehearsal} = act(owner, next, "rehearse", %{"wedging" => "above"})
    prospective = first_rehearsal["draft"]
    assert first_rehearsal["standing"] == held
    assert prospective["term"] == next["draft"]["term"]
    assert prospective["turn"] == held["turn"]
    assert prospective["wedging"]["anchor"] == [3, 2.9, -1]
    assert prospective["revision"] == 2

    assert {:ok, unchanged_again} = act(owner, first_rehearsal, "rehearse")
    assert unchanged_again["draft"] == prospective
    assert unchanged_again["rehearsal"] == %{"count" => 2, "draftRevision" => 2}
    assert unchanged_again["standing"] == held

    assert {:ok, wording_changed} =
             act(owner, unchanged_again, "rehearse", %{
               "wedging" => "from",
               "words" => "  Changed expression  "
             })

    revised = wording_changed["draft"]
    assert revised["source"] == prospective["source"] and revised["term"] == prospective["term"]
    assert revised["text"] == "  Changed expression  "
    assert revised["revision"] == 3
    assert revised["accounts"]["authored"]["revision"] == 3
    assert hd(revised["zeroeth"]["provenance"])["revision"] == 3
    assert revised["seventh"]["revision"] == 3
    assert wording_changed["standing"] == held

    assert {:error, :stale} = act(owner, next, "restep")
    assert {:ok, final} = act(owner, wording_changed, "restep")
    assert final["earlier"] == [held]
    assert final["standing"]["source"] == revised["source"]
    assert final["standing"]["wedging"] == revised["wedging"]
    assert final["standing"]["turn"] == held["turn"]
    assert final["standing"]["receipt"] == nil
    refute Map.has_key?(final, "rehearsal")
  end

  test "ordinary Regarding, foreign identity and invalid WEDGING cannot rehearse or furnish", %{
    owner: owner
  } do
    assert {:ok, first} = prepare(owner, 0, @fields)
    command = command(first, "restep")
    assert {:error, :unauthorized} = TenthMaterial.command(owner, :tf, command)

    invalid = Map.put(command, "material", "outside-the-appointed-material")
    assert {:error, :unrelated} = TenthMaterial.command(owner, :ft, invalid)

    assert {:error, :wedging} = act(owner, first, "rehearse", %{"wedging" => "foreign"})
    assert {:error, :fields} = act(owner, first, "rehearse", %{"words" => ""})
    assert {:error, :reverse_held} = act(owner, first, "reverse_material")
    assert {:ok, exact} = TenthMaterial.read(owner)
    assert exact == first
  end

  test "the author can stage the native Seat with its finite surface and independent Footing opportunity",
       %{owner: owner} do
    assert {:error, :field_source} = prepare(owner, 0, Map.put(@fields, "field", "unrelated"))
    assert {:ok, staged} = prepare(owner, 0, Map.put(@fields, "field", "seat"))
    source = staged["draft"]["placementing"]
    assert source["thing"] == "seat"
    assert source["nativeOrigin"] == [3, 1, -3]
    assert source["source"] == "composition.json#/things/id=seat"
    assert source["seam"]["between"] == [2, 3]
    assert source["footingOpportunity"]["extent"] == 0.5
    assert source["footingOpportunity"]["qualification"] == "prospective-only"
    assert source["surface"] == staged["draft"]["fieldside"]["sourcePaths"]

    assert {:ok, prospective} = act(owner, staged, "rehearse", %{"wedging" => "above"})
    assert prospective["draft"]["placementing"] == source
    assert prospective["standing"] == nil

    assert {:ok, constituted} = act(owner, prospective, "restep")
    assert constituted["standing"]["placementing"] == source
    assert constituted["standing"]["receipt"] == nil
    assert constituted["standing"]["physicalPassage"]["margin"] == -0.15
  end

  defp prepare(owner, revision, fields),
    do:
      TenthMaterial.command(owner, :ft, %{
        "action" => "prepare",
        "expected" => revision,
        "material" => fields
      })

  defp act(owner, state, action, changes \\ %{}),
    do: TenthMaterial.command(owner, :ft, Map.put(command(state, action), "changes", changes))

  defp command(state, action) do
    %{
      "action" => action,
      "expected" => state["revision"],
      "term" => state["draft"]["term"],
      "material" => state["draft"]["material"]
    }
  end
end
