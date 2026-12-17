defmodule PublicSituationMachineTurnZero.Grounding.RecursivePocketingTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRecursive,
    AtRestScene,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase
  }

  @moduletag :tmp_dir
  @first "First inaugural File File"
  @second "Second inaugural File File"

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    names = ["PSM_GROUNDWARD_CABINET_ROOT", "PSM_COMPOSITION_FIXTURE_DB"]
    previous = Map.new(names, &{&1, System.get_env(&1)})
    System.put_env(Enum.zip(names, [cabinet, Repo.config()[:database]]))
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    Application.put_env(app, :dev_routes, true)

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      Enum.each(previous, fn
        {name, nil} -> System.delete_env(name)
        {name, value} -> System.put_env(name, value)
      end)
    end)

    %{owner: seat()}
  end

  test "TURN Regarding keeps the native Holding and preserves identity through the reciprocal chart" do
    holding = "synthetic Holding"
    [comparison | _] = TraversalingPurchase.comparison_courses()
    turns = Enum.map(comparison["turns"], &Map.put(&1, "ship", holding))
    forged = List.last(turns) |> Map.put("ship", "different Holding") |> Map.put("index", 3)
    course = %{"ship" => holding, "turns" => turns ++ [forged]}
    cards = Map.put(CardMotor.initial(), "traversaling_purchase", course)
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    assert AtRestRecursive.read(cards, sources, nil).chronology == []
    assert AtRestRecursive.read(cards, sources, "different Holding").chronology == []

    reading = AtRestRecursive.read(cards, sources, holding)
    assert Enum.map(reading.chronology, & &1.turn) == [1, 2]
    assert Enum.map(reading.chronology, & &1.predecessor) == [0, 1]
    assert Enum.map(reading.chronology, & &1.source) == Enum.map(turns, & &1["aperture"])

    for entry <- reading.chronology do
      assert entry.point_office == "projected Footing"
      assert entry.reciprocal_point == CardRelationings.point(entry.point, "B")

      for {native, inverse} <-
            Enum.zip(entry.point, CardRelationings.native_point(entry.reciprocal_point, "B")) do
        assert_in_delta native, inverse, 1.0e-10
      end
    end

    assert reading.infrastructure.retained_purchase == nil
    assert reading.infrastructure.issuing.fitted_contact == nil
    assert reading.infrastructure.six_return.signed_endpoints == nil
    assert cards["traversaling_purchase"] == course
  end

  test "an interrupted pair stays private, then exact retry furnishes one child at each depth and a sibling",
       %{owner: owner, tmp_dir: cabinet} do
    path = ["garden", "plans"]
    source = resource(owner, path, "garden-log")
    prepared = draft(owner, path, source, @first)
    first = offer(owner, path, source)

    assert {:error, :interrupted_before_commit} =
             Repo.transaction(fn ->
               assert {:ok, _} = Grounding.furnish_pocketing(owner, :ft, first)
               Repo.rollback(:interrupted_before_commit)
             end)

    child_id = "pocketing-" <> first["ticket"]
    internal_file = "file-" <> first["ticket"]

    assert {:error, :resource} =
             Grounding.ordinary_resources(owner, "personal", path ++ [child_id], internal_file, 0)

    assert [_private_object] = Path.wildcard(Path.join([cabinet, "*", "*.json"]))
    assert {:ok, first_pair} = Grounding.furnish_pocketing(owner, :ft, first)
    assert {:ok, ^first_pair} = Grounding.furnish_pocketing(owner, :ft, first)
    assert first_pair["folder"]["ordinal"] == 1
    assert first_pair["lineage"]["antecedent"] == source
    assert first_pair["lineage"]["parentPath"] == path
    assert first_pair["standing"] =~ "PENDING UN-BUTTONING"
    assert cards(owner) == prepared

    child_path = path ++ [child_id]
    inaugural = resource(owner, child_path, internal_file)
    assert inaugural == first_pair["file"]

    assert {:ok, _, %{"preview" => @first}} =
             Grounding.ordinary_resources(owner, "personal", child_path, internal_file, 0,
               preview: true
             )

    later = draft(owner, child_path, inaugural, @second)
    second = offer(owner, child_path, inaugural)
    assert {:ok, ^first_pair} = Grounding.furnish_pocketing(owner, :ft, first)
    assert cards(owner) == later
    assert {:ok, second_pair} = Grounding.furnish_pocketing(owner, :ft, second)
    assert second_pair["lineage"]["antecedent"] == inaugural
    assert second_pair["lineage"]["parent"] == child_id
    assert second_pair["lineage"]["parentPath"] == child_path
    assert second_pair["folder"]["ordinal"] == 1

    draft(owner, path, source, "Sibling String")
    sibling = offer(owner, path, source)
    assert {:ok, sibling_pair} = Grounding.furnish_pocketing(owner, :ft, sibling)
    assert sibling_pair["folder"]["ordinal"] == 2
    assert sibling_pair["lineage"]["antecedent"] == source
    assert sibling_pair["lineage"]["parent"] == first_pair["lineage"]["parent"]
    refute sibling_pair["file"]["id"] == first_pair["file"]["id"]
    assert TheatreStanding.current_turn(cards(owner)) == nil
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)
  end

  test "read-only preparation and adverse elections preserve the previous Groundward Standing",
       %{owner: owner, tmp_dir: cabinet} do
    path = ["garden"]
    source = resource(owner, path, "garden-notes")
    cards = draft(owner, path, source, @first)
    first = offer(owner, path, source)
    assert Path.wildcard(Path.join([cabinet, "*", "*.json"])) == []
    assert {:error, _} = Grounding.pocketing_offer(owner, "work", path, source, nil)

    assert {:error, _} =
             Grounding.pocketing_offer(
               owner,
               "personal",
               ["garden", "personal", "garden"],
               source,
               nil
             )

    assert {:error, _} =
             Grounding.pocketing_offer(
               owner,
               "personal",
               path,
               Map.put(source, "revision", "stale"),
               nil
             )

    assert {:error, _} = Grounding.furnish_pocketing(owner, :tf, first)
    assert {:error, _} = Grounding.furnish_pocketing(seat(), :ft, first)
    assert cards(owner) == cards
    later = draft(owner, path, source, @second)
    assert {:error, _} = Grounding.furnish_pocketing(owner, :ft, first)
    assert cards(owner) == later
    assert Path.wildcard(Path.join([cabinet, "*", "*.json"])) == []
  end

  defp seat do
    owner = Ecto.UUID.generate()
    assert {:ok, %{"id" => "personal"}} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    operate(owner, "inaugural_seat", %{})
    operate(owner, "inaugural_within", %{"direction" => 1})
    operate(owner, "inaugural_rooming", %{"door" => door})
    operate(owner, "inaugural_confirm", %{"lock" => prospect})
    owner
  end

  defp draft(owner, path, source, text) do
    operate(owner, "ordinary_text", %{
      "text" => text,
      "turn" => "0",
      "draft_source" => %{"path" => path, "descriptor" => source}
    })

    operate(owner, "ordinary_station", %{
      "count" => 2,
      "predicate" => "seated",
      "effect" => "unbutton",
      "revision" => FurnishingSurface.digest(text)
    })
  end

  defp cards(owner) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(owner)
    cards
  end

  defp offer(owner, path, source) do
    assert {:ok, offer} = Grounding.pocketing_offer(owner, "personal", path, source, nil)
    offer
  end

  defp resource(owner, path, file) do
    assert {:ok, _, descriptor} = Grounding.ordinary_resources(owner, "personal", path, file, 0)
    descriptor
  end

  defp operate(owner, operation, params) do
    assert {:ok, cards} = Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
    cards
  end
end
