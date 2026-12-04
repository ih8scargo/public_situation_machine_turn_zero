defmodule PublicSituationMachineTurnZero.ThirteenthGroundingTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.TenthMaterial
  alias PublicSituationMachineTurnZero.Grounding.Resources

  @app :public_situation_machine_turn_zero
  @fixture_env "PSM_COMPOSITION_FIXTURE_DB"

  setup do
    owner = Sandbox.start_owner!(Repo)
    previous_env = System.get_env(@fixture_env)
    previous_routes = Application.fetch_env(@app, :dev_routes)
    System.put_env(@fixture_env, Repo.config()[:database])
    Application.put_env(@app, :dev_routes, true)

    on_exit(fn ->
      Sandbox.stop_owner(owner)

      if previous_env,
        do: System.put_env(@fixture_env, previous_env),
        else: System.delete_env(@fixture_env)

      case previous_routes do
        {:ok, value} -> Application.put_env(@app, :dev_routes, value)
        :error -> Application.delete_env(@app, :dev_routes)
      end
    end)

    %{session: Ecto.UUID.generate()}
  end

  test "opens and closes differentiated LOCKINGS for exact local text without Upstaging", %{
    session: session
  } do
    assert {:ok, original} = TenthMaterial.read(session)
    root = route(session, "personal", ["garden"])
    assert root["folder"]["id"] == "garden"
    assert change(session, "poof")["poofed"]
    assert {:ok, ^original} = TenthMaterial.read(session)
    assert {:error, :fountain} = attempt(session, "receive")

    selected = appoint(session, "garden-notes")
    source = selected["fountain"]["resource"]
    bytes = File.read!(source["source"])

    assert source["revision"] ==
             "sha256:" <> Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)

    assert {:error, :incoming_closed} = attempt(session, "receive")

    change(session, "incoming", %{"open" => "true"})
    assert {:error, :opposite_open} = attempt(session, "outgoing", %{"open" => "true"})
    mixed = change(session, "receive")["lockings"]["mixing"]
    assert mixed["output"] == bytes
    assert mixed["resource"] == source
    assert {:error, :mixing_full} = attempt(session, "receive")
    change(session, "incoming", %{"open" => "false"})
    assert {:error, :outgoing_closed} = attempt(session, "furnish")
    assert read(session)["lockings"]["mixing"] == mixed

    change(session, "outgoing", %{"open" => "true"})
    assert {:error, :opposite_open} = attempt(session, "incoming", %{"open" => "true"})

    assert %{"lockings" => %{"incoming" => false, "mixing" => nil}, "harbor" => [receipt]} =
             change(session, "furnish")

    assert receipt["id"] == mixed["id"]
    assert receipt["upstaged"] == false
    assert receipt["actualAcquisitionDelta"] == 0

    assert {:error, :gauge} =
             attempt(session, "gauge", %{"receipt" => receipt["id"], "reference" => 4})

    assert read(session)["alongside"] == nil
    assert change(session, "regard_harbor", %{"receipt" => receipt["id"]})["alongside"] == receipt
    assert {:ok, ^original} = TenthMaterial.read(session)
  end

  test "keeps two actual Folder authorities apart and refuses foreign paths, stale writes and printer operation",
       %{session: session} do
    route(session, "personal", ["garden", "plans"])
    assert {:error, :folder} = attempt(session, "navigate", %{"folder" => "records"})

    assert {:error, :resource} =
             attempt(session, "appoint_fountain", %{"resource" => "../../etc/passwd"})

    assert {:error, :resource} =
             attempt(session, "appoint_fountain", %{"resource" => "work-check"})

    personal = appoint(session, "garden-bed-a")
    assert personal["fountain"]["resource"]["scope"] == "personal"

    assert {:error, :unauthorized} =
             Grounding.command(session, :tf, %{
               "action" => "receive",
               "expected" => personal["revision"]
             })

    assert {:error, :stale} =
             Grounding.command(session, :ft, %{
               "action" => "poof",
               "expected" => personal["revision"] - 1
             })

    work = route(session, "work", ["accounting", "records"])
    assert work["fountain"] == nil
    refute Enum.any?(work["folder"]["children"], &String.starts_with?(&1["id"], "garden"))
    refute Map.has_key?(work, "lanes")

    assert {:error, :resource} =
             attempt(session, "appoint_fountain", %{"resource" => "garden-bed-a"})

    assert {:error, :receipt} =
             attempt(session, "regard_harbor", %{"receipt" => "personal/read/1"})

    capability = appoint(session, "hall-a-printer")["fountain"]["resource"]
    assert capability["label"] == "Printer in Hall A"
    change(session, "incoming", %{"open" => true})
    assert {:error, :held_capability} = attempt(session, "receive")

    assert appoint(session, "hall-c-printer")["fountain"]["resource"]["label"] ==
             "Printer in Hall C"

    assert change(session, "ground", %{"scope" => "personal"})["fountain"] == personal["fountain"]
    assert read(Ecto.UUID.generate())["scope"] == nil
  end

  test "executes deterministic appointed turns without subscribers and compares successive Harbor receipts",
       %{session: session} do
    route(session, "personal", ["garden", "plans"])
    selected = appoint(session, "garden-meter")["fountain"]["resource"]
    assert {:error, :source} = Resources.read(%{selected | "revision" => "counterfeit"}, 1)
    assert {:error, :turn} = Resources.read(selected, 7)
    change(session, "outgoing", %{"open" => true})
    assert {:error, :condition} = attempt(session, "hold", %{"steps" => 7, "threshold" => 6})

    assert change(session, "hold", %{"steps" => 4, "threshold" => 6})["holding"]["status"] ==
             "running"

    assert {:error, :holding_active} = attempt(session, "hold", %{"steps" => 3, "threshold" => 5})

    route(session, "work", ["accounting"])
    advance_without_browser(4)
    work = read(session)
    assert work["scope"] == "work" and work["harbor"] == [] and work["holding"] == nil
    exact = change(session, "ground", %{"scope" => "personal"})
    assert exact["holding"]["status"] == "completed"
    assert exact["holding"]["remaining"] == 0
    events = exact["holding"]["trace"]

    assert Enum.map(events, & &1["decision"]) ==
             ~w(condition-withheld condition-withheld furnished furnished)

    assert Enum.map(events, & &1["receipt"]["output"]["value"]) == [3, 5, 7, 9]
    assert Enum.map(events, & &1["receipt"]["input"]["turn"]) == [1, 2, 3, 4]
    assert Enum.all?(events, &(&1["receipt"]["resource"] == selected))
    assert Enum.map(exact["harbor"], & &1["value"]) == [7, 9]
    assert exact["gauge"] == nil and exact["alongside"] == nil
    latest = List.last(exact["harbor"])

    assert change(session, "gauge", %{"receipt" => latest["id"], "reference" => 8})["gauge"] == %{
             "receipt" => latest["id"],
             "value" => 9,
             "previous" => 7,
             "successiveDelta" => 2,
             "reference" => 8,
             "delta" => 1,
             "reading" => "above",
             "referenceArc" => "Reliable Reference Arc · explicitly appointed"
           }

    advance_without_browser(2)
    assert read(session)["harbor"] == exact["harbor"]
  end

  test "withholds during a closed passage and rejects an altered Holding source", %{
    session: session
  } do
    route(session, "personal", ["garden", "plans"])
    appoint(session, "garden-meter")
    change(session, "hold", %{"steps" => 2, "threshold" => 1})
    advance_without_browser(1)
    first = read(session)["holding"]["trace"]
    assert [%{"decision" => "outgoing-closed", "receipt" => %{"value" => 3}}] = first

    appoint(session, "garden-bed-a")
    change(session, "outgoing", %{"open" => true})
    advance_without_browser(2)
    assert List.last(read(session)["holding"]["trace"])["decision"] == "source-reappointed"
    assert read(session)["harbor"] == []

    appoint(session, "garden-meter")
    change(session, "incoming", %{"open" => true})
    change(session, "hold", %{"steps" => 1, "threshold" => 1})
    advance_without_browser(2)

    assert [%{"decision" => "outgoing-closed", "receipt" => %{"value" => 3}}] =
             read(session)["holding"]["trace"]

    assert read(session)["harbor"] == []
  end

  test "an appointed Folder furnishes its fixed ordered members and their exact source revisions",
       %{session: session} do
    route(session, "personal", ["garden"])
    own_folder = appoint(session, "garden")["fountain"]["resource"]
    assert own_folder["kind"] == "folder"
    refute own_folder["revision"] == appoint(session, "plans")["fountain"]["resource"]["revision"]
    assert {:error, :resource} = attempt(session, "appoint_fountain", %{"resource" => "records"})

    change(session, "incoming", %{"open" => true})
    entries = change(session, "receive")["lockings"]["mixing"]["output"]["children"]
    assert Enum.map(entries, & &1["id"]) == ~w(garden-log garden-bed-a garden-bed-b garden-meter)

    assert Enum.all?(
             entries,
             &(&1["scope"] == "personal" and String.starts_with?(&1["revision"], "sha256:"))
           )

    assert Enum.find(entries, &(&1["id"] == "garden-meter"))["source"] =~ "program.ex"
  end

  test "independent Holdings advance alongside each other and retain earlier plans", %{
    session: session
  } do
    route(session, "personal", ["garden", "plans"])
    appoint(session, "garden-meter")
    change(session, "outgoing", %{"open" => true})
    change(session, "hold", %{"steps" => 2, "threshold" => 3})

    route(session, "work", ["accounting", "records"])
    appoint(session, "work-check")
    change(session, "outgoing", %{"open" => true})
    change(session, "hold", %{"steps" => 2, "threshold" => 4})
    advance_without_browser(2)

    work = read(session)
    assert Enum.map(work["harbor"], & &1["value"]) == [4, 7]
    assert Enum.all?(work["harbor"], &(&1["resource"]["scope"] == "work"))
    assert work["holding"]["status"] == "completed"

    personal = change(session, "ground", %{"scope" => "personal"})
    assert Enum.map(personal["harbor"], & &1["value"]) == [3, 5]
    assert Enum.all?(personal["harbor"], &(&1["resource"]["scope"] == "personal"))
    assert personal["holding"]["status"] == "completed"

    renewed = change(session, "hold", %{"steps" => 1, "threshold" => 10})
    assert renewed["earlierHoldings"] == [personal["holding"]]
    assert renewed["harbor"] == personal["harbor"]
    assert change(session, "cancel_holding")["holding"]["status"] == "withdrawn"
    advance_without_browser(2)
    assert read(session)["harbor"] == personal["harbor"]
  end

  defp route(session, scope, path) do
    initial = change(session, "ground", %{"scope" => scope})

    Enum.reduce(path, initial, fn folder, _ ->
      change(session, "navigate", %{"folder" => folder})
    end)
  end

  defp appoint(session, id), do: change(session, "appoint_fountain", %{"resource" => id})

  defp attempt(session, action, fields \\ %{}) do
    Grounding.command(
      session,
      :ft,
      Map.merge(fields, %{"action" => action, "expected" => read(session)["revision"]})
    )
  end

  defp change(session, action, fields \\ %{}) do
    assert {:ok, next} = attempt(session, action, fields)
    next
  end

  defp read(session) do
    assert {:ok, state} = Grounding.read(session)
    state
  end

  defp advance_without_browser(turns) do
    now = DateTime.utc_now()

    Enum.each(1..turns, fn turn ->
      assert :ok = Grounding.run_due(DateTime.add(now, 4 + turn * 2, :second))
    end)
  end
end
