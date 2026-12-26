defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR282SourcesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBilateralPurchasing,
    AtRestInscriptioning,
    CageCensus,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    HelicalNext,
    InscriptionResolution,
    NativeNeedleLoading,
    ProjectioningLaw,
    ReciprocalRegistration
  }

  alias PublicSituationMachineTurnZero.Floatationing.{CageRegarding, Diorama}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  test "the filed EIGHT geometrically contains both 8 by 4 floor halves and their reciprocal seam" do
    world = Computatorium.native_world()
    [low, high] = world["eight"]
    assert low == [0.5, 0, -6.5]
    assert sub(high, low) == [8, 8, 8]
    assert world["partitions"]["primary_Z"] == -2.5
    assert world["partitions"]["alternate_X"] == 4.5
    assert Computatorium.registration().world.extent == [8.0, 8, 8.0]
    assert Computatorium.measures().cubical == 6
    ground = Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "grounded-HERE"))
    assert ground["center"] == [3, 0, -3]

    cells = CageCensus.inventory()
    summary = CageCensus.summary(cells)
    assert summary["addresses"] == 512 and summary["localFaces"] == 3072
    assert summary["interiorInterfaces"] == 1344 and summary["boundaryFaces"] == 384

    floor = Enum.filter(cells, &match?([_, 0, _], &1["indices"]))
    {negative, positive} = Enum.split_with(floor, &(List.last(&1["indices"]) < 4))
    assert length(negative) == 32 and length(positive) == 32

    for half <- [negative, positive] do
      faces =
        Enum.map(half, fn cell ->
          Enum.find(cell["faces"], &String.ends_with?(&1["id"], "/Y/-1"))
        end)

      for face <- faces do
        [p, q, _, r] = face["corners"]
        assert Enum.at(face["origin"], 1) == 0
        assert norm(cross(sub(q, p), sub(r, p))) == 1
        assert face["neighbor"] == nil and face["office"] == nil
      end

      corners = Enum.flat_map(faces, & &1["corners"])
      assert Enum.min_max_by(corners, &hd/1) |> Tuple.to_list() |> Enum.map(&hd/1) == [0.5, 8.5]
      {first, last} = Enum.min_max(Enum.map(corners, &List.last/1))
      assert last - first == 4
    end

    reference = CageRegarding.reference(Diorama.build())

    for chart <- ~w(A B), x <- 0..7 do
      here = "EIGHT/#{x}/0/3"
      across = "EIGHT/#{x}/0/4"
      forward = cage_read(reference, chart, here, "Z/1", "reciprocal")
      back = cage_read(reference, chart, across, "Z/-1", "reciprocal")
      assert forward.status == :ok and back.status == :ok
      assert forward.address == across and back.address == here
      assert forward.face["interface"] == back.face["interface"]
      assert forward.face["office"] == nil and forward.face["stitch"] == nil
      assert forward.out_reading.effect == :none and back.out_reading.effect == :none
      origin = [x + 1.0, 0.5, -2.5]
      close(forward.signed.origin, CardRelationings.point(origin, chart))
      close(back.signed.origin, forward.signed.origin)
      close(List.last(forward.signed.basis), scale(List.last(back.signed.basis), -1))
    end
  end

  test "the prepared N18 rim has its own signed Toe, separate from an exact EIGHT face and unacquired NEXT" do
    native = HelicalNext.reference()
    reference = CageRegarding.reference(Diorama.build())
    assert Enum.map(native.stations, & &1.index) == Enum.to_list(0..16)
    assert native.station_step.degrees == 45
    close(native.station_step.up, [0, 0.125, 0])

    for {index, y} <- [{0, -1}, {8, 0}, {16, 1}] do
      close(Enum.at(native.stations, index).point, [4.5, y, -3])
    end

    assert Enum.map(Enum.take(native.stations, 8), & &1.sample) == Enum.to_list(96..12//-12)
    assert native.mounted_wheel == nil and native.gauge_station_binding == nil
    assert {:error, reason} = HelicalNext.onward(CardMotor.initial())
    assert reason =~ "acquired source"

    [a, b] =
      for chart <- ~w(A B) do
        read = HelicalNext.regarding(native, chart)
        close(read.station_step.up, ClaspedSections.vector([0, 0.125, 0], chart))

        for station <- read.stations do
          close(station.point.a, station.point.inverse)
        end

        civic =
          Enum.find(
            AtRestInscriptioning.cages(native.roundabout, chart),
            &(&1["id"] == "inscription-letter-18")
          )

        prepared = civic.face_registration
        rim = Enum.find(prepared.faces, &(&1.id == "inscription-letter-18/leading-rim"))
        assert length(rim.ordered_four) == 4
        refute prepared.toes.leading.point == prepared.toes.trailing.point

        cell = "EIGHT/0/0/0"
        paired = cage_read(reference, chart, cell, "X/1", "reciprocal")
        boundary = cage_read(reference, chart, cell, "X/-1", "reciprocal")
        assert paired.address == "EIGHT/1/0/0"
        assert paired.out_reading.return == paired.out_reading.before
        assert boundary.status == :boundary and boundary.out_reading.after == nil
        assert boundary.out_reading.return == boundary.out_reading.before

        invalid = %{
          "census" => reference.summary["sourceDigest"],
          "chart" => chart,
          "direction" => "selected",
          "address" => cell,
          "face" => rim.id
        }

        assert CageRegarding.read_with_return(invalid, reference) == %{status: :invalid}

        assert CageRegarding.read_with_return(%{invalid | "census" => "prior census"}, reference) ==
                 %{status: :stale}

        assert %{standing: "refused", material_transfer: nil, source_file: nil} =
                 NativeNeedleLoading.read(
                   CardMotor.initial(),
                   "personal",
                   %{chart: chart, issuing: nil},
                   [civic]
                 )

        {prepared.toes, rim.ordered_four}
      end

    {a_toes, a_four} = a
    {b_toes, b_four} = b
    close(a_toes.leading.point, CardRelationings.native_point(b_toes.leading.point, "B"))
    close(a_toes.trailing.point, CardRelationings.native_point(b_toes.trailing.point, "B"))
    Enum.zip_with(a_four, b_four, &close(&1, CardRelationings.native_point(&2, "B")))
  end

  test "each installed Projectioning requirement retains its own hold after the bounded U13 read" do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

    assert law.extent_correspondence == %{
             bar_extents: 26,
             letter_extents: 25,
             ordered_signed_measure: nil
           }

    assert law.opening.address == [18, 19] and law.opening.clear_forward_line == nil
    assert law.opening.signed_open_faces == nil
    assert law.half_turn.degrees == 180 and law.half_turn.moving_axis == nil
    assert law.half_turn.receiving_assent == nil and law.gallery.signed_cage_mount == nil

    assert law.u13.maximum_projectioning_height == nil and
             law.u13.actual_return.finite_line == nil

    for chart <- ~w(A B) do
      assert %{catalogue: :registered, obligations: rows} =
               ProjectioningLaw.requirement_status(law, chart)

      assert Enum.map(rows, & &1.id) == [
               :ordered_extent,
               :finite_opening,
               :half_turn,
               :gallery_mount,
               :u13_return
             ]

      assert Enum.all?(rows, &(&1.installed == :unbound))
      assert Enum.map(rows, & &1.bounded) |> Enum.take(4) == [nil, nil, nil, nil]
      assert List.last(rows).bounded.standing == :qualified_in_scope
      assert {:error, required} = ProjectioningLaw.require_integrated(law)
      assert required == Enum.map(rows, & &1.required)

      [first, second | remaining] = InscriptionResolution.letters()
      altered = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, [second, first | remaining])

      assert %{catalogue: :refused, obligations: refused} =
               ProjectioningLaw.requirement_status(altered, chart)

      assert Enum.all?(refused, &(&1.installed == :refused and &1.bounded == nil))
    end
  end

  test "source-local 180-degree PRETEND approach has a proper inverse and a different axis from the chart" do
    center = Computatorium.registration().optics.structural_table
    axis = Computatorium.axes().up

    half_turn = fn point ->
      relative = sub(point, center)
      add(center, sub(scale(axis, 2 * dot(axis, relative)), relative))
    end

    marks = Computatorium.table_support_marks()
    assert length(Enum.uniq(marks)) == 4

    for point <- marks do
      turned = half_turn.(point)
      close(half_turn.(turned), point)
      assert Enum.any?(marks, &(norm(sub(turned, &1)) < @epsilon))
      refute turned == CardRelationings.point(point, "B")
    end

    from = [3.79, 3.91, -1.10]
    toward = [3.79, 3.91, -0.78]
    [near, far] = PublicSituationMachineTurnZero.Architecture.NinthPerch.read().aperture

    for chart <- ~w(A B), face <- [near, far] do
      sign = &CardRelationings.point(&1, chart)
      signed = Enum.map(face, sign)
      forward = AtRestBilateralPurchasing.bounded_cut(signed, sign.(from), sign.(toward))
      reverse = AtRestBilateralPurchasing.bounded_cut(signed, sign.(toward), sign.(from))
      assert forward.status == :finite_prepared_cut and reverse.status == :finite_prepared_cut
      assert forward.actual == nil and reverse.actual == nil
      assert_in_delta forward.parameter + reverse.parameter, 1, @epsilon
      close(forward.point, reverse.point)
    end
  end

  defp cage_read(reference, chart, address, side, direction) do
    CageRegarding.read_with_return(
      %{
        "census" => reference.summary["sourceDigest"],
        "address" => address,
        "chart" => chart,
        "direction" => direction,
        "face" => address <> "/face/" <> side
      },
      reference
    )
  end

  defp close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR282OrdinaryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, AtRestScene, TheatreStanding}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @database "psm_thirtieth_restep_cr282_xxvi"
  @executable "bc8eca3a9ab10dc5ce94627cb7c680beac3197db"
  @fixture "test/browser/cr222_staged_harbor_fixture.exs"
  @epsilon 1.0e-9

  setup %{tmp_dir: cabinet} do
    assert Repo.config()[:database] == @database
    File.chmod!(cabinet, 0o700)
    file = Path.join(cabinet, "paired-harbor.json")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => @database,
      "PSM_DEV_DATABASE" => @database,
      "PSM_CR222_FIXTURE_FILE" => file
    }

    held_env = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    held_app = Map.new([:dev_routes, :private_machine], &{&1, Application.fetch_env(@app, &1)})

    on_exit(fn ->
      for {key, value} <- held_env do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      for {key, value} <- held_app do
        case value do
          {:ok, setting} -> Application.put_env(@app, key, setting)
          :error -> Application.delete_env(@app, key)
        end
      end
    end)

    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)
    ordinary = [database: @database, synthetic_restep: false, constitutional_succession: true]
    source = File.read!(@fixture)
    old_db = ~s|"psm_thirtieth_restep_cr222" = database = Repo.config()[:database]|
    assert String.contains?(source, old_db)

    seed =
      String.replace(
        source,
        old_db,
        inspect(@database) <> " = database = Repo.config()[:database]"
      )

    try do
      Application.put_env(@app, :private_machine, Keyword.put(ordinary, :synthetic_restep, true))
      Code.eval_string(seed, [], file: @fixture)
    after
      Application.put_env(@app, :private_machine, ordinary)
    end

    refute AtRestRestep.synthetic?()
    %{pairs: file |> File.read!() |> Jason.decode!()}
  end

  test "the authenticated centered course carries both sides, the oblique fold and exact view-only FOUR Return",
       %{pairs: pairs, conn: conn} do
    assert Enum.map(pairs, & &1["chart"]) == ~w(B A)

    for pair <- Enum.reverse(pairs) do
      start = pair["chart"]
      own = auth(pair["pupil"])
      supplier = auth(pair["teacher"])
      invite = %{"invitation" => pair["invitation"]}
      assert {:ok, %{guard: guard}} = exchange(own, "metadata", invite)

      assert {:ok, %{receipt: hailing}} =
               exchange(
                 own,
                 "respond",
                 Map.merge(invite, %{"answer" => "receive-hailing", "guard" => guard})
               )

      assert %{bearing: %{degrees: bearing}} =
               Grounding.here_engaging(own, @holding, expected(own), start)

      assert {:ok, _} =
               apply(CR058HarborFixture, :event, [
                 own,
                 "ordinary_square",
                 %{"index" => 3, "bearing" => bearing}
               ])

      first = request(invite, hailing, start)
      assert {:ok, %{stage: _}} = exchange(own, "stage-center", first)
      assert {:ok, %{ordinary_five: elected}} = center(own, "elect-five", first)
      assert {:error, :unauthorized_pathway} = center(supplier, "read-five", first)
      assert {:error, :unauthorized_pathway} = center(auth(pair["foreign"]), "read-five", first)
      cards = Grounding.diorama_standing(own).cards
      assert TheatreStanding.current_turn(cards) == nil

      for chart <- [start, opposite(start)] do
        owner = auth(pair["pupil"])
        input = request(invite, hailing, chart)
        assert {:ok, %{stage: stage}} = center(owner, "read-center", input)
        assert {:ok, %{ordinary_five: five}} = center(owner, "read-five", input)
        assert five.receipt == elected.receipt and five.screen == elected.screen
        assert stage.path.selected_section.authored_extent == [3, 10]
        assert stage.station_registration.material_point == nil
        assert stage.station_registration.head_tail.tf_acquired_tail == nil

        verify_course(conn, owner, pair["pupil"], input, stage, five)
        assert Grounding.diorama_standing(owner).cards == cards
      end

      assert {:ok, %{withdrawn: true}} =
               exchange(supplier, "withdraw", %{"outgoing" => pair["outgoing"]})

      assert {:error, :unauthorized_pathway} = center(auth(pair["pupil"]), "read-five", first)
    end
  end

  defp verify_course(conn, owner, name, input, stage, five) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => @executable,
      "tenth_machine_owner" => owner,
      "steward_profile_name" => name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    source = Enum.find(AtRestScene.read().things, &(&1.id == "ninth-perch")).source
    render_hook(view, "at-rest-context", %{"restore" => "ninth-perch", "source" => source})
    assert_reply(view, %{context: %{selected: %{source: ^source}} = current})

    ctx =
      current
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:source, source)

    render_hook(
      view,
      "at-rest-harbor-exchange",
      ctx |> Map.merge(input) |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{center_clip: ref})

    packet =
      Map.merge(ctx, %{reference: ref, chart: stage.chart, choice: "center", track_regard: true})

    baseline = Map.merge(packet, %{action: "regard", center_target: "center"})
    render_hook(view, "at-rest-center-clip", baseline)
    assert_reply(view, %{clip: %{oag: %{centered_course: course}}})
    four = stage.center.corners
    assert course.return == four and course.material_effect == :none and course.restep == :held
    assert course.table.around_about != course.table.surrounding_square
    assert length(course.table.around_about) == 4 and course.table.mounted_support == nil
    assert_in_delta course.table.structural_up_one.extent, 1, @epsilon
    assert_in_delta course.table.framed_up_by_out.relation.extent, :math.sqrt(2), @epsilon
    assert_in_delta course.fold.developed, 0.20, @epsilon
    assert_in_delta course.fold.signed_axis_dot, :math.sqrt(0.5), @epsilon
    assert_in_delta course.fold.direct, 0.18477590650225736, @epsilon
    assert_in_delta course.fold.perpendicular_reference_direct, :math.sqrt(2) * 0.10, @epsilon
    assert course.fold.inverse == Enum.reverse(course.fold.path)

    assert course.fold.handover.actual == nil and
             course.fold.structural_purchase.mounted_receiver == nil

    assert course.remainder.sampled_rounded == 3.21 and course.remainder.analytic_rounded == 3.22
    assert course.remainder.inverse_run == Enum.reverse(course.remainder.original_run)
    assert course.remainder.matched_table_occurrence == nil
    assert course.optical.actual_occupied_passage == nil
    assert Map.keys(course.optical.eye_and_light) |> Enum.sort() == [:eye, :light]

    [within, across] = course.sides.sides
    assert within.id == :within_voice and across.id == :across_cage
    refute within.from == across.from
    refute within.face.source == across.face.source

    for side <- [within, across] do
      assert length(side.face.corners) == 4 and length(side.arms) == 5
      assert Enum.all?(side.arms, &(&1.forward.actual == nil and &1.out_reading.effect == :none))
    end

    for {office, expected} <- [regarding: -0.131732728352, projectioning: -0.634146139491] do
      ray = across.original_through_alongs[office]
      assert ray.forward.status == :behind_origin and ray.forward.inside == false
      assert_in_delta ray.forward.parameter, expected, @epsilon
      assert_in_delta ray.forward.parameter + ray.reciprocal.parameter, 1, @epsilon
    end

    offices = course.elevation.offices
    assert offices.near_prepared.qualification == :prepared
    assert offices.near_actual.actual == nil
    assert offices.down_under_originating_actual.actual == nil
    assert offices.down_under_upstanding_actual.actual == nil
    assert course.prepared_head.actual_applied == nil

    render_hook(view, "at-rest-center-clip", Map.put(baseline, :center_target, "upper-right"))
    assert_reply(view, %{clip: %{oag: %{centered_course: changed}}})
    pivot = changed.regard_pivot
    assert pivot.prior.id == "center" and pivot.current.id == "upper-right"
    assert pivot.exact_four == four and pivot.out_reading.effect == :none
    assert pivot.out_reading.return == pivot.out_reading.before
    assert changed.prepared_head.own_tail == course.prepared_head.own_tail

    render_hook(
      view,
      "at-rest-center-clip",
      Map.put(baseline, :reference, "another signed occasion")
    )

    assert_reply(view, %{refusal: _})
    render_hook(view, "at-rest-center-clip", Map.put(packet, :action, "return"))
    assert_reply(view, %{exact_four: ^four, returned: true})
    render_hook(view, "at-rest-incoming-five", Map.put(packet, :action, "return-five"))
    receipt = five.receipt
    retained = five.retained_four
    assert_reply(view, %{receipt: ^receipt, returned: ^retained})
  end

  defp auth(name) do
    assert {:ok, token} =
             CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    token
  end

  defp request(invite, hailing, chart),
    do:
      Map.merge(invite, %{
        "chart" => chart,
        "registration" => hailing.registration,
        "center" => hailing.projected_hailing.charts[chart].own_two
      })

  defp expected(token) do
    assert {:ok, state} = Grounding.read(token)
    [state["scope"], state["revision"], get_in(state, ["cardMotor", "sequence"])]
  end

  defp exchange(owner, action, data),
    do:
      Grounding.harbor_exchange(
        owner,
        @holding,
        expected(owner),
        action,
        Map.put(data, "purpose", "harbor-regard")
      )

  defp center(owner, action, data),
    do:
      Grounding.harbor_center_read(
        owner,
        @holding,
        expected(owner),
        Map.put(data, "purpose", "harbor-regard"),
        action
      )

  defp opposite("A"), do: "B"
  defp opposite("B"), do: "A"
end
