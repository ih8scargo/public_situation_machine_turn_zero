defmodule PublicSituationMachineTurnZero.CR141Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    AtRestRestep,
    FurnishingSurface,
    InauguralComingAboard,
    SameMaterialSource,
    TheatreStanding,
    AtRestScene,
    AtRestSeamAccounts,
    CardRelationings,
    CardMotor,
    ClaspedSections,
    ConjointRegard,
    EncompassingCards,
    HelicalNext,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1, unit: 1, cross: 2]

  defp close(p, q), do: assert(norm(sub(p, q)) < 1.0e-9)

  defp election(d),
    do: %{"door" => d.id, "index" => d.index, "source" => d.source, "extent" => ""}

  setup_all do
    h = HelicalNext.reference()
    doors = ConjointRegard.doors()

    views =
      for d <- doors do
        for chart <- ~w(A B) do
          read = ConjointRegard.attach(%{chart: chart}, election(d), %{}, h)
          read.conjoint
        end
      end

    %{views: views, doors: doors}
  end

  test "eight source bearings preserve signed frames in both charts", %{views: views} do
    # Bill CR-139 independent rounded witnesses. No production geometry depends on them.
    expected = [
      50.710593,
      18.434949,
      -29.054604,
      -78.690068,
      -144.462322,
      156.801409,
      122.471192,
      84.805571
    ]

    assert length(views) == length(expected)

    for {[a, b], yaw} <- Enum.zip(views, expected) do
      assert_in_delta a.camera.yaw, yaw, 1.0e-6

      for {p, q} <- Enum.zip(a.camera.face ++ a.cloth, b.camera.face ++ b.cloth) do
        close(p, CardRelationings.native_point(q, "B"))
      end

      for {p, q} <- Enum.zip(a.camera.basis, b.camera.basis),
          do: close(q, ClaspedSections.vector(p, "B"))

      for d <- [a, b] do
        c = d.camera
        [u, v, n] = c.basis
        [p, q, _, s] = c.face
        close(unit(sub(q, p)), u)
        close(unit(sub(s, p)), v)
        close(cross(u, v), n)
        close(c.lock.bearing, n)
        close(c.lock.locality, c.threshold)
        assert_in_delta norm(sub(c.first, c.from)), 1.5, 1.0e-9
        assert_in_delta norm(sub(c.threshold, c.from)), 3, 1.0e-9
        assert_in_delta norm(sub(p, q)), 0.84, 1.0e-9
        assert_in_delta norm(sub(p, s)), 2.05, 1.0e-9
        assert c.opening.inside
        assert_in_delta c.opening.parameter, 4.6, 1.0e-9
        close(c.opening.uv, [0.5, 1.63 / 2.05])
        assert c.arrival.yaw == 0 and c.arrival.distance == 1
        assert_in_delta c.return.yaw, c.yaw, 1.0e-9
        assert is_nil(c.tuple_segment) and is_nil(c.cloth_role)
        assert is_nil(d.current)
        assert d.visible_bar == [5]
        assert d.tuple == ~w(0 1 2 3 4 5 6)
      end

      for delta <- [-63, 0, 73] do
        s =
          ResponsiveApproach.initial()
          |> ResponsiveApproach.command("roundabout", %{"delta" => delta})
          |> ResponsiveApproach.command("draw", %{"delta" => 0.2})

        arrived = ResponsiveApproach.command(s, "arrive", %{"id" => a.camera.id})
        back = ResponsiveApproach.command(arrived, "return", %{})
        assert arrived.lock.bearing == a.camera.lock.bearing
        assert {back.yaw, back.distance} == {s.yaw, s.distance}
      end
    end
  end

  test "forward infinite intersections remain finite misses", %{views: views} do
    for {[a, b], i} <- Enum.with_index(views, 1) do
      assert a.cloth == [
               [2.52, 1.81, -3.49],
               [3.48, 1.81, -3.49],
               [3.48, 2.03, -3.49],
               [2.52, 2.03, -3.49]
             ]

      for c <- [a.camera, b.camera] do
        refute c.prepared.inside
        assert c.prepared.parameter > 0 == i in [5, 6, 7]
        assert_in_delta List.last(c.prepared.uv) * 0.22, -0.18, 1.0e-9
        if i == 7, do: assert(hd(c.prepared.uv) < 0 or hd(c.prepared.uv) > 1)
      end
    end
  end

  test "two ZERO accounts, ordered native matches, no station-to-gauge assignment", %{
    views: [[a, b] | _]
  } do
    assert a.machine == [3, 0, -2] and a.ground == [3, 0, -3] and a.seat == [3, 1, -3]
    close(a.offset, [0, 2, 2])
    assert_in_delta a.zero.signed_resolution.difference, -9.735610317, 1.0e-9
    assert a.zero.signed_resolution.reciprocal == -a.zero.signed_resolution.difference

    for d <- [a, b] do
      assert is_nil(d.gauge_station_binding)

      assert Enum.map(d.stations, & &1.gallery) ==
               Enum.to_list(96..0//-12) ++ List.duplicate(nil, 8)

      for s <- tl(d.stations) do
        assert_in_delta s.step.ray_step, 1.154835263, 1.0e-9
        assert s.step.residual < 1.0e-9
        close(s.point.a, s.point.inverse)
      end
    end
  end

  test "wrong Card, frame, source, Cloth claim or occasion fails closed", %{doors: [first | _]} do
    current = %{
      revision: "build",
      geometry_revision: 1,
      scope: "local",
      owner_scope: "a",
      turn: 0,
      draft_digest: "same",
      generation: 3,
      receiver_revision: [1, 2]
    }

    request =
      Map.new(current, fn {k, v} -> {to_string(k), v} end)
      |> Map.merge(%{
        "ordinal" => 9,
        "source" => CardMotor.face(9, "A")["id"],
        "elected" => true,
        "mode" => "thing",
        "chart" => "A",
        "conjoint" => election(first)
      })

    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    read = fn p -> EncompassingCards.read(p, current, things) end
    assert {:ok, _} = read.(request)

    for wrong <- [
          %{"door" => "ROOMING/02"},
          %{"index" => -1},
          %{"source" => "other"},
          %{"phase" => 0},
          %{"cloth" => "other"},
          %{"sixth" => 2},
          %{"transfer" => "confirmed"},
          %{"roll" => 360},
          %{"rail" => "substitute"},
          %{"phase" => 1, "opened" => true},
          %{"winding" => -1},
          %{"second_xt" => []},
          %{"basis" => []},
          %{"extent" => -1}
        ] do
      assert {:error, :wrong_conjoint_source} =
               read.(Map.put(request, "conjoint", Map.merge(election(first), wrong)))
    end

    assert {:error, :wrong_conjoint_source} = read.(%{request | "ordinal" => 8})
    assert {:error, :foreign_receiver} = read.(%{request | "scope" => "elsewhere"})
    assert {:error, :stale_receiver} = read.(%{request | "generation" => 2})
  end

  test "the shared Seat comparison stays inside the elected Card and current owner and TURN" do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})

    for owner_scope <- ~w(a b), chart <- ~w(A B), ordinal <- 0..9 do
      current = %{
        revision: "build",
        geometry_revision: 1,
        scope: "local",
        owner_scope: owner_scope,
        turn: 2,
        draft_digest: "fixture",
        receiver_revision: [1, 2]
      }

      request =
        Map.new(current, fn {key, value} -> {to_string(key), value} end)
        |> Map.merge(%{
          "ordinal" => ordinal,
          "source" => CardMotor.face(ordinal, chart)["id"],
          "elected" => true,
          "mode" => "pretending",
          "chart" => chart
        })

      assert {:ok, %{card: card, native_return_to: reciprocal, shared_seat: reading}} =
               EncompassingCards.read(request, current, things)

      assert card == request["source"]
      assert reciprocal == CardMotor.face(ordinal, chart)["returnTo"]
      assert reading.approval.office == "Stewardly Co-Occupancyingship"
      assert reading.turn == 2
      assert reading.material_delta == 0
      assert is_nil(reading.supported_join)
      close(CardRelationings.native_point(reading.seat, chart), CardRelationings.source()["seat"])
      if ordinal == 0, do: assert(is_nil(reading.previous))
      if ordinal == 9, do: assert(is_nil(reading.next))

      assert {:error, :foreign_owner} =
               EncompassingCards.read(%{request | "owner_scope" => "foreign"}, current, things)

      assert {:error, :stale_turn} =
               EncompassingCards.read(%{request | "turn" => 1}, current, things)
    end
  end

  test "operative SEAM keeps Table references and refuses a foreign or prepared reciprocal plane" do
    a = AtRestSeamAccounts.local_roots("A", 0, %{}, nil)
    b = AtRestSeamAccounts.local_roots("B", 0, %{}, nil)
    close(a.center_and_up.structural_center, [6, 3, -2])
    close(a.center_and_up.finished_center, [6, 3.02, -2])
    close(a.center_and_up.cob_up_one, [6, 4, -2])
    close(b.center_and_up.signed_up, [0, 0, -1])
    assert_in_delta a.center_and_up.cob_above_finished, 0.98, 1.0e-9
    assert Enum.all?(a.center_and_up.pure_up_forward_inside, fn {_, hit} -> not hit end)
    assert Enum.all?(b.center_and_up.pure_up_forward_inside, fn {_, hit} -> not hit end)

    for {native, reciprocal} <-
          Enum.zip(a.center_and_up.lower_axle_order, b.center_and_up.lower_axle_order) do
      close(native, CardRelationings.native_point(reciprocal, "B"))
    end

    for %{center_and_up: center} <- [a, b] do
      [one, two, _, four] = center.lower_axle_order
      close(unit(cross(sub(two, one), sub(four, one))), Enum.map(center.signed_up, &(-&1)))
      [one, two, _, four] = center.up_axle_order
      close(unit(cross(sub(two, one), sub(four, one))), center.signed_up)
    end

    prospective = %{
      preceding: 0,
      draft_revision: "term",
      pocket: "POCKETING/01",
      address: [0, 0],
      reservation: %{"registration" => %{}}
    }

    receipt = %{
      turn: 1,
      draft_revision: "term",
      pocket: "POCKETING/01",
      address: [0, 0],
      material: "retained synthetic material"
    }

    prepared = %{chart: "A", phase: "prepared", identity: prospective}

    assert %{
             optics: %{local_plane: "current prepared plane", common_forward_light: nil},
             road_and_gauge: %{local_road_registered: false, realized_arrival: nil},
             receiving: %{accepted_interval: nil}
           } =
             AtRestSeamAccounts.local_roots("A", 0, %{prepared: prospective}, prepared)

    foreign = put_in(prepared.identity.draft_revision, "foreign")

    assert %{optics: %{local_plane: nil}} =
             AtRestSeamAccounts.local_roots("A", 0, %{prepared: prospective}, foreign)

    assert %{optics: %{local_plane: nil}, receiving: %{local_occurrence: "unelected"}} =
             AtRestSeamAccounts.local_roots("B", 0, %{prepared: prospective}, %{
               prepared
               | chart: "B"
             })

    acquired = %{chart: "B", phase: "acquired", identity: receipt}

    assert %{
             optics: %{local_plane: "retained local receipt plane", common_forward_light: nil},
             receiving: %{local_occurrence: "retained receipt", accepted_interval: nil}
           } =
             AtRestSeamAccounts.local_roots("B", 1, %{acquired: receipt}, acquired)

    stale = put_in(acquired.identity.turn, 0)

    assert %{optics: %{local_plane: nil}} =
             AtRestSeamAccounts.local_roots("B", 1, %{acquired: receipt}, stale)
  end

  test "operative SEAM reads the native prepared and retained Road digests without Gauge arrival" do
    holding = "test"

    command = fn cards, operation, attrs ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
      next
    end

    door = InauguralComingAboard.prepared()
    [_, pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    seated =
      CardMotor.initial()
      |> command.("inaugural_seat", %{})
      |> command.("inaugural_within", %{"direction" => 1})
      |> command.("inaugural_rooming", %{"door" => door})
      |> command.("inaugural_confirm", %{"lock" => prospect})
      |> command.("ordinary_aboard", %{})

    source = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn cards, wording, turn ->
      cards
      |> command.("ordinary_text", %{
        "draft_source" => source,
        "text" => wording,
        "turn" => Integer.to_string(turn)
      })
      |> command.("ordinary_square", %{"index" => 3})
    end

    staged = draft.(seated, "FIRST · synthetic String", 0)

    staged =
      command.(staged, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(staged),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })

    proposal = FurnishingSurface.ordinary_proposal(staged)
    restep = AtRestRestep.read(staged, holding, nil)
    prepared = AtRestRegarding.receiver(restep.prepared, "A")

    assert restep.prepared.reservation["registration"] ==
             FurnishingSurface.road_registration(proposal)["registration"]

    assert %{
             optics: %{local_plane: "current prepared plane"},
             road_and_gauge: %{local_road_registered: true, realized_arrival: nil}
           } = AtRestSeamAccounts.local_roots("A", 0, restep, prepared)

    first =
      command.(staged, "surface_open", %{
        "token" => FurnishingSurface.token(staged, proposal)
      })

    successor = draft.(first, "R SECOND · synthetic String", 1)
    # The elected successor uses the native retained TURN bearing, not the browser view.
    bearing = TheatreStanding.current_turn(first)["bearing"] - 1.25
    proposal = FurnishingSurface.ordinary_proposal(successor, bearing)

    current =
      command.(successor, "surface_open", %{
        "token" => FurnishingSurface.token(successor, proposal),
        "bearing" => bearing
      })

    %{binding: binding} = SameMaterialSource.read(current)
    restep = AtRestRestep.read(current, holding, nil)
    assert restep.acquired.turn == 2
    assert restep.acquired.reservation["registration"] == binding.road["registration"]

    for chart <- ~w(A B) do
      receiver = AtRestRegarding.receiver(restep.acquired, chart)

      assert %{
               optics: %{local_plane: "retained local receipt plane", common_forward_light: nil},
               road_and_gauge: %{local_road_registered: true, realized_arrival: nil},
               receiving: %{accepted_interval: nil}
             } = AtRestSeamAccounts.local_roots(chart, 2, restep, receiver)
    end
  end
end
