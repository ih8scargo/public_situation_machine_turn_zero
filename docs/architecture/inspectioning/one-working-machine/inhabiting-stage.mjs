import { add, sub, times } from "./model.mjs";

const localities = ["world", "here-approaching", "standing-footing-1", "standing-footing-2",
  "standing-footing-3", "standing-footing-4", "next-approaching", "gallery-door", "gallery-floor"];
const rounded = value => Number(value.toFixed(6));
const coordinate = point => "(" + point.map(rounded).join(", ") + ")";
const lineLength = vector => Math.hypot(...vector);
const dot = (a,b) => a.reduce((sum,value,index)=>sum+value*b[index],0);
const unit = vector => {
  const length = lineLength(vector);
  return length>0 ? times(vector,1/length) : null;
};
const direction = (from,toward) => unit(sub(toward,from));
const degrees = (a,b) => a && b ? Math.acos(Math.max(-1,Math.min(1,dot(a,b))))*180/Math.PI : null;

/** The mounted monitor remains distinct from the constitutional FOUR SEAM. */
export function apertureRegistration(snapshot, registration) {
  const records = new Map(snapshot.things.map(record=>[record.id,record]));
  const {seam, outbearing, measures} = registration ?? {};
  const monitor = records.get("monitor");
  if (!seam?.from || !seam?.toward || !seam?.midpoint || !monitor?.frame ||
      !measures?.cross?.corners?.length || !measures?.crossing?.corners?.length ||
      !outbearing?.perch?.path?.length) return null;
  // The actual flat monitor's measured face is projected onto its own registered
  // invariant mid-plane. The upper PERCH remains a separate signed comparison.
  const nativeFace = monitor.paths.flat();
  const corners = [[Math.min,Math.min],[Math.max,Math.min],[Math.max,Math.max],[Math.min,Math.max]]
    .map(([x,y])=>[x(...nativeFace.map(point=>point[0])),
      y(...nativeFace.map(point=>point[1])), monitor.frame.origin[2]]);
  const fullWidth = [seam.from,seam.toward];
  const monitorBar = records.get("seam")?.paths?.[0];
  if (!monitorBar?.length) return null;
  return {
    ninth:[...corners,corners[0]], fullWidth, monitorBar, perch:outbearing.perch.path,
    cross:[...measures.cross.corners,measures.cross.corners[0]],
    crossing:[...measures.crossing.corners,measures.crossing.corners[0]],
    center:seam.midpoint, crossCenter:measures.cross.center,
    xtTowardsYt:[measures.crossing.corners[3],measures.crossing.corners[1]],
    from:seam.from, toward:seam.toward, width:seam.width, monitorSource:monitor.source,
  };
}

/** A displacement for the COB's readback. Its subject keeps its entire source chart. */
export function pocketingGeometry(record,destination,width) {
  if (!record?.anchor || !destination || record.chart) return null;
  const samples = (record.paths ?? []).flat();
  if (!samples.length) return null;
  const extent = Math.max(...[0,1,2].map(axis=>{
    const ordinates=samples.map(point=>point[axis]);
    return Math.max(...ordinates)-Math.min(...ordinates);
  }));
  const scale = extent>0 ? Math.min(1,width/extent) : 1;
  const copy = point => add(destination,times(sub(point,record.anchor),scale));
  return {scale, paths:record.paths.map(path=>path.map(copy)), source:record.anchor, destination};
}

export function nextLocality(records,id,step) {
  const available = localities.filter(address=>records.has(address));
  const index = available.indexOf(id);
  if (![-1,1].includes(step) || !available.length) return null;
  if (index<0) return step===1 ? available[0] : null;
  return available[index+step] ?? null;
}

