defmodule PublicSituationMachineTurnZero.Grounding.RoomingLinePlacementTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  @moduletag :tmp_dir
  @password "synthetic-private-passphrase"
  @selection %{"level" => 0, "room" => "ROOMING/01", "kind" => "door", "visibility" => "own"}

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)

    variables = %{
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
      "PSM_COMPOSITION_FIXTURE_DB" => Repo.config()[:database]
    }

    previous = Map.new(variables, fn {key, _} -> {key, System.get_env(key)} end)
    System.put_env(variables)
    Application.put_env(app, :dev_routes, true)
    Code.require_file("../../browser/appliance_observationing_harbor_fixture.exs", __DIR__)

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end
    end)

    :ok
  end

  test "two authenticated Pocketings retain exact independent placements and sole own effects" do
    a = CR058HarborFixture.profile()
    b = CR058HarborFixture.profile()
    assert {:error, :line_source_held} = run(a.token, "A", "durable-read")
    file_a = open(a.token, "garden-log")
    file_b = open(b.token, "garden-log")
    before_a = Repo.get!(Standing, a.owner)
    before_b = Repo.get!(Standing, b.owner)

    assert {:ok, one} = run(a.token, "A", "durable-read")
    assert {:ok, two} = run(b.token, "B", "durable-read")
    assert one.binding != two.binding
    assert one.native == two.native and one.signed != two.signed
    assert one.history == [] and two.history == []
    assert Repo.get!(Standing, a.owner) == before_a
    assert Repo.get!(Standing, b.owner) == before_b

    first = placement(one, "Stay here until I ask.")
    assert {:ok, added} = run(a.token, "A", "durable-place", first)
    assert added.placement["operation_performed"] == false
    assert added.placement["needle"]["returned"]
    assert added.placement["own_provenance"]["turn"] == 0
    assert added.placement["own_provenance"]["term"] == nil
    assert added.placement["line"]["ordered_points"] == one.native
    assert added.placement["supersedes"] == nil
    assert {:ok, replay} = run(a.token, "B", "durable-place", first)
    assert replay.replayed and replay.election_receipt == added.election_receipt
    assert {:error, :line_source_held} = run(b.token, "B", "durable-place", first)

    assert {:error, :line_source_held} =
             run(a.token, "A", "durable-read", %{"visibility" => "public"})

    assert {:error, :line_source_held} = run(a.token, "C", "durable-read")

    assert {:error, :line_source_held} =
             run(a.token, "A", "durable-read", %{"room" => "ROOMING/02"})

    assert {:error, :line_source_held} = run(a.owner, "A", "durable-read", %{}, expected(a.token))

    assert {:error, :line_source_held} =
             run(a.token, "A", "durable-read", %{}, ["personal", -1, -1])

    assert Repo.get!(Standing, b.owner) == before_b

    assert {:error, :line_condition_held} = operate(a, added, "durable-inquire")

    assert {:error, :line_placement_held} =
             operate(a, added, "durable-condition", %{
               "setting" => "execute",
               "condition_revision" => 0
             })

    assert {:ok, conditioned} =
             operate(a, added, "durable-condition", %{
               "setting" => "inquire_on_request",
               "condition_revision" => 0
             })

    assert conditioned.condition["revision"] == 1
    assert conditioned.can_inquire
    assert {:ok, asked} = operate(a, conditioned, "durable-inquire")
    assert asked.question =~ "What relation shall we inspect"
    assert asked.revision == conditioned.revision

    assert {:ok, lanterned} = operate(a, conditioned, "durable-lantern")
    assert lanterned.own_lanterning and lanterned.visibility == "Own HERE only"
    assert {:ok, proposed} = operate(a, lanterned, "durable-propose")
    assert proposed.proposal["status"] =~ "pending"

    assert {:ok, revised} =
             run(a.token, "A", "durable-place", placement(proposed, "Wait quietly."))

    assert revised.placement["supersedes"] == added.placement["id"]
    assert revised.condition == conditioned.condition
    refute revised.can_inquire
    refute revised.own_lanterning
    assert revised.proposal == nil
    assert length(revised.history) == 2

    assert {:error, :line_revision_held} =
             run(a.token, "A", "durable-place", placement(proposed, "Another stale change"))

    assert {:ok, _, ^file_a} =
             Grounding.ordinary_resources(
               a.token,
               "personal",
               ["garden", "plans"],
               "garden-log",
               0
             )

    assert {:ok, _, ^file_b} =
             Grounding.ordinary_resources(
               b.token,
               "personal",
               ["garden", "plans"],
               "garden-log",
               0
             )

    assert {:ok, placed_b} =
             run(b.token, "B", "durable-place", placement(two, "B independently places."))

    assert placed_b.placement["own_provenance"]["owner"] !=
             added.placement["own_provenance"]["owner"]

    assert {:ok, b_condition} =
             operate(b, placed_b, "durable-condition", %{
               "setting" => "quiet",
               "condition_revision" => 0
             })

    assert b_condition.condition["setting"] == "quiet"
    assert {:ok, reopened} = run(a.token, "B", "durable-read")
    assert reopened.placement == revised.placement
    assert reopened.condition == conditioned.condition
    assert stripped(Repo.get!(Standing, a.owner)) == stripped(before_a)
    assert stripped(Repo.get!(Standing, b.owner)) == stripped(before_b)

    assert {:ok, renewed} =
             CoStewardingProfile.authenticate(a.name, @password, preserve_standing: true)

    assert {:ok, returned} = run(renewed, "A", "durable-read")
    assert returned.placement == reopened.placement
    assert {:error, :line_source_held} = run(a.token, "A", "durable-read", %{}, expected(renewed))

    # Staying on the same named jamb does not revive an earlier File occurrence.
    open(renewed, "garden-notes")
    assert {:ok, changed_source} = run(renewed, "A", "durable-read")
    assert changed_source.binding != returned.binding
    assert changed_source.placement == nil
    assert {:error, :line_source_held} = run(renewed, "A", "durable-place", first)
    open(renewed, "garden-log")
    assert {:ok, same_text_new_occurrence} = run(renewed, "A", "durable-read")
    refute same_text_new_occurrence.binding == returned.binding
    assert same_text_new_occurrence.placement == nil
  end

  defp open(token, file) do
    path = if file == "garden-notes", do: ["garden"], else: ["garden", "plans"]
    assert {:ok, _, descriptor} = Grounding.ordinary_resources(token, "personal", path, file, 0)

    assert {:ok, _} =
             CR058HarborFixture.event(token, "ordinary_text", %{
               "text" => "Same synthetic preparation",
               "turn" => "0",
               "draft_source" => %{"path" => path, "descriptor" => descriptor}
             })

    descriptor
  end

  defp expected(token) do
    assert {:ok, row} = Grounding.read(token)
    [row["scope"], row["revision"], row["cardMotor"]["sequence"]]
  end

  defp run(token, chart, election, overrides \\ %{}, expected \\ nil) do
    request =
      Map.merge(Map.merge(@selection, %{"chart" => chart, "election" => election}), overrides)

    Grounding.rooming_line_placement(token, "personal", expected || expected(token), request)
  end

  defp placement(read, text) do
    %{
      "binding" => read.binding,
      "expected" => read.revision,
      "text" => text,
      "antecedent" => read.placement["id"]
    }
  end

  defp operate(owner, read, action, params \\ %{}) do
    run(
      owner.token,
      "A",
      action,
      Map.merge(
        %{
          "binding" => read.binding,
          "expected" => read.revision,
          "placement" => read.placement["id"]
        },
        params
      )
    )
  end

  defp stripped(row) do
    lanes =
      Map.new(row.standing["lanes"], fn {scope, lane} ->
        {scope, Map.delete(lane, "roomingFashion")}
      end)

    %{row | standing: Map.put(row.standing, "lanes", lanes), updated_at: nil}
  end
end
