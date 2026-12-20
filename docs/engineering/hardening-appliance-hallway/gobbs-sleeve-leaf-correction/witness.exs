# Same-occurrence Hailing fixture adapted from Earline’s pinned moving-receiver replay.
defmodule PublicSituationMachineTurnZero.Grounding.GobbsSleeveLeafWitness do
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
