import {load} from "../../bounded-conjoint-fitments/evidence/geometry.mjs";

const native = load(new URL("./native.json", import.meta.url));
const result = load(new URL("./section.json", import.meta.url));
const axial = result.mixing.nearest;
const {world, valve} = native;
const palette = {
  ink: "#172e46", outline: "#b4c6d6", fill: "#f1f6fa", pan: "#384e68",
  axle: "#a05019", blue: "#046189", teal: "#087565", red: "#b02c33"
};
const n = x => +x.toFixed(3);
const coord = p => p.map(n).join(",");
const poly = (points, color, width, dash = "") =>
  `<polyline points="${points.map(coord).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" stroke-dasharray="${dash}"/>`;
const point = ([x, y], color) => `<circle cx="${n(x)}" cy="${n(y)}" r="3.8" fill="${color}" stroke="white"/>`;
const label = (x, y, title, color = palette.ink) =>
  `<text x="${x}" y="${y}" fill="${color}" class="caption">${title}</text>`;
const box = ([lo, hi], project, color) => {
  const [x, y] = project(lo);
  const [xx, yy] = project(hi);
  return `<rect x="${n(Math.min(x, xx))}" y="${n(Math.min(y, yy))}" width="${n(Math.abs(xx - x))}" height="${n(Math.abs(yy - y))}" fill="${color}" fill-opacity=".24" stroke="${color}"/>`;
};
const panel = (x, y, title, caption) =>
  `<rect x="${x}" y="${y}" width="476" height="267" rx="9" fill="white" stroke="${palette.outline}"/>
  <text x="${x + 16}" y="${y + 27}" class="heading">${title}</text>
  ${label(x + 16, y + 47, caption)}`;

const axleWindow = [[world.axle[0][0], .87, world.axle[0][2]], world.axle[1]];
const yz = ([, y, z]) => [100 + (z + 3.35) * 440, 324 - (y - .87) * 200];
const xy = ([x, y]) => [556 + (x - 2.65) * 440, 324 - (y - .87) * 200];
const local = ([x,, z]) => [572 + (x - 3) * 940, 617 - (z + 3.18) * 465];
const yzDetail = ([, y, z]) => [104 + (z + 3.082) * 1320, 619 - (y - .91) * 975];
const nose = native.pinning.half;
const guarded = result.mixing.seatedAims[1];
const six = native.six.threshold.path;
const slice = six.filter(p => p[2] < -2.50);
const fromEye = native.body.a.eye.origin;
const rise = [valve.route.origin, valve.flap.site, valve.route.toward];
const b = ([x, y, z]) => [x + 3, z + 5.02, .4 - y];
const bYZ = ([, y, z]) => [100 + (y - 1.67) * 440, 878 + (z + .47) * 200];
const bXZ = ([x,, z]) => [556 + (x - 5.65) * 440, 878 + (z + .47) * 200];

