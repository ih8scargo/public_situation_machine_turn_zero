# Reuse the sealed isolated two-owner fixture, with a previously prepared
# TURN ZERO actor. The self-contained writer exercise is deliberately skipped.
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"41d0ab63e94fcb0298da8241613aea6857cec0e9" = String.trim(revision)
source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr201/native.exs"
seal = "4525f38a967643a9ae6c8a3d365c78d8c96219d9"
{original, 0} = System.cmd("git", ["show", seal <> ":" <> source])
scratch = System.fetch_env!("GOBBS_CONJOINT_SCRATCH")
File.cp!(System.fetch_env!("EARLINE_PREPARED_ELECTOR_FILE"), Path.join(scratch, "election-fixture.json"))
original = String.replace(original, ~s|Code.require_file("test/browser/gobbs_cr173_pedal_fixture.exs")|, "")

extension = ~S'''
paired =
  for side <- ~w(a b), into: %{} do
    owner = login.(entering[side])
    counterpart = login.(entering[if(side == "a", do: "b", else: "a")])
    packet = %{"invitation" => openings[side].invitation}
    {:ok, %{receipt: receipt, outcome: "returned", hailingReceived: true}} = exchange.(owner, "metadata", packet)
    {:error, :unauthorized_pathway} = exchange.(counterpart, "metadata", packet)
    issuer = receipt.standing.furnished
    recipient = receipt.standing.readiness
    "Furnishing Traversaling" = issuer.office
    "Traversaling Furnishing" = recipient.office
    "held" = receipt.standing.acquisition.standing
    before_stage = Enum.map([owner, counterpart], row)

    stages = for chart <- ~w(A B), into: %{} do
      own = receipt.projected_hailing.charts[chart].own_two
      fields = Map.merge(packet, %{"chart" => chart, "registration" => receipt.registration, "center" => own})
      {:ok, %{stage: stage}} = exchange.(owner, "stage-center", fields)
      {:error, :unauthorized_pathway} = exchange.(counterpart, "stage-center", fields)
      true = stage.supplying_here.grounding != stage.receiving_here.grounding
      true = stage.center.point == own and stage.acquisition == nil
      {chart, %{center: stage.center, own_here: Map.take(stage.receiving_here, [:center, :corners]),
        peer_here: Map.take(stage.supplying_here, [:center, :corners]), turn: stage.turn,
        path: Map.take(stage.path, [:receipt, :road, :term]), six: stage.six, u13: Map.take(stage.u13, [:source, :workshop, :center_relation]),
        acquisition: nil, distinct_owner_frames: true}}
    end
    ^before_stage = Enum.map([owner, counterpart], row)
    true = norm(sub(stages["A"].center.point, CardRelationings.native_point(stages["B"].center.point, "B"))) < 1.0e-12
    true = stages["A"].path == stages["B"].path

    {side, %{directed_issuer: if(side == "a", do: "b", else: "a"), directed_recipient: side,
      incoming_returned: true, issuer: Map.take(issuer, [:office, :turn]), recipient: recipient,
      stages: stages, acquisition: receipt.standing.acquisition,
      exact_staging_rows: true, other_owner_auth_refused: true}}
  end
write.("head-a-directed.json", paired)
'''
marker = "elector_result ="
[before, after_marker] = String.split(original, marker)
Code.eval_string(before <> extension <> "\n" <> marker <> after_marker, [], file: source)
