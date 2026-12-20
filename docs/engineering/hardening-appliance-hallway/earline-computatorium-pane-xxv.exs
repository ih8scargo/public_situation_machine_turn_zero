# Detached inspection. Acquisition setup from test/cr089_test.exs at 40d32ff2.
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  FurnishingSurface,
  TheatreStanding,
  CollarRegistration,
  InauguralComingAboard,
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

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  WorkshopNeedleCollar,
  NeedleMixingRegarding,
  NinthPerch,
  Computatorium,
  TraversalingPurchase
}

c = CardMotor.initial()
cloth = CollarRegistration.sail_cloth("A")
chart = fn p -> CardRelationings.point(p, "B") end
assert is_nil(cloth.mounted_screen)
assert Enum.map(cloth.purchases, chart) == CollarRegistration.sail_cloth("B").purchases

for side <- ~w(A B) do
  w = WorkshopNeedleCollar.read(c, side, NeedleMixingRegarding.read(c, side))
  assert is_nil(w.cloth.loaded_deformation)

  for x <- w.active_fitment.candidates do
    assert is_nil(x.collar.actual_loaded_contact)
    refute x.qualified
    assert x.course.reverse == Enum.reverse(x.course.forward)
    controls = Enum.filter(x.sweep, &(&1.degrees_about_native_xt in [-45, 0, 45]))
    IO.inspect({side, x.course.forward, x.collar.span, controls})
  end
end

p = NinthPerch.read()
IO.inspect({p.origin, p.readable.corners}, label: "NINTH Flat")

for {name, r} <- p.optics do
  IO.inspect({name, r.from, r.toward, r.through})
end

IO.inspect(Computatorium.registration().optics)
IO.inspect(Computatorium.native_world()["stock"]["cb:seat"]["bounds"])

for {owner, number} <- [{"alpha", 1}, {"beta", 2}] do
  {s, cmd, draft, open} = make.(owner, number, [0, 0])
  first = open.(draft.(s, "FIRST " <> owner, 0))
  prior = TheatreStanding.current_turn(first)
  written = draft.(first, "SECOND " <> owner, 1)
  angle = prior["bearing"] - 1.25
  proposal = FurnishingSurface.ordinary_proposal(written, angle)

  data = %{
    "token" => FurnishingSurface.token(written, proposal),
    "bearing" => angle,
    "holding" => owner
  }

  assert {:error, _} = CardMotor.command(written, :tf, "surface_open", data)

  assert {:error, _} =
           CardMotor.command(written, :ft, "surface_open", Map.put(data, "token", "stale"))

  assert TheatreStanding.current_turn(written) == prior

  assert {:error, _} =
           CardMotor.command(
             written,
             :ft,
             "surface_open",
             Map.put(data, "holding", "wrong-owner")
           )

  next = cmd.(written, "surface_open", data)
  assert {:error, _} = CardMotor.command(next, :ft, "surface_open", data)
  later = TheatreStanding.current_turn(next)

  r =
    CollarRegistration.succession(
      [prior],
      prior,
      later["plane"],
      ConstitutionalAlignment.terminal(prior)
    )

  IO.inspect({owner, r["relativeBearing"], r["inverseResidual"], r["nativeTransportResidual"]})
  src = r["from"]["points"]
  dst = r["toward"]["points"]

  for {u, v} <- Enum.zip(src, dst), {x, y} <- Enum.zip(src, dst) do
    assert_in_delta norm(sub(u, x)), norm(sub(v, y)), 1.0e-10
  end

  assert Enum.map(dst, chart) == r["reciprocal"]
  IO.inspect(Enum.zip_with(src, dst, &norm(sub(&1, &2))))
  reg = ConstitutionalAlignment.read(next, "A")["collar"]
  IO.inspect(reg["valve"]["nativeThrough"], limit: 15)
  assert reg["valve"]["matchedAttachment"] == nil
  valve = reg["valve"]["nativeThrough"]
  assert_in_delta valve["valve"]["parameter"], 0.27, 1.0e-10
  assert is_nil(valve["collarPlane"]["intersection"])
  [ll, lr, _, ul] = dst
  u = unit(sub(lr, ll))
  v = unit(sub(ul, ll))
  n = cross(u, v)
  stem = valve["valve"]["origin"]
  assert_in_delta abs(dot(v, valve["valve"]["direction"])), 1, 1.0e-10
  # Nearest point on the finite pane to this parallel line.
  offset = dot(sub(stem, ll), u)
  edge = add(ll, scale(u, max(0, min(norm(sub(lr, ll)), offset))))
  gap = norm(cross(sub(stem, edge), v))
  IO.inspect({owner, "line-to-plane and line-to-pane", dot(sub(stem, ll), n), gap})
  assert gap > 0

  for degrees <- [-18, 35] do
    turn =
      CollarRegistration.succession(
        [prior],
        prior,
        Map.put(later["plane"], "bearing", prior["bearing"] + degrees),
        ConstitutionalAlignment.terminal(prior)
      )

    assert_in_delta turn["relativeBearing"], degrees, 1.0e-9
    assert turn["inverseResidual"] < 1.0e-9
    assert turn["toward"]["points"] != dst
    IO.inspect({owner, degrees, turn["inverseResidual"]})
  end

  assert_in_delta r["relativeBearing"], -1.25, 1.0e-9
  assert r["inverseResidual"] < 1.0e-9
  assert r["nativeTransportResidual"] < 1.0e-9
  assert later["index"] == 2 and prior["index"] == 1
  assert TraversalingPurchase.index(TraversalingPurchase.course(next)) == 2
end
