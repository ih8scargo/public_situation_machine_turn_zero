unless Code.ensure_loaded?(PublicSituationMachineTurnZero.Architecture.SeatRegistration),
  do: Code.require_file("registration.exs", __DIR__)

defmodule Bill134.FilingTest do
  # Reuse the authenticated synthetic Cabinet course from authored_origin_test.exs.
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestConjoint,
    SeatRegistration,
    ResponsiveApproach,
    UpstandingRegarding
  }

  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.AuthoredOrigin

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

  defp current(owner, issued) do
    state = standing(owner)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    p = AuthoredOrigin.read(issued)
    {:acquired, d, path} = AtRestConjoint.acquired_file_origin(p)
    turn = TheatreStanding.current_turn(issued)["index"]

    assert {:ok, root, nil} =
             Grounding.ordinary_resources(owner, "personal", [], nil, turn, standing: expected)

    assert {:ok, _, resource} =
             Grounding.ordinary_resources(owner, "personal", path, d["id"], turn,
               revision: d["revision"],
               standing: expected
             )

    assert resource == Map.delete(d, "preview")

    assert {:error, :resource} =
             Grounding.ordinary_resources(owner, "personal", path, d["id"], turn,
               revision: "stale",
               standing: expected
             )

    assert {:error, :resource} =
             Grounding.ordinary_resources(owner, "personal", path, d["id"], turn,
               standing: List.replace_at(expected, 1, -1)
             )

    assert {:error, :resource} =
             Grounding.ordinary_resources(owner, "work", path, d["id"], turn, standing: expected)

    %{
      folder: Map.take(root, ~w(id label)),
      acquired_file: %{
        office: :acquired,
        path: path,
        descriptor: Map.take(resource, ~w(id label source revision folder))
      },
      provenance: p
    }
  end

  test "Regarding and prospective STAGING leave material, TURN and Cabinet untouched", %{
    owner: owner
  } do
    source = selection(owner, ["garden"], "garden-notes")
    staged = draft(owner, source, 0)
    snapshot = standing(owner)
    assert is_nil(TheatreStanding.current_turn(staged))
    assert is_nil(UpstandingRegarding.source(staged, ResponsiveApproach.initial()))
    assert AuthoredOrigin.read(staged)["standing"] == "unacquired"
    s = Map.new(AtRestScene.read().things, &{&1.id, &1})
    assert {:ok, packet} = SeatRegistration.read(s, "A")
    assert SeatRegistration.filing(staged, %{}, {packet, s, "A"}, owner, true) == nil
    other = selection(owner, ["garden", "plans"], "garden-log")

    assert {:error, _} =
             operate(owner, "surface_open", Map.put(request(staged, 0), "ordinary_source", other))

    assert snapshot == standing(owner)
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)
  end

  test "one owner, two distinct acquired Files, fresh scope and exact Return", %{owner: owner} do
    first = selection(owner, ["garden"], "garden-notes")
    second = selection(owner, ["garden", "plans"], "garden-log")
    s = Map.new(AtRestScene.read().things, &{&1.id, &1})
    owner_scope = FurnishingSurface.digest(owner <> ":personal")
    {:ok, a} = SeatRegistration.read(s, "A")
    {:ok, b} = SeatRegistration.read(s, "B")
    staged = draft(owner, first, 0)
    assert {:ok, issued} = operate(owner, "surface_open", request(staged, 0))
    snap = standing(owner)
    g = current(owner, issued)
    assert g.folder["id"] != g.acquired_file.descriptor["id"]

    assert {:ok, %{files: [%{entry: index, status: :verified, material: file}]}} =
             Grounding.cabinet(owner, :tf)

    assert index["authoredOrigin"] == file["authoredOrigin"] and
             file["authoredOrigin"] == g.provenance["record"]

    assert %{groundward: key, toward: key, turn: 1} =
             SeatRegistration.filing(issued, g, {a, s, "A"}, owner_scope, true)

    assert key == a.source
    assert SeatRegistration.filing(issued, g, {b, s, "B"}, owner_scope, true).toward == key

    for wrong <- [
          put_in(g, [:folder, "id"], "foreign"),
          put_in(g, [:acquired_file, :descriptor, "id"], second["descriptor"]["id"]),
          put_in(g, [:acquired_file, :descriptor, "revision"], "old"),
          put_in(g, [:acquired_file, :path], second["path"]),
          %{g | acquired_file: nil},
          %{g | provenance: AuthoredOrigin.read(staged)}
        ] do
      refute SeatRegistration.filing(issued, wrong, {a, s, "A"}, owner_scope, true)
    end

    refute SeatRegistration.filing(issued, g, {a, s, "A"}, owner_scope, false)
    refute SeatRegistration.filing(issued, g, {a, s, "A"}, "foreign", true)
    refute SeatRegistration.filing(issued, g, {%{a | source: "stale"}, s, "A"}, owner_scope, true)
    refute SeatRegistration.filing(staged, g, {a, s, "A"}, owner_scope, true)
    source = UpstandingRegarding.source(issued, ResponsiveApproach.initial())
    assert source["identity"]["material"] == g.provenance["record"]["material"]
    initial = UpstandingRegarding.initial()

    active =
      UpstandingRegarding.apply(source, initial, "grip", %{"token" => source["token"]})

    assert active.active == source["token"] and active.face == "B"
    assert is_map(UpstandingRegarding.read(source, active))
    returned = UpstandingRegarding.apply(source, active, "return", %{})
    refute returned.active
    assert returned.face == "A" and returned.sweep == 0
    assert snap == standing(owner)
    next = draft(owner, second, 1)
    assert {:ok, later} = operate(owner, "surface_open", request(next, 1))
    next_read = current(owner, later)
    refute SeatRegistration.filing(later, g, {a, s, "A"}, owner_scope, true)

    assert %{groundward: ^key, toward: ^key, turn: 2} =
             SeatRegistration.filing(later, next_read, {a, s, "A"}, owner_scope, true)

    refute next_read.acquired_file == g.acquired_file

    assert next_read.provenance["record"]["predecessor"]["material"] ==
             g.provenance["record"]["material"]

    assert SeatRegistration.read(s, "A") == {:ok, a}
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
