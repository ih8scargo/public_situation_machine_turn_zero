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
    face = course.pinning.receiving_face
    assert face.xt_toward_yt.disposition == :parallel
    assert face.reverse_regarding.disposition == :parallel
    assert face.yt_toward_yt.disposition == :coplanar
    assert_in_delta hd(face.xt_toward_yt.signed_depths), -3.228035085, 1.0e-9
    gauge = course.gauge.road_comparison
    assert gauge["distinctContacts"] == 0
    assert_in_delta gauge["nearest"].residual, 0.756992307381, 1.0e-9
    assert course.receipt == nil and course.eligibility.custody == :held
    assert is_nil(course.pinning.fitted_opening)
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
    IO.inspect({chart, a, b, on_offer, on_receiver, V.norm(delta)})
  end

  [first, last] = rec.bounds
  gap = -Enum.max(Enum.map(signed, &elem(&1, 0))) * (last - first)
  assert_in_delta gap, rec.receiving_gap.distance, 1.0e-10
  assert rec.inverse < 1.0e-10
  refute rec.finite_receiving.through_selected_span
  refute rec.finite_receiving.common_forward_light
  IO.inspect({rec.bounds, signed, rec.receiving.perpendicular, gap, rec.inverse})
  assert rec.mounted == nil and rec.seam_accounts.material_receipt == nil
  assert rec.seam_accounts.new_occupancy == 0
  assert Enum.all?(rec.seam_accounts.seams, &is_nil(&1.accepted_interval))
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
  assert final.seam_accounts.occurrence == rec.seam_accounts.occurrence
  assert final.seam_accounts.material_receipt == nil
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
