import inherited from "./architectural-accounting/architectural-inheritance-ledger.json" with {type: "json"};
import legacyAuthority from "./fourteenth-geometry-authority.json" with {type: "json"};
import rail from "../machine-atlas/third/rail-source.json" with {type: "json"};
import approach from "./sixteenth-approach.json" with {type: "json"};
import {FIFTEENTH_CONTRAPTION_REVISION} from "./fifteenth-contraption.mjs";
import {createFifteenthToyBox, layToyBoxCarrier} from "./fifteenth-toy-box.mjs";

const atlas = "docs/architecture/inspectioning/one-working-machine/";
const inheritedRevision = "5d84af1f19711082018fcbd3a933f8d075259af1";
const fixedOrigin = Object.freeze([...legacyAuthority.landing.center]);
const innerBounds = {low:[1.5, 0, -5.5], high:[7.5, 6, .5]};
const epsilon = 1e-9;
const towardZero = "NINE TOWARD ZERO";
const towardNine = "ZERO TOWARD NINE";
const postures = new Set(["rest","ankle","walking","exercised","pivot","crossing","down-under","upstanding"]);
const predecessorCore = new Set([
  "alcove","sitting","seat","horn","tunnel","cross","crossing","table","footings","pedal","pan","valve",
  "lockings","mixing","needle","bobbin","bug","gauge","camera","projectioning","eye","glass","diorama","contraption",
]);

const course = [
  {id:"originating", title:"Originating PITTONING", card:"originating", tuple:"ZERO and ONE · conjoint Approach",
    line:"The originating FROM HERE and TOWARD stand registered together."},
  {id:"cup", title:"Traversaling Cup", card:"cup", tuple:"ONE · seated support and directed Bearing",
    line:"Regard the Cup, Collar and Cushioning from the retained seated purchase."},
  {id:"knee", title:"Resting knee and operative foot", card:"resting-knee", tuple:null,
    line:"The retained bend and upper leg remain independently appreciable as the ankle and foot Pivot."},
  {id:"here", title:"HERE Square", card:"here-wedging", tuple:"TWO · across, with the separately registered HERE Square",
    line:"The HERE WEDGING and Groundward Supporting office remain alike in each Regard."},
  {id:"needle", title:"Needle purchase", card:"needle", tuple:"TWO toward THREE · central Projectioning and issuing",
    line:"Inspect the Needle’s own locality and the receiving complementary eighth."},
  {id:"footing", title:"Little ROUNDING Footing", card:"footings", tuple:"THREE and FOUR · orientation and next purchase",
    line:"The Footing keeps its antecedent and conveys its particular support."},
  {id:"crossing", title:"Projectioning CROSSING", card:"crossing", tuple:"THREE · Projectioning Crossing and En-Voluming",
    line:"Follow the same material from UPON the CROSS to the held DOWN UNDER Standing."},
  {id:"pedal", title:"Pedal and Valve", card:"pedal", tuple:"THREE–FOUR · contact before the SEAM and the next purchase",
    line:"Regard the appointed contact and the particular Valve consequence independently of the refused native Ribbon."},
  {id:"gallery", title:"Gallery and reciprocal Regarding", card:"gallery-door", tuple:"EIGHT and NINE · inherited shell and Regarding",
    line:"The succeeding FLOORING and Door retain the originating bearing and the reciprocal Regarding."},
];

const refs = Object.freeze({
  tuple: {revision:inheritedRevision, path:"priv/tuple/canonical_tuple_positions.md"},
  segmentationings: {revision:inheritedRevision, path:"docs/architecture/inspectioning/machine-atlas/second/segmentationings.md"},
  rail: {revision:rail.revision, path:"docs/architecture/inspectioning/machine-atlas/third/rail-source.json"},
  working: {revision:inheritedRevision, path:atlas + "fifteenth-toy-box.md"},
});
const cite = (name,fragment) => ({revision:inheritedRevision,path:atlas + name,fragment});