/** A visibility inquiry formed from signed rays. This does not model physical light response. */
export function shimmerReading({pointing, target, eyeRay, lightRay, seated, normal, pivotRate}) {
  const candidate = direction(pointing,target);
  const eye = direction(...eyeRay);
  const light = direction(...lightRay);
  const perpendicular = unit(normal);
  const incidence = degrees(candidate,light);
  const eyeSeparation = degrees(candidate,eye);
  const halfSpace = perpendicular ? dot(sub(target,seated),perpendicular) : null;
  if (!candidate || incidence===null || eyeSeparation===null || halfSpace===null) return null;
  const rate = Number.isFinite(pivotRate) ? Math.min(360,Math.max(0,pivotRate)) : 0;
  // The comparison cone contracts during faster PIVOTING. Its bounds are an
  // ordinary PRETEND finding aid. A physical field or visibility law is YELLOW.
  const cone = 82 - 28*(rate/360);
  return {available:eyeSeparation<=cone && incidence<=120 && halfSpace>=0,
    eyeSeparation:rounded(eyeSeparation), incidence:rounded(incidence),
    halfSpace:rounded(halfSpace), pivotRate:rounded(rate), cone:rounded(cone)};
}

/** Both end outlines use the inherited TWO Cross basis, with a bounded prospective
 * widening. The syntax remains a PRETEND comparison of registered localities. */
export function wedgingComparison(from,toward,stage,cone=82) {
  const across = Math.max(54,Math.min(82,cone))/82;
  const frame = stage.cross.slice(0,4).map(point=>sub(point,stage.crossCenter));
  const head = frame.map(offset=>add(from,times(offset,.16)));
  const tail = frame.map(offset=>add(toward,times(offset,.32*across)));
  return [[...head,head[0]],[...tail,tail[0]],...head.map((point,i)=>[point,tail[i]])];
}

