import test from "node:test";
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import snapshot from "../../docs/architecture/inspectioning/one-working-machine/composition.json" with {type:"json"};
import rail from "../../docs/architecture/inspectioning/machine-atlas/third/rail-source.json" with {type:"json"};
import {composeFifteenthContraption} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption.mjs";
import {composeSixteenthGeometry} from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-geometry.mjs";
import {assembleSixteenthOffices} from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-offices.mjs";
import {composeSeventeenthPurchase} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-purchase.mjs";
import {composeSeventeenthSuccession} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-succession.mjs";
import {furnishSeventeenthRegarding,renderExteriorGatheringPlate} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-regarding.mjs";

const inherited = assembleSixteenthOffices(snapshot.things,{
  originating:composeSixteenthGeometry(),contraption:composeFifteenthContraption(),
});
const purchase = composeSeventeenthPurchase({pocket:{u:0,v:0}});
const succession = composeSeventeenthSuccession({embodied:purchase});
const permissions = furnishSeventeenthRegarding(inherited,{purchase,succession});

test("inherits all office identities and furnishes local cards at exact related addresses only", () => {
  assert.equal(inherited.offices.length,86);
  assert.equal(inherited.cards.length,66);
  assert.equal(inherited.sourceOnly.length,37);
  assert.equal(inherited.accounts.filter(account => account.carrier).length,49);
  assert.equal(inherited.predecessor.coreCount,24);
  assert.equal(permissions.cards.size,15);
  for (const [id,card] of permissions.cards) {
    assert.equal(card.predecessor,inherited.byCard.get(card.predecessor.id));
    assert.equal(card.office,card.predecessor.office);
    assert.ok(card.address.startsWith(card.predecessor.station.address));
    assert.equal(permissions.read(id,card.address),card);
    assert.equal(permissions.read(id,card.predecessor.station.address),null);
  }
  const missing = furnishSeventeenthRegarding(inherited,{purchase:{...purchase,
    paths:purchase.paths.filter(part => part.id !== "here-here"),},succession});
  assert.equal(missing.cards.has("here-here"),false);
});

test("nine face pairs use finite source chords, preserve directed recurrence and refuse a substituted address", () => {
  assert.equal(permissions.stands.size,9);
  for (const stand of inherited.stands) {
    const join = permissions.stands.get(stand.id);
    const {start,nativeInner,nativeOuter} = join.rail;
    const from = rail.samples.find(sample => sample.id === start.from);
    const to = rail.samples.find(sample => sample.id === start.to);
    assert.ok(from && to && start.fraction >= 0 && start.fraction <= 1);
    assert.deepEqual(start.point,from.point.map((v,i)=>v+start.fraction*(to.point[i]-v)));
    assert.deepEqual(join.trial.points,[start.point,stand.geometry.inner.center,stand.geometry.outer.center]);
    assert.equal(join.region.inner,stand.geometry.inner);
    assert.equal(join.region.outer,stand.geometry.outer);
    assert.equal(join.trial.inwardInterpolation.finite,true);
    assert.equal(join.trial.outwardInterpolation.finite,true);
    assert.deepEqual(nativeInner,[]);
    assert.deepEqual(nativeOuter,[]);
    assert.equal(join.receipt,null);
    if (stand.next) {
      const next = permissions.stands.get(stand.next);
      assert.equal(permissions.traverse(stand.id,next.id,inherited.directional.towardNine,next.address),next);
      assert.equal(permissions.traverse(next.id,stand.id,inherited.directional.towardZero,join.address),join);
      assert.equal(permissions.traverse(stand.id,next.id,inherited.directional.towardNine,join.address),null);
      assert.equal(permissions.traverse(stand.id,next.id,inherited.directional.towardZero,next.address),null);
    }
  }
});

test("the standalone Plate J is rendered from the same registered faces and RAIL LINE", () => {
  const file = new URL("../../docs/architecture/inspectioning/one-working-machine/seventeenth-exterior-gathering.svg",import.meta.url);
  assert.equal(readFileSync(file,"utf8"),renderExteriorGatheringPlate(inherited));
});
