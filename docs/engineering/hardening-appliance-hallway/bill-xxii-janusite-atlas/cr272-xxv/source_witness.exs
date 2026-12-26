Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVCR272SourceWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEmbodiedCob,
    AtRestRestep,
    CardRelationings,
    InauguralComingAboard,
    ProjectioningManifold,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZero.Workshop.GroceryFurnishing

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero
  @holding "personal"
  @tolerance 1.0e-9

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_cr272_xxv_")

    env = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => database
    }

    previous = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    old_routes = Application.fetch_env(@app, :dev_routes)
    old_launch = Application.fetch_env(@app, :private_machine)
    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)
    Application.put_env(@app, :private_machine, database: database, synthetic_restep: true)

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      restore(:dev_routes, old_routes)
      restore(:private_machine, old_launch)
    end)

    :ok
  end

  test "authenticated B returns to the same native B58 and exact own Line, with the point-to-Line join held" do
    b = Fixture.profile()
    a = Fixture.profile()
    b_file = prepare(b, "B's synthetic prepared germ")
    a_file = prepare(a, "A repeated A · same File")
    acquire(a)
    save(b)

    invitation = offer(a, b)
    assert {:ok, %{guard: guard}} = exchange(b, "metadata", invitation)

    assert {:ok, %{receipt: receipt}} =
             exchange(
               b,
               "respond",
               Map.merge(invitation, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert %{wall_facing: nil, bearing: %{degrees: bearing}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert {:ok, _} =
             Fixture.event(b.token, "ordinary_square", %{"index" => 3, "bearing" => bearing})

    b_packet = stage_packet(invitation, receipt, "B")
    assert {:ok, %{stage: _}} = exchange(b, "stage-center", b_packet)
    assert {:error, _} = center(b, b_packet, "read-five")
    assert {:ok, %{ordinary_five: elected}} = center(b, b_packet, "elect-five")
    assert {:error, _} = center(b, b_packet, "elect-five")
    assert {:error, _} = center(a, b_packet, "read-five")

    assert %{receiving_course: %{tf_aperture: tf}} =
             Grounding.here_engaging(b.token, @holding, expected(b), "B")

    assert tf.square == nil and tf.gate.standing == :held
    assert tf.closure.tunnel_swing == nil

    a_before = Repo.get!(Standing, a.owner)
    a_cards = cards(a)
    b_cards = cards(b)
    assert {:ok, current_line} = line(b, "B", "durable-read")

    assert {:ok, first} =
             line(
               b,
               "B",
               "durable-place",
               elect_line(current_line, "One exact synthetic B Line revision.")
             )

    assert {:ok, second} =
             line(b, "B", "durable-place", elect_line(first, "A new synthetic B Line revision."))

    assert first.placement["line"] == second.placement["line"]
    assert first.placement["source_binding"] == second.placement["source_binding"]
    assert second.placement["supersedes"] == first.placement["id"]

    assert {:ok, replayed} =
             line(b, "B", "durable-place", elect_line(first, "A new synthetic B Line revision."))

    assert replayed.replayed and replayed.election_receipt == second.election_receipt
    refute second.placement["id"] == first.placement["id"]

    assert {:error, :line_revision_held} =
             line(
               b,
               "B",
               "durable-place",
               elect_line(first, "A different proposal on the stale revision.")
             )

    assert {:error, :line_source_held} =
             line(a, "A", "durable-place", elect_line(second, "Foreign synthetic Line."))

    b_before_read = Repo.get!(Standing, b.owner)
    assert {:ok, %{ordinary_five: b_five}} = center(b, b_packet, "read-five")
    assert %{receipt: receipt_id, retained_four: local_four} = b_five
    assert elected.receipt == receipt_id
    assert elected.retained_four == local_four
    b_attachment = b_five.purchase_section.zero_i.purchasing_surface.five_mounting
    assert b_attachment.seat.occasion == second.placement["own_provenance"]["seat_occasion"]
    assert b_attachment.recipient.frame == second.placement["own_provenance"]["frame"]
    assert b_attachment.recipient.holding == second.placement["own_provenance"]["holding"]
    provenance = second.placement["own_provenance"]

    assert b_attachment.recipient.file == b_file["id"]
    assert b_attachment.recipient.file_revision == b_file["revision"]
    assert b_attachment.recipient.file_revision == provenance["file_revision"]
    refute b_attachment.recipient.file == provenance["file"]
    refute b_five.source.file["id"] == provenance["file"]
    refute Map.has_key?(second.placement, "material_point")

    assert %{files: %{prepared: %{status: "registered", file: occurrence, revision: revision}}} =
             Grounding.groundward_registration(b.token, @holding, expected(b))

    assert occurrence == provenance["file"] and revision == provenance["file_revision"]

    assert b_attachment.material_contract.first_missing == "material_point"
    assert is_nil(b_five.purchase_section.observationing_five.particular_point)
    assert is_nil(b_five.purchase_section.elected_face)

    assert Enum.all?(
             Map.take(b_attachment, [
               :material_point,
               :ordered_vertices,
               :seat_transform,
               :support
             ]),
             fn {_key, value} -> is_nil(value) end
           )

    assert {:ok, %{stage: b_stage}} = center(b, b_packet, "read-center")
    a_packet = stage_packet(invitation, receipt, "A")
    assert {:ok, %{ordinary_five: returned_five}} = center(b, a_packet, "read-five")
    assert returned_five.receipt == receipt_id
    assert returned_five.screen == b_five.screen
    assert {:ok, %{stage: a_stage}} = center(b, a_packet, "read-center")
    assert b_stage.direction == a_stage.direction
    assert b_stage.path.term == a_stage.path.term
    assert b_stage.registration == a_stage.registration
    assert b_stage.six.landinging.revision == a_stage.six.landinging.revision
    assert b_stage.acquisition == nil and a_stage.acquisition == nil

    assert norm(
             sub(CardRelationings.native_point(b_stage.center.point, "B"), a_stage.center.point)
           ) < @tolerance

    assert norm(
             sub(
               CardRelationings.native_point(b_attachment.seat.signed, "B"),
               b_attachment.seat.native
             )
           ) < @tolerance

    IO.inspect({b_attachment.seat.native, b_attachment.seat.signed, b_stage.center.point},
      label: "B58 fixed Seat and signed CENTER"
    )

    compare_point(b_stage, a_stage)

    assert {:error, _} =
             center(b, Map.update!(b_packet, "center", &add(&1, [0.01, 0, 0])), "read-five")

    assert {:error, _} =
             center(b, Map.put(b_packet, "registration", "other-registration"), "read-five")

    assert {:ok, readback} = line(b, "B", "durable-read")
    assert readback == Map.drop(second, [:election_receipt])
    assert Repo.get!(Standing, b.owner) == b_before_read
    assert Repo.get!(Standing, a.owner) == a_before
    assert cards(b) == b_cards
    assert cards(a) == a_cards

    assert {:ok, token} =
             CoStewardingProfile.authenticate(b.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    renewed = %{b | token: token}
    assert {:ok, %{ordinary_five: ^returned_five}} = center(renewed, a_packet, "read-five")
    assert {:ok, after_login} = line(renewed, "A", "durable-read")
    assert after_login.binding == second.binding
    assert after_login.placement == second.placement
    assert after_login.history == [first.placement, second.placement]
    assert after_login.condition == second.condition
    assert after_login.own_lanterning == second.own_lanterning
    assert is_nil(after_login.condition)

    assert {:ok, _, ^b_file} =
             Grounding.ordinary_resources(token, @holding, ["garden"], "garden-notes", 0)

    assert {:ok, _, ^a_file} =
             Grounding.ordinary_resources(a.token, @holding, ["garden"], "garden-notes", 0)

    authored = "B's synthetic prepared germ"
    b_other = select_file(renewed, ["garden", "plans"], "garden-log", authored)
    refute b_other == b_file
    assert {:ok, other_line} = line(renewed, "B", "durable-read")
    assert other_line.native == second.native
    assert other_line.binding != second.binding and other_line.placement == nil

    assert {:error, :line_source_held} =
             line(renewed, "B", "durable-place", elect_line(second, "Old occurrence refused."))

    assert ^b_file = select_file(renewed, ["garden"], "garden-notes", authored)
    assert {:ok, new_occurrence} = line(renewed, "B", "durable-read")
    assert new_occurrence.native == second.native and new_occurrence.binding != second.binding
    assert new_occurrence.placement == nil
    assert Repo.get!(Standing, a.owner) == a_before
  end

  test "the same prepared ingredient address does not turn B's typed contribution into a spatial choice" do
    prep = ingredient("B/preparation/1", 300, "g", "recipe-r1")
    second = ingredient("B/preparation/2", 300, "g", "recipe-r1")
    original = ingredient("B/provision", 400, "g", "provision-r1")
    revision = ingredient("B/provision", 125, "g", "provision-r2")
    a = ingredient("A/preparation/1", 300, "g", "recipe-r1") |> Map.put(:owner, "A")
    prior = GroceryFurnishing.resolve("B", [prep], [original])

    assert [%{unmet: 0}] = prior.rows
    assert GroceryFurnishing.resolve("B", [prep, prep], [original]) == prior

    assert [%{unmet: 175_000, provisions: [^revision], preparations: [^prep]}] =
             GroceryFurnishing.resolve("B", [prep], [revision]).rows

    assert [%{unmet: 200_000, provisions: [^original]}] =
             GroceryFurnishing.resolve("B", [prep, second], [original]).rows

    assert %{status: :input_held} = GroceryFurnishing.resolve("B", [prep, a], [original])

    assert [%{status: :unresolved}] =
             GroceryFurnishing.resolve("B", [prep], [%{revision | unit: "mL"}]).rows

    assert GroceryFurnishing.resolve("B", [prep], [original]) == prior
  end

  defp compare_point(b_stage, a_stage) do
    comparisons =
      for stage <- [b_stage, a_stage] do
        clip = AtRestEmbodiedCob.harbor_clip(stage, "toward-here")
        %{center: center, corners: [a, b, c, d] = corners, basis: [u, v, normal]} = clip.surface
        origin = clip.grounded.center
        extent = clip.clip.finite_limit / 4
        point = add(center, scale(clip.clip.axis, extent))
        delta = sub(point, origin)
        direction = unit(delta)
        hit = ProjectioningManifold.finite_incidence(corners, origin, delta)
        assert hit.inside
        assert norm(sub(hit.point, point)) < @tolerance
        assert norm(sub(sub(point, scale(clip.clip.axis, extent)), center)) < @tolerance
        assert norm(sub(add(point, scale(direction, -norm(delta))), origin)) < @tolerance
        assert norm(sub(clip.clip.returned, center)) < @tolerance
        assert clip.surface.inverse < @tolerance

        assert %{inside: true, signed: reverse} =
                 ProjectioningManifold.finite_incidence([a, d, c, b], origin, delta)

        assert_in_delta hit.signed, -reverse, @tolerance
        outside = add(center, scale(clip.clip.axis, clip.clip.finite_limit * 1.25))

        assert %{inside: false} =
                 ProjectioningManifold.finite_incidence(corners, origin, sub(outside, origin))

        bearing = {
          degrees(:math.atan2(dot(direction, v), dot(direction, u))),
          degrees(
            :math.atan2(
              dot(direction, normal),
              :math.sqrt(:math.pow(dot(direction, u), 2) + :math.pow(dot(direction, v), 2))
            )
          )
        }

        IO.inspect(
          {stage.chart, point, hit.uv, bearing, norm(delta), clip.clip.finite_limit,
           clip.visual.finite},
          label:
            "Detached point, UV, named-face angles, course extent, limit and optical disposition"
        )

        CardRelationings.native_point(point, stage.chart)
      end

    [from_b, from_a] = comparisons
    assert norm(sub(from_b, from_a)) < @tolerance
  end

  defp degrees(radians), do: radians * 180 / :math.pi()

  defp ingredient(id, amount, unit, revision) do
    %{
      owner: "B",
      id: id,
      ingredient: "tomatoes",
      amount: amount,
      unit: unit,
      source: %{id: "synthetic-grocery", revision: revision, line: id}
    }
  end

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

  defp select_file(profile, path, selected, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(profile.token, @holding, path, selected, 0)

    assert {:ok, _} =
             Fixture.event(profile.token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => file}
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

  defp acquire(profile) do
    assert {:ok, _} = AtRestRestep.regard(profile.token, cards(profile), @holding, 9)
    save(profile)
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

    assert {:ok, lock} = AtRestRestep.lock(profile.token, cards(profile), @holding)

    assert {:ok, _} =
             AtRestRestep.sweep(profile.token, cards(profile), @holding, lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = TheatreStanding.current_turn(cards(profile))
    assert {:ok, _} = Fixture.appoint(profile.token, cards(profile))
  end

  defp operate(profile, read, action, params) do
    fields = %{
      "action" => action,
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"]
    }

    Grounding.rooming_operation(profile.token, :ft, @holding, nil, Map.merge(fields, params))
  end

  defp offer(a, b) do
    request = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = exchange(a, "own", request)

    selection =
      Map.merge(request, %{
        "binding" => own.source,
        "occasion" => nil,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    assert {:ok, %{guard: guard}} = exchange(a, "inquire", selection)
    assert {:ok, %{harbor: chosen}} = exchange(a, "fashion", Map.put(selection, "guard", guard))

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

  defp line(profile, chart, action), do: line(profile, chart, action, %{})

  defp line(profile, chart, action, fields) do
    params = %{
      "level" => 0,
      "room" => "ROOMING/01",
      "kind" => "door",
      "visibility" => "own",
      "chart" => chart,
      "election" => action
    }

    Grounding.rooming_line_placement(
      profile.token,
      @holding,
      expected(profile),
      Map.merge(params, fields)
    )
  end

  defp elect_line(read, text),
    do: %{
      "binding" => read.binding,
      "expected" => read.revision,
      "text" => text,
      "antecedent" => read.placement["id"]
    }
end
