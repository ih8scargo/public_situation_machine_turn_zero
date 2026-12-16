alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  ConstitutionalAlignment,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector
alias PublicSituationMachineTurnZeroWeb.Endpoint

"psm_bill_cr114_test" = database = Repo.config()[:database]
nil = System.get_env("PSM_CR058_FIXTURE_FILE")
fixture = System.fetch_env!("PSM_CR114_FIXTURE_FILE")
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

holding = "personal"

guard = fn token ->
  {:ok, state} = Grounding.read(token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

renew = fn name ->
  {:ok, token} =
    CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
      preserve_standing: true
    )

  token
end

undertaking = &Grounding.continuing_undertaking(&1, holding, guard.(&1))
observation = &Grounding.harbor_observation(&1, holding, guard.(&1), &2, &3)

exchange = fn token, action, data ->
  Grounding.harbor_exchange(
    token,
    holding,
    guard.(token),
    action,
    Map.put_new(data, "purpose", "harbor-regard")
  )
end

request = %{"kind" => "saved", "chart" => "A"}

if System.get_env("PSM_CR114_PHASE") == "readback" do
  %{
    "issuer" => issuer,
    "history" => history,
    "reference" => reference,
    "draft" => draft,
    "source" => source,
    "occasion" => occasion
  } = Jason.decode!(File.read!(fixture))

  token = renew.(issuer)
  {:ok, %{turn: 0, steps: [%{id: ^draft} | _]}} = undertaking.(token)

  {:ok, %{harbor: %{source: ^source, occasion: ^occasion, inquiry: inquiry}}} =
    exchange.(token, "own", request)

  %{"returned" => 1} = inquiry.particular.recorded_outcomes
  {:error, _} = exchange.(token, "outcome", %{"occasion" => occasion})
  prior = renew.(history)

  {:ok, %{reading: %{"phase" => "Retained observation", "currentTurn" => 2, "observedTurn" => 1}}} =
    observation.(prior, reference, "B")

  IO.puts(
    "Fresh BEAM and authentication recovered the exact private String, current aggregate and earlier TURN 1 reference."
  )