const finite = value => Array.isArray(value) && value.length === 3 && value.every(Number.isFinite);
const add = (a,b) => a.map((value,i) => value + b[i]);
const mul = (point,n) => point.map(value => value * n);
const dot = (a,b) => a.reduce((sum,value,i) => sum + value * b[i],0);
const stable = point => Object.freeze([...point]);
const distance = (a,b) => Math.hypot(...a.map((value,i) => value - b[i]));
const sourceFor = reference => reference?.path ? reference : refs.working;
function nativeCitation(reference) {
  if (!reference) return null;
  const source = new URL(reference,"https://source.invalid/" + atlas);
  if (source.hostname !== "source.invalid") return null;
  return {revision:inheritedRevision,path:source.pathname.slice(1),fragment:source.hash.slice(1) || null};
}

const supplemental = [
  {id:"originating", office:"pitton", thing:"sacral", title:"Originating sacral PITTONING", part:"originating", axis:[0,0,1]},
  {id:"human", office:"seat", thing:"human", title:"THIS ONE CONSTITUTIONING HUMAN FROM HERE", part:"human", axis:[0,0,1]},
  {id:"groundward", office:"ground", thing:"groundward-zero", title:"GROUNDING EN-STANDING-MENTING", part:"ground", axis:[0,0,1], action:"ground"},
  {id:"rp-computer", office:"tc", thing:"rp-computer", title:"Real Pretend Terrestrial Computer"},
  {id:"folders", office:"tc", thing:"groundward-file", title:"Groundward Folder File and File File", action:"ground"},
  {id:"collar", office:"inkwell", thing:"collar", title:"Collar", part:"collar"},
  {id:"cushioning", office:"cushion", thing:"seat-contact", title:"Cushioning", part:"cushioning", axis:[0,0,1]},
  {id:"hip-placementings", office:"pitton", thing:"hips", title:"HIP Placementings", part:"hips"},
  {id:"upper-leg", office:"rest", thing:"resting-upper-leg", title:"Retained upper leg", part:"upper-leg"},
  {id:"resting-knee", office:"rest", thing:"resting-knee", title:"Resting knee", part:"resting-knee"},
  {id:"ankle", office:"shoe", thing:"ankle", title:"Ankle joint", part:"ankle"},
  {id:"foot-purchase", office:"shoe", thing:"groundward-foot", title:"Foot purchase", part:"foot-purchase"},
  {id:"here-wedging", office:"here", thing:"here-square", title:"HERE Square · signed WEDGING", part:"here", axis:[0,-1,1]},
  {id:"groundward-contact", office:"shoe", thing:"groundward-contact", title:"Groundward contact", part:"contact"},
  {id:"gallery-door", office:"gate", thing:"gallery-door", title:"Gallery Door · signed approach", part:"gallery-door"},
  {id:"back-plane", office:"surfacing", thing:"fourteenth:back-plane", title:"Back Plane", part:"back-plane", axis:[0,0,1]},
  {id:"light-ray", office:"reg-square", thing:"light-ray", title:"Accompanying Ray of Light", part:"light"},
  {id:"snail-eye", office:"snail", thing:"snail-eye", title:"Snail House Camera Eye", part:"snail-eye"},
  {id:"pretend-projectioner", office:"up", thing:"pretend-pretend-projectioning", title:"Pretend Projectioning-er", part:"pretend-projectioner"},
  {id:"rail-line", office:"spindle", thing:"rail", title:"RAIL LINE", part:"rail"},
  {id:"caterpillar", office:"tube", thing:"tube", title:"Caterpillar Tunnel"},
];

const composedParts = {
  pedal:"restep-pedal", cross:"projectioning-cross", crossing:"projectioning-crossing", pan:"seat-pan",
  table:"table", footings:"rounding-footing", camera:"table-camera", eye:"human-regarding-ray",
  valve:"groundward-selectioning-valve",
};
const originatingParts = {cup:"cup",needle:"needle",floor:"gallery-floor"};

function nativePaths(record) {
  return record?.paths?.length ? record.paths : record?.anchor ? [[record.anchor]] : [];
}

function asPaths(model, id) {
  if (!id || !model) return [];
  const record = model.paths?.find(path => path.id === id || path.key === id);
  return Array.isArray(record?.paths) ? record.paths : [];
}

function freezePaths(paths) {
  return Object.freeze(paths.filter(path => path?.length && path.every(finite)).map(
    path => Object.freeze(path.map(stable))
  ));
}

