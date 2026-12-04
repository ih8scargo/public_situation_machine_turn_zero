import inherited from "./architectural-accounting/architectural-inheritance-ledger.json" with {type: "json"};
import authority from "./fourteenth-geometry-authority.json" with {type: "json"};
import gauge from "./fourteenth-gauge-office.json" with {type: "json"};
import contraptionAuthority from "./fifteenth-contraption-authority.json" with {type: "json"};

const fourteenth = "6eb74a59378fd2825b587472545d052ab903669f";
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const constitution = "docs/architecture/constitutional-operationings/";
const giraffe = "giraffe/video-one/GIRAFFE-VIDEO-ONE.md";
const origin = authority.landing.center;
const circleRadius = authority.controls.cornerRadius / authority.controls.cornerHalfSide;
const discRadius = .052;
const centreRadius = circleRadius - discRadius * 1.25;
const epsilon = 1e-9;
const offices = Object.freeze(inherited.toyBoxOfficeRecords.map(Object.freeze));
const pedalPurchase = [
  contraptionAuthority.pedal.shoeAnkle[0],
  contraptionAuthority.pan.high[1],
  authority.landing.seat[2],
];
const signedDatum = {
  pedal: {id: contraptionAuthority.pedal.id, point: pedalPurchase},
  valve: {id: contraptionAuthority.valve.id, point: pedalPurchase},
  cross: {id: contraptionAuthority.cross.id, point: contraptionAuthority.table.surface},
  crossing: {id: contraptionAuthority.crossing.id, point: contraptionAuthority.table.surface},
};

const finitePoint = point => Array.isArray(point) && point.length === 3 && point.every(Number.isFinite);
const cite = (path, fragment) => ({revision: fourteenth, path, fragment});
const citation = source => source ? {
  revision: source.revision, path: source.path ?? source.file, fragment: source.fragment ?? null,
} : null;

