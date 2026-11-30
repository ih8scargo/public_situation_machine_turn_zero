import { arcPair, arrivalStock, chart, course, custody, embodied, initial, planes, repoRoot,
  valveSection } from "./model.mjs";
import { ninthScene, worldScene } from "./scene.mjs";

const el = id => document.getElementById(id);
const round = (number, places = 6) => Number(number.toFixed(places));
const vector = values => "(" + values.map(n => round(n)).join(", ") + ")";
const resource = file => new URL(file, import.meta.url);
const label = (tag, text) => Object.assign(document.createElement(tag), {textContent: text});
const views = ["geometry", "ninth", "custody"];
const sliders = ["yaw", "headYaw", "headPitch", "torso", "step"];
const selectors = ["bearing", "plane", "lens", "thing", "course", "face", "stage", "actor", "plan"];
const fieldTitles = {principal:"Current principal and device", projected:"TOWARD readback",
  source:"Originating source", here:"Private Groundward context", revision:"Revision and Harbor",
  consequence:"Consequential Standing"};

async function bytes(url) {
  const response = await fetch(url, {cache: "no-store"});
  if (!response.ok) throw Error("Source unavailable: " + url.pathname);
  return response.arrayBuffer();
}
const json = buffer => JSON.parse(new TextDecoder().decode(buffer));
async function load() {
  const [registration, lock] = await Promise.all(["register.json", "sources.json"]
    .map(async file => json(await bytes(resource(file)))));
  const data = Object.fromEntries(await Promise.all(Object.entries(lock)
    .filter(([, source]) => source.geometry).map(async ([id, source]) => {
      const buffer = await bytes(new URL(source.path, repoRoot));
      const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", buffer));
      if (Array.from(digest, n => n.toString(16).padStart(2, "0")).join("") !== source.sha256) {
        throw Error("Source correspondence changed: " + source.path);
      }
      return [id, json(buffer)];
    })));
  if (data.world.world !== data.joints.world || data.world.world !== data.rail.world ||
      data.world.frozen !== data.joints.frozen || data.world.frozen !== data.reference.frozenPose ||
      data.world.rigid_six !== data.joints.six) throw Error("Inherited World, SIX or frozen pose disagree.");
  return {data, registration, lock};
}
const descriptions = {
  common: "Native EIGHT and SIX, Groundward and measured plane references. Atlas projection only.",
  embodied: "The amber Square is an orientation glyph. The Seat, native stock and appointed-face comparison stay fixed.",
  material: "Discrete source addresses. Axis legs are glyphs. The finite R58 sections use their recorded vertices.",
  particular: "Teal invariant arc · violet end-fixed SEVENTH candidate. Mount, lawful drifting and Shadowing remain YELLOW."
};

function fields(container, rows) {
  const result = rows.map(([key, value]) => {
    const group = document.createElement("div");
    group.append(label("dt", key), label("dd", value));
    return group;
  });
  container.replaceChildren(...result);
}

