# From 246db583 with compiled test dependencies, run by absolute path.
source = File.read!(Path.join(__DIR__, "wall-xxv.exs"))
Code.compile_string(String.replace_suffix(String.trim(source), "WallXXV.run()", ""))

defmodule AnnexXXV do
  alias PublicSituationMachineTurnZero.Architecture.{
    Computatorium,
    NinthPerch,
    AtRestScene,
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    AtRestSeatBack,
    AtRestStringing,
    AtRestOnOn,
    SituatedCamera,
    ClaspedSections,
    FurnishingSurface,
    ResoundingReadiness,
    AtRestFurnishing,
    EmbodiedRegarding,
    AtRestNativeIII,
    AtRestWedgingNeedle,
    AtRestBodilySection,
    CardThreshold
  }

  def cmd(c, k, op, args \\ %{}) do
    {:ok, r} = CardMotor.command(c, :ft, op, Map.put(args, "holding", k))
    r
  end

  def prepare(owner, address, sources) do
    c = CardMotor.initial()
    local = AtRestNativeIII.initial()
    "rest" = AtRestNativeIII.read(c, local).phase
    {:error, _} = CardMotor.command(c, :tf, "inaugural_seat", %{"holding" => owner})
    {:error, _} = AtRestOnOn.begin(c, sources, owner, 0)
    seat = cmd(c, owner, "inaugural_seat")
    inside = cmd(seat, owner, "inaugural_within", %{"direction" => 1})
    door = InauguralComingAboard.prepared()
    room = cmd(inside, owner, "inaugural_rooming", %{"door" => door})
    act = fn l, args -> AtRestNativeIII.operate(owner, room, l, args, door) end
    {:error, _} = act.(local, %{"action" => "pocket", "address" => [1, 1]})
    {:ok, _} = act.(local, %{"action" => "pocket", "address" => [0.47, 0]})
    {:error, _} = act.(local, %{"action" => "pocket", "address" => [0.471, 0]})
    {:ok, prospect} = act.(local, %{"action" => "pocket", "address" => address})
    {:ok, locked} = act.(prospect, %{"action" => "lock"})
    {:ok, unlocked} = act.(locked, %{"action" => "unlock"})
    nil = unlocked.lock
    {:ok, closed, _, _} = InauguralComingAboard.close_rooming(room)
    nil = InauguralComingAboard.elected_rooming(closed)
    {:error, _} = AtRestNativeIII.operate(owner, closed, prospect, %{"action" => "lock"}, door)
    {:ok, again, _, _} = InauguralComingAboard.elect_rooming(closed, %{"door" => door})

    {:ok, ^prospect} =
      AtRestNativeIII.operate(
        owner,
        again,
        local,
        %{"action" => "pocket", "address" => address},
        door
      )

    alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference, as: Lane
    [u, v] = address

    pin = %{
      "scope" => owner,
      "id" => owner <> "-pin",
      "folder" => ["garden"],
      "file" => owner <> "-fixture"
    }

    lane = %{"pittoning" => pin}

    cmd = %{
      "u" => u,
      "v" => v,
      "operativeFoot" => if(u > 0, do: "left", else: "right"),
      "lanterning" => hd(Lane.footings()),
      "expected" => 0,
      "pittoning" => pin["id"]
    }

    {:ok, updated} = Lane.appoint(lane, owner, cmd)
    {:error, :reference_origin} = Lane.appoint(lane, "foreign", cmd)
    {:error, :pocket_boundary} = Lane.appoint(lane, owner, Map.put(cmd, "u", 0.471))
    {:error, :same_reference} = Lane.appoint(updated, owner, Map.put(cmd, "expected", 1))
    nil = updated["particularReference"]["receipt"]
    true = Lane.current?(updated["particularReference"], pin)
    false = Lane.current?(updated["particularReference"], Map.put(pin, "file", "other"))
    confirmed = cmd(room, owner, "inaugural_confirm", %{"lock" => prospect.prospect})
    nil = AtRestNativeIII.locative_receipts(room).first

    %{
      owner: owner,
      room: room,
      lock: locked,
      confirmed: confirmed,
      record: %{
        lane: updated["particularReference"],
        preparation: AtRestNativeIII.read(seat, local).preparation,
        gallery: AtRestNativeIII.read(room, local).gallery,
        prospect: prospect.prospect,
        seat_back: AtRestSeatBack.read(confirmed, sources).pocket,
        before: ResoundingReadiness.read(c).cloth,
        camera: SituatedCamera.read(Computatorium.reference(), ResponsiveApproach.initial(), "A"),
        body: AtRestFurnishing.read(sources, c).cob
      }
    }
  end

  def run do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    n = NinthPerch.read()
    b = prepare("beta", [-0.25, 0.25], sources)
    a = prepare("alpha", [0.25, -0.25], sources)
    true = a.lock.lock.token != b.lock.lock.token
    true = a.record.prospect != b.record.prospect

    {:error, _} =
      AtRestNativeIII.operate(
        a.owner,
        a.room,
        a.lock,
        %{"action" => "confirm", "face" => "A", "token" => b.lock.lock.token},
        "ROOMING/01"
      )

    true = a.record.before === b.record.before
    true = a.record.body === b.record.body
    true = a.record.gallery === b.record.gallery

    data =
      for actor <- [b, a] do
        name = actor.owner

        file = %{
          "path" => ["garden"],
          "descriptor" => %{"id" => name, "revision" => name <> "-rev"}
        }

        draft =
          actor.confirmed
          |> cmd(name, "ordinary_aboard")
          |> cmd(name, "ordinary_text", %{
            "draft_source" => file,
            "text" => name <> " synthetic course",
            "turn" => "0"
          })
          |> cmd(name, "ordinary_square", %{"index" => 3})

        {:ok, state} = AtRestOnOn.begin(draft, sources, name, 7)
        {draft, state}
      end

    [{_, sb}, {_, sa}] = data
    true = sa.token != sb.token
    true = sa.subject != sb.subject

    readings =
      for {{draft, sess}, {other, foreign}, name} <- [
            {hd(data), List.last(data), "beta"},
            {List.last(data), hd(data), "alpha"}
          ],
          side <- ~w(A B) do
        [left, right] = sess.instrument.bar.endpoints

        args = %{
          "token" => sess.token,
          "side" => side,
          "source" => sess.instrument.bar.source,
          "contacts" => [
            %{"id" => 11, "point" => left, "delta" => 1},
            %{"id" => 22, "point" => right, "delta" => -1}
          ]
        }

        call = fn s, r, c, h, x -> AtRestOnOn.preview_pair(s, r, c, h, x) end
        {:error, _} = call.(sess, 7, draft, name, Map.put(args, "token", foreign.token))
        {:error, _} = call.(sess, 8, draft, name, args)
        {:error, _} = call.(sess, 7, other, name, args)
        {:error, _} = call.(sess, 7, draft, "foreign", args)
        {:error, _} = call.(Map.delete(sess, :prepared_seam), 7, draft, name, args)
        {:error, _} = call.(sess, 7, draft, name, Map.update!(args, "contacts", &Enum.reverse/1))

        read = fn ->
          {:ok, ^sess, %{pair: p}} = call.(sess, 7, draft, name, args)
          p
        end

        x = read.()
        {:ok, renew} = AtRestOnOn.begin(draft, sources, name, 7)

        {:ok, ^renew, %{pair: ^x}} =
          call.(renew, 7, draft, name, Map.put(args, "token", renew.token))

        batches =
          for _ <- 1..5 do
            :erlang.garbage_collect()
            {:reductions, lo} = Process.info(self(), :reductions)
            for _ <- 1..10, do: ^x = read.()
            {:reductions, hi} = Process.info(self(), :reductions)
            (hi - lo) / 10
          end

        %{name: name, side: side, reductions: batches, points: x.corners, prior: x.prior}
      end

    successors =
      for name <- ["alpha", "beta"] do
        draft = WallXXV.ready(name)
        first = WallXXV.open(draft)

        second =
          first
          |> WallXXV.cmd("appoint_needle_from", %{"preceding" => 1})
          |> WallXXV.draft(name, "Later File · retained opening", 1)
          |> WallXXV.open()

        for c <- [first, second] do
          r = AtRestStringing.returned_section(c, "personal")
          nil = AtRestStringing.returned_section(c, "foreign")
          cal = r.wall_calibration

          %{
            name: name,
            turn: r.turn,
            pocket: r.pocket,
            opened: cal.opened_at,
            receiver: cal.receiver,
            phase: r.phase
          }
        end
      end

    alias PublicSituationMachineTurnZero.Architecture.{
      ApplianceShell,
      OperativeAtRest,
      EncompassingCards
    }

    stock = %{build: "246db583", scene: scene}
    fresh = fn -> ApplianceShell.read(scene) end
    reuse = fn -> OperativeAtRest.shell(stock) end
    stats = WallXXV.bench(fresh, reuse, 2)
    ref = EncompassingCards.reference(sources)

    squares =
      for step <- [-1, 0, 1],
          do:
            Map.take(FurnishingSurface.geometry(step), [
              :pivot_upper,
              :pivot_lower,
              :pivot,
              :wall,
              :ground_arc,
              :seam
            ])

    result = %{
      near: CardThreshold.source()["paths"]["c-pane-near"],
      flat: CardThreshold.source()["paths"]["c-monitor"],
      theatre: scene.theatre.bounds,
      threshold:
        CardThreshold.source()["pockets"]
        |> Enum.map(&Map.take(&1, ~w(center basis halfSpans footprint key))),
      shell: stats,
      squares: squares,
      tenth: Map.new(ref.charts, fn {k, v} -> {k, v.tenth} end),
      cob_line: reuse.().line,
      cylinder: Computatorium.reference().cylinder,
      served: "246db583204ec611cabbff95d7066df6bff08a2f",
      owners: [a.record, b.record],
      preview: readings,
      successors: successors,
      annex: Computatorium.registration(),
      perch: n,
      wedging: AtRestWedgingNeedle.read(scene, n),
      valve: ClaspedSections.valve(),
      table: FurnishingSurface.fifth_projection(),
      bodily: AtRestBodilySection.read(),
      monitor: EmbodiedRegarding.read(0, "monitorPlane", nil, "A"),
      address: CardThreshold.source()["address"],
      doors:
        ResponsiveApproach.source()["doors"] |> Enum.map(&Map.take(&1, ~w(id bearing threshold))),
      floor: sources["gallery-floor"].origin
    }

    File.write!(
      Path.rootname(__ENV__.file) <> ".json",
      Jason.encode!(result, pretty: true) <> "\n"
    )
  end
