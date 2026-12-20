# From served 9fb2c917 run MIX_ENV=test mix run --no-start with this script by absolute path.
defmodule ToesXXV do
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

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    AtRestOpening,
    VisitingTupleShip,
    AtRestOnOn,
    AtRestScene
  }

  def visit(cards, side) do
    v = VisitingTupleShip.regard(cards, side.chart, side.plane, side.seventh)

    rays =
      Map.new(v.rays, fn {key, row} ->
        {key,
         Map.take(row, [
           :origin,
           :direction,
           :retained,
           :aimed,
           :seventh,
           :openings,
           :through_perch,
           :through_seventh
         ])}
      end)

    glass = AtRestGlass.engagingmenting(cards, side.chart)
    nil = glass.mounted_e3_transform
    nil = glass.mounted_independent_receiver

    %{
      rays: rays,
      sacral: v.sacral,
      glass: glass.current,
      center: v.receiver_center,
      basis: v.receiver_basis
    }
  end

  def pair(draft) do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    {:ok, state} = AtRestOnOn.begin(draft, sources, "personal", 7)
    [left, right] = state.instrument.bar.endpoints

    for {l, r} <- [{0, 0}, {1, 1}, {1, -1}, {0, 1}] do
      contacts = [
        %{"id" => 11, "point" => left, "delta" => l},
        %{"id" => 22, "point" => right, "delta" => r}
      ]

      data = %{
        "source" => state.instrument.bar.source,
        "token" => state.token,
        "side" => "A",
        "contacts" => contacts
      }

      {:ok, ^state, %{pair: pair}} = AtRestOnOn.preview_pair(state, 7, draft, "personal", data)
      true = pair.common - pair.differential == l and pair.common + pair.differential == r

      %{
        left: l,
        right: r,
        common: pair.common,
        differential: pair.differential,
        corners: pair.corners,
        prior: pair.prior
      }
    end
  end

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
    |> choose(name)
    |> draft(name, name <> " selected lesson", 0)
  end

  def choose(c, "alpha"), do: point(c, 1, 0)

  def choose(c, "beta") do
    binding = InauguralComingAboard.successor_candidate(c)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        c,
        Map.merge(binding, %{"placement" => "from-within", "address" => [0, 0]})
      )

    cmd(c, "inaugural_successor", %{
      "face" => "A",
      "lock" => lock,
      "expected_sequence" => c["sequence"]
    })
    |> point(0, 0)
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

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    InscriptionResolution,
    RibbonSection,
    TerminalBearinging,
    AcquiredTail
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    RoomToyBox,
    TupleExcursionInheritance,
    JanusiteInheritance
  }

  alias PublicSituationMachineTurnZero.Architecture.{
    CagingPassage,
    AtRestStringing,
    AnchoredProjectioning
  }

  def historic do
    j = JanusiteInheritance.model(JanusiteInheritance.new())
    box = RoomToyBox.model(RoomToyBox.new())
    true = j.cob_course.points == j.source_line.points
    nil = j.inheritance.actual_landing
    nil = j.inheritance.next_xt_origin
    [] = j.inheritance.next_material_points
    true = j.inheritance.two_cursor == j.inheritance.yt_toward_yt.origin

    %{
      letters: Enum.map(j.letters, &Map.take(&1, [:letter, :id, :carriage, :toes])),
      inheritance: j.inheritance,
      source: j.source_line,
      tuple: TupleExcursionInheritance.model(box),
      reservations: AtRestFitment.reservations()
    }
  end

  def road(t) do
    r = t["reciprocalSuccession"]
    road = r["road"]

    letters =
      InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])

    cages = InscriptionResolution.cages(letters, road["fromFrame"]["basis"])
    25 = length(cages)
    true = hd(cages) == RibbonSection.section(road)
    true = hd(cages)["native"]["leadingToe"] == hd(r["headTail"]["carrier"]["nativeToes"])

    out =
      for c <- cages do
        for k <- ["native", "projection"], into: Map.take(c, ~w(index letter interval)) do
          {k, Map.take(c[k], ~w(from toward leadingToe trailingToe))}
        end
      end

    true = r["ribbonSection"]["roadRegistration"] == road["registration"]
    chart = AnchoredProjectioning.lettering_chart(road["path"], 0)

    [x, y | _] =
      InscriptionResolution.transport(road["path"], road["developed"], 2, chart)
      |> InscriptionResolution.cages(road["fromFrame"]["basis"])

    %{
      detached_chord: [x["projection"]["trailingToe"], y["projection"]["leadingToe"]],
      weight: road["projection"]["weight"],
      binding: r["ribbonSection"],
      arrows: r["twoArrows"]["tail"]["consequence"],
      identity: RibbonSection.identity(road),
      turn: t["index"],
      holding: t["ship"],
      material: r["material"],
      revision: r["revision"],
      first_xt: r["firstXt"],
      path: road["path"],
      developed: road["developed"],
      cages: out
    }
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
    before = ReceivedHailing.prepare(a, sb, fb, b, grant, sa)
    ^before = ReceivedHailing.prepare(a, sb, fb, b, grant, sa)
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
        r = ReceivedHailing.prepare(a, sb, fb, next, grant, sa)
        nil = AtRestOpening.read(sb, fb, next, 2, "B").wall_facing

        next =
          cmd(next, "ordinary_square", %{
            "index" => 3,
            "bearing" => FurnishingSurface.ordinary_proposal(next)["bearing"]
          })

        ^r = ReceivedHailing.prepare(a, sb, fb, next, grant, sa)
        nil = ReceivedHailing.read(r, grant)[:seam_accounts]
        opening = AtRestOpening.read(sb, fb, next, 2, "B")
        nil = opening.material_receipt

        meta =
          DirectedHarbor.metadata(sa, %{"start" => 1, "count" => 3, "bearing" => "provision"})

        r = ReceivedHailing.bind_reseating(r, opening, sa, meta)
        read = ReceivedHailing.read(r, grant)
        true = ReceivedHailing.preview(r).screen_reference == read.prepared_screen.reference
        nil = read.prepared_screen.visiting_pivot
        true = read.prepared_screen.receiver == r.prepared_receiver.receiver
        [1, 3] = read.prepared_screen.extent
        true = is_map(read.seam_accounts)
        true = read.seam_accounts.hailing_reference == r.id
        nil = read.seam_accounts.material_receipt
        nil = read.seam_accounts.actual_tail_pinning
        true = Enum.all?(read.seam_accounts.seams, &is_nil(&1.accepted_interval))

        true =
          read.finite_receiving.common_forward_light == if(degrees == 0, do: nil, else: false)

        nil = read.finite_receiving.mounted_width
        nil = read.reference_incidence.mounted_seventh
        nil = read.reference_bar.proposal.mounted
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
          screen_check: read.prepared_screen,
          visit: visit(next, r.receiving),
          ninth: opening.ninth,
          route: opening.route,
          receiving_cloth: read.reference_incidence.receiving_cloth.prepared,
          finite: read.finite_receiving,
          issuing_traces: read.issuing.traces,
          seam: read.seam_accounts,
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

    prior = TheatreStanding.current_turn(first)
    nil = TerminalBearinging.between("foreign", prior, t)
    nil = TerminalBearinging.between(t["ship"], t, prior)
    link = TerminalBearinging.read(held)
    nil = link.landing_receipt
    nil = link.mounted_terminal
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    ^link = AtRestStringing.read(held, sources, "personal").terminal_transport

    nil =
      TerminalBearinging.between(
        t["ship"],
        prior,
        put_in(t, ["reciprocalSuccession", "needles", "from"], nil)
      )

    nil =
      TerminalBearinging.between(
        t["ship"],
        prior,
        put_in(t, ["reciprocalSuccession", "ribbonSection", "revision"], "foreign")
      )

    # Separate 27-mark control, deliberately distinct from the offered fixture.
    other = draft(pending, "alpha", "ABCDEFGHIJKLMNO PQRSTUVWXYZ", 1) |> open()
    passage = CagingPassage.read(other, "A").authored
    27 = passage.count
    26 = length(passage.adjacency)
    nil = passage.mounted_stitches
    nil = CagingPassage.read(b, "B").authored
    true = AcquiredTail.intact?(held)

    before = AtRestStringing.read(pending, sources, "personal").section
    true = before.toes == t["reciprocalSuccession"]["headTail"]["carrier"]["nativeToes"]
    nil = AtRestStringing.read(held, sources, "personal").section

    archive =
      File.read!("docs/engineering/hardening-appliance-hallway/gobbs-27-26-25/verification.json")
      |> Jason.decode!()

    true = archive["authored_turn"]["toe_adjacencies"] == Enum.map(1..26, &[&1, &1 + 1])

    true =
      archive["authored_turn"]["bridges"] == Enum.map(passage.three_nines.bridges, & &1.addresses)

    wall =
      Enum.find(
        PublicSituationMachineTurnZero.Workshop.RailRecovery.apparatus(),
        &(&1.id == "RE-STEP-Wall-FOUR")
      )

    result = %{
      control27: passage,
      archived: Map.take(archive, ~w(candidate authored_turn projectioning_reference purchases)),
      wall: wall,
      pending: Map.take(before, [:registration, :interval, :toes, :cage]),
      files: [sa.file, sb.file],
      directions:
        Map.new(~w(A B), fn chart ->
          reg = CollarRegistration.acquired(held["traversaling_purchase"]["turns"], t, chart)
          {chart, Map.take(reg, ~w(openedAt xtToXt xtTowardYt ytTowardYt ytToXt))}
        end),
      history: historic(),
      roads: [road(prior), road(t)],
      link: TerminalBearinging.between(t["ship"], prior, t),
      local:
        Map.new(~w(A B), fn face ->
          c = AcquiredTail.course(held, t, face)
          {face, Map.take(c, [:purchase_from, :pin, :current, :same_registration, :same_path])}
        end),
      archive: AtRestGlass.engagingmenting(b, "B").archive,
      variants: variants,
      issuer: visit(held, a),
      paired: pair(pending),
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

ToesXXV.run()
