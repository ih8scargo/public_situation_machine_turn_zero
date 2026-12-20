# Detached inspection. Acquisition setup from test/cr089_test.exs at 40d32ff2.
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  FurnishingSurface,
  TheatreStanding,
  CollarRegistration,
  InauguralComingAboard,
  RoomingFashion,
  CardThreshold,
  CagingPassage,
  InscriptionResolution,
  ProjectioningLaw,
  ConstitutionalAlignment
}

make = fn owner, number, address ->
  cmd = fn cards, op, attrs ->
    {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", owner))
    next
  end

  alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard, ResponsiveApproach}
  door = InauguralComingAboard.prepared()
  pocket = Enum.at(InauguralComingAboard.pockets(door), number - 1)

  {:ok, prospect} =
    InauguralComingAboard.prospect(door, pocket["key"], address, ResponsiveApproach.initial())

  seated =
    Enum.reduce(
      [
        {"inaugural_seat", %{}},
        {"inaugural_within", %{"direction" => 1}},
        {"inaugural_rooming", %{"door" => door}},
        {"inaugural_confirm", %{"lock" => prospect}}
      ],
      CardMotor.initial(),
      fn {op, d}, s -> cmd.(s, op, d) end
    )

  source = %{
    "path" => ["garden"],
    "descriptor" => %{"id" => "synthetic", "revision" => owner}
  }

  draft = fn state, text, n ->
    state
    |> cmd.("ordinary_text", %{
      "draft_source" => source,
      "text" => text,
      "turn" => Integer.to_string(n)
    })
    |> cmd.("ordinary_square", %{"index" => 3})
  end

  open = fn state ->
    cmd.(state, "surface_open", %{
      "token" => FurnishingSurface.token(state, FurnishingSurface.ordinary_proposal(state))
    })
  end

  {cmd.(seated, "ordinary_aboard", %{}), cmd, draft, open}
end

q = [0.25, -0.25]
{s, cmd, draft, open} = make.("alpha", 1, [0, 0])
{:ok, f} = RoomingFashion.frame(s, "alpha", "scope")
candidate = InauguralComingAboard.successor_candidate(s)

{:ok, k} =
  InauguralComingAboard.successor_prospect(
    s,
    Map.merge(candidate, %{"address" => q, "placement" => "from-within"})
  )

args = %{"lock" => k, "face" => "A", "expected_sequence" => s["sequence"]}
staged = cmd.(s, "inaugural_successor", args)
cards = open.(draft.(staged, "LETTER", 0))
alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, SameMaterialSource}

near = fn a, b ->
  assert length(a) == 3 and length(b) == 3 and norm(sub(a, b)) < 1.0e-9, inspect({a, b})
end

rot = fn [x, y, z] -> [x, z, -y] end
d = f["offsetA"]
gap = 1.5 + :math.sqrt(:math.pow(4 * 0.045, 2) + 0.14 * 0.14)
assert_in_delta norm(d), gap, 1.0e-10

for i <- 1..8 do
  g = CardThreshold.gallery_rotation("ROOMING/" <> String.pad_leading("#{i}", 2, "0"))
  [a, b] = g.pockets
  near.(g.regarding.eye, [3, 1.63, -3])
  near.(a.center, add(g.regarding.eye, scale(g.bearing, 1.5)))
  near.(sub(b.center, a.center), scale(g.bearing, gap))
  assert is_nil(g.mounted)
end

[one, two] = CardThreshold.source()["pockets"]
local = fn [u, v] -> add(scale(unit([-List.last(d), 0, hd(d)]), 0.3 * u), [0, 0.2 * v, 0]) end
at = fn p, a -> CardThreshold.pocket_reference(p, a, "A")["point"] end
addresses = [[0, 0], q, [-0.2, 0.3]]

for a <- addresses, b <- addresses do
  delta = sub(at.(two, b), at.(one, a))
  near.(delta, add(d, local.(sub(b, a))))
  near.(add(delta, sub(at.(one, a), at.(two, b))), [0, 0, 0])
  near.(add(delta, sub(at.(one, b), at.(two, a))), scale(local.(sub(b, a)), 2))
end

{other, _, _, _} = make.("beta", 1, q)
{:ok, h} = RoomingFashion.frame(other, "beta", "scope")
near.(h["offsetA"], d)
near.(h["offsetB"], rot.(d))
refute h["reservationScope"] == f["reservationScope"]
refute match?({:ok, _}, RoomingFashion.frame(s, "beta", "scope"))
assert is_nil(k["materialReceipt"]) and is_nil(TheatreStanding.current_turn(staged))
assert k["predecessor"]["pocket"] == one["key"]
near.(k["through"]["offsetA"], add(d, local.(q)))
near.(k["through"]["offsetB"], rot.(add(d, local.(q))))

