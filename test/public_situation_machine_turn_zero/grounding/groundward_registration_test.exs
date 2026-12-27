defmodule PublicSituationMachineTurnZero.Grounding.GroundwardRegistrationTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestInvoluming,
    AtRestNettingSweep,
    AtRestObservationaryNetting,
    AtRestRestep,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  @moduletag :tmp_dir
  @password "synthetic-private-passphrase"

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)

    variables = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => Repo.config()[:database]
    }

    old = Map.new(variables, fn {key, _} -> {key, System.get_env(key)} end)
    System.put_env(variables)
    Application.put_env(app, :dev_routes, true)

    on_exit(fn ->
      for {key, value} <- old do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end
    end)

    :ok
  end

  test "two authenticated own roots retain their File and frame in all four ordinary chart reads" do
    a = owner()
    b = owner()
    path = ["garden", "plans"]
    a_file = file(a.token, path, "garden-log")
    b_file = file(b.token, path, "garden-log")
    assert a_file == b_file

    for {owner, descriptor} <- [{a, a_file}, {b, b_file}] do
      draft(owner.token, path, descriptor, "Same synthetic text")
    end

    snapshots = snapshots([a, b])

    roots =
      for owner <- [a, b] do
        expected = expected(owner.token)
        comparison_path = ["garden"]
        comparison = file(owner.token, comparison_path, "garden-notes")
        reading = registered(owner.token, selection(comparison_path, comparison))
        assert reading.turn == 0 and reading.term == nil
        assert %{status: "registered", phase: "authored PRETEND"} = reading.files.prepared
        assert %{status: "registered", phase: "regarded"} = reading.files.comparison
        refute reading.files.prepared.file == reading.files.comparison.file
        assert reading.files.acquired == nil
        assert reading.locative.door == "ROOMING/01"
        assert nil == Grounding.groundward_registration(owner.token, "work", expected)

        assert nil ==
                 Grounding.groundward_registration(owner.token, "personal", ["personal", -1, -1])

        assert nil == Grounding.groundward_registration(owner.id, "personal", expected)

        root_a = ordinary_plane(owner.token, reading, "A")
        root_b = ordinary_plane(owner.token, reading, "B")
        assert root_a.owner_scope == root_b.owner_scope
        assert root_a.folder == root_b.folder and root_a.occurrence == root_b.occurrence
        assert root_a.grounded_here.center == [3, 0, -3]
        assert root_b.grounded_here.center == CardRelationings.point([3, 0, -3], "B")
        assert root_b.grounded_here.inverse_corners == root_a.grounded_here.corners
        assert root_a.grounded_here.extent == 4
        assert root_a.inclined_reference.center != root_a.raised_reference.center
        assert root_a.physical_folder_point == nil
        assert root_a.there == nil and root_b.there == nil
        assert nil == TheatreStanding.current_turn(cards(owner.token))
        root_a
      end

    [left, right] = roots
    refute left.owner_scope == right.owner_scope
    refute left.folder == right.folder
    refute left.files.prepared.file == right.files.prepared.file
    assert snapshots([a, b]) == snapshots

    assert {:ok, renewed} =
             CoStewardingProfile.authenticate(a.name, @password, preserve_standing: true)

    assert nil == Grounding.groundward_registration(a.token, "personal", expected(renewed))
    assert registered(renewed).owner_scope == left.owner_scope
  end

  test "issued child and sibling File Files retain exact distinct ancestry without registering a foreign path" do
    a = owner()
    b = owner()
    path = ["garden", "plans"]
    source = file(a.token, path, "garden-log")
    draft(a.token, path, source, "First synthetic child")
    old = expected(a.token)
    first = furnish(a.token, path, source)
    first_path = path ++ [first["folder"]["id"]]
    first_file = file(a.token, first_path, first["file"]["id"])

    draft(a.token, first_path, first_file, "Second synthetic child")
    assert nil == Grounding.groundward_registration(a.token, "personal", old)
    second = furnish(a.token, first_path, first_file)
    second_path = first_path ++ [second["folder"]["id"]]
    second_file = file(a.token, second_path, second["file"]["id"])

    draft(a.token, path, source, "Synthetic sibling")
    sibling = furnish(a.token, path, source)
    sibling_path = path ++ [sibling["folder"]["id"]]
    sibling_file = file(a.token, sibling_path, sibling["file"]["id"])
    snapshots = snapshots([a, b])

    assert %{comparison: %{status: "registered", ancestry: [parent, child]}} =
             registered(a.token, selection(second_path, second_file)).files

    assert parent.receipt == first["receipt"] and child.receipt == second["receipt"]
    assert child.parent == parent.folder and child.antecedent == parent.file
    refute child.folder == parent.folder
    assert child.turn == 0 and child.locative["door"] == "ROOMING/01"

    assert %{comparison: %{status: "registered", ancestry: [other]}} =
             registered(a.token, selection(sibling_path, sibling_file)).files

    assert other.parent == parent.parent
    refute other.receipt == parent.receipt

    for {token, input} <- [
          {b.token, selection(second_path, second_file)},
          {a.token, selection(sibling_path, second_file)},
          {a.token, selection(second_path, Map.put(second_file, "revision", "stale"))}
        ] do
      assert %{comparison: %{status: "held"}} = registered(token, input).files
    end

    assert nil == TheatreStanding.current_turn(cards(a.token))
    assert snapshots([a, b]) == snapshots
  end

  test "current Netting files one locative receipt through the authored File and signed LOCK" do
    a = owner()
    b = owner()
    path = ["garden"]
    descriptor = file(a.token, path, "garden-notes")
    draft(a.token, path, descriptor, "Owner A elected File")

    draft(
      b.token,
      ["garden", "plans"],
      file(b.token, ["garden", "plans"], "garden-log"),
      "Owner B alternate File"
    )

    assert {:ok, lock} = AtRestRestep.lock(a.token, cards(a.token), "personal")
    current = cards(a.token)
    before = snapshots([a, b])
    root = registered(a.token)
    restep = AtRestRestep.read(current, "personal", lock, expected(a.token))
    crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
    held = AtRestObservationaryNetting.reference(crossing, "crossing")

    reads =
      for chart <- ~w(A B) do
        reading = AtRestObservationaryNetting.preview(current, restep, held, chart, "center", 0)
        report = AtRestObservationaryNetting.registration(reading, root, restep)
        assert report.grounding.occurrence == root.occurrence
        assert report.elected_cross.file == root.files.prepared
        assert report.elected_cross.term == restep.elected_line.draft_revision
        assert report.elected_cross.turn == 0
        assert report.elected_cross.corners == restep.elected_line.charts[chart]
        assert report.crossing.corners == reading.crossing.corners
        assert report.pointing.finite
        assert report.pointing.elected_rooming == nil
        assert report.centered.ordered_face_references == 8
        faces = report.centered.opposite_face_correspondence
        assert faces.opposite_regard.degrees == 180
        assert length(faces.near_toward_rear.boundary) == 4
        refute faces.common_mounted_boundary
        assert Enum.all?(report.centered.crossing.corners, &(&1.residual < 1.0e-9))
        assert Enum.all?(report.centered.locked.corners, &(&1.residual < 1.0e-9))

        assert report.disposition.threshold.endpoints ==
                 Enum.map([[1, 0, -1], [5, 0, -1]], &CardRelationings.point(&1, chart))

        assert Enum.map(report.axle.points, & &1.id) == Enum.map(1..8, &"ROOMING/0#{&1}")
        assert Enum.all?(report.axle.points, &(abs(&1.radius - 3) <= 1.0e-9))
        assert report.sweep.finite
        assert report.disposition.locative_detent == nil
        assert report.disposition.appointed_netting == nil
        assert report == AtRestObservationaryNetting.registration(reading, root, restep)

        assert AtRestObservationaryNetting.registration(reading, registered(b.token), restep).elected_cross ==
                 nil

        assert AtRestObservationaryNetting.registration(reading, root, %{restep | token: nil}).elected_cross ==
                 nil

        assert AtRestObservationaryNetting.registration(reading, nil, restep) == nil
        report
      end

    [native, reciprocal] = reads
    assert native.elected_cross.reference == reciprocal.elected_cross.reference
    assert native.elected_cross.corners == reciprocal.elected_cross.inverse_corners
    assert native.crossing.corners == reciprocal.crossing.inverse_corners
    assert_in_delta native.pointing.pointed_extent, reciprocal.pointing.pointed_extent, 1.0e-9

    assert reciprocal.pointing.from |> CardRelationings.native_point("B") == native.pointing.from

    assert reciprocal.pointing.toward |> CardRelationings.native_point("B") ==
             native.pointing.toward

    assert native.centered.seated_to_regarding.reverse_endpoints ==
             [native.centered.crossing.center, native.centered.seated_to_regarding.from]

    assert snapshots([a, b]) == before
    assert TheatreStanding.current_turn(cards(a.token)) == nil

    sweep = native.sweep
    last = sweep.last_contact / sweep.travel

    assert %{meeting: false, full: false} =
             AtRestNettingSweep.sample(sweep, 0, sweep.last_contact)

    assert %{meeting: false} = AtRestNettingSweep.sample(sweep, sweep.travel, 0)
    assert %{meeting: true} = AtRestNettingSweep.sample(sweep, sweep.last_contact, sweep.travel)
    assert nil == AtRestNettingSweep.sample(%{sweep | finite: false}, 0, sweep.travel)
    assert AtRestNettingSweep.finite?(%{inside: true, parameter: 1.0000000000000007})
    refute AtRestNettingSweep.finite?(%{inside: true, parameter: -0.222258921735})
    refute AtRestNettingSweep.finite?(%{inside: false, parameter: 1.0})

    meet = fn owner, prior, current ->
      Grounding.meet_netting(
        owner.token,
        "personal",
        expected(owner.token),
        lock,
        held,
        prior,
        current
      )
    end

    assert {:error, :unqualified_netting} = meet.(a, 0, last)
    assert {:error, :unqualified_netting} = meet.(b, 0, 1)
    assert snapshots([a, b]) == before

    assert {:ok, {receipt, true}} = meet.(a, last, 1)
    assert receipt["phase"] == "locative PRETEND"
    assert receipt["identity"]["turn"] == 0
    assert receipt["identity"]["file"] == root.files.prepared.file
    assert receipt["standing_landinging"]["door"] == root.locative.door
    assert receipt["selection"]["pointing"]["finite"]
    assert receipt["selection"]["pointing"]["pointed_extent"] > 0
    assert receipt["selection"]["pointing"]["elected_rooming"] == nil

    assert receipt["selection"]["centered"]["crossing"]["center"] ==
             native.centered.crossing.center

    assert receipt["selection"]["centered"]["opposite_face_correspondence"] == nil
    refute receipt["moved_pointing"]["finite"]
    assert receipt["moved_pointing"]["pointed_extent"] == nil
    assert Enum.all?(receipt["native"]["roomings"], &(!get_in(&1, ["incidence", "finite"])))
    assert length(receipt["native"]["quadrangling"]) == 16
    assert length(receipt["native"]["roomings"]) == 8
    assert {:ok, {repeated, false}} = meet.(a, 0, 1)
    assert repeated == receipt

    foreign_selection = put_in(held, [:crossing, :source], "foreign source")

    assert {:error, :unqualified_netting} =
             Grounding.meet_netting(
               a.token,
               "personal",
               expected(a.token),
               lock,
               foreign_selection,
               0,
               1
             )

    assert receipt ==
             Grounding.netting_receipt(a.token, "personal", expected(a.token), held.reference)

    assert cards(a.token) == current
    assert List.last(snapshots([a, b])) == List.last(before)

    draft(a.token, path, descriptor, "Updated authored source")
    assert AtRestRestep.read(cards(a.token), "personal", lock).token == nil
    assert {:error, :unqualified_netting} = meet.(a, 0, 1)

    assert nil ==
             Grounding.netting_receipt(a.token, "personal", expected(a.token), held.reference)
  end

  test "the signed prepared Involuming pair follows the owner FILE, never the Regard" do
    a = owner()
    b = owner()
    path = ["garden"]
    af = file(a.token, path, "garden-notes")
    bf = file(b.token, path, "garden-notes")
    assert af == bf
    draft(a.token, path, af, "Same authenticated preparation")
    draft(b.token, path, bf, "Same authenticated preparation")
    assert {:ok, lock} = AtRestRestep.lock(a.token, cards(a.token), "personal")
    current = cards(a.token)
    restep = AtRestRestep.read(current, "personal", lock, expected(a.token))
    root = registered(a.token)
    before = snapshots([a, b])
    native = AtRestInvoluming.read(current, restep, root, "A")
    signed = AtRestInvoluming.read(current, restep, root, "B")

    assert native.scope == signed.scope
    assert native.turn == 0 and native.term == restep.prepared.draft_revision
    controls = native.purchasing_references
    reciprocal = signed.purchasing_references
    assert controls.structural_five.extent == 0.01
    assert_in_delta controls.structural_five.magnitude, 0.005411961001, 1.0e-12

    assert_in_delta controls.structural_five.magnitude,
                    reciprocal.structural_five.magnitude,
                    1.0e-12

    assert controls.up_one.extent == 1
    assert controls.up_one.elected_five == nil
    assert controls.machine_wrist.supported_cylinder_axis == nil
    assert controls.machine_wrist.finite_receiving_frame == nil
    assert_in_delta controls.cushion.margin, -0.027539883, 1.0e-9
    refute controls.cushion.inside_projected_support
    assert controls.cushion.pivot.inverse < 1.0e-9
    assert reciprocal.cushion.pivot.inverse < 1.0e-9
    assert controls.upper_rail.inverse_residual < 1.0e-9
    assert Enum.at(controls.upper_rail.nodal_displacements, 2) < 1.0e-9
    assert Enum.at(controls.upper_rail.nodal_displacements, 3) < 1.0e-9
    assert_in_delta hd(controls.upper_rail.nodal_displacements), 0.037337105, 1.0e-9
    advance = native.staged_advance
    inverse = signed.staged_advance
    assert advance.current.file == native.file
    assert advance.current.term == native.term
    assert advance.current.turn == 0
    assert advance.axis == [0, 1, 0]
    assert inverse.axis == [0, 0, -1]
    assert advance.total == 0.39
    assert Enum.map(advance.stages, & &1.extent) == [0.0, 0.13, 0.26, 0.39]
    assert Enum.map(advance.stages, & &1.reference_height) == [2.63, 2.76, 2.89, 3.02]
    assert Enum.all?(advance.stages, &(&1.tail == advance.reference_tail.endpoints))
    assert Enum.all?(inverse.stages, &(&1.inverse_residual < 1.0e-9))
    assert advance.return_order == [3, 2, 1, 0]

    assert Enum.zip_with(advance.working_chord.from, [3, 1.1, -1], &abs(&1 - &2)) |> Enum.max() <
             1.0e-9

    assert_in_delta advance.working_chord.extent, 1.652716932344, 1.0e-9
    assert advance.retained_tail == nil
    assert advance.eligible_restep == nil
    assert advance.verse.here.boundaries == Enum.to_list(0..13)
    assert advance.verse.across.boundaries == Enum.to_list(13..26)
    assert advance.verse.u13.id == "inscription-letter-13"
    assert advance.verse.u13.mounted_return.finite_line == nil
    assert advance.verse.pretend_opening.registered_boundary == 0.72
    assert Enum.zip_with(advance.helix.pitch, [0, 1, 0], &abs(&1 - &2)) |> Enum.max() < 1.0e-9
    assert Enum.zip_with(inverse.helix.pitch, [0, 0, -1], &abs(&1 - &2)) |> Enum.max() < 1.0e-9
    assert Enum.map(advance.helix.stations, & &1.index) == Enum.to_list(0..16)
    assert advance.helix.terminal_binding == nil
    assert inverse.helix.inverse_residual < 1.0e-9

    assert native.body.seat == [3, 1, -3]
    assert length(native.body.hip_three) == 3
    assert length(native.prepared.ordered_four) == 4
    assert native.prepared.active_fifth == nil
    assert native.wrist.installed_seat_to_wrist == nil
    joined = native.bilateral_purchasing
    other_chart = signed.bilateral_purchasing
    assert joined.un_vanishing.hip_three == native.body.hip_three
    assert joined.un_vanishing.bodily_origin == nil
    assert joined.un_vanishing.mounted_transfer == nil
    assert joined.un_vanishing.outward_residual < 1.0e-9
    assert joined.un_vanishing.reciprocal_residual < 1.0e-9
    assert other_chart.un_vanishing.reciprocal_residual < 1.0e-9
    refute joined.rays.regarding.from == joined.rays.projectioning.from
    assert Enum.map(joined.bar.inscriptions, & &1["letters"]) == [25, 25, 26]

    assert joined.bar.projectioning_reserve == %{
             letter: "U",
             lexical_address: 17,
             signed_measure: nil
           }

    assert joined.u13.id == "inscription-letter-13"
    assert joined.u13.actual_return.finite_line == nil
    assert joined.oag.pretend_boundary.from == [18, 25]
    assert joined.oag.bodily_reference == [3, 4]
    assert joined.oag.accepted_harbor == nil
    assert [%{id: "inscription-letter-13"}] = joined.oag.pretend_returns
    assert joined.groundward.finite_endpoint
    assert joined.groundward.actual_purchasing_point == nil

    assert joined.groundward.inverse_endpoints == [
             native.root.center,
             native.prepared.seventh.center
           ]

    assert joined.groundward.toward ==
             CardRelationings.native_point(other_chart.groundward.toward, "B")

    assert joined.groundward.signed_height < 0
    assert native.next.opening == nil
    assert native.elevations.actual_purchase == nil
    assert_in_delta native.elevations.pretend.elevation, 45, 1.0e-9

    assert_in_delta native.elevations.resolved.elevation,
                    signed.elevations.resolved.elevation,
                    1.0e-9

    refute abs(native.elevations.resolved.elevation - 45) < 1.0e-9
    assert native.elevations.resolved.cut.finite
    assert native.road.registration == restep.prepared.reservation["registration"]
    assert Enum.map(native.halves, & &1.id) == ["half-here", "half-across"]

    for {a, b} <- Enum.zip(native.prepared.ordered_four, signed.prepared.ordered_four) do
      restored = CardRelationings.native_point(b, "B")
      assert Enum.zip_with(a, restored, fn x, y -> abs(x - y) end) |> Enum.max() < 1.0e-9
    end

    assert nil == AtRestInvoluming.read(current, restep, registered(b.token), "A")
    stale = put_in(restep, [:elected_line, :draft_revision], "stale TERM")
    assert nil == AtRestInvoluming.read(current, stale, root, "A")
    assert native == AtRestInvoluming.read(current, restep, root, "A")
    assert snapshots([a, b]) == before
  end

  defp ordinary_plane(token, registration, chart) do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = cards(token)

    packet =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "test",
        %{turn: 0},
        cards
      )

    grounding = %{folder: nil, file: nil, acquired_file: nil, registration: registration}

    AtRestConjoint.read(cards, sources, chart, grounding, HelicalNext.reference(), packet)
    |> get_in([:tupleship, :planes, :grounding_registration])
  end

  defp owner do
    id = Ecto.UUID.generate()
    name = "cr215-" <> String.slice(id, 0, 8)
    assert {:ok, %{"id" => "personal"}} = Grounding.open_personal(id, :ft)
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)

    assert {:ok, prospect} =
             InauguralComingAboard.prospect(
               door,
               first["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    event(id, "inaugural_seat", %{})
    event(id, "inaugural_within", %{"direction" => 1})
    event(id, "inaugural_rooming", %{"door" => door})
    event(id, "inaugural_confirm", %{"lock" => prospect})
    assert {:ok, token} = CoStewardingProfile.claim(id, name, @password, preserve_standing: true)
    %{id: id, name: name, token: token}
  end

  defp selection(path, descriptor), do: %{"path" => path, "descriptor" => descriptor}

  defp draft(token, path, file, text) do
    event(token, "ordinary_text", %{
      "text" => text,
      "turn" => "0",
      "draft_source" => selection(path, file)
    })

    event(token, "ordinary_station", %{
      "count" => 2,
      "predicate" => "seated",
      "effect" => "unbutton",
      "revision" => FurnishingSurface.digest(text)
    })
  end

  defp furnish(token, path, file) do
    assert {:ok, offer} =
             Grounding.pocketing_offer(token, "personal", path, file, expected(token))

    assert {:ok, pair} = Grounding.furnish_pocketing(token, :ft, offer)
    pair
  end

  defp registered(token, selection \\ nil),
    do: Grounding.groundward_registration(token, "personal", expected(token), selection)

  defp file(token, path, id) do
    assert {:ok, _, descriptor} = Grounding.ordinary_resources(token, "personal", path, id, 0)
    descriptor
  end

  defp event(owner, operation, data) do
    assert {:ok, _} = Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
  end

  defp cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp expected(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], standing["cardMotor"]["sequence"]]
  end

  defp snapshots(owners), do: Enum.map(owners, &Repo.get!(Standing, &1.id))
end
