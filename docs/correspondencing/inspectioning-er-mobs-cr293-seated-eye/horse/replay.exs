defmodule PublicSituationMachineTurnZero.Architecture.U13IndependentTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    HeadTailRegistration,
    AtRestRestep,
    CardMotor,
    RibbonSection,
    AtRestStringing,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach
  }

  setup do
    app = :public_situation_machine_turn_zero
    prior_routes = Application.fetch_env(app, :dev_routes)
    prior_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case prior_routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if prior_db,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", prior_db),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  test "U13 retains source identity across detached Road trials" do
    owner = seat()
    assert {:ok, _} = operate(owner, "ordinary_aboard", %{})

    snapshots =
      for word <- ["I", "J", "II", "I"] do
        draft(owner, ["garden"], "garden-notes", word)
        cards = Grounding.diorama_standing(owner).cards
        assert {:ok, _} = AtRestRestep.regard(owner, cards, "personal", 9)
        current = read(owner)

        req = %{
          "frame" => current["frame"]["identity"],
          "digest" => current["stringRevision"],
          "gallery_extent" => "0.025",
          "gallery_locality" => "one"
        }

        assert {:ok, r} =
                 Grounding.rooming_fashion(owner, "personal", {:interpolation_read, req}, nil)

        g = r.gallery
        c = g.charts["A"].upstaging.cage

        IO.inspect(
          {word, c.identity["cage"], c.identity["sourceInterval"], g.available,
           g.output.projected, g.source["revision"] == current["stringRevision"], g.mounted,
           g.turn}
        )

        {req, g, c}
      end

    [{q, a, c}, {q2, b, d}, {_, e, _}, {_, f, _}] = snapshots

    assert {:error, _} =
             Grounding.rooming_fashion(owner, "personal", {:interpolation_read, q2}, nil)

    IO.inspect(
      {:compare, q == q2, a.source == b.source, c.identity == d.identity, c.toes == d.toes,
       c.projected_toes == d.projected_toes, a.output == b.output, a.output == e.output, a == f}
    )

    assert q != q2 and a.source != b.source
    assert c == d and a.output == b.output and a.output == e.output and a == f
    cards = Grounding.diorama_standing(owner).cards
    p = FurnishingSurface.ordinary_proposal(cards)
    assert p["draftDigest"] == q["digest"]

    inspect_road = fn proposal ->
      assert proposal["authoringFrame"] == p["authoringFrame"]
      assert proposal["draftDigest"] == p["draftDigest"]
      {:ok, viewed, _} = FurnishingSurface.gallery_extent(proposal, 0.025)
      road = FurnishingSurface.road_registration(viewed)
      s = HeadTailRegistration.read(viewed, road, nil)
      {road, s["carrier"]}
    end

    {r, h} = inspect_road.(p)
    # Synthetic material keys test equality only, never mint or insert a receipt.
    head = get_in(cards, ["inaugural_coming_aboard", "firstHead"])

    bind = fn road, material ->
      RibbonSection.binding(road, "personal", 0, material, p["draftDigest"], head)
    end

    original = bind.(r, "trial-A")
    changed_material = bind.(r, "trial-B")
    assert original != changed_material
    assert Map.delete(original, "material") == Map.delete(changed_material, "material")
    assert original == bind.(r, "trial-A")
    assert is_nil(AtRestStringing.returned_section(cards, "personal"))
    IO.inspect({r["road"], r["developed"], length(r["path"]), Map.keys(h)})
    # Detached copies only. No altered record goes to a command, save or receipt.
    renamed = put_in(p, ["receiving", "road"], "station30:detached-second-road")
    {r2, h2} = inspect_road.(renamed)
    assert r2["registration"] != r["registration"]
    assert r2["path"] == r["path"] and r2["projection"] == r["projection"]
    assert h2["identity"] != h["identity"] and h2["projectedToes"] == h["projectedToes"]
    [start, next | rest] = p["wedgings"]
    moved = update_in(next, ["center"], fn [x, y, z] -> [x + 0.125, y, z] end)
    {r3, h3} = inspect_road.(Map.put(renamed, "wedgings", [start, moved | rest]))
    assert r3["registration"] != r2["registration"]
    assert r3["developed"] != r["developed"]
    assert h3["identity"]["cage"] == h["identity"]["cage"]
    assert h3["identity"]["sourceInterval"] == h["identity"]["sourceInterval"]
    assert h3["nativeToes"] != h["nativeToes"]
    assert h3["identity"]["roadRegistration"] == r3["registration"]
    IO.inspect({:toes, h["nativeToes"], h3["nativeToes"]})

    IO.inspect(
      {:changed, r3["developed"], h3["projectedToes"] == h["projectedToes"],
       r["projection"]["seven"]["available"], r3["projection"]["seven"]["available"]}
    )

    assert inspect_road.(p) == {r, h}
    assert Grounding.diorama_standing(owner).cards == cards
    lim = r["projection"]["seven"]["available"]

    for val <- [lim - 1.0e-8, lim, lim + 1.0e-8] do
      limit_req = Map.put(q, "gallery_extent", Float.to_string(val))

      case Grounding.rooming_fashion(owner, "personal", {:interpolation_read, limit_req}, nil) do
        {:ok, reading} ->
          assert val <= lim and reading.gallery.extent == val
          assert is_nil(reading.gallery.mounted)

          for side <- ~w(A B) do
            five = reading.gallery.charts[side].upstaging.five

            IO.inspect(
              {side, val, reading.gallery.output.remaining, five.finite.parameter, five.finite.uv}
            )

            assert is_nil(five.fifth_point)
          end

        {:error, _} ->
          assert val > lim
      end
    end

    assert Grounding.diorama_standing(owner).cards == cards
  end

  test "eight elections for two independent synthetic owners" do
    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestNativeIII,
      CardRelationings,
      CardThreshold
    }

    [one, two] = InauguralComingAboard.pockets("ROOMING/01")

    IO.puts(
      "POCKET " <>
        Jason.encode!(
          Enum.map(
            CardThreshold.source()["pockets"],
            &Map.take(&1, ~w(key room road points basis))
          )
        )
    )

    {:ok, lock} =
      InauguralComingAboard.prospect(
        "ROOMING/01",
        one["key"],
        [0, 0],
        ResponsiveApproach.initial()
      )

    owners =
      for _ <- 1..2 do
        owner = Ecto.UUID.generate()
        {:ok, _} = Grounding.open_personal(owner, :ft)
        {:ok, _} = operate(owner, "inaugural_seat", %{})
        {:ok, _} = operate(owner, "inaugural_within", %{"direction" => 1})
        initial = Grounding.diorama_standing(owner).cards

        for n <- 1..8 do
          id = "ROOMING/0#{n}"
          {:ok, entered, _, room} = InauguralComingAboard.elect_rooming(initial, %{"door" => id})
          assert room["id"] == id
          {:ok, ^initial, _, _} = InauguralComingAboard.close_rooming(entered)

          for side <- ~w(A B) do
            points = Enum.map(room["points"], &CardRelationings.point(&1, side))
            IO.puts("PLATE " <> Jason.encode!([id, side, points]))
          end

          assert {:error, _} =
                   InauguralComingAboard.prospect(
                     id,
                     "missing-3",
                     [0, 0],
                     ResponsiveApproach.initial()
                   )

          if n != 1 do
            assert [] == InauguralComingAboard.pockets(id)

            assert {:error, _} =
                     AtRestNativeIII.operate(
                       owner,
                       initial,
                       AtRestNativeIII.initial(),
                       %{"action" => "door"},
                       id
                     )

            assert {:error, _} =
                     AtRestNativeIII.operate(
                       owner,
                       entered,
                       AtRestNativeIII.initial(),
                       %{"action" => "pocket", "address" => [0, 0]},
                       id
                     )

            for p <- [one, two],
                do:
                  assert(
                    {:error, _} =
                      InauguralComingAboard.prospect(
                        id,
                        p["key"],
                        [0, 0],
                        ResponsiveApproach.initial()
                      )
                  )

            assert {:error, _} = InauguralComingAboard.confirm(entered, lock)
          else
            {:ok, second} =
              InauguralComingAboard.prospect(id, two["key"], [0, 0], ResponsiveApproach.initial())

            {:ok, prepared} =
              AtRestNativeIII.operate(
                owner,
                entered,
                AtRestNativeIII.initial(),
                %{"action" => "pocket", "address" => [0, 0]},
                id
              )

            assert prepared.prospect == lock

            assert {:error, _} =
                     AtRestNativeIII.operate(
                       owner,
                       entered,
                       AtRestNativeIII.initial(),
                       %{
                         "action" => "poof-opening",
                         "door" => id,
                         "receiver" => two["key"],
                         "address" => [0, 0]
                       },
                       id
                     )

            assert {:ok, ^prepared} =
                     AtRestNativeIII.operate(
                       owner,
                       entered,
                       AtRestNativeIII.initial(),
                       %{
                         "action" => "poof-opening",
                         "door" => id,
                         "receiver" => one["key"],
                         "address" => [0, 0]
                       },
                       id
                     )

            # Observation on this cut only. A future first-only guard should change this outcome.
            outcome = elem(InauguralComingAboard.confirm(entered, second), 0)
            IO.inspect({:second_as_first, outcome})
            assert outcome == :error

            assert {:error, _} =
                     InauguralComingAboard.confirm(
                       entered,
                       Map.put(lock, "occasion", "replacement")
                     )
          end
        end

        elect = fn cards, n ->
          {:ok, next, _, _} =
            InauguralComingAboard.elect_rooming(cards, %{"door" => "ROOMING/0#{n}"})

          next
        end

        direct = elect.(initial, 3)
        assert Enum.reduce([1, 2, 3], initial, fn n, c -> elect.(c, n) end) == direct

        assert Enum.reduce(1..100, initial, fn _, c ->
                 Enum.reduce(1..8, c, fn n, prior ->
                   {:ok, back, _, _} = InauguralComingAboard.close_rooming(elect.(prior, n))
                   back
                 end)
               end) == initial

        {:ok, _} = operate(owner, "inaugural_rooming", %{"door" => "ROOMING/01"})
        {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => lock})
        seated = Grounding.diorama_standing(owner).cards

        nav = fn ->
          for chart <- ~w(A B), n <- 0..9 do
            r = CardMotor.nav_regard(n, chart)
            assert r.cob_course == nil
            assert String.contains?(r.cob_refusal, "endpoints")
            Map.take(r, [:card, :path, :interval, :cob_course, :cob_refusal])
          end
        end

        alias PublicSituationMachineTurnZero.Architecture.{
          AtRestSuccessor,
          ClosingFraming,
          ConjointDiorama
        }

        faces = ClosingFraming.current(ConjointDiorama.framing(seated, "A"))
        assert Enum.at(faces, 1).a.center == Enum.at(faces, 2).a.center
        IO.puts("FACES " <> Jason.encode!(faces))
        original_nav = nav.()
        assert length(original_nav) == 20
        IO.puts("NAV " <> Jason.encode!(original_nav))
        candidate = InauguralComingAboard.successor_candidate(seated)
        scope = AtRestSuccessor.read(seated, candidate["holding"])
        assert scope.receipt_present
        assert is_nil(scope.opening.mounted_entry)

        IO.puts(
          "SCOPE " <>
            Jason.encode!(Map.take(scope, [:opening, :ceiling, :receipt_present, :pockets]))
        )

        params = Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
        {:ok, pin} = InauguralComingAboard.successor_prospect(seated, params)
        IO.puts("PIN " <> Jason.encode!(pin["through"]))
        assert is_nil(pin["materialReceipt"])

        req = %{
          "holding" => candidate["holding"],
          "face" => "A",
          "expected_sequence" => seated["sequence"],
          "lock" => pin
        }

        assert {:ok, _, _, _} = InauguralComingAboard.confirm_successor(seated, req)

        assert {:error, _} =
                 InauguralComingAboard.confirm_successor(
                   seated,
                   Map.update!(req, "expected_sequence", &(&1 - 1))
                 )

        assert {:error, _} =
                 InauguralComingAboard.confirm_successor(
                   seated,
                   Map.put(req, "holding", "foreign")
                 )

        assert {:ok, next} = CardMotor.command(seated, :ft, "inaugural_successor", req)
        assert get_in(next, ["inaugural_coming_aboard", "successor"]) == pin
        assert {:error, _} = CardMotor.command(next, :ft, "inaugural_successor", req)
        IO.inspect({:linked, InauguralComingAboard.successor_boundary(next) != nil})

        assert {:error, _} =
                 InauguralComingAboard.confirm_successor(
                   seated,
                   put_in(req, ["lock", "predecessor", "occasion"], "replacement")
                 )

        for n <- 2..8,
            do:
              assert(
                {:error, _} =
                  InauguralComingAboard.successor_prospect(
                    seated,
                    Map.put(params, "door", "ROOMING/0#{n}")
                  )
              )

        assert nav.() == original_nav
        assert Grounding.diorama_standing(owner).cards == seated
        IO.puts("GUARDS first unchanged after wrong Holding, order and missing receivers")
        {:ok, _} = operate(owner, "ordinary_aboard", %{})
        draft(owner, ["garden"], "garden-notes", "I")
        cards = Grounding.diorama_standing(owner).cards
        {:ok, _} = AtRestRestep.regard(owner, cards, "personal", 9)
        current = read(owner)

        req = %{
          "frame" => current["frame"]["identity"],
          "digest" => current["stringRevision"],
          "gallery_extent" => "0.025",
          "gallery_locality" => "one"
        }

        {:ok, r} = Grounding.rooming_fashion(owner, "personal", {:interpolation_read, req}, nil)
        IO.inspect({:seven, r.gallery.output})

        for local <- ["two", "three", "ROOMING/02"] do
          assert {:error, _} =
                   Grounding.rooming_fashion(
                     owner,
                     "personal",
                     {:interpolation_read, Map.put(req, "gallery_locality", local)},
                     nil
                   )
        end

        {owner, req}
      end

    for {a, req} <- owners,
        {b, _} <- owners,
        a != b,
        do:
          assert(
            {:error, _} =
              Grounding.rooming_fashion(b, "personal", {:interpolation_read, req}, nil)
          )
  end

  defp seat do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [source | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, source["key"], [0, 0], ResponsiveApproach.initial())

    assert {:ok, _} = operate(owner, "inaugural_seat", %{})
    assert {:ok, _} = operate(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = operate(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => prospect})
    owner
  end

  defp draft(owner, path, id, text) do
    assert {:ok, _, exact} = Grounding.ordinary_resources(owner, "personal", path, id, 0)

    assert {:ok, _} =
             operate(owner, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => exact}
             })

    exact
  end

  defp read(owner) do
    assert {:ok, reading} = Grounding.rooming_fashion(owner, "personal", "read", nil)
    reading
  end

  defp operate(owner, operation, data),
    do: Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
