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
    assert first["folder"]["parent"] == "plans"
    assert first_file["id"] != source["id"]
    assert first["folder"]["id"] != source["id"]
    assert first_file["folder"] == first["folder"]["id"]
    assert second["folder"]["parent"] == first["folder"]["id"]
    assert sibling["folder"]["parent"] == first["folder"]["parent"]
    assert sibling["folder"]["id"] != first["folder"]["id"]
    assert file(a.token, path, source["id"]) == source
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
          {a.token, selection(second_path ++ [first["folder"]["id"]], first_file)},
          {a.token, selection(first_path ++ [first["folder"]["id"]], first_file)},
          {a.token, selection(path, second_file)},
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
