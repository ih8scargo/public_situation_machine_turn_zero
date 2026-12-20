# Synthetic Hailing fixture from earline-workshop-fit.exs. Independent supporting-plane check below.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineBRecoveryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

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
  defp cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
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
    endpoints = Enum.flat_map(rec.receiving.traces, &[&1.from, &1.toward])
    assert rec.bounds == [3, 9]
    assert length(endpoints) == 8 and length(rec.receiving.section) == 4
    alias PublicSituationMachineTurnZero.Architecture.CardRelationings

    for chart <- ["A", "B"] do
      to_chart = fn v -> if chart == "A", do: CardRelationings.native_point(v, "B"), else: v end
      lo = Enum.min(for v <- endpoints, do: hd(to_chart.(v)))
      hi = Enum.max(for v <- rec.receiving.section, do: hd(to_chart.(v)))
      assert_in_delta lo - hi, 0.241178470237, 1.0e-10

      stock = Enum.map(endpoints, to_chart)
      face = Enum.map(rec.receiving.section, to_chart)
      [x, _, y | _] = stock
      [_, p1, p2, _] = face

      for {a, b, c, d, reversed} <- [{x, y, p1, p2, false}, {y, x, p2, p1, true}] do
        # Minimize |a + t u - c - s v| by orthogonality on both segments.
        u = V.sub(b, a)
        v = V.sub(d, c)
        w = V.sub(a, c)
        uu = V.dot(u, u)
        vv = V.dot(v, v)
        uv = V.dot(u, v)
        det = uu * vv - uv * uv
        assert det > 0
        t = (uv * V.dot(v, w) - vv * V.dot(u, w)) / det
        s = (uu * V.dot(v, w) - uv * V.dot(u, w)) / det
        assert t > 0 and t < 1 and s > 0 and s < 1
        left = V.add(a, V.scale(u, t))
        right = V.add(c, V.scale(v, s))
        gap = V.sub(left, right)
        normal = V.unit(gap)
        # All vertices must be on the outer sides of these two planes.
        assert Enum.all?(stock, &(V.dot(V.sub(&1, left), normal) >= -1.0e-10))
        assert Enum.all?(face, &(V.dot(V.sub(&1, right), normal) <= 1.0e-10))
        assert_in_delta V.norm(gap), 0.633054612344, 1.0e-10
        IO.inspect({chart, reversed, t, s, V.norm(gap)})
      end
    end

    assert before == {cards(issuer.token), cards(visitor.token)}
  end
end
