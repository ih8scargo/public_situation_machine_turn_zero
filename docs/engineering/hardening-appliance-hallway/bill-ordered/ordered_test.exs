Code.require_file("ordered.exs", __DIR__)

defmodule Bill.OrderedTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestRegarding,
    AtRestRestep,
    AtRestStorybooking,
    AtRestScene,
    CardMotor,
    ConditionalCorrespondencing,
    ConjointRegard,
    EncompassingCards,
    HeldPurchase,
    HelicalNext,
    ProjectioningLaw,
    ResponsiveApproach,
    TerminalBearinging,
    TheatreStanding
  }

  setup_all do
    {stage, first, pending, fresh, retained} = Bill.Ordered.branches()
    %{stage: stage, first: first, pending: pending, fresh: fresh, retained: retained}
  end

  defp election do
    d = hd(ConjointRegard.doors())
    %{"door" => d.id, "index" => d.index, "source" => d.source, "extent" => ""}
  end

  defp read(cards, face) do
    r = AtRestRestep.read(cards, "test", nil)
    source = r.acquired || (face == "A" && r.prepared)

    %{
      chart: face,
      receiver: source && AtRestRegarding.receiver(source, face),
      purchase: HeldPurchase.current(cards, face, r, true)
    }
  end

  defp view(cards, reading) do
    ConjointRegard.attach(reading, election(), cards, HelicalNext.reference()).conjoint
  end

  test "regenerate the pinned 41bf43fc values on the later Card" do
    actual = Bill.Ordered.read() |> Jason.encode!() |> Jason.decode!()
    expected = File.read!(Path.join(__DIR__, "native.json")) |> Jason.decode!()
    assert actual == expected
  end

  test "no acquisition by viewing, re-seating, resizing or returning", s do
    assert view(s.stage, read(s.stage, "B")).corners == []
    assert is_nil(view(s.stage, read(s.stage, "A")).current)
    assert is_nil(TheatreStanding.current_turn(s.stage))
    before = TheatreStanding.current_turn(s.first)
    assert before == TheatreStanding.current_turn(s.pending)
    init = ResponsiveApproach.initial()
    seated = ResponsiveApproach.command(init, "arrive", %{"id" => "ROOMING/01"})
    assert seated.phase == "re-seated"

    for size <- ~w(whole footing) do
      resize = ResponsiveApproach.command(seated, "road-aperture", %{"extent" => size})
      assert resize.road_aperture == size
      back = ResponsiveApproach.command(resize, "return", %{})
      assert {back.yaw, back.distance} == {init.yaw, init.distance}
      cards = put_in(s.pending, ["native", "A"], resize)
      assert TheatreStanding.current_turn(cards) == before
      assert read(cards, "A").purchase.seventh == before["deformation"]["carried"]
    end
  end

  test "same draft, two mutually exclusive successors, preserved opening or fresh bearing", s do
    for face <- ~w(A B),
        {cards, index, area} <- [
          {s.first, 1, 0.864095569},
          {s.retained, 1, 0.864095569},
          {s.fresh, 2, 0.820435226}
        ] do
      d = view(cards, read(cards, face))
      assert length(d.corners) == 4

      for row <- d.corners do
        refute row.boundary.inside
        assert row.receiver.inside == (face == "B")
      end

      assert d.current.tunnel.opened == index and d.current.cloth.opened == index
      assert length(d.current.tunnel.invariant) == 4
      assert_in_delta d.current.clip.region.area, area, 1.0e-9

      refute d.current.clip.selected_ray || d.current.tunnel.transfer ||
               d.current.tunnel.independent_b || d.current.tunnel.along_through
    end
  end

  test "reject substituted VII, winding, receipt, owner, duplicate roll and stale phase", s do
    b = read(s.fresh, "B")
    assert is_nil(view(s.fresh, read(s.first, "B")).current)
    assert is_nil(view(s.fresh, update_in(b.purchase.seventh, &Enum.reverse/1)).current)
    assert is_nil(view(s.fresh, update_in(b.receiver.corners, &Enum.reverse/1)).current)
    assert is_nil(view(s.fresh, put_in(b.purchase.phase.carried, 0.75)).current)
    [old, t] = s.fresh["traversaling_purchase"]["turns"]
    refute TerminalBearinging.between("other", old, t)
    refute TerminalBearinging.between(t["ship"], t, old)

    assert :unavailable ==
             AtRestStorybooking.replay(update_in(t, ["deformation", "carried"], &Enum.reverse/1))

    r = AtRestRestep.read(s.fresh, "test", nil)
    other = put_in(r.acquired.stringing_custody["machineDatum"]["sixth"], [])
    assert HeldPurchase.current(s.fresh, "A", other, true).state == "unavailable"
    assert {:error, _} = ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})
  end

  test "loss of a receiving baseline, different owner or withdrawn election requires fresh read" do
    current = %{
      revision: "test",
      geometry_revision: 1,
      scope: "local",
      owner_scope: "A",
      turn: 1,
      draft_digest: "synthetic",
      generation: 2,
      receiver_revision: [1, 1]
    }

    params =
      Map.new(current, fn {k, v} -> {to_string(k), v} end)
      |> Map.merge(%{
        "chart" => "A",
        "source" => CardMotor.face(9, "A")["id"],
        "mode" => "thing",
        "ordinal" => 9,
        "elected" => true,
        "conjoint" => election()
      })

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    check = fn p -> EncompassingCards.read(p, current, sources) end
    assert {:ok, _} = check.(params)

    for {field, value, reason} <- [
          {"scope", "withdrawn", :foreign_receiver},
          {"owner_scope", "B", :foreign_owner},
          {"turn", 0, :stale_turn},
          {"receiver_revision", nil, :stale_receiver},
          {"generation", 1, :stale_receiver},
          {"elected", false, :missing_election},
          {"source", "elsewhere", :wrong_source}
        ] do
      assert {:error, ^reason} = check.(Map.put(params, field, value))
    end

    assert {:error, :wrong_conjoint_source} = check.(put_in(params, ["conjoint", "six"], []))
  end

  test "Buttoning, request and presentation are separate", s do
    story = %{phase: "prepared", chart: "A", turn: 0}
    lock = %{token: "current", pending_buttoning: nil}
    ticket = %{lock | pending_buttoning: %{"pending" => "synthetic"}}
    refute ConditionalCorrespondencing.own(story, lock, "current", s.stage).twist
    refute ConditionalCorrespondencing.own(story, ticket, nil, s.stage).twist

    assert %{applied: false, degrees: 180} =
             ConditionalCorrespondencing.own(story, ticket, "current", s.stage).twist

    refute ConditionalCorrespondencing.own(story, ticket, "expired", s.stage)

    refute ConditionalCorrespondencing.own(
             %{story | phase: "visiting"},
             ticket,
             "current",
             s.stage
           )

    refute TheatreStanding.current_turn(s.stage)
  end

  test "opening chord is independently recoverable", s do
    [old, t] = s.fresh["traversaling_purchase"]["turns"]
    expected = AnchoredProjectioning.registration(t["index"], old, t["plane"], t["regarding"])
    assert_in_delta expected["six"], t["anchored"]["six"], 1.0e-9
    assert_in_delta expected["developed"], t["anchored"]["developed"], 1.0e-9
  end

  # Review-only cross-check. The opening owns its anchor even after retention.
  defp verified_opening?(cards) do
    turns = cards["traversaling_purchase"]["turns"]
    current = List.last(turns)
    i = current["succession"]["tunnel"]["openedAt"]
    opened = Enum.find(turns, &(&1["index"] == i))
    earlier = Enum.find(turns, &(&1["index"] == i - 1))

    expected =
      AnchoredProjectioning.registration(i, earlier, opened["plane"], opened["regarding"])

    Enum.all?([opened, current], fn t ->
      Enum.all?(~w(six developed), fn k ->
        is_number(t["anchored"][k]) and abs(t["anchored"][k] - expected[k]) < 1.0e-9
      end)
    end)
  end

  test "opening replay refuses equal substitutions on the original, retained and fresh cases",
       s do
    for original <- [s.first, s.retained, s.fresh], field <- ~w(six developed) do
      assert verified_opening?(original)

      modified =
        update_in(original, ["traversaling_purchase", "turns"], fn turns ->
          Enum.map(turns, &put_in(&1, ["anchored", field], 99.0))
        end)

      refute verified_opening?(modified)

      for face <- ~w(A B) do
        current = view(modified, read(modified, face)).current
        assert %{tunnel: nil, cloth: nil, buttoning: nil, paired: nil} = current
        assert current.clip == view(original, read(original, face)).current.clip
      end
    end

    altered =
      put_in(
        s.retained,
        ["traversaling_purchase", "turns", Access.at(-1), "anchored", "six"],
        99.0
      )

    refute view(altered, read(altered, "A")).current.tunnel
  end

  test "locative /01 to /02 and separate saved Buttoning with exact election and source" do
    alias PublicSituationMachineTurnZero.Architecture.{
      InauguralComingAboard,
      RoomingFashion,
      FurnishingSurface
    }

    command = fn cards, k, args ->
      {:ok, next} = CardMotor.command(cards, :ft, k, Map.put(args, "holding", "test"))
      next
    end

    door = InauguralComingAboard.prepared()
    [one, two] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, one["key"], [0, 0], ResponsiveApproach.initial())

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    seat =
      CardMotor.initial()
      |> command.("inaugural_seat", %{})
      |> command.("inaugural_within", %{"direction" => 1})
      |> command.("inaugural_rooming", %{"door" => door})
      |> command.("inaugural_confirm", %{"lock" => lock})
      |> command.("ordinary_aboard", %{})
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => "FIRST · synthetic String",
        "turn" => "0"
      })

    candidate = InauguralComingAboard.successor_candidate(seat)

    {:ok, second} =
      InauguralComingAboard.successor_prospect(
        seat,
        Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert second["source"] == two["key"] and second["through"]["toward"] == two["center"]
    assert is_nil(second["materialReceipt"])

    aboard =
      command.(seat, "inaugural_successor", %{
        "face" => "A",
        "lock" => second,
        "expected_sequence" => seat["sequence"]
      })

    cards = command.(aboard, "ordinary_square", %{"index" => 3})
    {:ok, frame} = RoomingFashion.frame(cards, "test", "synthetic")

    change = fn state, op, args ->
      params =
        Map.merge(args, %{
          "frame" => frame["identity"],
          "action" => op,
          "expected" => state["revision"] || 0
        })

      RoomingFashion.change(frame, state, cards, params, fn _, d -> {:ok, d} end)
    end

    digest = FurnishingSurface.digest(FurnishingSurface.read(cards)["text"])
    assert {:error, _} = change.(%{}, "save", %{"locality" => "two", "digest" => digest})
    {:ok, initial} = change.(%{}, "save", %{"locality" => "one", "digest" => digest})
    {:ok, saved} = change.(initial, "save", %{"locality" => "two", "digest" => digest})

    {:ok, pending} =
      change.(saved, "pending", %{"locality" => "two", "draft" => saved["two"]["id"]})

    id = pending["pending"]["id"]
    assert {:error, _} = change.(pending, "elect", %{"pending" => id, "receiver" => one["key"]})
    {:ok, elected} = change.(pending, "elect", %{"pending" => id, "receiver" => two["key"]})

    ticket = %{
      "pending" => id,
      "frame" => frame["identity"],
      "election" => elected["election"]["id"],
      "pin" => elected["election"]["pinReference"]
    }

    p = FurnishingSurface.ordinary_proposal(cards)

    admit = fn state, proposal, key ->
      RoomingFashion.admit_sweep(frame, state, cards, proposal, key)
    end

    assert {:ok, admitted} = admit.(elected, p, ticket)
    assert admitted["receiver"] == two["key"] and p["plane"]["center"] == two["center"]
    assert {:error, _} = admit.(pending, p, ticket)
    assert {:error, _} = admit.(elected, Map.put(p, "address", [1, 0]), ticket)
    assert {:error, _} = admit.(elected, p, Map.put(ticket, "pin", "other"))
    assert {:error, _} = admit.(elected, Map.put(p, "draftDigest", "other"), ticket)
    refute TheatreStanding.current_turn(cards)
  end
end
