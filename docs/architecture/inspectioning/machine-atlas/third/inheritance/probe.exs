# Read-only cross-probes against standing Computationing. Run from the worktree root.
alias PublicSituationMachineTurnZero.Architecture, as: Arch
alias PublicSituationMachineTurnZero.Architecture.TraversalCourse
alias PublicSituationMachineTurnZero.Floatationing.{Commissioning90544, Diorama, Storybooking}

alias PublicSituationMachineTurnZero.Workshop.{
  JanusiteInheritance,
  MaterialRibbon,
  OpeningSliceProjection,
  RailRecovery,
  RoomFromHere,
  SnailBody,
  SnailWeave
}

check = fn label, ok ->
  if !ok, do: raise("Relationing check failed: " <> label)
  IO.puts("PASS " <> label)
end

world = Diorama.build()
r = Storybooking.registration(world, Commissioning90544.witness())
s = Storybooking.new(r, %{"revision" => 0})
hold = {:hold_slate, r.slate.id, r.slate.revision}

# Inverse control for the newly appointed precedence. No save callback is run.
before_regarding = Storybooking.operate(s, 0, hold)
accepted_without_regarding = match?({:ok, %{hold: true, purchase: nil}}, before_regarding)

existing_findings = %{
  clean_hold_without_prior_regarding: accepted_without_regarding,
  active_head_frame_present_in_registration: Map.has_key?(r.slate, :head_frame)
}

IO.puts(
  "GAP REGARD-01 clean Slate hold accepted without prior Regarding: #{accepted_without_regarding}"
)

architecture = Arch.new()
{:ok, viewed} = Arch.operate(architecture, {:bearing, "situated"})

check.(
  "SLATE-02 / ACCOUNT-01 ordinary Regarding without Slate or Standing mutation",
  viewed.standing == architecture.standing
)

{:ok, near} =
  Storybooking.operate(s, 0, {:near, r.near["id"], r.near["origin"], r.standing.revision})

{:ok, pair} =
  Storybooking.operate(
    near,
    1,
    {:crossing, r.crossing["id"], r.crossing["origin"], r.standing.revision}
  )

check.(
  "ACCOUNT-02 / CONFIRM-01 finite pair leaves sealed state unchanged and refuses RE-STEP",
  pair.sealed == s.sealed and match?({:error, _}, Storybooking.operate(pair, 2, :re_step)) and
    match?({:error, _}, Storybooking.operate(pair, 2, hold))
)

wrong_plane = List.update_at(r.near["origin"], 1, &(&1 + 10))

check.(
  "finite purchase negative / stale revision",
  match?(
    {:error, _},
    Storybooking.operate(s, 0, {:near, r.near["id"], wrong_plane, r.standing.revision})
  ) and
    match?(
      {:error, _},
      Storybooking.operate(s, 0, {:near, r.near["id"], r.near["origin"], "stale"})
    )
)

save_without_storage = fn 0, %{"receipt" => nil, "revision" => 1} -> :ok end
{:ok, held} = before_regarding
{:ok, sealed} = Storybooking.operate(held, 1, {:seal, "R", save_without_storage})

check.(
  "local Slate seal and source identity, nil consequential receipt",
  sealed.sealed["source_revision"] == r.slate.revision and
    sealed.sealed["receipt"] == nil and sealed.sealed["office"] == "STAGING FOR STANDING"
)

{:ok, m} = Arch.operate(Arch.new(), {:opening_pull, %{"dx" => 10, "dy" => 0}})
{:ok, m} = Arch.operate(m, :puff)

{:ok, m} =
  Arch.operate(
    m,
    {:opening_feed, %{"yaw" => 18, "pitch" => 9, "length" => 2.6, "extension" => 1}}
  )

{:ok, m} = Arch.operate(m, :opening_appoint)

op = fn record, action, rev ->
  TraversalCourse.operate(record, %{"action" => action, "revision" => rev})
end

{:ok, nav} = op.(m, "appoint", 0)
{:ok, reserved} = op.(nav, "appoint-continuation", 1)

check.(
  "TERM antecedent / continuation reservation leaves course untouched",
  TraversalCourse.model(nav)["course"] == TraversalCourse.model(reserved)["course"] and
    op.(nav, "issue", 1) == {:error, :unavailable}
)

{:ok, issued} = op.(reserved, "issue", 2)
before = TraversalCourse.model(nav)
after_ = TraversalCourse.model(issued)
prefix = before["course"]["samples"]

