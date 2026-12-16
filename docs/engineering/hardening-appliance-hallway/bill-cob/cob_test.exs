Code.require_file("../bill-ordered/ordered.exs", __DIR__)

defmodule Bill.CobTest do
  use ExUnit.Case, async: false

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    TheatreMotor,
    Computatorium,
    CollarRegistration,
    AtRestOnOn,
    AtRestStorybooking,
    StandingLandinging,
    HeldPurchase,
    AcquiredTail,
    AtRestScene,
    AtRestTableGauge,
    TheatreStanding,
    AtRestSuccessor,
    FurnishingSurface,
    ResponsiveApproach,
    ConjointDiorama,
    CardRelationings,
    EmbodiedRegarding,
    ProjectioningManifold,
    HarborGauge,
    SeventhStaging,
    InauguralComingAboard,
    RoomingFashion,
    AtRestRegarding,
    ReciprocalOptics,
    ClaspedSections,
    AtRestRestep
  }

  # Stable JSON key order across isolated BEAM invocations.
  defp ordered(data) when is_map(data) do
    data
    |> Enum.map(fn {key, value} -> {to_string(key), ordered(value)} end)
    |> Enum.sort_by(&elem(&1, 0))
    |> Jason.OrderedObject.new()
  end

  defp ordered(data) when is_list(data), do: Enum.map(data, &ordered/1)
  defp ordered(data), do: data

  defp turns(c), do: c["traversaling_purchase"]["turns"]

  defp frame(c, h),
    do:
      ConjointDiorama.framing(c, h)
      |> Map.take([:floor, :ceiling, :completed, :approaching_floor])

  defp turn(c), do: TheatreStanding.current_turn(c)

  defp go(c, role, k, d) do
    {:ok, next} = CardMotor.command(c, role, k, d)
    next
  end

  setup_all do
    {stage, first, pending, fresh, s} = Bill.Ordered.branches()

    command = fn cards, k, data ->
      {:ok, next} = CardMotor.command(cards, :ft, k, Map.put(data, "holding", "test"))
      next
    end

    observe = fn s, op, params ->
      old = get_in(s, ["native", "A"])
      next = ResponsiveApproach.command(old, op, params)

      command.(s, "observe", %{
        "thing" => "Responsive Gallery · " <> op,
        "reading" => %{"from" => old, "toward" => next}
      })
    end

    inspected = command.(s, "inspect_whole_framing", %{})
    exit = observe.(inspected, "return", %{})
    ready = observe.(exit, "arrive", %{"id" => "ROOMING/01"})

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    third =
      ready
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => "THIRD · synthetic String",
        "turn" => "2"
      })
      |> command.("ordinary_square", %{"index" => 3})

    bearing = TheatreStanding.current_turn(s)["bearing"] - 1.25
    p = FurnishingSurface.ordinary_proposal(third, bearing)

    data = %{
      "token" => FurnishingSurface.token(third, p),
      "bearing" => bearing,
      "framing" => "whole"
    }

    whole = command.(third, "surface_open", data)
    ordinary = command.(third, "surface_open", Map.delete(data, "framing"))
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    %{
      stage: stage,
      observe: observe,
      first: first,
      pending: pending,
      fresh: fresh,
      retained: s,
      inspected: inspected,
      exit: exit,
      ready: ready,
      third: third,
      data: Map.put(data, "holding", "test"),
      whole: whole,
      ordinary: ordinary,
      sources: sources
    }
  end

  defp fits(s) do
    {:ok, on} = AtRestOnOn.begin(s.third, s.sources, "test", 1)

    {:ok, moved, _} =
      AtRestOnOn.operate(on, 1, %{
        "operation" => "move",
        "station" => 1,
        "source" => on.instrument.bar.source,
        "point" => on.instrument.bar.center,
        "side" => "A",
        "token" => on.token
      })

    call = fn state, action, value ->
      AtRestOnOn.closure(state, 1, s.third, "test", %{
        "token" => state.token,
        "action" => action,
        "value" => value
      })
    end

    {:ok, opened, _} = call.(moved, "begin", nil)
    assert {:error, _} = call.(opened, "arrange", "other")

    for relation <- ~w(within alongside), which <- ~w(first second) do
      {:ok, chosen, _} = call.(opened, "arrange", relation)
      {:ok, fitted, %{closure: out}} = call.(chosen, "fit", which)
      assert {:error, _} = call.(fitted, "entry", nil)

      %{
        which: which,
        seq: out.sequence,
        fit: Map.take(out.fit, ~w(a basis inside carriers thickness mounted offset_margin)a),
        reservation: out.reservation
      }
    end
  end

  defp snap(c) do
    t = turn(c)
    pose = ResponsiveApproach.restore(c["native"]["A"])
    p = FurnishingSurface.ordinary_proposal(c)
    {:ok, r} = AtRestStorybooking.replay(t)
    h = AtRestRestep.read(c, "test", nil)

    views =
      for side <- ~w(A B), into: %{} do
        collar = CollarRegistration.acquired(turns(c), t, side)
        read = StandingLandinging.read(c, pose, p, side)
        held = HeldPurchase.current(c, side, h, true)
        rx = AtRestRegarding.receiver(h.acquired, side)

        {side,
         %{
           cob: AtRestStorybooking.cob(c, side),
           receiver:
             Map.take(
               rx,
               ~w(second_xt centered toward_yt axes corners forward backward outside inverse)a
             ),
           frame: frame(c, side),
           collar:
             Map.take(
               collar,
               ~w(xtToXt xtTowardYt ytTowardYt ytToXt openedAt pinning crossing cupToCollar valve)
             ),
           standing: read.evidence.standing,
           card: CardMotor.view(c, side).cob,
           held: Map.take(held, [:phase, :seventh, :turn, :state]),
           grounding: read.evidence.grounding
         }}
      end

    rr = t["reciprocalSuccession"]

    %{
      address: t["address"],
      pocket: t["aperture"],
      marks: rr["authoredMarks"],
      index: t["index"],
      bearing: t["bearing"],
      file: rr["stringingCustody"]["authoredSource"],
      road: Map.take(rr["road"], ~w(registration interval fromFrame path)),
      plane: Map.take(t["plane"], ~w(center basis extent)),
      pin: t["succession"]["pin"],
      phase: AtRestStorybooking.phase(t),
      views: views,
      replay: r,
      material: rr["material"],
      revision: rr["revision"],
      tail: rr["headTail"]["tail"]["point"],
      head: rr["stringingCustody"]["humanDatum"]["head"],
      finite: rr["stringingCustody"]["receiver"]["finite"],
      string: rr["stringingCustody"]["stringing"]["extent"],
      pinning: rr["pinning"]
    }
  end

  # Begin with the first commissioned locality, then appoint its native successor.
  defp horn_course(sender, receiver, draft, cmd) do
    src = turn(sender)
    a = src["anchored"]["index"]
    gauge = HarborGauge.read(sender, %{"turn" => src["index"], "courseAddress" => a})["A"]
    assert is_nil(gauge["operativeCoupling"])
    plane = src["plane"]

    sections =
      ProjectioningManifold.wedging(src["precedingPlane"], plane["center"])
      |> List.replace_at(-1, plane)

    link = src["reciprocalSuccession"]
    # Computational inlet only. Preserve the actual synthetic revision and trace.
    source = %{
      "file" => Map.take(link, ~w(material turn revision)),
      "course" => a,
      "toward" => "test",
      "filing" => link["stringingCustody"]["authoredSource"],
      "trace" => gauge["horn"]["path"],
      "sections" => Enum.map(sections, & &1["corners"]),
      "basis" => plane["basis"],
      "senderTail" => CollarRegistration.acquired(turns(sender), src, "A")["ytTowardYt"],
      "mouth" => gauge["mouth"]
    }

    base = cmd.(receiver, "elect_horn_tunneling", %{"horn" => source})

    {steps, _} =
      Enum.map_reduce([{-18, 1}, {-36, -3}], base, fn {bearing, station}, c ->
        pose = %{
          ResponsiveApproach.restore(c["native"]["A"])
          | yaw: bearing,
            bar_scan: station,
            human_pivot: 0
        }

        token = SeventhStaging.token(c, pose)
        assert is_binary(token)
        st = cmd.(c, "stage_seventh", %{"token" => token, "regarding" => pose})
        t = SeventhStaging.current(st)
        x = draft.(st, "Receiver #{station}", turn(c)["index"])
        p = FurnishingSurface.ordinary_proposal(x, bearing)

        data = %{
          "token" => FurnishingSurface.token(x, p),
          "bearing" => bearing,
          "regarding" => pose,
          "staging" => SeventhStaging.id(t)
        }

        assert {:error, _} =
                 CardMotor.command(
                   x,
                   :ft,
                   "surface_open",
                   Map.merge(data, %{
                     "holding" => "test",
                     "regarding" => %{pose | human_pivot: 90}
                   })
                 )

        next = cmd.(x, "surface_open", data)
        opened = turn(next)
        assert opened["hornTunneling"] == Map.put(t["horn"], "turn", opened["index"])

        {%{
           station: station,
           reading: snap(next),
           horn: Map.drop(opened["hornTunneling"], ~w(senderRegarding seam))
         }, next}
      end)

    %{source: source, steps: steps}
  end

  defp room_course(sender) do
    holding = "test"

    command = fn cards, operation, attrs ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
      next
    end

    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    seated =
      Enum.reduce(
        [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        CardMotor.initial(),
        fn {operation, data}, cards -> command.(cards, operation, data) end
      )

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn cards, text, index ->
      cards
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => text,
        "turn" => Integer.to_string(index)
      })
      |> command.("ordinary_square", %{"index" => 3})
    end

    binding = InauguralComingAboard.successor_candidate(seated)

    {:ok, prospect} =
      InauguralComingAboard.successor_prospect(
        seated,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    base =
      command.(seated, "inaugural_successor", %{
        "expected_sequence" => seated["sequence"],
        "lock" => prospect,
        "face" => "A"
      })

    {rows, _} =
      Enum.map_reduce(0..2, base, fn n, c ->
        c =
          if n == 2 do
            move = fn c, op, params ->
              old = c["native"]["A"]
              pose = ResponsiveApproach.command(old, op, params)

              command.(c, "observe", %{
                "thing" => "Responsive Gallery · " <> op,
                "reading" => %{"from" => old, "toward" => pose}
              })
            end

            command.(c, "inspect_whole_framing", %{})
            |> move.("return", %{})
            |> move.("arrive", %{"id" => "ROOMING/01"})
            |> move.("point", %{"x" => 180, "y" => 250})
            |> move.("tip-table", %{"delta" => 30})
          else
            c
          end

        next = draft.(c, "Saved #{n}", n)
        room(next)
      end)

    recv = draft.(command.(seated, "ordinary_aboard", %{}), "Receiver one", 0)
    p = FurnishingSurface.ordinary_proposal(recv, 0)

    receiver =
      command.(recv, "surface_open", %{
        "token" => FurnishingSurface.token(recv, p),
        "bearing" => 0
      })

    {rows, horn_course(sender, receiver, draft, command)}
  end

  defp room(c) do
    {:ok, f} = RoomingFashion.frame(c, "test", "synthetic")

    change = fn saved, op, params ->
      request =
        Map.merge(params, %{
          "frame" => f["identity"],
          "action" => op,
          "expected" => saved["revision"] || 0
        })

      RoomingFashion.change(f, saved, c, request, fn ["garden"],
                                                     %{
                                                       "id" => "synthetic",
                                                       "revision" => "synthetic-file-revision"
                                                     } = d ->
        {:ok, d}
      end)
    end

    p = FurnishingSurface.ordinary_proposal(c)

    two =
      Enum.reduce(~w(one two), %{}, fn k, saved ->
        {:ok, next} = change.(saved, "save", %{"locality" => k, "digest" => p["draftDigest"]})
        next
      end)

    {:ok, saved} = change.(two, "pending", %{"locality" => "two", "draft" => two["two"]["id"]})
    req = saved["pending"]

    {:ok, elected} =
      change.(saved, "elect", %{"pending" => req["id"], "receiver" => req["preparedReceiver"]})

    assert elected["pending"] == req
    e = elected["election"]

    ticket = %{
      "frame" => f["identity"],
      "election" => e["id"],
      "pin" => e["pinReference"],
      "pending" => req["id"]
    }

    {:error, reason} = change.(elected, "confirm", Map.put(ticket, "receiver", e["receiver"]))
    assert reason =~ "HELD"
    assert {:error, _} = change.(elected, "unbutton", %{})

    assert RoomingFashion.pending_release?(elected, %{
             "turn" => to_string(p["from"]),
             "digest" => p["draftDigest"]
           })

    assert {:error, _} =
             RoomingFashion.admit_sweep(f, elected, c, p, %{ticket | "pin" => "changed"})

    {:ok, ad} = RoomingFashion.admit_sweep(f, elected, c, p, ticket)

    opened =
      go(c, :ft, "surface_open", %{"token" => FurnishingSurface.token(c, p), "holding" => "test"})

    t = turn(opened)

    assert {ad["receiver"], ad["address"], ad["authoredRevision"]} ==
             {t["aperture"], t["address"], t["reciprocalSuccession"]["revision"]}

    lane = %{"roomingFashion" => %{f["identity"] => elected}}
    after_save = RoomingFashion.consume_sweep(lane, ad, t)["roomingFashion"][f["identity"]]
    refute Map.has_key?(after_save, "pending")
    refute Map.has_key?(after_save, "election")
    assert after_save["consumed"][req["id"]]["index"] == t["index"]
    assert after_save["lastAcquisition"] == Map.put(ad, "turn", t["index"])

    # From one elected TURN-2 source, compare both closure trials and
    # the separate computational opening. Never call a Grounding writer.
    bound =
      if p["from"] == 2 do
        held = AtRestStorybooking.cob(c, "A")
        trials = fits(%{third: c, sources: Map.new(AtRestScene.read().things, &{&1.id, &1})})

        compact =
          for %{which: k, seq: seq} <- trials do
            assert seq.cob.retained.turn == req["turn"]
            assert seq.cob.retained.seventh == held.seventh
            assert seq.cob.retained.yt_toward_yt == held.yt_toward_yt
            assert seq.cob.following.fifth == held.following.fifth
            assert seq.cob.release == nil

            %{
              which: k,
              relation: seq.arrangement,
              from: seq.cob.from,
              fifth: seq.cob.following.fifth,
              retained: seq.cob.retained.turn,
              release: seq.cob.release
            }
          end

        bearing = turn(c)["bearing"] - 1.25
        whole_p = FurnishingSurface.ordinary_proposal(c, bearing)
        assert {:ok, ^ad} = RoomingFashion.admit_sweep(f, elected, c, whole_p, ticket)

        whole =
          go(c, :ft, "surface_open", %{
            "holding" => "test",
            "framing" => "whole",
            "bearing" => bearing,
            "token" => FurnishingSurface.token(c, whole_p)
          })

        assert [%{turn: 3}] = frame(whole, "A").completed
        assert frame(opened, "A").completed == []

        assert after_save ==
                 RoomingFashion.consume_sweep(lane, ad, turn(whole))["roomingFashion"][
                   f["identity"]
                 ]

        assert {:error, _} = change.(elected, "unbutton", %{})
        assert is_nil(AtRestStorybooking.cob(whole, "A").release)

        %{
          fits: compact,
          whole: frame(whole, "A"),
          plain: frame(opened, "A"),
          same_consume_record: true,
          through: held.yt_toward_yt,
          following: held.following,
          admitted: ad["pending"]
        }
      end

    {%{
       bound: bound,
       pending_keys: Enum.sort(Map.keys(req)),
       admission: ad,
       consumed: after_save["consumed"],
       confirmation: e["materialConfirmation"],
       mounted: req["mountedPin"],
       held: reason
     }, opened}
  end

  defp station(c) do
    p = FurnishingSurface.ordinary_proposal(c)
    data = %{"turn" => to_string(p["from"]), "digest" => p["draftDigest"]}
    assert {:error, _} = CardMotor.command(c, :ft, "ordinary_unbutton", data)

    elect = fn branch ->
      go(c, :ft, "ordinary_station", %{
        "holding" => "test",
        "revision" => p["draftDigest"],
        "effect" => "unbutton",
        "predicate" => "seated",
        "count" => 1,
        "branch" => branch
      })
    end

    through = elect.("through")
    positive = elect.("single")

    assert {:error, _} =
             CardMotor.command(positive, :ft, "ordinary_unbutton", %{data | "digest" => "stale"})

    assert {:error, _} =
             CardMotor.command(positive, :ft, "ordinary_unbutton", %{data | "turn" => "other"})

    after_command = go(positive, :ft, "ordinary_unbutton", data)
    assert FurnishingSurface.read(after_command)["text"] == ""
    assert turns(after_command) == turns(c)

    %{
      single: TheatreMotor.stationary_rule(positive),
      through: TheatreMotor.stationary_rule(through),
      from: p["from"]
    }
  end

  test "the original complete record qualifies the Floor, independently of UN-BUTTONING", s do
    assert turn(s.whole)["reciprocalSuccession"]["tailLink"] ==
             turn(s.ordinary)["reciprocalSuccession"]["tailLink"]

    borrowed =
      put_in(
        s.ordinary,
        ["traversaling_purchase", "turns", Access.at(-1), "wholeFraming"],
        turn(s.whole)["wholeFraming"]
      )

    assert AcquiredTail.intact?(borrowed)

    bad =
      put_in(
        s.whole,
        ["traversaling_purchase", "turns", Access.at(1), "deformation", "fraction"],
        0.5
      )

    assert :unavailable == AtRestStorybooking.replay(Enum.at(turns(bad), 1))

    for side <- ~w(A B) do
      for c <- [
            s.first,
            s.pending,
            s.retained,
            s.inspected,
            s.exit,
            s.ready,
            s.third,
            s.ordinary,
            borrowed,
            bad,
            turns(s.whole)
          ] do
        assert frame(c, side).completed == []
      end

      assert [%{turn: 3}] = frame(s.whole, side).completed
      assert frame(s.whole, side).floor == frame(s.retained, side).ceiling
      assert frame(Jason.decode!(Jason.encode!(s.whole)), side) == frame(s.whole, side)
    end

    assert AtRestSuccessor.read(s.whole, "foreign").frame.completed == []

    for c <- [s.ordinary, s.whole] do
      assert {:error, _} =
               CardMotor.command(c, :ft, "ordinary_unbutton", %{
                 "turn" => "2",
                 "digest" => turn(c)["reciprocalSuccession"]["revision"]
               })

      assert {:error, _} =
               CardMotor.command(c, :ft, "ordinary_unbutton", %{
                 "turn" => "3",
                 "digest" => FurnishingSurface.ordinary_proposal(c)["draftDigest"]
               })
    end
  end

  test "OAG follows the posed and authored states without spending a TURN", s do
    assert is_nil(AtRestStorybooking.cob(s.stage, "A"))
    a = AtRestStorybooking.cob(s.first, "A")
    b = AtRestStorybooking.cob(s.pending, "A")
    assert Map.drop(a, [:following, :plane]) == Map.drop(b, [:following, :plane])
    assert s.first["piece"] == s.pending["piece"]
    p = s.observe.(s.ready, "point", %{"x" => 180, "y" => 250})
    q = s.observe.(p, "tip-table", %{"delta" => 30})
    restored = s.observe.(q, "tip-table", %{"delta" => -30})
    assert turns(q) == turns(s.retained)
    assert AtRestStorybooking.cob(restored, "A") == AtRestStorybooking.cob(p, "A")
    assert AtRestStorybooking.cob(q, "A").following.tip != nil

    for h <- ~w(A B) do
      assert AtRestStorybooking.cob(q, h).following.debit == nil
      before = AtRestStorybooking.cob(s.retained, h)

      for path <- [
            ~w(reciprocalSuccession authoredMarks source descriptor revision),
            ~w(reciprocalSuccession revision)
          ] do
        altered =
          put_in(
            s.retained,
            ["traversaling_purchase", "turns", Access.at(-1)] ++ path,
            "different"
          )

        assert turn(altered)["plane"] == turn(s.retained)["plane"]
        refute AtRestStorybooking.cob(altered, h)
      end

      assert before.opening == 1 and before.turn == 2
    end
  end

  test "chart, material and finite inlet readings", s do
    pose = ResponsiveApproach.restore(s.pending["native"]["A"])

    table =
      for tilt <- [0, Computatorium.opening_degrees()] do
        raised = ResponsiveApproach.command(pose, "tip-table", %{"delta" => tilt})
        ReciprocalOptics.local(s.pending, raised)
      end

    points =
      for x <- [150, 450] do
        trial = ResponsiveApproach.command(pose, "point", %{"x" => x, "y" => 300})
        assert ResponsiveApproach.cob_base(trial, true) == trial.pointer.tip
        trial.pointer
      end

    {room, horn} = room_course(s.first)
    pointed = s.observe.(s.ready, "point", %{"x" => 180, "y" => 250})
    pivot = s.observe.(pointed, "tip-table", %{"delta" => 30})

    poses =
      Map.new(~w(A B), fn k ->
        {k,
         Enum.map([0, 9], fn a ->
           Map.take(
             EmbodiedRegarding.read(a, "monitorPlane", nil, k),
             ~w(axis sacral seat hips hipSections degrees)
           )
         end)}
      end)

    motion =
      go(pivot, :ft, "ordinary_text", %{
        "draft_source" => FurnishingSurface.read(s.third)["draftSource"],
        "text" => "THIRD · synthetic String",
        "turn" => "2",
        "holding" => "test"
      })
      |> go(:ft, "ordinary_square", %{"index" => 3, "holding" => "test"})

    data = %{
      pivot_fits: fits(%{s | third: motion}),
      poses: poses,
      route: ClaspedSections.valve().route,
      horn: horn,
      pivot: snap(pivot),
      fits: fits(s),
      stages: Map.new([:first, :fresh, :retained, :ordinary, :whole], &{&1, snap(s[&1])}),
      reg: Computatorium.registration().inscriptions,
      station: Enum.map([s.stage, s.pending, s.third], &station/1),
      room: room,
      chart: CardRelationings.source()["chart"],
      axes: Computatorium.axes(),
      measures: Computatorium.measures(),
      half: AtRestTableGauge.signed_half(),
      table: table,
      points: points,
      geom: Map.take(FurnishingSurface.geometry(0), [:fifth, :ninth, :aperture, :eighth]),
      support: Map.drop(ClaspedSections.table("A"), [:sections, :levels])
    }

    File.write!(
      Path.join(__DIR__, "native.json"),
      Jason.encode!(ordered(data), pretty: true) <> "\n"
    )
  end
end
