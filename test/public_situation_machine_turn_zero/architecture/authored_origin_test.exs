defmodule PublicSituationMachineTurnZero.Grounding.AuthoredOriginTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, Standing}

  @moduletag :tmp_dir
  @text "An identical authored String"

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

    %{owner: new_owner()}
  end

  test "authored origin wins over comparison, explicit conflicting claim refuses, equal text retains distinct sources",
       %{owner: owner} do
    first = selection(owner, ["garden"], "garden-notes")
    second = selection(owner, ["garden", "plans"], "garden-log")

    prepared = draft(owner, first, 0)
    command = request(prepared, 0)
    readback = standing(owner)

    assert {:error, reason} =
             operate(owner, "surface_open", Map.put(command, "ordinary_source", second))

    assert reason =~ "exact authorized authored File"
    assert standing(owner) == readback
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)

    assert {:ok, issued} =
             operate(owner, "surface_open", Map.put(command, "ordinary_source", first))

    origin = AuthoredOrigin.read(issued)["record"]
    assert origin["descriptor"] == first["descriptor"]
    assert origin["folderPath"] == ["garden"]
    assert origin["predecessor"]["turn"] == 0
    assert origin["authoredRevision"] == FurnishingSurface.digest(@text)
    assert origin["material"] == issued["piece"]["id"]
    assert origin["holding"] == "personal"
    assert origin["ownerScope"] == FurnishingSurface.digest(owner <> ":personal")
    assert origin["ownerScope"] != owner
    assert origin["acquisition"]["turn"] == 1

    assert {:ok, %{files: [%{entry: index, status: :verified, material: file}]}} =
             Grounding.cabinet(owner, :tf)

    assert index["authoredOrigin"] == origin
    assert file["authoredOrigin"] == origin
    refute index["digest"] == origin["authoredRevision"]
    refute origin["descriptor"]["revision"] == "sha256:" <> index["digest"]

    assert selection(owner, second["path"], second["descriptor"]["id"]) == second
    assert AuthoredOrigin.read(standing(owner)["cardMotor"])["record"] == origin

    prepared = draft(owner, second, 1)
    assert {:ok, onward} = operate(owner, "surface_open", request(prepared, -1.25))
    later = AuthoredOrigin.read(onward)["record"]
    assert later["authoredRevision"] == origin["authoredRevision"]
    refute later["descriptor"]["revision"] == origin["descriptor"]["revision"]

    assert later["predecessor"] ==
             Map.merge(
               Map.take(origin, ~w(material)),
               %{"turn" => 1, "revision" => origin["authoredRevision"]}
             )

    assert later["folderPath"] == ["garden", "plans"]
    assert later["acquisition"]["turn"] == 2

    other = new_owner()
    other_prepared = draft(other, first, 0)

    assert {:ok, independently_issued} =
             operate(other, "surface_open", request(other_prepared, 0))

    independently_bound = AuthoredOrigin.read(independently_issued)["record"]
    assert independently_bound["descriptor"] == origin["descriptor"]
    refute independently_bound["ownerScope"] == origin["ownerScope"]
    refute independently_bound["acquisition"]["identity"] == origin["acquisition"]["identity"]
  end

  test "stale, foreign and wrong-root claims preserve the drafted occasion", %{owner: owner} do
    selection = selection(owner, ["garden"], "garden-notes")
    prepared = draft(owner, selection, 0)
    command = request(prepared, 0)
    snapshot = standing(owner)
    other = new_owner()
    wrong_root = put_in(selection, ["path"], ["work"])
    foreign = put_in(selection, ["descriptor", "scope"], "work")
    stale = put_in(selection, ["descriptor", "revision"], "sha256:stale")

    for claim <- [wrong_root, foreign, stale] do
      assert {:error, _} =
               operate(owner, "surface_open", Map.put(command, "ordinary_source", claim))
    end

    assert {:error, _} = operate(other, "surface_open", command)
    assert {:error, _} = Grounding.card_event(owner, :tf, "surface_open", command, prepared)
    assert standing(owner) == snapshot

    original = Repo.get!(Standing, owner)
    cards_path = ["lanes", "personal", "cardMotor"]

    changed =
      put_in(original.standing, cards_path ++ ["furnishing_surface", "draftSource"], stale)

    Repo.update!(Ecto.Changeset.change(original, standing: changed))
    assert {:error, reason} = operate(owner, "surface_open", command)
    assert reason =~ "exact authorized authored File"
    assert TheatreStanding.current_turn(standing(owner)["cardMotor"]) == nil
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)
  end

  test "interrupted publication leaves no authorized index and exact retry creates one TURN and one File",
       %{owner: owner, tmp_dir: root} do
    prepared = draft(owner, nil, 0)
    before = standing(owner)
    command = request(prepared, 0)

    assert {:error, :interrupted_publication} =
             Repo.transaction(fn ->
               assert {:ok, acquired} = operate(owner, "surface_open", command)
               assert AuthoredOrigin.read(acquired)["record"]["kind"] == "local-string"
               Repo.rollback(:interrupted_publication)
             end)

    assert standing(owner) == before
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :tf)
    [unpublished] = Path.wildcard(Path.join([root, "*", "*.json"]))
    assert File.regular?(unpublished)

    assert {:ok, issued} = operate(owner, "surface_open", command)
    stored = standing(owner)["cardMotor"]
    assert AuthoredOrigin.read(stored) == AuthoredOrigin.read(issued)
    assert {:ok, ^stored} = operate(owner, "surface_open", command)
    assert {:ok, %{files: [%{status: :verified, entry: index}]}} = Grounding.cabinet(owner, :ft)
    assert index["turn"] == 1
    assert Path.wildcard(Path.join([root, "*", "*.json"])) == [unpublished]

    draft(owner, nil, 1)
    retained = standing(owner)["cardMotor"]
    assert {:ok, ^retained} = operate(owner, "surface_open", command)
    assert standing(owner)["cardMotor"] == retained
  end

  test "historical selected File stays visible without promotion to authored origin", %{
    owner: owner
  } do
    selected = selection(owner, ["garden"], "garden-notes")
    prepared = draft(owner, selected, 0)
    assert {:ok, issued} = operate(owner, "surface_open", request(prepared, 0))

    old =
      update_in(
        issued,
        ["traversaling_purchase", "turns", Access.at(-1), "reciprocalSuccession"],
        &Map.delete(&1, "authoredOrigin")
      )

    assert %{"standing" => "historical-origin-unresolved", "legacySelection" => descriptor} =
             AuthoredOrigin.read(old)

    assert descriptor == selected["descriptor"]
  end

  defp new_owner do
    owner = Ecto.UUID.generate()
    assert {:ok, %{"id" => "personal"}} = Grounding.open_personal(owner, :ft)
    assert {:ok, _} = operate(owner, "ordinary_aboard", %{})
    owner
  end

  defp operate(owner, operation, params),
    do: Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())

  defp standing(owner) do
    assert {:ok, result} = Grounding.read(owner)
    result
  end

  defp selection(owner, path, file) do
    assert {:ok, _, resource} = Grounding.ordinary_resources(owner, "personal", path, file, 0)
    %{"descriptor" => resource, "path" => path}
  end

  defp draft(owner, source, turn) do
    assert {:ok, _} =
             operate(owner, "ordinary_text", %{
               "text" => @text,
               "turn" => to_string(turn),
               "draft_source" => source
             })

    assert {:ok, prepared} = operate(owner, "ordinary_square", %{"index" => 3})
    prepared
  end

  defp request(cards, bearing) do
    %{
      "bearing" => bearing,
      "token" =>
        FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards, bearing)),
      "expected_holding" => "personal",
      "expected_sequence" => cards["sequence"]
    }
  end
end