function magnitudes(data, register, state, body, station) {
  const w = data.world;
  const d = register.dimensions;
  switch (state.thing) {
    case "eight":
      return [["Native bounds", w.eight.map(vector).join(" to ")],
        ["Depth division", "Z = " + w.partitions.primary_Z + " · X comparison " + w.partitions.alternate_X],
        ["Regarding", state.bearing === "around" ? state.yaw + "° AROUND ABOUT" : state.bearing]];
    case "six": {
      const c = chart(register, w);
      return [["Rigid frame", w.six.map(vector).join(" to ")],
        ["Shared dimensions", c.six + " × " + c.six + " × " + c.six],
        ["AT REST / body diagonal", c.atRestDegrees + "° / " + round(c.bodyElevation) + "°"],
        ["Shared-azimuth elevation difference", round(c.sharedAzimuthDelta) + "° · mounted axis unset"]];
    }
    case "squares": {
      const c = chart(register, w);
      return [["HERE / TOWARD", c.here + " × " + c.here + " / " + c.toward + " × " + c.toward],
        ["Centered border within SIX", c.margin + " extent per side · local chart"],
        ["FOUR reference chord", round(c.referenceChord)], ["SIX trial B chord", round(c.inheritedChord)],
        ["Measure custody", "SIX material extent and Euclidean chord retain separate measures."],
        ["Ordered Relationings", register.relations.join(" → ")],
        ["RE-STEP and coiling", d.up + " UP THROUGHBY " + d.out + " OUT · " + d.footingTurn + " TURN Footing · " + d.framingTurn + " TURN Framing · TURN distinct from TERM"]];
    }
    case "seat":
      return [["Seat ONE", vector(body.seat)], ["Synthetic seated contact", vector(body.contact)],
        ["Native pan upper bound", w.stock["cb:seat"].bounds[1][1] + " extent UP"],
        ["Reference planes", "Ground +Y · retained Shell and monitor +/−Z; signed embodied U mount YELLOW"]];
    case "head":
      return [["Archived Head point", vector(body.landmarks.head)], ["Neck pivot proxy", vector(body.landmarks.neck)],
        ["Lower spine inquiry · hip proxy", vector(body.landmarks.hip)],
        ["Ear-to-ear", vector(body.landmarks.Rear) + " to " + vector(body.landmarks.Lear)],
        ["Mouth / Eye", vector(body.landmarks.mouth) + " / " + vector(body.landmarks.eye)],
        ["Ray / seated forward", vector(body.ray) + " / (0, 0, 1)"],
        ["UP HERE and Head ZERO, ZERO", "Separate landmarks · both surveyed offsets unset"]];
    case "table":
      return [["Native Table reference", vector(data.reference.tableTHREE)],
        ["Human appointment", d.cobAboveTable + " extent UP FROM the Table"],
        ["Fashioning / reciprocal", d.tableHere + " FOR HERE / " + d.tableAcross + " OVER ACROSS"],
        ["Occupied stock", "Ribbon section witness · CUBICAL volume FOR PRETEND"]];
    case "ribbon":
      return [["Source framing and preview index", station.id + " · " + state.step],
        ["Center", vector(station.center)], ["Width direction", vector(station.width)],
        ["Thickness / Up direction", vector(station.up)], ["Signed section normal", vector(station.normal)],
        ["Developed witness", state.course === "rail" ? round(station.distance) + " extents on RAIL" :
          round(data.joints.mix.developed) + " extents on inherited source course"]];
    case "arcs": {
      const pair = arcPair(data, register);
      return [["Shared source", pair.id + " · /" + pair.stations.join("→/")],
        ["Trial variation", "+" + round(pair.delta, 9) + " developed extents · same endpoints"]];
    }
    case "monitor":
      return [["Native monitor", w.stock["cb:monitor"].bounds.map(vector).join(" to ")],
        ["Native Glass", w.stock["cb:glass"].bounds.map(vector).join(" to ")],
        ["Shell to monitor in World +Z", round(planes(data).depth) + " extents"],
        ["Full-width SEAM", "(0,h) → (" + d.here + ",h) toward XT · h and Seat-distance unset"]];
    case "stock-refusal": {
      const [lo, hi] = data.joints.axle.panOverlap;
      return [["Native solid pan overlap", round(hi[1] - lo[1]) + " extent in +Y"],
        ["Detached centered portal", "+" + round(valveSection(1).margin) + " each side · zero at 11/12 travel"],
        ["Retained String probe at monitor", vector(data.joints.seam.monitorHit)],
        ["Actual joined passage", "WITHHELD · signed occupied sweep and receiver YELLOW"]];
    }
    case "harbor": {
      const frame = data.joints.exchange.gauge.source_section;
      const pair = arcPair(data, register);
      return [["Retained gauge section", "R58 /" + frame.station + " · " + vector(frame.center)],
        ["Transverse axis", vector(frame.width_axis)],
        ["Trial arc variation", "+" + round(pair.delta, 9) + " developed extents"],
        ["Open", "Signed transverse join, discharge law and scoped collection/Return"]];
    }
    case "custody":
      return [["Current example", custody(state.actor).principal], ["Protected result", custody(state.actor).source]];
    default: return [];
  }
}

