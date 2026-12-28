# Isolated accounts using the existing synthetic real acquisition prerequisite.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  InauguralComingAboard,
  TheatreStanding
}

"psm_thirtieth_restep_cr222" = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_DEV_DATABASE")
true = AtRestRestep.synthetic?()
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

expected = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

exchange = fn profile, action, fields ->
  Grounding.harbor_exchange(
    profile.token,
    holding,
    expected.(profile),
    action,
    Map.put(fields, "purpose", "harbor-regard")
  )
end

prepare = fn profile, text ->
  native = cards.(profile)
  candidate = InauguralComingAboard.successor_candidate(native)

  {:ok, lock} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => lock,
      "face" => "A",
      "expected_sequence" => native["sequence"],
      "expected_holding" => holding
    })

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })
end

operate = fn profile, operation, params ->
  {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  fields = %{
    "action" => operation,
    "frame" => read["frame"]["identity"],
    "expected" => read["revision"]
  }

  Grounding.rooming_operation(profile.token, :ft, holding, nil, Map.merge(fields, params))
end

save = fn profile ->
  for locality <- ~w(one two) do
    {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

    {:ok, _} =
      operate.(profile, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
  end
end

paired =
  for {source_side, recipient_chart} <- [{"A", "B"}, {"B", "A"}] do
    [first, second, foreign] = Enum.map(1..3, fn _ -> Fixture.profile() end)
    {teacher, pupil} = if source_side == "A", do: {first, second}, else: {second, first}
    {:ok, _} = prepare.(teacher, "A repeated A · same File")
    {:ok, _} = prepare.(pupil, "B distinct File B")
    {:ok, _} = AtRestRestep.regard(teacher.token, cards.(teacher), holding, 9)
    save.(teacher)

    {:ok, read} = Grounding.rooming_fashion(teacher.token, holding, "read", nil)

    {:ok, staged} =
      operate.(teacher, "pending", %{"locality" => "two", "draft" => read["record"]["two"]["id"]})

    pending = staged["record"]["pending"]

    {:ok, _} =
      operate.(teacher, "elect", %{
        "pending" => pending["id"],
        "receiver" => pending["preparedReceiver"]
      })

    {:ok, lock} = AtRestRestep.lock(teacher.token, cards.(teacher), holding)

    {:ok, _} =
      AtRestRestep.sweep(teacher.token, cards.(teacher), holding, lock, %{
        "token" => lock.token,
        "face" => "A",
        "from" => [300, 0],
        "toward" => [300, 360]
      })

    %{"index" => 1} = TheatreStanding.current_turn(cards.(teacher))
    {:ok, _} = Fixture.appoint(teacher.token, cards.(teacher))

    request = %{"kind" => "acquired", "chart" => source_side}
    {:ok, %{harbor: own}} = exchange.(teacher, "own", request)

    selection =
      Map.merge(request, %{
        "binding" => own.source,
        "occasion" => nil,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    {:ok, %{guard: guard}} = exchange.(teacher, "inquire", selection)
    {:ok, %{harbor: chosen}} = exchange.(teacher, "fashion", Map.put(selection, "guard", guard))

    offer =
      Map.merge(request, %{
        "binding" => chosen.source,
        "occasion" => chosen.occasion,
        "includeSection" => true,
        "pupil" => pupil.name
      })

    {:ok, %{guard: grant}} = exchange.(teacher, "prepare", offer)
    {:ok, %{invitation: token}} = exchange.(teacher, "hail", Map.put(offer, "guard", grant))
    {:ok, %{harbor: own}} = exchange.(teacher, "own", request)
    [outgoing] = own.inquiry.particular.outgoing
    invitation = %{"invitation" => token}

    {:ok, %{review: nil}} = exchange.(pupil, "metadata", invitation)
    {:error, _} = exchange.(foreign, "metadata", invitation)
    {:error, _} = exchange.(teacher, "metadata", invitation)

    {:ok, %{shared_study: nil}} =
      exchange.(teacher, "outcome", %{"outgoing" => outgoing.reference})

    save.(pupil)
    {:ok, %{review: %{}, shared_study: nil}} = exchange.(pupil, "metadata", invitation)
    nil = TheatreStanding.current_turn(cards.(pupil))

    %{
      teacher: teacher.name,
      pupil: pupil.name,
      foreign: foreign.name,
      chart: recipient_chart,
      invitation: token,
      outgoing: outgoing.reference
    }
  end

File.write!(System.fetch_env!("PSM_CR222_FIXTURE_FILE"), Jason.encode!(paired))
