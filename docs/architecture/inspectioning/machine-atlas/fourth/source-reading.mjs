const [composition, {chart: frame}] = await Promise.all([
  fetch("../../one-working-machine/composition.json").then(response => response.json()),
  fetch("extent.json").then(response => response.json())
]);
const ids = ["groundward-zero", "here-square", "seat", "chair", "eye", "monitor", "glass",
  "main-projection", "seam", "gallery-door", "gallery-floor", "table",
  "table-corner-1", "table-corner-2", "table-corner-3", "table-corner-4", "cob"];
const datums = Object.fromEntries(composition.things
  .filter(row => ids.includes(row.id) && row.anchor?.length === 3)
  .map(row => [row.id, row]));
const field = id => document.getElementById(id);
const from = field("from"), toward = field("toward"), view = field("reference-chart");
const text = point => point.map(n => n.toFixed(9)).join(", ");
const sub = (a,b) => a.map((n,i) => n - b[i]);
const dot = (a,b) => a.reduce((sum,n,i) => sum + n * b[i], 0);
const image = point => view.value === "A" ? point : frame.table.map((n,i) =>
  n + frame.basis.reduce((sum, axis,j) => sum + axis[i] * (point[j]-frame.native[j]),0));
const inverse = point => view.value === "A" ? point : frame.native.map((n,i) =>
  n + dot(frame.basis[i], sub(point,frame.table)));

for (const row of Object.values(datums)) {
  from.add(new Option(row.name, row.id));
  toward.add(new Option(row.name, row.id));
}
from.value = "seat";
toward.value = "monitor";
function render() {
  const a = datums[from.value], b = datums[toward.value];
  const first = image(a.anchor), last = image(b.anchor);
  const drift = Math.max(Math.hypot(...sub(inverse(first),a.anchor)), Math.hypot(...sub(inverse(last),b.anchor)));
  field("reference-values").textContent = [
    a.id + " · " + a.source + " · " + a.standing,
    b.id + " · " + b.source + " · " + b.standing,
    "Chart " + view.value + " · " + text(first) + " → " + text(last),
    "Signed displacement · " + text(sub(last,first)),
    "Native UP · " + (b.anchor[1]-a.anchor[1]).toFixed(9) + " EX-TENT",
    "3D chord · " + Math.hypot(...sub(last,first)).toFixed(9) + " EX-TENT",
    "Inverse residual · " + drift.toExponential(3)
  ].join("\n");
}
[from,toward,view].forEach(control => control.addEventListener("change",render));
render();