function registerCard(station, atRest, supplementalRecord = null) {
  const antecedents = inherited.directedRelationRecords.filter(edge => edge.toward === station.thing);
  return Object.freeze({
    id:station.id, station, thing:station.thing, origin:stable(station.datum),
    source:sourceFor(station.source), atRest:freezePaths(atRest), permission:"regarding-only",
    label:station.label, office:supplementalRecord?.office ?? station.inheritedOffice,
    operativePart:composedParts[station.id] ?? null,
    originatingPart:supplementalRecord?.part ?? originatingParts[station.id] ?? null,
    action:supplementalRecord?.action ?? null,
    scope:supplementalRecord?.scope ?? null,
    exterior:course.find(row => row.card === station.id)?.id ?? null,
    antecedents:Object.freeze(antecedents), consequences:Object.freeze([...(station.links ?? [])]),
  });
}

function lookupOriginating(originating, part) {
  if (!originating || !part) return null;
  const {anchors, body, gallery, optics, walking} = originating;
  const left = body.legs.left;
  const right = body.legs.right;
  if (part === "back-plane") {
    const receiver = body.backPlane.exercised.prospective ?? body.backPlane.exercised.constituted;
    return {
      point:originating.aperture.center, paths:receiver ? [receiver.outline] : [],
      source:cite("fourteenth-geometry.md"),
      scope:receiver ? "Appointed Table-side Back Plane from the signed material WEDGING." :
        "Issuing center retains the resting card. The receiving Back Plane awaits a material WEDGING.",
    };
  }
  const partSources = {
    originating:["sacral","originating-pittoning"], cup:["cup","traversaling-cup"],
    "resting-knee":["knee","resting-knee-foot"], here:["here","here-square"],
    needle:["needle","needle-purchase"],
  };
  const mapped = partSources[part];
  if (mapped) {
    const [anchor,id] = mapped;
    const model = originating.stations.find(station => station.id === id);
    const file = anchor === "sacral" || anchor === "knee" ? "fountain-geometry-sources.json" :
      anchor === "here" ? "fourteenth-geometry-authority.json" : "composition.json";
    return {point:anchors[anchor],paths:model.paths,source:cite(file)};
  }
  const parts = {
    human:[anchors.eye,[[anchors.eye,anchors.sacral]],"fountain-geometry-sources.json"],
    ground:[anchors.ground,[[anchors.zero,anchors.ground,anchors.one]],"fountain-geometry-sources.json"],
    collar:[anchors.collar,body.collar.paths,"composition.json"],
    cushioning:[anchors.cushion,[body.cushioning.hips],"fountain-geometry-sources.json"],
    hips:[anchors.hip,[[left.hip,right.hip]],"fountain-geometry-sources.json"],
    "upper-leg":[anchors.hip,[[left.hip,left.knee],[right.hip,right.knee]],"fountain-geometry-sources.json"],
    ankle:[anchors.ankle,[[left.knee,left.ankle,left.activeToe]],"fountain-geometry-sources.json"],
    "foot-purchase":[anchors.foot,[[left.ankle,left.activeToe],walking.padFootprint],"fountain-geometry-sources.json"],
    contact:[anchors.nativeFloor,[[walking.pad],walking.padFootprint],"fourteenth-geometry-authority.json"],
    "gallery-door":[anchors.door,gallery.nativeDoor.paths,"composition.json"],
    "gallery-floor":[anchors.gallery,gallery.nativeFloor.paths,"composition.json"],
    light:[anchors.light,[[optics.light.from,optics.light.toward]],"fountain-geometry-sources.json"],
    "snail-eye":[optics.snail.point,[[optics.snail.point]],"composition.json"],
    "pretend-projectioner":[optics.pretend.point,[[optics.pretend.point]],"composition.json"],
  };
  const value = parts[part];
  if (!value) return null;
  const [point,paths,file] = value;
  return {point,paths,source:cite(file)};
}

