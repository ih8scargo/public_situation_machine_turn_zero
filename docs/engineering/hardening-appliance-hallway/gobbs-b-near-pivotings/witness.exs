# Same-occurrence Hailing fixture adapted from Earline’s pinned moving-receiver replay.
defmodule PublicSituationMachineTurnZero.Grounding.GobbsBNearPivotingsWitness do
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
  test "selected Hailing preserves Facing, custody and authorized Return without acquisition", %{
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

    assert %{prepared_receiver: prepared, turn: 0, signed: corners} = review
    assert prepared.chart == "B" and prepared.revision
    assert prepared.frame == review.frame
    assert rec.bounds == [3, 9] and rec.receiving.section == corners
    assert rec.receiving.turn == 0 and rec.issuing.turn == 1
    assert rec.receiving_term == review.term

    assert rec.optical_approach.furnishing.provenance !=
             rec.optical_approach.approaching.provenance

    assert rec.optical_course.same_forward_address == false
    assert rec.mounted == nil and rec.receiving.perpendicular == nil

    assert %{new_occupancy: 0, material_receipt: nil, actual_tail_pinning: nil} =
             rec.seam_accounts

    assert Enum.all?(rec.seam_accounts.seams, &is_nil(&1.accepted_interval))

    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestGlass,
      FurnishingSurface,
      ProjectioningLaw,
      TheatreStanding
    }

    assert %{"registration" => registration} =
             before
             |> elem(0)
             |> TheatreStanding.current_turn()
             |> FurnishingSurface.acquired_road()

    assert is_binary(registration) and byte_size(registration) > 0

    assert %{mounted_e3_transform: nil, mounted_independent_receiver: nil} =
             AtRestGlass.engagingmenting(cards(visitor.token), "B")

    alias PublicSituationMachineTurnZero.Architecture.{
      CardRelationings,
      EmbodiedRegarding,
      ProjectioningManifold,
      ResponsiveApproach,
      ResoundingReadiness,
      SameMaterialCourse,
      SameMaterialSource
    }

    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

    {issuer_cards, receiver_cards} = before
    %{binding: %{turn: 1} = binding, turn: turn} = SameMaterialSource.read(issuer_cards)

    assert %{bounds: [3, 9], inverse: inverse} =
             SameMaterialCourse.selected_faces(issuer_cards, turn, binding.term, 4, 6)

    assert inverse < 1.0e-9
    assert SameMaterialCourse.read(receiver_cards, "B", binding.token, 4) == nil

    assert SameMaterialCourse.read(
             issuer_cards,
             "A",
             binding.token,
             binding.reservation.extent + 1
           ) == nil

    courses =
      for chart <- ~w(A B), into: %{} do
        course = SameMaterialCourse.read(issuer_cards, chart, binding.token, 4)
        assert %{pinning: nil, sleeve: nil, directed: %{mounted: nil}} = course
        assert course.occurrence.address == 4
        {chart, Map.take(course.directed, [:phase, :turn, :center, :mounted])}
      end

    for owner_cards <- [issuer_cards, receiver_cards] do
      assert %{
               degrees: 180,
               receiving_axis: nil,
               midpoint_comparisons: nil,
               applied: false,
               signed_intermediate_handoff: nil,
               supported_cup: nil
             } = ResoundingReadiness.twist(owner_cards)
    end

    plan = FurnishingSurface.ordinary_proposal(receiver_cards)

    framing =
      FurnishingSurface.ordinary_resolution(plan, FurnishingSurface.road_registration(plan))

    assert get_in(framing, ["prospectiveFrame", "span", "mountedFace"]) == nil

    facing = rec.reseating.receiving.facing
    %{wall: wall, through: %{aperture: aperture}} = facing
    assert %{through_along: nil} = aperture
    [wall_crossing | _] = aperture.wall
    assert_in_delta Enum.at(wall_crossing.uv, 0), 1.111111111, 1.0e-8
    assert_in_delta Enum.at(wall_crossing.uv, 1), 1.1325, 1.0e-8

    display_face = fn [a, b, c, d] = points ->
      u = V.unit(V.sub(b, a))
      v = V.unit(V.sub(d, a))

      %{
        corners: points,
        center: V.scale(V.add(a, c), 0.5),
        outward_from_order: V.cross(u, v),
        dimensions: [V.norm(V.sub(b, a)), V.norm(V.sub(d, a))]
      }
    end

    to_a = &CardRelationings.native_point(&1, "B")
    to_b = &CardRelationings.point(&1, "B")

    faces = %{
      wall: %{b: display_face.(wall.corners), a: display_face.(Enum.map(wall.corners, to_a))},
      seventh: %{b: display_face.(corners), a: display_face.(Enum.map(corners, to_a))}
    }

    for %{a: a, b: b} <- Map.values(faces),
        {x, y} <- Enum.zip(a.corners, b.corners) do
      assert V.norm(V.sub(to_b.(x), y)) < 1.0e-9
    end

    glass = AtRestGlass.engagingmenting(receiver_cards, "B")
    assert glass.archive.mounted == nil
    assert glass.archive.near.id != glass.archive.far.id

    ray = fn %{origin: origin, direction: direction}, source ->
      %{origin: origin, direction: direction, source: source}
    end

    optics_a = rec.optical_approach.furnishing

    near_faces =
      for chart <- ~w(A B), into: %{} do
        widths =
          ProjectioningManifold.aperture_widths(
            ray.(optics_a.ray, "A retained Eye"),
            ray.(optics_a.light, "A retained Light"),
            chart
          )

        {chart, display_face.(widths.faces.near.corners)}
      end

    assert_in_delta hd(near_faces["B"].dimensions), 1.6, 1.0e-9
    assert_in_delta List.last(near_faces["B"].dimensions), 1.3, 1.0e-9

    readings =
      for {owner, frame, optic, wall_corners} <- [
            {"A", "A", optics_a, faces.wall.a.corners},
            {"B", "B", rec.optical_approach.approaching, faces.wall.b.corners}
          ],
          {kind, %{origin: origin, direction: direction}} <-
            [{"eye", optic.ray}, {"light", optic.light}] do
        hit = ProjectioningManifold.incidence(wall_corners, origin, direction)
        pane = ProjectioningManifold.incidence(near_faces[frame].corners, origin, direction)

        in_reverse =
          ProjectioningManifold.incidence(
            near_faces[frame].corners,
            V.add(origin, direction),
            V.scale(direction, -1)
          )

        assert_in_delta pane.parameter + in_reverse.parameter, 1, 1.0e-9
        if kind == "eye", do: assert_in_delta(Enum.at(pane.uv, 1), -0.092307692, 1.0e-8)
        if kind == "light", do: assert(pane.parameter < 0)

        %{
          owner: owner,
          chart: frame,
          kind: kind,
          origin: origin,
          direction: direction,
          wall: hit,
          near: pane
        }
      end

    assert length(readings) == 4

    embodied =
      for {chart, cards, optic, bearing} <- [
            {"A", issuer_cards, optics_a, TheatreStanding.current_turn(issuer_cards)["bearing"]},
            {"B", receiver_cards, rec.optical_approach.approaching, facing.bearing}
          ],
          into: %{} do
        pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
        body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, chart)
        assert V.norm(V.sub(body["eye"]["origin"], optic.ray.origin)) < 1.0e-9
        assert V.norm(V.sub(body["eye"]["direction"], optic.ray.direction)) < 1.0e-9
        assert V.norm(V.sub(body["light"]["origin"], optic.light.origin)) < 1.0e-9
        assert body["camera"] != nil

        {chart,
         %{
           camera: body["camera"],
           eye: body["eye"],
           light: body["light"],
           saved_bearing_degrees: bearing
         }}
      end

    if file = System.get_env("PSM_GOBBS_NEAR_METER") do
      evidence = %{
        faces: faces,
        c_pane_near: near_faces,
        owner_local_body: embodied,
        archived_near: Map.take(glass.archive.near, [:id, :width, :height, :corners]),
        archived_far: Map.take(glass.archive.far, [:id, :width, :height, :corners]),
        wall_crossing: Map.take(wall_crossing, [:parameter, :uv, :status]),
        optical_wall_comparisons: readings,
        prospective_frame: %{
          available: is_map(framing["prospectiveFrame"]),
          mounted_face: get_in(framing, ["prospectiveFrame", "span", "mountedFace"])
        },
        directed_sleeve: courses
      }

      File.write!(file, Jason.encode!(evidence, pretty: true))
    end

    for hand <- [-1, 1] do
      assert {:error, _} =
               ProjectioningLaw.horn_release(%{receiver: "prepared"}, %{
                 "receiver" => "prepared",
                 "ship" => "approaching",
                 "hand" => hand
               })
    end

    assert {:ok, %{guard: accepted_guard, receipt: %{registration: registration}}} = metadata.()
    assert registration == rec.registration
    assert {:error, _} = answer.("receive-hailing", accepted_guard)

    assert {:error, _} =
             exchange.(ctx[:foreign], "respond", %{
               "invitation" => inv,
               "answer" => "returned",
               "guard" => accepted_guard
             })

    assert {:error, _} = exchange.(visitor, "outcome", %{"invitation" => inv})
    assert {:ok, %{response: "returned"}} = answer.("returned", accepted_guard)
    assert {:ok, %{outcome: "returned", receipt: after_return}} = metadata.()
    assert after_return.registration == rec.registration
    assert after_return.order == rec.order
    assert after_return.optical_approach == rec.optical_approach
    assert after_return.receiving.section == rec.receiving.section
    assert after_return.mounted == nil
    assert after_return.seam_accounts.occurrence == rec.seam_accounts.occurrence
    assert before == {cards(issuer.token), cards(visitor.token)}
  end

  test "v13 opens the signed Leaf while the receiving structure, axle and source custody stand" do
    alias PublicSituationMachineTurnZero.Architecture.AtRestAxleSection

    alias PublicSituationMachineTurnZero.Workshop.{
      MaterialRibbon,
      OneCubicalDoorway,
      RoomFromHere
    }

    act = fn state, instruction ->
      {:ok, next} = RoomFromHere.change(state, state.revision, {:doorway, instruction})
      next
    end

    placed = Enum.reduce([:trace, :select, :place], RoomFromHere.new(), &act.(&2, &1))
    closed = RoomFromHere.model(placed)
    opened = placed |> act.(:open) |> RoomFromHere.model()
    before = Map.new(closed.pieces, &{&1.id, &1})
    after_open = Map.new(opened.pieces, &{&1.id, &1})
    assert Map.keys(before) == Map.keys(after_open)

    assert Enum.filter(Map.keys(before), &(before[&1].geometry != after_open[&1].geometry)) ==
             ["doorway:stage-leaf"]

    fixed =
      ~w(cb:square-axle doorway:stage-hinge doorway:table-outrigger doorway:table-supports
               doorway:cob-brace doorway:inner-u doorway:outer-u doorway:corridor doorway:receiving-side-port)

    for part <- fixed do
      assert %{source_identity: ^part, geometry: _} = before[part]
      assert before[part] == after_open[part]
    end

    leaf = before["doorway:stage-leaf"]
    moved_leaf = after_open["doorway:stage-leaf"]
    assert %{degrees: 0, normal: [1, 0, 0]} = leaf.bearing
    assert %{degrees: 90, normal: [0, 0, -1], axis: [0, 1, 0]} = moved_leaf.bearing
    assert leaf.content_hash == moved_leaf.content_hash
    assert leaf.source_geometry == moved_leaf.source_geometry
    assert OneCubicalDoorway.leaf_pose(leaf.geometry, 90) == moved_leaf.geometry
    assert moved_leaf.attachment == :finite_candidate_not_PITTONING

    returned = OneCubicalDoorway.leaf_pose(moved_leaf.geometry, -90)

    for {original, restored} <- Enum.zip(leaf.geometry.vertices, returned.vertices) do
      assert MaterialRibbon.norm(MaterialRibbon.sub(original, restored)) < 1.0e-10
    end

    axle = AtRestAxleSection.read()
    assert_in_delta axle.width, 0.12, 1.0e-10
    assert_in_delta (axle.bore - axle.width) / 2, 0.04, 1.0e-10
    assert axle.origin == [3, 0.12, -3]
    assert before["doorway:stage-hinge"].evidence.origin == [3.65, 5.02, -4.78]

    measure = OneCubicalDoorway.measurements(opened)

    assert %{gap: gap, contact_area: contact_area} =
             Map.fetch!(measure.intended_material_contacts, :COB_Table_support_face)

    assert gap == 0 and contact_area == 1
    assert Map.fetch!(measure.intended_material_contacts, :COB_to_brace)
    assert measure.intended_material_contacts.brace_to_U
    legs = measure.route ++ List.flatten(Map.values(measure.offloads))
    assert length(legs) == 17 and Enum.all?(legs, &(&1.intersections == []))
    assert measure.acquired_delta == 0

    passing = placed |> act.(:open) |> act.({:progress, 0.5})

    assert {:error, :passage_progress_cannot_reverse} =
             RoomFromHere.change(passing, passing.revision, {:doorway, {:progress, 0.25}})
  end
end
