# Isolated ExUnit inspection. Hailing setup adapted from earline-four-a-finite.exs lines 183–269. See companion Return.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineWorkshopFitTest do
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

  # Fixture helpers from SituationPathwayTest at 0cbc0da0, using SQL sandbox only.
  test "two separate elections in each direction with no compulsory receipt" do
    a = profile("earline-a")
    b = profile("earline-b")
    foreign = profile("earline-c")

    for {sender, recipient, label} <- [{a, b, "A to B"}, {b, a, "B to A"}] do
      save_source(sender.token, "Draft " <> label)
      stale = offer(sender.token, recipient.name)
      save_source(sender.token, "Elected " <> label)
      assert {:error, :unauthorized_pathway} = operate(recipient.token, "receive", stale)
      revoked = offer(sender.token, recipient.name)
      assert {:ok, %{revoked: true}} = operate(sender.token, "revoke", revoked)
      assert {:error, :unauthorized_pathway} = operate(recipient.token, "receive", revoked)
      before = cards(recipient.token)

      read = fn ->
        Grounding.situation_pathway(
          recipient.token,
          "personal",
          guard(recipient.token),
          "read",
          %{}
        )
      end

      assert {:ok, %{receipts: []}} = read.()
      invite = offer(sender.token, recipient.name)
      assert {:error, :unauthorized_pathway} = operate(recipient.token, "receive", "unsigned")

      assert {:error, :unauthorized_pathway} =
               Grounding.situation_pathway(
                 recipient.token,
                 "work",
                 guard(recipient.token),
                 "receive",
                 %{"invitation" => invite}
               )

      assert {:ok, %{receipts: []}} = read.()
      assert {:error, :unauthorized_pathway} = operate(foreign.token, "receive", invite)
      assert {:error, :unauthorized_pathway} = operate(sender.token, "receive", invite)
      assert {:ok, %{received: receipt}} = operate(recipient.token, "receive", invite)
      assert receipt["text"] == "Elected " <> label
      assert receipt["from"] != receipt["toward"]
      assert {:ok, %{receipts: [^receipt]}} = read.()
      assert {:error, :unauthorized_pathway} = operate(recipient.token, "receive", invite)
      assert cards(recipient.token) == before
    end
  end

  defp profile(role) do
    owner = Ecto.UUID.generate()
    name = role <> "-" <> String.slice(owner, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)

    if role in ["earline-a", "earline-b"] do
      for i <- 0..9 do
        assert {:ok, _} = card_event(owner, "card", %{"ordinal" => i})
        at = cards(owner)
        v = CardMotor.view(at, "A")

        assert v.card["returnTo"] == v.counterpart["id"] and
                 v.counterpart["returnTo"] == v.card["id"]

        assert {:ok, _} = card_event(owner, "regard", %{"delta" => 15})
        assert cards(owner)["views"] != at["views"]
        assert {:ok, _} = card_event(owner, "return", %{})
        returned = cards(owner)
        assert returned["views"] == at["views"] and returned["ordinal"] == i
        assert returned["piece"] == at["piece"] and returned["reservation"] == at["reservation"]
      end

      assert {:ok, _} = card_event(owner, "card", %{"ordinal" => 0})
    end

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

  @tag :tmp_dir
  test "independently elected Hailing compared with finite material receiving", %{tmp_dir: root} do
    app = :public_situation_machine_turn_zero
    db = Repo.config()[:database]
    assert String.starts_with?(db, "psm_thirtieth_restep_")
    File.chmod!(root, 0o700)

    env = %{
      "PSM_DEV_DATABASE" => db,
      "PSM_TEST_SYNTHETIC_RESTEP" => "1",
      "PSM_GROUNDWARD_CABINET_ROOT" => root,
      "PSM_HERE_FIXTURE" => Path.join(root, "here.json")
    }

    prior = Map.new(env, fn {k, _} -> {k, System.get_env(k)} end)
    old = Application.fetch_env(app, :private_machine)

    on_exit(fn ->
      for {k, v} <- prior, do: if(v, do: System.put_env(k, v), else: System.delete_env(k))

      case old do
        {:ok, value} -> Application.put_env(app, :private_machine, value)
        :error -> Application.delete_env(app, :private_machine)
      end
    end)

    System.put_env(env)
    Application.put_env(app, :private_machine, database: db, synthetic_restep: true)
    path = Path.expand("test/browser/gobbs_seated_wall_facing_fixture.exs")
    [setup, _] = String.split(File.read!(path), "\npathway = fn", parts: 2)
    {_, ctx} = Code.eval_string(setup, [], file: path)
    visitor = ctx[:visitor]
    issuer = ctx[:issuer]
    inv = ctx[:invitation]
    exchange = ctx[:exchange]
    metadata = fn -> exchange.(visitor, "metadata", %{"invitation" => inv}) end

    answer = fn action, ticket ->
      exchange.(visitor, "respond", %{"invitation" => inv, "answer" => action, "guard" => ticket})
    end

    assert {:ok, %{guard: old_guard, receipt: nil}} = metadata.()
    local = cards(visitor.token)
    expected = guard(visitor.token)
    view = Grounding.here_engaging(visitor.token, "personal", expected, "A")

    assert {:ok, _} =
             Grounding.card_event(
               visitor.token,
               :ft,
               "ordinary_square",
               %{
                 "index" => 3,
                 "bearing" => view.bearing.degrees,
                 "expected_standing" => expected,
                 "expected_sequence" => local["sequence"],
                 "expected_holding" => "personal"
               },
               local
             )

    assert {:ok, %{guard: ticket, review: review}} = metadata.()
    assert review.elected_facing
    assert {:error, _} = answer.("receive-hailing", old_guard)
    before = {cards(issuer.token), cards(visitor.token)}
    assert {:ok, %{receipt: rec}} = answer.("receive-hailing", ticket)
    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
    [p, q, _, s] = rec.receiving.section
    n = V.unit(V.cross(V.sub(q, p), V.sub(s, p)))
    parameter = fn x, y -> V.dot(n, V.sub(p, x)) / V.dot(n, V.sub(y, x)) end

    signed =
      for edge <- rec.receiving.traces do
        t = parameter.(edge.from, edge.toward)
        assert_in_delta t, edge.hit.parameter, 1.0e-10
        assert_in_delta t + parameter.(edge.toward, edge.from), 1, 1.0e-10
        assert t < 0 and edge.hit.inside
        {t, V.dot(n, V.sub(edge.from, p)), V.dot(n, V.sub(edge.toward, p))}
      end

    assert length(signed) == 4
    assert Enum.all?(signed, fn {_, x, y} -> x > 0 and y > 0 end)
    assert rec.receiving.perpendicular == nil
    endpoints = Enum.flat_map(rec.receiving.traces, &[&1.from, &1.toward])
    assert rec.bounds == [3, 9]
    assert length(endpoints) == 8 and length(rec.receiving.section) == 4
    alias PublicSituationMachineTurnZero.Architecture.CardRelationings

    for chart <- ["A", "B"] do
      to_chart = fn v -> if chart == "A", do: CardRelationings.native_point(v, "B"), else: v end
      lo = Enum.min(for v <- endpoints, do: hd(to_chart.(v)))
      hi = Enum.max(for v <- rec.receiving.section, do: hd(to_chart.(v)))
      assert_in_delta lo - hi, 0.241178470237, 1.0e-10
    end

    assert before == {cards(issuer.token), cards(visitor.token)}
  end

  test "original receipts distinguish Candidate B, adverse solids and unmounted gauge" do
    archive = fn path ->
      {data, 0} =
        System.cmd("git", ["show", "c771624ef150c2a0fb4b294bb47cfad6bd41ba64:docs/" <> path])

      Jason.decode!(data)
    end

    v = archive.("architecture/geometry/one-cubical-doorway-v13-verification.json")

    assert v["exact_swept_translation_legs"] == 17 and v["swept_intersections"] == 0 and
             v["Door_swing_intersections"] == 0

    assert Enum.all?(Map.values(v["R_U_before_interference"]))
    refute Enum.any?(Map.values(v["R_U_after_interference"]))
    co = archive.("architecture/geometry/co-building-verification-2026-11-15.json")
    assert co["acquisition_delta"] == 0 and co["wedge_trial_90_interference"]
    assert_in_delta co["wedge_reference_contact_area"], 0.028001428535, 1.0e-10
    floor = archive.("architecture/inspectioning/mixing-chamber-witness.json")["floor"]
    trial = floor["inlet_trial"]
    assert trial["source_section"]["station"] == 63
    assert trial["residual"] < 1.0e-9 and floor["ordered_jamb_residual"] < 1.0e-9
    assert_in_delta trial["centered_margin"], 0.24, 1.0e-9
    assert_in_delta trial["offset_plus_width_025_margin"], -0.01, 1.0e-9
    hands = archive.("visual-witnesses/rail-recovery/candidate-results.json")
    assert Enum.map(hands, & &1["hand"]) == [-1, 1]

    for h <- hands do
      assert h["letters"] == 25 and h["clearance"]["closed"] == false
      assert Enum.any?(h["collisions"], &(&1["a"] == "Square-Axle" and &1["b"] == "COB-stand"))
    end

    alias PublicSituationMachineTurnZero.Architecture.AtRestAxleSection
    coupon = AtRestAxleSection.read()

    assert coupon.stock["revision"] ==
             "8fafe992bf9f7abd76c28dc3227d74f3058b50c5cb57d2ab4bc588c503cdcc2a"

    assert_in_delta (coupon.bore - coupon.width) / 2,
                    v["paired_computers"]["axle_side_clearance"],
                    1.0e-10

    assert_in_delta coupon.bore / 2 - coupon.width / :math.sqrt(2), 0.015147186258, 1.0e-10
    [_, [_, top, _]] = coupon.stock["bounds"]
    phase = :math.atan2(0.5, 1.6)
    r = :math.sqrt(2.81)
    angle = fn height -> :math.acos((height - 0.4) / r) - phase end
    drift = fn t -> 1.6 * :math.sin(t) + 0.5 * :math.cos(t) - 0.5 end

    for {h, deg} <- [
          {1.75, 19.002632},
          {top, 53.853765},
          {0.16, 80.877413},
          {0.12, 82.261389},
          {0, 86.451081},
          {-0.1, 90}
        ] do
      assert_in_delta angle.(h) * 180 / :math.pi(), deg, 1.0e-6
    end

    # Concave drift throughout the interval. Endpoints bound both traversals below.
    lower = min(drift.(angle.(top)), drift.(:math.pi() / 2))
    assert_in_delta lower, 1.086946754, 1.0e-9
    assert lower > (coupon.bore - coupon.width) / 2
    IO.inspect({:first_exhaustion_degrees, (:math.asin(0.54 / r) - phase) * 180 / :math.pi()})
  end

  test "signed helical sample pose, inverse and Door custody" do
    alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, CardThreshold}
    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

    op =
      File.read!("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
      |> Jason.decode!()

    assert op["datum"]["seat"] == [3, 1, -3] and op["appointments"]["footingTurn"] == 0.125
    coil = op["assembly"]["coil"]
    [a, b, c] = Enum.at(coil, 96)
    assert norm(sub([a, b, c], [4.5, -1, -3])) < 1.0e-9

    for j <- 0..8 do
      actual = Enum.at(coil, 96 - 12 * j)

      for side <- ~w(A B) do
        chart = &CardRelationings.point(&1, side)
        axis = if side == "A", do: [0, 1, 0], else: [0, 0, -1]
        pivot = chart.([3, -1, -3])

        pose = fn p, n ->
          t = n * :math.pi() / 4
          d = sub(p, pivot)

          rot =
            add(
              scale(d, :math.cos(t)),
              add(
                scale(cross(axis, d), :math.sin(t)),
                scale(axis, dot(axis, d) * (1 - :math.cos(t)))
              )
            )

          add(add(pivot, rot), scale(axis, n / 8))
        end

        assert norm(sub(pose.(chart.([a, b, c]), j), chart.(actual))) < 1.0e-9
        assert norm(sub(pose.(chart.(actual), -j), chart.([a, b, c]))) < 1.0e-9

        if j < 8,
          do:
            assert(
              norm(sub(pose.(chart.(actual), 1), chart.(Enum.at(coil, 84 - 12 * j)))) < 1.0e-9
            )
      end

      if j < 8 do
        id = "ROOMING/" <> String.pad_leading("#{j + 1}", 2, "0")
        g = CardThreshold.gallery_rotation(id)
        assert g.regarding.eye == [3, 1.63, -3] and length(g.pockets) == 2
        assert length(InauguralComingAboard.pockets(id)) == if(j == 0, do: 2, else: 0)
        [p | _] = InauguralComingAboard.pockets(InauguralComingAboard.prepared())

        if j > 0,
          do:
            assert(
              {:error, _} =
                InauguralComingAboard.prospect(id, p["key"], [0, 0], ResponsiveApproach.initial())
            )

        assert {:error, _} =
                 InauguralComingAboard.prospect(
                   id,
                   p["key"],
                   [1, 1],
                   ResponsiveApproach.initial()
                 )
      end
    end
  end

  test "fixed rear support, moving leaf and independent offload port" do
    alias PublicSituationMachineTurnZero.Workshop.{
      OneCubicalDoorway,
      RoomFromHere,
      RoomToyBox,
      MaterialRibbon
    }

    m = RoomFromHere.model(RoomFromHere.new())
    piece = fn name -> Enum.find(m.pieces, &(&1.id == "doorway:" <> name)).source_geometry end
    bounds = fn name -> RoomToyBox.bounds(piece.(name)) end
    assert [_, [0, 2.98], _] = bounds.("table-supports")
    assert [_, [2.98, 3.02], _] = bounds.("table-outrigger")
    assert [_, [3.02, 4.02], _] = bounds.("cob")
    assert length(piece.("table-supports").cells) == 2
    leaf = piece.("stage-leaf")
    open = OneCubicalDoorway.leaf_pose(leaf, 90)
    back = OneCubicalDoorway.leaf_pose(open, -90)

    for {p, q} <- Enum.zip(leaf.vertices, back.vertices) do
      assert MaterialRibbon.norm(MaterialRibbon.sub(p, q)) < 1.0e-9
    end

    for {[x, y, z], p} <- Enum.zip(leaf.vertices, open.vertices) do
      assert MaterialRibbon.norm(MaterialRibbon.sub([3.65 + z + 4.78, y, -4.78 - (x - 3.65)], p)) <
               1.0e-9
    end

    refute piece.("receiving-side-port") == leaf
    refute piece.("stage-hinge") == piece.("cob-brace")
  end

  test "source address, camera, reference and material standing stay distinct" do
    dir =
      "docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering"

    script = ~S"""
    import {prepare,sources,cameraFor,pocket} from "./model.mjs"
    import {readFileSync} from "node:fs"
    import assert from "node:assert/strict"
    const inputs=Object.fromEntries(Object.entries(sources).map(([k,p])=>[k,JSON.parse(readFileSync("../../../../../../../"+p))]))
    const saved=JSON.stringify(inputs)
    const g=prepare(inputs)
    for(let j=0;j<8;j++){
     const a=g.byIndex.get(j), r=a.source
     const rise=p=>[p[0],p[1]+j/8,p[2]]
     assert.deepEqual(a.eye,rise(g.atlas.eye))
     assert.deepEqual(a.edge,rise(r.edge))
     assert.deepEqual(pocket(g,j).center,rise(r.first))
     assert.equal(a.sourceSample,96-12*j)
     assert.ok(Math.abs(a.cylinderRadians-j*Math.PI/4)<1e-12)
     cameraFor(g,j)
    }
    assert.equal(JSON.stringify(inputs),saved)
    """

    {out, code} =
      System.cmd("node", ["--input-type=module", "-e", script], cd: dir, stderr_to_stdout: true)

    assert code == 0, out
  end
end