const footings = [
  panel(14, 74, "A · Seated Regard in YZ", "World A · X=3 · Y up, +Z OUT to the right"),
  box(world.seat, yz, palette.pan), box(axleWindow, yz, palette.axle),
  poly([guarded.from, guarded.toward].map(yz), palette.red, 2, "5 4"),
  poly(slice.map(yz), palette.teal, 3),
  point(yz(fromEye), palette.blue), point(yz(guarded.contacts[0].point), palette.red),
  point(yz(native.medium.seat), palette.teal),
  label(118, 160, "Seated Eye"), label(313, 278, "SIX trace", palette.teal),
  label(318, 227, "Intact Pan · first obstruction", palette.red),
  label(270, 319, "Square Axle stock", palette.axle),

  panel(504, 74, "B · Transverse center section in XY", "World A · Z=−3 · Y up, +X to the right"),
  box(world.seat, xy, palette.pan), box(axleWindow, xy, palette.axle),
  poly([fromEye, result.datum.axle_top.a].map(xy), palette.red, 2, "5 4"),
  poly(rise.map(xy), palette.blue, 2.7),
  point(xy(valve.references["Station 24"]), palette.red),
  point(xy(valve.flap.site), palette.blue), point(xy(native.medium.seat), palette.teal),
  label(723, 186, "Valve path on projected Z=−3.02", palette.blue),
  label(741, 249, "Station 24", palette.red),
  label(565, 289, "Pan"), label(572, 313, "Axle"),

  panel(14, 351, "C · Axle edge and Mixing detail", "World A · X=3 · in B the same UP is −Z and OUT is +Y"),
  box([[3, .91, -3.06], [3, .94, -2.94]], yzDetail, palette.axle),
  poly([[3, 1.04, -3.065], [3, 1.04, -2.823]].map(yzDetail), palette.pan, 2.5),
  poly(six.filter(p => p[2] < -2.79).map(yzDetail), palette.teal, 3),
  poly([axial.point, axial.edge].map(yzDetail), palette.red, 1.7, "4 3"),
  poly([nose[0], [3, nose[0][1], -2.83]].map(yzDetail), palette.blue, 1.5, "6 3"),
  point(yzDetail(axial.point), palette.teal), point(yzDetail(axial.edge), palette.axle),
  label(116, 482, "Native Pan underside · Y=1.04"), label(205, 523, "Seat ONE → HALF", palette.blue),
  label(307, 554, ".055515732 diagonal", palette.red),
  label(84, 600, "Axle top · Y=.94", palette.axle),

  panel(504, 351, "D · Finite Valve section at Station 24", "World A · XZ at Y=1.04 · detached relief and fitted-section trial"),
  box([[3.03, 1.04, -3.17], [3.33, 1.04, -2.87]], local, palette.pan),
  box([[3.098816067, 1.04, -3.051183933], [3.261183933, 1.04, -2.988816067]], local, palette.blue),
  box([[3.12, 1.04, -3.03], [3.24, 1.04, -3.01]], local, palette.teal),
  poly(valve.station_section.map(p => local([p[0] + valve.relieved_margin, p[1], p[2]])).concat(
    [local([valve.station_section[0][0] + valve.relieved_margin, 1.04, valve.station_section[0][2]])]),
    palette.red, 1.5, "3 3"),
  label(607, 454, "Detached .30 × .30 relief"), label(752, 508, ".12 × .02 profile", palette.teal),
  label(754, 568, "Offset control", palette.red),

  panel(14, 629, "E · Reciprocal Regard in B YZ", "World B · X=6 · −Z UP, +Y OUT to the right"),
  box(world.seat.map(b), bYZ, palette.pan), box(axleWindow.map(b), bYZ, palette.axle),
  poly([guarded.toward, guarded.from].map(p => bYZ(b(p))), palette.red, 2, "5 4"),
  poly(slice.toReversed().map(p => bYZ(b(p))), palette.teal, 3),
  point(bYZ(b(fromEye)), palette.blue), point(bYZ(b(guarded.contacts[0].point)), palette.red),
  point(bYZ(b(native.medium.seat)), palette.teal),
  label(115, 722, "Same seated Eye in B"), label(313, 829, "SIX · reciprocal reading", palette.teal),
  label(316, 796, "Occupied Pan persists", palette.red), label(270, 870, "Same Axle", palette.axle),

  panel(504, 629, "F · Reciprocal transverse section", "World B · Y=2.02 · −Z UP, +X to the right"),
  box(world.seat.map(b), bXZ, palette.pan), box(axleWindow.map(b), bXZ, palette.axle),
  poly([result.datum.axle_top.b, result.datum.eye.b].map(bXZ), palette.red, 2, "5 4"),
  poly(rise.toReversed().map(p => bXZ(b(p))), palette.blue, 2.7),
  point(bXZ(b(result.valve.reverse.contacts[0].point)), palette.red),
  point(bXZ(b(valve.flap.site)), palette.blue), point(bXZ(result.datum.seat.b), palette.teal),
  label(735, 766, "Valve reverse on projected Y=2", palette.blue),
  label(724, 835, "First hit at Pan top", palette.red)
];

console.log(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 994 933" width="994" height="933" role="img" aria-labelledby="title description">
<title id="title">Mixing Region, Tail PINNING and Valve sections</title>
<desc id="description">The seated Eye to the finite axle fails at the Pan. The nearest SIX point clears the Axle. The archived Valve ring passes only in the detached relief.</desc>
<style>text{font-family:system-ui,sans-serif;fill:${palette.ink}}.heading{font-weight:700;font-size:17px}.caption{font-size:12px}</style>
<rect width="994" height="933" fill="${palette.fill}"/>
<text x="17" y="35" font-size="24" font-weight="700">Mixing Region and the Tail PINNING inquiry</text>
${label(18, 56, "Measured source sections · exact executable " + native.executable.slice(0, 7))}
${footings.join("\n")}
${label(17, 919, "The paired Regardings preserve the same points, stock and proper orientation through A/B.")}
</svg>`);
