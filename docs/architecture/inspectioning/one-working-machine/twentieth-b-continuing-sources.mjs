import assert from "node:assert/strict";
import {readFileSync, writeFileSync} from "node:fs";
import {composeSeventeenthSuccession} from "./seventeenth-succession.mjs";

const root = new URL("../../../../", import.meta.url);
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const read = path => JSON.parse(readFileSync(new URL(path, root), "utf8"));
const source = {
  revision: "ed6c050047802724769c963ee4d6b7b94095fac5",
  cards: "priv/grounding/twentieth/lawful-relationings.json",
  cardGeometry: "priv/grounding/twentieth/card-sources.json",
  inscription: "priv/grounding/eighteenth/civic-registration.json",
  rendering: "lib/public_situation_machine_turn_zero/architecture/card_motor.ex",
  planes: atlas + "seventeenth-e-evidence.json",
  finite: atlas + "seventeenth-f-ledger.json",
  optical: atlas + "seventeenth-succession.mjs",
  atlas: atlas + "composition.json"
};
const cards = read(source.cards);
const planes = read(source.planes);
const finite = read(source.finite);
const things = Object.fromEntries(read(source.atlas).things.map(thing => [thing.id, thing]));
const [ground, inclined, monitor, field] = cards.squares;
const subtract = (a, b) => a.map((value, i) => value - b[i]);
const norm = vector => Math.hypot(...vector);
const radians = Math.PI / 180;
const inclination = Math.atan2(inclined.v[2], inclined.v[1]) / radians;
const restore = point => subtract(point, cards.chart.table).map(
  (_value, i, offset) => cards.chart.native[i] +
    cards.chart.basis[i].reduce((sum, component, j) => sum + component * offset[j], 0)
);
const originalField = planes.planes.find(plane => plane.id === "constitutional:NEXT");
const fieldReturn = Math.max(...field.boundary.map((p, i) => norm(subtract(restore(p), originalField.boundary[i]))));

const hinge = finite.seam.hinge;
const receiver = finite.bridge.receiver;
const block = finite.bridge.mount.support;
const pan = finite.bridge.mount.nativePan;
const native = receiver.native.at(-1);
const one = receiver.comparative.at(-1);
const foot = cards.foot.coil;
const inscription = read(source.inscription).registration.inscription;
assert.equal(inscription.letters.length, 25);
assert.ok(inscription.letters.every(letter => letter.samples.every(sample => sample.edges.length === 2)));
const delta = subtract(one, native);
const footOffset = subtract(foot.contact, native);
const {point: needleIntersection, issuanceMiss: needleMiss} =
  composeSeventeenthSuccession().needle.hereHereIncidence;
const hingeDelta = subtract(hinge.from, hinge.oldHinge[0]);