const prepared = [
  {
    id: "alcove", thing: "stage-apron", label: "THIS ONE SOME SUCH QUIET ALCOVE",
    office: "The prepared provision and its optional HERE inspection.",
    source: cite(giraffe, "L2330-L2375"), kind: "story", links: ["sitting", "seat"],
    lines: ["THE GENERAL OFFICES OF THE APPLIANCE HERE STAND PROVISIONING THIS ONE SOME QUIET ALCOVE FOR THIS ONE CONSTITUTIONING HUMAN.",
      "HERE YOU MAY SIT WITHIN RESTFULLYINGINGLYMENT."],
  },
  {
    id: "sitting", inheritedOffice: "alcove", thing: "seat", atAxis: [0, 0, 1],
    label: "THE SITTINGING-IN ROOM", source: cite(giraffe, "L2824-L2875"),
    office: "The Human sits WITH their Situationing FROM HERE at the Traversaling Seat.",
    kind: "story", links: ["alcove", "seat"],
    lines: ["WHAT ARE YOU SITTING WITH WITHIN YOUR SITUATIONING FROM HERE?"],
  },
  {id: "seat", thing: "seat", atAxis: [0, 0, 1], links: ["sitting", "pedal", "pan"]},
  {
    id: "horn", inheritedOffice: "ring", thing: "stage-apron", label: "This One Big Bicycle Horn Honking-Looking Thing",
    source: cite("giraffe/affordmentings - traversaling craft", "L8-L14"),
    office: "Honking furnishes the prepared PUFFING toward Standing WITHIN.",
    kind: "story", links: ["tunnel", "alcove"],
    lines: ["‘PUFF!’ in giant cartoon letters for its sign."],
  },
  {
    id: "tunnel", inheritedOffice: "ring", thing: "tube",
    label: "THIS ONE TRULY BORINGINGING PUFFINGINGING TUNNELING THING",
    source: cite(constitution + "inscriptionings.md", "L11-L17"),
    office: "The prepared PUFFING aperture relates toward particular Tunneling. The POOFING Needle retains its separate office.",
    kind: "story", links: ["horn", "mixing"],
  },
  {
    id: "cross", thing: signedDatum.cross.id, composed: "cross", label: "TWO by TWO Projectioning CROSS",
    kind: "contraption", links: ["crossing", "table", "pedal"],
    lines: ["Stand UPON the Table plane at the appointed central purchase."],
  },
  {
    id: "crossing", thing: signedDatum.crossing.id, composed: "crossing", label: "Projectioning CROSSING",
    kind: "contraption", links: ["cross", "footings", "camera", "pedal"],
    lines: ["The same material stands DOWN THROUGH and FROM DOWN UNDER FOR Projectioning."],
  },
  {id: "table", thing: "table", kind: "contraption", links: ["cross", "camera", "gauge"]},
  {
    id: "footings", thing: "standing-footing-1", links: ["pedal", "crossing", "bug"],
    kind: "contraption", lines: ["Preserve the eighth-TURN interval and accounted support during the stepping correspondence."],
  },
  {
    id: "pedal", thing: signedDatum.pedal.id, composed: "pedal", label: "RE-STEP pedal", kind: "contraption",
    links: ["contraption", "cross", "crossing", "table", "camera", "footings", "pan", "valve", "gauge"],
    office: "Regard the signed movement through the Little ROUNDING Footing to the appointed finite Pan contact.",
    lines: ["The COB steps through the particular Little ROUNDING Footing FOR Projectioning.",
      "When the appointed pedal makes its Seat Pan contact, the Valve closes."],
  },
  {
    id: "pan", inheritedOffice: "valve", thing: "pan", label: "Seat Pan", kind: "contraption",
    office: "The Pan supports the seated Human and receives the appointed pedal.",
    source: cite(atlas + "fourteenth-geometry.md", "where-the-machine-furnished-a-refusal"),
    links: ["seat", "pedal", "valve"],
    lines: ["Native Ribbon station 24 retains its signed −0.15 extent refusal at (3.18, 1.04, −3.02)."],
  },
  {
    id: "valve", thing: signedDatum.valve.id, composed: "valve", label: "Groundward Selectioning Valve",
    links: ["pedal", "pan", "lockings", "mixing"], kind: "contraption",
    lines: ["The lawful pedal contact furnishes closure. The LOCKINGS and their separate authority remain inspectable."],
  },
  {
    id: "lockings", inheritedOffice: "valve", thing: "mixing", label: "LOCKINGS",
    kind: "groundward", links: ["valve", "mixing"],
    source: cite(constitution + "thirteenth-constitutional-succession.md", "L5-L19"),
    office: "Incoming and succeeding Mixing Region offices retain their own permissions.",
  },
  {
    id: "mixing", inheritedOffice: "membrane", thing: "mixing", label: "Mixing Region",
    source: cite(constitution + "round-thirteen-appointmenting.txt", "L345-L371"),
    kind: "groundward", links: ["lockings", "valve", "tunnel"],
    office: "Retain eligible material in the Mixing Region through its separately addressed closures.",
  },
  {id: "needle", thing: "needle", links: ["bobbin", "crossing"]},
  {
    id: "bobbin", inheritedOffice: "cob", thing: "cob",
    label: "THIS ONE NEVER-ENDING BOBBINING STRINGING THING",
    source: cite(constitution + "round-nine-appointmenting.txt", "L545-L557"),
    links: ["needle", "crossing", "footings"],
    office: "THIS ONE NEVER-ENDING BOBBINING STRINGING THING IS THE COB.",
  },
  {
    id: "bug", thing: "standing-footing-1", label: "Little ROUNDING Footings Lanterning Bug", links: ["footings", "gauge"],
    source: cite(constitution + "round-seven-appointmenting.txt", "L708-L716"),
    office: "Regards the separately appointed Lanterning office through its associated Footing.",
  },
  {
    id: "gauge", thing: gauge.thing, explicitDatum: gauge.returnSection.fromThere,
    label: gauge.canonicalInscriptioning, kind: "gauge", office: gauge.sourceOffice,
    cubicalOffice: gauge.rail.cubicalOffice, source: cite(atlas + "fourteenth-gauge-office.json"),
    links: ["footings", "camera", "pedal"],
    lines: [gauge.rail.noticingMenting, "Keep SIX as the independent Reliable Reference Arc."],
  },
  {
    id: "camera", inheritedOffice: "ceiling", thing: "table-camera", label: "Invariant Table Camera",
    kind: "contraption", links: ["crossing", "table", "projectioning", "eye", "glass", "gauge"],
    source: cite("docs/architecture/inspectioning/machine-atlas/third/ninth-perch-seam-and-table.md"),
    office: "The Camera remains THREE extents UP from the registered Table datum while the COB steps DOWN.",
  },
  {
    id: "projectioning", inheritedOffice: "up", thing: "main-projection", label: "Main Projectioning-er",
    links: ["camera", "eye", "glass", "crossing"], kind: "contraption",
    office: "Its optical office is distinct from the seated Human's Regarding and independent illumination.",
  },
  {
    id: "eye", inheritedOffice: "reg-square", thing: "eye", atAxis: [0, 0, 1],
    label: "Human Eye and Ray FOR Regarding", links: ["camera", "glass", "projectioning"],
  },
  {id: "glass", thing: "glass", label: "Looking THROUGHING THROUGHING Glass", links: ["camera", "eye"]},
  {
    id: "diorama", inheritedOffice: "ball", thing: "ball",
    label: "Diorama Regarding", links: ["contraption", "camera"], kind: "diorama",
    source: cite(atlas + "fourteenth-geometry.md", "ordered-composition"),
    office: "Change the Human Regarding while holding the Machine's native geometry fixed.",
  },
  {
    id: "contraption", thing: signedDatum.cross.id, composed: "cross", kind: "contraption",
    links: ["pedal", "crossing", "camera", "footings", "valve"],
    lines: ["AT REST → UPON → PIVOTING → DOWN THROUGH → FROM DOWN UNDER → elected UPSTANDING extent → Return."],
  },
];