function setup({data, registration, lock}) {
  const state = {...initial};
  const entries = new Map(registration.evidence.map(entry => [entry.id, entry]));
  const courses = Object.fromEntries(["ribbon", "rail"].map(key => [key, course(data, key)]));
  const option = (value, name) => Object.assign(label("option", name), {value});
  el("thing").append(...registration.evidence.map(({id, name}) => option(id, name)));
  el("stage").append(...registration.arrival.map(([name], i) => option(i, name)));
  el("baseline").textContent = "Inspected baseline " + registration.baseline;
  el("material").append(...registration.material.map(([name, office]) => {
    const item = label("li", name);
    item.append(label("span", office));
    return item;
  }));

  let timer;
  function stop() {
    window.clearInterval(timer);
    timer = undefined;
  }

  function render() {
    const frames = courses[state.course];
    const station = frames[state.step];
    const body = embodied(data, state);
    for (const view of views) el(view).hidden = state.view !== view;
    for (const button of document.querySelectorAll("[data-view]")) {
      button.setAttribute("aria-pressed", String(button.dataset.view === state.view));
    }
    el("body-controls").hidden = !["embodied", "material"].includes(state.lens) || state.thing === "squares";
    el("course-controls").hidden = state.lens !== "material" || state.thing === "squares";
    el("world-controls").hidden = state.thing === "squares";
    el("yaw-control").hidden = state.bearing !== "around";
    el("step").max = frames.length - 1;
    for (const id of [...sliders, ...selectors]) el(id).value = state[id];
    for (const k of sliders.slice(0, 4)) el(k + "-value").textContent = state[k] + "°";
    el("advance").disabled = state.step === frames.length - 1;
    el("previous").disabled = state.step === 0;
    el("play").disabled = !timer && state.step === frames.length - 1;
    el("play").textContent = timer ? "Stop preview" : "Play preview";
    el("station").textContent = station.id + " · index " + state.step + " of " + (frames.length - 1) +
      " · preview · no TURN, Footing or acquisition";
    el("step").setAttribute("aria-valuetext", station.id);
    const entry = entries.get(state.thing);
    el("thing-title").textContent = entry.name;
    el("classification").textContent = entry.scope;
    el("thing-office").textContent = entry.detail;
    const source = lock[entry.source];
    el("thing-source").href = source.geometry ? new URL(source.path, repoRoot) :
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" +
        registration.baseline + "/" + source.path;
    el("digest").textContent = source.path + " · SHA-256 " + source.sha256;
    fields(el("magnitudes"), magnitudes(data, registration, state, body, station));

    if (state.view === "geometry") {
      el("scene-scope").textContent = state.thing === "squares" ?
        "FOUR and FOUR at equal local scale. Each chart keeps its own source. The World mounting is unset." :
        descriptions[state.lens];
      worldScene(el("scene-marks"), data, registration, state, body, station);
    } else if (state.view === "ninth") {
      ninthScene(el("ninth-marks"), registration, state);
      const [name, office] = registration.arrival[state.stage];
      el("stage-status").textContent = name + " · " + office + " · Atlas preview";
    } else {
      fields(el("scope-readback"), Object.entries(custody(state.actor))
        .map(([id, value]) => [fieldTitles[id], value]));
    }
    const branch = state.plan === "arrival" ?
      ["Common reference geometry and verification", "One reversible public arrival",
        "Protected continuity", "One qualified finite Ribbon course and consequential operationing"] :
      ["Common reference geometry ∥ Phoenix Accounts and profile foundation",
        "Reversible public arrival remains available without sign-in",
        "Converge at protected restoration, grants and authoritative revisions",
        "One qualified finite Ribbon course and consequential operationing"];
    el("plan-steps").replaceChildren(...branch.map(text => label("li", text)));
    el("plan-status").textContent = "Profile timing is for Human determination. Resource authority and a verified occupied course are both needed before consequence.";
  }

  const lensFor = {head:"embodied", seat:"embodied", ribbon:"material", table:"material",
    arcs:"particular", harbor:"particular", "stock-refusal":"material", eight:"common", six:"common", monitor:"common"};
  function selectThing(id, chooseView = true) {
    state.thing = id;
    if (chooseView && state.view === "geometry" && lensFor[id]) state.lens = lensFor[id];
    if (state.lens !== "material") stop();
  }
  for (const id of selectors) {
    el(id).addEventListener("change", event => {
      const v = event.target.value;
      if (["course", "lens", "thing"].includes(id)) stop();
      if (id === "course") {
        state.step = 0;
        state.thing = "ribbon";
      }
      if (id === "lens") state.thing = {embodied:"head", common:"eight", material:"ribbon", particular:"arcs"}[v];
      if (id === "thing") selectThing(v);
      else state[id] = id === "stage" ? Number(v) : v;
      render();
    });
  }
  for (const id of sliders) {
    el(id).addEventListener("input", event => {
      if (id === "step") {
        stop();
        state.thing = "ribbon";
      }
      state[id] = Number(event.target.value);
      render();
    });
  }
  for (const button of document.querySelectorAll("[data-view]")) {
    button.addEventListener("click", () => {
      stop();
      state.view = button.dataset.view;
      render();
    });
  }

  function step(delta) {
    state.step = Math.min(courses[state.course].length - 1, Math.max(0, state.step + delta));
    if (state.step === courses[state.course].length - 1) stop();
    state.thing = "ribbon";
    render();
  }
  el("advance").addEventListener("click", () => {stop(); step(1);});
  el("previous").addEventListener("click", () => {stop(); step(-1);});
  el("course-return").addEventListener("click", () => {stop(); step(-state.step);});
  el("play").addEventListener("click", () => {
    if (timer) stop();
    else timer = window.setInterval(() => step(1), 500);
    render();
  });
  el("reset").addEventListener("click", () => {
    stop();
    Object.assign(state, initial);
    render();
  });
  el("tab").addEventListener("click", () => {
    state.stage = 1;
    state.thing = "monitor";
    render();
  });
  for (const id of ["scene", "ninth-scene"]) {
    el(id).addEventListener("click", event => {
      const thing = event.target.closest("[data-thing]")?.dataset.thing;
      if (!thing) return;
      selectThing(thing, false);
      render();
    });
  }
  render();
  el("atlas").removeAttribute("aria-busy");
  el("loading").hidden = true;
  el("workbench").hidden = false;
}

try {
  setup(await load());
} catch (error) {
  el("atlas").removeAttribute("aria-busy");
  el("loading").textContent = "The Atlas could not verify its sources. " + error.message +
    " Start from the repository root with the documented local HTTP command.";
}
