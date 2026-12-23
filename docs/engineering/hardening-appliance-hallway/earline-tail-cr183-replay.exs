Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs", File.cwd!())

defmodule EarlineTailCR183Replay do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias CR058HarborFixture, as: Fixture
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestStorybooking,
    CardRelationings,
    CardMotor,
    CageCensus,
    FurnishingSurface,
    ProjectioningManifold,
    VolumetricStanding,
    SameMaterialSource,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert String.starts_with?(database, "psm_thirtieth_restep_gobbs_bars_yt_earline_cr183_")
    File.chmod!(root, 0o700)
    app = :public_situation_machine_turn_zero

    for {key, value} <- [
          dev_routes: true,
          private_machine: [synthetic_restep: true, database: database, fixture_extents: 2]
        ] do
      previous = Application.fetch_env(app, key)
      Application.put_env(app, key, value)

      on_exit(fn ->
        case previous do
          {:ok, setting} -> Application.put_env(app, key, setting)
          :error -> Application.delete_env(app, key)
        end
      end)
    end

    for {key, value} <- [
          {"PSM_COMPOSITION_FIXTURE_DB", database},
          {"PSM_GROUNDWARD_CABINET_ROOT", root}
        ] do
      previous = System.get_env(key)
      System.put_env(key, value)

      on_exit(fn ->
        if previous, do: System.put_env(key, previous), else: System.delete_env(key)
      end)
    end

    :ok
  end

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1, dot: 2, cross: 2, unit: 1]

  @tag :tmp_dir
  test "each native Motor selects SIX and regards the exact independently addressed receiver" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    foreign = Fixture.profile()
    assert ft.owner != tf.owner
    furnish(ft, ["garden"], "garden-notes", "Synthetic FT source marks", 9)
    furnish(tf, ["garden", "plans"], "garden-log", "Independent synthetic TF marks", 9)
    [before_ft, before_tf, before_foreign] = Enum.map([ft, tf, foreign], &cards/1)
    foreign_row = Repo.get!(Standing, foreign.owner)
    assert {:error, :unauthorized_pathway} = region(ft, tf)
    Enum.each([before_ft, before_tf], &round_trip/1)

    {withdrawn, _} = offer(ft, tf)
    assert {:ok, %{revoked: true}} = pathway(ft, "revoke", %{"invitation" => withdrawn})
    assert {:error, :unauthorized_pathway} = pathway(tf, "receive", %{"invitation" => withdrawn})

    forward = convey(ft, tf, foreign)
    assert {:error, :unauthorized_pathway} = region(tf, ft)
    reverse = convey(tf, ft, foreign)
    refute forward["id"] == reverse["id"]
    refute forward["digest"] == reverse["digest"]
    assert forward["from"] == reverse["toward"]
    assert forward["toward"] == reverse["from"]

    assert {:ok, %{outward: outward, inward: inward, region: here, tuple_ships: ft_relation}} =
             region(ft, tf)

    assert {:ok, %{outward: ^inward, inward: ^outward, region: there, tuple_ships: tf_relation}} =
             region(tf, ft)

    assert %{id: relation, outward: ft_line, inward: tf_line} = ft_relation
    assert is_binary(relation) and byte_size(relation) == 64
    assert %{id: ^relation, outward: ^tf_line, inward: ^ft_line} = tf_relation
    assert {:ok, %{tuple_ships: ^ft_relation}} = region(ft, tf)
    assert {:ok, %{tuple_ships: ^tf_relation}} = region(tf, ft)
    assert_line(ft_line, forward, before_ft)
    assert_line(tf_line, reverse, before_tf)
    assert outward == forward["id"]
    assert inward == reverse["id"]
    assert here["eye"].passage.area > 0
    assert_in_delta here["eye"].passage.area, there["eye"].passage.area, 1.0e-9

    assert [^before_ft, ^before_tf, ^before_foreign] = Enum.map([ft, tf, foreign], &cards/1)
    assert {:error, :unauthorized_pathway} = region(foreign, ft)

    assert {:error, :unauthorized_pathway} =
             pathway(tf, "region", %{"pupil" => ft.name, "purpose" => "paired-eighth"}, "work")

    original_ft = Repo.get!(Standing, ft.owner)

    assert {:ok, selected_b} =
             Grounding.card_event(
               tf.token,
               :tf,
               "card",
               %{"ordinal" => 6, "expected_holding" => "personal"},
               before_tf
             )

    assert Repo.get!(Standing, ft.owner) == original_ft

    assert {:ok, selected_a} =
             Grounding.card_event(
               ft.token,
               :ft,
               "card",
               %{"ordinal" => 6, "expected_holding" => "personal"},
               before_ft
             )

    assert %{card: %{"id" => "eighteenth:configuration/here/6"}} =
             a = CardMotor.view(selected_a, "A")

    assert %{card: %{"id" => "eighteenth:configuration/across/6"}} =
             b = CardMotor.view(selected_b, "B")

    assert a.counterpart["id"] == b.card["id"] and b.counterpart["id"] == a.card["id"]
    assert_material(selected_a, before_ft)
    assert_material(selected_b, before_tf)

    assert {:ok, %{tuple_ships: ^ft_relation}} = region(ft, tf)
    assert {:ok, %{tuple_ships: ^tf_relation}} = region(tf, ft)
    assert near(forward_contact(a.card, ft_relation.inward).parameter, 0.625305847271)
    assert near(reverse_contact(b.card, tf_relation.inward).parameter, 0.374694152729)
    assert_fixture_geometry(selected_a, selected_b, ft_relation.inward, tf_relation.inward)

    rows = Enum.map([ft, tf, foreign], &Repo.get!(Standing, &1.owner))

    assert {:ok, entrance} =
             CoStewardingProfile.authenticate(tf.name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    tf = %{tf | token: entrance}
    assert CardMotor.view(cards(tf), "B").card == b.card
    assert {:ok, %{tuple_ships: ^tf_relation}} = region(tf, ft)
    assert Enum.map([ft, tf, foreign], &Repo.get!(Standing, &1.owner)) == rows
    assert Repo.get!(Standing, foreign.owner) == foreign_row
    Enum.each([cards(ft), cards(tf)], &round_trip/1)

    IO.puts(
      "TF and FT received exact ordered reservations of #{forward["course"]["count"]} and #{reverse["course"]["count"]} marks; reciprocal Eye area #{here["eye"].passage.area}"
    )
  end

  @tag :tmp_dir
  test "the current native Harbor reader receives both acquired TURN ONE directions" do
    ft = Fixture.profile()
    tf = Fixture.profile()
    furnish(ft, ["garden"], "garden-notes", "Synthetic current issuer", 9)
    furnish(tf, ["garden"], "garden-notes", "Distinct current receiver", 9)
    prepare_harbor(ft, "Independent saved draft for the originating seat")
    prepare_harbor(tf, "Independent saved draft for the reciprocal seat")
    for profile <- [ft, tf], do: assert({:ok, _} = Fixture.appoint(profile.token, cards(profile)))
    before = [cards(ft), cards(tf)]

    forward = accept_harbor(ft, tf)
    reverse = accept_harbor(tf, ft)
    assert forward.registration != reverse.registration
    assert forward.projected_hailing.from.rooming == reverse.projected_hailing.toward.rooming
    assert forward.projected_hailing.toward.rooming == reverse.projected_hailing.from.rooming
    assert [cards(ft), cards(tf)] == before
  end

  defp prepare_harbor(%{token: token} = profile, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => "1",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    assert {:ok, _} = AtRestRestep.regard(token, cards(profile), "personal", 17)
    plan = FurnishingSurface.ordinary_proposal(cards(profile))

    assert {:ok, _} =
             Fixture.event(token, "ordinary_square", %{"index" => 3, "bearing" => plan["bearing"]})

    for locality <- ~w(one two) do
      assert {:ok, read} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => read["stringRevision"]
               })
    end
  end

  defp accept_harbor(from, toward) do
    source = %{"kind" => "acquired", "chart" => "A"}
    assert {:ok, %{harbor: own}} = harbor(from, "own", source)

    selection =
      Map.merge(source, %{
        "binding" => own.source,
        "occasion" => own.occasion,
        "bearing" => "provision",
        "start" => 3,
        "count" => 8
      })

    assert {:ok, %{guard: inquiry}} = harbor(from, "inquire", selection)

    assert {:ok, %{harbor: section}} =
             harbor(from, "fashion", Map.put(selection, "guard", inquiry))

    offer =
      Map.merge(source, %{
        "binding" => section.source,
        "occasion" => section.occasion,
        "includeSection" => true,
        "pupil" => toward.name
      })

    assert {:ok, %{guard: prepared}} = harbor(from, "prepare", offer)

    assert {:ok, %{invitation: invitation}} =
             harbor(from, "hail", Map.put(offer, "guard", prepared))

    request = %{"invitation" => invitation}
    assert {:ok, %{review: %{turn: 1}, guard: guard}} = harbor(toward, "metadata", request)

    assert {:ok, %{receipt: receipt}} =
             harbor(
               toward,
               "respond",
               Map.merge(request, %{"answer" => "receive-hailing", "guard" => guard})
             )

    assert receipt.issuing.turn == 1 and receipt.receiving.turn == 1
    assert {:ok, %{receipt: ^receipt}} = harbor(toward, "metadata", request)
    receipt
  end

  defp harbor(%{token: token}, action, request) do
    assert {:ok, state} = Grounding.read(token)
    guard = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]

    Grounding.harbor_exchange(
      token,
      "personal",
      guard,
      action,
      Map.put(request, "purpose", "harbor-regard")
    )
  end

  defp assert_material(selected, prior) do
    assert %{
             "index" => 1,
             "reciprocalSuccession" => %{
               "isolatedExtent" => %{"opening" => 2, "issued" => 1, "remaining" => 1}
             }
           } = turn = TheatreStanding.current_turn(prior)

    assert TheatreStanding.current_turn(selected) == turn
    assert selected["traversaling_purchase"] == prior["traversaling_purchase"]
  end

  defp assert_fixture_geometry(a, b, toward_a, toward_b) do
    %{point: point, signed: signed, uv: [u, v]} =
      forward_contact(CardMotor.face(6, "A"), toward_a)

    %{point: opposite, signed: reverse, uv: [ru, rv]} =
      reverse_contact(CardMotor.face(6, "B"), toward_b)

    assert near(signed, 0.038674213409)
    assert near(reverse, -signed)
    assert near(u, 0.553789728) and near(v, 0.922707355)
    assert near(ru, u) and near(rv, v)
    assert norm(sub(CardRelationings.native_point(opposite, "B"), point)) < 1.0e-9

    %{"landinging" => %{"base" => [cx, bottom, cz], "top" => [_, top, _], "diameter" => diameter}} =
      VolumetricStanding.registration()

    [x, y, z] = point
    radial = :math.sqrt((x - cx) * (x - cx) + (z - cz) * (z - cz))
    assert near(radial, 1.639983305621)
    assert radial < diameter / 2 and y > bottom and y < top

    for {state, role, chart, incoming} <- [{a, :ft, "A", toward_a}, {b, :tf, "B", toward_b}] do
      assert {:ok, first} = CardMotor.command(state, role, "card", %{"ordinal" => 0})

      {cards, _} =
        Enum.map_reduce(0..9, first, fn ordinal, current ->
          view = CardMotor.view(current, chart)
          assert view.card["ordinal"] == ordinal

          next =
            if ordinal < 9 do
              assert {:ok, selected} = CardMotor.command(current, role, "next", %{})
              selected
            else
              current
            end

          {view.card, next}
        end)

      hits =
        for card <- cards,
            {[from, toward], segment} <-
              hd(card["paths"]) |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
            hit = chart_incidence(incoming, from, toward, chart),
            hit && hit.inside && hit.parameter >= 0 && hit.parameter <= 1,
            do: {card["ordinal"], segment}

      assert hits == [{6, 3}]
    end

    assert_signed_cage_stop(toward_a)

    IO.puts(
      "SIX current receiver is interior at #{inspect(point)} with radial distance #{radial}"
    )
  end

  defp assert_signed_cage_stop(line) do
    [%{"corners" => cage}] =
      Enum.filter(
        CageCensus.resolve([4, 3, 5])["faces"],
        &(&1["interface"] == "EIGHT/face/X/5/3/5")
      )

    rail = CardMotor.face(6, "A")["paths"] |> hd()

    matches =
      for [from, toward] <- Enum.chunk_every(rail, 2, 1, :discard),
          hit = ProjectioningManifold.incidence(cage, from, sub(toward, from)),
          hit && hit.inside && hit.parameter > 0 && hit.parameter < 1,
          do: hit

    assert [%{point: cage_point}] = matches
    screen = Enum.map(line.receiving_geometry.corners, &CardRelationings.native_point(&1, "B"))
    [a, b, _, d] = screen
    normal = unit(cross(sub(b, a), sub(d, a)))
    assert near(dot(sub(cage_point, a), normal), 0.036812687279)
    assert ProjectioningManifold.incidence(screen, a, [0, 0, 0]) == nil
    assert ProjectioningManifold.incidence(screen, a, sub(b, a)) == nil
  end

  defp forward_contact(card, line) do
    [from, toward] = card |> Map.fetch!("paths") |> hd() |> Enum.slice(3, 2)
    assert %{inside: true} = hit = chart_incidence(line, from, toward, "A")
    hit
  end

  defp reverse_contact(card, line) do
    [from, toward] = card |> Map.fetch!("paths") |> hd() |> Enum.slice(3, 2)
    assert %{inside: true} = hit = chart_incidence(line, toward, from, "B")
    hit
  end

  defp chart_incidence(line, from, toward, chart) do
    %{chart: "B", corners: corners} = line.receiving_geometry
    to_chart = &CardRelationings.point(&1, chart)
    screen = Enum.map(corners, &to_chart.(CardRelationings.native_point(&1, "B")))
    origin = to_chart.(from)
    ProjectioningManifold.incidence(screen, origin, sub(to_chart.(toward), origin))
  end

  defp near(a, b), do: abs(a - b) < 1.0e-9

  defp assert_line(line, receipt, source_cards) do
    assert line.receipt == receipt["id"]
    assert line.file == receipt["file"]
    assert line.from == receipt["from"] and line.toward == receipt["toward"]
    assert line.term == receipt["digest"]
    assert line.turn == receipt["course"]["turn"]
    assert line.chaining.road == receipt["course"]["road"]

    assert line.station == %{
             pocketing: receipt["course"]["pocket"],
             address: receipt["course"]["address"]
           }

    assert %{turn: turn} = SameMaterialSource.read(source_cards)
    custody = get_in(turn, ["reciprocalSuccession", "stringingCustody"])
    assert line.stringing == Map.take(custody["stringing"], ~w(appointment extent))
    assert line.chaining.disposition == custody["chaining"]["disposition"]
    assert %{chart: "B", corners: [_, _, _, _] = corners} = line.receiving_geometry

    for {point, original} <- Enum.zip(corners, receipt["course"]["plane"]["corners"]) do
      for {actual, expected} <- Enum.zip(CardRelationings.native_point(point, "B"), original) do
        assert_in_delta actual, expected, 1.0e-9
      end
    end
  end

  defp round_trip(cards) do
    assert %{binding: binding, turn: turn} = source = SameMaterialSource.read(cards)
    read = &AtRestStorybooking.local(cards, &1, nil, source)
    assert %{chart: "A", signed: signed, term: term} = here = read.("A")
    assert %{chart: "B", signed: opposite, term: ^term} = read.("B")
    assert opposite == Enum.map(signed, &CardRelationings.point(&1, "B"))
    assert read.("A") == here
    assert here.order == binding.reservation.digest
    assert here.turn == 1

    assert get_in(turn, ["reciprocalSuccession", "faceB"]) ==
             Enum.map(
               get_in(turn, ["reciprocalSuccession", "faceA"]),
               &CardRelationings.point(&1, "B")
             )
  end

  defp furnish(%{token: token}, path, id, text, pivot) do
    entered = cards(%{token: token})
    binding = InauguralComingAboard.successor_candidate(entered)

    {:ok, prospect} =
      InauguralComingAboard.successor_prospect(
        entered,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    assert {:ok, _} =
             Fixture.event(token, "inaugural_successor", %{
               "lock" => prospect,
               "face" => "A",
               "expected_sequence" => entered["sequence"],
               "expected_holding" => "personal"
             })

    assert {:ok, _, file} = Grounding.ordinary_resources(token, "personal", path, id, 0)

    assert {:ok, _} =
             Fixture.event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => file}
             })

    assert {:ok, _} = AtRestRestep.regard(token, cards(%{token: token}), "personal", pivot)

    for locality <- ~w(one two) do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               room(token, %{
                 "action" => "save",
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end

    assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

    assert {:ok, staged} =
             room(token, %{
               "action" => "pending",
               "locality" => "two",
               "draft" => current["record"]["two"]["id"]
             })

    pending = staged["record"]["pending"]

    assert {:ok, _} =
             room(token, %{
               "action" => "elect",
               "pending" => pending["id"],
               "receiver" => pending["preparedReceiver"]
             })

    assert {:ok, lock} = AtRestRestep.lock(token, cards(%{token: token}), "personal")

    assert {:ok, _} =
             AtRestRestep.sweep(token, cards(%{token: token}), "personal", lock, %{
               "token" => lock.token,
               "face" => "A",
               "from" => [300, 0],
               "toward" => [300, 54]
             })

    assert %{"index" => 1} = TheatreStanding.current_turn(cards(%{token: token}))
  end

  defp room(token, request) do
    assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

    Grounding.rooming_operation(
      token,
      :ft,
      "personal",
      nil,
      Map.merge(request, %{
        "expected" => current["revision"],
        "frame" => current["frame"]["identity"]
      })
    )
  end

  defp offer(from, toward) do
    request = %{
      "purpose" => "situation-pathway",
      "pupil" => toward.name,
      "paired" => true,
      "acquired" => true
    }

    assert {:ok, %{prepared: prepared, conditioning: %{derivative: derivative}}} =
             pathway(from, "preview", request)

    assert %{
             "paired" => true,
             "file" => %{"revision" => revision},
             "course" => %{"order" => marks}
           } =
             derivative

    assert is_binary(revision) and is_binary(marks) and byte_size(marks) == 64

    assert {:ok, %{invitation: invitation}} =
             pathway(from, "offer", Map.put(request, "prepared", prepared))

    {invitation, derivative}
  end

  defp convey(from, toward, foreign) do
    {invitation, derivative} = offer(from, toward)
    input = %{"invitation" => invitation}
    issued = Enum.map([from, toward, foreign], &Repo.get!(Standing, &1.owner))

    for action <- ~w(regard receive) do
      assert {:error, :unauthorized_pathway} = pathway(foreign, action, input)
      assert {:error, :unauthorized_pathway} = pathway(toward, action, input, "work")
    end

    assert {:error, :unauthorized_pathway} =
             Grounding.situation_pathway(
               toward.token,
               "personal",
               ["personal", -1, -1],
               "regard",
               input
             )

    assert {:ok, %{hailing: hailing}} = pathway(toward, "regard", input)
    assert hailing.originating.rooming == derivative["from"]
    assert hailing.receiving.rooming == derivative["toward"]
    assert hailing.term == derivative["digest"]
    assert hailing.source == derivative["file"]
    refute Map.has_key?(hailing, :derivative)
    refute Map.has_key?(hailing, :text)
    assert Enum.map([from, toward, foreign], &Repo.get!(Standing, &1.owner)) == issued
    assert {:ok, %{received: ^derivative}} = pathway(toward, "receive", input)
    assert {:error, :unauthorized_pathway} = pathway(from, "revoke", input)
    assert {:error, :unauthorized_pathway} = pathway(toward, "receive", input)
    assert {:ok, %{receipts: [^derivative]}} = pathway(toward, "read", %{})
    assert {:ok, %{receipts: []}} = pathway(foreign, "read", %{})
    assert {:ok, visit} = pathway(toward, "visit", %{"id" => derivative["id"]})
    assert visit.from == derivative["from"] and visit.toward == derivative["toward"]

    for key <- ~w(order count term road standing seventh turn) do
      assert Map.fetch!(visit, String.to_existing_atom(key)) ==
               Map.fetch!(derivative["course"], key)
    end

    assert visit.chart == "B"

    assert visit.signed ==
             Enum.map(
               derivative["course"]["seventh"]["carried"],
               &CardRelationings.point(&1, "B")
             )

    derivative
  end

  defp region(from, toward),
    do: pathway(from, "region", %{"pupil" => toward.name, "purpose" => "paired-eighth"})

  defp cards(%{token: token}), do: Grounding.diorama_standing(token).cards

  defp pathway(%{token: token}, action, request, scope \\ "personal") do
    assert {:ok, state} = Grounding.read(token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    Grounding.situation_pathway(token, scope, expected, action, request)
  end
end