const result = {
  source,
  bearing: {
    degrees: 25,
    axis: [0, -1, 0],
    orientation: "+25° about −Y in the drawing chart, +X toward +Z.",
    origin: inclined.center,
    reference: "Zero-yaw World +X / +Z drawing basis. View B retains its reciprocal parity.",
    office: "FOR THE CONVENIENCE OF THIS ONE CONSTITUTIONING HUMAN FROM HERE."
  },
  pivot: {
    sacral: cards.pivot, seat: cards.seat, seatStanding: "TWO",
    sacralFromSeat: subtract(cards.pivot, cards.seat),
    lower: {axis: [0, -1, 0], step: 90},
    upper: {axis: [1, 0, 0], step: 45}
  },
  wedging: {
    center: monitor.center,
    sacralToCenter: subtract(monitor.center, cards.pivot),
    chart: cards.chart,
    fieldReturn,
    needleIntersection,
    needleMiss,
    hingeDelta,
    nativeSeat: cards.seat,
    eye: things.eye.anchor,
    projector: things["main-projection"].anchor,
    inclination,
    inclinedBasis: [inclined.u, inclined.v, inclined.normal],
    groundToMonitor: subtract(monitor.center, ground.center),
    letterCages: inscription.letters.length
  },
  paths: {
    "sacral-and-center": [[cards.pivot, monitor.center]],
    "human-eye-ray": things["human-bearing"].paths,
    "at-rest-projection": things["main-projection"].paths,
    "at-rest-cage": things.cage.paths,
    "at-rest-cage-toward": things["cage-projection"].paths,
    "at-rest-curvature": [read(source.cardGeometry).bow.points],
    "reviewed-here-hinge": [[hinge.from, hinge.toward]],
    "native-transverse-seam": [hinge.oldHinge],
    "section-bearing-block": [[
      [block.pivot[0], block.low[1], block.pivot[2]], block.pivot
    ]]
  },
  foot: {
    native, one, delta, extent: norm(delta), contact: foot.contact,
    footOffset, centerDistance: norm(footOffset), station: foot.station, phase: foot.phase,
    frame: foot.parent, occupiedPan: pan
  },
  joints: [
    {id:"ground-optical", name:"Ground-to-Monitor optical mount", focus:monitor.center,
      geometry:["square-grounded-HERE","square-monitor-FOUR-projected-HERE"],
      office:"Carry the Groundward FOUR into the transverse Monitor reference.",
      things:"Originating HERE, Monitor FOUR, the Eye and the Projectioning Thing",
      appointment:"The 25° Regarding reads the already standing transverse Projectioning.",
      composed:"The two source FOURs retain ordered corners and the Ground-to-Monitor center displacement (0, +2.4, +2).",
      remaining:`YELLOW · survey the mounted apertures, incidence and optical calibration. The inherited Needle intersection [${needleIntersection.map(n => +n.toFixed(6)).join(", ")}] remains off the TWO center.`},
    {id:"hinge-glass", name:"HERE hinge to Glass", focus:hinge.center,
      geometry:["reviewed-here-hinge","native-transverse-seam","piece-glass"],
      office:"Retain the fixed Glass while the constitutional HERE affords a fold.",
      things:"Inclined HERE, its upper edge, transverse SEAM and Glass",
      appointment:"HERE and the Glass retain their references when Regarding changes.",
      composed:`The inherited +X hinge comparison uses ${hinge.degrees.toFixed(6)}° with exact inverse to source precision.`,
      remaining:`YELLOW · a finite hinge needs its seat and clearance on the Glass. The two source edges differ by ${hinge.oldMiss.toFixed(6)} extent.`},
    {id:"occupied-mount", name:"Common occupied mounting", focus:cards.pivot,
      geometry:["sacral-and-center","piece-upper","piece-lower","piece-seat","piece-pan"],
      office:"Give the two embodied pivotings a common origin and retain the occupied Seat.",
      things:"THIS ONE CONSTITUTIONING HUMAN, sacral PITTONING, Traversaling Seat and Pan",
      appointment:"The common sacral datum is the originating reference for both axes. The Seat continues at TWO.",
      composed:"Lower signed 90° and upper signed 45° PRETEND pivot independently around the one source datum.",
      remaining:"YELLOW · survey the loaded swept volumes and bearing faces throughout both motions. The native Pan refuses at station 24, −0.15 extent."},
    {id:"load-path", name:"Supported load path", focus:block.pivot,
      geometry:["section-bearing-block","piece-seat","piece-axle","piece-pan"],
      office:"Support the body and Seat through the axle and native Pan.",
      things:"Seat, square axle, Pan and the inherited PRETEND bearing block",
      appointment:"Reference continuity holds throughout the two embodied pivots.",
      composed:"The inherited comparison spans axle top 0.94 to Pan underside 1.04. It has its own office apart from the Footing interval.",
      remaining:"YELLOW · measure continuous loaded contact, reactions and occupied clearance. The .10 bearing-block witness supplies comparison geometry."},
    {id:"field-side", name:"Field-side Resolutioning", focus:field.center,
      geometry:["square-field-side","piece-upper","piece-lower","human-eye-ray","at-rest-projection"],
      office:"Resolve field-side material through the body of the Constitutioning Human.",
      things:"THIS ONE CONSTITUTIONING HUMAN, Eye, Projectioning Thing and field-side FOUR",
      appointment:"THIS ONE CONSTITUTIONING HUMAN is the field-side carrier.",
      composed:"The existing body is the carrier. Field-side FOUR uses the inherited proper −90° X Table chart and filed translation, with its signed inverse.",
      remaining:"YELLOW · finite body-to-field placement, occupied clearance and any later acquisition still need their own witness."},
    {id:"wedging-optical", name:"WEDGING optical correspondence", focus:monitor.center,
      geometry:["sacral-and-center","human-eye-ray","at-rest-projection","at-rest-cage-toward"],
      office:"Retain the RE-Referencing purchase through both pivots and reciprocal Regarding.",
      things:"WEDGING center, common sacral datum, Eye, Projectioning Thing and invariant Table Camera",
      appointment:"The WEDGING center affords RE-Referencing. The Eye affords Regarding FROM HERE. The Projectioning Thing furnishes Projectioning TOWARD HERE.",
      composed:"The source center and sacral datum stay distinct. Re-Referencing carries the source center through the two signed charts.",
      remaining:"YELLOW · measure the installed Projectioning Thing and optical transfer, including axis, aperture and incidence."},
    {id:"footing-join", name:"Little ROUNDING Footing receiving join", focus:native,
      geometry:["footing-coil-reference","footing-native","footing-one","footing-tenth"],
      office:"Furnish the signed receiving purchase in the RE-STEPPING Framing.",
      things:"Native /12 Little ROUNDING Footing, .90 receiver, ONE comparison and Diagonal B",
      appointment:"The ONE-TENTH reference stands FOR THIS ONE LITTLE ROUNDING FOOTING FROM HERE.",
      composed:"The .90 receiver and ONE comparison share one origin and signed direction. Their endpoints delimit the .10 receiving interval; the native eighth-TURN Footing stays at station 12 in the quarter-TURN Framing.",
      remaining:`YELLOW · the registered /12 contact is ${norm(footOffset).toFixed(6)} extent from the .90 endpoint in World. The local witness requires a signed installed transformation, receiving surface and loaded clearance.`},
    {id:"tongue-lockings", name:"Tongue, Mixing Region and LOCKINGS", focus:monitor.center,
      geometry:["threshold-mixing","threshold-apertures","threshold-through","threshold-valve"],
      office:"Stand in readiness for differentiated entry, retention and onward passage.",
      things:"Tongue, two apertures, Mixing Region, Valve and independent LOCKINGS",
      appointment:"The Four Squares stand in readying Relationing with the retained purchase.",
      composed:"The inherited threshold paths and its two openings retain their separate existing Cards and filing.",
      remaining:"YELLOW · qualify independent sealing faces, finite passage across the SEAM and occupied clearance. Receipt and consequential RE-STEP remain HELD."},
    {id:"tail-pinning", name:"interim interim Tail PINNING", focus:field.center,
      geometry:["square-field-side","at-rest-cage","at-rest-curvature"],
      office:"Retain the interim Head and interim interim Tail ancestry through reciprocal Regarding.",
      things:"Nozzle, YT far Wall, inherited Cage and held material",
      appointment:"Existing interim Reservationings retain their differentiated offices.",
      composed:"Both Views inherit the same material and Far Wall reservation through the existing Card filing.",
      remaining:"YELLOW · furnish a source-addressed finite Tail seat at the elected YT Wall with verified retention and loaded clearance."}
  ]
};

assert.ok(Math.abs(result.foot.extent - .1) < 1e-12);
assert.equal(pan.station,24);
assert.equal(pan.margin,-.15);
assert.ok(fieldReturn < 1e-12);
assert.ok(needleIntersection.every(Number.isFinite));
assert.ok(norm(result.wedging.sacralToCenter) > 2);
const target = new URL("priv/grounding/twentieth/continuing-relationings.json", root);
const bytes = JSON.stringify(result) + "\n";
if (process.argv.includes("--write")) writeFileSync(target, bytes);
else assert.equal(readFileSync(target, "utf8"), bytes);
