# Compare the exact Office trees with shared assertions and explicit schema checks.
test "owner-local result collision after Pathway receipt", _ do
  a = profile("four-a")
  b = profile("four-b")
  c = profile("unrelated")

  for p <- [a, b] do
    assert {:ok, _} = card_event(p.token, "ordinary_aboard", %{})
    local = cards(p.token)
    binding = InauguralComingAboard.successor_candidate(local)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        local,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             card_event(p.token, "inaugural_successor", %{
               "lock" => lock,
               "face" => "A",
               "expected_sequence" => local["sequence"],
               "expected_holding" => "personal"
             })
  end

  save_source(a.token, "Furnish Garden Meter values at or above 6")
  save_source(b.token, "Visitor local course")

  state = fn p ->
    {:ok, s} = Grounding.read(p.token)
    s
  end

  run = fn p, action, data ->
    Grounding.command(
      p.token,
      :ft,
      Map.merge(data, %{"expected" => state.(p)["revision"], "action" => action})
    )
  end

  tick = fn n ->
    for i <- 1..n do
      assert :ok = Grounding.run_due(DateTime.add(DateTime.utc_now(), 5 + i * 2, :second))
    end
  end

  opening = fn p, chart -> Grounding.here_engaging(p.token, "personal", guard(p.token), chart) end
  before = cards(b.token)
  initial = opening.(b, "A")
  inv = offer(a.token, b.name)
  assert {:ok, %{received: receipt}} = operate(b.token, "receive", inv)
  assert before == cards(b.token)
  assert is_nil(initial.receiving_course)
  assert initial == opening.(b, "A")

  assert {:ok, _} =
           Grounding.card_event(
             b.token,
             :ft,
             "ordinary_square",
             %{
               "index" => 3,
               "bearing" => initial.bearing.degrees,
               "expected_standing" => guard(b.token),
               "expected_sequence" => before["sequence"],
               "expected_holding" => "personal"
             },
             before
           )

  for chart <- ["A", "B"] do
    view = opening.(b, chart)
    assert view.frame == receipt["toward"]
    course = view.receiving_course

    if Map.has_key?(course, :pinning) do
      face = course.pinning.receiving_face
      assert face.xt_toward_yt.disposition == :parallel
      assert face.reverse_regarding.disposition == :parallel
      assert face.yt_toward_yt.disposition == :coplanar
      assert_in_delta hd(face.xt_toward_yt.signed_depths), -3.228035085, 1.0e-9
      assert course.eligibility.custody == :held
      assert is_nil(course.pinning.fitted_opening)
    end

    gauge = course.gauge.road_comparison
    assert gauge["distinctContacts"] == 0
    assert_in_delta gauge["nearest"].residual, 0.756992307381, 1.0e-9
    assert course.receipt == nil
    assert is_nil(course.gauge.realized_arrival)
    assert is_nil(view.material_receipt) and course.new_occupancy == 0
  end

  point = fn p, u ->
    run.(p, "appoint_reference", %{
      "pittoning" => state.(p)["pittoning"]["id"],
      "u" => u,
      "v" => "-0.10",
      "operativeFoot" => "right",
      "lanterning" => "Little ROUNDING Footing /24"
    })
  end

  for p <- [a, b] do
    assert {:ok, _} = run.(p, "navigate", %{"folder" => "garden"})

    assert {:ok, _} =
             run.(p, "appoint_pittoning", %{"file" => "garden-notes", "bearing" => "XT TOWARD YT"})

    assert {:ok, %{"referenceUsable" => true}} = point.(p, "0.18")
    assert {:ok, _} = run.(p, "navigate", %{"folder" => "plans"})
    assert {:ok, _} = run.(p, "appoint_fountain", %{"resource" => "garden-meter"})
    assert {:ok, _} = run.(p, "outgoing", %{"open" => true})
  end

  assert {:ok, _} = run.(a, "hold", %{"steps" => 2, "threshold" => 100})
  assert {:ok, _} = run.(b, "hold", %{"steps" => 4, "threshold" => 6})
  tick.(4)
  assert state.(a)["harbor"] == []
  [br, last] = state.(b)["harbor"]
  assert receipt["text"] == "Furnish Garden Meter values at or above 6"
  assert Enum.all?([br, last], &(&1["actualAcquisitionDelta"] == 0))
  first_ref = state.(b)["particularReference"]
  assert first_ref["pittoning"] == state.(b)["pittoning"]["id"]
  first_hold = state.(b)["holding"]
  b0 = standing(b)
  id = br["id"]
  regard = fn p, key -> run.(p, "regard_harbor", %{"receipt" => key}) end
  assert {:error, :receipt} = regard.(a, id)
  assert {:error, :receipt} = regard.(c, id)
  assert {:ok, _} = run.(a, "hold", %{"steps" => 1, "threshold" => 1})
  tick.(1)
  [ar] = state.(a)["harbor"]
  IO.inspect({ar["id"], ar["value"], id, br["value"], last["value"]})
  assert ar["resource"] == br["resource"]
  assert ar["id"] == id
  assert {ar["value"], br["value"], last["value"]} == {3, 7, 9}
  assert {:error, :receipt} = regard.(a, last["id"])
  assert {:ok, %{"alongside" => ^ar}} = regard.(a, id)

  assert {:error, :stale} =
           Grounding.command(b.token, :ft, %{
             "action" => "regard_harbor",
             "receipt" => id,
             "expected" => state.(b)["revision"] - 1
           })

  assert {:error, :unauthorized} =
           Grounding.command(a.token, :tf, %{
             "action" => "regard_harbor",
             "receipt" => id,
             "expected" => state.(a)["revision"]
           })

  assert {:ok, %{"alongside" => ^ar}} =
           run.(a, "regard_harbor", %{"receipt" => id, "value" => 99})

  assert standing(b) == b0

  for _ <- 1..2 do
    assert {:ok, %{"alongside" => ^br}} = regard.(b, id)
    assert state.(b)["harbor"] == [br, last]
  end

  assert {:ok, changed} = point.(b, "-0.25")
  assert first_ref in changed["earlierReferences"]
  assert changed["particularReference"] != first_ref
  assert changed["harbor"] == [br, last]
  assert {:ok, _} = run.(b, "hold", %{"steps" => 1, "threshold" => 0})
  tick.(1)
  assert {:ok, %{"alongside" => ^br, "harbor" => [^br, ^last, extra]} = recheck} = regard.(b, id)
  assert extra["value"] == 3
  assert first_hold in recheck["earlierHoldings"]

  assert {:error, :unauthorized_pathway} =
           Grounding.situation_pathway(b.token, "personal", guard(b.token), "read", %{})

  for folder <- ["garden", "personal"],
      do: assert({:ok, _} = run.(b, "navigate", %{"folder" => folder}))

  assert state.(b)["harbor"] == [br, last, extra]

  assert {:ok, %{receipts: [^receipt]}} =
           Grounding.situation_pathway(b.token, "personal", guard(b.token), "read", %{})
