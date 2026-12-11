import fs from "node:fs";

const read = name => JSON.parse(fs.readFileSync(new URL(name, import.meta.url)));
const native = read("native.json");
const measured = read("measure.json");
const font = "system-ui, sans-serif";
const colors = {ink: "#17314b", subdued: "#466079", amber: "#9d450c", blue: "#2274a7", teal: "#086858"};
const number = value => Number(value.toFixed(3));
const xy = pair => pair.map(number).join(",");
const xmlns = "http://www.w3.org/2000/svg";

function panel(x, width, title, subtitle) {
  return `<rect x="${x}" y="84" width="${width}" height="328" rx="10" fill="white" stroke="#bccbd6"/>
  <text x="${x + 17}" y="115" class="panel">${title}</text>
  <text x="${x + 17}" y="136" class="small">${subtitle}</text>`;
}

function line(points, color, width, arrow = false) {
  return `<polyline points="${points.map(xy).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" stroke-linejoin="round"${arrow ? ' marker-end="url(#arrow)"' : ""}/>`;
}

function label([x, y], value, color = colors.ink, kind = "small") {
  return `<text x="${number(x)}" y="${number(y)}" class="${kind}" fill="${color}">${value}</text>`;
}

function point([x, y], color) {
  return `<circle cx="${number(x)}" cy="${number(y)}" r="3.6" stroke="white" stroke-width="1.1" fill="${color}"/>`;
}

const prefix = native.curvature.originalSourceFirstNine;
const bend = p => [46 + 125 * p[0], 373 - 125 * p[2]];
const trace = range => range.flatMap(section => section.centerline.map(bend));
const joint = measured.conjointOpening;
const bendGeometry = [
  line([[46, 373], [278, 373]], "#c1d0dc", 1.25),
  line([[46, 373], [46, 157]], "#c1d0dc", 1.25),
  line(trace(prefix.slice(0, 3)), colors.teal, 4),
  line(trace(prefix.slice(3)), colors.blue, 4),
  point(bend(joint.nativeE3Entrance), colors.teal),
  point(bend(joint.shared3), colors.teal),
  point(bend(joint.end9), colors.blue),
  label([55, 393], "XT →"),
  label([28, 166], "Z"),
  label([52, 340], "THE · 01–03", colors.teal),
  label([143, 277], "PUBLIC · 04–09", colors.blue),
  label([152, 361], "E₃ / P₄ shared station"),
  label([199, 164], "C₉"),
  label([46, 393], "0")
];

const yz = p => [321 + 92 * (p[2] + 3.23), 376 - 83 * p[1]];
const [lo, hi] = native.world.axle;
const [left, bottom] = yz(lo);
const [right, top] = yz(hi);
const path = native.groundward.sixReturns[0].path;
const groundwardGeometry = [
  line([[321, 376], [559, 376]], "#c1d0dc", 1.25),
  line([[321, 376], [321, 159]], "#c1d0dc", 1.25),
  `<rect x="${left}" y="${top}" width="${right - left}" height="${bottom - top}" fill="#dba575" stroke="${colors.amber}"/>`,
  line(path.map(yz), colors.teal, 3.5, true),
  line(native.groundward.xtGroundward.points.map(yz), colors.blue, 3, true),
  point(yz(path[0]), colors.teal),
  point(yz(path.at(-1)), colors.teal),
  label([462, 167], "Crossing origin", colors.teal),
  label([353, 278], "SIX → Seat ONE", colors.teal),
  label([356, 336], "Occupied Axle", colors.amber),
  label([372, 396], "XT reference → Groundward ZERO", colors.blue)
];

const optics = measured.opticalLayers;
const zx = p => [610 + 119 * (p[2] + 0.31), 271 - 126 * (p[0] + 0.55)];
const opticalGeometry = [line([[610, 271], [846, 271]], "#c1d0dc", 1.25)];
for (const surface of native.comparison.snail.layers) {
  const isNear = surface.id === "inner-aperture";
  const ends = surface.points.toSorted((p, q) => p[0] - q[0]);
  opticalGeometry.push(line([ends[0], ends.at(-1)].map(zx), isNear ? colors.blue : colors.teal, 5));
}
opticalGeometry.push(
  line([optics.eye, optics.between].map(zx), colors.ink, 3),
  line([optics.eye, optics.optics[2].target].map(zx), colors.amber, 1.7),
  point(zx(optics.eye), colors.ink),
  point(zx(optics.between), colors.ink),
  label([610, 293], "Eye"),
  label([672, 317], "Near surface", colors.blue),
  label([765, 337], "Far surface", colors.teal),
  label([704, 256], "Intervening target"),
  label([714, 211], "Off-width target", colors.amber)
);

console.log(`<svg xmlns="${xmlns}" viewBox="0 0 890 459" width="890" height="459" role="img" aria-labelledby="title desc">
<title id="title">Three registered Regards for THERE-HERE ENGAGINGMENTING</title>
<desc id="desc">The recovered continuous THE PUBLIC bend, the SIX trace returning to Seat ONE above the Square Axle, and the archived Eye with finite near and far projection surfaces.</desc>
<defs><marker id="arrow" viewBox="0 0 10 10" refX="7" refY="5" markerWidth="3.5" markerHeight="3.5" orient="auto-start-reverse"><path d="M 0 1 L 9 5 L 0 9 z" fill="context-stroke"/></marker></defs>
<style>text { font-family: ${font}; } .panel { font-size: 15px; font-weight: 700; } .small { font-size: 11px; }</style>
<rect x="0" y="0" width="890" height="459" fill="#f2f7fa"/>
<text x="22" y="34" font-size="23" font-weight="700" fill="${colors.ink}">THERE-HERE ENGAGINGMENTING · registered Regards</text>
<text x="23" y="56" font-size="12" fill="${colors.subdued}">Measured source coordinates · three distinct charts · exact executable ${native.executable.slice(0, 7)}</text>
<g fill="${colors.ink}">
${panel(17, 277, "THE PUBLIC · one bend", "Native civic source XZ, Y = 0")}
${panel(307, 277, "SIX and Groundward ZERO", "World A, Z horizontal and Y vertical")}
${panel(597, 277, "Living Eye · two finite surfaces", "Archived Snail chart, +Z right and +X up")}
${bendGeometry.join("\n")}
${groundwardGeometry.join("\n")}
${opticalGeometry.join("\n")}
</g>
<text x="22" y="439" font-size="12" fill="${colors.subdued}">The E-to-Opening and E-to-Eye mounting transforms remain open.</text>
</svg>`);