end

# Run separately on 5958813d with --successor. Preserve the original cost samples.
if "--successor" in System.argv() do
  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, AtRestSeatBack}
  sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

  results =
    for {owner, address} <- [{"alpha", [0.25, -0.25]}, {"beta", [-0.25, 0.25]}] do
      actor = AnnexXXV.prepare(owner, address, sources)
      c = actor.confirmed
      base = AtRestSeatBack.read(c, sources)
      nil = base.reference
      [first, other] = base.receivers
      {:ok, %{reference: ref}} = AtRestSeatBack.elect(c, sources, owner, first.key)
      ^address = ref.address
      "locative address" = ref.source
      true = ref.charts["A"].origin == actor.record.prospect["reference"]["point"]
      true = ref.charts["B"].origin == actor.record.prospect["reference"]["reciprocal"]
      {:ok, %{reference: alt}} = AtRestSeatBack.elect(c, sources, owner, other.key)
      "prepared center" = alt.source
      false = alt.acquired
      nil = ref.monitor_depth
      {:error, _} = AtRestSeatBack.elect(c, sources, "foreign", first.key)
      {:error, _} = AtRestSeatBack.elect(c, sources, owner, "wrong")
      stale = put_in(c, ~w(inaugural_coming_aboard evidence address), [999, 999])
      {:error, _} = AtRestSeatBack.elect(stale, sources, owner, first.key)
      ^base = AtRestSeatBack.read(c, sources)
      ref
    end

  path = Path.rootname(__ENV__.file) <> ".json"
  readings = Jason.decode!(File.read!(path))
  true = readings["served"] == "246db583204ec611cabbff95d7066df6bff08a2f"

  File.write!(
    path,
    Jason.encode!(Map.put(readings, "5958813dfbba6fbad869a488fb4335eec77bd071", results),
      pretty: true
    ) <> "\n"
  )
else
  AnnexXXV.run()
end
