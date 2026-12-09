# Inspectioning only. Pure synthetic reducer state, without Phoenix or Repo startup.
alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardMotor,
  FurnishingSurface,
  HeadTailRegistration,
  ResponsiveApproach,
  StandingLandinging,
  TheatreStanding
}

revision = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^revision = String.trim(head)

command = fn state, event, params ->
  {:ok, result} = CardMotor.command(state, :ft, event, Map.put(params, "holding", "synthetic"))
  result
end

prepared =
  CardMotor.initial()
  |> command.("ordinary_aboard", %{})
  |> command.("ordinary_text", %{"text" => "G", "turn" => "0"})
  |> command.("ordinary_square", %{"index" => 3})

proposal = FurnishingSurface.ordinary_proposal(prepared)
road = FurnishingSurface.road_registration(proposal)
prospective = HeadTailRegistration.read(proposal, road, nil)
nil = TheatreStanding.current_turn(prepared)
nil = prospective["seam"]["commonPoint"]
token = FurnishingSurface.token(prepared, proposal)
acquired = command.(prepared, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
1 = turn["index"]
receipt = turn["reciprocalSuccession"]
registered = receipt["headTail"]
"qualified computational" = registered["acquisition"]
true = prospective["head"] == registered["head"]
true = prospective["tail"] == registered["tail"]

{:error, _} =
  CardMotor.command(acquired, :ft, "surface_open", %{"token" => token, "holding" => "synthetic"})

approach = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
acquired_proposal = FurnishingSurface.ordinary_proposal(acquired)
a = StandingLandinging.read(acquired, approach, acquired_proposal, "A")
b = StandingLandinging.read(acquired, approach, acquired_proposal, "B")
same_section = a.ribbon_section["identity"] == b.ribbon_section["identity"]
same_cob = a.cob_identity == b.cob_identity
true = same_section and same_cob
true = a.ribbon_section["identity"] == receipt["ribbonSection"]

sample_cell = HeadTailRegistration.selected_cell(CageCensus.resolve([7, 7, 7]))
nil = sample_cell["latticeToCarrier"]

IO.puts(
  Jason.encode!(
    %{
      baseline: revision,
      scope:
        "In-memory prepared String and guarded computational TURN, followed through native A/B component inputs",
      prepared: %{
        material_turn: nil,
        draft_revision: proposal["draftDigest"],
        rooming: proposal["workingTable"]["door"],
        pocketing: proposal["pocket"],
        road_id: road["identity"],
        road_registration: road["registration"]
      },
      acquired: %{
        turn: turn["index"],
        same_head_and_tail_as_prepared: true,
        repeat_election_refused: true,
        a_and_b_same_ribbon_binding: same_section,
        a_and_b_same_cob_identity: same_cob,
        source_specimen: a.ribbon_section["sourceSpecimen"],
        binding: Map.drop(a.ribbon_section["identity"], ["holding"])
      },
      withheld: %{
        seam_common_point: prospective["seam"]["commonPoint"],
        carrier_thickness: prospective["carrier"]["thickness"],
        inspected_lattice_cell: sample_cell["address"],
        lattice_to_carrier: sample_cell["latticeToCarrier"]
      },
      limits:
        "Ordinary approach, browser picking, actual Groundward filing, mounted transport and Human acceptance were not exercised."
    },
    pretty: true
  )
)