end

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
  [setup, _] = String.split(File.read!(path), ["\npathway = fn", "\nFile.write!("], parts: 2)
  # Separate the ordinary hold from the synthetic positive at the same lock.
  marker = "{:ok, lock} = AtRestRestep.lock(issuer.token, cards.(issuer), holding)"
  assert String.contains?(setup, marker)

  control = """
  machine = Application.fetch_env!(:public_situation_machine_turn_zero,:private_machine)
  Application.put_env(:public_situation_machine_turn_zero,:private_machine,Keyword.put(machine,:synthetic_restep,false))
  old_cards = cards.(issuer)
  {:error, "Consequential RE-STEPPING is HELD" <> _} = AtRestRestep.sweep(issuer.token,old_cards,holding,lock,%{"token"=>lock.token,"face"=>"A","from"=>[300,0],"toward"=>[300,54]})
  ^old_cards = cards.(issuer)
  Application.put_env(:public_situation_machine_turn_zero,:private_machine,machine)
  """

  setup = String.replace(setup, marker, marker <> "\n" <> control)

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

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    Computatorium,
    FurnishingSurface,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vec
  proposal = FurnishingSurface.ordinary_proposal(local)
  ref = Computatorium.reference()
  zero = Bearingings.zeroeth("B")

  for {k, side} <- [{0, "from"}, {1, "from"}, {-3, "toward"}] do
    pose = %{ResponsiveApproach.initial() | bar_scan: k, curvature_lock: side}
    curve = TransverseRegarding.locked_curve(ref, pose, proposal, "B")
    other = TransverseRegarding.locked_curve(ref, pose, proposal, "A")
    assert curve.returning == Enum.reverse(curve.approaching)
    assert curve.degrees == 9 * k
    assert_in_delta curve.road.unscrolled, curve.road.source_length * abs(k) / 5, 1.0e-10
    assert Bearingings.zeroeth("B") == zero
    assert curve.pinning == proposal["pinning"]

    assert Enum.zip(curve.approaching, other.approaching)
           |> Enum.all?(fn {b, a} ->
             Vec.norm(
               Vec.sub(
                 PublicSituationMachineTurnZero.Architecture.CardRelationings.native_point(
                   b,
                   "B"
                 ),
                 a
               )
             ) < 1.0e-10
           end)

    IO.inspect({:station, k, curve.held, curve.road.source_length, curve.road.unscrolled})
  end

  assert cards(visitor.token) == local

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
  # Closest pair on the two finite rims. Test the supporting planes against
  # every vertex, so the bound also applies to their convex hulls.
  alias PublicSituationMachineTurnZero.Architecture.CardRelationings
  endpoints = Enum.flat_map(rec.receiving.traces, &[&1.from, &1.toward])

  for {chart, transform} <- [
        {"B", &Function.identity/1},
        {"A", &CardRelationings.native_point(&1, "B")}
      ] do
    vertices = Enum.map(endpoints, transform)
    face = Enum.map(rec.receiving.section, transform)
    [x, _, y | _] = vertices
    [_, z, w, _] = face
    u = V.sub(y, x)
    v = V.sub(w, z)
    d = V.sub(z, x)
    normal = V.cross(u, v)
    denom = V.dot(normal, normal)
    assert denom > 1.0e-10
    a = V.dot(V.cross(d, v), normal) / denom
    b = V.dot(V.cross(d, u), normal) / denom
    assert a > 0 and a < 1 and b > 0 and b < 1
    on_offer = V.add(x, V.scale(u, a))
    on_receiver = V.add(z, V.scale(v, b))
    delta = V.sub(on_offer, on_receiver)
    axis = V.unit(delta)
    assert abs(V.dot(axis, u)) < 1.0e-10
    assert abs(V.dot(axis, v)) < 1.0e-10
    assert Enum.all?(vertices, fn vertex -> V.dot(axis, V.sub(vertex, on_offer)) >= -1.0e-10 end)
    assert Enum.all?(face, fn corner -> V.dot(axis, V.sub(corner, on_receiver)) <= 1.0e-10 end)
    assert_in_delta V.norm(delta), 0.633054612344, 1.0e-10

    if path = System.get_env("EARLINE_SIGNED_PLATE") do
      panels =
        Regex.scan(~r/<polyline points="([^"]+)"/, File.read!(path), capture: :all_but_first)
        |> Enum.map(fn [line] ->
          String.split(line, [",", " "]) |> Enum.map(&String.to_float/1)
        end)
        |> Enum.chunk_every(9)

      assert length(panels) == 3
      traces = Enum.chunk_every(vertices, 2)
      near = Enum.map(traces, &hd/1)
      far = Enum.map(traces, &List.last/1)
      [start, stop] = Enum.at(traces, 1)
      t = elem(Enum.at(signed, 1), 0)
      back = V.add(start, V.scale(V.sub(stop, start), t))
      outlines = for rim <- [face, near, far], do: rim ++ [hd(rim)]
      paths = outlines ++ traces ++ [[back, start], [on_offer, on_receiver]]

      views =
        if chart == "B" do
          [
            {0, fn [x, y, _] -> [35 * x - 111, 377 - 35 * y] end},
            {1, fn [x, _, z] -> [35 * x + 442, 324.5 + 35 * z] end}
          ]
        else
          [{2, fn [x, _, z] -> [35 * x - 6, 545.5 - 35 * z] end}]
        end

      for {index, project} <- views do
        panel = Enum.at(panels, index)
        assert length(panel) == length(paths)

        for {printed, points} <- Enum.zip(panel, paths) do
          expected = Enum.flat_map(points, project)
          assert length(printed) == length(expected)

          for {actual, value} <- Enum.zip(printed, expected),
              do: assert_in_delta(actual, value, 0.000501)
        end
      end
    end

    IO.inspect({chart, a, b, on_offer, on_receiver, V.norm(delta)})
  end

  [first, last] = rec.bounds
  gap = -Enum.max(Enum.map(signed, &elem(&1, 0))) * (last - first)
  assert_in_delta gap, rec.receiving_gap.distance, 1.0e-10
  assert rec.inverse < 1.0e-10
  refute rec.optical_course.same_forward_address
  assert rec.mounted == nil
  assert rec.reseating.receiving.facing.receipt == nil
  assert rec.receiving.turn == 0
  assert rec.issuing.turn > 0
  IO.inspect({rec.bounds, signed, gap, rec.inverse, Map.has_key?(rec, :seam_accounts)})

  if Map.has_key?(rec, :seam_accounts) do
    refute rec.finite_receiving.through_selected_span
    refute rec.finite_receiving.common_forward_light
    IO.inspect({rec.bounds, signed, rec.receiving.perpendicular, gap, rec.inverse})
    assert rec.mounted == nil and rec.seam_accounts.material_receipt == nil
    assert rec.seam_accounts.new_occupancy == 0
    assert Enum.all?(rec.seam_accounts.seams, &is_nil(&1.accepted_interval))
  end

  assert {:ok, %{receipt: ^rec, guard: next}} = metadata.()
  assert {:error, _} = answer.("receive-hailing", next)
  # Keep the same Hailing live while B elects a distinct local Holding.
  sender = fn who -> exchange.(who, "outcome", %{"invitation" => inv}) end
  assert {:ok, %{outcome: "unreturned", hailingReceived: true} = accepted} = sender.(issuer)
  origin_before = standing(issuer)

  command = fn who, action, fields ->
    {:ok, current} = Grounding.read(who.token)

    Grounding.command(
      who.token,
      :ft,
      Map.merge(fields, %{"action" => action, "expected" => current["revision"]})
    )
  end

  for folder <- ["garden", "plans"],
      do: assert({:ok, _} = command.(visitor, "navigate", %{"folder" => folder}))

  assert {:ok, _} = command.(visitor, "appoint_fountain", %{"resource" => "garden-meter"})
  assert {:ok, _} = command.(visitor, "outgoing", %{"open" => true})
  assert {:ok, _} = command.(visitor, "hold", %{"steps" => 3, "threshold" => 6})

  for i <- 1..3,
      do: assert(:ok = Grounding.run_due(DateTime.add(DateTime.utc_now(), 5 + i * 2, :second)))

  assert {:ok, %{"harbor" => [%{"value" => 7} = result]}} = Grounding.read(visitor.token)

  assert {:ok, %{"alongside" => ^result}} =
           command.(visitor, "regard_harbor", %{"receipt" => result["id"]})

  assert {:error, :receipt} = command.(issuer, "regard_harbor", %{"receipt" => result["id"]})

  for folder <- ["garden", "personal"],
      do: assert({:ok, _} = command.(visitor, "navigate", %{"folder" => folder}))

  assert standing(issuer) == origin_before
  assert {:ok, ^accepted} = sender.(issuer)
  assert {:ok, %{receipt: ^rec, guard: current_guard}} = metadata.()
  assert {:ok, %{response: "returned"}} = answer.("returned", current_guard)
  assert {:ok, %{"harbor" => [^result]}} = Grounding.read(visitor.token)
  assert {:ok, %{receipt: final}} = metadata.()
  assert final.registration == rec.registration

  if Map.has_key?(rec, :seam_accounts) do
    assert final.seam_accounts.occurrence == rec.seam_accounts.occurrence
    assert final.seam_accounts.material_receipt == nil
  end

  old_rows = {standing(issuer), standing(visitor)}
  assert {:ok, %{outcome: "returned", hailingReceived: true} = status} = sender.(issuer)
  assert {:ok, ^status} = sender.(issuer)

  assert status == %{
           accepted
           | outcome: "returned",
             outgoing: %{accepted.outgoing | response: "returned"}
         }

  assert {:error, :receipt} =
           command.(issuer, "regard_harbor", %{"receipt" => result["id"], "value" => 99})

  assert {:ok, %{"harbor" => [^result]}} = Grounding.read(visitor.token)
  assert {:error, _} = sender.(visitor)
  assert {:error, _} = sender.(ctx[:foreign])
  IO.inspect(Map.keys(status))
  refute Map.has_key?(status, :receipt)
  assert {standing(issuer), standing(visitor)} == old_rows
  assert before == {cards(issuer.token), cards(visitor.token)}
