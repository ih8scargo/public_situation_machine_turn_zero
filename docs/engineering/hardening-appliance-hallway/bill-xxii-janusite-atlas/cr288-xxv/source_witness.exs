# Bill Green XXV CR-288 at a286e0b7. See entering-worked.md for the disposable database.
defmodule BillXXVCR288Connected do
  import ExUnit.Assertions
  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.Architecture.{
    AuthoredPlacement,
    CardRelationings,
    CollarRegistration,
    ConstitutionalAlignment,
    ProjectioningManifold,
    FurnishingSurface
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  def read(view, context, stage, five, nil) do
    request = access(view, context)
    placement = five.purchase_section.engaging_menting.authored_placement
    assert placement.material_point == nil and placement.material_datum == nil
    other = if stage.chart == "B", do: "A", else: "B"

    for chart <- [stage.chart, other, stage.chart] do
      read = pocket(view, request, chart)
      assert read.b58.receipt == five.receipt
      assert read.b58.material_point == nil
      assert request.diorama["conjoint_local"][chart]["purchasing"]["material_datum"] == nil
    end
  end

  def read(view, context, stage, five, original) do
    first = stage.chart
    second = if first == "B", do: "A", else: "B"
    request = access(view, context)
    placement = five.purchase_section.engaging_menting.authored_placement
    receipt = five.receipt

    assert request.diorama["conjoint_local"][first]["purchasing"]["receipt"] == receipt
    assert request.diorama["conjoint_local"][second]["purchasing"]["receipt"] == receipt
    before = pocket(view, request, first)
    opposite = pocket(view, request, second)
    after_read = pocket(view, request, first)
    assert before == after_read
    assert before.status == :ready and opposite.status == :ready
    assert before.binding == opposite.binding and before.pocket == opposite.pocket

    for {destination, read} <- [{first, before}, {second, opposite}] do
      assert read.b58.receipt == receipt
      owners = request.diorama["conjoint_local"][destination]["purchasing"]
      assert owners["grant"] == five.source.reference
      assert owners["extent"] == five.source.extent
      assert owners["material_datum"]["reference"] == placement.material_datum.reference
      assert owners["material_datum"]["chart"] == destination
      assert read.b58.material_datum.chart == destination
      assert read.b58.ordered_vertices == nil and read.b58.support == nil

      expected =
        AuthoredPlacement.reference(
          original,
          AuthoredPlacement.original_reference(original),
          destination
        )

      assert_close(read.b58.material_point, expected.point)
      assert_close(owners["material_point"], expected.point)
      assert_close(read.b58.material_datum.normal, expected.datum.normal)
      assert_close(owners["material_datum"]["normal"], expected.datum.normal)

      section = stage.path.selected_section

      assert %{frame: :receiving_local, mounted_face: nil, faces: [near, far]} =
               read.b58.source_material_faces

      assert read.b58.source_material_faces ==
               five.purchase_section.engaging_menting.source_material_faces

      assert Enum.map([near, far], & &1.address) == [:near, :far]
      assert near.vertices == Enum.map(section.ordered_ends.near, & &1.receiving)
      assert far.vertices == Enum.map(section.ordered_ends.far, & &1.receiving)
      assert read.b58.source_material_faces.extent == five.source.extent

      if destination == first do
        centers =
          Enum.map([near, far], fn face -> scale(Enum.reduce(face.vertices, &add/2), 0.25) end)

        [nc, fc] = centers

        IO.puts(
          "CR-288 source face order " <>
            Jason.encode!(%{
              chart_of_request: first,
              order: read.b58.source_material_faces.order,
              near: nc,
              far: fc,
              near_vertices: near.vertices,
              far_vertices: far.vertices,
              signed_center_offset: sub(fc, nc),
              near_normal: near.normal,
              far_normal: far.normal
            })
        )
      end

      for face <- [near, far] do
        assert %{normal: normal} = ProjectioningManifold.finite_basis(face.vertices)

        assert %{normal: reversed} =
                 ProjectioningManifold.finite_basis(Enum.reverse(face.vertices))

        assert_close(normal, face.normal)
        assert_close(reversed, scale(normal, -1))
      end

      assert_close(read.b58.center, sign(five.retained_four.point, first, destination))
      assert length(read.b58.corners) == 4

      Enum.zip_with(five.retained_four.corners, read.b58.corners, fn original_corner, signed ->
        assert_close(signed, sign(original_corner, first, destination))
      end)

      assert_close(sign(placement.material_point, first, destination), expected.point)
      assert expected.occurrence == placement.authored_occurrence
      assert expected.datum.chart == destination
      assert expected.datum.reference == placement.material_datum.reference

      assert_close(
        expected.datum.normal,
        vector(placement.material_datum.normal, first, destination)
      )

      if first != destination do
        assert norm(sub(placement.material_point, expected.point)) > 1.0
        refute expected.point == sign(expected.point, first, destination)
      end
    end

    render_hook(
      view,
      "ninth-pivot-reference",
      parameters(request, second)
      |> Map.merge(%{
        "election" => "twist",
        "binding" => opposite.binding,
        "point" => "center",
        "here" => 0.5,
        "across" => 0.5
      })
    )

    assert_reply(view, %{five_pocketing: %{twist: twist}})
    assert twist.status == :pretend and twist.material_attachment == nil
    assert twist.determinant == 1 and twist.inverse_error < @epsilon
    assert twist.ordered_four == opposite.b58.corners
    Enum.zip_with(twist.returned_four, twist.ordered_four, &assert_close/2)

    render_hook(
      view,
      "ninth-pivot-reference",
      Map.put(parameters(request, second), "revision", "stale")
    )

    assert_reply(view, %{five_pocketing: %{status: :source_held}})
  end

  def issued(cards, supplier_turn) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    outputs =
      for chart <- ~w(B A) do
        prepared =
          CollarRegistration.prospective(
            proposal,
            ConstitutionalAlignment.read(cards, chart),
            chart
          )

        assert [terminal, tip] = prepared["ytTowardYt"]
        assert [pin, in_tip] = prepared["xtTowardYt"]
        assert prepared["ytToXt"] == [in_tip, pin]
        assert [xt_from, xt_toward] = prepared["xtToXt"]
        assert_close(xt_from, pin)
        assert_in_delta norm(sub(xt_toward, xt_from)), 6, @epsilon
        assert abs(dot(sub(xt_toward, xt_from), sub(tip, terminal))) < @epsilon
        wrong = add(terminal, sub(in_tip, pin))
        assert norm(sub(wrong, in_tip)) > 0.01
        assert terminal == prepared["pinning"]["terminal"]
        assert_in_delta norm(sub(tip, terminal)), 6, @epsilon
        assert_close(sub(tip, terminal), sub(in_tip, pin))
        assert_close(sub(terminal, tip), sub(pin, in_tip))
        proposed_joint = CardRelationings.point([3, 2.4, -0.99], chart)
        assert norm(sub(terminal, proposed_joint)) > 0.01

        %{
          chart: chart,
          pin: pin,
          xt_toward: xt_toward,
          pin_to_terminal: norm(sub(terminal, pin)),
          substituted_tip_miss: norm(sub(wrong, in_tip)),
          from: terminal,
          toward: tip,
          joint_distance: norm(sub(terminal, proposed_joint))
        }
      end

    [b, a] = outputs
    assert_close(CardRelationings.native_point(b.from, "B"), a.from)
    assert_close(CardRelationings.native_point(b.toward, "B"), a.toward)
    purchase = ConstitutionalAlignment.purchase(supplier_turn, proposal["plane"])

    if purchase do
      exact_terminal = ConstitutionalAlignment.terminal(supplier_turn)
      assert_close(purchase["charts"]["B"]["from"], CardRelationings.point(exact_terminal, "B"))
      assert purchase["preceding"] == supplier_turn["index"]
      IO.puts("CR-288 exact predecessor comparison " <> Jason.encode!(purchase))
    end

    IO.puts("CR-288 issued Line " <> Jason.encode!(outputs))
  end

  def fold(view, packet, stage, five, has_original) do
    send_trial = fn action, fields ->
      args = Map.merge(packet, %{action: "trial", trial_action: action})
      render_hook(view, "at-rest-center-clip", Map.merge(args, fields))
    end

    send_trial.("read", %{})
    assert_reply(view, %{trial: %{stamp: stamp, marks: marks}})
    fields = %{trial_stamp: stamp, mark: List.last(marks)["identity"]}
    send_trial.("hold", fields)
    assert_reply(view, %{trial: %{phase: :held, original: local}})
    assert local.actual_material_point == nil

    send_trial.("fold", Map.put(fields, :angle, 30))

    if has_original do
      assert_reply(view, %{
        trial: %{phase: :fold, hinge: hinge, bound_five: scoped, relative: relative}
      })

      assert length(hinge.cells) == 16
      assert hinge.mounted_hinge == nil and hinge.exact_return == hinge.before
      assert scoped.scope.five_receipt == five.receipt
      assert scoped.material_datum.chart == stage.chart
      assert relative.h_source == :prepared_frame_center and relative.mount == nil
      send_trial.("fold", Map.put(fields, :angle, 90.1))
      assert_reply(view, %{refusal: refusal})
      assert is_binary(refusal)
    else
      assert_reply(view, %{refusal: refusal})
      assert is_binary(refusal)
    end

    exact = stage.center.corners
    send_trial.("back", fields)
    assert_reply(view, %{trial: %{phase: :returned, exact_four: ^exact, effect: :none}})
  end

  def reopened(view, context, chart, receipt) do
    request = access(view, context)
    assert pocket(view, request, chart).b58.receipt == receipt
  end

  def withdrawn(view, context, chart) do
    request = access(view, context)
    read = pocket(view, request, chart)
    assert read[:b58] == nil
  end

  defp access(view, context) do
    render_hook(view, "regard-ninth-diorama", %{
      source: context.source,
      generation: to_string(context.generation)
    })

    assert [json] =
             view
             |> render()
             |> LazyHTML.from_fragment()
             |> LazyHTML.query_by_id("diorama-dimensional")
             |> LazyHTML.attribute("data-dimensional")

    diorama = Jason.decode!(json)
    %{diorama: diorama, access: diorama["access"], revision: diorama["digest"]}
  end

  defp parameters(request, chart) do
    Map.merge(request.access, %{
      "action" => "five-pocketing",
      "election" => "regard",
      "visibility" => "own",
      "revision" => request.revision,
      "chart" => chart
    })
  end

  defp pocket(view, request, chart) do
    render_hook(view, "ninth-pivot-reference", parameters(request, chart))
    assert_reply(view, %{five_pocketing: pocket})
    pocket
  end

  defp sign(point, first, second) do
    point |> CardRelationings.native_point(first) |> CardRelationings.point(second)
  end

  defp vector(direction, first, second) do
    second_origin = sign([0, 0, 0], first, second)
    sub(sign(direction, first, second), second_origin)
  end

  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end

defmodule BillXXVCR288Geometry do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestNettingSweep,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ConstitutionalAlignment,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, dot: 2, norm: 1, unit: 1]

  @epsilon 1.0e-9

  test "E is the signed fold encounter and its reverse carries two tangents" do
    theta = :math.pi() / 8
    u = [:math.cos(theta), :math.sin(theta), 0]
    v = [-:math.sin(theta), :math.cos(theta), 0]
    center = [2, 2, 0]
    sqrt_two = :math.sqrt(2)
    early = 2 - sqrt_two
    lift = 0.010 * (sqrt_two - 1)
    yt0 = add(center, sub(u, v))
    xt = sub(center, add(u, v))
    here = sub(yt0, scale(u, early))
    yt = %{point: add(yt0, [0, 0, lift]), address: :yt}
    e = %{point: here, address: :crease}
    xt = %{point: xt, address: :xt}

    assert_close(here, [2.76536686473, 1.23463313527, 0])
    assert_in_delta Enum.at(here, 0) + Enum.at(here, 1), 4, @epsilon
    assert_in_delta early / 2, 1 - 1 / sqrt_two, @epsilon
    assert_in_delta norm(sub(xt.point, e.point)), sqrt_two, @epsilon
    assert_in_delta norm(sub(yt0, here)), early, @epsilon

    midpoint = scale(add(yt.point, e.point), 0.5)
    assert_in_delta Enum.at(midpoint, 2), 0.002071067811865475, @epsilon
    assert Enum.at(e.point, 2) == Enum.at(xt.point, 2)
    incoming = sub(e.point, yt.point)
    outgoing = sub(xt.point, e.point)
    assert_in_delta Enum.at(incoming, 2), -lift, @epsilon
    assert Enum.at(outgoing, 2) == 0
    assert norm(incoming) > early

    source = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "constitutional:HERE"))
    origin = hd(source["boundary"])
    axes = [source["u"], source["v"], source["normal"]]

    sign_local = fn point, chart ->
      CardThreshold.resolve(
        point,
        CardRelationings.point(origin, chart),
        Enum.map(axes, &ClaspedSections.vector(&1, chart))
      )
    end

    results =
      for chart <- ~w(B A) do
        signed = Enum.map([yt, e, xt], &{&1.address, sign_local.(&1.point, chart)})
        assert [{:yt, y}, {:crease, f}, {:xt, x}] = signed
        forward = [unit(sub(f, y)), unit(sub(x, f))]
        reverse = [unit(sub(f, x)), unit(sub(y, f))]

        Enum.zip_with(Enum.reverse(forward), reverse, fn before, after_read ->
          assert_close(after_read, scale(before, -1))
        end)

        angle = :math.acos(dot(hd(forward), List.last(forward))) * 180 / :math.pi()
        assert_in_delta angle, :math.atan2(lift, early) * 180 / :math.pi(), 1.0e-8
        fold = AtRestBendingableOne.fold(chart, 30)
        assert fold.diagonals.b.control.standing == :shared_crease
        assert fold.diagonals.b.control.normal == nil
        assert fold.mounted_hinge == nil
        %{chart: chart, point: f, tangents: forward, reciprocal: reverse, bend: angle}
      end

    IO.puts(
      "CR-288 E " <> Jason.encode!(results ++ [%{near_3d: norm(incoming), near_plan: early}])
    )
  end

  test "only the strict finite last-point event enters the locative Detent lane" do
    # Use the public sweep sampler with a bounded PRETEND framing interval.
    # The ordinary Native suite separately revalidates the real elected LOCK.
    state = %{finite: true, travel: 0.12, scores: [-0.04, 0.02, 0.04], last_contact: 0.04}
    assert %{full: false, meeting: false} = AtRestNettingSweep.sample(state, 0.0, 0.04)
    assert %{full: false, meeting: false} = AtRestNettingSweep.sample(state, 0.04, 0.04)
    assert %{full: true, meeting: true} = AtRestNettingSweep.sample(state, 0.04, 0.05)
    assert %{full: true, meeting: false} = AtRestNettingSweep.sample(state, 0.05, 0.05)
    assert %{full: false, meeting: false} = AtRestNettingSweep.sample(state, 0.05, 0.0)
    assert %{full: true, meeting: false} = AtRestNettingSweep.sample(state, 0.06, 0.05)
    assert AtRestNettingSweep.sample(%{state | finite: false}, 0.04, 0.05) == nil
    assert AtRestNettingSweep.sample(state, 0.04, 0.13) == nil
  end

  test "outgoing XT angle references the prior needle terminal and signs about its own axis" do
    previous = [1, 0, 0]
    succeeding = unit([1, 0, 1])
    terminal = [3.0, 2.4, -1.0]
    substitute = [3.0, 2.4, -0.99]

    prior = %{
      "index" => 1,
      "origin" => substitute,
      "surface" => %{"bearing" => previous},
      "plane" => %{
        "basis" => [previous, [0, 0, 1], [0, -1, 0]],
        "needle" => %{"toward" => terminal}
      }
    }

    receiver = %{"basis" => [succeeding, unit([-1, 0, 1]), [0, -1, 0]]}

    assert %{"preceding" => 1, "charts" => charts} =
             ConstitutionalAlignment.purchase(prior, receiver)

    for chart <- ~w(B A) do
      c = charts[chart]
      assert_close(c["from"], CardRelationings.point(terminal, chart))
      assert norm(sub(c["from"], CardRelationings.point(substitute, chart))) > 0.009
      assert abs(dot(c["inherited"], c["axis"])) < @epsilon
      assert abs(dot(c["toward"], c["axis"])) < @epsilon
      assert_in_delta abs(c["signedDegrees"]), 45, @epsilon
    end

    assert_in_delta charts["B"]["signedDegrees"], charts["A"]["signedDegrees"], @epsilon

    assert nil ==
             ConstitutionalAlignment.purchase(prior, %{
               "basis" => [[0, 1, 0], [1, 0, 0], [0, 0, -1]]
             })

    weak_reversed = [
      terminal,
      add(terminal, [1, 0, 0]),
      add(terminal, [1, 1, 0]),
      add(terminal, [0, 1, 0])
    ]

    assert %{normal: normal} = ProjectioningManifold.finite_basis(weak_reversed)
    assert %{normal: reversed} = ProjectioningManifold.finite_basis(Enum.reverse(weak_reversed))
    assert_close(reversed, scale(normal, -1))
    IO.puts("CR-288 outgoing XT candidate " <> Jason.encode!(charts))
  end

  defp assert_close(a, b),
    do: assert(norm(sub(a, b)) < @epsilon, "#{inspect(a)} vs #{inspect(b)}")
