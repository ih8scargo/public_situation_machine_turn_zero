import { add, sub } from "./model.mjs";
import { ledgerPresentation } from "./composition-ledger-view.mjs";
import { cameraControls, makeRoundabout } from "./roundabout.mjs";
import { sectionPlane } from "./registered-section.mjs";
import { mountInhabitingStage } from "./inhabiting-stage.mjs";

const svgNS = "http://www.w3.org/2000/svg";
const fmt = number => String(Number(number.toFixed(6)));
const vector = p => "(" + p.map(fmt).join(", ") + ")";
const coord = p => p.map(fmt).join(",");
const element = (tag, attrs, text, svg = false) => {
  const node = svg ? document.createElementNS(svgNS, tag) : document.createElement(tag);
  for (const [key,value] of Object.entries(attrs)) node.setAttribute(key, value);
  if (text) node.textContent = text;
  return node;
};
const makeSvg = (tag, attrs, text) => element(tag, attrs, text, true);
const button = (id, text) => element("button", {type:"button", id:"conjoint-"+id}, text);
const option = (value, name) => element("option",{value},name);
const select = (id, label, options) => {
  const node = element("select",{id:"conjoint-"+id, "aria-label":label});
  node.append(...options.map(([value,name]) => option(value,name)));
  return node;
};

export function toChart(point, origin, reciprocal) {
  if (!reciprocal) return point;
  const [x,y,z] = sub(point,origin);
  return add(origin,[-x,y,-z]);
}

function sectionalControls(changed) {
  const details = element("details",{class:"conjoint-sectional"});
  const tools = element("div",{class:"conjoint-controls"});
  const axis = select("section-axis","World section plane",[["off","Whole geometry"],["x","World X"],["y","World Y"],["z","World Z"]]);
  const half = select("section-half","Side to retain",[["negative","Lower ordinates"],["positive","Higher ordinates"]]);
  const offset = element("input",{id:"conjoint-section-offset",type:"range",min:-8,max:12,step:.125,value:3});
  const offsetLabel = element("label",{for:offset.id},"Section extent");
  const note = element("output",{id:"conjoint-section-note",for:[axis.id,half.id,offset.id].join(" ")});
  offsetLabel.append(offset);
  tools.append(axis,half,offsetLabel,note);
  details.append(element("summary",{},"Section the WEDGING"),tools);
  const values = () => ({axis:axis.value,half:half.value,offset:offset.value});
  const read = attached => {
    half.disabled = offset.disabled = axis.value === "off" || !attached;
    const text = axis.value === "off" ? "Whole geometry. Select a signed World plane to section it."
      : !attached ? "This Thing has a detached source chart. Machine center restores the World cut."
        : "World " + axis.value.toUpperCase() + (half.value==="positive" ? " ≥ " : " ≤ ") + offset.value
          + " extents. Retains the original World registration.";
    if (note.textContent !== text) note.textContent = text;
    return attached ? sectionPlane(axis.value,Number(offset.value),half.value) : null;
  };
  const restore = (value={axis:"off",half:"negative",offset:"3"}) => {
    axis.value = value.axis; half.value = value.half; offset.value = value.offset;
  };
  axis.addEventListener("change",()=>{
    offset.value = {x:3,y:2.5,z:-3}[axis.value] ?? 3;
    changed();
  });
  half.addEventListener("change",changed);
  offset.addEventListener("input",changed);
  return {details,read,values,restore};
}