check.(
  "Never-Ending candidate / explicit same-turn issue retains exact ordered prefix and FROM",
  Enum.take(after_["course"]["samples"], length(prefix)) == prefix and
    after_["turn_basis"] == before["turn_basis"] and
    hd(after_["issues"])["new_turn"] == false and
    Map.delete(issued.standing, "traversal_rehearsal") == m.standing
)

{:ok, quarry} = Arch.operate(Arch.rehearsal(), :take_purchase)
token = quarry.pulling.token
{:ok, quarry} = Arch.operate(quarry, {:pull, token})
{:ok, quarry} = Arch.operate(quarry, {:release, token, %{}})

{:ok, feeding} = Arch.operate(quarry, :start_feed)
t = feeding.feeding.token
{:ok, feeding} = Arch.operate(feeding, {:feed_through, t, "regarding-square"})
{:ok, feeding} = Arch.operate(feeding, {:feed_through, t, "center-square"})

feeds =
  Enum.scan(1..3, feeding, fn extent, state ->
    {:ok, next} = Arch.operate(state, {:feed, t, extent})
    next
  end)

spindle = Enum.map(feeds, & &1.standing["geometry"]["spindle"])

check.(
  "SPINDLE antecedent / three finite feed extents on the exact same center-square",
  Enum.map(spindle, & &1["extent"]) == [1, 2, 3] and
    Enum.all?(spindle, &(&1["square"] == "center-square" and &1["position"] == [0, 0, 0]))
)

predecessors =
  feeds
  |> Enum.with_index(1)
  |> Enum.map(fn {state, n} ->
    state.standing["relations"]["spindle-#{n}"]["through_by_way_of"]
  end)

check.(
  "spindle positive / retained immediate predecessor address",
  predecessors == ~w(center-square-standing spindle-1 spindle-2)
)

fixture = File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json")
{:ok, replay} = SnailWeave.import(fixture)
[first, second] = replay["turns"]

check.(
  "TURN antecedent / replayed exact two source turns and common endpoint parameter",
  List.last(first["addresses"]) == hd(second["addresses"]) and
    first["arc"] == second["arc"] and first["material"] == second["material"] and
    length(replay["footings"]) == 2 and
    SnailWeave.operate(replay, replay["revision"], :provide) == {:error, :bounded_two_turns}
)

tampered = put_in(replay, ["turns", Access.at(1), "addresses"], [0, 1])

check.(
  "TURN negative / replay refuses changed second interval",
  SnailWeave.import(SnailWeave.export(tampered)) == {:error, :invalid_witness}
)

source = JanusiteInheritance.model(JanusiteInheritance.new())
i = source.inheritance

check.(
  "CURSOR-01 partial / exact cursor, returning endpoint and address-only issue origin",
  i.two_cursor == i.returning_string.endpoint and i.two_cursor == i.yt_toward_yt.origin and
    i.yt_toward_yt.material_points == [] and i.actual_landing == nil and i.next_xt_origin == nil and
    not i.cursor_furnishes_length
)

check.(
  "geometric road and COB share one source without mounted craft",
  source.source_line.points == source.cob_course.points and
    source.source_line.id == source.cob_course.source_line_id and
    source.cob_course.actual_craft == nil
)

st = RoomFromHere.new()
base = RoomFromHere.model(st)
piece = Enum.find(base.pieces, &(&1.id == "doorway:letter-R"))
{:ok, appointed} = RoomFromHere.change(st, st.revision, {:slice_projection, :appoint})
{:ok, opened} = RoomFromHere.change(appointed, appointed.revision, {:slice_projection, :open})
{:ok, through} = RoomFromHere.change(opened, opened.revision, {:slice_progress, 1.0})
{:ok, resolved} = RoomFromHere.change(through, through.revision, {:slice_projection, :resolve})
letter_model = RoomFromHere.model(resolved)
[purchase] = resolved.opening_projection.resolved
part = Enum.find(letter_model.pieces, &(&1.id == piece.id))

check.(
  "LETTER-01 / LETTER-02 actual v15 allocation, hashes, identity and zero acquisition",
  purchase.id == "ROOM/wedge-1" and purchase.source_identity == piece.id and
    purchase.allocation.measure == [1, 1, 1] and part.source_geometry == piece.source_geometry and
    letter_model.acquisition.index_delta == 0
)

