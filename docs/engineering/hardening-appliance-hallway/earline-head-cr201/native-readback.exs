# Extend the sealed witness on the same independent synthetic owners and invitations.
source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr200/native.exs"
seal = "63c361f090cc58fc7f9c5f462c83080088b0cdef"
expected = "bed480440067100e75a2c88f15a7bc3b2b7acc23"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^expected = String.trim(revision)
{original, 0} = System.cmd("git", ["show", seal <> ":" <> source])

extension = ~S'''
closure =
  for side <- ~w(a b), into: %{} do
    owner = login.(entering[side])
    other = login.(entering[if(side == "a", do: "b", else: "a")])
    foreign = login.(foreign.name)
    %{invitation: invitation} = openings[side]
    packet = %{"invitation" => invitation}
    {:ok, %{receipt: receipt, hailingReceived: true}} = exchange.(owner, "metadata", packet)
    {:error, :unauthorized_pathway} = exchange.(foreign, "metadata", packet)

    rows = Enum.map([owner, other, foreign], row)
    stages = for chart <- ~w(A B), into: %{} do
      own_two = receipt.projected_hailing.charts[chart].own_two
      fields = Map.merge(packet, %{"chart" => chart, "registration" => receipt.registration, "center" => own_two})
      {:error, :unauthorized_pathway} = exchange.(foreign, "stage-center", fields)
      {:error, :unauthorized_pathway} = exchange.(other, "stage-center", fields)
      {:error, :unauthorized_pathway} = exchange.(owner, "stage-center", %{fields | "center" => [0, 0, 0]})
      {:error, :unauthorized_pathway} = exchange.(owner, "stage-center", %{fields | "chart" => "C"})
      case exchange.(owner, "stage-center", fields) do
        {:ok, %{stage: stage}} ->
          true = stage.center.point == own_two and stage.bar.toward == own_two
          true = stage.turn == 1 and is_nil(stage.acquisition)
          true = stage.supplying_here.grounding != stage.receiving_here.grounding
          {:ok, %{stage: ^stage}} = exchange.(owner, "stage-center", fields)
          {chart, %{center: stage.center, chart: chart, turn: stage.turn, acquisition: nil,
            six: stage.six, u13: stage.u13, same_receipt_replay: true,
            source: Map.take(stage.path, [:receipt, :road, :term]), owner_separation: true}}
        {:error, :unauthorized_pathway} ->
          {chart, %{refusal: "The authorized Hailing is readable, but this source cannot furnish the retained CENTER pathway."}}
      end
    end

    ^rows = Enum.map([owner, other, foreign], row)
    material_before = Enum.map([owner, other, foreign], cards)
    {:ok, %{guard: current_guard, receipt: ^receipt}} = exchange.(owner, "metadata", packet)
    {:ok, %{response: "returned"}} =
      exchange.(owner, "respond", Map.merge(packet, %{"answer" => "returned", "guard" => current_guard}))
    {:ok, %{outcome: "returned", hailingReceived: true}} = exchange.(other, "outcome", packet)
    {:ok, %{receipt: returned}} = exchange.(owner, "metadata", packet)
    true = returned.registration == receipt.registration

    ^material_before = Enum.map([owner, other, foreign], cards)
    returned_rows = Enum.map([owner, other, foreign], row)
    current = cards.(owner)
    corner = AtRestCornering.read(current, nil, "A", "forward", 1)
    study = AtRestEmbodiedCob.read(sources, AtRestRestep.read(current, holding, nil), contact_params)
    %{radius: nil} = study.sleeve
    %{sleeve_clearance: nil} = study.wrist
    %{receiving: %{modality: :visual_regarding}} = study
    nil = AtRestEmbodiedCob.read(sources, AtRestRestep.read(current, holding, nil), %{contact_params | "target" => "hailing"})

    {side, %{stage: stages, hailing_readable: true, returned_to_issuer: true, staging_rows_exact: true, post_return_material_cards_exact: true, answer_updates_harbor_row: returned_rows != rows,
      distinct_owner_and_missing_grant_refused: true, sleeve: study.sleeve,
      wrist: study.wrist, local_body: Map.take(study.body, [:groundward, :zero, :seat, :sacral, :hips, :eye]), visual: study.receiving, receipt_bound_visual: nil,
      station_and_bar: Map.take(corner, [:stationing, :station_join, :u13, :motors, :seventh]),
      station_keys: Map.keys(corner), matched_second_pin: nil}}
  end

write.("head-a-closure.json", closure)
'''

if fixture = System.get_env("EARLINE_PREPARED_ELECTOR_FILE") do
  File.cp!(fixture, Path.join(System.fetch_env!("GOBBS_EMBODIED_SCRATCH"), "election-fixture.json"))
end

original =
  if System.get_env("EARLINE_PREPARED_ELECTOR_FILE") do
    String.replace(original, ~s|Code.require_file("test/browser/gobbs_cr173_pedal_fixture.exs")|, "")
  else
    original
  end

marker = "elector_result ="
[before, after_marker] = String.split(original, marker)
Code.eval_string(before <> extension <> "\n" <> marker <> after_marker, [], file: source)