function horizontalShadow(bounds, from, direction) {
  // A horizontal signed ray meets positive X or Z support of the exact source AABB.
  const hits = [0,2].filter(i => Math.abs(direction[i]) > epsilon).map(axis => {
    const face = direction[axis] > 0 ? bounds.high[axis] : bounds.low[axis];
    return {axis, span:(face - from[axis]) / direction[axis], face};
  }).filter(hit => hit.span > 0);
  hits.sort((a,b) => a.span - b.span);
  const hit = hits[0];
  if (!hit) return null;
  const point = from.map((value,i) => i === hit.axis ? hit.face : value + direction[i] * hit.span);
  const normal = point.map((_,i) => i === hit.axis ? Math.sign(direction[i]) : 0);
  const tangentAxis = hit.axis === 0 ? 2 : 0;
  const room = Math.min(point[tangentAxis] - bounds.low[tangentAxis], bounds.high[tangentAxis] - point[tangentAxis]);
  const halfWidth = Math.min(room, .22);
  const lowRise = Math.max(-.18,bounds.low[1]-point[1]);
  const highRise = Math.min(.18,bounds.high[1]-point[1]);
  const tangent = point.map((_,i) => i === tangentAxis ? normal[hit.axis] * (hit.axis === 0 ? 1 : -1) : 0);
  const corners = [[-1,lowRise],[1,lowRise],[1,highRise],[-1,highRise]].map(([u,v]) =>
    add(add(point, mul(tangent, u * halfWidth)), [0, v, 0]));
  return Object.freeze({
    center:stable(point), normal:stable(normal), tangent:stable(tangent), corners:freezePaths([corners])[0],
    axis:hit.axis, halfWidth, rise:Object.freeze([lowRise,highRise]),
  });
}

function signedStand(spec, card, index) {
  const height = Math.max(innerBounds.low[1], Math.min(card.origin[1],innerBounds.high[1]));
  const origin = [fixedOrigin[0], height, fixedOrigin[2]];
  const direction = [card.station.bearing[0], 0, -card.station.bearing[1]];
  const outer = horizontalShadow(legacyAuthority.enclosure, origin, direction);
  const inner = horizontalShadow(innerBounds, origin, direction);
  if (!outer || !inner || Math.min(outer.halfWidth, inner.halfWidth) <= epsilon) return null;
  const nearestRail = rail.samples.reduce((nearest, sample) =>
    distance(sample.point, card.origin) < distance(nearest.point, card.origin) ? sample : nearest);
  return Object.freeze({
    ...spec, index, card:card.id, from:index ? course[index - 1].id : "FROM HERE",
    toward:course[index + 1]?.id ?? "FROM HERE",
    origin:stable(fixedOrigin), address:`EIGHT/exterior/${spec.id}`, source:card.source, authority:"regarding-only",
    geometry:Object.freeze({inner, outer, normal:outer.normal, bearing:stable(direction), section:stable(origin)}),
    station:card.station.address, marker:card.station.square,
    inscription:Object.freeze({
      outReading:card.station.office, inStringing:card.action === "ground" ? "Existing Groundward gate" : null,
      wedge:spec.id === "here" ? "Appointed HERE WEDGING" : null,
      passage:"Signed comparison along the RAIL LINE; an occupied or installed passage remains YELLOW.",
    }),
    railEvidence:Object.freeze({sample:nearestRail.id, point:stable(nearestRail.point),
      revision:rail.revision, scope:"Nearest inherited Rail sample for comparison; occupied mounting unqualified."}),
    previous:course[index - 1]?.id ?? null, next:course[index + 1]?.id ?? null,
  });
}

