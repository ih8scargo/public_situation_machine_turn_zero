import {execFileSync} from "node:child_process";
import {readFileSync, writeFileSync} from "node:fs";
import assert from "node:assert/strict";
import {fileURLToPath} from "node:url";
import "./register.js";

const {plates, build} = globalThis.AtlasRegister;
const dir = new URL("./", import.meta.url);
const file = (path) => fileURLToPath(new URL(path, dir));
const geometryPath = "docs/architecture/inspectioning/one-working-machine/composition.json";
const archive = JSON.parse(execFileSync("git", ["show", `${build}:${geometryPath}`], {maxBuffer: 16 * 1024 * 1024}));
const native = JSON.parse(process.argv[2] ? readFileSync(process.argv[2], "utf8") :
  execFileSync("mix", ["run", "--no-start", file("native.exs")], {encoding: "utf8"}).trim().split("\n").at(-1));

assert.deepEqual(native.stages.map(stage => stage.referenceHeight), [2.63, 2.76, 2.89, 3.02]);
assert.deepEqual(native.locations.map(stage => [stage.address, stage.fourLetter]), [[24, "O"], [25, "N"], [26, "E"]]);
assert.ok(native.optical.cuts.projected.incidence.inside);
assert.ok(["reliable", "near", "far"].every(key => !native.optical.cuts[key].incidence.inside));
for (const chart of ["A", "B"]) {
  assert.deepEqual(native.framing[chart].points.map(point => point.address), [24, 25, 26, 27, 28]);
  assert.equal(native.manifold[chart].length, 10);
  assert.equal(native.needle_profiles[chart].length, 10);
  assert.ok(native.needle_profiles[chart].every(profile =>
    profile.faces.length === 2 && Math.abs(profile.separation - .02) < 1e-9 && !profile.actual_purchases));
  assert.ok(native.manifold[chart].every(line => line.projection_residual < 1e-9 && line.separation > 1));
}
const byId = new Map(archive.things.map(item => [item.id, item]));
const shapes = Object.fromEntries([...new Set(plates.flatMap(plate => plate.paths))].map(id => {
  const {paths, source} = byId.get(id);
  assert.ok(paths.every(path => path.every(point => point.length === 3 && point.every(Number.isFinite))));
  return [id, {paths, source}];
}));
const canonical = value => {
  if (Array.isArray(value)) return value.map(canonical);
  if (value && typeof value === "object") {
    return Object.fromEntries(Object.keys(value).sort().map(key => [key, canonical(value[key])]));
  }
  return value;
};
writeFileSync(file("geometry.js"), `globalThis.AtlasGeometry = ${JSON.stringify(canonical({native, shapes}))};\n`);

const escape = value => value.replaceAll("&", "&amp;").replaceAll("<", "&lt;")
  .replaceAll(">", "&gt;").replaceAll('"', "&quot;");
for (const plate of plates) {
  const b = plate.id === "b" ? `
    <h2>Ordered advance</h2><table><thead><tr><th>Address</th><th>FOUR</th><th>From</th><th>Toward</th><th>Advance</th></tr></thead><tbody>
    ${native.locations.map(({address, fourLetter}, i) =>
      `<tr><th>${address}</th><td>${fourLetter}</td><td>${native.stages[i].referenceHeight.toFixed(2)}</td><td>${native.stages[i+1].referenceHeight.toFixed(2)}</td><td>.13</td></tr>`).join("")}
    </tbody></table><p>All three advances total .39 EX-TENT. Prepared unmounted face, fixed Tail. The address and physical source binding remain separate.</p>` : "";
  const joints = plate.joints.map(joint => `
    <article><p class="status">${escape(joint.status)}</p><h2>${escape(joint.label)}</h2>
    <p>${escape(joint.scope)}</p><p>${escape(joint.witness)}</p>
    <h3>Next witness</h3><p>${escape(joint.next)}</p><p>CR-233 rows ${escape(joint.rows)}</p>
    <ul>${joint.links.map(([label, href]) => `<li><a href="${href.startsWith("#") ? "../index.html" : ""}${escape(href)}">${escape(label)}</a></li>`).join("")}</ul></article>`
  ).join("");
  writeFileSync(file(`plates/${plate.id}.html`), `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${plate.id.toUpperCase()} · ${escape(plate.title)} · Fourth Machine Atlas</title><link rel="stylesheet" href="../atlas.css"></head>
<body class="article"><main><header><a href="../index.html#plate=${plate.id}">← Fourth Machine Atlas</a>
<p class="eyebrow">PLATING ${plate.id.toUpperCase()} / CR-235</p><h1>${escape(plate.title)}</h1><p>${escape(plate.deck)}</p>
<small>Reference build ${build.slice(0, 8)} · ${escape(plate.frame)}</small></header>
<figure class="static-source"><canvas width="1020" height="480" role="img" aria-label="Default signed source diagram for Plating ${plate.id.toUpperCase()}" data-static-plate="${plate.id}"></canvas><figcaption>Public source projection · Chart A · inherited reference</figcaption></figure>
${b}
<article><h2>CR-235 comparative layers</h2><p>The 24–28 source has five points and four intervals. The endpoint chord is ${native.framing.A.chord.toFixed(12)} EX-TENT, with zero native UP rise. THREE plus ONE is an appointed allocation. The 28 RE-CLASPING witness remains unqualified.</p>
<p><a href="../index.html#plate=${plate.id}&amp;layer=manifold">Projectioning Manifold</a> · <a href="../index.html#plate=${plate.id}&amp;layer=framing">24–28 framing</a> · <a href="../index.html#plate=${plate.id}&amp;layer=turns">Three-TURN readiness</a> · <a href="../index.html#plate=${plate.id}&amp;layer=needles">Two Needle profiles and directed E</a></p></article>
${joints}<p><a href="${globalThis.AtlasRegister.evidence.geometry}">Pinned geometry source</a> · <a href="${plate.detached}">XXVI detached Plating</a></p></main>
<script src="../register.js" defer></script><script src="../geometry.js" defer></script><script src="../atlas.js" defer></script>
</body></html>\n`);
}
