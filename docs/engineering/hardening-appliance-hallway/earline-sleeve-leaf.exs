# Isolated ExUnit inspection. Hailing setup adapted from earline-four-a-finite.exs lines 183–250. See companion Return.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineSleeveTest do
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
    assert rec.bounds == [3, 9]
    assert rec.issuing.turn == 1 and rec.receiving.turn == 0
    assert rec.receiving.phase.carried == nil
    assert is_nil(rec.mounted) and is_nil(rec.finite_receiving.mounted_width)
    assert rec.seam_accounts.new_occupancy == 0 and is_nil(rec.seam_accounts.material_receipt)
    assert Enum.all?(rec.seam_accounts.seams, &is_nil(&1.accepted_interval))
    assert {:ok, %{receipt: ^rec, guard: next}} = metadata.()
    assert {:error, _} = answer.("receive-hailing", next)
    sender = fn who -> exchange.(who, "outcome", %{"invitation" => inv}) end
    assert {:ok, %{outcome: "unreturned", hailingReceived: true} = accepted} = sender.(issuer)
    for who <- [visitor, ctx[:foreign]], do: assert({:error, _} = sender.(who))

    for who <- [issuer, ctx[:foreign]],
        do:
          assert(
            {:error, _} =
              exchange.(who, "respond", %{
                "invitation" => inv,
                "answer" => "returned",
                "guard" => next
              })
          )

    assert {:ok, ^accepted} = sender.(issuer)
    assert {:ok, %{response: "returned"}} = answer.("returned", next)
    assert {:ok, %{receipt: final}} = metadata.()
    assert final.seam_accounts.occurrence == rec.seam_accounts.occurrence
    assert final.registration == rec.registration
    assert final.order == rec.order
    alias PublicSituationMachineTurnZero.Architecture.{ConstitutionalAlignment, TheatreStanding}
    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon
    w = rec.reseating.receiving.facing
    assert w.chart == "B" and w.bearing == 0 and w.pivot.degrees == 0
    assert_in_delta w.width, 4, 1.0e-9
    assert_in_delta w.receiver.width, w.wall.width, 1.0e-9
    assert w.through.order == ~w(ONE TWO)
    assert is_nil(w.through.aperture.through_along)
    assert is_nil(List.last(rec.seam_accounts.seams).finite_receiving)
    a = w.through.from
    b = w.through.toward

    for {face, [record]} <- [
          {w.wall, w.through.aperture.wall},
          {w.receiver, w.through.aperture.two}
        ] do
      [p, q, _, d] = face.corners
      n = cross(sub(q, p), sub(d, p))
      at = fn x, y -> dot(n, sub(p, x)) / dot(n, sub(y, x)) end
      t = at.(a, b)
      assert_in_delta t, record.parameter, 1.0e-9
      assert_in_delta t + at.(b, a), 1, 1.0e-9
      hit = add(a, scale(sub(b, a), t))
      assert norm(sub(hit, record.point)) < 1.0e-9

      for {edge, coord} <- Enum.zip([sub(q, p), sub(d, p)], record.uv),
          do: assert_in_delta(dot(sub(hit, p), unit(edge)), coord * norm(edge), 1.0e-9)
    end

    [entry] = w.through.aperture.wall
    [exit] = w.through.aperture.two
    assert entry.status == :outside_face and exit.status == :inside
    [u, v] = entry.uv
    assert_in_delta (u - 1) * w.width, 4 / 9, 1.0e-9
    assert_in_delta (v - 1) * w.wall.height, 0.53, 1.0e-9

    for side <- [rec.issuing, rec.receiving] do
      [front, rear] = side.seams.ninth_clearance.faces
      eye = side.seams.readings["eye"]
      light = side.seams.readings["light"]
      refute eye.origin == light.origin

      for {face, k} <- [{front, :front}, {rear, :rear}], ray <- [eye, light] do
        [p, q, _, s] = face
        n = cross(sub(q, p), sub(s, p))
        t = dot(n, sub(p, ray.origin)) / dot(n, ray.direction)
        assert_in_delta t, ray[k].t, 1.0e-9
        point = add(ray.origin, scale(ray.direction, t))

        for {e, uv} <- Enum.zip([sub(q, p), sub(s, p)], ray[k].uv),
            do: assert_in_delta(dot(sub(point, p), e) / dot(e, e), uv, 1.0e-9)
      end

      refute eye.front.inside or eye.rear.inside or light.front.forward
      assert light.front.departure and light.rear.forward
    end

    {author, receiver} = before
    turn = TheatreStanding.current_turn(author)
    assert turn["index"] == rec.issuing.turn
    assert is_nil(TheatreStanding.current_turn(receiver))
    collar = ConstitutionalAlignment.read(author, "A")["collar"]

    alias PublicSituationMachineTurnZero.Architecture.{
      SameMaterialSource,
      SameMaterialCourse,
      CardRelationings
    }

    %{binding: binding} = SameMaterialSource.read(author)
    assert binding.road["registration"] == turn["reciprocalSuccession"]["road"]["registration"]
    assert binding.term == turn["reciprocalSuccession"]["revision"]
    assert rec.issuing.provenance == rec.optical_approach.furnishing.provenance
    assert rec.receiving.provenance == rec.optical_approach.approaching.provenance
    assert rec.issuing.provenance != rec.receiving.provenance
    assert rec.seam_accounts.hailing_reference == rec.registration

    for side <- ~w(A B) do
      reading = SameMaterialCourse.read(author, side, binding.token, 4)
      assert is_nil(reading.sleeve) and is_nil(reading.directed.mounted)
      assert reading.binding.road == binding.road
    end

    [here, there] = collar["ytTowardYt"]
    assert norm(sub(sub(here, there), [0, -6, 0])) < 1.0e-9

    for side <- [rec.issuing, rec.receiving] do
      [x, y] = Enum.map([there, here], &CardRelationings.point(&1, side.chart))

      for [p, q, _, s] <- side.seams.ninth_clearance.faces do
        normal = unit(cross(sub(q, p), sub(s, p)))
        assert abs(dot(sub(y, x), normal)) < 1.0e-9
        assert abs(dot(sub(x, p), normal)) > 1.0e-6
      end
    end

    assert final.seam_accounts.actual_tail_pinning == nil
    assert is_nil(final.optical_approach.finite_following)

    IO.inspect(
      {collar["ytTowardYt"], turn["bearing"], turn["aperture"], w.wall.height,
       rec.issuing.seams.readings["eye"].front}
    )

    assert final.optical_approach == rec.optical_approach
    assert is_nil(final.seam_accounts.material_receipt)
    assert {:ok, status} = sender.(issuer)

    assert status == %{
             accepted
             | outcome: "returned",
               outgoing: %{accepted.outgoing | response: "returned"}
           }

    assert before == {cards(issuer.token), cards(visitor.token)}
  end

  test "isolate the native leaf by the actual workshop opening" do
    alias PublicSituationMachineTurnZero.Workshop.RoomFromHere, as: R

    step = fn s, op ->
      {:ok, t} = R.change(s, s.revision, {:doorway, op})
      t
    end

    placed = Enum.reduce([:trace, :select, :place], R.new(), &step.(&2, &1))
    opened = step.(placed, :open)
    parts = fn s -> Map.new(R.model(s).pieces, &{&1.id, &1}) end
    a = parts.(placed)
    b = parts.(opened)
    assert MapSet.new(Map.keys(a)) == MapSet.new(Map.keys(b))
    assert for({id, p} <- a, p.geometry != b[id].geometry, do: id) == ["doorway:stage-leaf"]

    for id <-
          ~w(doorway:table-outrigger doorway:table-supports doorway:inner-u doorway:cob-brace doorway:receiving-side-port doorway:corridor doorway:stage-hinge cb:square-axle) do
      assert Map.fetch!(a, id).geometry == Map.fetch!(b, id).geometry
    end

    leaf = "doorway:stage-leaf"
    assert a[leaf].source_geometry == b[leaf].source_geometry
    assert a[leaf].bearing.degrees == 0 and b[leaf].bearing.degrees == 90
    assert b[leaf].bearing.normal == [0, 0, -1]
    assert b[leaf].evidence.hinge == Map.take(a["doorway:stage-hinge"].evidence, [:axis, :origin])
    refute Map.has_key?(a, "doorway:receiving-sleeve")
  end
end
