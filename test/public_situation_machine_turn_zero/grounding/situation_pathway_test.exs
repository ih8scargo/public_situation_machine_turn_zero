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

  test "FOUR-A conditions retain their draft scope, independent of acquired Harbor staging" do
    condition = %{"resource" => "garden-meter", "threshold" => 6}

    source = %{
      "digest" => "authored-term",
      "authored" => %{"descriptor" => %{"id" => "garden-log", "revision" => "file-revision"}}
    }

    assert {:ok, %{"revision" => _}} = Grounding.FourAReturn.condition(condition, source)

    assert :error =
             Grounding.FourAReturn.condition(condition, Map.put(source, "course", %{"turn" => 1}))
  end

  test "a native Gallery roundabout and Return change the presentation around the same survey" do
    origin = [3, 0, -3]
    opening = ResponsiveApproach.initial()
    before = ResponsiveApproach.fixed_gallery_plan(opening, origin)
    turned = ResponsiveApproach.command(opening, "roundabout", %{"delta" => 24})
    after_turn = ResponsiveApproach.fixed_gallery_plan(turned, origin)
    returned = ResponsiveApproach.command(turned, "return", %{})
    assert before == ResponsiveApproach.fixed_gallery_plan(returned, origin)
    assert length(after_turn.doors) == 8

    assert Enum.any?(Enum.zip(before.doors, after_turn.doors), fn {a, b} ->
             a.presented != b.presented
           end)

    assert Enum.map(before.doors, &Map.take(&1, [:id, :threshold, :surveyed_bearing])) ==
             Enum.map(after_turn.doors, &Map.take(&1, [:id, :threshold, :surveyed_bearing]))

    assert Enum.all?(after_turn.doors, &(&1.inverse_residual < 1.0e-9))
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

  test "one received recipe affords separate private household elections" do
    teacher = profile("breakfast-author")
    a = profile("breakfast-a")
    b = profile("breakfast-b")
    other = profile("breakfast-other")
    recipe = "breakfast tomatoes 300 g\nbreakfast spinach 100 g"
    save_source(teacher.token, recipe)

    for owner <- [a, b, other] do
      save_source(owner.token, "Own household Line")
    end

    revoked = offer(teacher.token, other.name)
    assert {:ok, %{revoked: true}} = operate(teacher.token, "revoke", revoked)
    assert {:error, :unauthorized_pathway} = operate(other.token, "receive", revoked)
    invitation_a = offer(teacher.token, a.name)
    invitation_b = offer(teacher.token, b.name)
    assert {:error, :unauthorized_pathway} = operate(other.token, "receive", invitation_a)

    assert {:ok, %{received: source_a}} = operate(a.token, "receive", invitation_a)
    assert {:ok, %{received: source_b}} = operate(b.token, "receive", invitation_b)
    assert source_a["text"] == source_b["text"] and source_a["text"] == recipe
    assert source_a["toward"] != source_b["toward"]

    teacher_before = standing(teacher)
    other_before = standing(other)
    a_before = cards(a.token)
    b_before = cards(b.token)
    assert {:error, :authored_line_held} = grocery(other.token, "A", source_a["id"])
    assert {:ok, %{status: :authored_line_held, cartridges: []}} = grocery(other.token, "A", nil)
    assert {:ok, %{status: :authored_line_held, cartridges: [_]}} = grocery(a.token, "A", nil)

    assert {:ok, first_a} = grocery(a.token, "A", source_a["id"])
    assert {:ok, first_b} = grocery(b.token, "B", source_b["id"])
    assert first_a.authored.reference == first_b.authored.reference
    assert first_a.authored.mode == :received_cartridge
    refute first_a.binding == first_b.binding

    assert {:error, :line_source_held} =
             grocery(b.token, "B", source_b["id"], "grocery-prepare", %{
               "binding" => first_a.binding,
               "expected" => first_a.revision,
               "recipe" => "breakfast"
             })

    selected_a = prepare_breakfast(a.token, "A", source_a["id"], first_a)
    selected_b = prepare_breakfast(b.token, "B", source_b["id"], first_b)
    a200 = elect_tomatoes(a.token, "B", source_a["id"], selected_a, 200)
    b400 = elect_tomatoes(b.token, "A", source_b["id"], selected_b, 400)

    assert tomatoes(a200).unmet == 100_000
    assert tomatoes(b400).unmet == 0
    assert hd(tomatoes(a200).preparations).source == hd(tomatoes(b400).preparations).source

    assert {:ok, renewed} =
             CoStewardingProfile.authenticate(a.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    assert {:ok, exact_a} = grocery(renewed, "B", source_a["id"])
    assert exact_a.rows == a200.rows and exact_a.history == a200.history
    assert {:ok, %{rows: [_, _]}} = grocery(b.token, "A", source_b["id"])
    assert cards(renewed) == a_before and cards(b.token) == b_before
    assert standing(teacher) == teacher_before and standing(other) == other_before
  end

  defp grocery(token, chart, id, action \\ "grocery-own-read", fields \\ %{}) do
    source = %{
      "chart" => chart,
      "election" => action,
      "cartridge" => id,
      "level" => 0,
      "room" => "ROOMING/01",
      "kind" => "door",
      "visibility" => "own"
    }

    Grounding.rooming_line_placement(token, "personal", guard(token), Map.merge(source, fields))
  end

  defp prepare_breakfast(token, chart, id, read) do
    assert {:ok, elected} =
             grocery(token, chart, id, "grocery-prepare", %{
               "binding" => read.binding,
               "expected" => read.revision,
               "recipe" => "breakfast"
             })

    elected
  end

  defp elect_tomatoes(token, chart, id, read, available) do
    request = %{
      "binding" => read.binding,
      "expected" => read.revision,
      "ingredient" => "tomatoes",
      "amount" => available,
      "unit" => "g"
    }

    assert {:ok, %{preview: preview}} = grocery(token, chart, id, "grocery-preview", request)

    assert {:ok, elected} =
             grocery(
               token,
               chart,
               id,
               "grocery-elect",
               Map.put(request, "preview", preview.reference)
             )

    elected
  end

  defp tomatoes(read), do: Enum.find(read.rows, &(&1.ingredient == "tomatoes"))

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

  test "FOUR A readback binds one authored condition, visitor election, PINNING and exact result" do
    teacher = profile("four-a-origin")
    pupil = profile("four-a-visitor")
    other = profile("four-a-unrelated")
    save_source(teacher.token, "Record the Garden Meter when it reaches six.")
    visitor_cards = cards(pupil.token)

    pin = prepare_four_a_operator(pupil.token)

    request = %{
      "pupil" => pupil.name,
      "purpose" => "situation-pathway",
      "condition" => %{"resource" => "garden-meter", "threshold" => 6}
    }

    assert {:ok, %{prepared: prepared}} = packet(teacher.token, "preview", request)
    condition = prepared.condition
    assert condition["threshold"] == 6

    assert {:ok, %{invitation: token}} =
             packet(teacher.token, "offer", Map.put(request, "prepared", prepared))

    assert {:ok, %{hailing: %{condition: ^condition}}} = operate(pupil.token, "regard", token)
    assert {:ok, %{received: received}} = operate(pupil.token, "receive", token)
    assert received["condition"] == condition
    occurrence = received["id"]

    assert {:ok,
            %{
              four_a_controls: %{
                exercises: [%{id: ^occurrence, condition: ^condition}],
                results: [],
                grants: []
              }
            }} =
             packet(pupil.token, "read", %{"four_a_controls" => true})

    assert {:ok, %{four_a_controls: %{exercises: [], results: [], grants: []}}} =
             packet(other.token, "read", %{"four_a_controls" => true})

    election = %{"occurrence" => occurrence, "steps" => 4}
    assert {:error, :unauthorized_pathway} = packet(other.token, "four-a-elect", election)

    assert {:error, :unauthorized_pathway} =
             packet(
               pupil.token,
               "four-a-elect",
               Map.put(election, "condition", %{condition | "threshold" => 0})
             )

    assert {:ok, %{occurrence: ^occurrence}} = packet(pupil.token, "four-a-elect", election)
    assert {:error, :unauthorized_pathway} = packet(pupil.token, "four-a-elect", election)
    assert {:ok, %{receipts: []}} = packet(teacher.token, "read", %{})

    now = DateTime.utc_now()

    for turn <- 1..4,
        do: assert(:ok = Grounding.run_due(DateTime.add(now, 4 + 2 * turn, :second)))

    assert {:ok, result_state} = Grounding.read(pupil.token)
    assert Enum.map(result_state["harbor"], & &1["value"]) == [7, 9]
    last = List.last(result_state["harbor"])

    assert {:ok, %{four_a_controls: %{exercises: [], results: choices, grants: []}}} =
             packet(pupil.token, "read", %{"four_a_controls" => true})

    assert Enum.map(choices, & &1.result["value"]) == [7, 9]
    assert Enum.all?(choices, &(Map.keys(&1) |> Enum.sort() == [:id, :occurrence, :result]))
    assert last["fourA"]["occurrence"] == occurrence
    assert last["fourA"]["pinning"] == Map.take(pin, ~w(id revision pittoning))
    assert last["actualAcquisitionDelta"] == 0

    furnish = %{"pupil" => teacher.name, "occurrence" => occurrence, "result" => last["id"]}

    assert {:error, :unauthorized_pathway} =
             packet(pupil.token, "four-a-furnish", %{furnish | "pupil" => other.name})

    assert {:ok, %{result: result_id}} = packet(pupil.token, "four-a-furnish", furnish)

    assert {:ok,
            %{
              four_a_controls: %{
                results: [],
                grants: [%{id: ^result_id, occurrence: ^occurrence}]
              }
            }} =
             packet(pupil.token, "read", %{"four_a_controls" => true})

    assert {:error, :unauthorized_pathway} = packet(pupil.token, "four-a-furnish", furnish)

    assert {:error, :unauthorized_pathway} =
             packet(other.token, "four-a-read", %{"id" => result_id})

    assert {:ok, %{four_a: returned}} = packet(teacher.token, "four-a-read", %{"id" => result_id})
    assert {:ok, %{four_a_results: [^returned]}} = packet(teacher.token, "read", %{})
    older = guard(teacher.token)
    command(teacher.token, "ground", %{"scope" => "personal"})

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(teacher.token, "personal", older, "four-a-read", %{
               "id" => result_id
             })

    assert {:ok, %{four_a: ^returned}} =
             packet(teacher.token, "four-a-read", %{"id" => result_id})

    assert returned["occurrence"] == occurrence
    assert returned["conditionRevision"] == condition["revision"]
    assert returned["result"]["value"] == 9
    assert returned["result"]["turn"] == 4
    refute Map.has_key?(returned, "pinning")
    refute Map.has_key?(returned, "input")
    assert {:ok, final_pupil} = Grounding.read(pupil.token)
    assert final_pupil["cardMotor"] == visitor_cards
    assert final_pupil["harbor"] == result_state["harbor"]
    assert final_pupil["particularReference"] == pin

    reverse_request = %{
      "pupil" => teacher.name,
      "purpose" => "situation-pathway",
      "condition" => %{"resource" => "garden-meter", "threshold" => 7}
    }

    prepare_four_a_operator(teacher.token)
    save_source(pupil.token, "Return the Garden Meter at threshold seven.")
    reverse_offer = four_a_offer(pupil.token, reverse_request)

    assert {:ok, %{revoked: true}} = operate(pupil.token, "revoke", reverse_offer)
    assert {:error, :unauthorized_pathway} = operate(teacher.token, "receive", reverse_offer)

    reverse_offer = four_a_offer(pupil.token, reverse_request)
    assert {:ok, %{received: reverse}} = operate(teacher.token, "receive", reverse_offer)
    refute reverse["id"] == occurrence
    refute reverse["condition"]["revision"] == condition["revision"]

    assert {:ok, _} =
             packet(teacher.token, "four-a-elect", %{"occurrence" => reverse["id"], "steps" => 3})

    for turn <- 1..3,
        do: assert(:ok = Grounding.run_due(DateTime.add(now, 20 + 2 * turn, :second)))

    assert {:ok, origin_local} = Grounding.read(teacher.token)
    assert [%{"id" => same_address, "value" => 7}] = origin_local["harbor"]
    assert same_address == hd(final_pupil["harbor"])["id"]

    assert {:ok, %{result: return_id}} =
             packet(teacher.token, "four-a-furnish", %{
               "pupil" => pupil.name,
               "occurrence" => reverse["id"],
               "result" => same_address
             })

    assert {:ok, %{four_a: %{"result" => %{"value" => 7}, "occurrence" => reverse_occurrence}}} =
             packet(pupil.token, "four-a-read", %{"id" => return_id})

    assert reverse_occurrence == reverse["id"]
    refute return_id == result_id

    assert {:ok, %{four_a: ^returned}} =
             packet(teacher.token, "four-a-read", %{"id" => result_id})

    mismatched = put_in(request, ["condition", "resource"], "garden-bed-a")

    assert {:ok, %{received: rejected}} =
             operate(pupil.token, "receive", four_a_offer(teacher.token, mismatched))

    assert {:error, :unauthorized_pathway} =
             packet(pupil.token, "four-a-elect", %{"occurrence" => rejected["id"], "steps" => 1})

    assert {:ok, %{received: pending}} =
             operate(pupil.token, "receive", four_a_offer(teacher.token, request))

    assert {:ok, _} =
             packet(pupil.token, "four-a-elect", %{"occurrence" => pending["id"], "steps" => 1})

    command(pupil.token, "navigate", %{"folder" => "garden"})
    command(pupil.token, "navigate", %{"folder" => "plans"})

    command(pupil.token, "appoint_pittoning", %{
      "file" => "garden-log",
      "bearing" => "OVER ACROSS"
    })

    assert :ok = Grounding.run_due(DateTime.add(now, 60, :second))
    assert {:ok, after_pin_change} = Grounding.read(pupil.token)

    assert [%{"decision" => "pinning-reappointed", "receipt" => nil}] =
             after_pin_change["holding"]["trace"]

    assert after_pin_change["harbor"] == final_pupil["harbor"]

    assert {:ok, %{four_a: ^returned}} =
             packet(teacher.token, "four-a-read", %{"id" => result_id})

    withdraw = %{"pupil" => teacher.name, "occurrence" => occurrence, "id" => result_id}
    assert {:error, :unauthorized_pathway} = packet(other.token, "four-a-withdraw", withdraw)
    assert {:error, :unauthorized_pathway} = packet(pupil.token, "four-a-withdraw", withdraw)
    command(pupil.token, "navigate", %{"folder" => "garden"})
    command(pupil.token, "navigate", %{"folder" => "personal"})

    assert {:error, :unauthorized_pathway} =
             packet(pupil.token, "four-a-withdraw", %{withdraw | "pupil" => other.name})

    assert {:ok, %{withdrawn: ^result_id}} = packet(pupil.token, "four-a-withdraw", withdraw)
    assert {:ok, %{withdrawn: ^result_id}} = packet(pupil.token, "four-a-withdraw", withdraw)

    assert {:error, :unauthorized_pathway} =
             packet(teacher.token, "four-a-read", %{"id" => result_id})

    assert {:ok, author_room} = packet(teacher.token, "read", %{})
    refute Map.has_key?(author_room, :four_a_results)

    assert {:ok, %{four_a: %{"id" => ^return_id}}} =
             packet(pupil.token, "four-a-read", %{"id" => return_id})

    assert {:ok, %{"harbor" => private_results}} = Grounding.read(pupil.token)
    assert private_results == final_pupil["harbor"]
  end

  test "an independently elected threshold cannot furnish a result as the bound exercise" do
    teacher = profile("separate-condition-origin")
    pupil = profile("separate-condition-visitor")
    save_source(teacher.token, "Record the Garden Meter only when it reaches six.")
    prepare_four_a_operator(pupil.token)

    invitation =
      four_a_offer(teacher.token, %{
        "pupil" => pupil.name,
        "purpose" => "situation-pathway",
        "condition" => %{"resource" => "garden-meter", "threshold" => 6}
      })

    assert {:ok, %{received: receipt}} = operate(pupil.token, "receive", invitation)
    command(pupil.token, "hold", %{"threshold" => 0, "steps" => 1})
    assert :ok = Grounding.run_due(DateTime.add(DateTime.utc_now(), 6, :second))
    assert {:ok, %{"harbor" => [%{"value" => 3} = local]}} = Grounding.read(pupil.token)

    assert {:error, :unauthorized_pathway} =
             packet(pupil.token, "four-a-furnish", %{
               "pupil" => teacher.name,
               "occurrence" => receipt["id"],
               "result" => local["id"]
             })

    assert {:ok, %{receipts: [^receipt]}} = packet(pupil.token, "read", %{})
    assert {:ok, %{receipts: []} = origin} = packet(teacher.token, "read", %{})
    refute Map.has_key?(origin, :four_a_results)
  end

  defp four_a_offer(token, request) do
    assert {:ok, %{prepared: preview}} = packet(token, "preview", request)

    assert {:ok, %{invitation: invitation}} =
             packet(token, "offer", Map.put(request, "prepared", preview))

    invitation
  end

  defp prepare_four_a_operator(token) do
    command(token, "ground", %{"scope" => "personal"})
    command(token, "navigate", %{"folder" => "garden"})

    pit =
      command(token, "appoint_pittoning", %{
        "file" => "garden-notes",
        "bearing" => "XT TOWARD YT"
      })["pittoning"]

    pin =
      command(token, "appoint_reference", %{
        "pittoning" => pit["id"],
        "u" => "0.18",
        "v" => "-0.10",
        "operativeFoot" => "right",
        "lanterning" => "Little ROUNDING Footing /24"
      })["particularReference"]

    command(token, "navigate", %{"folder" => "plans"})

    command(token, "appoint_fountain", %{
      "resource" => "garden-meter",
      "bearing" => "XT TOWARD YT"
    })

    command(token, "outgoing", %{"open" => true})
    command(token, "navigate", %{"folder" => "garden"})
    command(token, "navigate", %{"folder" => "personal"})

    pin
  end

  defp packet(token, action, fields),
    do: Grounding.situation_pathway(token, "personal", guard(token), action, fields)

  defp command(token, action, fields) do
    assert {:ok, before} = Grounding.read(token)

    assert {:ok, after_command} =
             Grounding.command(
               token,
               :ft,
               Map.merge(fields, %{"expected" => before["revision"], "action" => action})
             )

    after_command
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
