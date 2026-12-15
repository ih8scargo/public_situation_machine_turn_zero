defmodule PublicSituationMachineTurnZero.Grounding.SituationPathwayTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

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

  test "only the elected ROOMING receives the exact authored Pathway, with withdrawal and replay refusal" do
    teacher = profile("teacher")
    pupil = profile("pupil")
    other = profile("other")
    save_source(teacher.token, "An authored Traversaling Pathway")
    before = cards(pupil.token)

    revoked = offer(teacher.token, pupil.name)
    assert {:ok, %{revoked: true}} = operate(teacher.token, "revoke", revoked)
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "receive", revoked)

    stale = offer(teacher.token, pupil.name)
    save_source(teacher.token, "A re-authored Traversaling Pathway")
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "receive", stale)

    invitation = offer(teacher.token, pupil.name)
    assert {:error, :unauthorized_pathway} = operate(other.token, "receive", invitation)
    pupil_scope = guard(pupil.token)

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(pupil.token, "work", pupil_scope, "receive", %{
               "invitation" => invitation
             })

    assert {:ok, %{received: receipt}} = operate(pupil.token, "receive", invitation)
    assert receipt["text"] == "A re-authored Traversaling Pathway"
    assert receipt["file"]["id"] == "garden-notes"
    assert receipt["from"] != receipt["toward"]
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "receive", invitation)

    assert {:ok, %{receipts: [^receipt]}} =
             Grounding.situation_pathway(pupil.token, "personal", guard(pupil.token), "read", %{})

    assert {:ok, %{receipts: []}} =
             Grounding.situation_pathway(other.token, "personal", guard(other.token), "read", %{})

    assert cards(pupil.token) == before
  end

  test "Conditioning and Hailing are scoped reads and leave the native invitation for an optional response" do
    teacher = profile("conditioning-teacher")
    pupil = profile("conditioning-pupil")
    other = profile("conditioning-other")
    save_source(teacher.token, "A particular authored Pathway for one pupil")
    origin = standing(teacher)
    receiver = standing(pupil)
    request = %{"pupil" => pupil.name, "purpose" => "situation-pathway"}
    entered = guard(teacher.token)

    assert {:ok, %{conditioning: prepared}} =
             Grounding.situation_pathway(teacher.token, "personal", entered, "preview", request)

    assert prepared.state == "Prepared locally"
    assert prepared.audience == pupil.name
    assert prepared.derivative["text"] == "A particular authored Pathway for one pupil"
    assert prepared.source["id"] == "garden-notes"
    assert prepared.term == prepared.derivative["digest"]
    assert prepared.originating.rooming == prepared.derivative["from"]
    assert prepared.receiving.rooming == prepared.derivative["toward"]
    assert is_binary(prepared.originating.pocketing)
    assert standing(teacher) == origin
    assert standing(pupil) == receiver

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(teacher.token, "personal", entered, "preview", %{
               request
               | "purpose" => "public-curvature"
             })

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(teacher.token, "work", entered, "preview", request)

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               teacher.token,
               "personal",
               ["personal", -1, -1],
               "preview",
               request
             )

    revoked = offer(teacher.token, pupil.name)
    assert {:ok, %{revoked: true}} = operate(teacher.token, "revoke", revoked)
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "regard", revoked)

    invitation = offer(teacher.token, pupil.name)
    issued = standing(teacher)
    assert {:error, :unauthorized_pathway} = operate(other.token, "regard", invitation)

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(pupil.token, "work", guard(pupil.token), "regard", %{
               "invitation" => invitation
             })

    for _ <- 1..2 do
      assert {:ok, %{hailing: hailing}} = operate(pupil.token, "regard", invitation)
      assert hailing.state == "Available private Hailing"
      assert hailing.term == prepared.term
      assert hailing.originating == %{rooming: prepared.originating.rooming}
      assert hailing.source == prepared.derivative["file"]
      assert hailing.receiving == prepared.receiving
      refute Map.has_key?(hailing, :derivative)
    end

    assert standing(teacher) == issued
    assert standing(pupil) == receiver

    assert {:ok, %{receipts: []}} =
             Grounding.situation_pathway(pupil.token, "personal", guard(pupil.token), "read", %{})

    assert {:ok, %{received: receipt}} = operate(pupil.token, "receive", invitation)
    assert receipt == prepared.derivative
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "regard", invitation)
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "receive", invitation)

    stale = offer(teacher.token, pupil.name)
    save_source(teacher.token, "A different signed TERM")
    assert {:error, :unauthorized_pathway} = operate(pupil.token, "regard", stale)
  end

  defp standing(profile) do
    Repo.get!(Grounding.Standing, profile.owner)
  end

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

    %{name: name, token: token, owner: owner}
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

  defp cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  test "an offer requires the same prepared String and receiving ROOMING" do
    teacher = profile("confirm-teacher")
    pupil = profile("confirm-pupil")
    other = profile("confirm-other")
    save_source(teacher.token, "First prepared String")
    first = preview(teacher.token, pupil.name)

    assert {:error, :fresh_pathway_preview} =
             Grounding.situation_pathway(
               teacher.token,
               "personal",
               guard(teacher.token),
               "offer",
               %{
                 "pupil" => pupil.name,
                 "purpose" => "public-curvature",
                 "prepared" => first
               }
             )

    assert {:error, :fresh_pathway_preview} = confirm(teacher.token, other.name, first)
    save_source(teacher.token, "Second prepared String")
    assert {:error, :fresh_pathway_preview} = confirm(teacher.token, pupil.name, first)

    second = preview(teacher.token, pupil.name)
    save_source(pupil.token, "Receiver changed its saved String")
    assert {:error, :fresh_pathway_preview} = confirm(teacher.token, pupil.name, second)

    current = preview(teacher.token, pupil.name)
    assert {:ok, %{invitation: invitation}} = confirm(teacher.token, pupil.name, current)
    assert {:error, :fresh_pathway_preview} = confirm(teacher.token, pupil.name, current)
    assert {:ok, %{hailing: %{term: term}}} = operate(pupil.token, "regard", invitation)

    assert {:ok, %{received: %{"text" => "Second prepared String", "digest" => ^term}}} =
             operate(pupil.token, "receive", invitation)
  end

  defp preview(token, pupil) do
    assert {:ok, %{prepared: prepared}} =
             Grounding.situation_pathway(token, "personal", guard(token), "preview", %{
               "pupil" => pupil,
               "purpose" => "situation-pathway"
             })

    prepared
  end

  defp confirm(token, pupil, prepared) do
    Grounding.situation_pathway(token, "personal", guard(token), "offer", %{
      "pupil" => pupil,
      "purpose" => "situation-pathway",
      "prepared" => prepared
    })
  end

  defp offer(token, pupil) do
    assert {:ok, %{invitation: invitation}} = confirm(token, pupil, preview(token, pupil))
    invitation
  end

  defp operate(token, action, invitation),
    do:
      Grounding.situation_pathway(token, "personal", guard(token), action, %{
        "invitation" => invitation
      })

  defp card_event(token, action, data),
    do: Grounding.card_event(token, :ft, action, data, CardMotor.initial())
end
