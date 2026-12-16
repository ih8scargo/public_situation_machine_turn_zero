# Isolated deterministic readback of the existing synthetic CR-092 test only.
alias PublicSituationMachineTurnZero.Architecture.{
  SameMaterialSource,
  SameMaterialCourse,
  AtRestStorybooking,
  AnchoredProjectioning,
  HeadTailRegistration,
  RibbonSection,
  TwoArrows,
  CardRelationings,
  AtRestFitment
}

{fixture, 0} =
  System.cmd("git", [
    "show",
    "bb85f4b1b014d3bde7e9f154e06908aa479ba677:docs/engineering/hardening-appliance-hallway/bill-cr092/storybooking-witness.exs"
  ])

{_, vars} = Code.eval_string(fixture)
get = &Keyword.fetch!(vars, &1)
[first, second] = states = Enum.map([:first, :cards], get)
%{binding: old} = SameMaterialSource.read(first)
%{binding: new} = SameMaterialSource.read(second)
nil = SameMaterialCourse.read(second, "A", old.token, 1)
nil = SameMaterialCourse.selected_faces(second, get.(:current), old.term, 1, 1)

nil =
  SameMaterialCourse.selected_faces(
    second,
    get.(:current),
    new.term,
    new.reservation.extent + 1,
    1
  )

%{"origin" => nil, "direction" => nil} = zero = TwoArrows.held(nil)

rows =
  for state <- states do
    %{binding: b, turn: t, marks: marks} = SameMaterialSource.read(state)
    r = t["reciprocalSuccession"]
    c = r["stringingCustody"]
    true = c["term"] == b.term and r["revision"] == b.term
    true = length(marks) == b.reservation.extent
    true = Enum.map(marks, & &1["address"]) == Enum.to_list(1..length(marks))
    false = t["consequential"]
    {:ok, seven} = AtRestStorybooking.replay(t)

    %{inverse_error: err, faces_and_toes: [front, back | _]} =
      HeadTailRegistration.acquired(t, "A")

    true = err < 1.0e-10
    tail = r["headTail"]["tail"]

    true =
      tail["point"] == List.last(r["road"]["path"]) and tail["point"] == c["chaining"]["terminal"]

    true = tail["point"] == c["humanDatum"]["tail"]["point"]
    true = r["pinning"] == t["succession"]["pin"]
    true = r["twoArrows"]["tail"]["reZippering"]["standing"] == "held"

    for chart <- ["A", "B"] do
      point = CardRelationings.point(tail["point"], chart)
      true = point == tail["charts"][chart]["point"]
      %{} = SameMaterialCourse.read(state, chart, b.token, length(marks))
    end

    for path <- [~w(headTail tail point), ~w(stringingCustody term), ~w(authoredMarks marks)] do
      altered =
        put_in(
          state,
          ["traversaling_purchase", "turns", Access.at(-1), "reciprocalSuccession" | path],
          nil
        )

      nil = SameMaterialSource.read(altered)
    end

    %{
      sequence: state["sequence"],
      file: b.file,
      term: b.term,
      material: b.material,
      turn: b.turn,
      pocket: b.pocket,
      address: b.address,
      extent: length(marks),
      order: b.reservation.digest,
      firstMark: hd(marks),
      lastMark: List.last(marks),
      phase: AtRestStorybooking.phase(t),
      seventh: seven,
      zero: t["groundwardZero"],
      seat: t["seat"],
      sacral: t["sacral"],
      sixth: Enum.map(c["machineDatum"]["sixth"], &Map.take(&1, [:key, :a, :b, "A", "B", "key"])),
      frame: r["conJointing"]["continuity"]["sharedFrame"],
      road: Map.take(r["road"], ~w(path chord developed registration interval)),
      pin: r["pinning"],
      predecessor: r["predecessor"],
      source: c["preceding"],
      purchase: t["succession"]["purchase"],
      tail: tail["charts"],
      line: AnchoredProjectioning.append(t)["line"],
      held: TwoArrows.held(t),
      grip: r["groundwardCoursing"]["handle"]["direction"],
      ribbon: r["ribbonSection"],
      cap: front,
      opposed: back,
      rezip: r["twoArrows"]["tail"]["reZippering"]
    }
  end