export function mountInhabitingStage({root,chart,viewport,snapshot,registration,redraw,
    reading, selectedAddress, enlargeWorld, becomeCross, relinquishVamp, saveRegard, restoreRegard, presentPose, element, makeSvg, sourceURL}) {
  const records = new Map(snapshot.things.map(record=>[record.id,record]));
  const inheritance = new Map((snapshot.ledger?.things ?? []).map(row=>[row.thing,row]));
  const stage = apertureRegistration(snapshot,registration);
  const localGeometry = makeSvg("g",{id:"appliance-registered-stage","aria-label":"Continuing registered STAGING"});
  // All ordinary roles share this layer. It stays on top of the World readback
  // while the camera and section controls retain their own scope.
  chart.append(localGeometry);
  let current = null, prior = null, returnTo = null, words = "";
  let pivotRate = 0, shimmer = false, frozen = false, comparison = false;
  let gesture = null;
  const controls = element("div",{class:"conjoint-controls inhabiting-controls","aria-label":"COB and bounded Regarding"});
  const button = (id,label)=>element("button",{id,type:"button"},label);
  const elect = button("cob-elect","Regard selected through the COB");
  const world = button("cob-elect-world","Regard Native World EIGHT");
  const forward = button("cob-along","Regard TOWARD next Footing");
  const reverse = button("cob-reverse","Reverse Bearing");
  const release = button("cob-release","Relinquish this Regarding");
  const returnButton = button("cob-return","Return to prior Regarding");
  const fashion = button("cob-fashion","Fashion through the SEAM");
  const glimmer = button("cob-shimmer","Inspect SHIMMERING");
  const hold = button("cob-shimmer-hold","Hold this SHIMMERING");
  const common = button("cob-common-onward","Regard COMMON ONWARD");
  const thumb = button("cob-thumb","Thumb strip · sweep or press to hold");
  thumb.setAttribute("aria-describedby","cob-input-note");
  const inputNote = element("span",{id:"cob-input-note",class:"inhabiting-help"},
    "Sweep once along or back for a bounded Regarding. Hold uses the same control by touch, pointer or keyboard.");
  const live = element("output",{id:"cob-standing","aria-live":"polite",class:"inhabiting-help"});
  controls.append(world,elect,forward,reverse,release,returnButton,fashion,common,glimmer,hold,thumb,inputNote,live);
  const pocket = element("section",{id:"cob-presentation",class:"cob-pocketing",hidden:"",
    "aria-label":"This particular COB Presentationing"});
  const title = element("h3",{id:"cob-particular-name"});
  const summary = element("p",{id:"cob-out-reading"});
  const provenance = element("details",{class:"cob-provenance"});
  const proof = element("div",{id:"cob-exact-reading"});
  const related = element("div",{id:"cob-available-relations",class:"cob-relations"});
  provenance.append(element("summary",{},"Exact Relationings and source"),proof,related);
  pocket.append(title,summary,provenance);

  const pair = element("section",{id:"cob-common-presentation",class:"cob-common-pair",
    "aria-label":"One COB · two offices in COMMON ONWARD",hidden:""});
  const cob = records.get("cob");
  const onwardOffice = (id,label,relation,description) => {
    const box = element("article",{id,"data-cob":cob?.id ?? "", "data-relation":relation?.id ?? ""});
    const rendered = makeSvg("svg",{viewBox:"0 0 184 65","aria-label":"Registered signed path, flat World X and Y"});
    if (relation?.paths?.[0]?.length) {
      const points = relation.paths[0];
      const u = points.map(point=>point[0]);
      const v = points.map(point=>point[1]);
      const bounds = [Math.min(...u),Math.min(...v)];
      const scale = Math.min(161/(Math.max(...u)-bounds[0] || 1),45/(Math.max(...v)-bounds[1] || 1));
      rendered.append(makeSvg("polyline",{points:points.map(point=>[
        10+(point[0]-bounds[0])*scale,54-(point[1]-bounds[1])*scale].join(",")).join(" "),
        "data-world":JSON.stringify(points)}));
    }
    box.append(element("strong",{},label),rendered,element("p",{},description));
    return box;
  };
  const postures = element("div",{class:"cob-common-scope cob-postures","aria-label":"Inherited posture witnesses"});
  for (const [id,name] of [["clasping","CLASPING"],["un-clasping","UN-CLASPING"],["common-onward","COMMON ONWARD"]]) {
    const control=button("cob-posture-"+id,name);
    control.addEventListener("click",()=>presentPose(id));
    postures.append(control);
  }
  pair.append(postures,
    onwardOffice("cob-onward-offering","THIS ONE FURNISHING TRAVERSALING COB",
      {...snapshot.architectureRelations?.["AR-18"],id:"AR-18"},
      "Head, retained bend and interim Tail · AR-18."),
    onwardOffice("cob-onward-receiving","THIS ONE TRAVERSALING FURNISHING COB",
      {...snapshot.architectureRelations?.["AR-21"],id:"AR-21"},
      "Receiving and leading Toe witnesses · AR-21."),
    element("p",{class:"cob-common-scope"},"One COB. CLASPING and UN-CLASPING retain their distinct attachments. Conjoint mounted correspondence YELLOW."));
  viewport.append(pocket,pair);

  function renderReading() {
    pocket.hidden = !current;
    if (!current) return;
    const item=records.get(current);
    const source=inheritance.get(current)?.source;
    const position=coordinate(item.anchor);
    title.textContent=item.name;
    summary.textContent=item.standing+" · "+item.office;
    const status=reading();
    const relation=Object.values(snapshot.architectureRelations ?? {})
      .find(row=>row.from===current || row.to===current);
    const relationScope=relation ? relation.directed : null;
    proof.replaceChildren(
      element("p",{}, "FROM "+position+" · "+(item.chart ?? "native World")+" · "+status.bearing),
      element("p",{}, "STANDING "+records.get("landinging")?.name+" · HERE "+
        records.get("here-approaching")?.name+" · NEXT "+records.get("next-approaching")?.name),
      element("p",{}, status.material
        ? status.material.term+" · TURN "+status.material.turn+" · custody remains with its exact retained material."
        : "No particular TERM or TURN is elected by this Regarding."),
      element("p",{}, relationScope ?? (item.chart
        ? "Detached chart. Common World mount YELLOW."
        : "Registered address is available. A fitted connection through the displayed Footings remains separately YELLOW.")),
      element("a",{href:sourceURL(item.source,source?.revision),target:"_blank",rel:"noopener"},
        (source?.revision ?? snapshot.inherited).slice(0,12)+" · "+item.source)
    );
    if (current==="world") {
      const samples = item.paths.flat();
      const extent = [0,1,2].map(axis=>Math.max(...samples.map(point=>point[axis]))-
        Math.min(...samples.map(point=>point[axis])));
      const half = extent.reduce((volume,value)=>volume*value,1)/2;
      proof.prepend(element("p",{id:"cob-cubical-halves"},extent.join(" × ")+" · "+half+
        " cubic extents each. ONE HALF FOR HERE · ONE HALF FOR Projectioning TOWARD HERE. Signed assignment YELLOW."));
    }
    related.replaceChildren(...[...new Set([...(item.related ?? []), nextLocality(records,current,1),
      ...(current==="world" ? ["here-square","monitor","gallery-door"] : [])])]
      .filter(id=>id && id!==current && records.has(id)).slice(0,4).map(id=>{
        const control=button("cob-related-"+id,records.get(id).name);
        control.addEventListener("click",()=>activate(id));
        return control;
      }));
  }

  function activate(id) {
    if (!records.has(id)) return;
    if (!current && !returnTo) returnTo=saveRegard();
    prior=current;
    current=id;
    frozen=false;
    renderReading();
    redraw();
  }
  function step(move) {
    const next=nextLocality(records,current,move);
    if (next) activate(next);
  }
  function clear(restore) {
    current=null;
    prior=null;
    shimmer=frozen=comparison=false;
    pivotRate=0;
    pocket.hidden=true;
    pair.hidden=true;
    if (restore && returnTo) {
      const location=returnTo;
      returnTo=null;
      restoreRegard(location);
    } else {
      if (restore) returnTo=null;
      redraw();
    }
  }

  const selectText = text=> {
    words=String(text ?? "");
    redraw();
  };
  const pointAt = event=> {
    if (event.detail?.thing) activate(event.detail.thing);
  };
  root.addEventListener("human-machine-regard",pointAt);
  elect.addEventListener("click",()=>activate(selectedAddress()));
  world.addEventListener("click",event=>{
    activate("world");
    enlargeWorld?.(event);
  });
  forward.addEventListener("click",()=>step(1));
  reverse.addEventListener("click",()=>step(-1));
  release.addEventListener("click",()=>{clear(false);relinquishVamp?.();});
  returnButton.addEventListener("click",()=>{clear(true);relinquishVamp?.();});
  fashion.addEventListener("click",event=>{
    becomeCross?.(event);
    chart.dispatchEvent(new CustomEvent("machine:open-fashion",{bubbles:true}));
  });
  common.addEventListener("click",()=>{
    comparison=!comparison;
    pair.hidden=!comparison;
    if (comparison) {
      if (!returnTo) returnTo=saveRegard();
      presentPose("common-onward");
    }
    redraw();
  });
  glimmer.addEventListener("click",()=>{shimmer=!shimmer;frozen=false;redraw();});
  const toggleHold=()=>{ if (shimmer) {frozen=!frozen;redraw();} };
  hold.addEventListener("click",toggleHold);
  // This strip has one bounded Pointer Events gesture. Suppress its compatibility
  // touch gesture so a tap after a sweep reaches the next downstage control.
  thumb.addEventListener("touchstart",event=>event.preventDefault(),{passive:false});
  thumb.addEventListener("pointerdown",event=>{
    if (!event.isPrimary || event.button!==0) return;
    gesture={x:event.clientX,time:event.timeStamp};
    thumb.setPointerCapture(event.pointerId);
  });
  thumb.addEventListener("pointerup",event=>{
    if (!gesture) return;
    const distance=event.clientX-gesture.x;
    const elapsed=Math.max(48,event.timeStamp-gesture.time);
    gesture=null;
    if (Math.abs(distance)>=22) {
      if (!frozen) pivotRate=Math.min(360,Math.abs(distance)*.48/elapsed*1000);
      step(Math.sign(distance));
      redraw();
    } else toggleHold();
  });
  thumb.addEventListener("pointercancel",()=>{gesture=null;});
  thumb.addEventListener("click",event=>{if (event.detail===0) toggleHold();});

  function draw(project) {
    localGeometry.replaceChildren();
    chart.dataset.applianceNinth=stage ? "retained" : "missing";
    chart.dataset.cobParticular=current ?? "";
    glimmer.setAttribute("aria-pressed",String(shimmer));
    hold.setAttribute("aria-pressed",String(frozen));
    common.setAttribute("aria-pressed",String(comparison));
    release.disabled=!current && !comparison && !shimmer;
    returnButton.disabled=!returnTo && !current && !shimmer && !comparison;
    reverse.disabled=!nextLocality(records,current,-1);
    forward.disabled=!nextLocality(records,current,1);
    hold.disabled=!shimmer;
    const status = current ? "COB · "+records.get(current).name+" coming TOWARD HERE."
      : "STEADY PLUS STEADY · Ready FOR Regarding.";
    if (live.textContent!==status) live.textContent=status;
    if (!stage) return;

    const taggedLine = (parent,id,points,source,scope,extra={})=>{
      const projected=points.map(project);
      const attributes={id,"data-world":JSON.stringify(points),"data-source":source,"data-scope":scope,
        "vector-effect":"non-scaling-stroke",...extra};
      if (projected.every(Boolean)) {
        parent.append(makeSvg("polyline",{...attributes,points:projected.map(point=>point.map(rounded).join(",")).join(" ")}));
      } else parent.append(makeSvg("g",{...attributes,"data-clipped":"true"}));
    };
    taggedLine(localGeometry,"appliance-ninth",stage.ninth,stage.monitorSource,
      "NINTH flat monitor witness; Upper PERCH and actual mounting YELLOW");
    taggedLine(localGeometry,"appliance-ninth-perch",stage.perch,"perch-plates/measurements.json#/perchTrial/ray",
      "Registered signed upper PERCH comparison; mounted opening YELLOW");
    taggedLine(localGeometry,"appliance-seam",stage.fullWidth,"ninth-geometry-witness.json#/optics/seam",
      "Constitutional FOUR SEAM, distinct from finite monitor witness");
    taggedLine(localGeometry,"appliance-transverse-bar",stage.monitorBar,"composition.json#/things/seam",
      "Finite transverse monitor bar measured at FOUR SEAM center; common mounted extent YELLOW");
    const ninthAddress=project(stage.ninth[2]);
    if (ninthAddress) localGeometry.append(makeSvg("text",{
      id:"appliance-ninth-inscription",x:rounded(ninthAddress[0]+9),y:rounded(ninthAddress[1]-9)
    },"NINTH · Flat witness"));
    for (const [address,name] of [["landinging","standing"],["here-approaching","here"],["next-approaching","next"]]) {
      const site=records.get(address);
      const point=site && project(site.anchor);
      if (point) localGeometry.append(makeSvg("circle",{
        id:"appliance-"+name+"-landinging",cx:rounded(point[0]),cy:rounded(point[1]),r:3.25,
        "data-world":JSON.stringify(site.anchor),"data-source":site.source,"aria-label":site.name
      }));
    }
    taggedLine(localGeometry,"appliance-projectioning-cross",stage.cross,"ninth-geometry-witness.json#/measures/cross",
      "TWO Projectioning Cross, grounded in its own SEAM chart");
    taggedLine(localGeometry,"appliance-projectioning-crossing",stage.crossing,
      "ninth-geometry-witness.json#/measures/crossing","FOUR Crossing on its own constitutional HERE chart");
    taggedLine(localGeometry,"appliance-xt-toward-yt",stage.xtTowardsYt,
      "ninth-geometry-witness.json#/road","Directed diagonal B; exact constitutional HERE chart");
    const issued=words || reading().material?.text;
    const origin=project(stage.crossCenter);
    if (issued && origin && Math.abs(origin[0]-390)<345 && Math.abs(origin[1]-390)<347) {
      const text=issued.length>122 ? issued.slice(0,121)+"…" : issued;
      localGeometry.append(makeSvg("text",{id:"cob-authored-words",x:rounded(origin[0]),y:rounded(origin[1]-14),
        "text-anchor":"middle","data-world":JSON.stringify(stage.crossCenter),
        "data-standing":"Particular present readback · no qualification by Regarding"},text));
    }
    if (!current) return;
    const item=records.get(current);
    const geometry = pocketingGeometry(item,stage.crossCenter,stage.width*.58);
    if (geometry) {
      const shown=makeSvg("g",{id:"cob-world-projection","data-thing-source":item.id,
        "data-source-world":JSON.stringify(item.anchor),"data-world":JSON.stringify(stage.crossCenter),
        "data-scale":geometry.scale,"data-scope":"Bounded COB readback; originating Thing stays registered"});
      for (const [index,path] of geometry.paths.entries()) {
        if (path.length===1) {
          const point=project(path[0]);
          if (point) shown.append(makeSvg("circle",{cx:point[0],cy:point[1],r:4}));
        } else taggedLine(shown,"cob-copied-edge-"+index,path,item.source,"Presentationing copy only");
      }
      localGeometry.append(shown);
    }
    const originThing = prior && records.get(prior);
    const bounded = [originThing?.anchor ?? item.anchor, item.anchor, stage.crossCenter]
      .filter((point,index,points)=>index===0 || point.some((value,axis)=>value!==points[index-1][axis]));
    if (!item.chart && !originThing?.chart && bounded.length>1) {
      taggedLine(localGeometry,"cob-stringing",bounded,item.source,
        "Bounded source-to-HERE chord through registered addresses; occupied joint YELLOW",
        {"data-source-thing":originThing?.id ?? item.id,"data-target-thing":item.id});
    }
    const nextId=nextLocality(records,item.id,1);
    const target=nextId && records.get(nextId);
    if (!target || item.chart) return;
    const rayPath=records.get("regarding-ray")?.paths?.[0];
    const lightPath=records.get("illumination-ray")?.paths?.[0];
    const seat=records.get("seat");
    const pointing=records.get("pointing");
    const read = shimmer && rayPath && lightPath && seat && pointing
      ? shimmerReading({pointing:pointing.anchor,target:target.anchor,eyeRay:rayPath,
        lightRay:lightPath,seated:seat.anchor,normal:records.get("monitor").frame.axes[2],pivotRate})
      : null;
    taggedLine(localGeometry,"cob-wedging",[item.anchor,target.anchor],
      target.source,"Prospective signed Bearing FOR Regarding; held material and TURN stand",
      {"data-toward":target.id,"data-shimmer":read ? (read.available ? "available" : "withheld") : "steady",
        ...(read?{"data-shimmer-reading":JSON.stringify(read)}:{})});
    const wedge = makeSvg("g",{id:"cob-wedging-volume","data-toward":target.id});
    wedgingComparison(item.anchor,target.anchor,stage,read?.cone).forEach((path,index)=>{
      taggedLine(wedge,"cob-wedge-edge-"+index,path,"ninth-geometry-witness.json#/measures/cross",
        "Bounded widening in the signed TWO Cross basis; mounting and occupied shape YELLOW");
    });
    localGeometry.append(wedge);
    if (read) live.textContent = status+" Next "+target.name+" · "+
      (read.available?"available":"withheld by the comparison")+" · PIVOTING "+read.pivotRate+
      "°/s · Eye separation "+read.eyeSeparation+"° · independent light incidence "+read.incidence+"°.";
  }
  return {controls,draw,activate,reset(){returnTo=null;clear(false);},selectText,update:renderReading,destroy(){
    root.removeEventListener("human-machine-regard",pointAt);
  }};
}