end

defmodule Station30FoldTest do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardMotor,
    InauguralComingAboard
  }

  @door "ROOMING/01"
  test "each chart retains the original point after both senses" do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    act = fn local, fields -> AtRestNativeIII.operate("owner", cards, local, fields, @door) end
    read = &AtRestNativeIII.read(cards, &1, "owner", @door)

    for chart <- ~w(A B) do
      {:ok, start} =
        act.(AtRestNativeIII.initial(), %{
          "action" => "bar-preview",
          "door" => @door,
          "chart" => chart,
          "address" => [0.25, -0.125]
        })

      original = read.(start).bar

      last =
        Enum.reduce([0, 1, -1, 0, -1, 1, 0], start, fn sense, s ->
          {:ok, next} =
            act.(s, %{"action" => "bar-fold", "sense" => sense, "ticket" => original.ticket})

          %{bar: bar, receipt: nil} = read.(next)
          w = bar.wobbling

          IO.puts(
            "FOLD " <>
              Jason.encode!([
                chart,
                Map.take(w.square, [
                  :source,
                  :sense,
                  :angle_degrees,
                  :particular,
                  :delta,
                  :face,
                  :local
                ]),
                Enum.map(w.five_stations.rows, &Map.take(&1, [:station, :signed_up, :reference]))
              ])
          )

          next
        end)

      assert read.(last).bar.wobbling.square == original.wobbling.square
    end
  end
end

# Adapted from groundward_registration_test.exs with absent target and re-read.
defmodule Station30FileTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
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
          {a.token, selection(second_path, Map.put(second_file, "id", "missing-target"))},
          {b.token, selection(second_path, second_file)},
          {a.token, selection(sibling_path, second_file)},
          {a.token, selection(second_path, Map.put(second_file, "revision", "stale"))}
        ] do
      assert %{comparison: %{status: "held"}} = registered(token, input).files
    end

    assert nil == TheatreStanding.current_turn(file_cards(a.token))

    assert %{comparison: %{status: "registered", ancestry: [^parent, ^child]}} =
             registered(a.token, selection(second_path, second_file)).files

    assert snapshots([a, b]) == snapshots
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

  defp registered(token, selection),
    do: Grounding.groundward_registration(token, "personal", expected(token), selection)

  defp file(token, path, id) do
    assert {:ok, _, descriptor} = Grounding.ordinary_resources(token, "personal", path, id, 0)
    descriptor
  end

  defp event(owner, operation, data) do
    assert {:ok, _} = Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
  end

  defp file_cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp expected(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], standing["cardMotor"]["sequence"]]
  end

  defp snapshots(owners), do: Enum.map(owners, &Repo.get!(Standing, &1.id))
end