[a, b] = rows
true = a.tail["A"]["point"] == b.pin and b.pin == b.purchase["charts"]["A"]["from"]
true = b.source == %{"turn" => a.turn, "revision" => a.term, "material" => a.material}
true = b.predecessor["tail"] == b.pin and b.predecessor["material"] == a.material

{json, 0} =
  System.cmd("git", [
    "show",
    "f4ddbdb41f667e551c711345a9c759c237495dae:docs/engineering/hardening-appliance-hallway/gobbs-cr124/verification.json"
  ])

native = Jason.decode!(json)["native"]

heads =
  for side <- ~w(issuing receiving), into: %{} do
    s = native[side]
    target = CardRelationings.native_point(s["incidence"]["center"], s["chart"])
    h = RibbonSection.head(target, nil)
    true = h["sourceInverseResidual"] < 1.0e-10

    {side,
     Map.take(
       h,
       ~w(standing qualification openingCenter toe leadingCap capRimMargins capSignedDepths frame sourceInverseResidual)
     )}
  end

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  ClaspedSections,
  ResponsiveApproach,
  UpstandingRegarding
}

plates = for r <- AtRestRegarding.standings("A"), into: %{}, do: {r.id, r.corners}

approach =
  ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => "ROOMING/01"})

sample = fn deg ->
  pose = ResponsiveApproach.command(approach, "tip-table", %{"delta" => deg})
  src = UpstandingRegarding.source(second, pose)
  {src["identity"], src["table"]}
end

{id, t0} = sample.(0)
{^id, t90} = sample.(90)
true = t0["path"] == t90["path"] and t0["handlePath"] != t90["handlePath"]
true = t0["path"] == second["piece"]["ordinaryTable"]["tablePath"]
table = Map.take(ClaspedSections.table("A"), [:top, :bore, :radius, :center])
# Change only the earlier revision in a detached copy. All coordinates stay equal.
swapped =
  put_in(
    second,
    ["traversaling_purchase", "turns", Access.at(-2), "reciprocalSuccession", "revision"],
    new.term
  )

current_only =
  case SameMaterialSource.read(swapped) do
    nil ->
      "refused"

    %{binding: binding} ->
      if binding.token == new.token, do: "same current token", else: "changed token"
  end

verify_pair = fn cards ->
  [prev, now] = Enum.take(cards["traversaling_purchase"]["turns"], -2)
  pr = prev["reciprocalSuccession"]
  nr = now["reciprocalSuccession"]
  endpoint = pr["headTail"]["tail"]["point"]

  pr["revision"] == old.term and pr["material"] == old.material and
    pr["authoredMarks"]["marks"] == SameMaterialSource.read(first).marks and
    pr["stringingCustody"]["authoredSource"]["descriptor"] == old.file and
    pr["road"]["registration"] == old.road["registration"] and
    AtRestStorybooking.phase(prev) == a.phase and
    prev["deformation"]["carried"] == a.seventh["carried"] and
    pr["turn"] + 1 == nr["turn"] and pr["turn"] == prev["index"] and
    pr["revision"] == pr["stringingCustody"]["term"] and
    Map.take(pr, ~w(turn material revision)) == nr["stringingCustody"]["preceding"] and
    nr["predecessor"] == %{"material" => pr["material"], "tail" => endpoint, "turn" => pr["turn"]} and
    endpoint == nr["pinning"] and endpoint == now["succession"]["purchase"]["charts"]["A"]["from"] and
    match?({:ok, _}, AtRestStorybooking.replay(prev)) and
    match?({:ok, _}, AtRestStorybooking.replay(now))
end

true = verify_pair.(second)
false = verify_pair.(swapped)
prefix = ["traversaling_purchase", "turns", Access.at(-2)]

for path <- [
      ~w(reciprocalSuccession authoredMarks marks),
      ~w(reciprocalSuccession stringingCustody authoredSource descriptor),
      ~w(reciprocalSuccession headTail tail point),
      ~w(deformation carried)
    ] do
  false = verify_pair.(put_in(second, prefix ++ path, nil))
end

IO.puts(
  "CR128=" <>
    Jason.encode!(%{
      priorRevisionMutation: current_only,
      table: table,
      plates: plates,
      tableProjection: Map.take(t90, ~w(path pivot handlePath handleDegrees)),
      turns: rows,
      zeroTail: zero,
      headControls: heads,
      reservations: AtRestFitment.reservations()
    })
)
