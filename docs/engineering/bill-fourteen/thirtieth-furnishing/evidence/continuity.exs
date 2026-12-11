# Isolated synthetic ordinary Motor and native display inputs. No application start.
alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HeadTailRegistration,
  ResponsiveApproach,
  StandingLandinging,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

native = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^native = String.trim(head)

step = fn state, op, data ->
  {:ok, next} = CardMotor.command(state, :ft, op, Map.put(data, "holding", "synthetic"))
  next
end

prepared =
  CardMotor.initial()
  |> step.("ordinary_aboard", %{})
  |> step.("ordinary_text", %{"text" => "Different from the inherited specimen", "turn" => "0"})
  |> step.("ordinary_square", %{"index" => 3})

proposal = FurnishingSurface.ordinary_proposal(prepared)
road = FurnishingSurface.road_registration(proposal)
prospective = HeadTailRegistration.read(proposal, road, nil)
nil = TheatreStanding.current_turn(prepared)

token = FurnishingSurface.token(prepared, proposal)
acquired = step.(prepared, "surface_open", %{"token" => token})
%{"index" => 1, "reciprocalSuccession" => receipt} = TheatreStanding.current_turn(acquired)
prepared_revision = proposal["draftDigest"]

%{"revision" => ^prepared_revision, "headTail" => qualified, "ribbonSection" => identity} =
  receipt

%{"acquisition" => "qualified computational"} = qualified
true = prospective["head"] == qualified["head"] and prospective["tail"] == qualified["tail"]

approach = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
current = FurnishingSurface.ordinary_proposal(acquired)
a = StandingLandinging.read(acquired, approach, current, "A")
b = StandingLandinging.read(acquired, approach, current, "B")
^identity = a.ribbon_section["identity"]
^identity = b.ribbon_section["identity"]
true = a.cob_identity == b.cob_identity
true = a.ribbon_section["tail"] == b.ribbon_section["tail"]
true = a.ribbon_section["sourceSpecimen"] == b.ribbon_section["sourceSpecimen"]

comparison = fn point ->
  other = CardRelationings.point(point, "B")
  back = CardRelationings.native_point(other, "B")
  distance = norm(sub(point, back))
  true = distance < 1.0e-9
  %{a: point, b: other, returned: back, residual: distance}
end

[l1, l2] = native_toes = qualified["carrier"]["nativeToes"]
false = l1 == l2
toes = Enum.map(native_toes, comparison)
receiver = comparison.(road["receivingFrame"]["center"])

finite = fn address ->
  cell = CageCensus.resolve(address)
  selected = HeadTailRegistration.selected_cell(cell)
  %{"latticeToCarrier" => nil} = selected
  face = Enum.find(cell["faces"], & &1["neighbor"])
  neighbor = CageCensus.resolve(face["neighbor"])
  opposite = Enum.find(neighbor["faces"], &(&1["id"] == face["opposite"]))
  true = face["interface"] == opposite["interface"]
  true = Enum.sort(face["corners"]) == Enum.sort(opposite["corners"])
  %{"office" => nil, "seam" => nil, "stitch" => nil} = face

  %{
    address: address,
    face: face["id"],
    neighbor_face: opposite["id"],
    interface: face["interface"],
    returns: Enum.map(face["corners"], comparison),
    lattice_to_carrier: nil,
    refusal: selected["refusal"]
  }
end

{:error, _} =
  CardMotor.command(acquired, :ft, "surface_open", %{"token" => token, "holding" => "synthetic"})

nil = qualified["seam"]["commonPoint"]
nil = qualified["carrier"]["thickness"]

IO.puts(
  Jason.encode!(
    %{
      revision: native,
      computational_turn: 1,
      same_ribbon_binding: true,
      same_cob: true,
      same_retained_tail: true,
      predecessor_head_and_tail_exact: true,
      repeat_refused: true,
      binding: Map.delete(identity, "holding"),
      specimen: a.ribbon_section["sourceSpecimen"],
      authored_region: proposal["region"],
      authored_frame: proposal["authoringFrame"],
      directed_road:
        Map.take(
          road,
          ~w(registration bearing fromFrame receivingFrame receivingAddress developed)
        ),
      native_toe_return: toes,
      receiver_center_return: receiver,
      cells: Enum.map(["EIGHT/2/1/3", "EIGHT/7/7/7"], finite),
      withheld: %{common_seam: nil, carrier_thickness: nil, occupied_transport: "unqualified"}
    },
    pretty: true
  )
)
