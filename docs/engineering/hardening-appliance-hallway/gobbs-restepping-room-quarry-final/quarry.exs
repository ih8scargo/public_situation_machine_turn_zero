defmodule PublicSituationMachineTurnZero.Grounding.QuarryWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  setup do
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if database,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", database),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  test "one appointed Quarry standing and elected detail retain their independent witnesses" do
    assert String.ends_with?(Repo.config()[:database], "_test")
    origin = profile("quarry-origin")
    receiver = profile("quarry-receiver")
    unrelated = profile("quarry-unaddressed")
    save_source(origin.token, "Quarry. Regard the result at threshold six.")
    pin = prepare_four_a_operator(receiver.token)

    {token, first} = furnish(origin, receiver, 6)
    receiver_before = guard(receiver.token)
    assert {:ok, %{receipts: []}} = packet(receiver.token, "read", %{})
    {regard, regard_window} = observe(fn -> operate(receiver.token, "regard", token) end)
    assert {:ok, %{hailing: %{condition: condition}}} = regard
    assert condition == first.condition
    assert guard(receiver.token) == receiver_before

    {receipt_result, receipt_window} =
      observe(fn -> operate(receiver.token, "receive", token) end)

    assert {:ok, %{received: receipt}} = receipt_result
    occurrence = receipt["id"]
    assert receipt["condition"] == condition
    refute receipt["from"] == receipt["toward"]

    assert {:ok, %{four_a_controls: %{exercises: [%{id: ^occurrence}], results: []}}} =
             packet(receiver.token, "read", %{"four_a_controls" => true})

    {stale, _stale_plan} = furnish(origin, receiver, 6)
    save_source(origin.token, "Quarry forward correction. Regard the result at threshold seven.")
    assert {:error, :unauthorized_pathway} = operate(receiver.token, "receive", stale)
    {new_token, successor} = furnish(origin, receiver, 7)
    assert first.derivative["file"]["id"] == successor.derivative["file"]["id"]
    refute first.derivative["digest"] == successor.derivative["digest"]
    refute first.condition["revision"] == successor.condition["revision"]

    assert {:ok, %{received: corrected}} = operate(receiver.token, "receive", new_token)
    refute corrected["id"] == occurrence
    assert {:ok, %{receipts: receipts}} = packet(receiver.token, "read", %{})
    assert receipt in receipts and corrected in receipts

    election = %{"occurrence" => occurrence, "steps" => 4}

    {refusal, refusal_window} =
      observe(fn -> packet(unrelated.token, "four-a-elect", election) end)

    assert refusal == {:error, :unauthorized_pathway}

    {elected, election_window} =
      observe(fn -> packet(receiver.token, "four-a-elect", election) end)

    assert elected == {:ok, %{occurrence: occurrence}}
    assert {:ok, %{receipts: []}} = packet(origin.token, "read", %{})

    now = DateTime.utc_now()

    for step <- 1..4,
        do: assert(:ok = Grounding.run_due(DateTime.add(now, 4 + 2 * step, :second)))

    assert {:ok, %{"harbor" => harbor}} = Grounding.read(receiver.token)
    result = List.last(harbor)
    assert result["value"] == 9
    assert result["fourA"]["pinning"] == Map.take(pin, ~w(id revision pittoning))
    assert result["actualAcquisitionDelta"] == 0

    request = %{"pupil" => origin.name, "occurrence" => occurrence, "result" => result["id"]}
    {grant, grant_window} = observe(fn -> packet(receiver.token, "four-a-furnish", request) end)
    assert {:ok, %{result: result_id}} = grant

    assert {:error, :unauthorized_pathway} =
             packet(unrelated.token, "four-a-read", %{"id" => result_id})

    before_read = [guard(origin.token), guard(receiver.token)]

    {readback, read_window} =
      observe(fn -> packet(origin.token, "four-a-read", %{"id" => result_id}) end)

    assert {:ok, %{four_a: returned}} = readback
    assert returned["occurrence"] == occurrence
    assert returned["conditionRevision"] == condition["revision"]
    assert returned["result"]["value"] == 9
    assert before_read == [guard(origin.token), guard(receiver.token)]

    assert {:ok, _} =
             packet(receiver.token, "four-a-withdraw", %{
               "id" => result_id,
               "occurrence" => occurrence,
               "pupil" => origin.name
             })

    assert {:error, :unauthorized_pathway} =
             packet(origin.token, "four-a-read", %{"id" => result_id})

    if path = System.get_env("PSM_QUARRY_EVIDENCE") do
      # Publish only synthetic labels and selected native fields. Entrances and owner IDs stay local.
      standing_square = %{
        appointment: "Regard the appointed Quarry TURN and elected evidence",
        scope: "personal",
        materialTurn: 0,
        origin: "Quarry A",
        receiver: "Quarry B",
        predecessor: revision(receipt),
        successor: revision(corrected),
        predecessorReceiptRetained: true,
        authorizedReturnLaterWithdrawn: true
      }

      detail_square = %{
        observationClock: "Fixture wall-clock brackets around native calls, UTC",
        regard: regard_window,
        acceptedReceipt: receipt_window,
        refusedElection: refusal_window,
        electedComputation: election_window,
        directedFurnishing: grant_window,
        authorizedReadback: read_window,
        returned: Map.take(returned["result"], ~w(value unit turn)),
        publicationTime: nil,
        humanClick: nil,
        hostedToolExecutionTime: nil,
        materialAcquisitionDelta: result["actualAcquisitionDelta"]
      }

      File.write!(
        path,
        Jason.encode!(%{standing: standing_square, electedDetail: detail_square}, pretty: true) <>
          "\n"
      )
    end
  end

  defp revision(receipt) do
    %{
      file: receipt["file"]["id"],
      fileRevision: receipt["file"]["revision"],
      term: receipt["digest"],
      conditionRevision: receipt["condition"]["revision"]
    }
  end

  defp furnish(origin, receiver, threshold) do
    request = %{
      "pupil" => receiver.name,
      "purpose" => "situation-pathway",
      "condition" => %{"resource" => "garden-meter", "threshold" => threshold}
    }

    assert {:ok, %{prepared: prepared}} = packet(origin.token, "preview", request)

    assert {:ok, %{invitation: token}} =
             packet(origin.token, "offer", Map.put(request, "prepared", prepared))

    {token, prepared}
  end

  defp observe(operation) do
    started = DateTime.utc_now()
    result = operation.()

    {result,
     %{
       callFrom: DateTime.to_iso8601(started),
       responseBy: DateTime.to_iso8601(DateTime.utc_now())
     }}
  end

  defp prepare_four_a_operator(token) do
    command(token, "ground", %{"scope" => "personal"})
    command(token, "navigate", %{"folder" => "garden"})

    pit =
      command(token, "appoint_pittoning", %{
        "file" => "garden-notes",
        "bearing" => "XT TOWARD YT"
      })["pittoning"]

    pin =
      command(token, "appoint_reference", %{
        "pittoning" => pit["id"],
        "u" => "0.18",
        "v" => "-0.10",
        "operativeFoot" => "right",
        "lanterning" => "Little ROUNDING Footing /24"
      })["particularReference"]

    command(token, "navigate", %{"folder" => "plans"})

    command(token, "appoint_fountain", %{
      "resource" => "garden-meter",
      "bearing" => "XT TOWARD YT"
    })

    command(token, "outgoing", %{"open" => true})
    command(token, "navigate", %{"folder" => "garden"})
    command(token, "navigate", %{"folder" => "personal"})

    pin
  end

  defp packet(token, action, fields),
    do: Grounding.situation_pathway(token, "personal", guard(token), action, fields)

  defp command(token, action, fields) do
    assert {:ok, before} = Grounding.read(token)

    assert {:ok, after_command} =
             Grounding.command(
               token,
               :ft,
               Map.merge(fields, %{"expected" => before["revision"], "action" => action})
             )

    after_command
  end

  defp profile(role) do
    owner = Ecto.UUID.generate()
    name = role <> "-" <> String.slice(owner, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    assert {:ok, prospect} =
             InauguralComingAboard.prospect(
               door,
               pocket["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    assert {:ok, _} = card_event(owner, "inaugural_seat", %{})
    assert {:ok, _} = card_event(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = card_event(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = card_event(owner, "inaugural_confirm", %{"lock" => prospect})

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    %{name: name, token: token, owner: owner}
  end

  defp save_source(token, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             card_event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    for locality <- ["one", "two"] do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               Grounding.rooming_operation(token, :ft, "personal", nil, %{
                 "action" => "save",
                 "frame" => current["frame"]["identity"],
                 "expected" => current["revision"],
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  defp operate(token, action, invitation),
    do:
      Grounding.situation_pathway(token, "personal", guard(token), action, %{
        "invitation" => invitation
      })

  defp card_event(token, action, data),
    do: Grounding.card_event(token, :ft, action, data, CardMotor.initial())
end
