import { add, sub } from "./model.mjs";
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

export function mountComposition(root, snapshot, { role = "atlas", sourceURL, confirm, initialThing } = {}) {
  const { things, poses, material, revision, reciprocalOrigin, groups } = snapshot;
  const registry = new Map(things.map(record => [record.id,record]));
  const state = {index:0, alternative:0, selection:"seat", group:"Overview", isolated:false, focused:false, worldOverview:false, reciprocal:role==="tf"};
  const shell = element("div",{class:"conjoint-shell"});
  const chart = makeSvg("svg",{id:"conjoint-scene",viewBox:"0 0 780 520",tabindex:"0","aria-label":"Select Things and orbit the Machine"});
  const geometry = makeSvg("g",{id:"conjoint-geometry"});
  const labels = makeSvg("g",{id:"conjoint-inscriptions"});
  chart.append(geometry,labels);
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
  shell.append(roleLabel,authority,shared,heading,note,navigation,spotlight,apparatus,cameraHost,workspace);
  root.replaceChildren(shell);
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
    if (state.isolated) return [selection];
    const active = new Set([...pose().spotlight,state.selection,...selection.related??[]]);
    const sameChart = things.filter(item=>item.chart === activeChart());
    if (activeChart()) return sameChart.map(item=>current(item.id));
    if (state.group === "Overview") overview.forEach(id=>active.add(id));
    else (neighborhoods[state.group]??[]).forEach(id=>active.add(id));
    return sameChart.filter(item=>active.has(item.id)||item.group===state.group||state.group==="All World Things")
      .map(item=>current(item.id));
  }
  function draw() {
    const compact = chart.getBoundingClientRect().width < 550;
    const textSize = compact ? 25 : 13.5;
    const labelHeight = compact ? 33 : 22;
    measure.font = "650 "+textSize+"px system-ui";
    const projection = camera.projection(activeChart() ? 56 : 51,Boolean(activeChart() && reversed()));
    const project = p => projection(activeChart() ? p : transform(p));
    const inView = p => p && p[0]>=0 && p[0]<=780 && p[1]>=0 && p[1]<=520;
    const available = visibleThings();
    drawnThings = [];
    const shapes = document.createDocumentFragment();
    const captions = document.createDocumentFragment();
    for (const record of available) {
      const shape = makeSvg("g", {"class":"conjoint-shape","data-thing":record.id, "data-group":record.group,
        "data-standing":record.standing,"aria-label":record.name});
      if (record.id==="fresh") shape.classList.add("is-fresh");
      if (record.id==="staged") shape.classList.add("is-staged");
      if (record.id==="secured") shape.classList.add("is-secured");
      if (record.id===state.selection) shape.classList.add("is-selected");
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

    // Prefer the selected and pose-addressed inscriptions. The overlap control supplies
    // direct recovery for coincident or crowded Things whose attached label needs space.
    const priority = ({record}) => record.id===state.selection?0:pose().spotlight.includes(record.id)?1:2;
    const occupied = [];
    const sorted = drawnThings.toSorted((a,b)=>priority(a)-priority(b));
    for (const {record,anchor:[ax,ay]} of sorted) {
      const textEstimate = measure.measureText(record.name).width;
      const width = Math.min(compact ? 730 : 460,textEstimate+15);
      const x = Math.min(776-width,Math.max(4,ax+12));
      const y = [ay-16,ay+8,ay-40,ay+32,ay-64,ay+56,ay-88,ay+80]
        .map(value=>Math.max(4,Math.min(516-labelHeight,value)))
        .find(value=>occupied.every(([xx,yy,ww])=>x+width<xx || xx+ww<x || Math.abs(value-yy)>labelHeight+1));
      if (y===undefined) continue;
      occupied.push([x,y,width]);
      const selectedLabel = record.id===state.selection;
      const inscription = makeSvg("g",{class:"conjoint-inscription"+(selectedLabel?" is-selected":""),"data-thing":record.id,
        "aria-label":record.name,role:"button",tabindex:"0"});
      inscription.append(makeSvg("line",{x1:ax,y1:ay,x2:x,y2:y+labelHeight/2}),
        makeSvg("rect",{x,y,width,height:labelHeight,rx:4}),
        makeSvg("text",{x:x+6,y:y+labelHeight*.73,style:"font-size:"+textSize+"px",...(textEstimate>width-12
          ? {textLength:width-12,lengthAdjust:"spacingAndGlyphs"} : {})},record.name));
      captions.append(inscription);
    }
    geometry.replaceChildren(shapes);
    labels.replaceChildren(captions);
    const chosenLabel=labels.querySelector(".is-selected");
    if (chosenLabel) labels.append(chosenLabel);
    geometry.querySelector(".is-selected")?.parentElement.append(geometry.querySelector(".is-selected"));
    const omitted = drawnThings.length - occupied.length;
    cursor.textContent = state.worldOverview
      ? "Machine center · the selected Thing retains its detached source chart. Focus to reopen its geometry."
      : omitted ? omitted+" crowded Inscriptionings · select geometry or a registered Thing to recover its attached label."
      : state.isolated ? "Isolated Thing · restore surroundings to inspect its Relationings." : "Select geometry or its attached Inscriptioning.";
    chart.dataset.pose=pose().id;
    chart.dataset.selected=state.selection;
    chart.dataset.revision=revision;
  }
  function sourceLink(path) {
    const link = element("a",{href:sourceURL(path),target:"_blank",rel:"noopener"},"Exact source ↗");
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
    const field = (name,text) => dt.append(element("dt",{},name),element("dd",{},text));
    field("Stable address","atlas:thing/"+item.id);
    field("Standing",item.standing);
    field("WHAT FOR",item.office);
    field("Current pose",pose().label);
    field("Signed locality",vector(position)+" · "+(item.chart??(reversed()?"NINE TOWARD ZERO":"ZERO TOWARD NINE")));
    field("Geometrical frame",vector(framePosition)+" · "+basis.map(vector).join(" / "));
    field("Dimensions",item.dimensions?.join(" · ")??"See signed source; no separate mounted extent registered.");
    field("Ancestry",snapshot.inherited.slice(0,12)+" · "+item.source);
    field("Verification",item.verification??(item.standing.includes("YELLOW")||item.standing.includes("Prospective")
      ?"YELLOW · inspectable comparison. Installed correspondence remains open."
      :"Registered fixture readback. See the source for the scope of its evidence."));
    const exact=element("details",{class:"conjoint-exact"});
    exact.append(element("summary",{},"Exact signed coordinates"),element("pre",{},JSON.stringify({
      anchor:item.anchor,frame:f,roleAnchor:position,roleBasis:basis,paths:item.paths},null,2)));
    const related = element("div",{class:"conjoint-related", "aria-label":"Related Things"});
    for (const id of item.related??[]) {
      const action=element("button",{type:"button"},registry.get(id).name);
      action.addEventListener("click",()=>choose(id));
      related.append(action);
    }
    readback.replaceChildren(element("p",{class:"conjoint-kicker"},"OUT-Reading-Menting"),
      element("h3",{id:"conjoint-selected-name"},item.name),dt,sourceLink(item.source),related,exact);
  }
  function show() {
    const p = pose();
    heading.textContent = p.label;
    note.textContent = [p.note,alternate()?.office].filter(Boolean).join(" ");
    shared.title = revision;
    spotlight.replaceChildren(...p.spotlight.map(id=>{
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
    draw();
  }
  function choose(id) {
    if (!registry.has(id)) return;
    const changedChart = activeChart()!==registry.get(id).chart;
    state.worldOverview=false;
    state.selection=id;
    if (changedChart || state.isolated) {
      state.focused=true;
      camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    }
    show();
  }
  function setPose(index) {
    state.index=index;
    state.alternative=0;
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
    clearPicks();
    show();
  });
  direction.addEventListener("click",()=>{
    state.reciprocal=!state.reciprocal;
    if (state.focused) camera.focus(selected().chart ? selected().anchor : transform(selected().anchor));
    show();
  });
  home.addEventListener("click",()=>{
    pause(); clearPicks();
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
  if (registry.has(initialThing)) choose(initialThing);
  reconnect();
  const size = new ResizeObserver(draw);
  size.observe(chart);
  return {destroy(){size.disconnect(); pause();}, reconnect};
}