for diff <-
      [%{"face" => "B"}, %{"holding" => "beta"}, %{"expected_sequence" => 0}] ++
        for(
          {key, value} <- [
            {"address", [0, 0]},
            {"authoredRevision", "old"},
            {"predecessor", nil},
            {"through", h}
          ],
          do: %{"lock" => Map.put(k, key, value)}
        ) do
  assert {:error, _} =
           CardMotor.command(
             s,
             :ft,
             "inaugural_successor",
             Map.merge(Map.put(args, "holding", "alpha"), diff)
           )
end

assert is_nil(InauguralComingAboard.successor_candidate(cards))
{:ok, after_frame} = RoomingFashion.frame(cards, "alpha", "scope")

assert after_frame["reservationScope"] == f["reservationScope"] and
         after_frame["identity"] != f["identity"]

turn = TheatreStanding.current_turn(cards)
plane = turn["plane"]
assert turn["address"] == q and turn["aperture"] == two["key"]
near.(plane["center"], at.(two, q))
[x, y, z] = plane["basis"]
near.(y, [0, 1, 0])
near.(z, unit(d))
near.(cross(x, y), z)

for {corner, {u, v}} <- Enum.zip(plane["corners"], [{-2, -2}, {2, -2}, {2, 2}, {-2, 2}]) do
  near.(corner, add(plane["center"], add(scale(x, u), scale(y, v))))
end

letters = InscriptionResolution.letters()
ids = Enum.map(letters, & &1["id"])

for side <- ~w(A B) do
  p = &CardRelationings.point(&1, side)
  r = ConstitutionalAlignment.read(cards, side)
  c = r["collar"]
  air = r["airplane"]

  assert c["openedAt"] == 1 and c["pocket"]["sourceAddress"] == q and
           c["pocket"]["source"] == two["key"]

  assert air["from"] == r["pin"] and air["turn"] == 1 and air["overAcross"] == c["xtTowardYt"]
  assert air["cageSource"] == "/registration/inscription/letters" and air["cages"] == ids
  assert c["ytToXt"] == Enum.reverse(c["xtTowardYt"])

  for {key, start, axis} <- [
        {"xtToXt", plane["from"], x},
        {"xtTowardYt", plane["from"], y},
        {"ytTowardYt", plane["center"], y}
      ] do
    [a, b] = c[key]
    near.(a, p.(start))
    near.(b, p.(add(start, scale(axis, 6))))
  end

  assert c["pinning"]["directionResidual"] < 1.0e-9 and is_nil(c["valve"]["matchedAttachment"])
  assert is_nil(CollarRegistration.traversaling(Map.put(r, "collar", nil)))

  fake =
    CollarRegistration.traversaling(
      Map.merge(r, %{"pin" => [0, 0, 0], "xtTowardYt" => c["ytToXt"]})
    )

  assert fake["cages"] == ids and fake["overAcross"] != air["overAcross"]
  pass = CagingPassage.read(cards, side)

  assert length(pass.workshop.letters) == 4 and
           Enum.all?(pass.workshop.letters, &(length(&1.toes) == 2))

  a = pass.authored
  assert a.count == 6 and length(a.adjacency) == 5 and is_nil(a.mounted_stitches)
  assert length(Enum.uniq_by(a.toe_order, & &1.mark_identity)) == 6
end

assert SameMaterialSource.read(cards).binding.address == q

for {path, v} <- [
      {["address"], [0, 0]},
      {["reciprocalSuccession", "road", "registration"], "stale"}
    ] do
  altered = put_in(cards, ["traversaling_purchase", "turns", Access.at(-1)] ++ path, v)
  assert is_nil(CagingPassage.read(altered, "A").authored)
end

[first, second | rest] = letters

for bad <- [tl(letters), [first, first | rest], [second, first | rest]] do
  assert %{refusal: _} = ProjectioningLaw.catalogue(bad)
end

assert length(first["samples"]) > 2
altered = put_in(letters, [Access.at(0), "samples", Access.at(1), "point"], [1000, 1000, 0])
assert ProjectioningLaw.catalogue(altered) == ProjectioningLaw.catalogue(letters)
cages = InscriptionResolution.curved_cages()
assert length(ids) == 25 and ids == Enum.map(cages, & &1["id"])
native = Enum.map(cages, & &1["native"])

for n <- native do
  assert length(n["faces"]) == 2 + 4 * (length(n["centerline"]) - 1)
  assert Enum.all?(n["faces"], &(length(&1) == 4))

  for {toe, rim} <- [
        {"leadingToe", hd(n["materialFace"])},
        {"trailingToe", List.last(n["materialFace"])}
      ] do
    [a, b] = rim
    near.(n[toe], scale(add(a, b), 0.5))
    assert_in_delta norm(sub(a, b)), 1, 1.0e-9
  end
end

gaps =
  for [a, b] <- Enum.chunk_every(native, 2, 1, :discard),
      do: norm(sub(a["trailingToe"], b["leadingToe"]))