end

Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR288OrdinaryWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStringing,
    AuthoredPlacement,
    AtRestScene,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    FurnishingSurface,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [norm: 1, sub: 2]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_xxv_cr288")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => database
    }

    previous = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    old_routes = Application.fetch_env(@app, :dev_routes)
    old_launch = Application.fetch_env(@app, :private_machine)
    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)

    Application.put_env(@app, :private_machine,
      database: database,
      synthetic_restep: false,
      constitutional_succession: true
    )

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      restore(:dev_routes, old_routes)
      restore(:private_machine, old_launch)
    end)

    :ok
  end

  test "B author to A recipient retains one owned original through both signed starts", %{
    conn: conn
  } do
    exercise(conn, "B", ["A", "B"])
  end

  test "A author to B recipient independently retains one owned original through both signed starts",
       %{conn: conn} do
    exercise(conn, "A", ["B", "A"])
  end

  test("B author starts in chart B", %{conn: conn}, do: exercise(conn, "B", ["B", "A"]))
  test("A author starts in chart A", %{conn: conn}, do: exercise(conn, "A", ["A", "B"]))

  test "an absent original stays absent in both charts", %{conn: conn} do
    exercise(conn, "B", ["B", "A"], false)
  end

  defp exercise(conn, author_chart, charts), do: exercise(conn, author_chart, charts, true)

  defp exercise(conn, author_chart, charts, elected?) do
    author = Fixture.profile()
    recipient = Fixture.profile()
    stranger = Fixture.profile()
    refute author.owner == recipient.owner

    prepare(recipient, "Receiver's own authored frame")
    save(recipient)
    author_file = prepare(author, "ABNNxxA authored source and ordered marks")
    authored_draft = cards(author)
    source_frame = FurnishingSurface.ordinary_proposal(authored_draft)["authoringFrame"]

    assert %{
             "plane" => %{"center" => center, "basis" => axes},
             "region" => region,
             "revision" => revision
           } = source_frame

    ledger = FurnishingSurface.read(authored_draft)["authoredMarks"]
    assert ledger["revision"] == revision and ledger["region"] == region
    [first, second] = Enum.slice(ledger["marks"], 2, 2)
    assert {first["mark"], second["mark"]} == {"N", "N"}
    assert {first["address"], second["address"]} == {3, 4}
    refute first["identity"] == second["identity"]
    verify_formula(center, axes)

    # This deliberately seeds only the supplier's separate antecedent.
    launch = Application.fetch_env!(@app, :private_machine)

    original =
      try do
        Application.put_env(@app, :private_machine, Keyword.put(launch, :synthetic_restep, true))
        acquire(author, author_chart, elected?)
      after
        Application.put_env(@app, :private_machine, launch)
      end

    refute AtRestRestep.synthetic?()

    supplier_turn = TheatreStanding.current_turn(cards(author))
    assert supplier_turn["index"] == 1

    assert %{"standing" => "bound", "record" => authored_origin} =
             AuthoredOrigin.read(cards(author))

    assert authored_origin["authoredRevision"] == revision
    assert authored_origin["descriptor"]["id"] == author_file["id"]
    assert authored_origin["acquisition"]["turn"] == 1
    assert supplier_turn["reciprocalSuccession"]["authoredPlacement"] == original
    invitation = offer(author, recipient, author_chart)

    assert {:ok, %{received: content}} =
             cartridge(recipient, "receive", cartridge_offer(author, recipient, true))

    assert {:ok, %{guard: guard}} = exchange(recipient, "metadata", invitation)
    response = Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
    assert {:ok, %{receipt: hailing}} = exchange(recipient, "respond", response)
    [start | _] = charts

    assert %{bearing: %{degrees: bearing}} =
             Grounding.here_engaging(recipient.token, @holding, expected(recipient), start)

    assert {:ok, _} =
             Fixture.event(recipient.token, "ordinary_square", %{
               "index" => 3,
               "bearing" => bearing
             })

    packet = stage_packet(invitation, hailing, start)
    assert {:ok, %{stage: _}} = exchange(recipient, "stage-center", packet)
    assert {:ok, %{ordinary_five: elected}} = center(recipient, packet, "elect-five")
    assert {:error, _} = center(recipient, packet, "elect-five")
    assert {:error, :unauthorized_pathway} = center(stranger, packet, "read-five")
    before = snapshot(recipient)

    observations =
      Enum.map(charts, fn chart ->
        restored = authenticate(recipient)
        packet = stage_packet(invitation, hailing, chart)
        assert {:ok, %{stage: stage}} = center(restored, packet, "read-center")
        assert {:ok, %{ordinary_five: five}} = center(restored, packet, "read-five")
        assert stage.path.receipt == content["id"] and stage.path.term == content["digest"]
        verify_receiving(stage, five, elected, author_file, original)
        other_chart = if chart == "A", do: "B", else: "A"

        assert {:error, :unauthorized_pathway} =
                 center(restored, Map.put(packet, "chart", other_chart), "read-five")

        assert {:error, :unauthorized_pathway} =
                 center(restored, Map.put(packet, "term", "superseded term"), "read-five")

        view = mount_receiver(conn, restored)
        request = stage_view(view, packet, stage.registration)
        BillXXVCR288Connected.read(view, request, stage, five, original)

        if chart == start do
          BillXXVCR288Connected.issued(cards(restored), supplier_turn)
          BillXXVCR288Connected.fold(view, request, stage, five, not is_nil(original))
        end

        try_return(view, request, stage)
        # A new live mount restores the elected receipt from the authorized source.
        reloaded = mount_receiver(conn, authenticate(recipient))
        renewed = stage_view(reloaded, packet, stage.registration)
        render_hook(reloaded, "at-rest-incoming-five", Map.put(renewed, :action, "read-five"))
        assert_reply(reloaded, %{ordinary_five: ^five})
        BillXXVCR288Connected.reopened(reloaded, renewed, chart, five.receipt)
        {chart, {five, reloaded, renewed, packet}}
      end)
      |> Map.new()

    {a, _, _, _} = observations["A"]
    {b, _, _, _} = observations["B"]
    assert a.receipt == b.receipt and a.screen == b.screen

    Enum.zip_with(
      [b.retained_four.point | b.retained_four.corners],
      [a.retained_four.point | a.retained_four.corners],
      fn p, q -> assert_close(CardRelationings.native_point(p, "B"), q) end
    )

    assert snapshot(recipient) == before
    assert {:ok, %{withdrawn: true}} = exchange(author, "withdraw", invitation)

    for chart <- charts do
      {_five, view, signed, packet} = observations[chart]
      render_hook(view, "at-rest-incoming-five", Map.put(signed, :action, "return-five"))
      assert_reply(view, %{refusal: reason})
      assert is_binary(reason)
      fresh = authenticate(recipient)
      assert {:error, :unauthorized_pathway} = center(fresh, packet, "read-five")
      after_reload = mount_receiver(conn, fresh)
      context = current_context(after_reload)

      render_hook(
        after_reload,
        "at-rest-harbor-exchange",
        context
        |> Map.merge(packet)
        |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
      )

      assert_reply(after_reload, %{refusal: refused})
      assert is_binary(refused)
      BillXXVCR288Connected.withdrawn(after_reload, context, chart)
    end

    assert snapshot(recipient) == before
    assert TheatreStanding.current_turn(cards(recipient)) == nil
    assert TheatreStanding.current_turn(cards(author)) == supplier_turn

    IO.puts(
      "CR-288 ordinary author chart #{author_chart}, receiving start #{start}: #{Enum.join(charts, ", ")} starts, reentry and withdrawal passed"
    )
  end

  defp verify_receiving(stage, five, elected, file, nil) do
    assert stage.turn == 0 and stage.acquisition == nil
    assert five.receipt == elected.receipt and five.screen == elected.screen
    assert five.source.file["id"] == file["id"]
    assert five.retained_four == Map.take(stage.center, [:point, :corners])
    placement = five.purchase_section.engaging_menting.authored_placement
    assert placement.first_missing == ["material_point", "material_datum"]
    assert placement.material_point == nil and placement.material_datum == nil
    refute AuthoredPlacement.reference(nil, nil, stage.chart)
  end

  defp verify_receiving(stage, five, elected, file, original) do
    assert stage.turn == 0 and stage.acquisition == nil
    assert five.receipt == elected.receipt and five.screen == elected.screen
    assert five.source.extent == [3, 10]
    assert String.starts_with?(five.source.particular, "NN")
    assert five.source.file["id"] == file["id"]
    assert five.retained_four == Map.take(stage.center, [:point, :corners])

    assert Map.keys(five.source) |> Enum.sort() == [
             :extent,
             :file,
             :particular,
             :reference,
             :turn
           ]

    joined = five.purchase_section.engaging_menting
    placement = joined.authored_placement
    assert placement.scope.author != placement.scope.recipient
    assert placement.scope.five_receipt == five.receipt and placement.scope.screen == five.screen
    assert placement.scope.extent == [3, 10]
    assert placement.scope.source.term == five.term and placement.scope.source.road == five.road
    assert placement.prepared_center == stage.center.point
    assert joined.first_missing == "ordered_vertices"
    assert placement.authored_occurrence["identity"] == original["mark"]["identity"]
    assert placement.authored_occurrence["address"] == 7
    assert placement.material_datum.reference == original["datum"]
    assert Enum.sort(Map.keys(placement.material_datum)) == [:chart, :normal, :reference]
    assert_close(placement.material_point, CardRelationings.point(original["point"], stage.chart))
    assert placement.out_reading.effect == :none
    assert placement.out_reading.return == stage.center.corners

    attachment = five.purchase_section.zero_i.purchasing_surface.five_mounting
    assert attachment.receipt == five.receipt and attachment.grant == five.source.reference
    assert attachment.material_point == placement.material_point
    assert attachment.material_datum == placement.material_datum
    assert attachment.material_contract.first_missing == "ordered_vertices"
    assert is_nil(attachment.ordered_vertices) and is_nil(attachment.support)

    station = five.purchase_section.station_registration
    assert station.first_missing == "ordered_vertices"
    assert station.actual_material.knowledge == :known
    assert station.actual_datum.knowledge == :known

    ribbon = joined.ribbon_joint
    assert ribbon.first_missing == "same_occurrence_ordered_carrier_and_face"
    assert is_nil(ribbon.selected_carrier) and is_nil(ribbon.authorized_mount)
    assert stage.station_registration.ribbon_registration.passage.pin.original == nil
    assert joined.acquisition == nil
    refute Map.has_key?(placement.scope, :authoring_frame)
    refute Map.has_key?(placement.scope.source, :authoring_frame)
  end

  defp verify_formula(origin, axes) do
    for [q, label] <- [[[0, 0, 0], :center], [[0.19, -0.13, 0], :off_center]] do
      point = CardThreshold.resolve(q, origin, axes)
      assert_close(CardThreshold.chart(point, origin, axes), q)
      if label == :center, do: assert_close(point, origin), else: refute(point == origin)

      b = CardRelationings.point(point, "B")
      signed_origin = CardRelationings.point(origin, "B")
      signed_axes = Enum.map(axes, &ClaspedSections.vector(&1, "B"))
      assert_close(CardThreshold.resolve(q, signed_origin, signed_axes), b)
      assert_close(CardThreshold.chart(b, signed_origin, signed_axes), q)
      assert_close(CardRelationings.native_point(b, "B"), point)

      if label == :off_center do
        [u, v, w] = signed_axes
        wrong = CardThreshold.resolve(q, signed_origin, [u, Enum.map(v, &(-&1)), w])
        assert norm(sub(wrong, b)) > 0.2
      end
    end
  end

  defp mount_receiver(conn, recipient) do
    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr288-review-fixture",
      "tenth_machine_owner" => recipient.token,
      "steward_profile_name" => recipient.name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    view
  end

  defp current_context(view) do
    source = Enum.find(AtRestScene.read().things, &(&1.id == "ninth-perch")).source
    render_hook(view, "at-rest-context", %{"restore" => "ninth-perch", "source" => source})
    assert_reply(view, %{context: %{selected: %{source: ^source}} = current})

    current
    |> Map.take([:scope, :geometry_revision, :receiver_revision, :generation])
    |> Map.put(:source, source)
  end

  defp stage_view(view, packet, registration) do
    context = current_context(view)

    render_hook(
      view,
      "at-rest-harbor-exchange",
      context
      |> Map.merge(packet)
      |> Map.merge(%{action: "stage-center", purpose: "harbor-regard"})
    )

    assert_reply(view, %{stage: %{registration: ^registration}, center_clip: clip})
    Map.merge(context, %{chart: packet["chart"], reference: clip})
  end

  defp try_return(view, request, stage) do
    retain = %{target: "monitor-reliable", action: "reference", phase: "preview"}
    render_hook(view, "at-rest-center-clip", Map.merge(request, retain))

    assert_reply(view, %{
      reference_phase: :preview,
      reference_stamp: stamp,
      reference_read: monitor
    })

    restore = [stage.center.point]
    assert monitor.out_reading.return == restore

    exchange = %{target: "finished-table", phase: "hold", reference_stamp: stamp}
    render_hook(view, "at-rest-center-clip", Map.merge(request, Map.merge(retain, exchange)))
    assert_reply(view, %{out_reading: %{after: nil, return: ^restore}})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, Map.merge(retain, %{phase: "hold", reference_stamp: stamp}))
    )

    assert_reply(view, %{reference_phase: :held, reference_stamp: hold})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, Map.merge(retain, %{phase: "regard", reference_stamp: hold}))
    )

    assert_reply(view, %{reference_read: ^monitor})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(request, Map.merge(retain, %{target: "finished-table"}))
    )

    assert_reply(view, %{reference_phase: :preview, reference_read: table})
    assert table.from == monitor.from and table.toward != monitor.toward
    assert table.out_reading.effect == :none and table.out_reading.return == restore

    render_hook(view, "at-rest-incoming-five", Map.put(request, :action, "return-five"))
    four = Map.take(stage.center, [:point, :corners])
    assert_reply(view, %{returned: ^four})
  end

  defp authenticate(profile) do
    assert {:ok, token} =
             CoStewardingProfile.authenticate(profile.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    %{profile | token: token}
  end

  defp assert_close(left, right), do: assert(norm(sub(left, right)) < @tolerance)

  defp snapshot(profile), do: Repo.get!(Standing, profile.owner)

  defp cartridge_offer(from, toward, acquired) do
    request = %{"pupil" => toward.name, "purpose" => "situation-pathway"}

    assert {:ok, %{prepared: prepared}} =
             Grounding.situation_pathway(
               from.token,
               @holding,
               expected(from),
               "preview",
               Map.put(request, "acquired", acquired)
             )

    assert {:ok, %{invitation: invitation}} =
             Grounding.situation_pathway(
               from.token,
               @holding,
               expected(from),
               "offer",
               Map.put(request, "prepared", prepared)
             )

    invitation
  end

  defp cartridge(profile, action, invitation),
    do:
      Grounding.situation_pathway(profile.token, @holding, expected(profile), action, %{
        "invitation" => invitation
      })

  defp restore(key, {:ok, value}), do: Application.put_env(@app, key, value)
  defp restore(key, :error), do: Application.delete_env(@app, key)

  defp expected(profile) do
    {:ok, state} = Grounding.read(profile.token)
    [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
  end

  defp cards(profile), do: Grounding.diorama_standing(profile.token).cards

  defp prepare(profile, text) do
    native = cards(profile)
    candidate = InauguralComingAboard.successor_candidate(native)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        native,
        Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             Fixture.event(profile.token, "inaugural_successor", %{
               "lock" => lock,
               "face" => "A",
               "expected_sequence" => native["sequence"],
               "expected_holding" => @holding
             })

    assert {:ok, _, file} =
             Grounding.ordinary_resources(profile.token, @holding, ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(profile.token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    file
  end

  defp save(profile) do
    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

      assert {:ok, _} =
               operate(profile, read, "save", %{
                 "locality" => locality,
                 "digest" => read["stringRevision"]
               })
    end
  end

  defp acquire(profile, _chart, false) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    commit_supplier(profile)
    nil
  end

  defp acquire(profile, chart, true) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    native = cards(profile)
    proposal = FurnishingSurface.ordinary_proposal(native)

    assert %{stamp: stamp, marks: marks, original: nil} =
             AuthoredPlacement.draft(native, proposal)

    [first, elected] = Enum.filter(marks, &(&1["mark"] == "A"))
    assert {first["address"], elected["address"]} == {1, 7}
    refute first["identity"] == elected["identity"]
    local = if chart == "A", do: [0, 0, 0], else: [0.125, -0.1, 0]

    election = %{
      "occasion" => FurnishingSurface.ordinary_occasion(native),
      "placement_stamp" => stamp,
      "mark" => elected["identity"],
      "local" => local
    }

    assert {:error, _} =
             AtRestStringing.elect_original_point(
               profile.token,
               native,
               @holding,
               expected(profile),
               Map.put(election, "local", [40, 0, 0])
             )

    assert {:ok, elected_cards} =
             AtRestStringing.elect_original_point(
               profile.token,
               native,
               @holding,
               expected(profile),
               election
             )

    repeat = Map.put(election, "occasion", FurnishingSurface.ordinary_occasion(elected_cards))

    assert {:ok, ^elected_cards} =
             AtRestStringing.elect_original_point(
               profile.token,
               cards(profile),
               @holding,
               expected(profile),
               repeat
             )

    assert {:error, _} =
             AtRestStringing.elect_original_point(
               profile.token,
               cards(profile),
               @holding,
               expected(profile),
               Map.put(repeat, "mark", first["identity"])
             )

    supplied = commit_supplier(profile)
    original = get_in(supplied, ["reciprocalSuccession", "authoredPlacement"])
    assert original["local"] == local
    assert original["mark"]["identity"] == elected["identity"]
    original
  end

  defp commit_supplier(profile) do
    save(profile)
    arm(profile)
    assert {:ok, lock} = AtRestRestep.lock(profile.token, cards(profile), @holding)

    assert {:ok, _} =
             AtRestRestep.sweep(profile.token, cards(profile), @holding, lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = supplied = TheatreStanding.current_turn(cards(profile))
    assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
    supplied
  end

  defp arm(profile) do
    assert {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

    assert {:ok, staged} =
             operate(profile, read, "pending", %{
               "locality" => "two",
               "draft" => read["record"]["two"]["id"]
             })

    pending = staged["record"]["pending"]

    assert {:ok, _} =
             operate(profile, staged, "elect", %{
               "pending" => pending["id"],
               "receiver" => pending["preparedReceiver"]
             })
  end

  defp operate(profile, read, action, params) do
    fields = %{
      "action" => action,
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"]
    }

    Grounding.rooming_operation(profile.token, :ft, @holding, nil, Map.merge(fields, params))
  end

  defp offer(a, b, chart) do
    request = %{"kind" => "acquired", "chart" => chart}
    assert {:ok, %{harbor: own}} = exchange(a, "own", request)

    {first, first_meta} = select_range(a, request, own, 3, 1)
    {second, second_meta} = select_range(a, request, first, 4, 1)
    assert first_meta.particular == second_meta.particular
    assert first_meta.extent == [3, 3] and second_meta.extent == [4, 4]
    assert first_meta.reference != second_meta.reference
    assert first.occasion != second.occasion

    assert {:error, :unauthorized_pathway} =
             exchange(
               a,
               "inquire",
               Map.merge(request, %{
                 "binding" => second.source,
                 "occasion" => first.occasion,
                 "bearing" => "provision",
                 "start" => 4,
                 "count" => 1
               })
             )

    {chosen, _} = select_range(a, request, second, 3, 8)

    offer =
      Map.merge(request, %{
        "binding" => chosen.source,
        "occasion" => chosen.occasion,
        "includeSection" => true,
        "pupil" => b.name
      })

    assert {:ok, %{guard: grant}} = exchange(a, "prepare", offer)
    assert {:ok, %{invitation: token}} = exchange(a, "hail", Map.put(offer, "guard", grant))
    %{"invitation" => token}
  end

  defp select_range(profile, request, prior, start, count) do
    selection =
      Map.merge(request, %{
        "binding" => prior.source,
        "occasion" => prior.occasion,
        "bearing" => "provision",
        "start" => start,
        "count" => count
      })

    assert {:ok, %{guard: guard, proposed: proposed}} = exchange(profile, "inquire", selection)

    assert {:ok, %{harbor: chosen}} =
             exchange(profile, "fashion", Map.put(selection, "guard", guard))

    {chosen, proposed}
  end

  defp stage_packet(invitation, receipt, chart) do
    Map.merge(invitation, %{
      "chart" => chart,
      "registration" => receipt.registration,
      "center" => receipt.projected_hailing.charts[chart].own_two
    })
  end

  defp exchange(profile, action, fields),
    do:
      Grounding.harbor_exchange(
        profile.token,
        @holding,
        expected(profile),
        action,
        Map.put(fields, "purpose", "harbor-regard")
      )

  defp center(profile, fields, action),
    do:
      Grounding.harbor_center_read(
        profile.token,
        @holding,
        expected(profile),
        Map.put(fields, "purpose", "harbor-regard"),
        action
      )
end