function sameSource(a, b) {
  return a?.revision === b?.revision && a?.path === b?.path && a?.fragment === b?.fragment;
}

export function layToyBoxCarrier(datum, axis) {
  if (!finitePoint(datum)) return null;
  const x = datum[0] - origin[0];
  const y = origin[2] - datum[2];
  const radial = Math.hypot(x, y) <= epsilon && finitePoint(axis) ? [axis[0], -axis[2]] : [x, y];
  const length = Math.hypot(...radial);
  if (length <= epsilon) return null;
  const bearing = radial.map(value => value / length || 0);
  const max = Math.max(...bearing.map(Math.abs));
  return {
    bearing: Object.freeze(bearing),
    square: Object.freeze(bearing.map(value => value / max)),
    aperture: Object.freeze(bearing.map(value => value * centreRadius)),
    circleRadius,
    discRadius,
  };
}

const composedDatum = (contraption, key) => {
  if (!key) return null;
  if (key !== "cross") return signedDatum[key]?.point ?? null;
  const actual = contraption?.[key];
  return [actual?.datum, actual?.origin, actual?.center, signedDatum[key]?.point].find(finitePoint) ?? null;
};

function correspondence(office, selected, things, contraption) {
  const thing = selected.thing ?? office.declaredAtlasAddress?.split("/").at(-1);
  if (!thing) return null;
  const native = things.get(thing);
  const datum = selected.explicitDatum ?? composedDatum(contraption, selected.composed) ??
    native?.frame?.origin ?? native?.anchor;
  const geometry = layToyBoxCarrier(datum, selected.atAxis);
  if (!geometry) return null;
  const source = selected.source ?? citation(office.source);
  if (!source?.revision || !source.path) return null;
  return Object.freeze({
    id: selected.id ?? office.id,
    inheritedOffice: office.id,
    address: `toy-box/rail/${selected.id ?? office.id}/${thing}`,
    thing,
    label: selected.label ?? office.canonicalInscriptioning,
    office: selected.office ?? office.whatFor,
    authority: "regarding-only",
    signedSource: selected.composed ?
      `fifteenth-contraption-authority.json#/${selected.composed}` : native?.source ?? source,
    signedBasis: native?.frame?.axes ?? (selected.composed === "cross" || selected.composed === "crossing" ?
      contraptionAuthority.table.basis : null),
    signedTravel: selected.composed === "pedal" ? contraptionAuthority.pedal.bearing : null,
    source: Object.freeze(source),
    datum: Object.freeze([...datum]),
    cubical: datum.every((value, i) => value >= authority.enclosure.low[i] && value <= authority.enclosure.high[i]) ?
      authority.enclosure.id : null,
    cubicalOffice: selected.cubicalOffice ?? null,
    links: Object.freeze(selected.links ?? []),
    lines: Object.freeze(selected.lines ?? [office.constitutionalDirectionAndThrough]),
    kind: selected.kind ?? "thing",
    ...geometry,
  });
}

/** The source registry stays authoritative. These mounted Stationings are derived
 * read-only carriers referencing exact records and the presently composed witnesses. */
export function createFifteenthToyBox(nativeThings, contraption = null) {
  const things = new Map(nativeThings.map(thing => [thing.id, thing]));
  const inheritedOffices = new Map(offices.map(record => [record.id, record]));
  const preparedIds = new Set(prepared.map(record => record.id));
  const ordinary = offices.filter(record => !preparedIds.has(record.id));
  const stationings = [
    ...prepared.map(record => correspondence(inheritedOffices.get(record.inheritedOffice ?? record.id), record, things, contraption)),
    ...ordinary.map(office => correspondence(office, {}, things, contraption)),
  ].filter(Boolean);
  const byId = new Map(stationings.map(record => [record.id, record]));
  const refusal = reason => ({ok: false, reason, authority: "regarding-only"});

  function elect(id, expectedAddress) {
    const station = byId.get(id);
    if (!station || station.address !== expectedAddress) return refusal("Unregistered or substituted Toy Box Stationing.");
    return {
      ok: true, station, authority: "regarding-only",
      disc: Object.freeze({
        id: station.id,
        address: station.address,
        origin: station.datum,
        thing: station.thing,
        source: station.source,
        needle: "needle",
        carrier: station.aperture,
      }),
    };
  }

  function regard(elected) {
    const station = byId.get(elected?.disc?.id);
    if (!station || elected.disc.thing !== station.thing || !sameSource(elected.disc.source, station.source))
      return refusal("The disc must retain the same Thing and pinned source.");
    return elect(station.id, elected.disc.address);
  }

  function returnFrom(elected) {
    const checked = regard(elected);
    return checked.ok ?
      {ok: true, station: checked.station, square: checked.station.square, authority: "regarding-only"} : checked;
  }

  const given = new Set(stationings.map(station => station.inheritedOffice));
  return {
    offices, stations: Object.freeze(stationings), byId: new Map(byId), elect, regard, returnFrom,
    unfurnished: offices.filter(office => !given.has(office.id)),
  };
}