assert Enum.count(gaps, &(&1 > 1.0e-9)) == 16
assert_in_delta Enum.max(gaps), 0.014024507424, 1.0e-9
IO.inspect({:n18_m19, Enum.at(gaps, 17), Enum.find_index(gaps, &(&1 == Enum.max(gaps))) + 1})

IO.inspect(
  {:native_toe_separations, Enum.min_max(gaps), Enum.count(gaps, &(&1 > 1.0e-9)),
   Enum.sum(Enum.map(native, &length(&1["faces"])))}
)

alias PublicSituationMachineTurnZero.Architecture.{
  TerminalBearinging,
  TwoArrows,
  ProjectioningManifold
}

apply_columns = fn cols, v ->
  Enum.zip(cols, v) |> Enum.reduce([0, 0, 0], fn {col, w}, a -> add(a, scale(col, w)) end)
end

for {owner, i, along, center_proj, offset_proj, marker_proj} <- [
      {"alpha", 1, 1, -1.537315561, -1.560149453, -0.015944258},
      {"beta", 2, -1, 1.680876493, 1.669275218, -0.017433199}
    ] do
  {base, command, write, elect} = make.(owner, i, [0, 0])
  start = elect.(write.(base, "FIRST · " <> owner, 0))
  prior = TheatreStanding.current_turn(start)
  arrow = TwoArrows.held(prior)["direction"]

  for {step, address, expected} <- [
        {0, [0, 0], 0},
        {along, [0, 0], center_proj},
        {along, q, offset_proj}
      ] do
    preview =
      if step == 0,
        do: start,
        else:
          command.(start, "ordinary_regarding", %{
            "occasion" => FurnishingSurface.ordinary_occasion(start),
            "action" => "point",
            "pivot" => 0,
            "along" => step,
            "address" => address
          })

    written = write.(preview, owner <> " SECOND", 1)
    angle = prior["bearing"] - 1.25
    proposal = FurnishingSurface.ordinary_proposal(written, angle)

    next =
      command.(written, "surface_open", %{
        "token" => FurnishingSurface.token(written, proposal),
        "bearing" => angle
      })

    later = TheatreStanding.current_turn(next)
    assert later["address"] == address
    join = TerminalBearinging.read(next)
    delta = add(scale(d, step), local.(address))
    assert_in_delta dot(delta, arrow), expected, 1.0e-8

    if step == 0 do
      marker = fn t -> ProjectioningManifold.projected_footing(t["plane"])["receiving"] end
      assert_in_delta dot(sub(marker.(later), marker.(prior)), arrow), marker_proj, 1.0e-8
    end

    for side <- ~w(A B) do
      m = join.charts[side]
      near.(m.translation, if(side == "A", do: delta, else: rot.(delta)))
      assert_in_delta m.signed_degrees, later["bearing"] - prior["bearing"], 1.0e-9

      assert proposal["bearingSource"] ==
               if(step == 0, do: "current Regarding", else: "directed optical election")

      IO.inspect({owner, step, side, proposal["bearingSource"], m.signed_degrees})

      for v <- [[0.17, 0.21, -0.31], [2, 2, 0]] do
        p = add(m.terminal, apply_columns.(m.terminal_basis, v))
        moved = add(m.head, apply_columns.(m.forward_columns, sub(p, m.terminal)))
        near.(moved, add(m.head, apply_columns.(m.head_basis, v)))
        near.(p, add(m.terminal, apply_columns.(m.inverse_columns, sub(moved, m.head))))
      end
    end
  end
end

alias PublicSituationMachineTurnZero.Architecture.{CivicInstrument, ResponsiveApproach}

for {l, c} <- Enum.zip(letters, CivicInstrument.caged_inscription()) do
  assert c.id == l["id"] and hd(c.outline) == List.last(c.outline)
  assert length(c.outline) == 2 * length(l["samples"]) + 1

  for {sample, xy} <- Enum.zip(l["samples"], c.center) do
    [a, b, t] = sample["point"]
    assert xy == [300 + 38 * (a - 0.65 * t), 160 + 38 * (-b - 0.32 * t)]
  end
end

for i <- 1..8 do
  id = "ROOMING/" <> String.pad_leading("#{i}", 2, "0")
  r = ResponsiveApproach.rooming(id)
  g = CardThreshold.gallery_rotation(id)
  near.(r["bearing"], g.bearing)
  near.(r["threshold"], add(g.regarding.eye, scale(g.bearing, 3)))
  assert_in_delta dot(sub(g.pretend.opening.center, g.regarding.eye), g.bearing), 4.6, 1.0e-9
  IO.inspect({id, dot(sub(g.pretend.opening.center, g.regarding.eye), g.bearing)})
end

IO.puts("PASS · station, paired addresses, ordered transport, Collar and finite Cage controls")
