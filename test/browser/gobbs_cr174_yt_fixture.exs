alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  InauguralComingAboard,
  TheatreStanding
}

"psm_thirtieth_restep_gobbs_bars_yt_" <> _ = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")
System.delete_env("PSM_CR058_FIXTURE_FILE")
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

author = fn profile, text ->
  native = cards.(profile)
  binding = InauguralComingAboard.successor_candidate(native)

  {:ok, prospect} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => prospect,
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

operate = fn profile, action, extra ->
  {:ok, room} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  guard = %{
    "action" => action,
    "frame" => room["frame"]["identity"],
    "expected" => room["revision"]
  }

  Grounding.rooming_operation(profile.token, :ft, holding, nil, Map.merge(guard, extra))
end

alias PublicSituationMachineTurnZero.Architecture.{AtRestExtent, CardRelationings}
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
path = System.fetch_env!("PSM_CR173_RESOUNDING_FIXTURE")
profile = Fixture.profile()
foreign = Fixture.profile()
owner = profile.token
{:ok, id} = CoStewardingProfile.owner(owner)
row = fn -> Repo.get!(Standing, id, log: false) end

lane = fn ->
  s = row.().standing
  s["lanes"][s["scope"]]
end

turn = fn -> TheatreStanding.current_turn(lane.()["cardMotor"]) end
{:ok, _} = author.(profile, "Standing A")
nil = turn.()
nil = lane.()["isolatedExtent"]
grant = AtRestExtent.opening()
steps = if grant == 2, do: [1, 2, 3], else: [1]