end

if Code.ensure_loaded?(PublicSituationMachineTurnZero.Grounding.FourAReturn) do
  test "two equal local addresses, distinct owner results and grant histories" do
    a = profile("ear-a")
    b = profile("ear-b")
    c = profile("ear-other")

    state = fn p ->
      {:ok, s} = Grounding.read(p.token)
      s
    end

    command_local = fn p, op, fields ->
      assert {:ok, s} =
               Grounding.command(
                 p.token,
                 :ft,
                 Map.merge(fields, %{"action" => op, "expected" => state.(p)["revision"]})
               )

      s
    end

    call = fn p, op, fields ->
      Grounding.situation_pathway(p.token, "personal", guard(p.token), op, fields)
    end

    tick = fn n ->
      for i <- 1..n,
          do:
            assert(:ok = Grounding.run_due(DateTime.add(DateTime.utc_now(), 5 + 2 * i, :second)))
    end

    for p <- [a, b] do
      save_source(p.token, "Same authored exercise")
      command_local.(p, "navigate", %{"folder" => "garden"})

      pit =
        command_local.(p, "appoint_pittoning", %{
          "file" => "garden-notes",
          "bearing" => "XT TOWARD YT"
        })["pittoning"]

      command_local.(p, "appoint_reference", %{
        "pittoning" => pit["id"],
        "u" => "0.18",
        "v" => "-0.10",
        "operativeFoot" => "right",
        "lanterning" => "Little ROUNDING Footing /24"
      })

      command_local.(p, "navigate", %{"folder" => "plans"})
      command_local.(p, "appoint_fountain", %{"resource" => "garden-meter"})
      command_local.(p, "outgoing", %{"open" => true})

      for folder <- ["garden", "personal"],
          do: command_local.(p, "navigate", %{"folder" => folder})
    end

    original = {cards(a.token), cards(b.token)}

    issue = fn p, q, k ->
      request = %{
        "purpose" => "situation-pathway",
        "pupil" => q.name,
        "condition" => %{"resource" => "garden-meter", "threshold" => k}
      }

      assert {:ok, %{prepared: preview}} = call.(p, "preview", request)
      assert preview.condition["threshold"] == k
      bad = put_in(preview, [:condition, "threshold"], k + 1)
      assert {:error, _} = call.(p, "offer", Map.put(request, "prepared", bad))
      assert {:ok, %{invitation: inv}} = call.(p, "offer", Map.put(request, "prepared", preview))
      assert {:error, _} = operate(c.token, "receive", inv)
      assert {:ok, %{received: accepted}} = operate(q.token, "receive", inv)
      assert accepted["condition"] == preview.condition
      assert accepted["file"] == preview.derivative["file"]
      assert accepted["digest"] == preview.derivative["digest"]
      accepted
    end

    # Restart A after two withheld turns so read/3 denotes a different input.
    command_local.(a, "hold", %{"steps" => 2, "threshold" => 100})
    tick.(2)
    first = issue.(a, b, 6)
    repeat = issue.(a, b, 6)
    reverse = issue.(b, a, 0)
    assert first["condition"] == repeat["condition"]
    refute first["id"] == repeat["id"]
    refute first["condition"]["revision"] == reverse["condition"]["revision"]

    for {visitor, receipt, n} <- [{b, first, 4}, {a, reverse, 1}] do
      election = %{"occurrence" => receipt["id"], "steps" => n}
      assert {:error, _} = call.(c, "four-a-elect", election)
      assert {:ok, _} = call.(visitor, "four-a-elect", election)
      assert {:error, _} = call.(visitor, "four-a-elect", election)
    end

    tick.(4)
    [three] = state.(a)["harbor"]
    [seven, nine] = state.(b)["harbor"]
    assert three["id"] == seven["id"] and three["resource"] == seven["resource"]
    assert {three["value"], seven["value"], nine["value"]} == {3, 7, 9}

    assert Enum.map(state.(b)["holding"]["trace"], & &1["decision"]) ==
             ~w(condition-withheld condition-withheld furnished furnished)

    snapshot = fn -> {standing(a), standing(b), standing(c)} end

    returned =
      for {owner, reader, receipt, entry} <- [{b, a, first, seven}, {a, b, reverse, three}] do
        binding = entry["fourA"]
        assert binding["occurrence"] == receipt["id"]
        assert binding["condition"] == receipt["condition"]

        assert binding["pinning"] ==
                 Map.take(state.(owner)["particularReference"], ~w(id revision pittoning))

        assert entry["input"]["turn"] == entry["output"]["turn"]
        assert entry["actualAcquisitionDelta"] == 0
        assert is_binary(entry["resource"]["revision"])
        select = %{"pupil" => reader.name, "occurrence" => receipt["id"], "result" => entry["id"]}
        prior = snapshot.()
        assert {:error, _} = call.(owner, "four-a-furnish", %{select | "pupil" => c.name})

        assert {:error, _} =
                 call.(owner, "four-a-furnish", %{select | "occurrence" => repeat["id"]})

        assert prior == snapshot.()
        assert {:ok, %{result: id}} = call.(owner, "four-a-furnish", select)
        stale = guard(reader.token)
        command_local.(reader, "ground", %{"scope" => "personal"})
        saved = snapshot.()

        assert {:error, _} =
                 Grounding.situation_pathway(reader.token, "personal", stale, "four-a-read", %{
                   "id" => id
                 })

        for wrong <- [c, owner],
            do: assert({:error, _} = call.(wrong, "four-a-read", %{"id" => id}))

        assert {:ok, %{four_a: result}} = call.(reader, "four-a-read", %{"id" => id})

        assert result == %{
                 "id" => id,
                 "occurrence" => receipt["id"],
                 "from" => receipt["toward"],
                 "toward" => receipt["from"],
                 "conditionRevision" => receipt["condition"]["revision"],
                 "sourceRevision" => receipt["file"]["revision"],
                 "term" => receipt["digest"],
                 "result" => Map.take(entry["output"], ~w(turn value unit))
               }

        assert {:ok, %{four_a: ^result}} =
                 call.(reader, "four-a-read", %{"id" => id, "value" => 99})

        assert {:error, _} = call.(owner, "four-a-furnish", %{select | "result" => nine["id"]})
        assert saved == snapshot.()
        result
      end

    [x, y] = returned
    refute x["id"] == y["id"]
    assert [seven, nine] == state.(b)["harbor"]
    assert [three] == state.(a)["harbor"]
    assert original == {cards(a.token), cards(b.token)}
    # Accepted but not yet elected. Cancelling the Holding before evaluation leaves no grant.
    assert {:ok, _} = call.(b, "four-a-elect", %{"occurrence" => repeat["id"], "steps" => 4})
    command_local.(b, "cancel_holding", %{})
    tick.(4)
    assert state.(b)["holding"]["status"] == "withdrawn"
    assert state.(b)["harbor"] == [seven, nine]
    assert {:ok, %{four_a: ^x}} = call.(a, "four-a-read", %{"id" => x["id"]})
    save_source(a.token, "Replacement exercise")
    # A fresh condition with identical title but different terms must not
    # inherit either the old election or the local unbound threshold.
    fresh = issue.(a, b, 6)
    refute fresh["condition"]["revision"] == first["condition"]["revision"]

    assert {:ok, _} =
             call.(b, "four-a-elect", %{
               "occurrence" => fresh["id"],
               "steps" => 4,
               "threshold" => 0
             })

    assert state.(b)["holding"]["threshold"] == 6
    tick.(4)
    [^seven, ^nine, late, _] = state.(b)["harbor"]
    assert late["value"] == 7
    assert late["fourA"]["occurrence"] == fresh["id"]
    assert {:ok, %{four_a_results: [^x]}} = call.(a, "read", %{})
    refuse = %{"pupil" => a.name, "occurrence" => fresh["id"], "result" => late["id"]}
    previous = guard(b.token)
    point = state.(b)["pittoning"]["id"]

    command_local.(b, "appoint_reference", %{
      "pittoning" => point,
      "u" => "-0.25",
      "v" => "-0.10",
      "operativeFoot" => "right",
      "lanterning" => "Little ROUNDING Footing /24"
    })

    frozen = snapshot.()

    assert {:error, _} =
             Grounding.situation_pathway(b.token, "personal", previous, "four-a-furnish", refuse)

    assert {:error, _} = call.(b, "four-a-furnish", refuse)
    assert {:ok, %{four_a: ^x}} = call.(a, "four-a-read", %{"id" => x["id"]})
    assert frozen == snapshot.()
    assert {:ok, %{four_a: ^x}} = call.(a, "four-a-read", %{"id" => x["id"]})
  end
end

test "signed Screen control and historical cut arithmetic remain separate" do
  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, FurnishingSurface}
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
  screen = FurnishingSurface.geometry(1)
  assert_in_delta screen.pivot, 45, 1.0e-10
  b = Enum.map(screen.pivot_upper, &CardRelationings.point(&1, "B"))
  IO.inspect({:screen, b})

  for point <- b do
    assert V.norm(
             V.sub(CardRelationings.point(CardRelationings.native_point(point, "B"), "B"), point)
           ) < 1.0e-10
  end

  # Signed distances from the archived cuts in Bill's TENTH report.
  assert_in_delta 8.534454429 - 8, 0.534454429, 1.0e-10
  assert_in_delta -2 - Enum.max([-3.341590191, -2.273857317]), 0.273857317, 1.0e-10
  # Retained detached marker and half-turn about +X through Y=3.03.
  for {angle, margin} <- [{0, 0.008}, {180, -0.016}] do
    y =
      3.03 + 0.012 * :math.cos(angle * :math.pi() / 180) +
        0.012 * :math.sin(angle * :math.pi() / 180)

    assert_in_delta y - 0.014 - 3.02, margin, 1.0e-10
  end
end
