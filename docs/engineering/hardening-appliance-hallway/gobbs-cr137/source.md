# How to check this Return

The [review diff](https://github.com/ih8scargo/public_situation_machine_turn_zero/compare/82de8da29c37a1d898b61544a3b6be85a30e16d7...41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f) spans the sealed CR-135 baseline through the executable. [The first comparison](https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/344b8181f12dcb256e3957d622683fbca56c556c) left two offices open. [The following revision](https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f) applies the Human’s answer. The subsequent report and Engineering seals carry no application change.

## Native path

1. [EncompassingCards.read](../../../../lib/public_situation_machine_turn_zero/architecture/encompassing_cards.ex#L163-L216) checks current revision, geometry, receiver and owner scope, TURN, draft, order, generation, mode, chart and source before returning a Card. The optional election names exactly the source path, Crossing, incumbent Table, Wall and chosen line. It accepts no client-supplied geometry, receiver or phase.
2. [AtRestLive](../../../../lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex#L664-L708) refreshes context and retains the current Chart A prepared or acquired receiver. Chart B still needs acquisition for a material Screen. [ReciprocalBearings](../../../../lib/public_situation_machine_turn_zero/architecture/reciprocal_bearings.ex) reads the existing scene and helical stock only on election. It uses the [complete Rail](../../../../lib/public_situation_machine_turn_zero/architecture/roundabout_regarding.ex) from the same source as the five selected stations. [HeldPurchase.current](../../../../lib/public_situation_machine_turn_zero/architecture/held_purchase.ex#L24-L55) checks the same authored marks, custody, Tail, plane, phase and acquisition before exposing the first cap and carried corners. The ordinary three-argument consumer keeps its old shape.
3. The [NINTH hook](../../../../assets/js/appliance-encompassing-cards.js) keeps the election on reciprocal re-read, requires the current response token and scope, retries a missing abbreviated comparison and removes the SVG, text and signed reading on invalidation. [The shared renderer](../../../../assets/js/reciprocal-bearings.js) draws the supplied arrays and projects them on paper. The sample slider changes only the highlighted Gallery sample. No writer, geometry cache shared across owners, new package or new route.
4. [Browser exercise](../../../../test/browser/cr124.mjs) selects each line in NINTH, checks the projected Wall and ordered counts, moves to sample 0, changes chart, compares the acquired phase, receiver, cap and VII and restores the original view. [Native tests](../../../../test/cr137_test.exs) re-read the public, material-free reference arrays in [bearings.json](bearings.json) and compare every value. [Renderer tests](../../../../test/js/cr137.mjs) verify selection and absence of a stale borrowed section.

## Reproduce the public comparisons

Use this sealed checkout. The J06 input is the exact independently committed ledger. The script checks its SHA-256 before using it. If the object is absent, fetch the public review branch review/bill-cr136 first. No authenticated profiles are needed for these comparisons.

```sh
D=docs/engineering/hardening-appliance-hallway/gobbs-cr137
B=48db954d146a7977ae0e02d34e8f430590ff80e1
J06=$(mktemp)
git show "$B":docs/engineering/hardening-appliance-hallway/bill-cr136/ledger.json >"$J06"
node --test test/js/cr135.mjs test/js/cr137.mjs
node "$D/witness.mjs" "$J06"
node "$D/plates.mjs"
```

The optional second argument to witness.mjs is a new redacted CR-135 synthetic capture. The verified run supplied this argument. It checks parsed equality with [the prior synthetic arrays](../gobbs-cr135/witness.json). The witness computes both directed chords, spatial and angular controls, face normals under winding reversal, intersections against 116 ordered sections, signed Wall parameters and the earlier analytic controls. The downloadable SVGs use the same renderer as the Card for the two single-line views. To illustrate signed sections they use the public A TURN 1 sample. The connected browser test separately uses TURN 2. No browser session, grant, private profile or authored content is published here.

## Regression conditions

The unchanged project runtime and PostgreSQL served local checks. On the [executable](https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f), the test database was isolated from the private browser exercise. The full commands were `MIX_ENV=test mix precommit --max-cases 4 --timeout 180000 --seed 516902` and `node --test test/js/*.mjs`. The focused run used `mix test test/cr137_test.exs test/cr132_test.exs` with `MIX_ENV=test`. The browser used Chromium with software rendering and asserted the exact served build. Ordinary securing refusal and isolated synthetic succession are different lanes. The initial run before the Human answer was superseded and stopped. Only results on the elected build count below.

The extra desktop stress probe used the [editor procedure](../../../../test/browser/cr132_editor.mjs) with an instrumented read. It removed the chart comparison between abbreviated response and consumption. It compared the automatic full response with the original reading, replaced then restored draft wording, checked that the plate and limits had cleared, refused the earlier generation and draft order, reopened the Card and checked removal again on Return. The probe lived outside the application. The [receipt](verification.json) records the requests and assertions. No live payload is needed for the public reproduction.

## Course probes

The following two diagnostics were run outside the checkout against the unchanged elected build after the second Human clarification. They depend on the existing isolated synthetic test launch. They do not enable that launch, supply credentials, or require any private material for review.

### Connected adverse control

Use the existing CR-130 synthetic pair after its second sweep. For the browser harness reuse lines 2–47 of [cr132_editor.mjs](../../../../test/browser/cr132_editor.mjs#L2-L47), omitting the unused layouts declaration. Append the following body. The probe uses separate browser contexts and emits only the aggregate in postRestep.

```js
// Use only the isolated CR-130 pair after its second authorized synthetic sweep.
// The two owners never share a page. No acquisition event is sent by this probe.
async function check(profile,turn) {
  const {context,page,button,open,hook}=await approach(profile,[1280,920,"pointer"])
  const card=name=>page.locator("#ninth-course-"+name)
  const click=name=>button(card(name))
  const snapshot=()=>hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    return {turn:app.context.standing.turn,authority:el.closest("main").dataset.encompassingContext,
      receipt:app.context.restep.acquired,prepared:app.context.restep.prepared,
      lock:app.context.restep.token,view:app.aperture.dataset.view}
  })
  const at=async chart=>{
    await page.waitForFunction(c=>JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")?.chart===c,chart)
    return JSON.parse(await card("open").evaluate(el=>el.closest("[data-ninth-course]").dataset.reading))
  }
  const before=await snapshot()
  assert.equal(before.turn,turn)
  assert.equal(before.lock,null)
  assert.equal(Boolean(before.receipt),turn>0)
  await click("open")
  const original=await at("A")
  assert.equal(original.ordinal,9)
  await open(card("bearings"))
  await click("actual")
  await page.locator('#ninth-course-actual[aria-pressed="true"]').waitFor()
  const a=await at("A")
  assert.deepEqual(a.receiver,original.receiver)
  assert.ok(a.bearings.four.finished.inside && a.bearings.four.structural.inside)
  assert.equal(a.receiver.phase,turn?"acquired":"prepared")
  assert.equal(a.purchase.state,turn?"acquired":"prospective")
  assert.deepEqual(await snapshot(),before)
  await click("reciprocal")
  const b=await at("B")
  assert.ok(b.bearings.four.finished.inside)
  assert.equal(b.bearings.receiving_rail,null)
  await open(card("approach"))
  await card("square").selectOption("flat")
  for(const name of ["from","through","material"]) await click(name)
  const status=await card("approach-status").innerText()
  if(!turn) {
    assert.equal(b.receiver,null)
    assert.equal(b.purchase.state,"unavailable")
    assert.match(status,/B requires its receipt/)
    for (const r of [a,b]) for(const key of ["seventh","cap","continuity","rim","phase"])
      assert.ok(!Object.hasOwn(r.purchase,key))
  } else {
    assert.match(status,/Purchasing Surfacing · acquired/)
    assert.deepEqual(b.receiver.identity,a.receiver.identity)
    assert.equal(b.receiver.identity.turn,turn)
    assert.deepEqual(b.purchase.phase,before.receipt.seventh_phase)
    assert.deepEqual(b.receiver.native,before.receipt.plane.corners)
    assert.equal(b.purchase.seventh.length,4)
    assert.equal(b.purchase.pivot,null)
    const c=b.purchase.continuity
    assert.deepEqual(c.pin,c.previous.tail)
    assert.deepEqual(c.pin,c.purchase_from)
    assert.deepEqual(c.current.here,c.previous.here)
    assert.notDeepEqual(c.pin,c.current.here)
  }
  await click("restore")
  await click("return")
  assert.deepEqual(await snapshot(),before)
  await context.close()
  return {turn,wallInside:true,phase:a.receiver.phase,reciprocal:b.purchase.state,
    acquiredReadback:!!turn,unchanged:true,exactReturn:true,
    verdict:turn ? status.split(". ").at(-1) : "B requires its receipt"}
}
try {
  assert.equal(fixture.turn,2)
  const results=[await check(fixture.visitor,0),await check(fixture.teacher,2)]
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,results}))
} finally { await browser.close() }
```

### Independent finite control

This diagnostic uses the existing isolated CR-130 fixture with a fresh pair in its own test database. PSM_CR137_GEOMETRY names a local output file. Only public synthetic geometry and refusal counts were retained as ninthTrial. No database or runtime setting is changed by the diagnostic.

```elixir
# Run in the same private synthetic launch as CR-130. Its preflight and two
# authorized sweeps are unchanged. Only aggregate geometry leaves this check.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestRegarding,
  CardRelationings,
  HeldPurchase,
  NinthPerch,
  ProjectioningManifold,
  SameMaterialSource,
  StorybookingCourse
}

true = AtRestRestep.synthetic?()
{_, pair} = Code.eval_file("test/browser/cr130_fixture.exs")
current = pair[:cards]
owner = pair[:issuer]
visitor = pair[:approaching]
holding = pair[:holding]
cards = current.(owner)
true = cards == pair[:second]
%{binding: binding, turn: turn} = SameMaterialSource.read(cards)
2 = binding.turn
nil = SameMaterialSource.read(current.(visitor))
%{acquired: nil} = AtRestRestep.read(current.(visitor), holding, nil)
receipt = AtRestRestep.read(cards, holding, nil)
perch = NinthPerch.reciprocal_regard()
true = perch.from == NinthPerch.origin()

results =
  for side <- ~w(A B) do
    %{state: "acquired", seventh: seventh, turn: 2, pivot: nil} =
      purchase = HeldPurchase.current(cards, side, receipt, true)

    for key <- [:seventh_phase, :tail, :material, :draft_revision, :address, :marks, :plane] do
      changed = Map.update!(receipt, :acquired, &Map.put(&1, key, :changed))
      %{state: "unavailable"} = HeldPurchase.current(cards, side, changed, true)
    end

    receiver = AtRestRegarding.receiver(receipt.acquired, side)
    true = receiver.native == turn["plane"]["corners"]
    true = purchase.phase == receipt.acquired.seventh_phase
    true = purchase.continuity.pin == purchase.continuity.purchase_from
    true = purchase.continuity.pin == purchase.continuity.previous.tail
    from = CardRelationings.point(perch.from, side)
    ground = if side == "A", do: perch.direction, else: perch.directionB
    downward = ProjectioningManifold.incidence(seventh, from, ground)
    course = StorybookingCourse.through_section(from, seventh, receiver.corners)

    %{
      chart: side,
      turn: purchase.turn,
      phase: purchase.phase,
      from: from,
      screen: receiver.corners,
      seventh: seventh,
      rail: ground,
      rail_incidence: downward,
      through: if(course, do: Map.take(course, [:area, :transit, :endpoint, :inverse, :polygon])),
      pivot: purchase.pivot,
      altered_receipts_refused: 7
    }
  end

[a, b] = results
true = abs(a.through.area - b.through.area) < 1.0e-9
true = abs(a.through.transit.parameter - b.through.transit.parameter) < 1.0e-9
true = a.through.transit.parameter > 0 and a.through.transit.parameter < 1
true = a.through.inverse < 1.0e-9 and b.through.inverse < 1.0e-9
true = Enum.all?(results, fn r -> !r.rail_incidence || !r.rail_incidence.inside end)
^cards = current.(owner)
%{binding: ^binding} = SameMaterialSource.read(cards)
File.write!(System.fetch_env!("PSM_CR137_GEOMETRY"), Jason.encode!(results, pretty: true))
```