export function mountComposition(root, snapshot, {
  role = "atlas", sourceURL, confirm, initialThing, initialPose, inspection, ninthHandoff, geometryRegister, humanAppliance = false, mountVamp = null, mountFountain = null, mountNativeCob = null, inscriptionThings = []
} = {}) {
  const {poses, material, revision, reciprocalOrigin, groups} = snapshot;
  const things = [...snapshot.things, ...inscriptionThings];
  const registry = new Map(things.map(record => [record.id,record]));
  const poseAtRest = role=>({
    index:0, alternative:0, selection:"seat", group:"Overview", isolated:false, focused:false,
    worldOverview:false, reciprocal:role==="tf"
  });
  const state = poseAtRest(role);
  const bearings = new Map();
  const frame = {width:780,height:humanAppliance?780:520};
  const shell = element("div",{class:"conjoint-shell"});
  const visibility = {mode:"hover", hover:null, preview:null, retained:new Set()};
  const visibilityBar = element("div",{id:"conjoint-visibility",class:"conjoint-controls",role:"group",
    "aria-label":"Inscriptioning visibility"});
  const modes = ["off","hover","all"].map(mode=>[mode,button("labels-"+mode,mode.toUpperCase())]);
  const preview = button("labels-preview","Preview selected Inscriptioning");
  const retain = button("labels-retain","Retain selected Inscriptioning");
  const comparisons = element("div",{id:"conjoint-retained",class:"conjoint-controls","aria-label":"Retained Inscriptionings"});
  visibilityBar.append(element("strong",{},"Inscriptionings"),...modes.map(([,control])=>control),preview,retain);
  const setPrincipal=button("principal","Principal Things");
  const setGround=button("groundward","Groundward commencement");
  const setCorners=button("corners","Corner-to-circle");
  const setPostures=button("postures","Posture and light");
  const openLedger=button("ledger-open","Architectural Inheritance Ledger");
  const surface=select("surface","Surface presentation",[["filled","Readable surfaces"],["wire","Wireframe"]]);
  const bearing=button("human-bearing-toggle","Human bearing arrow");
  const entrances=element("nav",{class:"conjoint-controls","aria-label":"Inspectioning entrances"});
  entrances.append(setPrincipal,setGround,setCorners,setPostures,openLedger,surface,bearing);
  const corner=snapshot.cornerComparison;
  const cornerControls=element("div",{id:"conjoint-corner-controls",class:"conjoint-controls",hidden:""});
  const overhead=button("overhead","Overhead from Camera · THREE");
  const height=select("height","Camera height comparison",[1,2,3,4].map(n=>[n,String(n)+(n===3?" · appointed":" · trial")]));
  height.value="3";
  const cornerState={reference:true,particular:true,measures:false,overhead:false};
  const cornerButtons=[["reference","SIX reference"],["particular","SEVEN comparison"],["measures","Radial / diagonal measures"]]
    .map(([id,label])=>[id,button("corner-"+id,label)]);
  cornerControls.append(overhead,height,...cornerButtons.map(([,node])=>node));
  let showBearing=true;
  let shownRelation=null;
  const chart = makeSvg("svg",{id:"conjoint-scene",viewBox:"0 0 "+frame.width+" "+frame.height,
    tabindex:"0","aria-label":"Select Things and orbit the Machine"});
  const geometry = makeSvg("g",{id:"conjoint-geometry"});
  const labels = makeSvg("g",{id:"conjoint-inscriptions"});
  const relationLayer=makeSvg("g",{id:"conjoint-relation"});
  chart.append(geometry,relationLayer,labels);
  const heading = element("h2",{id:"conjoint-pose-heading"});
  const note = element("p",{id:"conjoint-pose-note",class:"conjoint-pose-note"});
  const shared = element("p",{class:"conjoint-shared",id:"conjoint-shared"}, humanAppliance
    ? "Frozen geometry registered at " + revision.slice(0,12)
    : revision.slice(0,12) + " · " + material.id + " · " + material.held + " · Receipt nil");
  const roleLabel = element("strong",{id:"conjoint-direction"});
  const authority = element("span",{id:"conjoint-authority",role:"status"},role === "atlas" ? "Atlas · pinned fixture" : "Connecting to shared Repo readback");
  const spotlight = element("div",{class:"conjoint-controls", "aria-label":"Things in this pose"});
  const cursor = element("p",{id:"conjoint-label-status"});
  const readback = element("section",{id:"conjoint-readback","aria-labelledby":"conjoint-selected-name"});
  const navigation = element("div",{class:"conjoint-controls conjoint-navigator","aria-label":"Inspectioning poses"});
  const previous = button("previous","Previous"), next = button("next","Next"), play = button("play","Play PRETEND");
  const home = button("return","Return to AT REST");
  const direction = button("reciprocal","Reciprocal Regarding");
  direction.hidden = role !== "atlas";
  const poseControl = select("pose","Inspectioning pose",poses.map(pose=>[pose.id,pose.label]));
  const alternatives = select("alternative","Pose alternative",[]);
  const speed = select("speed","PRETEND speed",[["ordinary","Ordinary"],["slow","PRETEND slow"]]);
  const materialInView = button("material-in-view","Follow my material in the square");
  const sampleNext = button("material-sample","Next material address");
  const tracePlay = button("material-trace","Trace my TERM slowly");
  tracePlay.setAttribute("aria-pressed","false");
  const storyStatus = element("p",{id:"conjoint-story-status",class:"conjoint-story-status",role:"status",hidden:""});
  const sectional = humanAppliance ? sectionalControls(draw) : null;
  navigation.append(previous,poseControl,next,alternatives,speed,play,direction,home);
  const group = select("group","Surrounding Things",["Overview",...groups,"All World Things"].map(name=>[name,name]));
  const thingControl = select("thing","Registered Things",things.map(thing=>[thing.id,thing.name]));
  const focus = button("focus","Focus selected"), isolate = button("isolate","Isolate selected"), restore = button("restore","Restore surroundings");
  const apparatus = element("div",{class:"conjoint-controls","aria-label":"Thing selection"});
  apparatus.append(group,thingControl,focus,isolate,restore);
  const cameraHost = element("div",{id:"conjoint-camera",class:"conjoint-controls"});
  const picks = element("div",{id:"conjoint-overlap",class:"conjoint-controls",hidden:""});
  const viewport = element("div",{class:"conjoint-viewport"});
  viewport.append(chart,picks,cursor);
  const workspace = element("div",{class:"conjoint-workspace"});
  const stage = humanAppliance ? mountInhabitingStage({
    root,chart,viewport,snapshot,registration:geometryRegister,redraw:draw,
    reading:()=>({material:fieldside?.particular,bearing:reversed()?"NINE TOWARD ZERO":"ZERO TOWARD NINE"}),
    selectedAddress:()=>state.selection,
    enlargeWorld: event => vamp?.regardWorld(event.currentTarget),
    becomeCross: event => vamp?.becomeCross(event.currentTarget),
    relinquishVamp: () => vamp?.relinquish(),
    presentPose:id=>{
      const index=poses.findIndex(pose=>pose.id===id);
      if (index>=0) navigate(index);
    },
    saveRegard:saveNavigation,
    restoreRegard:restoreNavigation,
    element,makeSvg,sourceURL
  }) : null;
  const vamp = humanAppliance ? mountVamp?.({root, chart, viewport, snapshot,
    motionReading: (sample, motor) => fountain?.traverse(sample, motor),
    saveCamera: () => ({role, offset: camera.offset()}),
    restoreCamera: previous => { if (previous?.role === role) camera.restore(previous.offset); },
    alignCamera: standing => camera.align(transform(standing.aperture.center),
      sub(transform(standing.eye), transform(standing.aperture.center)), false, 19),
    element, makeSvg}) : null;
  const fountain = humanAppliance ? mountFountain?.({chart, makeSvg,
    saveCamera: () => ({role, offset: camera.offset()}),
    restoreCamera: previous => { if (previous?.role === role) camera.restore(previous.offset); },
    overhead: ({center, eye}) => {
      const from = transform(center);
      const direction = sub(transform(eye), from);
      camera.align(from, direction, false, Math.hypot(...direction));
      camera.restore({...camera.offset(), zoom: .39});
    }}) : null;
  const nativeCob = humanAppliance ? mountNativeCob?.({chart, viewport, snapshot, registration: geometryRegister, element, makeSvg, sourceURL,
    registered: id => registry.has(id) ? current(id) : null,
    save: saveNavigation, restore: restoreNavigation, setCamera: offset => camera.restore(offset),
    planOptions: offset => ({camera: offset, aperture: frame, machineCenter: snapshot.center,
      transform, projectionScale: cornerState.overhead ? 18 : 51}),
    clearPocket: () => stage?.reset(), select: id => { vamp?.hold(); stage?.activate(id); choose(id); }
  }) : null;
  if (humanAppliance) {
    workspace.append(viewport, ...(vamp ? [vamp.controls] : []));
    const inspection = element("details",{class:"conjoint-readback-details"});
    inspection.append(element("summary",{},"Selected Thing and its Relationings"),readback);
    const references = element("div",{class:"conjoint-controls","aria-label":"Constitutional localities"});
    for (const [id,label,poseId] of [
      ["world","CUBICAL and its two HALF offices","rest"],
      ["table-receiver","Little ROUNDING Footing","alongside"],
      ["seam","Registered Regardings and optics","regarding"],
    ]) {
      const control = button("address-"+id,label);
      control.addEventListener("click",()=>{
        const index = poses.findIndex(row=>row.id===poseId);
        if (index>=0) navigate(index);
        choose(id);
        inspection.open = true;
      });
      references.append(control);
    }
    const options = element("details",{class:"conjoint-viewer-details"});
    options.append(element("summary",{},"Inscriptionings, surroundings and other poses"),
      entrances,cornerControls,visibilityBar,comparisons,spotlight,apparatus);
    const materialControls = element("div",{class:"conjoint-controls","aria-label":"Particular material"});
    materialControls.append(materialInView,sampleNext,tracePlay);
    shell.append(workspace,stage.controls,heading,note,navigation,materialControls,storyStatus,cameraHost,sectional.details,
      references,inspection,options,roleLabel,authority,shared);
  } else {
    workspace.append(viewport,readback);
    shell.append(roleLabel,authority,shared,heading,note,entrances,cornerControls,visibilityBar,comparisons,navigation,spotlight,apparatus,cameraHost,workspace);
  }
  const ledger=snapshot.ledger ? ledgerPresentation(snapshot.ledger,{element,sourceURL,
    inspect(id){choose(id); focus.click();}, inspectRelation(id){
      choose(snapshot.architectureRelations[id].from);
      shownRelation=id;
      show();
    }}) : null;
  openLedger.hidden=!ledger;
  root.replaceChildren(shell,...(ledger?[ledger.dialog]:[]));
  cameraControls("conjoint");

  const pose = () => poses[state.index];
  const alternate = () => pose().alternatives[state.alternative];
  const current = id => ({...registry.get(id),...pose().overrides[id],...alternate()?.overrides?.[id]});
  const reversed = () => state.reciprocal || Boolean(alternate()?.reciprocal && role==="atlas");
  const transform = p => toChart(p,reciprocalOrigin,reversed());
  const selected = () => current(state.selection);
  const activeChart = () => humanAppliance || state.worldOverview ? undefined : selected().chart;
  let timer;
  let traceTimer;
  let traceIndex = null;
  let pickGesture;
  const measure = document.createElement("canvas").getContext("2d");
  let drawnThings = [];
  let labelLayout;
  let fieldside;
  const camera = makeRoundabout(chart,snapshot.center,draw,"conjoint",frame);

  const neighborhoods = {
    "Human Motor":["monitor","square","aperture","sail"],
    Projectioning:["eye","slate","fresh","table"],
    Material:["slate","cage","pan","table"],
    LONGHOUSE:["cob","monitor","glass","bridge","gallery-floor"],
    Refusals:["pan","tube","table"]
  };
  const overview = ["seat","world","six","axle","cup","sail","monitor","square","glass","slate","cage",
    "pan","tube","rail","bridge","longhouse-wall","table","cob"];
  function visibleThings() {
    const selection = selected();
    if (state.isolated) return (!showBearing && selection.id==="human-bearing") ||
      (humanAppliance && selection.chart) ? [] : [selection];
    const active = new Set([...pose().spotlight,state.selection,...selection.related??[]]);
    if (humanAppliance) for (const id of ["landinging","here-approaching","next-approaching"]) active.add(id);
    if (nativeCob && pose().id === "rest") for (const id of ["seat", "quadrangling", "table", "gallery-floor", "transverse-bar", "constitutional-seam", "ninth", "groundward-file"]) active.add(id);
    const sameChart = things.filter(item=>item.chart === activeChart());
    if (activeChart()) return sameChart.map(item=>current(item.id));
    const focusedEntrance = [corner?.pose,snapshot.groundward,"clasping","un-clasping","common-onward"].includes(pose().id);
    if (state.group === "Overview" && !focusedEntrance) overview.forEach(id=>active.add(id));
    else (neighborhoods[state.group]??[]).forEach(id=>active.add(id));
    const showCorner=id=>{
      if (pose().id!==corner?.pose) return true;
      if (id===corner.particularId) return cornerState.particular;
      if (corner.referenceIds.includes(id)) return cornerState.reference;
      if (corner.measureIds.includes(id)) return cornerState.measures || id===state.selection;
      return true;
    };
    return sameChart.filter(item=>showCorner(item.id)&&(active.has(item.id)||item.group===state.group||state.group==="All World Things"))
      .map(item=>current(item.id)).filter(item=>showBearing||item.id!=="human-bearing");
  }
  let fourteenth = null;

  function draw() {
    const compact = chart.getBoundingClientRect().width < 550;
    const textSize = compact ? 25 : 13.5;
    const labelHeight = compact ? 33 : 22;
    measure.font = "650 "+textSize+"px system-ui";
    const projection = camera.projection(activeChart() ? 56 : cornerState.overhead ? 18 : 51,Boolean(activeChart() && reversed()));
    const project = p => projection(activeChart() ? p : transform(p));
    const inView = p => p && p[0]>=0 && p[0]<=frame.width && p[1]>=0 && p[1]<=frame.height;
    const cut = sectional?.read(!activeChart());
    const retained = point => !cut || cut.contains(point);
    const paintSegments = (parent, path, attributes={}) => {
      for (let i=1;i<path.length;i++) {
        const world = cut ? cut.segment(path[i-1],path[i]) : [path[i-1],path[i]];
        if (!world) continue;
        const segment = projection.clip(...(activeChart() ? world : world.map(transform)));
        if (segment) parent.append(makeSvg("polyline", {...attributes,
          points:segment.map(p=>coord(projection(p))).join(" ")
        }));
      }
    };
    const available = visibleThings();
    chart.dataset.surface=surface.value;
    drawnThings = [];
    const shapes = document.createDocumentFragment();
    labelLayout={compact,textSize,labelHeight};
    for (const record of available) {
      if (record.nativeOffice) continue;
      const shape = makeSvg("g", {"class":"conjoint-shape","data-thing":record.id, "data-group":record.group,
        "data-standing":record.standing,"data-form":record.form??"Signed geometry","aria-label":record.name});
      if (humanAppliance) {
        shape.dataset.outReading = "atlas:thing/"+record.id;
        shape.dataset.source = record.source;
        shape.dataset.sourceChart = record.chart ?? "native World";
      }
      if (record.id==="fresh") shape.classList.add("is-fresh");
      if (record.id==="staged") shape.classList.add("is-staged");
      if (record.id==="secured") shape.classList.add("is-secured");
      if (record.id===state.selection) shape.classList.add("is-selected");
      if (surface.value==="filled") for (const panel of record.faces??[]) {
        const shown=cut ? cut.face(panel) : panel;
        const polygon=shown.map(project);
        if (polygon.length>=3 && polygon.every(Boolean)) shape.append(makeSvg("polygon",{points:polygon.map(coord).join(" ")}));
      }
      let anchor = retained(record.anchor) ? project(record.anchor) : null;
      for (const path of record.paths) {
        const points = path.map(p=>retained(p) ? project(p) : null);
        if (path.length===1) {
          if (points[0]) shape.append(makeSvg("circle",{cx:points[0][0],cy:points[0][1],r:5}));
        } else if (points.every(Boolean)) {
          shape.append(makeSvg("polyline",{points:points.map(coord).join(" ")}));
        } else {
          paintSegments(shape,path);
        }
        if (!inView(anchor)) anchor = points.find(inView) ?? anchor;
      }
      if (shape.childElementCount) {
        shapes.append(shape);
        if (inView(anchor)) drawnThings.push({record,anchor});
      }
    }

    if (ninthHandoff && !activeChart()) for (const [office, world] of Object.entries(ninthHandoff)) {
      const points = world.map(p=>retained(p) ? project(p) : null);
      const attributes = {fill:"none",stroke:humanAppliance?"#ddba63":"#8a5e09","stroke-width":2.5,
        "stroke-dasharray":"5 4","vector-effect":"non-scaling-stroke","pointer-events":"none",
        "data-ninth-handoff":humanAppliance ? office.replaceAll("_","-") : office,"data-world":JSON.stringify(world)};
      if (points.every(Boolean)) shapes.append(makeSvg("polyline",{...attributes,points:points.map(coord).join(" ")}));
      else if (cut) paintSegments(shapes,world,attributes);
    }

    if (fieldside && !activeChart()) {
      const {particular, qualified} = fieldside;
      const {road, placement, term, material: authoredMaterial, revision: authoredRevision} = particular;
      const reciprocal = role==="tf" && qualified;
      for (const [office, world, color] of [
        ["road",[road.from,road.toward],humanAppliance ? "#a98e59" : "#8a5e09"],
        ["string",placement.path,"#0e665d"],
      ]) {
        const ordered = reciprocal ? [...world].reverse() : world;
        const comparable = ordered.map(p=>retained(p) ? project(p) : null);
        const attributes = {fill:"none",stroke:color,
          "stroke-width":office==="road" ? 2.5 : 4.5,"vector-effect":"non-scaling-stroke",
          "pointer-events":"none","data-ninth-projection":humanAppliance && office==="string" ? "material" : office,"data-term":term,
          "data-material":authoredMaterial,"data-authored-revision":authoredRevision,
          "data-direction":reciprocal ? "tail-to-head" : "head-to-tail","data-world":JSON.stringify(world)};
        if (comparable.every(Boolean)) shapes.append(makeSvg("polyline",{...attributes,points:comparable.map(coord).join(" ")}));
        else if (cut) paintSegments(shapes,ordered,attributes);
      }
      if (humanAppliance) {
        const trail = placement.path;
        const station = {
          "author":[0,"Authored Head"], "chair-draft":[0,"Authored Head"],
          "chair-staging":[0,"Head FOR STAGING"], "appoint":[trail.length-1,"Interim Tail"],
          "closure":[trail.length-1,"Retained interim Tail"],"chair-return":[trail.length-1,"Receiving readback · Tail"]
        }[pose().id];
        const ordered = reciprocal ? [...trail].reverse() : trail;
        const address = traceIndex===null ? station && trail[station[0]] : ordered[traceIndex];
        const label = traceIndex===null ? station?.[1] : "Registered material address "+(traceIndex+1);
        const point = address && retained(address) && project(address);
        if (point) shapes.append(makeSvg("circle",{cx:point[0],cy:point[1],r:6,class:"conjoint-story-station",
          "data-story-address":JSON.stringify(address),"data-story-sample":traceIndex ?? "reference","aria-label":label}));
      }
    }
    if (fourteenth && !activeChart()) {
      for (const record of fourteenth.paths.filter(item => item.type !== "native")) {
        const attributes = {fill:"none",stroke:record.type === "refusal" ? "#efad88" : "#bbdcc5",
          "stroke-width":record.type === "ribbon" ? 3 : 1.2,
          "stroke-dasharray":record.type === "refusal" ? "4 4" : "",
          "vector-effect":"non-scaling-stroke","pointer-events":"none",
          "data-fourteenth-geometry":record.id};
        for (const path of record.paths) {
          const projected = path.map(point => retained(point) ? project(point) : null);
          if (projected.length === 1 && projected[0]) {
            const [cx,cy] = projected[0];
            shapes.append(makeSvg("circle",{...attributes,cx,cy,r:5}));
          } else if (projected.length > 1 && projected.every(Boolean)) {
            shapes.append(makeSvg("polyline",{...attributes,points:projected.map(coord).join(" ")}));
          } else if (cut) paintSegments(shapes,path,attributes);
        }
      }
    }
    geometry.replaceChildren(shapes);
    geometry.querySelector(".is-selected")?.parentElement.append(geometry.querySelector(".is-selected"));
    relationLayer.replaceChildren();
    const relation=snapshot.architectureRelations?.[shownRelation];
    if (relation && !activeChart()) {
      for (const path of relation.paths) {
        const projected=path.map(p=>retained(p) ? project(p) : null);
        if (projected.length===1 && projected[0]) relationLayer.append(makeSvg("circle",{cx:projected[0][0],cy:projected[0][1],r:7}));
        else if (projected.every(Boolean)) relationLayer.append(makeSvg("polyline",{points:projected.map(coord).join(" ")}));
        else if (cut) paintSegments(relationLayer,path);
      }
    }
    paintLabels();
    stage?.draw(project);
    vamp?.draw(project);
    fountain?.draw(project);
    nativeCob?.draw(project, available);
    chart.dataset.pose=pose().id;
    chart.dataset.selected=state.selection;
    chart.dataset.revision=revision;
    chart.dataset.material=humanAppliance && fieldside ? fieldside.particular.material : material.id;
    chart.dataset.regard=role;
    if (humanAppliance && cut) chart.dataset.section="signed-world";
    else delete chart.dataset.section;
    updateStoryStatus();
  }
  function updateStoryStatus() {
    if (!humanAppliance) return;
    for (const node of [materialInView,sampleNext,tracePlay,storyStatus]) node.hidden=!fieldside;
    if (!fieldside) return;
    const arc = fieldside.particular.placement.path;
    const following = traceIndex!==null
      ? " · Registered address "+(traceIndex+1)+" of "+arc.length+
        (role==="tf" && fieldside.qualified ? " · Tail TOWARD Head" : " · Head TOWARD Tail")
      : "";
    const status = activeChart() ? "This pose has its own source chart. Follow my material returns to the common World."
      : pose().id==="withheld" ? "Physical passage refuses at the native Seat Pan, station 24 · clearance −0.15 extent."
        : role==="tf" && fieldside.qualified ? "Reciprocal PRETEND · the same authored TERM, Tail TOWARD Head."+following
          : fieldside.qualified ? "Secured PRETEND · the exact authored TERM remains available FOR Fashioning."+following
            : "Prospective · exact authored TERM and its registered Head and interim Tail."+following;
    if (storyStatus.textContent!==status) storyStatus.textContent=status;
  }

  function paintLabels() {
    if (!labelLayout) return;
    const {compact,textSize,labelHeight}=labelLayout;
    const captions=document.createDocumentFragment();
    const nativeSubject = nativeCob?.subjectId();
    const revealed = visibility.mode === "off" ? [] : drawnThings.filter(({record}) => record.id!==nativeSubject &&
      (visibility.mode === "all" || record.id===visibility.hover || record.id===visibility.preview ||
        visibility.retained.has(record.id)));
    for (const shape of geometry.children) shape.classList.toggle("is-regarded",shape.dataset.thing===visibility.hover);
    // Prefer the selected and pose-addressed inscriptions. The overlap control supplies
    // direct recovery for coincident or crowded Things whose attached label needs space.
    const priority = ({record}) => record.id===state.selection?0:pose().spotlight.includes(record.id)?1:2;
    const occupied = [];
    const sorted = revealed.toSorted((a,b)=>priority(a)-priority(b));
    for (const {record,anchor:[ax,ay]} of sorted) {
      const textEstimate = measure.measureText(record.name).width;
      const width = Math.min(compact ? 730 : 460,textEstimate+15);
      const x = Math.min(frame.width-4-width,Math.max(4,ax+12));
      const y = [ay-16,ay+8,ay-40,ay+32,ay-64,ay+56,ay-88,ay+80]
        .map(value=>Math.max(4,Math.min(frame.height-4-labelHeight,value)))
        .find(value=>occupied.every(([xx,yy,ww])=>x+width<xx || xx+ww<x || Math.abs(value-yy)>labelHeight+1));
      // ALL remains a complete comparison even where last-resort placements overlap.
      const top=y??Math.max(4,Math.min(frame.height-4-labelHeight,ay+8));
      occupied.push([x,top,width]);
      const selectedLabel = record.id===state.selection;
      const inscription = makeSvg("g",{class:"conjoint-inscription"+(selectedLabel?" is-selected":""),"data-thing":record.id,
        "aria-label":record.name,role:"button",tabindex:"0"});
      inscription.append(makeSvg("line",{x1:ax,y1:ay,x2:x,y2:top+labelHeight/2}),
        makeSvg("rect",{x,y:top,width,height:labelHeight,rx:4}),
        makeSvg("text",{x:x+6,y:top+labelHeight*.73,style:"font-size:"+textSize+"px",...(textEstimate>width-12
          ? {textLength:width-12,lengthAdjust:"spacingAndGlyphs"} : {})},record.name));
      captions.append(inscription);
    }
    labels.replaceChildren(captions);
    const chosenLabel=labels.querySelector(".is-selected");
    if (chosenLabel) labels.append(chosenLabel);
    cursor.textContent = state.worldOverview
      ? "Machine center · the selected Thing retains its detached source chart. Focus to reopen its geometry."
      : state.isolated ? "Isolated Thing · restore surroundings to inspect its Relationings."
      : visibility.mode === "off" ? "Inscriptionings hidden. Geometry remains selectable."
      : visibility.mode === "all" ? "All in-frame Inscriptionings. Focus a Thing for close reading."
      : "Hover a Thing, or use Preview after keyboard selection or touch.";
  }
  function labelControls() {
    for (const [mode,control] of modes) control.setAttribute("aria-pressed",String(visibility.mode===mode));
    retain.textContent=visibility.retained.has(state.selection)?"Dismiss selected Inscriptioning":"Retain selected Inscriptioning";
    retain.disabled=visibility.mode==="off";
    preview.disabled=visibility.mode==="off";
    preview.setAttribute("aria-pressed",String(visibility.preview===state.selection));
    comparisons.replaceChildren(...[...visibility.retained].map(id=>{
      const remove=element("button",{type:"button","aria-label":"Dismiss "+registry.get(id).name},"× "+registry.get(id).name);
      remove.addEventListener("click",()=>{
        visibility.retained.delete(id);
        labelControls();
        paintLabels();
        retain.focus();
      });
      return remove;
    }));
  }
  for (const [mode,control] of modes) control.addEventListener("click",()=>{
    visibility.mode=mode;
    visibility.hover=null;
    visibility.preview=null;
    nativeCob?.hover(null);
    labelControls();
    paintLabels();
  });
  retain.addEventListener("click",()=>{
    if (visibility.retained.has(state.selection)) {
      visibility.retained.delete(state.selection);
      visibility.preview=null;
    } else visibility.retained.add(state.selection);
    labelControls();
    paintLabels();
  });
  preview.addEventListener("click",()=>{
    visibility.preview=visibility.preview===state.selection?null:state.selection;
    labelControls();
    paintLabels();
  });
  function regard(id) {
    if (id===visibility.hover) return;
    visibility.hover=id;
    paintLabels();
    nativeCob?.hover(id);
  }
  chart.addEventListener("pointermove",event=>{
    if (event.pointerType!=="mouse" || event.buttons || visibility.mode==="off") return;
    regard(event.target.closest("[data-thing]")?.dataset.thing??null);
  });
  chart.addEventListener("pointerleave",()=>regard(null));
  function sourceLink(path, revision) {
    const link = element("a",{href:sourceURL(path,revision),target:"_blank",rel:"noopener"},"Exact source ↗");
    return link;
  }
  function humanRegistration(item,field) {
    if (item.id==="world") {
      const vertices = item.paths.flat();
      const span = [0,1,2].map(axis=>Math.max(...vertices.map(point=>point[axis]))-
        Math.min(...vertices.map(point=>point[axis])));
      const measure = span.reduce((volume,extent)=>volume*extent,1);
      field("The native CUBICAL",span.join(" × ")+" extents · "+measure+" cubic extents","conjoint-cubical");
      field("ONE HALF FOR HERE",measure/2+" cubic extents","conjoint-half-here");
      field("ONE HALF FOR Projectioning TOWARD HERE",
        measure/2+" cubic extents · PRETENDING that HERE stands OVER ACROSS THERE","conjoint-half-reciprocal");
      field("Signed association","The native X and Z midpoint comparisons are inspectable. The assigned signed partition and common bodily mount remain YELLOW.","conjoint-half-assignment");
    }
    const platform = geometryRegister?.platform;
    if (platform && ["table-receiver","standing-footing-1"].includes(item.id)) {
      field("Constitutional office","THE LITTLE RECEIVING PLATFORM IS A Little ROUNDING Footing.","conjoint-footing-office");
      field("Exact receiving footprint",platform.id+" · "+vector(platform.anchor)+" · "+platform.span.join(" × ")+" extents","conjoint-footing-anchor");
      field("Eighth WITHIN quarter TURN",geometryRegister.foot_turn.id+" · "+geometryRegister.foot_turn.signedDegrees+
        "° in the inherited trial. "+geometryRegister.frame_turn.id+" · "+geometryRegister.frame_turn.signedDegrees+"° in its own frame.");
      field("Signed HALF comparisons","The positive HALF remains supported. The negative HALF crosses the bore by 0.195 extent. Actual Footing motion and fitted support remain YELLOW.");
      field("Groundward Relationings","Regard the same standing circle, HERE and NEXT through their existing Groundward registrations.");
    }
    const offices = geometryRegister?.optics;
    if (offices && ["seam","eye","table-camera","main-projection","staging-projection","pointing","illumination-ray"].includes(item.id)) {
      field("Snail House Camera Eye",offices.snail.id+" · "+vector(offices.snail.point));
      field("Invariant Table Camera",offices.table.id+" · "+vector(offices.table.point));
      field("Embodied Human Eye",offices.human.id+" · "+vector(offices.human.point));
      field("Main Projectioning-er",offices.main.id+" · "+vector(offices.main.point));
      field("Pretend Projectioning-er",offices.pretend.id+" · "+vector(offices.pretend.point));
      field("Independent Ray of Light",offices.light.id+" · "+vector(offices.light.from)+" TOWARD "+vector(offices.light.toward));
      field("Pointing-able Thing",offices.pointing.id+" · "+vector(offices.pointing.point));
      field("Macaroni Tunnel Bellows Camera",offices.bellows.id+" · sections "+offices.bellows.sectionAngles.join("°, ")+"°. Eye and mount YELLOW.");
    }
  }
  function fields() {
    const item = selected();
    const position = item.chart ? item.anchor : transform(item.anchor);
    const f = item.frame ?? {origin:item.anchor,axes:[[1,0,0],[0,1,0],[0,0,1]]};
    const framePosition = item.chart ? f.origin : transform(f.origin);
    const basis = f.axes.map(([x,y,z])=>item.chart || !reversed() ? [x,y,z] : [-x,y,-z]);
    const dt = element("dl",{});
    if (item.id==="return-interval" || item.id==="return-edges" || item.id==="letter-g") {
      const letters = element("p",{class:"conjoint-shared"},snapshot.returnLetters.map(l=>l.letter+l.index).join(" · "));
      dt.append(element("dt",{},"Ordered source letters"),element("dd",{}));
      dt.lastElementChild.append(letters);
    }
    const field = (name,text,id) => {
      if (text!==undefined) dt.append(element("dt",{},name),element("dd",id?{id}:{},text));
    };
    field("Stable address","atlas:thing/"+item.id);
    if (humanAppliance) humanRegistration(item,field);
    field("Standing",item.standing);
    field("WHAT FOR",item.office);
    field("Current pose",pose().label);
    field("Signed locality",vector(position)+" · "+(item.chart??(reversed()?"NINE TOWARD ZERO":"ZERO TOWARD NINE")));
    field("Geometrical frame",vector(framePosition)+" · "+basis.map(vector).join(" / "));
    field("Dimensions",item.dimensions?.join(" · ")??"See signed source; no separate mounted extent registered.");
    const entry=snapshot.ledger?.things.find(row=>row.thing===item.id);
    field("Form",entry?.form);
    field("Ancestry",(entry?.source.revision??snapshot.inherited).slice(0,12)+" · "+item.source);
    if (item.details?.origin) field("Exact registered origin",vector(item.details.origin));
    if (item.details?.direction) field("Directed bearing vector",vector(item.details.direction));
    if (item.details?.posture) field("Embodied posture",item.details.posture);
    if (item.details?.yaw!==undefined) field("Bearing",fmt(item.details.yaw)+"° yaw · "+fmt(item.details.pitch)+"° pitch");
    if (item.details?.pivot) field("PIVOTING / PITTONING",vector(item.details.pivot)+" / "+vector(item.details.pittoning));
    if (item.details?.extent) field("Extent",fmt(item.details.extent));
    if (item.details?.offsetFromEye) field("Source offset FROM Eye",vector(item.details.offsetFromEye));
    if (item.details?.target) field("Aimed target and distance",
      vector(item.details.target)+" · "+fmt(item.details.distance??item.details.extent));
    if (item.details?.raySeparation!==undefined) field("Eye / light angle",fmt(item.details.raySeparation)+"°");
    if (item.details?.depth) field("Finite range / half-angle",fmt(item.details.depth)+" extents · "+fmt(item.details.halfAngle)+"°");
    if (item.details?.diagonal!==undefined) field("Square diagonal",fmt(item.details.diagonal)+" extents");
    if (item.details?.centerToCorner!==undefined) field("Center TO corner",fmt(item.details.centerToCorner)+" extents");
    if (item.details?.excess!==undefined) field("Radial excess",fmt(item.details.excess)+" extents");
    if (item.details?.bearing!==undefined) field("Signed corner bearing",fmt(item.details.bearing)+"° from +Z");
    if (item.details?.trial) field("Particular comparator",item.details.trial);
    for (const value of item.details?.referenceToParticular??[]) field(value.id,
      fmt(value.bearing)+"° · radius "+fmt(value.radius)+" · displacement "+vector(value.displacement));
    for (const row of item.details?.cameraHeights??[]) field("Height "+row.height,
      (row.appointed?"Appointed · ":"Trial · ")+vector(row.origin)+" · UP from COB "+row.cobSeparation);
    if (item.details?.eyeAngle!==undefined) field("Incidence to outward normal",
      "Eye "+fmt(item.details.eyeAngle)+"° · light "+fmt(item.details.lightAngle)+"°");
    for (const sample of item.details?.samples??[]) field(sample.id,
      sample.result+" · Eye "+(sample.eyeHit?.id??"clear")+
      " · light "+(sample.lightHit?.id??"clear")+" · incidence "+fmt(sample.lightIncidence)+"°");
    field("Verification",item.verification??(item.standing.includes("YELLOW")||item.standing.includes("Prospective")
      ?"YELLOW · inspectable comparison. Installed correspondence remains open."
      :"Registered fixture readback. See the source for the scope of its evidence."));
    const exact=element("details",{class:"conjoint-exact"});
    exact.append(element("summary",{},"Exact signed coordinates"),element("pre",{},JSON.stringify({
      anchor:item.anchor,frame:f,roleAnchor:position,roleBasis:basis,paths:item.paths,faces:item.faces,details:item.details},null,2)));
    const related = element("div",{class:"conjoint-related", "aria-label":"Related Things"});
    const neighbors = new Set(item.related??[]);
    if (humanAppliance && item.id==="table-receiver") {
      for (const id of ["landinging","here-approaching","next-approaching","standing-footing-1"]) neighbors.add(id);
    }
    for (const id of neighbors) {
      const action=element("button",{type:"button"},registry.get(id).name);
      action.addEventListener("click",()=>choose(id));
      related.append(action);
    }
    readback.replaceChildren(element("p",{class:"conjoint-kicker"},"OUT-Reading-Menting"),
      element("h3",{id:"conjoint-selected-name"},item.name),dt,sourceLink(item.source,entry?.source.revision),related,exact);
    if (entry) {
      const ledgerLink=button("ledger-current","Open "+entry.id+" in Ledger");
      ledgerLink.addEventListener("click",()=>ledger.open(item.id));
      readback.append(ledgerLink);
    }
    if (shownRelation) {
      const relation=snapshot.ledger.relations.find(row=>row.id===shownRelation);
      const close=button("relation-clear","Clear Relationing overlay");
      close.addEventListener("click",()=>{shownRelation=null;show();});
      readback.prepend(element("p",{},relation.id+" · "+relation.directed+" · "+relation.measurement),close);
    }
  }
  function show() {
    const p = pose();
    heading.textContent = p.label;
    cornerControls.hidden=!corner || p.id!==corner.pose;
    for (const [id,node] of cornerButtons) node.setAttribute("aria-pressed",String(cornerState[id]));
    note.textContent = [p.note,alternate()?.office].filter(Boolean).join(" ");
    shared.title = revision;
    spotlight.replaceChildren(...p.spotlight.slice(0,5).map(id=>{
      const action=element("button",{type:"button","aria-pressed":String(id===state.selection)},registry.get(id).name);
      action.addEventListener("click",()=>choose(id));
      return action;
    }));
    poseControl.value=p.id;
    alternatives.value=alternate()?.id ?? "";
    thingControl.value=state.selection;
    group.value=state.group;
    previous.disabled=state.index===0;
    next.disabled=state.index===poses.length-1;
    isolate.disabled=state.isolated||selected().paths.length===0;
    restore.disabled=!state.isolated;
    focus.disabled=selected().paths.length===0 || Boolean(humanAppliance && selected().chart);
    if (humanAppliance && selected().chart) isolate.disabled=true;
    roleLabel.textContent = (role==="atlas"?"Atlas":role.toUpperCase()) + " · " + (reversed()?"NINE TOWARD ZERO":"ZERO TOWARD NINE");
    direction.setAttribute("aria-pressed",String(reversed()));
    fields();
    labelControls();
    draw();
  }
  function saveNavigation() {
    return {view:{...state},offset:camera.offset(),section:sectional.values(),
      corner:{...cornerState},visibility:visibility.mode,bearing:showBearing,surface:surface.value,
      relation:shownRelation,traceIndex,speed:speed.value};
  }
  function restoreNavigation(location) {
    pause(); pauseTrace(); clearPicks();
    Object.assign(state,location.view);
    Object.assign(cornerState,location.corner);
    visibility.mode=location.visibility;
    showBearing=location.bearing;
    bearing.setAttribute("aria-pressed",String(showBearing));
    surface.value=location.surface;
    shownRelation=location.relation;
    traceIndex=location.traceIndex;
    speed.value=location.speed;
    sectional.restore(location.section);
    camera.restore(location.offset);
    setPose(state.index,true);
  }
  function choose(id) {
    if (!registry.has(id)) return;
    const changedChart = activeChart()!==registry.get(id).chart;
    state.worldOverview=false;
    state.selection=id;
    shownRelation=null;
    visibility.preview=null;
    if ((changedChart || state.isolated) && (!humanAppliance || !selected().chart)) {
      state.focused=true;
      camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    }
    show();
  }
  function setPose(index, preserve=false) {
    state.index=index;
    if (!preserve) state.alternative=0;
    if (pose().id!==corner?.pose) cornerState.overhead=false;
    const items=pose().alternatives;
    alternatives.hidden=!items.length;
    alternatives.replaceChildren(...items.map(item=>option(item.id,item.name)));
    if (selected().chart && !pose().spotlight.some(id=>registry.get(id).chart===selected().chart)) state.selection=pose().spotlight[0];
    if (!preserve && state.focused && !state.isolated) camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    show();
  }
  const pause = () => {
    clearInterval(timer);
    timer=undefined;
    play.textContent="Play PRETEND";
    play.setAttribute("aria-pressed","false");
  };
  function start() {
    pauseTrace();
    play.textContent="Pause PRETEND";
    play.setAttribute("aria-pressed","true");
    timer=setInterval(()=>{
      if (state.index===poses.length-1) return pause();
      setPose(state.index+1);
      if (state.index===poses.length-1) pause();
    },speed.value==="slow"?2400:1050);
  }
  const navigate = index => { pause(); pauseTrace(); setPose(index); };
  function clearPicks() {
    picks.replaceChildren();
    picks.hidden=true;
  }
  function selectAt(id, x, y) {
    if (!id) return;
    if (!nativeCob?.start(id)) {
      stage?.activate(id);
      choose(id);
    }
    const options = new Set([id]);
    document.elementsFromPoint(x,y).forEach(node=>{
      const thing=node.closest("[data-thing]");
      if (thing && chart.contains(thing)) options.add(thing.dataset.thing);
    });
    for (const {record,anchor} of drawnThings) {
      const selectedAnchor = drawnThings.find(entry=>entry.record.id===id)?.anchor;
      if (selectedAnchor && Math.hypot(...sub(anchor,selectedAnchor))<22) options.add(record.id);
    }
    const overlap=[...options].filter(value=>registry.has(value));
    picks.replaceChildren();
    if (overlap.length>1) {
      picks.append(element("strong",{},"Overlapping Things"));
      for (const value of overlap) {
        const action=element("button",{type:"button","aria-pressed":String(value===id)},registry.get(value).name);
        action.addEventListener("click",()=>{
          if (!nativeCob?.start(value)) choose(value);
          for (const button of picks.querySelectorAll("button")) button.setAttribute("aria-pressed",String(button===action));
        });
        picks.append(action);
      }
    }
    picks.hidden=overlap.length<2;
  }
  if (humanAppliance) {
    // Pointer events own picking and orbit. End the touch compatibility gesture here
    // so the next tap reaches the adjacent controls.
    chart.addEventListener("touchstart",event=>event.preventDefault(),{passive:false});
  }
  chart.addEventListener("pointerdown",event=>{
    const id=event.target.closest("[data-thing]")?.dataset.thing;
    if(event.isPrimary && event.button===0) pickGesture={id,x:event.clientX,y:event.clientY,pointer:event.pointerId};
    else pickGesture=null;
  },true);
  chart.addEventListener("pointermove",event=>{
    if (pickGesture && Math.hypot(event.clientX-pickGesture.x,event.clientY-pickGesture.y)>6) {
      pickGesture=null;
      nativeCob?.interrupt();
    }
  });
  chart.addEventListener("pointerup",event=>{
    if (pickGesture?.pointer===event.pointerId) {
      const {id}=pickGesture;
      pickGesture=null;
      if (id) selectAt(id,event.clientX,event.clientY);
      else clearPicks();
      if (id && event.pointerType==="touch" && visibility.mode==="hover") {
        visibility.preview=id;
        labelControls();
        paintLabels();
      }
    }
  });
  chart.addEventListener("pointercancel",()=>{pickGesture=null;});
  chart.addEventListener("wheel",()=>nativeCob?.interrupt(),{passive:true});
  chart.addEventListener("keydown",event=>{
    const id=event.target.closest(".conjoint-inscription, [data-native-hit]")?.dataset.thing;
    if (id && [" ","Enter"].includes(event.key)) {
      event.preventDefault();
      if (!nativeCob?.start(id)) {
        stage?.activate(id);
        choose(id);
      }
      chart.focus();
    }
  });
  previous.addEventListener("click",()=>navigate(state.index-1));
  next.addEventListener("click",()=>navigate(state.index+1));
  poseControl.addEventListener("change",()=>navigate(poses.findIndex(item=>item.id===poseControl.value)));
  alternatives.addEventListener("change",()=>{
    state.alternative=pose().alternatives.findIndex(item=>item.id===alternatives.value);
    show();
  });
  speed.addEventListener("change",()=>{if(timer){pause(); start();}});
  play.addEventListener("click",()=>timer?pause():start());
  function followMaterial() {
    const index=poses.findIndex(row=>row.id===(role==="tf" && fieldside?.qualified ? "chair-return" : "chair-staging"));
    if (index>=0) navigate(index);
    choose("chair");
  }
  function pauseTrace() {
    clearInterval(traceTimer);
    traceTimer=undefined;
    tracePlay.textContent="Trace my TERM slowly";
    tracePlay.setAttribute("aria-pressed","false");
  }
  function traceSample() {
    const count=fieldside.particular.placement.path.length;
    traceIndex=((traceIndex ?? -1)+1) % count;
    draw();
    return traceIndex===count-1;
  }
  materialInView.addEventListener("click",()=>{
    followMaterial();
    chart.focus({preventScroll:true});
  });
  sampleNext.addEventListener("click",()=>{
    if (!fieldside) return;
    if (activeChart() || traceIndex===null) followMaterial();
    pauseTrace();
    traceSample();
  });
  tracePlay.addEventListener("click",()=>{
    if (traceTimer) return pauseTrace();
    if (!fieldside) return;
    followMaterial();
    if (traceIndex===fieldside.particular.placement.path.length-1) traceIndex=null;
    if (traceSample()) return;
    tracePlay.textContent="Pause the TERM trace";
    tracePlay.setAttribute("aria-pressed","true");
    traceTimer=setInterval(()=>{ if (traceSample()) pauseTrace(); },1000);
  });
  thingControl.addEventListener("change",()=>{clearPicks(); choose(thingControl.value);});
  group.addEventListener("change",()=>{state.group=group.value; clearPicks(); show();});
  focus.addEventListener("click",()=>{
    state.worldOverview=false;
    state.focused=true;
    camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
  });
  isolate.addEventListener("click",()=>{
    if (state.worldOverview) {
      state.worldOverview=false;
      state.focused=true;
      camera.focus(selected().anchor);
    }
    state.isolated=true; clearPicks(); show();
  });
  restore.addEventListener("click",()=>{state.isolated=false; show();});
  document.getElementById("conjoint-home").addEventListener("click",()=>{
    state.focused=false;
    state.isolated=false;
    state.group="Overview";
    state.worldOverview=Boolean(selected().chart);
    cornerState.overhead=false;
    clearPicks();
    show();
  });
  setPrincipal.hidden=!snapshot.principal;
  setGround.hidden=!snapshot.groundward;
  setGround.addEventListener("click",()=>{
    navigate(poses.findIndex(row=>row.id===snapshot.groundward));
    choose("landinging");
    document.getElementById("conjoint-home").click();
  });
  setCorners.hidden=!corner;
  setCorners.addEventListener("click",()=>{
    navigate(poses.findIndex(row=>row.id===corner.pose));
    choose("corner-reference");
    document.getElementById("conjoint-home").click();
  });
  function aimOverhead(heightValue) {
    if (role==="atlas") state.reciprocal=true;
    cornerState.overhead=true;
    state.focused=false;
    camera.align(transform(corner.center),[0,1,0],false,Number(heightValue));
    show();
  }
  overhead.addEventListener("click",()=>{height.value="3";aimOverhead(3);});
  height.addEventListener("change",()=>aimOverhead(height.value));
  for (const [id,node] of cornerButtons) node.addEventListener("click",()=>{
    cornerState[id]=!cornerState[id];
    show();
  });
  setPostures.hidden=!poses.some(row=>row.id==="clasping");
  setPrincipal.addEventListener("click",()=>{
    choose("seat");
    document.getElementById("conjoint-home").click();
    navigate(0);
  });
  setPostures.addEventListener("click",()=>{
    navigate(poses.findIndex(row=>row.id==="clasping"));
    choose("human-bearing");
  });
  openLedger.addEventListener("click",()=>ledger.open());
  surface.addEventListener("change",draw);
  bearing.hidden=!registry.has("human-bearing");
  bearing.setAttribute("aria-pressed","true");
  bearing.addEventListener("click",()=>{
    showBearing=!showBearing;
    bearing.setAttribute("aria-pressed",String(showBearing));
    draw();
  });
  direction.addEventListener("click",()=>{
    state.reciprocal=!state.reciprocal;
    if (state.focused) camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    show();
  });
  home.addEventListener("click",()=>{
    pause(); pauseTrace(); clearPicks();
    stage?.reset();
    vamp?.reset();
    fountain?.reset();
    nativeCob?.reset();
    traceIndex=null;
    visibility.mode="hover";
    visibility.hover=null;
    visibility.preview=null;
    visibility.retained.clear();
    shownRelation=null;
    surface.value="filled";
    height.value="3";
    Object.assign(cornerState,{reference:true,particular:true,measures:false,overhead:false});
    showBearing=true;
    bearing.setAttribute("aria-pressed","true");
    Object.assign(state,poseAtRest(role));
    speed.value="ordinary";
    sectional?.restore();
    camera.reset();
    setPose(0);
  });
  const reconnect = () => confirm?.(result=>{
    authority.textContent = result.revision===revision && result.held===material.held && result.receipt===null
      ? "Shared Repo revision confirmed" : "Shared revision unavailable";
  });
  const initialIndex = initialPose ? poses.findIndex(row=>row.id===initialPose) : -1;
  setPose(Math.max(0,initialIndex));
  if (inspection==="groundward" && snapshot.groundward) setGround.click();
  if (inspection==="corner" && corner) setCorners.click();
  if (inspection==="posture" && !setPostures.hidden) setPostures.click();
  if (registry.has(initialThing)) choose(initialThing);
  if (inspection==="ledger") ledger?.open();
  reconnect();
  const size = new ResizeObserver(draw);
  size.observe(chart);
  return {destroy(){size.disconnect(); pause(); pauseTrace(); stage?.destroy(); vamp?.destroy(); fountain?.destroy(); nativeCob?.reset();}, reconnect,
    regardFourteenth(design) {
      fourteenth = design;
      draw();
    },
    regardStation(id) {
      if (!registry.has(id)) return false;
      if (!nativeCob?.start(id)) choose(id);
      return true;
    },
    previewWords(value){stage?.selectText(value); vamp?.previewWords(value);},
    regardVamp(authority){vamp?.readMaterial(authority); fountain?.material(authority); nativeCob?.material(authority, role);},
    regardFountain(reading){fountain?.resource(reading); nativeCob?.resource(reading);},
    fountainFashion(open){fountain?.fashion(open);},
    setRegard(next) {
      if (!humanAppliance || next===role || !["ft","tf"].includes(next)) return;
      pause(); pauseTrace(); clearPicks();
      stage?.reset();
      nativeCob?.reset();
      bearings.set(role,{traceIndex,view:{...state},offset:camera.offset(),surface:surface.value,
        section:sectional.values(),mode:visibility.mode,relation:shownRelation,corner:{...cornerState},
        bearing:showBearing});
      const earlier = bearings.get(next);
      role = next;
      traceIndex=earlier?.traceIndex ?? null;
      Object.assign(state,earlier?.view ?? poseAtRest(role));
      Object.assign(cornerState,earlier?.corner ?? {reference:true,particular:true,measures:false,overhead:false});
      showBearing=earlier?.bearing ?? true;
      bearing.setAttribute("aria-pressed",String(showBearing));
      visibility.mode=earlier?.mode ?? "hover";
      visibility.hover=null;
      visibility.preview=null;
      surface.value=earlier?.surface ?? "filled";
      sectional.restore(earlier?.section);
      shownRelation=earlier?.relation ?? null;
      if (earlier) camera.restore(earlier.offset);
      else camera.reset();
      setPose(state.index,true);
    },
    regardFieldside(standing){
      const preferential = humanAppliance && role==="ft" ? standing?.draft : standing?.standing;
      const particular = preferential ?? standing?.standing ?? standing?.draft;
      if (humanAppliance && (fieldside?.particular.term!==particular?.term ||
        fieldside?.particular.revision!==particular?.revision)) {
        pauseTrace();
        traceIndex=null;
      }
      fieldside = particular ? {particular,qualified:particular===standing.standing} : null;
      stage?.update();
      draw();
    }};
}