export function assembleSixteenthOffices(nativeThings, {contraption = null, originating = null} = {}) {
  const toy = createFifteenthToyBox(nativeThings, contraption);
  const native = new Map(nativeThings.map(record => [record.id, record]));
  const offices = new Map(inherited.toyBoxOfficeRecords.map(record => [record.id, record]));
  const cards = toy.stations.map(station => {
    const permitted = asPaths(contraption, composedParts[station.id]);
    const carried = lookupOriginating(originating, originatingParts[station.id])?.paths;
    const observed = nativePaths(native.get(station.thing));
    return registerCard(station, permitted.length ? permitted : carried?.length ? carried :
      observed.length ? observed : [[station.datum]]);
  });
  for (const extra of supplemental) {
    const record = native.get(extra.thing);
    const part = lookupOriginating(originating, extra.part);
    const point = part?.point ?? part?.origin ?? part?.datum ?? record?.frame?.origin ?? record?.anchor;
    const carrier = layToyBoxCarrier(point, extra.axis);
    if (!carrier || !offices.has(extra.office)) continue;
    const office = offices.get(extra.office);
    const source = sourceFor(part?.source ?? nativeCitation(record?.source) ??
      (office.source?.file ? {...office.source,path:office.source.file} : null));
    const station = Object.freeze({
      id:extra.id, inheritedOffice:extra.office, address:`toy-box/rail/${extra.id}/${extra.thing}`,
      thing:extra.thing, label:extra.title, office:office.whatFor, source, datum:stable(point), links:[],
      kind:"working", ...carrier,
    });
    cards.push(registerCard(station, part?.paths ?? (record ? nativePaths(record) : [[point]]),
      {...extra,scope:part?.scope}));
  }
  const byCard = new Map(cards.map(card => [card.id,card]));
  const stands = course.map((spec,index) =>
    byCard.has(spec.card) ? signedStand(spec,byCard.get(spec.card),index) : null).filter(Boolean);
  const byStand = new Map(stands.map(stand => [stand.id,stand]));
  const partial = new Set(cards.map(card => card.office));
  const sourceOnly = toy.offices.filter(office => !partial.has(office.id));
  const accounts = toy.offices.map(office => {
    const furnished = cards.filter(card => card.office === office.id);
    return Object.freeze({
      id:office.id, source:office.source, carrier:furnished.length > 0,
      workingCards:Object.freeze(furnished.map(card => card.id)),
      exercisedOperationing:"See the separately authorized operative witness",
    });
  });

  function navigate(fromID, toID, direction, expectedOrigin) {
    const from = byStand.get(fromID);
    const to = byStand.get(toID);
    if (!from || !to || !finite(expectedOrigin) || distance(expectedOrigin,fixedOrigin) > epsilon ||
        from[direction === towardNine ? "next" : direction === towardZero ? "previous" : "invalid"] !== to.id) {
      return {ok:false, authority:"regarding-only", reason:"The exterior witness requires the retained purchase and its actual adjoining Stationing."};
    }
    return {ok:true, stand:to, origin:from.origin, direction, authority:"regarding-only"};
  }

  function read({card, address, posture = "rest", contraption:active = null, originating:live = null}) {
    const registered = byCard.get(card);
    if (!registered || registered.station.address !== address || !postures.has(posture) ||
        (active && active.revision !== FIFTEENTH_CONTRAPTION_REVISION) ||
        (live && (live.revision !== approach.revision ||
          ["zero","one","ground","seat","sacral"].some(key => !finite(live.origin?.[key]) ||
            distance(live.origin[key],approach[key]) > epsilon)))) {
      return {ok:false, authority:"regarding-only", reason:"The card requires its registered address and exact source Standing."};
    }
    const part = lookupOriginating(live,registered.originatingPart);
    const changed = part?.paths ?? asPaths(active,registered.operativePart);
    const current = freezePaths(changed.length ? changed : registered.atRest);
    const closure = active?.valve && (card === "valve" || card === "pedal") ?
      {closed:active.valve.closed, contact:active.pedal?.contact ?? false} : null;
    const comparison = live?.walking && (card === "valve" || card === "pedal") ? {
      contact:live.walking.seatPan.contact, groundContact:live.walking.contact.contact,
      nativeRefusal:live.walking.nativeRefusal,
    } : null;
    return Object.freeze({
      ok:true, card:registered, posture, current, source:registered.source, origin:registered.origin,
      authority:"regarding-only", scope:part?.scope ?? registered.scope, state:closure && Object.freeze(closure),
      comparison:comparison && Object.freeze(comparison),
    });
  }

  const directional = {towardNine,towardZero};
  const predecessor = Object.freeze({
    stationCount:toy.stations.length, localizedOffices:toy.offices.length-toy.unfurnished.length,
    sourceOnly:toy.unfurnished.length, coreCount:toy.stations.filter(station => predecessorCore.has(station.id)).length,
  });
  return {offices:toy.offices,cards,sourceOnly,stands,byCard,byStand,accounts,navigate,read,refs,directional,predecessor};
}
