const repoRoot = new URL("../../../../", import.meta.url);
import { motorView } from "./motor-view.mjs";
import { loadInheritance } from "./inheritance-view.mjs";
import { sub, arcPair, arrivalStock, chart, course, custody, embodied, initial, planes,
  valveSection } from "./model.mjs";
import { operatingView } from "./operating-view.mjs";
import { issueScene, ninthScene, worldScene } from "./scene.mjs";
import { authority, gallery, issuing, presentation, resolution, roomFor } from "./refinement.mjs";

const el = id => document.getElementById(id);
const round = (number, places = 6) => Number(number.toFixed(places));
const vector = values => "(" + values.map(n => round(n)).join(", ") + ")";
const resource = file => new URL(file, import.meta.url);
const label = (tag, text) => Object.assign(document.createElement(tag), {textContent: text});
const views = ["motor-view","operating-view","geometry","ninth","issuing-view","custody","toy-view","inheritance-view"];
const sliders = ["yaw", "headYaw", "headPitch", "torso", "step", "opening", "flatSize", "pointerU", "pointerV"];
const selectors = ["bearing", "plane", "lens", "thing", "course", "face", "stage", "actor", "plan",
  "entrance", "room", "posture", "joint", "throughAxis", "disposition", "piece", "device", "issueView", "resource"];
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
  const [registration, lock, schedule, inventory, toys] = await Promise.all(["register.json", "sources.json", "schedule.json", "inheritance.json", "toy-box.json"]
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
  return {data, registration, lock, schedule, inventory, toys};
}
const descriptions = {
  common: "Native EIGHT and SIX, Groundward and measured plane references. Atlas projection only.",
  embodied: "The amber Square is an orientation glyph. The Seat, native stock and appointed-face comparison stay fixed.",
  material: "Discrete source addresses. Axis legs are glyphs. The finite R58 sections use their recorded vertices.",
  resolution: "Fixed trial line from NINTH through the neutral archived Head proxy. The current Eye Ray remains steerable.",
  joints: "Native readings and local section comparisons. Moving a selector never moves installed stock.",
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
    case "resolution": {
      const r = resolution(data);
      return [["NINTH trial / neutral Head proxy", vector(r.ninth) + " / " + vector(r.head)],
        ["Signed line vector", vector(r.bearing)], ["Ground intercept", vector(r.ground)],
        ["Monitor-plane intercept", vector(r.onMonitor) + (r.monitorInside ? "" : " · outside native stock bounds")],
        ["Current Eye Ray", vector(body.ray)],
        ["Actual mount", "Survey Head ZERO, ZERO, UP HERE and contact separately. The trial intercept has no World ZERO or axle-foot appointment."]];
    }
    case "gallery":
    case "cage":
    case "valve": {
      const j = gallery(data, register, state.throughAxis, state.opening / 12);
      if (state.thing === "gallery") return [["Native Table reference", vector(j.table)],
        ["Gallery level", "Same operative level · signed common datum unset"],
        ["Quarter-TURN / UP OVER", j.quarterDegrees + "° phase / " + j.riseDegrees + "° elevation"],
        ["THREE and next Landinging", "Signed direction, endpoints and support unset"]];
      if (state.thing === "valve" || state.joint === "half") return [
        ["Crossing section", vector([j.crossing.material[0], j.crossing.center, j.crossing.material[1]]) + " · local axis unset"],
        ["World +Z residual", round(j.residual, 2) + " = " + round(j.bridgeFromSeat, 2) + " + " +
          round(j.valveOffset, 2) + " − " + round(j.halfPortal, 2)],
        ["Bridge endpoint to monitor", round(j.bridgeToMonitor, 2) + " · length agreement only"],
        ["Native pan overlap", round(j.panOverlap) + " · REFUSED"],
        ["Detached portal margin", round(j.portal.margin) + " · no common occupied passage"]];
      return [["Reciprocal departure → retained Table", vector(j.straight.from) + " → " + vector(j.table)],
        ["Conditional legs and straight chord", vector(j.straight.legs) + " · " + round(j.straight.chord)],
        ...Object.entries(j.misses).map(([name, gap]) => ["Distance to " + name, round(gap)]),
        ["Material path", round(data.perch.materialWitnesses.inheritedRouteLength) + " · inherited detached route · separate from chord"]];
    }
    case "issuing": {
      const r = issuing(data, register);
      const storage = data.body.hands["grip to Needle storage"];
      return [["One finite source section", r.id + " · " + vector(r.point)],
        ["Width / thickness", round(r.widthExtent) + " / " + round(r.thickness)],
        ["Transverse width axis", vector(r.width)], ["Cross-section normal", vector(r.normal)],
        ["Historical Needle storage reach margin", round(storage.margin) + " · retained refusal"]];
    }
    case "custody":
      return [["Current example", custody(state.actor).principal], ["Protected result", custody(state.actor).source]];
    default: return [];
  }
}

