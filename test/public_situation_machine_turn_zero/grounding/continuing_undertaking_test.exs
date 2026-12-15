defmodule PublicSituationMachineTurnZero.Grounding.ContinuingUndertakingTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Ecto.Query

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  setup do
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if database,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", database),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  test "recovers a signed TURN zero undertaking after relinquishment and refuses foreign or stale sources" do
    human = profile("author")
    wrong = profile("other")
    assert {:error, _} = read_course(human.token)
    save_source(human.token, "An exact authored undertaking")

    assert {:ok, exact} = read_course(human.token)
    assert exact.turn == 0
    assert exact.holding == "personal"
    assert exact.stopping == "Reached the current Groundward Holding."
    assert [draft, file, folder, holding] = exact.steps
    assert draft.text == "An exact authored undertaking"
    assert file.id == "garden-notes"
    assert file.revision =~ "sha256:"
    assert folder.id == "garden"
    assert holding.id == "personal"
    assert {:error, _} = read_course(wrong.token)
    assert {:error, _} = Grounding.continuing_undertaking(human.token, "work", guard(human.token))

    assert {:error, _} =
             Grounding.continuing_undertaking(human.token, "personal", ["personal", -1, -1])

    CoStewardingProfile.relinquish(human.token)
    assert {:error, _} = read_course(human.token)
    assert {:ok, renewed} = renew(human)
    assert {:ok, recovered} = read_course(renewed)
    assert Map.drop(recovered, [:standing]) == Map.drop(exact, [:standing])
    save_source(renewed, "A replacement String")
    assert {:ok, replacement} = read_course(renewed)
    assert hd(replacement.steps).id != draft.id
  end

  test "delegated draft grant outlives custodian session, and a replacement retires its old receipt" do
    human = profile("custodian")
    author = profile("agent")
    {:ok, room} = Grounding.rooming_fashion(human.token, "personal", "read", nil)
    frame = room["frame"]["identity"]

    assert {:ok, grant} =
             Grounding.appoint_rooming_agent(human.token, "personal", frame, author.name)

    owner = grant["custodian"]

    draft = fn token, grant, revision, text ->
      Grounding.rooming_agent_draft(token, owner, "personal", frame, %{
        "grant" => grant["receipt"],
        "expected" => revision,
        "text" => text
      })
    end

    CoStewardingProfile.relinquish(human.token)
    assert {:ok, %{"revision" => 1}} = draft.(author.token, grant, 0, "First private draft")
    %CoStewardingProfile{owner_id: author_id} = CoStewardingProfile.active(author.token)

    Repo.update_all(from(p in CoStewardingProfile, where: p.owner_id == ^author_id),
      set: [expires_at: DateTime.add(DateTime.utc_now(), -1, :second)]
    )

    assert {:error, :unauthorized} = draft.(author.token, grant, 1, "Expired session")
    assert {:ok, renewed_author} = renew(author)
    assert {:ok, %{"revision" => 2}} = draft.(renewed_author, grant, 1, "Renewed draft")
    assert {:ok, renewed_human} = renew(human)

    assert {:ok, replacement} =
             Grounding.appoint_rooming_agent(renewed_human, "personal", frame, author.name)

    assert {:error, :unauthorized} = draft.(renewed_author, grant, 2, "Old receipt")
    assert {:ok, %{"revision" => 3}} = draft.(renewed_author, replacement, 2, "Current receipt")
  end

  defp read_course(token) do
    case Grounding.read(token) do
      {:ok, _} -> Grounding.continuing_undertaking(token, "personal", guard(token))
      _ -> {:error, :unauthorized}
    end
  end

  defp renew(profile) do
    CoStewardingProfile.authenticate(profile.name, "synthetic-private-passphrase",
      preserve_standing: true
    )
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  defp card_event(token, action, data),
    do: Grounding.card_event(token, :ft, action, data, CardMotor.initial())

  defp profile(role) do
    owner = Ecto.UUID.generate()
    name = role <> "-" <> String.slice(owner, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    assert {:ok, prospect} =
             InauguralComingAboard.prospect(
               door,
               pocket["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    assert {:ok, _} = card_event(owner, "inaugural_seat", %{})
    assert {:ok, _} = card_event(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = card_event(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = card_event(owner, "inaugural_confirm", %{"lock" => prospect})

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    %{name: name, token: token}
  end

  defp save_source(token, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             card_event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    for locality <- ["one", "two"] do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               Grounding.rooming_operation(token, :ft, "personal", nil, %{
                 "action" => "save",
                 "frame" => current["frame"]["identity"],
                 "expected" => current["revision"],
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end
  end
end
