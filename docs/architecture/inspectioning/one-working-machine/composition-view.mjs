import { add, sub } from "./model.mjs";
import { ledgerPresentation } from "./composition-ledger-view.mjs";
import { cameraControls, makeRoundabout } from "./roundabout.mjs";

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

export function mountComposition(root, snapshot, { role = "atlas", sourceURL, confirm, initialThing, inspection, ninthHandoff } = {}) {
  const { things, poses, material, revision, reciprocalOrigin, groups } = snapshot;
  const registry = new Map(things.map(record => [record.id,record]));
  const state = {index:0, alternative:0, selection:"seat", group:"Overview", isolated:false, focused:false, worldOverview:false, reciprocal:role==="tf"};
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
  const chart = makeSvg("svg",{id:"conjoint-scene",viewBox:"0 0 780 520",tabindex:"0","aria-label":"Select Things and orbit the Machine"});
  const geometry = makeSvg("g",{id:"conjoint-geometry"});
  const labels = makeSvg("g",{id:"conjoint-inscriptions"});
  const relationLayer=makeSvg("g",{id:"conjoint-relation"});
  chart.append(geometry,relationLayer,labels);
  const heading = element("h2",{id:"conjoint-pose-heading"});
  const note = element("p",{id:"conjoint-pose-note"});
  const shared = element("p",{class:"conjoint-shared",id:"conjoint-shared"}, revision.slice(0,12) + " · " + material.id + " · " + material.held + " · Receipt nil");
  const roleLabel = element("strong",{id:"conjoint-direction"});
  const authority = element("span",{id:"conjoint-authority",role:"status"},role === "atlas" ? "Atlas · pinned fixture" : "Connecting to shared Repo readback");
  const spotlight = element("div",{class:"conjoint-controls", "aria-label":"Things in this pose"});
  const cursor = element("p",{id:"conjoint-label-status"});
  const readback = element("section",{id:"conjoint-readback","aria-labelledby":"conjoint-selected-name"});
  const navigation = element("div",{class:"conjoint-controls","aria-label":"Inspectioning poses"});
  const previous = button("previous","Previous"), next = button("next","Next"), play = button("play","Play PRETEND");
  const home = button("return","Return to AT REST");
  const direction = button("reciprocal","Reciprocal Regarding");
  direction.hidden = role !== "atlas";
  const poseControl = select("pose","Inspectioning pose",poses.map(pose=>[pose.id,pose.label]));
  const alternatives = select("alternative","Pose alternative",[]);
  const speed = select("speed","PRETEND speed",[["ordinary","Ordinary"],["slow","PRETEND slow"]]);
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
  workspace.append(viewport,readback);
  shell.append(roleLabel,authority,shared,heading,note,entrances,cornerControls,visibilityBar,comparisons,navigation,spotlight,apparatus,cameraHost,workspace);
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
  const activeChart = () => state.worldOverview ? undefined : selected().chart;
  let timer;
  let pickGesture;
  const measure = document.createElement("canvas").getContext("2d");
  let drawnThings = [];
  let labelLayout;
  let fieldside;
  const camera = makeRoundabout(chart,snapshot.center,draw,"conjoint");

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
    if (state.isolated) return !showBearing && selection.id==="human-bearing" ? [] : [selection];
    const active = new Set([...pose().spotlight,state.selection,...selection.related??[]]);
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
  function draw() {
    const compact = chart.getBoundingClientRect().width < 550;
    const textSize = compact ? 25 : 13.5;
    const labelHeight = compact ? 33 : 22;
    measure.font = "650 "+textSize+"px system-ui";
    const projection = camera.projection(activeChart() ? 56 : cornerState.overhead ? 18 : 51,Boolean(activeChart() && reversed()));
    const project = p => projection(activeChart() ? p : transform(p));
    const inView = p => p && p[0]>=0 && p[0]<=780 && p[1]>=0 && p[1]<=520;
    const available = visibleThings();
    chart.dataset.surface=surface.value;
    drawnThings = [];
    const shapes = document.createDocumentFragment();
    labelLayout={compact,textSize,labelHeight};
    for (const record of available) {
      const shape = makeSvg("g", {"class":"conjoint-shape","data-thing":record.id, "data-group":record.group,
        "data-standing":record.standing,"data-form":record.form??"Signed geometry","aria-label":record.name});
      if (record.id==="fresh") shape.classList.add("is-fresh");
      if (record.id==="staged") shape.classList.add("is-staged");
      if (record.id==="secured") shape.classList.add("is-secured");
      if (record.id===state.selection) shape.classList.add("is-selected");
      if (surface.value==="filled") for (const panel of record.faces??[]) {
        const polygon=panel.map(project);
        if (polygon.every(Boolean)) shape.append(makeSvg("polygon",{points:polygon.map(coord).join(" ")}));
      }
      let anchor = project(record.anchor);
      for (const path of record.paths) {
        const points = path.map(project);
        if (path.length===1) {
          if (points[0]) shape.append(makeSvg("circle",{cx:points[0][0],cy:points[0][1],r:5}));
        } else if (points.every(Boolean)) {
          shape.append(makeSvg("polyline",{points:points.map(coord).join(" ")}));
        } else {
          for(let i=1;i<path.length;i++) {
            const a = activeChart() ? path[i-1] : transform(path[i-1]);
            const b = activeChart() ? path[i] : transform(path[i]);
            const segment = projection.clip(a,b);
            if (segment) shape.append(makeSvg("polyline",{points:segment.map(p=>coord(projection(p))).join(" ")}));
          }
        }
        if (!inView(anchor)) anchor = points.find(inView) ?? anchor;
      }
      if (shape.childElementCount) {
        shapes.append(shape);
        if (inView(anchor)) drawnThings.push({record,anchor});
      }
    }

    if (ninthHandoff && !activeChart()) for (const [office, world] of Object.entries(ninthHandoff)) {
      const points = world.map(project);
      if (points.every(Boolean)) shapes.append(makeSvg("polyline",{
        points:points.map(coord).join(" "),fill:"none",stroke:"#8a5e09","stroke-width":2.5,
        "stroke-dasharray":"5 4","vector-effect":"non-scaling-stroke","pointer-events":"none",
        "data-ninth-handoff":office,"data-world":JSON.stringify(world)
      }));
    }

    if (fieldside && !activeChart()) {
      const {particular, qualified} = fieldside;
      const {road, placement, term, material: authoredMaterial, revision: authoredRevision} = particular;
      const reciprocal = role==="tf" && qualified;
      for (const [office, world, color] of [
        ["road",[road.from,road.toward],"#8a5e09"],
        ["string",placement.path,"#0e665d"],
      ]) {
        const comparable = (reciprocal ? [...world].reverse() : world).map(project);
        if (comparable.every(Boolean)) shapes.append(makeSvg("polyline",{
          points:comparable.map(coord).join(" "), fill:"none",stroke:color,
          "stroke-width":office==="road" ? 2.5 : 4.5,"vector-effect":"non-scaling-stroke",
          "pointer-events":"none","data-ninth-projection":office,"data-term":term,
          "data-material":authoredMaterial,"data-authored-revision":authoredRevision,
          "data-direction":reciprocal ? "tail-to-head" : "head-to-tail","data-world":JSON.stringify(world)
        }));
      }
    }
    geometry.replaceChildren(shapes);
    geometry.querySelector(".is-selected")?.parentElement.append(geometry.querySelector(".is-selected"));
    relationLayer.replaceChildren();
    const relation=snapshot.architectureRelations?.[shownRelation];
    if (relation && !activeChart()) {
      for (const path of relation.paths) {
        const projected=path.map(project);
        if (projected.some(p=>!p)) continue;
        if (projected.length===1) relationLayer.append(makeSvg("circle",{cx:projected[0][0],cy:projected[0][1],r:7}));
        else relationLayer.append(makeSvg("polyline",{points:projected.map(coord).join(" ")}));
      }
    }
    paintLabels();
    chart.dataset.pose=pose().id;
    chart.dataset.selected=state.selection;
    chart.dataset.revision=revision;
    chart.dataset.material=material.id;
  }

  function paintLabels() {
    if (!labelLayout) return;
    const {compact,textSize,labelHeight}=labelLayout;
    const captions=document.createDocumentFragment();
    const revealed = visibility.mode === "off" ? [] : drawnThings.filter(({record}) =>
      visibility.mode === "all" || record.id===visibility.hover || record.id===visibility.preview ||
      visibility.retained.has(record.id));
    for (const shape of geometry.children) shape.classList.toggle("is-regarded",shape.dataset.thing===visibility.hover);
    // Prefer the selected and pose-addressed inscriptions. The overlap control supplies
    // direct recovery for coincident or crowded Things whose attached label needs space.
    const priority = ({record}) => record.id===state.selection?0:pose().spotlight.includes(record.id)?1:2;
    const occupied = [];
    const sorted = revealed.toSorted((a,b)=>priority(a)-priority(b));
    for (const {record,anchor:[ax,ay]} of sorted) {
      const textEstimate = measure.measureText(record.name).width;
      const width = Math.min(compact ? 730 : 460,textEstimate+15);
      const x = Math.min(776-width,Math.max(4,ax+12));
      const y = [ay-16,ay+8,ay-40,ay+32,ay-64,ay+56,ay-88,ay+80]
        .map(value=>Math.max(4,Math.min(516-labelHeight,value)))
        .find(value=>occupied.every(([xx,yy,ww])=>x+width<xx || xx+ww<x || Math.abs(value-yy)>labelHeight+1));
      // ALL remains a complete comparison even where last-resort placements overlap.
      const top=y??Math.max(4,Math.min(516-labelHeight,ay+8));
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
    const field = (name,text) => { if (text!==undefined) dt.append(element("dt",{},name),element("dd",{},text)); };
    field("Stable address","atlas:thing/"+item.id);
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
    for (const id of item.related??[]) {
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
    thingControl.value=state.selection;
    group.value=state.group;
    previous.disabled=state.index===0;
    next.disabled=state.index===poses.length-1;
    isolate.disabled=state.isolated||selected().paths.length===0;
    restore.disabled=!state.isolated;
    focus.disabled=selected().paths.length===0;
    roleLabel.textContent = (role==="atlas"?"Atlas":role.toUpperCase()) + " · " + (reversed()?"NINE TOWARD ZERO":"ZERO TOWARD NINE");
    direction.setAttribute("aria-pressed",String(reversed()));
    fields();
    labelControls();
    draw();
  }
  function choose(id) {
    if (!registry.has(id)) return;
    const changedChart = activeChart()!==registry.get(id).chart;
    state.worldOverview=false;
    state.selection=id;
    shownRelation=null;
    visibility.preview=null;
    if (changedChart || state.isolated) {
      state.focused=true;
      camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    }
    show();
  }
  function setPose(index) {
    state.index=index;
    state.alternative=0;
    if (pose().id!==corner?.pose) cornerState.overhead=false;
    const items=pose().alternatives;
    alternatives.hidden=!items.length;
    alternatives.replaceChildren(...items.map(item=>option(item.id,item.name)));
    if (selected().chart && !pose().spotlight.some(id=>registry.get(id).chart===selected().chart)) state.selection=pose().spotlight[0];
    if (state.focused && !state.isolated) camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    show();
  }
  const pause = () => {
    clearInterval(timer);
    timer=undefined;
    play.textContent="Play PRETEND";
    play.setAttribute("aria-pressed","false");
  };
  function start() {
    play.textContent="Pause PRETEND";
    play.setAttribute("aria-pressed","true");
    timer=setInterval(()=>{
      if (state.index===poses.length-1) return pause();
      setPose(state.index+1);
      if (state.index===poses.length-1) pause();
    },speed.value==="slow"?2400:1050);
  }
  const navigate = index => { pause(); setPose(index); };
  function clearPicks() {
    picks.replaceChildren();
    picks.hidden=true;
  }
  function selectAt(id, x, y) {
    if (!id) return;
    choose(id);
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
          choose(value);
          for (const button of picks.querySelectorAll("button")) button.setAttribute("aria-pressed",String(button===action));
        });
        picks.append(action);
      }
    }
    picks.hidden=overlap.length<2;
  }
  chart.addEventListener("pointerdown",event=>{
    const id=event.target.closest("[data-thing]")?.dataset.thing;
    if(event.isPrimary && event.button===0) pickGesture={id,x:event.clientX,y:event.clientY,pointer:event.pointerId};
    else pickGesture=null;
  },true);
  chart.addEventListener("pointermove",event=>{
    if (pickGesture && Math.hypot(event.clientX-pickGesture.x,event.clientY-pickGesture.y)>6) pickGesture=null;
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
  chart.addEventListener("keydown",event=>{
    const id=event.target.closest(".conjoint-inscription")?.dataset.thing;
    if (id && [" ","Enter"].includes(event.key)) {
      event.preventDefault();
      choose(id);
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
    pause(); clearPicks();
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
    Object.assign(state,{index:0,alternative:0,selection:"seat",group:"Overview",isolated:false,focused:false,worldOverview:false,reciprocal:role==="tf"});
    speed.value="ordinary";
    camera.reset();
    setPose(0);
  });
  const reconnect = () => confirm?.(result=>{
    authority.textContent = result.revision===revision && result.held===material.held && result.receipt===null
      ? "Shared Repo revision confirmed" : "Shared revision unavailable";
  });
  setPose(0);
  if (inspection==="groundward" && snapshot.groundward) setGround.click();
  if (inspection==="corner" && corner) setCorners.click();
  if (inspection==="posture" && !setPostures.hidden) setPostures.click();
  if (registry.has(initialThing)) choose(initialThing);
  if (inspection==="ledger") ledger?.open();
  reconnect();
  const size = new ResizeObserver(draw);
  size.observe(chart);
  return {destroy(){size.disconnect(); pause();}, reconnect,
    regardFieldside(standing){
      const particular = standing?.standing ?? standing?.draft;
      fieldside = particular ? {particular,qualified:standing.phase==="qualified"} : null;
      draw();
    }};
}