{results, _} =
  Enum.map_reduce(steps, nil, fn i, old ->
    if i > 1 do
      {:ok, _, file} = Grounding.ordinary_resources(owner, holding, ["garden"], "garden-notes", 0)

      {:ok, _} =
        Fixture.event(owner, "ordinary_text", %{
          "turn" => to_string(i - 1),
          "text" => Enum.at(["Standing A", "Standing B", "Standing C"], i - 1),
          "draft_source" => %{"path" => ["garden"], "descriptor" => file}
        })
    end

    prior = turn.()
    {:ok, _} = AtRestRestep.regard(owner, cards.(profile), holding, if(i == 1, do: 9, else: 17))

    for locality <- ~w(one two) do
      {:ok, read} = Grounding.rooming_fashion(owner, holding, "read", nil)

      {:ok, _} =
        operate.(profile, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
    end

    {:ok, saved} = Grounding.rooming_fashion(owner, holding, "read", nil)
    before = row.()

    {:error, _} =
      operate.(profile, "elect", %{
        "pending" => "absent",
        "receiver" => "rooming:pretend/01/pocketing/02"
      })

    ^before = row.()

    stage = fn ->
      {:ok, s} =
        operate.(profile, "pending", %{
          "locality" => "two",
          "draft" => saved["record"]["two"]["id"]
        })

      s["record"]["pending"]
    end

    {:error, :head_only} =
      Repo.transaction(fn ->
        %{"headComputation" => %{}} = stage.()
        Repo.rollback(:head_only)
      end)

    ^before = row.()
    pending = stage.()
    head = row.()
    # Reload the saved proposal, without a second writer or speculative turn.
    {:ok, reloaded} = Grounding.rooming_fashion(owner, holding, "read", nil)
    ^pending = reloaded["record"]["pending"]
    nil = reloaded["record"]["election"]
    ^prior = turn.()

    {:ok, e} =
      operate.(profile, "elect", %{
        "pending" => pending["id"],
        "receiver" => pending["preparedReceiver"]
      })

    election = e["record"]["election"]
    tail = election["tailComputation"]
    true = tail["headComparison"] == pending["headComputation"]["comparisonReceipt"]
    ^prior = turn.()
    current = cards.(profile)
    {:ok, lock} = AtRestRestep.lock(owner, current, holding)
    current = cards.(profile)
    swipe = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 360]}
    sweep = fn -> AtRestRestep.sweep(owner, current, holding, lock, swipe) end
    pre = row.()
    history = lane.()["continuity"] || []

    for bad <- [
          put_in(lock.pending["pin"], "other"),
          put_in(lock.command["expected_elected_line"]["from"], i)
        ] do
      {:error, _} = AtRestRestep.sweep(owner, current, holding, bad, swipe)
      ^pre = row.()
    end

    {:error, _} = AtRestRestep.sweep(foreign.token, current, holding, lock, swipe)
    {:error, _} = AtRestRestep.sweep(owner, current, holding, lock, Map.put(swipe, "face", "B"))

    if old do
      {prev, gesture} = old
      {:error, _} = AtRestRestep.sweep(owner, current, holding, prev, gesture)
    end

    ^pre = row.()

    base = %{
      sequenceBefore: current["sequence"],
      roomRevisions: [saved["revision"], reloaded["revision"], e["revision"]],
      pin: election["pinReference"],
      attempt: i,
      prior: prior["index"] || 0,
      revisions: [before.revision, head.revision, pre.revision],
      head:
        Map.take(pending["headComputation"], ~w(comparisonReceipt roomingFrame authoredRevision)),
      tail: tail,
      accountBefore: lane.()["isolatedExtent"]
    }

    result =
      if grant == 2 and i <= 2 do
        {:error, :discard} =
          Repo.transaction(
            fn ->
              {:ok, _} = sweep.()
              ^i = turn.()["index"]
              Repo.rollback(:discard)
            end,
            timeout: 60000
          )

        ^pre = row.()
        {:ok, _} = sweep.()
        after_row = row.()
        {:error, _} = AtRestRestep.sweep(owner, cards.(profile), holding, lock, swipe)
        ^after_row = row.()
        t = turn.()
        ^i = t["index"]
        r = t["reciprocalSuccession"]
        true = Map.take(r["savedRooming"], Map.keys(lock.pending)) == lock.pending
        true = r["savedRooming"]["head"] == tail["headComparison"]
        true = r["headTail"]["predecessor"] == prior["reciprocalSuccession"]["headTail"]["result"]
        true = r["savedRooming"]["authoredRevision"] == r["revision"]
        true = r["authoredMarks"]["revision"] == r["revision"]
        true = r["faceA"] == lock.command["expected_elected_line"]["plane"]["corners"]
        true = r["faceB"] == Enum.map(r["faceA"], &CardRelationings.point(&1, "B"))
        true = r["headTail"]["head"]["projected"]["toward"] == r["headTail"]["tail"]["point"]
        l = lane.()
        account = l["isolatedExtent"]

        true =
          account["receipt"] == pending["id"] and account["remaining"] == 2 - i and
            account["issued"] == 1

        true = Map.take(account, Map.keys(r["isolatedExtent"])) == r["isolatedExtent"]
        room = l["roomingFashion"][lock.pending["frame"]]
        nil = room["pending"]
        nil = room["election"]
        consumed = room["consumed"][pending["id"]]
        ^i = consumed["index"]
        [custody, event | ^history] = l["continuity"]
        ^i = event["turn"]
        ^i = custody["turn"]
        "surface_open" = event["operation"]
        "preserve" = custody["operation"]

        Map.merge(base, %{
          revision: after_row.revision,
          sequenceAfter: l["cardMotor"]["sequence"],
          account: account,
          consumed: consumed,
          continuity:
            Enum.map([event, custody], &Map.take(&1, ~w(turn operation occasion material face))),
          receipt:
            Map.take(
              r,
              ~w(turn material revision savedRooming faceA faceB pinning predecessor headTail isolatedExtent authoredMarks firstXt ordinaryResource inverseToA)
            )
        })
      else
        {:error, reason} = sweep.()

        if is_integer(grant),
          do: "Insufficient isolated EX-TENT balance." = reason,
          else: true = String.contains?(reason, "pointerInterval")

        ^pre = row.()

        Map.merge(base, %{
          refused: reason,
          revision: pre.revision,
          account: lane.()["isolatedExtent"]
        })
      end

    {result, {lock, swipe}}
  end)

before = row.()

views =
  for i <- if(grant == 2, do: [2, 1, 2], else: []) do
    r =
      Enum.at(lane.()["cardMotor"]["traversaling_purchase"]["turns"], i - 1)[
        "reciprocalSuccession"
      ]

    for {a, b} <- Enum.zip(r["faceA"], r["faceB"]) do
      true =
        Enum.zip(a, CardRelationings.native_point(b, "B"))
        |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-12 end)
    end

    true = r == Map.merge(r, Enum.at(results, i - 1).receipt)
    Map.take(r, ~w(turn faceB faceA material revision isolatedExtent))
  end

^before = row.()
File.write!(path <> ".json", Jason.encode!(%{opening: grant, steps: results, views: views}))
File.write!(path, Jason.encode!(%{chain: profile.name}))
