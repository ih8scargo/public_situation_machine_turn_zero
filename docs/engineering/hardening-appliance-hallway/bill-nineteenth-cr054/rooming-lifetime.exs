defmodule CR054.RoomingLifetimeTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  @password "synthetic CR-054 test only"

  setup do
    app = :public_situation_machine_turn_zero
    old_routes = Application.fetch_env(app, :dev_routes)
    old_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case old_routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if old_db do
        System.put_env("PSM_COMPOSITION_FIXTURE_DB", old_db)
      else
        System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
      end
    end)
  end

  test "custodian session and delegate session have independent draft authority lifetimes" do
    {owner, owner_name, owner_session} = profile()
    {agent, agent_name, agent_session} = profile()
    {_, _, stranger_session} = profile()

    assert {:ok, _, file} =
             Grounding.ordinary_resources(
               owner_session,
               "personal",
               ["garden"],
               "garden-notes",
               0
             )

    assert {:ok, _} =
             operate(owner_session, "ordinary_text", %{
               "turn" => "0",
               "text" => "Custodian's exact filed String",
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    assert {:ok, reading} = Grounding.rooming_fashion(owner_session, "personal", "read", nil)
    frame = reading["frame"]["identity"]

    assert {:ok, grant} =
             Grounding.appoint_rooming_agent(owner_session, "personal", frame, agent_name)

    assert grant["draftOnly"]
    receipt = grant["receipt"]

    draft = fn session, room, revision, text ->
      Grounding.rooming_agent_draft(session, owner, "personal", room, %{
        "grant" => receipt,
        "expected" => revision,
        "text" => text
      })
    end

    assert {:error, :unauthorized} = draft.(stranger_session, frame, 0, "Out of scope")

    assert {:error, :unappointed_rooming} =
             draft.(agent_session, "other-rooming", 0, "Out of frame")

    assert {:ok, _} = CoStewardingProfile.relinquish(owner_session)
    assert {:ok, first} = draft.(agent_session, frame, 0, "After custodian sign-out")
    assert {:ok, ^first} = draft.(agent_session, frame, 0, "After custodian sign-out")

    assert {:error, :stale_agent_draft} =
             draft.(agent_session, frame, 0, "Changed stale revision")

    {:ok, owner_returned} =
      CoStewardingProfile.authenticate(owner_name, @password, preserve_standing: true)

    {:ok, owner_current} =
      CoStewardingProfile.authenticate(owner_name, @password, preserve_standing: true)

    refute CoStewardingProfile.active(owner_returned)
    assert {:ok, _} = draft.(agent_session, frame, 1, "After custodian supersession")

    expire(owner)
    refute CoStewardingProfile.active(owner_current)
    assert {:ok, _} = draft.(agent_session, frame, 2, "After custodian expiry")

    expire(agent)
    refute CoStewardingProfile.active(agent_session)
    assert {:error, :unauthorized} = draft.(agent_session, frame, 3, "Expired delegate")

    {:ok, agent_current} =
      CoStewardingProfile.authenticate(agent_name, @password, preserve_standing: true)

    assert {:ok, saved} = draft.(agent_current, frame, 3, "Renewed delegate")
    assert saved["revision"] == 4

    {:ok, owner_final} =
      CoStewardingProfile.authenticate(owner_name, @password, preserve_standing: true)

    assert {:ok, replacement} =
             Grounding.appoint_rooming_agent(owner_final, "personal", frame, agent_name)

    refute replacement["receipt"] == receipt
    assert {:error, :unauthorized} = draft.(agent_current, frame, 4, "Replaced receipt")
    assert {:ok, standing} = Grounding.read(owner_final)
    assert standing["cardMotor"]["furnishing_surface"]["text"] == "Custodian's exact filed String"
    assert TheatreStanding.current_turn(standing["cardMotor"]) == nil

    assert {:ok, final} = Grounding.rooming_fashion(owner_final, "personal", "read", nil)
    assert [shown] = final["record"]["agentDrafts"]
    assert shown["author"] == agent
    assert shown["revision"] == 4
    refute Map.has_key?(shown, "grant")
  end

  defp expire(owner) do
    CoStewardingProfile
    |> Repo.get_by!(owner_id: owner)
    |> Ecto.Changeset.change(expires_at: DateTime.add(DateTime.utc_now(), -1, :second))
    |> Repo.update!()
  end

  defp profile do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [source | _] = InauguralComingAboard.pockets(door)

    assert {:ok, prospect} =
             InauguralComingAboard.prospect(
               door,
               source["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    assert {:ok, _} = operate(owner, "inaugural_seat", %{})
    assert {:ok, _} = operate(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = operate(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => prospect})

    name = "cr054-" <> binary_part(owner, 0, 18)

    assert {:ok, session} =
             CoStewardingProfile.claim(owner, name, @password, preserve_standing: true)

    {owner, name, session}
  end

  defp operate(owner, operation, data),
    do: Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
end
