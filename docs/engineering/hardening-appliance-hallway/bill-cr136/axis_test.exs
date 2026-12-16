unless Code.ensure_loaded?(PublicSituationMachineTurnZero.Architecture.CarriedSection),
  do: Code.require_file("axis.exs", __DIR__)

defmodule PublicSituationMachineTurnZero.CR136Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CarriedSection,
    HeldPurchase,
    GroundwardUpstanding,
    Computatorium,
    ClaspedSections,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AcquiredTail,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    SameMaterialSource,
    TheatreStanding
  }

  # CR-092 synthetic course at bb85f4b1. Both acquisitions use the ordinary writer.
  defp pair do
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
      Enum.reduce(
        [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        CardMotor.initial(),
        fn {operation, data}, cards -> command.(cards, operation, data) end
      )

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn cards, text, index ->
      cards
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => text,
        "turn" => Integer.to_string(index)
      })
      |> command.("ordinary_square", %{"index" => 3})
    end

    first_stage =
      seated |> command.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

    first_stage =
      command.(first_stage, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(first_stage),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })

    first_proposal = FurnishingSurface.ordinary_proposal(first_stage)

    first =
      command.(first_stage, "surface_open", %{
        "token" => FurnishingSurface.token(first_stage, first_proposal)
      })

    %{"index" => 1} = prior = TheatreStanding.current_turn(first)
    next_stage = draft.(first, "R SECOND · synthetic String", 1)

    %{prepared: %{preceding: 1}, acquired: %{turn: 1}} =
      AtRestRestep.read(next_stage, holding, nil)

    ^prior = TheatreStanding.current_turn(next_stage)
    true = first["piece"] == next_stage["piece"]
    nil = AtRestRestep.read(next_stage, "foreign", nil).prepared

    bearing = prior["bearing"] - 1.25
    proposal = FurnishingSurface.ordinary_proposal(next_stage, bearing)
    token = FurnishingSurface.token(next_stage, proposal)

    {:error, _} =
      CardMotor.command(next_stage, :ft, "surface_open", %{
        "token" => token,
        "holding" => "foreign",
        "bearing" => bearing
      })

    cards = command.(next_stage, "surface_open", %{"token" => token, "bearing" => bearing})
    %{"index" => 2} = TheatreStanding.current_turn(cards)

    {:error, _} =
      CardMotor.command(cards, :ft, "surface_open", %{
        "token" => token,
        "holding" => holding,
        "bearing" => bearing
      })

    {first_stage, first, next_stage, cards, command}
  end

  test "current ordered VII and signed predecessor remain distinct from prospective and visiting offices" do
    {stage, first, next, cards, command} = pair()
    token = fn c -> SameMaterialSource.read(c).binding.token end
    refute CarriedSection.read(stage, "A", token.(first))
    refute CarriedSection.read(cards, "A", token.(first))
    assert CarriedSection.read(next, "A", token.(first)).turn == 1
    refute CarriedSection.read(cards, "visitor", token.(cards))

    rows =
      for c <- [first, cards], chart <- ~w(A B) do
        a = CarriedSection.read(c, chart, token.(c))
        assert a
        assert a == CarriedSection.read(command.(c, "regard", %{"delta" => 24}), chart, token.(c))
        held = HeldPurchase.read(c, chart, token.(c))
        assert held.comparison.inverse < 1.0e-9 and held.comparison.wrong_order > 1

        refute held.pivot || held.incidence.supported_pivot || held.comparison.table_axis ||
                 a.table_axis

        for {row, x} <- Enum.zip(a.section ++ a.centered_footing_trial, [-2, 2, -1.5, 1.5]) do
          [u, v, d] = row.local
          assert_in_delta u, x, 1.0e-9
          assert abs(v) + abs(d) + row.inverse < 1.0e-9
        end

        for row <- a.screen_handle, do: assert(List.last(row.local) < -1.7)
        t = TheatreStanding.current_turn(c)

        {_, _, local, axes, _, _} =
          TraversalingPurchase.seventh_transfer(
            t["plane"]["center"],
            t["plane"]["basis"],
            t["regarding"]
          )

        Map.merge(a, %{
          source_local: local,
          axes_va: axes,
          control: held.comparison,
          head_va: t["reciprocalSuccession"]["headTail"]["head"]["projected"]["point"]
        })
      end

    [a, b, second, other] = rows
    assert a.extent == 24 and second.extent == 27

    assert a.pin == a.reliable_start and second.pin == a.frame.center and
             second.pin == second.purchase_from

    assert other.pin == b.frame.center and other.pin == CardRelationings.point(second.pin, "B")
    assert second.reliable_start == a.reliable_start and second.pin != a.reliable_start
    trail = AcquiredTail.read(cards, "A")
    assert trail.same_path and not trail.same_registration
    assert a.section != second.section

    for {l, r} <- Enum.zip(a.section, b.section),
        do:
          assert(
            CardRelationings.point(l.point, "B") == r.point or
              (r.inverse < 1.0e-9 and
                 Enum.zip_with(l.point, r.native, &abs(&1 - &2)) |> Enum.max() < 1.0e-9)
          )

    loom = GroundwardUpstanding.weaving(stage, AtRestRestep.read(stage, "test", nil), "A").loom
    assert loom.pointer.cubical_reservation["extent"] == 24
    refute loom.pointer.interim_tail || loom.pointer.fitted_segment_pinning
    assert loom.road_tail["point"] == a.frame.center

    if path = System.get_env("CR136_AXIS") do
      File.write!(
        path,
        Jason.encode!(
          %{
            acquired: rows,
            bar: Computatorium.reference().bar,
            pivots: CardRelationings.continuing()["pivot"],
            table: ClaspedSections.table("A").center,
            bore: Map.take(ClaspedSections.table("A"), [:top, :underside, :bore, :radius]),
            bore_stations:
              Enum.map(Enum.take(Computatorium.stringing_sections()["table-bore"], 2), &hd/1),
            prospective: ProjectioningManifold.prospective_tail(nil),
            axis: hd(ProjectioningManifold.reliable()["here"]["basis"]),
            staging: Map.take(loom, [:receiving_comparison, :pointer])
          },
          pretty: true
        ) <> "\n"
      )
    end
  end

  test "the existing history separates trajectory, navigation and custody" do
    alias PublicSituationMachineTurnZero.Grounding.Continuity
    {stage, first, _, cards, _} = pair()
    now = ~U[2026-12-16 00:00:00Z]
    lane = %{"folder" => %{"id" => "test"}, "cardMotor" => stage}
    one = Continuity.motor(lane, :ft, "surface_open", first, now)
    same = Continuity.motor(one, :ft, "surface_open", first, now)
    assert same == one
    nav = Continuity.motor(one, :tf, "conjoint_reference", first, now)
    two = Continuity.motor(nav, :ft, "surface_open", cards, now)
    selected = %{"material" => first["piece"]["id"], "reference" => "synthetic"}
    saved = Map.put(two, "cabinet_files", %{"synthetic" => selected})

    kept =
      Continuity.cabinet(
        %{"test" => two},
        %{"test" => saved},
        "test",
        "preserve",
        selected["material"],
        now
      )

    desk = Continuity.desk(kept, [])

    assert Enum.map(desk.events, &{&1["occasion"], &1["turn"], &1["kind"]}) ==
             [{1, 1, "trajectory"}, {2, 1, "navigation"}, {3, 2, "trajectory"}, {4, 2, "custody"}]

    assert hd(desk.events)["material"] == List.last(desk.events)["material"]
    assert Enum.all?(desk.events, &(&1["holding"] == "test" and is_binary(&1["authority"])))
    refute Continuity.withdrawal(desk, selected["material"]).actual
  end

  test "receipt, provenance, endpoint order and independent address checks" do
    {_, _, _, cards, _} = pair()
    key = ["traversaling_purchase", "turns", Access.at(-1)]
    r = key ++ ["reciprocalSuccession"]
    g = r ++ ["groundwardCoursing"]
    token = SameMaterialSource.read(cards).binding.token
    t = TheatreStanding.current_turn(cards)
    [_, right | _] = t["plane"]["corners"]

    for {path, value} <- [
          {key ++ ["aperture"], "other"},
          {key ++ ~w(deformation fraction), 0.75},
          {key ++ ~w(deformation carried), Enum.reverse(t["deformation"]["carried"])},
          {g ++ ~w(handle from), right},
          {g ++ ~w(handle direction), [0, 0, 0]},
          {g ++ ~w(receiving center), t["plane"]["center"]},
          {g ++ ~w(receiving basis), t["plane"]["basis"]},
          {g ++ ~w(receiving chart), "A"},
          {g ++ ~w(receiving corners), t["plane"]["corners"]},
          {g ++ ~w(pointer), nil},
          {g ++ ~w(pointer authoredRevision), "wrong"},
          {g ++ ~w(weaving file), nil},
          {r ++ ~w(revision), "other"},
          {r ++ ["authoredMarks", "marks", Access.at(0), "identity"], "other"},
          {r ++ ~w(headTail tail point), [0, 0, 0]}
        ] do
      refute CarriedSection.read(put_in(cards, path, value), "A", token), inspect(path)
    end
  end
