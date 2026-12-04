import test from "node:test";
import assert from "node:assert/strict";
import snapshot from "../../docs/architecture/inspectioning/one-working-machine/composition.json" with {type:"json"};
import inheritance from "../../docs/architecture/inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json" with {type:"json"};
import native from "../../docs/architecture/inspectioning/one-working-machine/fourteenth-geometry-authority.json" with {type:"json"};
import rail from "../../docs/architecture/inspectioning/machine-atlas/third/rail-source.json" with {type:"json"};
import {createFifteenthToyBox} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-toy-box.mjs";
import {composeFifteenthContraption} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption.mjs";
import {composeSixteenthGeometry} from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-geometry.mjs";
import {assembleSixteenthOffices} from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-offices.mjs";

const frozen = composeSixteenthGeometry();
const restingContraption = composeFifteenthContraption();
const register = () => assembleSixteenthOffices(snapshot.things,{contraption:restingContraption,originating:frozen});
const close = (a,b) => a.every((n,i) => Math.abs(n-b[i]) < 1e-9);

test("inherits all 86 exact offices and distinguishes source custody from working cards", () => {
  const box = register();
  assert.deepEqual(box.offices,inheritance.toyBoxOfficeRecords);
  assert.deepEqual(box.predecessor,{stationCount:45,localizedOffices:38,sourceOnly:48,coreCount:24});
  const earlier = createFifteenthToyBox(snapshot.things,restingContraption);
  for (const station of earlier.stations) assert.deepEqual(box.byCard.get(station.id).station,station);
  assert.equal(box.cards.length,66);
  assert.equal(box.sourceOnly.length,37);
  assert.ok(box.sourceOnly.some(office => office.id === "airplane"));
  assert.deepEqual(box.accounts.map(account => account.id),box.offices.map(office => office.id));
  for (const account of box.accounts) {
    assert.equal(account.carrier,account.workingCards.length > 0);
    assert.equal(account.carrier,!box.sourceOnly.some(office => office.id === account.id));
    assert.ok(account.source?.file);
  }
  assert.equal(new Set(box.cards.map(card => card.station.address)).size,box.cards.length);
});

test("core WORKING-ABLE cards are available before a Human Appointmenting or movement", () => {
  const box = register();
  assert.equal(frozen.origin.appointed,false);
  for (const [id,point] of [
    ["originating",frozen.anchors.sacral], ["resting-knee",frozen.anchors.knee],
    ["hip-placementings",frozen.anchors.hip], ["ankle",frozen.anchors.ankle],
    ["foot-purchase",frozen.anchors.foot], ["groundward-contact",frozen.anchors.nativeFloor],
    ["here-wedging",frozen.anchors.here], ["gallery-door",frozen.anchors.door],
    ["camera",frozen.anchors.camera], ["light-ray",frozen.anchors.light],
  ]) {
    const card = box.byCard.get(id);
    assert.ok(card.atRest.length);
    assert.ok(close(card.origin,point));
    assert.equal(card.permission,"regarding-only");
    assert.match(card.source.revision,/^[a-f0-9]{40}$/);
    assert.ok(card.source.path);
    assert.ok(card.station.square.every(Number.isFinite));
    assert.equal(box.read({card:id,address:card.station.address}).card,card);
  }
  assert.ok(box.byCard.get("table").antecedents.some(relation => relation.toward === "table"));
  assert.equal(box.byCard.get("folders").action,"ground");
  const backPlane = box.byCard.get("back-plane");
  assert.equal(backPlane.thing,"fourteenth:back-plane");
  assert.deepEqual(backPlane.origin,frozen.aperture.center);
  assert.equal(backPlane.atRest.length,0);
  assert.equal(box.read({card:backPlane.id,address:backPlane.station.address,originating:frozen}).current.length,0);
});

