import inherited from "./architectural-accounting/architectural-inheritance-ledger.json" with { type: "json" };
import authority from "./fourteenth-geometry-authority.json" with { type: "json" };

const seat = authority.landing.seat;
const ground = authority.landing.center;
const table = authority.table.center;
const vector = (from, toward) => toward.map((value, index) => value - from[index]);

const appointed = new Map([
  ["AR-03", {
    source: table, receiver: table.map((point, axis) => point + (axis === 1 ? 3 : 0)),
    steady: "Table THREE datum", alongside: "invariant Table Camera",
    medium: "THREE along the retained UP bearing", test: "Table datum + 3Y; top skin cannot substitute the datum",
  }],
  ["AR-07", {
    source: table, receiver: table.map((point, axis) => point + (axis === 1 ? 1 : 0)),
    steady: "Table THREE datum", alongside: "COB's UP ONE purchase",
    medium: "UP ONE in the signed Table chart", test: "Independent Table and COB anchors",
  }],
  ["AR-13", {
    source: ground, receiver: seat,
    steady: "HERE TOP FACE", alongside: "fixed Traversaling Seat",
    medium: "seated UP ONE through the same Landinging",
    test: "Ground to Seat = [0,1,0]; displaced World ZERO refuses",
  }],
  ["AR-23", {
    source: authority.barring.from, receiver: authority.seam.center,
    steady: "native 2.40 transverse bar", alongside: "independent constitutional FOUR SEAM",
    medium: "shared monitor chart; opening explicitly addressed toward the Camera Eye",
    test: "Native bar cannot be exchanged with the FOUR Ribbon SEAM",
  }],
  ["A-25", {
    source: ground, receiver: ground,
    steady: "THIS ONE STANDINGING LANDINGING", alongside: "HERE Square and this piece of Time",
    medium: "shared registered center and signed from-bearing",
    test: "Keep HERE and NEXT identities and distinguish this Time from next Time",
  }],
  ["A-26", {
    source: ground, receiver: ground,
    steady: "retained Landinging", alongside: "independent NEXT direction and next Time",
    medium: "proper signed −90° about X through the appointed center",
    test: "Reverse rotation and reflected material are refused",
  }],
]);

function authorityOf(record) {
  const cited = record.authoritativeSources.sourceKeys.map(key => inherited.sources[key]).filter(Boolean);
  const pinned = record.authoritativeSources.pinned ?? cited[0];
  return pinned ? { revision: pinned.revision, path: pinned.file, fragment: pinned.fragment, cited } : null;
}

const dot = (a, b) => a.reduce((value, point, index) => value + point * b[index], 0);

function signedFrame(reference) {
  const { datum, basis } = reference;
  if (datum?.length !== 3 || !datum.every(Number.isFinite) || basis?.length !== 3 ||
      !basis.every(row => row.length === 3 && row.every(Number.isFinite))) return false;
  if (!basis.every((a, i) =>
    basis.every((b, j) => Math.abs(dot(a, b) - Number(i === j)) < 1e-7))) return false;
  const [[a, b, c], [d, e, f], [g, h, i]] = basis;
  return Math.abs(a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g) - 1) < 1e-7;
}

/** Compare independently registered native bases. The address comparison does
 * not by itself supply a mount, material transfer, or supported occupation. */
export function compareRegisteredFrames(from, toward) {
  if (!signedFrame(from) || !signedFrame(toward)) return null;
  const delta = vector(toward.datum, from.datum);
  return {
    forward: {
      basis: toward.basis.map(receiver => from.basis.map(source => dot(source, receiver))),
      offset: toward.basis.map(axis => dot(axis, delta)),
    },
    inverse: {
      basis: from.basis.map(source => toward.basis.map(receiver => dot(receiver, source))),
      offset: from.basis.map(axis => -dot(axis, delta)),
    },
    scope: "Native address comparison. The appointed operation and finite support are independent.",
  };
}

function referenceOf(record, native) {
  const registered = record.currentAtlasRepresentation;
  return {
    datum: registered?.signedFrame?.origin ?? native?.frame?.origin ?? native?.anchor ??
      (Array.isArray(record.establishedLocalityBearing) ? record.establishedLocalityBearing : null),
    basis: registered?.signedFrame?.axes ?? native?.frame?.axes ?? null,
    form: record.geometricalForm,
    dimensions: record.appointedDimensions,
  };
}

/** All retained Thing IDs have a readback. A directed edge acquires a situated purchase only
 * from its native signed support; no neighboring entry supplies an invented correspondence. */
export function fourteenthAccount(nativeThings) {
  const native = new Map(nativeThings.map(thing => [thing.id, thing]));
  const registered = new Map(inherited.thingRecords.map(record => [record.thingKey, record]));

  const relations = inherited.directedRelationRecords.map(relation => {
    const from = registered.get(relation.from);
    const toward = registered.get(relation.toward);
    const actual = appointed.get(relation.id);
    const source = referenceOf(from, native.get(relation.from));
    const receiver = referenceOf(toward, native.get(relation.toward));
    return {
      id: relation.id,
      from: relation.from,
      toward: relation.toward,
      office: relation.directedOffice,
      source,
      receiver,
      signedComparison: compareRegisteredFrames(source, receiver),
      authority: relation.sourceKeys?.map(key => inherited.sources[key]).filter(Boolean) ??
        [relation.source].filter(Boolean),
      invariant: relation.invariant,
      particular: relation.permittedParticular,
      inheritedSupport: relation.dimensionalAndSignedCorrespondence,
      shoe: actual ? {
        steady: actual.steady,
        alongside: actual.alongside,
        medium: actual.medium,
        source: actual.source,
        receiver: actual.receiver,
        difference: vector(actual.source, actual.receiver),
      } : null,
      consequence: actual?.test ?? relation.finding,
      conformity: {
        appointment: actual ? "established by the Fourteenth" : "inherited in exact source scope",
        mathematics: actual ? "signed local comparison" : relation.dimensionalAndSignedCorrespondence,
        implementation: actual ? "composed reference available for independent test" : "current ordinary conformity not established",
        support: relation.finding,
        authority: "Regarding or scoped PRETEND; consequential passage and physical receipt independently held",
      },
    };
  });

  const things = inherited.thingRecords.map(record => {
    const thing = record.thingKey;
    const following = relations.filter(relation => relation.from === thing);
    const returning = relations.filter(relation => relation.toward === thing);
    return {
      id: record.id,
      thing,
      canonical: record.canonicalInscriptioning,
      address: record.currentAtlasRepresentation?.address ?? `atlas:thing/${thing}`,
      source: authorityOf(record),
      locality: referenceOf(record, native.get(thing)).datum,
      frame: referenceOf(record, native.get(thing)).basis,
      constitutionalOffice: record.constitutionalOffice.scopedOffice,
      whatFor: record.whatFor,
      invariantOrParticular: record.priorNamesFormsAndOffices.inheritedScope?.invariantOrParticular,
      following,
      returning,
      groundward: [...following, ...returning].filter(
        relation => /groundward|grounding|stage-apron/.test(`${relation.from} ${relation.toward}`)
      ),
      wedge: [...following, ...returning].filter(
        relation => /wedging|rooming|pocketing/.test(`${relation.from} ${relation.toward}`)
      ),
      disposition: record.disposition,
    };
  });

  return {things, relations, toyBoxOffices: inherited.toyBoxOfficeRecords.length};
}
