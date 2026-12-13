defmodule PublicSituationMachineTurnZero.Architecture.RoomingFashionTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    RoomingFashion,
    TheatreStanding
  }

  setup do
    app = :public_situation_machine_turn_zero
    prior_routes = Application.fetch_env(app, :dev_routes)
    prior_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case prior_routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if prior_db,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", prior_db),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  test "the one Groundward writer saves both localities, keeps distinct correspondence and refuses material Confirmationing" do
    owner = seat()
    one = draft(owner, ["garden"], "garden-notes", "First authorized String")
    initial = read(owner)
    assert initial["frame"]["one"]["constituted"] == nil
    assert initial["frame"]["two"]["constituted"] == nil
    refute initial["frame"]["offsetA"] == [0, 0, 0]
    assert initial["frame"]["one"]["pointA"] == initial["frame"]["one"]["inverseA"]
    assert {:error, _} = Grounding.rooming_fashion(owner, "personal", "poof", nil)

    assert {:error, :cancelled} =
             Repo.transaction(fn ->
               assert {:ok, _} =
                        action(owner, initial, "save", %{
                          "locality" => "one",
                          "digest" => initial["stringRevision"]
                        })

               Repo.rollback(:cancelled)
             end)

    assert read(owner) == initial
    first_patch = %{"locality" => "one", "digest" => initial["stringRevision"]}
    assert {:ok, first} = action(owner, initial, "save", first_patch)
    assert {:ok, %{"replayed" => true}} = action(owner, initial, "save", first_patch)
    assert first["record"]["one"]["authored"]["descriptor"] == one
    assert first["record"]["pending"] == nil
    assert {:ok, ^first} = Grounding.rooming_fashion(owner, "personal", "poof", nil)

    two = draft(owner, ["garden", "plans"], "garden-log", "Second authorized String")
    second_entry = read(owner)

    assert {:ok, second} =
             action(owner, second_entry, "save", %{
               "locality" => "two",
               "digest" => second_entry["stringRevision"]
             })

    assert second["record"]["two"]["authored"]["descriptor"] == two
    assert second["record"]["one"] == first["record"]["one"]

    assert {:ok, %{"framing" => framing}} =
             Grounding.rooming_fashion(owner, "personal", "rooming", nil)

    assert Map.keys(framing) |> Enum.sort() == ["one", "two"]

    assert {:ok, %{"constituted" => native}} =
             Grounding.rooming_fashion(owner, "personal", "pocketing", nil)

    assert native == first["frame"]["anchor"]
    refute native["pocket"] == second["frame"]["two"]["source"]

    assert {:error, _} =
             action(owner, second, "pending", %{
               "locality" => "one",
               "draft" => second["record"]["one"]["id"]
             })

    assert {:ok, pending} =
             action(owner, second, "pending", %{
               "locality" => "two",
               "draft" => second["record"]["two"]["id"]
             })

    request = pending["record"]["pending"]
    assert request["mountedPin"] == nil

    assert {:ok, elected} =
             action(owner, pending, "elect", %{
               "pending" => request["id"],
               "receiver" => request["preparedReceiver"]
             })

    election = elected["record"]["election"]
    head = request["headComputation"]
    tail = election["tailComputation"]
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(owner)

    legacy = %{
      "revision" => pending["revision"],
      "two" => pending["record"]["two"],
      "pending" => Map.delete(request, "headComputation")
    }

    assert {:error, "Re-appoint PENDING UN-BUTTONING at TWO to close its Head comparison first."} =
             RoomingFashion.change(
               pending["frame"],
               legacy,
               cards,
               %{
                 "action" => "elect",
                 "frame" => pending["frame"]["identity"],
                 "expected" => pending["revision"],
                 "pending" => request["id"],
                 "receiver" => request["preparedReceiver"]
               },
               nil
             )

    assert {:ok, %{"pending" => %{"id" => prior_id, "headComputation" => ^head}}} =
             RoomingFashion.change(
               pending["frame"],
               legacy,
               cards,
               %{
                 "action" => "pending",
                 "frame" => pending["frame"]["identity"],
                 "expected" => pending["revision"],
                 "locality" => "two",
                 "draft" => request["draft"]
               },
               nil
             )

    assert prior_id == request["id"]
    assert head["materialConfirmation"] == nil
    assert tail["materialTailReceipt"] == nil
    assert tail["materialTailAngle"] == nil
    assert tail["headComparison"] == head["comparisonReceipt"]
    refute head["comparisonReceipt"] == tail["comparisonReceipt"]
    assert read(owner)["record"]["pending"]["headComputation"] == head
    assert read(owner)["record"]["election"]["tailComputation"] == tail

    command = %{
      "election" => election["id"],
      "receiver" => election["receiver"],
      "pin" => election["pinReference"]
    }

    assert {:error, reason} = action(owner, elected, "confirm", command)
    assert reason =~ "loaded Cushion"

    for forged <- [
          Map.put(command, "receiver", native["pocket"]),
          Map.put(command, "pin", "stale")
        ] do
      assert {:error, reason} = action(owner, elected, "confirm", forged)
      assert reason =~ "stale PINNING"
    end

    assert {:error, reason} =
             operate(owner, "ordinary_release", %{"turn" => "0", "digest" => request["digest"]})

    assert reason =~ "premature"

    assert {:error, :unauthorized} =
             Grounding.rooming_operation(owner, :tf, "personal", nil, command)

    assert {:error, _} = action(seat(), elected, "confirm", command)
    assert read(owner) == elected
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(owner)
    assert TheatreStanding.current_turn(cards) == nil

    draft(owner, ["garden"], "garden-notes", "Second authorized String")
    same_text_other_file = read(owner)
    assert {:error, reason} = action(owner, same_text_other_file, "confirm", command)
    assert reason =~ "changed authored revision"
    assert read(owner)["record"]["two"]["authored"]["descriptor"] == two
  end

  defp seat do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [source | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, source["key"], [0, 0], ResponsiveApproach.initial())

    assert {:ok, _} = operate(owner, "inaugural_seat", %{})
    assert {:ok, _} = operate(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = operate(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => prospect})
    owner
  end

  defp draft(owner, path, id, text) do
    assert {:ok, _, exact} = Grounding.ordinary_resources(owner, "personal", path, id, 0)

    assert {:ok, _} =
             operate(owner, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => exact}
             })

    exact
  end

  defp read(owner) do
    assert {:ok, reading} = Grounding.rooming_fashion(owner, "personal", "read", nil)
    reading
  end

  defp action(owner, current, action, params) do
    guard = %{
      "action" => action,
      "frame" => current["frame"]["identity"],
      "expected" => current["revision"]
    }

    Grounding.rooming_operation(owner, :ft, "personal", nil, Map.merge(guard, params))
  end

  defp operate(owner, operation, data),
    do: Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
end