end

defmodule Bill136.SweepTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding,
    CarriedSection,
    SameMaterialSource
  }

  @moduletag :tmp_dir
  test "isolated signed Cross LOCK, wrong face, reversed drag, one confirmation and exact replay",
       %{tmp_dir: cabinet} do
    db = Repo.config()[:database]
    assert db == "psm_thirtieth_restep_bill136"

    assert System.get_env("PSM_THIRTIETH_SYNTHETIC_RESTEP") == "1" and
             System.get_env("PSM_TWO_ZERO_LOCALITIES") == "1"

    app = :public_situation_machine_turn_zero
    old = Application.get_all_env(app)
    names = ~w(PSM_GROUNDWARD_CABINET_ROOT PSM_COMPOSITION_FIXTURE_DB)
    prior = Map.new(names, &{&1, System.get_env(&1)})
    File.chmod!(cabinet, 0o700)
    System.put_env(Enum.zip(names, [cabinet, db]))

    on_exit(fn ->
      for k <- [:dev_routes, :private_machine] do
        if Keyword.has_key?(old, k),
          do: Application.put_env(app, k, old[k]),
          else: Application.delete_env(app, k)
      end

      for {k, v} <- prior, do: if(v, do: System.put_env(k, v), else: System.delete_env(k))
    end)

    Application.put_env(app, :dev_routes, true)
    Application.put_env(app, :private_machine, database: db, synthetic_restep: true)
    assert AtRestRestep.synthetic?()
    owner = Ecto.UUID.generate()
    {:ok, %{"id" => holding}} = Grounding.open_personal(owner, :ft)

    read = fn ->
      {:ok, s} = Grounding.read(owner)
      s["cardMotor"]
    end

    command = fn k, v ->
      {:ok, c} = Grounding.card_event(owner, :ft, k, v, CardMotor.initial())
      c
    end

    door = InauguralComingAboard.prepared()
    [_, p | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, p["key"], [0, 0], ResponsiveApproach.initial())

    for {k, v} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}},
          {"ordinary_aboard", %{}}
        ],
        do: command.(k, v)

    {:ok, _, file} =
      Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)

    for n <- 0..1 do
      stage =
        command.("ordinary_text", %{
          "draft_source" => %{"descriptor" => file, "path" => ["garden"]},
          "text" => String.duplicate("A", 24 + 3 * n),
          "turn" => to_string(n)
        })

      {:ok, regarded} = AtRestRestep.regard(owner, stage, holding, 0)
      assert TheatreStanding.current_turn(stage) == TheatreStanding.current_turn(regarded)
      {:ok, lock} = AtRestRestep.lock(owner, regarded, holding)
      ready = read.()
      assert TheatreStanding.current_turn(ready) == TheatreStanding.current_turn(stage)

      params = %{
        "face" => "A",
        "token" => lock.token,
        "from" => [300, 80],
        "toward" => [300, 225]
      }

      sweep = fn c, p -> AtRestRestep.sweep(owner, c, holding, lock, p) end

      for bad <- [%{"face" => "B"}, %{"token" => "wrong"}, %{"toward" => [300, 5]}],
          do: assert(match?({:error, _}, sweep.(ready, Map.merge(params, bad))))

      assert ready == read.()
      assert {:ok, issued} = sweep.(ready, params)
      assert TheatreStanding.current_turn(issued)["index"] == n + 1

      assert CarriedSection.read(issued, "A", SameMaterialSource.read(issued).binding.token).extent ==
               24 + 3 * n

      acquired = read.()
      assert acquired["sequence"] == issued["sequence"]
      fresh = SameMaterialSource.read(acquired).binding
      prior = SameMaterialSource.read(issued).binding
      assert Map.delete(fresh, :token) == Map.delete(prior, :token)

      assert CarriedSection.read(acquired, "A", fresh.token) ==
               CarriedSection.read(issued, "A", prior.token)

      if n == 1 do
        refute fresh.token == prior.token
        refute CarriedSection.read(acquired, "A", prior.token)
      end

      assert {:error, _} = sweep.(issued, params)
      assert read.() == acquired
    end
  end
end