p = OpeningSliceProjection
context = p.context(base)

check.(
  "LETTER-02 negative / changed ROOM refuses open",
  p.change(appointed.opening_projection, :open, %{context | ROOM_hash: "wrong"}) ==
    {:error, :inherited_projection_binding_changed}
)

sample = [0.2, -0.1, 0.33]
mapped = p.resolve_point(0, sample)
{:ok, inverse} = p.inverse_point(0, mapped)
residual = MaterialRibbon.distance(sample, inverse)
check.("v15 measured inverse", residual < 1.0e-8)
fit = p.measurements(base)

check.(
  "v15 compact reservation and unit-in-insert refusal",
  fit.resolved_unit_would_hit_compact_insert and fit.reservation_sweep_intersections == [] and
    fit.insert_frame_attachment and not fit.insert_closed_leaf_interference and
    fit.purchase_wall_incidence and fit.purchase_unintended_intersections == []
)

letter = hd(source.letters)
rail_a = RailRecovery.model(1)
rail_b = RailRecovery.model(-1)

check.(
  "25 identities, ordered N18→M19 and ±half-turn without a fitted Gallery transform",
  length(rail_a.letters) == 25 and
    Enum.at(rail_a.letters, 17).successor == Enum.at(rail_a.letters, 18).id and
    Enum.map(rail_a.ribbon.frames, & &1.point) == Enum.map(rail_b.ribbon.frames, & &1.point) and
    rail_a.source_to_gallery == nil and rail_a.constitutional_handedness == nil
)

measurements = %{
  world: world.digest,
  standingReducer: existing_findings,
  slateCenter: r.slate.point,
  signedPurchases: %{near: r.near["origin"], crossing: r.crossing["origin"]},
  spindleFeed: spindle,
  spindlePredecessors: predecessors,
  nav: %{
    prefixCount: length(prefix),
    resultCount: length(after_["course"]["samples"]),
    beforeLength: before["course"]["length"],
    afterLength: after_["course"]["length"]
  },
  woven: %{
    addresses: Enum.map(replay["turns"], & &1["addresses"]),
    curve: Enum.map(0..32, &SnailBody.arc_point(&1 / 96)),
    fixture_sha256: Base.encode16(:crypto.hash(:sha256, fixture), case: :lower)
  },
  janusite: %{
    origin: hd(source.source_line.points),
    endpoint: i.two_cursor,
    points: source.source_line.points,
    toe: letter.toes |> Enum.map(&Map.take(&1, [:id, :point, :address])),
    wedge_width: letter.wedge.width,
    loop: letter.loop.points
  },
  letter: %{
    id: piece.id,
    reservation: purchase.id,
    sourceRevision: purchase.source_hash,
    roomRevision: Map.fetch!(purchase, :ROOM_hash),
    lawRevision: purchase.law_hash,
    sample: sample,
    mapped: mapped,
    inverse: inverse,
    residual: residual,
    allocation: purchase.allocation.measure,
    arc: Enum.map(0..32, &p.resolve_point(0, [&1 / 32 - 0.5, 0, 0])),
    flatFace: Enum.at(piece.source_geometry.faces, 0),
    representativeFaces: Enum.take_every(part.geometry.faces, 10),
    curvedEnvelopeEdges:
      for axis <- 0..2, a <- [-0.5, 0.5], b <- [-0.5, 0.5] do
        Enum.map(0..16, fn i -> p.resolve_point(0, List.insert_at([a, b], axis, i / 16 - 0.5)) end)
      end
  },
  inscription: %{
    word: Enum.map_join(rail_a.letters, & &1.letter),
    ids: Enum.map(rail_a.letters, & &1.id),
    centers: Enum.map(rail_a.letters, & &1.center),
    n: Enum.at(rail_a.letters, 17).center,
    m: Enum.at(rail_a.letters, 18).center
  }
}

args = System.argv()

cond do
  "--strict-regard" in args ->
    check.("REGARD-01 required preceding Regard binding", not accepted_without_regarding)

  "--write" in args ->
    File.write!(
      Path.join(__DIR__, "standing-probe.json"),
      Jason.encode!(measurements, pretty: true) <> "\n"
    )

  true ->
    retained = Path.join(__DIR__, "standing-probe.json") |> File.read!() |> Jason.decode!()

    check.(
      "reproduces retained standing measurements",
      Jason.decode!(Jason.encode!(measurements)) == retained
    )
end