function setup({data, registration, lock, schedule, inventory, toys}) {
  const trial = operatingView(data,registration,schedule,(name,classification,office,rows)=>{
    el("thing-title").textContent=name;
    el("classification").textContent=classification;
    el("thing-office").textContent=office;
    fields(el("magnitudes"),rows);
    fields(el("joint-record"),[]);
    el("thing-source").textContent="Deterministic geometry and frozen poses";
    el("thing-source").href=resource("operating-witness.json");
    el("digest").textContent="World " + data.world.world + " · frozen source " + data.world.frozen;
  });
  const firstView=new URL(location.href).searchParams.get("view")==="operating" ? "operating-view" : "motor-view";
  const starting={...initial,view:firstView};
  const state = {...starting};
  const write=(name,status,office,rows,file)=>{
    el("thing-title").textContent=name;
    el("classification").textContent=status;
    el("thing-office").textContent=office;
    fields(el("magnitudes"),rows);
    fields(el("joint-record"),[]);
    el("thing-source").textContent="Engineering record";
    el("thing-source").href=resource(file);
    el("digest").textContent=inventory.baseline;
  };
  let inherited;
  const motor=motorView(data,registration,trial.model,(name,status,rows)=>
    write(name,status,"One signed trial and two corresponding readbacks. Gobbs HELD.",rows,"motor-witness.json"),id=>{
      inherited.choose(id);
      state.view="toy-view";
      render();
    });
  inherited=loadInheritance(inventory,toys,id=>{
    state.view="motor-view";
    motor.focus(id);
    render();
  },toy=>write(toy.name,toy.locality?"Registered in the Motor":"Historical office or YELLOW mount",
    toy.office,[["Retained ID",toy.id],["Qualification",toy.standing]],"toy-box.json"));
  for (const axis of ["pointerU", "pointerV"]) {
    el(axis).min = -registration.dimensions.here / 2;
    el(axis).max = registration.dimensions.here / 2;
  }
  const entries = new Map(registration.evidence.map(entry => [entry.id, entry]));
  const courses = Object.fromEntries(["ribbon", "rail"].map(key => [key, course(data, key)]));
  const option = (value, name) => Object.assign(label("option", name), {value});
  el("thing").append(...registration.evidence.map(({id, name}) => option(id, name)));
  el("stage").append(...registration.arrival.map(([name], i) => option(i, name)));
  el("baseline").textContent = "Geometry baseline " + registration.baseline + " · Refurnishmenting from " + registration.refinement.baseline;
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
    el("body-controls").hidden = !["embodied", "material", "resolution"].includes(state.lens) || state.thing === "squares";
    el("course-controls").hidden = state.lens !== "material" || state.thing === "squares";
    el("world-controls").hidden = state.thing === "squares" || state.lens === "joints";
    el("joints-controls").hidden = state.lens !== "joints";
    el("axis-controls").hidden = state.joint !== "cage";
    el("valve-controls").hidden = state.lens !== "joints" || state.joint !== "valve";
    el("opening-value").textContent = state.opening + "/12";
    el("valve-readback").textContent = "Detached margin " +
      round(valveSection(state.opening / 12).margin) + " · native pan still refuses · no material charge.";
    el("room-label").hidden = state.entrance !== "xt";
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
    const operational = state.view === "operating-view";
    el("thing").hidden = el("thing-label").hidden = operational || ["motor-view","toy-view","inheritance-view"].includes(state.view);
    el("operating-joint").hidden = el("operating-joint-label").hidden = !operational;
    el("thing-source").textContent = "Registered source";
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
    fields(el("joint-record"), Object.entries(registration.refinement.joints?.[state.thing] ?? {}));

    if (state.view==="motor-view") {
      motor.render();
    } else if (state.view==="toy-view") {
      inherited.renderToy();
    } else if (state.view==="inheritance-view") {
      inherited.renderInventory();
      write("Atlas inheritance","Standing build plan","Each witness retains its source revision and scope.",
        [["Baseline files",inventory.entries.length],["Earlier file witnesses",inventory.historicalVariants.length]],"circumambulationing.md");
    } else if (operational) {
      trial.render();
    } else if (state.view === "geometry") {
      el("scene-scope").textContent = state.thing === "squares" ?
        "FOUR and FOUR at equal local scale. Each chart keeps its own source. The World mounting is unset." :
        descriptions[state.lens];
      worldScene(el("scene-marks"), data, registration, state, body, station);
    } else if (state.view === "ninth") {
      ninthScene(el("ninth-marks"), registration, state);
      const [name, office] = registration.arrival[state.stage];
      el("stage-status").textContent = name + " · " + office + " · Atlas preview";
      const [posture, disposition] = registration.refinement.postures[state.posture];
      el("posture-status").textContent = posture + " · " + disposition +
        " The retained issuing geometry and material stay available for Return.";
      el("entrance-status").textContent = state.entrance === "yt" ?
        "YT · newcomer may proceed without an account or a guest choice. Compare the inherited normalized fold DOWN TOWARD HERE." :
        "XT · " + roomFor(state.room).reading + ". " + roomFor(state.room).effect;
    } else if (state.view === "issuing-view") {
      renderIssuance(true);
    } else {
      fields(el("scope-readback"), Object.entries(custody(state.actor))
        .map(([id, value]) => [fieldTitles[id], value]));
      const boundary = authority(state.actor, state.resource, state.custodyValve, state.harborReference);
      fields(el("resource-readback"), [["Resource availability", boundary.device], ["Authorization", boundary.access],
        ["Valve stewardship", boundary.valve], ["Material", boundary.acquisition]]);
      el("custody-valve").setAttribute("aria-pressed", String(state.custodyValve));
      el("harbor-reopen").disabled = !state.harborReference;
      el("harbor-status").textContent = state.harborNotice || boundary.harbor;
    }
    const branch = state.plan === "arrival" ?
      ["Common geometry, Divisioning and exact Return", "Reversible public YT arrival and particular attachment trials",
        "Identity, authorized ROOMING return and protected Groundward connectivity",
        "Issuing, finite Ribbon and Cage, qualified RE-STEP and ROUNDABOUT readback"] :
      ["Common geometry and Divisioning ∥ Phoenix Accounts and profile foundation",
        "Particular ROOMING RE-BUCKLING and CLASPING converge on a retained reference",
        "Protected Groundward access and separately stewarded Valve",
        "Issuing, finite Ribbon and Cage, qualified RE-STEP and ROUNDABOUT readback"];
    el("plan-steps").replaceChildren(...branch.map(text => label("li", text)));
    el("plan-status").textContent = "Profile timing remains for Human determination. Public YT entry needs no sign-in. The first consequence needs source authority, an issuing appointment and an occupied course to the named receiver.";
  }

  const flat = el("flat-preview"), draft = el("draft");
  const fit = value => Math.max(-registration.dimensions.here / 2, Math.min(registration.dimensions.here / 2, value));
  function renderIssuance(draw = false) {
    if (state.view !== "issuing-view") return;
    flat.style.width = state.flatSize + "%";
    flat.style.aspectRatio = state.device === "phone" ? "3/4" : "16/9";
    flat.style.maxHeight = state.device === "phone" ? "390px" : "255px";
    el("flatSize-value").textContent = state.flatSize + "%";
    el("eligible").checked = state.eligible;
    if (draft.value !== state.draft) draft.value = state.draft;
    const w = flat.clientWidth, h = flat.clientHeight;
    if (!w || !h) return;
    const fitChart = presentation(registration.dimensions.here, w, h, [0, 0]);
    const px = [fitChart.center[0] + state.pointerU * fitChart.scale, fitChart.center[1] - state.pointerV * fitChart.scale];
    el("pointer-mark").style.left = px[0] + "px";
    el("pointer-mark").style.top = px[1] + "px";
    const r = issuing(data, registration);
    fields(el("issuance-state"), [["Flat center · displayed pixels", vector(fitChart.center)],
      ["Pointing-able Thing · intrinsic U,V about center", vector([state.pointerU, state.pointerV])],
      ["Ordinary caret", "Edited text UTF-16 offset " + draft.selectionStart + " · authored rehearsal r" + state.revision],
      ["Intrinsic HERE side", fitChart.side + " extents · independent of device"],
      ["Held issuing address", r.id + " · " + vector(r.point) + " · Ribbon width " + round(r.widthExtent)],
      ["Needle", state.needleHeld ? "Eligible first authored edit took up the Needle in this fixture" :
        state.eligible ? "Eligible held context · first authored edit pending" : "Ordinary editing only · issuance withheld"],
      ["Payout, TURN and receipt", "None · mounted Flat-center-to-issuing transformation YELLOW"]]);
    if (draw) issueScene(el("issue-marks"), data, registration, state);
  }
  new ResizeObserver(() => renderIssuance()).observe(flat);
  flat.addEventListener("click", event => {
    const bounds = flat.getBoundingClientRect();
    const pointer = presentation(registration.dimensions.here, flat.clientWidth, flat.clientHeight,
      [event.clientX - bounds.left - flat.clientLeft, event.clientY - bounds.top - flat.clientTop]);
    [state.pointerU, state.pointerV] = pointer.local.map(fit);
    el("pointerU").value = state.pointerU;
    el("pointerV").value = state.pointerV;
    renderIssuance();
  });
  draft.addEventListener("input", () => {
    if (draft.value === state.draft) return;
    state.draft = draft.value;
    state.revision++;
    if (state.eligible) state.needleHeld = true;
    renderIssuance();
  });
  for (const event of ["select", "keyup", "click"]) draft.addEventListener(event, () => renderIssuance());
  el("eligible").addEventListener("change", event => {
    state.eligible = event.target.checked;
    if (!state.eligible) state.needleHeld = false;
    renderIssuance();
  });
  const lensFor = {resolution:"resolution", gallery:"joints", cage:"joints", valve:"joints", head:"embodied", seat:"embodied", ribbon:"material", table:"material",
    arcs:"particular", harbor:"particular", "stock-refusal":"material", eight:"common", six:"common", monitor:"common"};
  function selectThing(id, chooseView = true) {
    state.thing = id;
    if (chooseView && ["divisioning", "postures"].includes(id)) state.view = "ninth";
    if (chooseView && id === "issuing") state.view = "issuing-view";
    if (chooseView && ["custody", "harbor"].includes(id)) state.view = "custody";
    if (chooseView && state.view === "geometry" && lensFor[id]) state.lens = lensFor[id];
    if (chooseView && state.view === "geometry" && ["gallery","cage","valve"].includes(id)) state.joint = id;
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
      if (id === "lens") state.thing = {embodied:"head", common:"eight", material:"ribbon", particular:"arcs",
        resolution:"resolution", joints:state.joint === "half" ? "valve" : state.joint}[v];
      if (id === "joint") state.thing = v === "half" ? "valve" : v;
      if (id === "entrance") {
        state.divisionPreview = true;
        state.thing = "divisioning";
      }
      if (id === "posture") state.thing = "postures";
      if (id === "stage") state.divisionPreview = false;
      if (id === "actor" || id === "resource") state.harborNotice = "";
      if (id === "thing") selectThing(v);
      else state[id] = ["stage", "piece"].includes(id) ? Number(v) : v;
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
      trial.stop();
      motor.stop();
      state.view = button.dataset.view;
      if (state.view === "issuing-view") state.thing = "issuing";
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
    Object.assign(state, starting);
    trial.reset();
    motor.reset();
    draft.value = initial.draft;
    draft.setSelectionRange(initial.draft.length, initial.draft.length);
    render();
  });
  el("tab").addEventListener("click", () => {
    state.stage = 1;
    state.divisionPreview = false;
    state.thing = "monitor";
    render();
  });
  el("division-compare").addEventListener("click", () => {
    state.divisionPreview = true;
    state.thing = "divisioning";
    render();
  });
  el("attachment-return").addEventListener("click", () => {
    state.posture = "clasping";
    state.thing = "postures";
    render();
  });
  el("custody-valve").addEventListener("click", () => {
    state.custodyValve = !state.custodyValve;
    render();
  });
  el("harbor-collect").addEventListener("click", () => {
    if (state.actor === "revoked") state.harborNotice = "Refused · grant unavailable.";
    else {
      state.harborReference = {id:"cb:table", revision: data.world.stock["cb:table"].revision,
        bearing: sub(data.reference.tableTHREE, data.world.eye), harbor: data.standing.harbor};
      state.harborNotice = "Retained cb:table · no source or Table relocation.";
    }
    render();
  });
  el("harbor-reopen").addEventListener("click", () => {
    const ref = state.harborReference;
    if (!ref) return;
    if (state.actor === "revoked") state.harborNotice = "Refused · rechecked grant · reference remains retained.";
    else {
      state.thing = "table";
      state.harborNotice = "RE-REGARDING " + ref.id + " · revision " + ref.revision +
        " · signed bearing " + vector(ref.bearing) + " · Harbor reference " + vector(ref.harbor);
    }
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
  const composition = label("a", "Open the renewed Atlas · Inaugural COMPOSEMENTING");
  composition.href = resource("composition.html");
  document.querySelector(".mast > p").append(" · ", composition);

}

try {
  setup(await load());
} catch (error) {
  el("atlas").removeAttribute("aria-busy");
  el("loading").textContent = "The Atlas could not verify its sources. " + error.message +
    " Start from the repository root with the documented local HTTP command.";
}