test("nine finite exterior Stands consume exact EIGHT faces, invariant SIX and the signed Rail sample", () => {
  const box = register();
  assert.deepEqual(box.stands.map(stand => stand.id),[
    "originating","cup","knee","here","needle","footing","crossing","pedal","gallery",
  ]);
  assert.equal(new Set(box.stands.map(stand => stand.geometry.outer.center.join(","))).size,box.stands.length);
  const six = {low:[1.5,0,-5.5],high:[7.5,6,.5]};
  for (const stand of box.stands) {
    assert.deepEqual(stand.origin,native.landing.center);
    assert.equal(stand.station,box.byCard.get(stand.card).station.address);
    assert.equal(stand.authority,"regarding-only");
    const {inner,outer,bearing,section} = stand.geometry;
    for (const [face,bounds] of [[inner,six],[outer,native.enclosure]]) {
      assert.equal(face.corners.length,4);
      assert.ok(face.halfWidth > 0);
      const bound = face.normal[face.axis] > 0 ? bounds.high : bounds.low;
      for (const corner of face.corners) {
        assert.equal(corner[face.axis],bound[face.axis]);
        assert.ok(corner.every((n,i) => n >= bounds.low[i]-1e-9 && n <= bounds.high[i]+1e-9));
      }
      const diff = face.center.map((point,i) => point-section[i]);
      assert.ok(Math.abs(diff[0]*bearing[2]-diff[2]*bearing[0]) < 1e-9);
    }
    assert.ok(rail.samples.some(sample => sample.id === stand.railEvidence.sample && close(sample.point,stand.railEvidence.point)));
    assert.equal(stand.inscription.inStringing,null);
  }
});

test("walks and returns through lawful exterior adjacency with no operationing side effects", () => {
  const box = register();
  const {towardNine,towardZero} = box.directional;
  const origin = native.landing.center;
  for (const [index,stand] of box.stands.entries()) {
    const next = box.stands.at(index+1);
    if (!next) continue;
    assert.equal(box.navigate(stand.id,next.id,towardNine,origin).stand,next);
    const receipt = box.navigate(next.id,stand.id,towardZero,origin);
    assert.equal(receipt.stand,stand);
    assert.deepEqual(receipt.origin,origin);
    assert.equal(receipt.authority,"regarding-only");
    assert.equal(receipt.material,undefined);
  }
  assert.equal(box.navigate("originating","needle",towardNine,origin).ok,false);
  assert.equal(box.navigate("cup","originating",towardNine,origin).ok,false);
  assert.equal(box.navigate("cup","originating",towardZero,[3,0,-2]).ok,false);
  assert.equal(box.navigate("knee","here","teleport",origin).ok,false);
});

test("rest and elected movement keep the same Thing while contact, closure and native refusal stay distinct", () => {
  const box = register();
  const exercised = composeSixteenthGeometry({phase:"exercised"});
  const moved = composeFifteenthContraption({phase:"under"});
  const card = box.byCard.get("pedal");
  const baseline = box.read({card:card.id,address:card.station.address,contraption:restingContraption,originating:frozen});
  const elected = box.read({card:card.id,address:card.station.address,posture:"exercised",contraption:moved,originating:exercised});
  assert.equal(elected.card,baseline.card);
  assert.equal(elected.source,baseline.source);
  assert.deepEqual(elected.origin,baseline.origin);
  assert.notDeepEqual(elected.current,baseline.current);
  assert.deepEqual(baseline.state,{closed:false,contact:false});
  assert.deepEqual(elected.state,{closed:true,contact:true});
  assert.equal(elected.comparison.groundContact,true);
  assert.equal(elected.comparison.nativeRefusal.station,24);
  assert.equal(elected.comparison.nativeRefusal.margin,-0.15);
  assert.equal(elected.comparison.nativeRefusal.receipt,null);
  const knee = box.byCard.get("resting-knee");
  const movedLeg = box.read({card:knee.id,address:knee.station.address,posture:"exercised",originating:exercised});
  assert.deepEqual(movedLeg.current[0].slice(0,3),knee.atRest[0].slice(0,3));
  assert.notDeepEqual(movedLeg.current[0].at(-1),knee.atRest[0].at(-1));
  assert.equal(box.read({card:card.id,address:card.station.address}).card,card);
});

test("omission and address, source and originating-point substitutions refuse", () => {
  const box = register();
  const pedal = box.byCard.get("pedal");
  const valve = box.byCard.get("valve");
  assert.equal(box.read({card:pedal.id,address:valve.station.address}).ok,false);
  assert.equal(box.read({card:pedal.id,address:pedal.station.address,posture:"new consequence"}).ok,false);
  assert.equal(box.read({card:pedal.id,address:pedal.station.address,originating:{...frozen,revision:"unrelated"}}).ok,false);
  assert.equal(box.read({card:pedal.id,address:pedal.station.address,
    originating:{...frozen,origin:{...frozen.origin,ground:[3,0,-2]}}}).ok,false);
  assert.equal(box.read({card:pedal.id,address:pedal.station.address,
    contraption:{...restingContraption,revision:"wrong model"}}).ok,false);
  const missing = assembleSixteenthOffices(snapshot.things,{contraption:restingContraption});
  assert.equal(missing.byCard.has("resting-knee"),false);
  assert.equal(missing.navigate("cup","here",box.directional.towardNine,native.landing.center).ok,false);
});
