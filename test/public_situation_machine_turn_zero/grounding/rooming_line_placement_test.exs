Code.require_file("../../browser/appliance_observationing_harbor_fixture.exs", __DIR__)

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

  test "authored grocery elections retain exact ranges and owner-local provision supersession" do
    a = CR058HarborFixture.profile()
    b = CR058HarborFixture.profile()

    recipe_a =
      "notes 🌱\r\none tomatoes 300 g\r\none spinach 100 g\r\ntwo tomatoes 200 g\r\ntwo spinach 150 g"

    recipe_b = "one tomatoes 300 g"
    file_a = open(a.token, "garden-log", recipe_a)
    file_b = open(b.token, "garden-log", recipe_b)
    before_a = Repo.get!(Standing, a.owner)
    before_b = Repo.get!(Standing, b.owner)

    assert {:ok, initial_a} = run(a.token, "A", "grocery-own-read")
    assert {:ok, initial_b} = run(b.token, "B", "grocery-own-read")
    assert initial_a.demand == :none and initial_a.rows == []
    assert initial_a.authored.file_revision == file_a["revision"]
    refute initial_a.authored.reference == initial_b.authored.reference

    assert {:ok, one} = grocery(a.token, "A", initial_a, "grocery-prepare", %{"recipe" => "one"})

    assert {:ok, replay} =
             grocery(a.token, "B", initial_a, "grocery-prepare", %{"recipe" => "one"})

    assert replay.replayed and replay.election_receipt == one.election_receipt
    assert {:ok, two} = grocery(a.token, "B", one, "grocery-prepare", %{"recipe" => "two"})
    assert row_for(two, "tomatoes").status == :unresolved

    for row <- two.rows, input <- row.preparations do
      [first, last] = input.source.extent
      authored = String.slice(recipe_a, first - 1, last - first + 1)

      assert authored in [
               "one #{row.ingredient} #{input.amount} #{input.unit}",
               "two #{row.ingredient} #{input.amount} #{input.unit}"
             ]

      assert input.source.revision == file_a["revision"]
    end

    [one_preparation, second_preparation] = row_for(two, "tomatoes").preparations
    refute one_preparation.intent == second_preparation.intent

    a200 = observe(a.token, "B", two, "tomatoes", 200)
    a50 = observe(a.token, "A", a200, "spinach", 50)
    assert row_for(a50, "tomatoes").unmet == 300_000
    assert row_for(a50, "spinach").unmet == 200_000

    draft = provision("tomatoes", 350)
    a_before_preview = Repo.get!(Standing, a.owner)
    assert {:ok, preview} = grocery(a.token, "B", a50, "grocery-preview", draft)
    assert preview.preview.prior["amount"] == 200
    assert preview.preview.proposed["amount"] == 350
    assert [%{unmet: 150_000}] = preview.preview.rows
    refute preview.preview.operation_performed
    assert row_for(preview, "tomatoes").unmet == 300_000
    assert Repo.get!(Standing, a.owner) == a_before_preview

    assert {:error, :grocery_preview_held} =
             grocery(a.token, "A", a50, "grocery-preview", %{draft | "unit" => "litre"})

    assert {:error, :line_source_held} =
             grocery(
               b.token,
               "B",
               a50,
               "grocery-elect",
               Map.put(draft, "preview", preview.preview.reference)
             )

    assert {:error, :line_source_held} =
             run(a.token, "A", "grocery-own-read", %{"visibility" => "public"})

    assert {:ok, still} = run(a.token, "A", "grocery-own-read")
    assert still == Map.delete(preview, :preview)
    assert Repo.get!(Standing, b.owner) == before_b

    election = Map.put(draft, "preview", preview.preview.reference)
    assert {:ok, changed} = grocery(a.token, "A", a50, "grocery-elect", election)
    assert changed.history |> List.last() |> get_in(["needle", "returned"])
    assert row_for(changed, "tomatoes").unmet == 150_000
    assert row_for(changed, "spinach").unmet == 200_000
    assert [current_provision] = row_for(changed, "tomatoes").provisions
    assert current_provision.supersedes == preview.preview.prior["id"]
    assert {:ok, again} = grocery(a.token, "B", a50, "grocery-elect", election)
    assert again.replayed and again.election_receipt == changed.election_receipt

    assert {:error, :line_revision_held} =
             grocery(a.token, "A", a50, "grocery-elect", %{election | "amount" => 349})

    assert {:ok, renewed_a} =
             CoStewardingProfile.authenticate(a.name, @password, preserve_standing: true)

    assert {:ok, returned} = run(renewed_a, "B", "grocery-own-read")
    assert returned.rows == changed.rows and returned.history == changed.history
    assert stripped(Repo.get!(Standing, a.owner)) == stripped(before_a)

    assert {:ok, b1} = grocery(b.token, "B", initial_b, "grocery-prepare", %{"recipe" => "one"})
    b400 = observe(b.token, "A", b1, "tomatoes", 400)
    assert row_for(b400, "tomatoes").unmet == 0
    assert {:ok, b_two} = grocery(b.token, "B", b400, "grocery-prepare", %{"recipe" => "one"})
    assert row_for(b_two, "tomatoes").unmet == 200_000

    # Use a separate File selection occurrence for B's single-preparation 125 g course.
    open(b.token, "garden-notes", recipe_b)
    assert {:ok, b_new} = run(b.token, "B", "grocery-own-read")
    assert b_new.demand == :none
    assert {:ok, b_single} = grocery(b.token, "B", b_new, "grocery-prepare", %{"recipe" => "one"})
    b_again = observe(b.token, "A", b_single, "tomatoes", 400)
    b125 = observe(b.token, "B", b_again, "tomatoes", 125)
    assert row_for(b125, "tomatoes").unmet == 175_000
    assert {:ok, ^returned} = run(renewed_a, "A", "grocery-own-read")

    assert {:ok, _, ^file_b} =
             Grounding.ordinary_resources(
               b.token,
               "personal",
               ["garden", "plans"],
               "garden-log",
               0
             )

    open(b.token, "garden-log", recipe_b)
    assert {:ok, b_same_text} = run(b.token, "A", "grocery-own-read")
    assert b_same_text.demand == :none
    refute b_same_text.authored.reference == initial_b.authored.reference
  end

  test "manual geography retains independent own and regard elections with no person discovery" do
    a = CR058HarborFixture.profile()
    b = CR058HarborFixture.profile()
    open(a.token, "garden-log")
    open(b.token, "garden-log")
    assert {:ok, initial} = run(a.token, "A", "geo-read")
    assert initial.revision == 0 and is_nil(initial.result)

    assert initial.permissions == %{
             own_material: nil,
             regard: nil,
             availability: :held,
             furnishing: :held
           }

    visit = %{"purpose" => "visit-public-garden", "destination" => "synthetic-public-garden"}
    assert {:ok, unknown} = geo(a, initial, "geo-regard", visit)
    assert unknown.result.relation == :unknown
    assert unknown.permissions.own_material == nil

    assert {:ok, coastal} = geo(a, unknown, "geo-region", %{"region" => "synthetic-coast"})
    assert coastal.result.relation == :same_region
    assert coastal.result.effect == :regard_only
    assert coastal.result.destination == unknown.result.destination
    assert {:ok, ^coastal} = run(a.token, "B", "geo-read")

    assert {:ok, other} = run(b.token, "B", "geo-read")
    assert other.binding != coastal.binding
    assert {:ok, inland} = geo(b, other, "geo-region", %{"region" => "synthetic-inland"})
    assert is_nil(inland.result)
    assert {:ok, different} = geo(b, inland, "geo-regard", visit)
    assert different.result.relation == :different_region
    assert different.result.destination == coastal.result.destination
    assert {:error, :geographical_scope_held} = geo(b, coastal, "geo-regard", visit)
    assert {:error, :geographical_revision_held} = geo(a, unknown, "geo-withdraw-region", %{})

    originals = Enum.map([a, b], &Repo.get!(Standing, &1.owner))

    for {office, request} <- [
          {"geo-regard", Map.put(visit, "radius", 5)},
          {"geo-regard", Map.put(visit, "radius", 50)},
          {"geo-regard", Map.put(visit, "purpose", "find-people")},
          {"geo-regard", Map.put(visit, "destination", b.name)},
          {"geo-regard", Map.merge(visit, %{"age" => 12, "audience" => b.name})},
          {"geo-availability", %{"audience" => b.name, "expires_at" => "2027-01-01"}},
          {"geo-furnish", %{"recipient" => b.name}},
          {"geo-region", %{"region" => "synthetic-coast", "latitude" => 0}},
          {"geo-region", %{"region" => "current-device"}}
        ] do
      assert {:error, :geographical_scope_held} = geo(a, coastal, office, request)
    end

    assert {:error, :line_source_held} =
             run(a.token, "A", "geo-read", %{"visibility" => "public"})

    assert Enum.map([a, b], &Repo.get!(Standing, &1.owner)) == originals
    assert {:ok, withdrawn} = geo(a, coastal, "geo-withdraw-region", %{})
    assert withdrawn.result.relation == :unknown
    assert {:ok, quiet} = geo(a, withdrawn, "geo-withdraw-regard", %{})
    assert quiet.permissions == initial.permissions and is_nil(quiet.result)
    assert {:ok, ^quiet} = run(a.token, "B", "geo-read")
    assert {:ok, ^different} = run(b.token, "A", "geo-read")

    open(a.token, "garden-notes")
    assert {:error, :geographical_scope_held} = geo(a, quiet, "geo-regard", visit)
    assert {:ok, new_source} = run(a.token, "B", "geo-read")
    assert new_source.binding != quiet.binding and is_nil(new_source.result)
  end

  defp geo(actor, read, election, fields) do
    run(
      actor.token,
      "A",
      election,
      Map.merge(fields, %{
        "binding" => read.binding,
        "expected" => read.revision
      })
    )
  end

  defp row_for(read, ingredient), do: Enum.find(read.rows, &(&1.ingredient == ingredient))

  defp provision(ingredient, amount),
    do: %{"ingredient" => ingredient, "amount" => amount, "unit" => "g"}

  defp grocery(token, chart, read, election, fields) do
    run(
      token,
      chart,
      election,
      Map.merge(fields, %{"binding" => read.binding, "expected" => read.revision})
    )
  end

  defp observe(token, chart, read, ingredient, amount) do
    details = provision(ingredient, amount)
    assert {:ok, preview} = grocery(token, chart, read, "grocery-preview", details)

    assert {:ok, elected} =
             grocery(
               token,
               chart,
               read,
               "grocery-elect",
               Map.put(details, "preview", preview.preview.reference)
             )

    elected
  end

  defp open(token, file, text \\ "Same synthetic preparation") do
    path = if file == "garden-notes", do: ["garden"], else: ["garden", "plans"]
    assert {:ok, _, descriptor} = Grounding.ordinary_resources(token, "personal", path, file, 0)

    assert {:ok, _} =
             CR058HarborFixture.event(token, "ordinary_text", %{
               "text" => text,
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
