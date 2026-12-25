const element = id => document.getElementById(id);
const locality = element("locality"), branch = element("branch");
const chart = element("survey-chart"), direction = element("survey-direction");
const step = element("step"), reset = element("reset"), sample = element("sample");
const {coverage, chart: frame, rows} = await fetch("extent.json").then(response => {
  if (!response.ok) throw new Error("Extent evidence is unavailable");
  return response.json();
}).catch(error => {
  element("coverage").textContent = error.message;
  throw error;
});
element("coverage").textContent =
  coverage.compositionObjects + " composition objects · " + coverage.registeredDoors + " registered Doors · " +
  coverage.registeredPocketings + " registered Pocketings · " + coverage.localityRecords + " locality records · " +
  coverage.filedPathComponents + " path components · " + coverage.rowsWithMeasurements +
  " localities measured · further native inventory unknown.";

const num = n => n.toFixed(9);
const pointText = p => p.map(num).join(", ");
const sub = (a,b) => a.map((n,i) => n - b[i]);
const dot = (a,b) => a.reduce((sum,n,i) => sum + n * b[i], 0);
const search = () => new URLSearchParams(location.hash.slice(1));
const hash = values => "#" + new URLSearchParams(values);
const canvas = element("trace"), g = canvas.getContext("2d");
for (const {id, label} of Object.values(rows)) {
  locality.add(new Option(id === label ? id : label + " · " + id, id));
}

function signed(point) {
  if (chart.value === "A") return {image: point, inverse: 0};
  const offset = sub(point, frame.native);
  const image = frame.table.map((n,i) => n + frame.basis.reduce((sum, axis,j) => sum + axis[i] * offset[j],0));
  const recovered = frame.native.map((n,i) => n + dot(frame.basis[i], sub(image, frame.table)));
  return {image, inverse: Math.hypot(...sub(point, recovered))};
}

function draw(points, index) {
  g.clearRect(0, 0, canvas.width, canvas.height);
  if (!points.length) return;
  const half = canvas.width / 2;
  for (const [panel, axis] of [2,1].entries()) {
    const low = [0,axis].map(a => Math.min(...points.map(p => p[a])));
    const high = [0,axis].map(a => Math.max(...points.map(p => p[a])));
    const scale = Math.min((half-36) / Math.max(high[0]-low[0], .01),
      (canvas.height-64) / Math.max(high[1]-low[1], .01));
    const xy = p => [panel * half + half/2 + (p[0]-(low[0]+high[0])/2)*scale,
      canvas.height/2 - (p[axis]-(low[1]+high[1])/2)*scale];
    g.beginPath();
    for (const [i, point] of points.entries()) g[i ? "lineTo" : "moveTo"](...xy(point));
    g.strokeStyle = "#b1e1d7";
    g.lineWidth = 2;
    g.stroke();
    g.fillStyle = "#ffd08a";
    g.beginPath();
    g.arc(...xy(points[index]), 5, 0, 2*Math.PI);
    g.fill();
    g.font = "16px system-ui";
    g.fillText(axis === 2 ? "X/Z plan" : "X/Y elevation", panel * half + 16, 26);
  }
}

function render() {
  const params = search();
  locality.value = Object.hasOwn(rows, params.get("locality")) ? params.get("locality") : "seat";
  chart.value = params.get("chart") === "B" ? "B" : "A";
  direction.value = params.get("direction") === "in" ? "in" : "out";
  const row = rows[locality.value];
  const related = row.related.map(id => {
    const link = document.createElement("a");
    link.textContent = rows[id].label;
    link.href = hash({locality:id, chart:chart.value});
    return link;
  });
  element("related").replaceChildren(...related);
  element("row-heading").textContent = row.label;
  element("row-standing").textContent = row.standing + " · " + row.source;
  element("row-stop").textContent = row.stop;
  element("row-detail").textContent = row.detail ? JSON.stringify(row.detail,null,2) : "No separate filed particulars.";
  branch.replaceChildren(...row.branches.map(b => new Option(b.id,b.id)));
  const chosen = row.branches.find(b => b.id === params.get("branch")) ?? row.branches[0];
  branch.disabled = !chosen;
  direction.disabled = !chosen;
  element("branches").replaceChildren(...row.branches.map(b => {
    const item = document.createElement("li");
    const link = document.createElement("a");
    link.href = hash({locality:row.id, chart:chart.value, direction:direction.value, branch:b.id});
    link.textContent = b.id + " · " + b.points.length + " samples · " + b.source;
    item.append(link);
    return item;
  }));
  if (!chosen) {
    step.disabled = true;
    reset.disabled = true;
    sample.textContent = "No measured path is registered in this survey for this locality.";
    element("branch-data").textContent = "";
    draw([],0);
    return;
  }
  branch.value = chosen.id;
  const inward = direction.value === "in";
  const points = inward ? [...chosen.points].reverse() : chosen.points;
  const bounded = Number(params.get("sample"));
  const index = Number.isInteger(bounded) ? Math.max(0, Math.min(bounded, points.length - 1)) : 0;
  step.disabled = index >= points.length-1;
  reset.disabled = index === 0;
  const current = signed(points[index]), start = signed(points[0]), finish = signed(points.at(-1));
  sample.textContent = "Sample " + (index+1) + " / " + points.length + " · " + chart.value + " · " + pointText(current.image);
  const {measures} = chosen;
  element("branch-data").textContent = [
    "Source " + chosen.source,
    "From " + pointText(start.image) + " → " + pointText(finish.image),
    "Signed chart vector " + pointText(sub(finish.image, start.image)),
    "Signed native World X / UP / Z " + pointText(sub(points.at(-1), points[0])),
    "Chart inverse residual " + Math.max(...points.map(p => signed(p).inverse)).toExponential(3),
    "Endpoint chord " + num(measures.chord) + " EX-TENT",
    "Sampled polyline " + num(measures.sampled) + " EX-TENT",
    "Filed developed length " + (measures.developed === null ? "unregistered" : num(measures.developed) + " EX-TENT"),
    "Signed elevation " + num((inward ? -1 : 1) * measures.elevation) + " EX-TENT · " +
      num((inward ? -1 : 1) * measures.elevationDegrees) + "°",
    "Regarding stops at the filed endpoint. Prepared, authorized Fashioning, acquired and consequential maxima require their own binding."
  ].join("\n");
  draw(points,index);
  const base = {locality:row.id, chart:chart.value, direction:direction.value, branch:chosen.id};
  step.onclick = () => { location.hash = hash({...base, sample:index+1}); };
  reset.onclick = () => { location.hash = hash(base); };
}

locality.onchange = () => { location.hash = hash({locality:locality.value, chart:chart.value}); };
for (const control of [chart,direction,branch]) {
  control.onchange = () => {
    location.hash = hash({locality:locality.value, chart:chart.value, direction:direction.value, branch:branch.value});
  };
}
window.addEventListener("hashchange", render);
render();
