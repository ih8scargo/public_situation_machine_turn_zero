# Same-occurrence Hailing fixture adapted from Earline’s pinned moving-receiver replay.
defmodule PublicSituationMachineTurnZero.Grounding.GobbsAFirstWitness do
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
  test "A-first Road, distinct local Regardings and held TWELVE at the exact Hailing", %{
    tmp_dir: root
  } do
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

    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestGlass,
      FurnishingSurface,
      ProjectioningLaw,
      ResoundingReadiness,
      SameMaterialSource,
      TheatreStanding
    }

    {a, b} = before

    assert %{binding: %{turn: 1, road: %{"registration" => authored_road}}} =
             SameMaterialSource.read(a)

    assert TheatreStanding.current_turn(a)
           |> FurnishingSurface.acquired_road()
           |> Map.fetch!("registration") == authored_road

    assert rec.bounds == [3, 9] and rec.issuing.turn == 1 and rec.receiving.turn == 0

    assert rec.optical_approach.furnishing.provenance !=
             rec.optical_approach.approaching.provenance

    assert rec.optical_course.same_forward_address == false
    assert rec.optical_approach.finite_following == nil
    assert rec.mounted == nil

    bar = rec.reference_bar

    assert %{
             here_extent: 6,
             over_across_extent: 6,
             conjoint_extent: 12,
             junction: nil,
             mounted: nil
           } =
             bar.proposal

    assert bar.reference.chord == 6 and bar.reference.independent_partial_sources == nil
    assert_in_delta bar.center_relation.chord, 0, 1.0e-9
    assert_in_delta bar.center_relation.normal_dot, 0.629499959604, 1.0e-9
    assert bar.center_relation.bodily_180_degrees == nil
    assert bar.center_relation.inverse_residual < 1.0e-9
    assert bar.here.provenance != bar.over_across.provenance

    for owner <- [bar.here, bar.over_across] do
      assert owner.near.eye_to_other_center.inside == false
      assert owner.near.unit_corner_comparison.finite.inside
      assert_in_delta owner.near.unit_corner_comparison.extent, :math.sqrt(2), 1.0e-9
    end

    for {owner_cards, chart} <- [{a, "A"}, {b, "B"}] do
      assert %{mounted_e3_transform: nil, mounted_independent_receiver: nil} =
               AtRestGlass.engagingmenting(owner_cards, chart)

      assert %{
               degrees: 180,
               receiving_axis: nil,
               applied: false,
               signed_intermediate_handoff: nil,
               supported_cup: nil
             } =
               ResoundingReadiness.twist(owner_cards)
    end

    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

    assert %{
             authority: "37c049fd798ce9bf1016d5070f3accc5de9d3247",
             half_turn: %{
               degrees: 180,
               moving_axis: nil,
               intermediate_normal: nil,
               receiving_assent: nil
             }
           } = law

    assert length(law.catalogue.letters) == 25
    assert {:error, _} = ProjectioningLaw.require_integrated(law)

    for hand <- [-1, 1] do
      assert {:error, _} =
               ProjectioningLaw.horn_release(%{receiver: "prepared"}, %{
                 "receiver" => "prepared",
                 "ship" => "approaching",
                 "hand" => hand
               })
    end

    assert {:ok, %{guard: accepted_guard}} = metadata.()
    assert {:error, _} = answer.("receive-hailing", accepted_guard)
    assert {:ok, %{response: "returned"}} = answer.("returned", accepted_guard)
    assert {:ok, %{outcome: "returned", receipt: returned}} = metadata.()
    assert returned.registration == rec.registration
    assert returned.order == rec.order
    assert returned.optical_approach == rec.optical_approach
    assert returned.reseating.receiving.facing == rec.reseating.receiving.facing
    assert before == {cards(issuer.token), cards(visitor.token)}
  end

  test "receives A's historical Stage in order and transports its signed chart expression" do
    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestAxleSection,
      CardRelationings,
      ConjointReferenceBar,
      HelicalNext
    }

    alias PublicSituationMachineTurnZero.Workshop.{
      MaterialRibbon,
      OneCubicalDoorway,
      RoomFromHere,
      RoomRibbon
    }

    import MaterialRibbon, only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2]

    act = fn state, command ->
      {:ok, next} = RoomFromHere.change(state, state.revision, {:doorway, command})
      next
    end

    steps = [:trace, :select, :place, :open]

    [traced, selected, placed, open] =
      Enum.scan(steps, RoomFromHere.new(), &act.(&2, &1))

    assert Enum.map([traced, selected, placed, open], & &1.doorway.phase) ==
             ~w(traced selected placed open)

    closed_a = RoomFromHere.model(placed)
    opened_a = RoomFromHere.model(open)
    parts = Map.new(closed_a.pieces, &{&1.id, &1})
    opened_parts = Map.new(opened_a.pieces, &{&1.id, &1})

    assert Enum.filter(Map.keys(parts), &(parts[&1].geometry != opened_parts[&1].geometry)) ==
             ["doorway:stage-leaf"]

    hinge = parts["doorway:stage-hinge"].evidence
    assert hinge.origin == [3.65, 5.02, -4.78] and hinge.axis == [0, 1, 0]
    assert AtRestAxleSection.read().origin == [3, 0.12, -3]
    assert parts["doorway:stage-frame"].evidence.centre == [3.65, 5.02, -4.2]
    assert parts["doorway:receiving-side-port"].evidence.centre == [4.94, 5.02, -2.05]

    r = &CardRelationings.point(&1, "B")
    r_inverse = &CardRelationings.native_point(&1, "B")
    shift = r.([0, 0, 0])
    direction = fn vector -> sub(r.(vector), shift) end
    [x, y, z] = columns = Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], direction)
    determinant = dot(cross(x, y), z)
    assert_in_delta determinant, 1, 1.0e-10

    origin_b = r.(hinge.origin)
    axis_b = direction.(hinge.axis)
    assert axis_b == [0.0, 0.0, -1.0]
    leaf = parts["doorway:stage-leaf"].geometry
    near = fn left, right -> assert norm(sub(left, right)) < 1.0e-9 end

    b_open = fn point_b, degrees ->
      add(origin_b, RoomRibbon.rotate(sub(point_b, origin_b), axis_b, degrees * :math.pi() / 180))
    end

    conjugated = fn point_b, degrees ->
      local_a = r_inverse.(point_b)
      radius_a = sub(local_a, hinge.origin)

      pose_a =
        add(hinge.origin, RoomRibbon.rotate(radius_a, hinge.axis, degrees * :math.pi() / 180))

      r.(pose_a)
    end

    residuals =
      for angle <- [0, 45, 90], into: %{} do
        a_points = OneCubicalDoorway.leaf_pose(leaf, angle).vertices

        error =
          Enum.zip_with(leaf.vertices, a_points, fn point, a_after ->
            via_conjugation = point |> r.() |> r_inverse.()
            near.(via_conjugation, point)
            rotated = b_open.(r.(point), angle)
            near.(conjugated.(r.(point), angle), rotated)
            near.(b_open.(rotated, -angle), r.(point))
            norm(sub(rotated, r.(a_after)))
          end)
          |> Enum.max()

        assert error < 1.0e-9
        {angle, error}
      end

    normal = direction.([1, 0, 0])
    near.(RoomRibbon.rotate(normal, axis_b, :math.pi() / 2), direction.([0, 0, -1]))

    negative_hand = b_open.(r.(hd(leaf.vertices)), -45)
    positive_hand = b_open.(r.(hd(leaf.vertices)), 45)
    assert norm(sub(positive_hand, negative_hand)) > 0.01

    for id <-
          ~w(cb:square-axle doorway:stage-hinge doorway:table-outrigger doorway:table-supports
                 doorway:cob-brace doorway:inner-u doorway:outer-u doorway:stage-frame doorway:receiving-side-port) do
      assert parts[id] == opened_parts[id]
      for point <- parts[id].geometry.vertices, do: near.(r_inverse.(r.(point)), point)
    end

    helical = HelicalNext.reference()
    assert Enum.map(helical.stations, & &1.index) == Enum.to_list(0..16)
    assert helical.mounted_wheel == nil
    coil_a = ConjointReferenceBar.coiling("A")
    coil_b = ConjointReferenceBar.coiling("B")
    near.(direction.(coil_a.signed_step), coil_b.signed_step)
    near.(direction.(coil_a.reverse_step), coil_b.reverse_step)
    near.(direction.(coil_a.pitch), coil_b.pitch)
    assert coil_a.acquired_yt_to_yt == nil and coil_b.acquired_yt_to_yt == nil

    if destination = System.get_env("PSM_GOBBS_A_FIRST_METER") do
      evidence = %{
        registered_chart: %{columns: columns, translation: shift, determinant: determinant},
        historical_stage: %{
          pivot_a: hinge.origin,
          direction_a: hinge.axis,
          pivot_b: origin_b,
          direction_b: axis_b,
          degrees: [0, 45, 90],
          conjugation_residual: residuals,
          first_vertex_plus_45_b: positive_hand,
          first_vertex_minus_45_b: negative_hand
        },
        source_station_reference: %{
          a: Map.take(coil_a, [:source, :signed_step, :pitch, :up_from_here]),
          b: Map.take(coil_b, [:source, :signed_step, :pitch, :up_from_here])
        }
      }

      File.write!(destination, Jason.encode!(evidence, pretty: true))
    end
  end
end
