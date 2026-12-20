# MIX_ENV=test mix run --no-start docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/pivot-xxv.exs
defmodule PivotXXV do
  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    FurnishingSurface,
    RoomingFashion,
    TheatreStanding,
    DirectedHarbor,
    ReceivedHailing,
    CollarRegistration,
    SameMaterialSource
  }

  alias PublicSituationMachineTurnZero.Architecture.{HarborMouthing, RetainedFifth}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, add: 2, norm: 1, dot: 2]

  def cmd(c, op, args \\ %{}) do
    {:ok, next} = CardMotor.command(c, :ft, op, Map.put(args, "holding", "personal"))
    next
  end

  def draft(c, name, text, i) do
    file = %{"path" => ["garden"], "descriptor" => %{"id" => name, "revision" => name <> "-rev"}}

    c
    |> cmd("ordinary_text", %{"draft_source" => file, "text" => text, "turn" => to_string(i)})
    |> cmd("ordinary_square", %{"index" => 3})
  end

  def point(c, along, pivot) do
    cmd(c, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(c),
      "action" => "point",
      "along" => along,
      "pivot" => pivot
    })
  end

  def ready(name) do
    d = InauguralComingAboard.prepared()
    [p | _] = InauguralComingAboard.pockets(d)

    {:ok, lock} =
      InauguralComingAboard.prospect(d, p["key"], [0, 0], ResponsiveApproach.initial())

    CardMotor.initial()
    |> cmd("inaugural_seat")
    |> cmd("inaugural_within", %{"direction" => 1})
    |> cmd("inaugural_rooming", %{"door" => d})
    |> cmd("inaugural_confirm", %{"lock" => lock})
    |> cmd("ordinary_aboard")
    |> draft(name, name <> " synthetic lesson", 0)
    |> point(1, 0)
    |> draft(name, name <> " selected lesson", 0)
  end

  def open(c) do
    p = FurnishingSurface.ordinary_proposal(c)
    cmd(c, "surface_open", %{"token" => FurnishingSurface.token(c, p)})
  end

  def source(c, name, t, draft) do
    {:ok, f} = RoomingFashion.frame(c, "personal", name)
    digest = FurnishingSurface.digest(FurnishingSurface.read(draft)["text"])

    saved =
      Enum.reduce(~w(one two), %{}, fn office, prior ->
        params = %{
          "action" => "save",
          "frame" => f["identity"],
          "expected" => prior["revision"] || 0,
          "digest" => digest,
          "locality" => office
        }

        {:ok, updated} =
          RoomingFashion.change(f, prior, draft, params, fn ["garden"],
                                                            %{"id" => ^name} = descriptor ->
            {:ok, descriptor}
          end)

        updated
      end)

    d = saved["two"]
    src = DirectedHarbor.source(f, if(t, do: "acquired", else: "saved"), d, t)
    {f, if(t, do: src, else: %{src | id: DirectedHarbor.seal({src.id, saved["twoOccurrence"]})})}
  end

  def run do
    first = ready("alpha") |> open()

    pending =
      first
      |> cmd("appoint_needle_from", %{"preceding" => 1})
      |> draft("alpha", "Later File · retained opening", 1)

    held = open(pending)
    b = ready("beta")
    t = TheatreStanding.current_turn(held)
    {fa, sa} = source(held, "alpha", t, pending)
    {fb, sb} = source(b, "beta", nil, b)
    {:ok, a} = ReceivedHailing.offer(true, sa, %{"start" => 1, "count" => 3}, fa, held)

    grant = %{
      "section" => ReceivedHailing.binding(a),
      "from" => a.frame,
      "toward" => fb["identity"],
      "binding" => "synthetic",
      "nonce" => "local"
    }

    true = sa.term == SameMaterialSource.read(held).binding.term
    true = fa["identity"] != fb["identity"] and sa.file != sb.file
    2 = t["index"]
    1 = t["succession"]["tunnel"]["openedAt"]
    collar = CollarRegistration.acquired(held["traversaling_purchase"]["turns"], t, "B")
    cloth = collar["cupToCollar"]["transported"]
    true = length(cloth) == 4
    nil = collar["valve"]["matchedAttachment"]

    {:error, _} =
      CardMotor.command(held, :ft, "reappoint_harbor_tail", %{
        "holding" => "personal",
        "material" => t["reciprocalSuccession"]["material"],
        "degrees" => "30"
      })

    ^cloth = RetainedFifth.read(held, t, "B").purchase["cloth"]
    candidate = HarborMouthing.candidate(held)
    material = candidate["material"]

    entry = %{
      "holding" => "personal",
      "material" => material,
      "turn" => 2,
      "textDigest" => candidate["digest"],
      "reference" => "fixture",
      "digest" => "synthetic"
    }

    appointed =
      cmd(held, "appoint_harbor_mouthing", %{"material" => material, "cabinet_entry" => entry})

    twist = cmd(appointed, "reappoint_harbor_tail", %{"material" => material, "degrees" => "30"})
    event = hd(twist["events"])["reading"]
    change = norm(sub(event["referenceDirection"], event["appointedDirection"]))
    true = change > 0.51
    ^t = TheatreStanding.current_turn(twist)
    ^cloth = RetainedFifth.read(twist, t, "B").purchase["cloth"]
    {:ok, ^a} = ReceivedHailing.offer(true, sa, %{"start" => 1, "count" => 3}, fa, twist)
    before = ReceivedHailing.prepare(a, sb, fb, b, grant)
    ^before = ReceivedHailing.prepare(a, sb, fb, b, grant)
    nil = ReceivedHailing.read(%{before | issuing: %{a | term: sb.term}}, grant)

    nil =
      ReceivedHailing.read(
        %{before | issuing: %{a | section: %{a.section | far: Enum.reverse(a.section.far)}}},
        grant
      )

    nil = ReceivedHailing.prepare(a, sb, fb, b, Map.put(grant, "toward", fa["identity"]))
    nil = ReceivedHailing.read(before, Map.put(grant, "binding", "other"))
    nil = ReceivedHailing.read(put_in(before, [:receiving, :turn], 1), grant)

    variants =
      for degrees <- [0, 30, 60, 90] do
        next = if degrees == 0, do: b, else: point(b, 0, degrees)
        true = RoomingFashion.draft_binding(next) == RoomingFashion.draft_binding(b)
        {:ok, ^fb} = RoomingFashion.frame(next, "personal", "beta")
        r = ReceivedHailing.prepare(a, sb, fb, next, grant)
        read = ReceivedHailing.read(r, grant)
        nil = read.mounted
        nil = read.receiving.acquired_tail
        0 = read.receiving.turn
        true = read.inverse < 1.0e-10
        true = read.receiving.screen == r.prepared_receiver.receiver.corners
        true = r.receiving.source == sb.id
        true = read.issuing_tail_in_b != nil

        if degrees > 0 do
          true = r.id != before.id
          nil = ReceivedHailing.read(%{before | receiving: r.receiving}, grant)
        end

        traces = read.receiving.traces
        ~w(through through beyond beyond) = Enum.map(traces, & &1.position)
        base = before.prepared_receiver
        center = base.receiver.origin
        ^center = r.prepared_receiver.receiver.origin
        delta = r.prepared_receiver.bearing.degrees - base.bearing.degrees

        rotated =
          Enum.map(base.receiver.corners, fn p ->
            add(center, RoomRibbon.rotate(sub(p, center), [0, 0, -1], delta * :math.pi() / 180))
          end)

        err =
          Enum.zip_with(rotated, read.receiving.screen, fn p, q -> norm(sub(p, q)) end)
          |> Enum.max()

        true = err < 1.0e-10
        true = norm(sub(read.issuing_tail_in_b, center)) < 1.0e-10

        true =
          Enum.all?(Enum.take(traces, 2), fn tr ->
            tr.hit.inside and tr.hit.parameter > 0 and tr.hit.parameter < 1
          end)

        true = Enum.all?(Enum.drop(traces, 2), fn tr -> tr.hit.parameter < 0 end)

        if degrees == 0 do
          true = abs(r.purchase.area - 16) < 1.0e-10
        else
          "line" = r.purchase.kind
          [p, q] = read.receiving.purchase
          true = norm(sub(sub(q, p), [0, 0, if(delta > 0, do: -4, else: 4)])) < 1.0e-10
        end

        gaps =
          Enum.map(cloth, fn p -> dot(sub(center, p), r.prepared_receiver.bearing.normal) end)

        true = Enum.min(gaps) > 0
        nil = read.receiving_gap
        nil = read.receiving.perpendicular

        %{
          input: degrees,
          registration: r.id,
          screen: read.receiving.screen,
          section: read.receiving.section,
          bearing: r.prepared_receiver.bearing,
          corner_residual: err,
          delta: delta,
          cloth_plane_distances: gaps,
          common_boundary: read.receiving.purchase,
          kind: r.purchase.kind,
          area: r.purchase.area,
          inverse: read.inverse,
          traces: traces,
          tail: read.issuing_tail_in_b,
          mounted: read.mounted
        }
      end

    result = %{
      variants: variants,
      cloth_in_B: cloth,
      opening: 1,
      current: 2,
      material: material,
      issuer_term: sa.term,
      receiver_term: sb.term,
      receiver_frame: fb["identity"],
      issuer_frame: fa["identity"],
      section: a.section.bounds,
      twist_direction_change: change,
      controls: [
        "premature twist refused",
        "foreign recipient refused",
        "grant, TURN, term, section order and substituted receiver refused"
      ],
      receiver_source: sb.id,
      offered_section: grant["section"],
      matched_attachment: collar["valve"]["matchedAttachment"]
    }

    File.write!(
      Path.rootname(__ENV__.file) <> ".json",
      Jason.encode!(result, pretty: true) <> "\n"
    )
  end
end

PivotXXV.run()