else
  own = Fixture.profile()
  other = Fixture.profile()
  outsider = Fixture.profile()
  history = Fixture.profile()

  read_room = &Grounding.rooming_fashion(&1, holding, "read", nil)

  save = fn token, text, locality ->
    {:ok, _, descriptor} =
      Grounding.ordinary_resources(token, holding, ["garden"], "garden-notes", 0)

    {:ok, _} =
      Fixture.event(token, "ordinary_text", %{
        "draft_source" => %{"path" => ["garden"], "descriptor" => descriptor},
        "text" => text,
        "turn" => "0"
      })

    {:ok, read} = read_room.(token)

    {:ok, saved} =
      Grounding.rooming_operation(token, :ft, holding, nil, %{
        "action" => "save",
        "expected" => read["revision"],
        "frame" => read["frame"]["identity"],
        "locality" => locality,
        "digest" => read["stringRevision"]
      })

    saved
  end

  one_text = "Private plan. Keep this at ONE."
  chosen = "Check 🪑 brace"
  two_text = chosen <> ". Private remainder."
  %{"frame" => owner_frame} = save.(own.token, one_text, "one")

  %{"frame" => ^owner_frame, "record" => %{"one" => one, "two" => two}} =
    save.(own.token, two_text, "two")

  true = one["source"] != two["source"] and one["id"] != two["id"]
  false = one["digest"] == two["digest"]
  ^one_text = one["text"]
  ^two_text = two["text"]

  %{"room" => %{"id" => "ROOMING/01"}, "one" => p1, "two" => p2, "identity" => frame_id} =
    owner_frame

  {:ok, %{"frame" => alien_frame}} = read_room.(other.token)
  true = owner_frame["room"] == alien_frame["room"]
  true = p2["pointA"] == alien_frame["two"]["pointA"]
  true = frame_id != alien_frame["identity"]

  residual = fn p ->
    Vector.norm(Vector.sub(p["pointA"], CardRelationings.native_point(p["pointB"], "B")))
  end

  true = residual.(p1) < 1.0e-9 and residual.(p2) < 1.0e-9

  returned_offset =
    Vector.sub(
      CardRelationings.native_point(p2["pointB"], "B"),
      CardRelationings.native_point(p1["pointB"], "B")
    )

  true = Vector.norm(Vector.sub(owner_frame["offsetA"], returned_offset)) < 1.0e-9

  {:ok, %{turn: 0, steps: [saved, _, _, _]}} = undertaking.(own.token)
  {:error, _} = undertaking.(other.token)
  mark_count = String.length(chosen)
  true = String.slice(saved.text, 0, mark_count) == chosen

  {:ok, grant} = Grounding.appoint_rooming_agent(own.token, holding, frame_id, other.name)

  draft = fn token, frame, receipt, revision ->
    Grounding.rooming_agent_draft(token, own.owner, holding, frame, %{
      "grant" => receipt,
      "expected" => revision,
      "text" => "Proposed by the separate author"
    })
  end

  {:error, _} = draft.(outsider.token, frame_id, grant["receipt"], 0)
  {:error, _} = draft.(other.token, alien_frame["identity"], grant["receipt"], 0)
  {:ok, %{"revision" => 1}} = draft.(other.token, frame_id, grant["receipt"], 0)
  {:ok, replacement} = Grounding.appoint_rooming_agent(own.token, holding, frame_id, other.name)
  {:error, _} = draft.(other.token, frame_id, grant["receipt"], 1)
  {:ok, %{"revision" => 2}} = draft.(other.token, frame_id, replacement["receipt"], 1)

  {:ok, current} = read_room.(own.token)
  operation = &Grounding.rooming_operation(own.token, :ft, holding, nil, &1)

  pending = %{
    "action" => "pending",
    "frame" => frame_id,
    "locality" => "two",
    "expected" => current["revision"],
    "draft" => two["id"],
    "digest" => two["digest"]
  }

  {:error, _} = operation.(%{pending | "draft" => one["id"]})
  {:ok, %{"revision" => revision, "record" => %{"pending" => staged}}} = operation.(pending)

  elect = %{
    "action" => "elect",
    "frame" => frame_id,
    "expected" => revision,
    "pending" => staged["id"],
    "receiver" => p2["source"]
  }

  {:error, _} = operation.(%{elect | "receiver" => p1["source"]})
  {:ok, %{"record" => %{"election" => elected}}} = operation.(elect)
  true = elected["receiver"] == p2["source"]
  nil = TheatreStanding.current_turn(Grounding.diorama_standing(own.token).cards)

  {:ok, %{harbor: initial}} = exchange.(own.token, "own", request)

  pick =
    Map.merge(request, %{
      "binding" => initial.source,
      "occasion" => nil,
      "bearing" => "provision",
      "start" => 1,
      "count" => mark_count
    })

  {:error, _} = exchange.(own.token, "inquire", %{pick | "count" => 257})

  {:ok, %{proposed: %{particular: ^chosen}, guard: pick_guard}} =
    exchange.(own.token, "inquire", pick)

  {:ok, %{harbor: selected}} = exchange.(own.token, "fashion", Map.put(pick, "guard", pick_guard))

  destination =
    Map.merge(request, %{
      "pupil" => other.name,
      "binding" => selected.source,
      "occasion" => selected.occasion
    })

  issue = fn ->
    {:ok, %{guard: preview, lifetime: 3600, includesSection: false}} =
      exchange.(own.token, "prepare", destination)

    {:ok, %{invitation: invitation}} =
      exchange.(own.token, "hail", Map.put(destination, "guard", preview))

    invitation
  end

  first = %{"invitation" => issue.()}
  {:error, _} = exchange.(own.token, "outcome", %{"occasion" => selected.occasion})
  {:error, _} = exchange.(other.token, "outcome", first)
  {:error, _} = exchange.(outsider.token, "metadata", first)

  {:error, _} =
    exchange.(other.token, "metadata", Map.put(first, "purpose", "rooming-administration"))

  {:ok, %{outcome: "unreturned", hailingReceived: false}} = exchange.(own.token, "outcome", first)

  # Age the exact locally issued fixture envelope without altering its stored grant.
  salt = "TWO particular for private Observationing Harbor Regard"
  {:ok, issued} = Phoenix.Token.decrypt(Endpoint, salt, first["invitation"], max_age: 3600)

  backdated =
    Phoenix.Token.encrypt(Endpoint, salt, issued, signed_at: System.system_time(:second) - 3601)

  {:error, :expired} = Phoenix.Token.decrypt(Endpoint, salt, backdated, max_age: 3600)
  {:error, _} = exchange.(own.token, "outcome", %{"invitation" => backdated})
  {:error, _} = exchange.(other.token, "metadata", %{"invitation" => backdated})

  {:ok, %{metadata: disclosed, guard: read_guard}} = exchange.(other.token, "metadata", first)
  ^chosen = disclosed.particular
  false = Map.has_key?(disclosed, :text)

  {:error, _} =
    exchange.(
      other.token,
      "respond",
      Map.merge(first, %{"answer" => "receive-hailing", "guard" => read_guard})
    )

  {:ok, %{response: "declined"}} =
    exchange.(
      other.token,
      "respond",
      Map.merge(first, %{"answer" => "declined", "guard" => read_guard})
    )

  {:ok, %{outcome: "declined", hailingReceived: false}} = exchange.(own.token, "outcome", first)
  second = %{"invitation" => issue.()}
  {:error, _} = exchange.(own.token, "outcome", first)
  {:ok, %{withdrawn: true}} = exchange.(own.token, "withdraw", second)
  {:error, _} = exchange.(own.token, "outcome", second)
  {:error, _} = exchange.(other.token, "metadata", second)

  stale = %{"invitation" => issue.()}

  %{"record" => %{"one" => ^one, "two" => revised}} =
    save.(own.token, two_text <> " Explicit revision.", "two")

  false = revised["id"] == two["id"]
  {:error, _} = exchange.(own.token, "outcome", stale)
  {:error, _} = exchange.(other.token, "metadata", stale)
  {:ok, %{harbor: revised_source}} = exchange.(own.token, "own", request)
  nil = revised_source.selected

  revised_pick = %{pick | "binding" => revised_source.source}
  {:ok, %{guard: revised_guard}} = exchange.(own.token, "inquire", revised_pick)

  {:ok, %{harbor: confirmed}} =
    exchange.(own.token, "fashion", Map.put(revised_pick, "guard", revised_guard))

  final_destination = %{
    destination
    | "binding" => confirmed.source,
      "occasion" => confirmed.occasion
  }

  {:ok, %{guard: final_preview}} = exchange.(own.token, "prepare", final_destination)

  {:ok, %{invitation: final_invitation}} =
    exchange.(own.token, "hail", Map.put(final_destination, "guard", final_preview))

  final = %{"invitation" => final_invitation}
  {:ok, %{guard: answer_guard}} = exchange.(other.token, "metadata", final)

  {:ok, %{response: "returned"}} =
    exchange.(
      other.token,
      "respond",
      Map.merge(final, %{"answer" => "returned", "guard" => answer_guard})
    )

  {:ok, %{outcome: "returned", hailingReceived: false}} = exchange.(own.token, "outcome", final)

  {:ok, %{receipts: []}} =
    Grounding.situation_pathway(other.token, holding, guard.(other.token), "read", %{})

  first_cards = Fixture.acquire(history.token, 0, "First synthetic historical String")
  Fixture.appoint(history.token, first_cards)
  first_turn = TheatreStanding.current_turn(Grounding.diorama_standing(history.token).cards)

  {:ok, %{observations: [%{"reference" => reference, "turn" => 1}]}} =
    observation.(history.token, nil, "A")

  {:ok, %{reading: present}} = observation.(history.token, reference, "A")
  {:ok, _} = Fixture.event(history.token, "regard", %{"delta" => 24})
  ^first_turn = TheatreStanding.current_turn(Grounding.diorama_standing(history.token).cards)
  {:ok, _} = Fixture.event(history.token, "regard", %{"delta" => -24})
  _ = Fixture.acquire(history.token, 1, "Next synthetic historical String")
  second_cards = Grounding.diorama_standing(history.token).cards
  %{"index" => 2, "preceding" => 1} = second_turn = TheatreStanding.current_turn(second_cards)
  [^first_turn, ^second_turn] = TraversalingPurchase.course(second_cards)["turns"]
  prior_terminal = ConstitutionalAlignment.terminal(first_turn)
  incoming_pin = get_in(second_turn, ["succession", "pin"])
  true = Vector.norm(Vector.sub(prior_terminal, incoming_pin)) < 1.0e-9
  first_receipt = first_turn["reciprocalSuccession"]

  true =
    get_in(second_turn, ["reciprocalSuccession", "headTail", "predecessor"]) ==
      Map.take(first_receipt, ~w(turn material revision))

  before_read = Repo.get!(Standing, history.owner)
  {:ok, %{reading: earlier}} = observation.(history.token, reference, "A")
  {:ok, %{reading: opposite}} = observation.(history.token, reference, "B")
  %{"observedTurn" => 1, "currentTurn" => 2, "phase" => "Retained observation"} = earlier
  true = earlier["term"] == present["term"] and earlier["file"] == present["file"]
  a_corners = earlier["secondXT"]["corners"]
  b_corners = opposite["secondXT"]["corners"]
  true = Enum.map(a_corners, &CardRelationings.point(&1, "B")) == b_corners

  coordinate_residual =
    Enum.zip(a_corners, b_corners)
    |> Enum.map(fn {a, b} ->
      Vector.norm(Vector.sub(a, CardRelationings.native_point(b, "B")))
    end)
    |> Enum.max()

  true = coordinate_residual < 1.0e-9
  nil = earlier["secondYT"]["contact"]
  {:error, _} = observation.(outsider.token, reference, "B")
  ^before_read = Repo.get!(Standing, history.owner)
  {:ok, %{desk: desk}} = Grounding.cabinet(history.token, :ft)

  true =
    Enum.any?(
      desk.events,
      &match?(%{"operation" => "surface_open", "kind" => "trajectory", "turn" => 1}, &1)
    )

  true =
    Enum.any?(
      desk.events,
      &match?(%{"operation" => "surface_open", "kind" => "trajectory", "turn" => 2}, &1)
    )

  false = Enum.any?(desk.events, &(&1["operation"] == "regard"))

  File.write!(
    fixture,
    Jason.encode!(%{
      issuer: own.name,
      history: history.name,
      reference: reference,
      draft: revised["id"],
      source: confirmed.source,
      occasion: confirmed.occasion
    })
  )

  IO.puts(
    Jason.encode!(
      %{
        two_pocketings: Enum.map([p1, p2], &Map.take(&1, ~w(source address pointA pointB))),
        offset_a: owner_frame["offsetA"],
        offset_b: owner_frame["offsetB"],
        locality_inverse: Enum.map([p1, p2], residual),
        retained_second_xt_inverse: coordinate_residual,
        predecessor_terminal: prior_terminal,
        incoming_pin: incoming_pin,
        continuity: Enum.map(desk.events, &Map.take(&1, ~w(occasion operation kind turn))),
        current_outcome: "returned",
        hailing_receipt: false,
        authority_and_source_refusals: true
      },
      pretty: true
    )
  )
end
