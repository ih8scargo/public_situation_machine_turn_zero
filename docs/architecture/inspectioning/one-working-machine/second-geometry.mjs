import { add, sub, times, dot, cross, norm, center } from "./model.mjs";
import { readMotor, motorInitial } from "./motor.mjs";

const worldAxes = [[1,0,0],[0,1,0],[0,0,1]];
const frame = (origin, axes=worldAxes) => ({origin,axes});
const face = points => [...points,points[0]];
const point = p => [[p]];
const ring = (origin,radius) => Array.from({length:32},(_,i)=>{
  const angle=i*Math.PI/16;
  return add(origin,[radius*Math.cos(angle),0,radius*Math.sin(angle)]);
});
const cube = (origin,side) => {
  const vertices=Array.from({length:8},(_,i)=>origin.map((value,j)=>value+((i>>j)&1 ? side/2 : -side/2)));
  const faces=[[0,2,3,1],[4,5,7,6],[0,4,6,2],[1,3,7,5],[0,1,5,4],[2,6,7,3]].map(indices=>
    indices.map(i=>vertices[i]));
  return {faces,paths:faces.map(face)};
};
const panels = (outside,inside) => outside.map((p,i)=>{
  const j=(i+1)%outside.length;
  return [p,outside[j],inside[j],inside[i]];
});
const cone = (origin,corners) => ({
  paths:[face(corners),...corners.map(p=>[origin,p])],
  faces:[corners,...corners.map((p,i)=>[origin,p,corners[(i+1)%corners.length]])]
});
const magnitude = v => Math.hypot(...v);
const degrees = n => n*180/Math.PI;
const angle = (a,b) => degrees(Math.acos(Math.max(-1,Math.min(1,dot(norm(a),norm(b))))));
const yaw = ([x,,z]) => degrees(Math.atan2(x,z));
const pitch = ([x,y,z]) => degrees(Math.atan2(y,Math.hypot(x,z)));
const coordinates = (p,f) => f.axes.map(axis=>dot(sub(p,f.origin),axis));

// Only finite boxes supplied as stock can block this comparison. Endpoints
// are excluded so arriving at the sampled surface does not occlude itself.
export function firstBoxHit(from,to,stocks) {
  const delta=sub(to,from);
  const intersections=[];
  for (const [id,{bounds:[lo,hi]}] of Object.entries(stocks)) {
    let near=-Infinity, far=Infinity;
    for (let i=0;i<3;i++) {
      if (Math.abs(delta[i])<1e-10) {
        if (from[i]<lo[i] || from[i]>hi[i]) {near=Infinity;break;}
        continue;
      }
      const a=(lo[i]-from[i])/delta[i], b=(hi[i]-from[i])/delta[i];
      near=Math.max(near,Math.min(a,b));
      far=Math.min(far,Math.max(a,b));
    }
    if (near<=far && far>1e-7 && near<1-1e-7) {
      const t=Math.max(0,near);
      intersections.push({id,t,at:add(from,times(delta,t)),startsInside:near<0});
    }
  }
  return intersections.sort((a,b)=>a.t-b.t)[0]??null;
}

function squareAt(origin,u,v,half) {
  return [[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>add(origin,add(times(u,a*half),times(v,b*half))));
}
const within = (p,f,tan,depth) => {
  const [u,v,n]=coordinates(p,f);
  return n>=0 && n<=depth+1e-8 && Math.abs(u)<=tan*n+1e-8 && Math.abs(v)<=tan*n+1e-8;
};
const source = {
  compare:"../four-and-four/README.md",
  posture:"../recovering-the-furnished-appliance.md",
  optics:"../machine-atlas/third/conjoint-inspectioning.md#regarding-and-weather",
  camera:"../machine-atlas/third/ninth-perch-seam-and-table.md",
  stack:"../machine-atlas/third/registering-from-here/README.md#7-reciprocal-re-step-and-table-standing",
  casing:"../../geometry/one-cubical-doorway-v13-2026-11-17.md",
  motor:"motor-witness.json",
  aperture:"../../constitutional-operationings/aperture-and-seam.md"
};

export function addSecondComposition(snapshot,{motor,world,perch,reference,cabinet,rearSupport,prior,v12}) {
  const thing = new Map(snapshot.things.map(row=>[row.id,row]));
  function furnish(id,name,group,form,paths,anchor,office,origin,extra={}) {
    const existing=thing.get(id);
    thing.set(id,{...existing,id,name,group,form,paths,anchor,office,source:origin,
      standing:"Source-backed comparison",...extra});
  }
  const table=perch.table;
  const tableAxis=frame(table.center,[[1,0,0],[0,0,-1],[0,1,0]]);
  const tableBottom=world.stock["cb:table"].bounds[0][1];
  const top=[table.center[0],table.top,table.center[2]], base=[table.center[0],tableBottom,table.center[2]];
  const outer=ring(top,table.radius), inner=ring(top,table.boreRadius);
  const bottomOuter=ring(base,table.radius), bottomInner=ring(base,table.boreRadius);
  furnish("table","RE-Surfacing Table","LONGHOUSE","Annular stock",
    [outer,inner,bottomOuter,bottomInner].map(face),top,
    "Native circular receiving stock. THREE across independently of the two Fashioning measures. The central bore remains open.",
    source.camera,{frame:tableAxis,dimensions:["Diameter THREE",".32 extent bore radius",".04 extent thickness"],
      faces:[...panels(outer,inner),...panels(bottomOuter,bottomInner),...panels(outer,bottomOuter),...panels(inner,bottomInner)],
      related:["table-supports","table-bore","pp-computer","roundabout-gallery","table-camera","cob-table-through"]});
  furnish("table-bore","Table central bore and UP axle reference","LONGHOUSE","Bore boundary",
    [face(inner),face(bottomInner),[base,top]],table.center,
    "Open bore around the Table's signed +Y reference axis. Keep it separate from the square axle at the Seat.",source.camera,
    {frame:tableAxis,dimensions:["Bore radius .32"],related:["table","axle"]});
  furnish("pp-computer","Pretend Pretend Terrestrial Computer","Projectioning","CUBICAL volume",
    [],[table.center[0],table.center[1]-1.5,table.center[2]],
    "THREE CUBICAL OVER ACROSS holds the Segmentationing STAGING FOR STANDING and participates in continuous WEDGING. This comparison stacks it under the Table datum. Exact common mount and load path remain YELLOW.",
    source.stack,{...cube([table.center[0],table.center[1]-1.5,table.center[2]],3),
      standing:"Appointed volume · YELLOW common mounting",dimensions:["3 × 3 × 3 extents"],
      related:["quadrangling","table","staging-segmentation","main-projection","rp-computer","ball","staged"]});
  const fourOrigin=reference.central.origin;
  furnish("quadrangling","THE LAWFUL QUADRANGLING MENTING · FOUR CUBICAL","Machine","CUBICAL volume",
    [],fourOrigin,"A complete FOUR volume FOR Resolutioning THROUGH the Projectioning Crossing. Centered on the historical G03 comparison plane for simultaneous Regarding. Face, center, actual PITTONING and signed common mount remain distinct.",
    source.compare,{...cube(fourOrigin,4),standing:"Appointed volume · YELLOW common mounting",
      dimensions:["4 × 4 × 4 extents"],frame:frame(fourOrigin),related:["here-square","pp-computer","ball","table","six","seven"]});
  const cabinetFaces=cabinet.source_mesh.faces.map(indices=>indices.map(i=>cabinet.source_mesh.vertices[i]));
  furnish("rp-computer","Real Pretend Terrestrial Computer · Groundward FROM","Projectioning","Cabinet comparison",
    cabinetFaces.map(face),center(cabinet.source_mesh.vertices),
    "The under-Seat v13 cabinet is a finite comparison for Groundward FROM. Source called it Pretend TC; mapping that cabinet to this office, File File custody and actual load remain YELLOW.",
    source.casing,{faces:cabinetFaces,standing:"Historical cabinet · YELLOW office mapping",
      dimensions:[".80 × .73 × .80 source envelope",".20 × .20 axle bore"],
      related:["axle","seat","pp-computer","groundward-file"]});
  const support=outer.filter((_,i)=>i%8===4).map(p=>[p[0],tableBottom,p[2]]);
  furnish("table-supports","Table's four independent supporting points","LONGHOUSE","Four contact markers",
    support.map(p=>[p]),base,
    "Appointed four independent supports. Four diametrically indexed rim markers identify the contact inquiry; their positions and load paths are unresolved. The separate two-support v13 extension cannot supply these four mounts.",
    source.camera,{standing:"Appointed independent support · YELLOW contact positions",related:["table","pp-computer","rear-support-trial"]});
  furnish("table-camera","Immovable overhead Camera","Projectioning","Directed datum",
    [[perch.invariantCamera.provisionalWorldMapping,table.center]],perch.invariantCamera.provisionalWorldMapping,
    "Fixed THREE UP from the Table THREE datum. Downward datum line supplies the signed reference; focal axis, intrinsics and installed position need separate registration.",source.camera,
    {frame:frame(perch.invariantCamera.provisionalWorldMapping),dimensions:["THREE extents UP"],related:["table","cob-table-through","main-projection"]});
  const cobLevel=add(table.center,[0,1,0]);
  furnish("cob-table-through","COB · UP ONE and THROUGH comparison","Material","Signed interval",
    [[add(cobLevel,[-1.5,0,0]),cobLevel,add(cobLevel,[1.5,0,0])]],cobLevel,
    "COB UP ONE at the Table datum. Both sides of the overhead reference are exposed on the native Table X diameter as a particular comparison. Appointed THROUGH frame, extent and fit remain YELLOW.",
    source.camera,{standing:"Appointed UP ONE · YELLOW THROUGH mount",related:["cob","table-camera","table"]});
  const rearFaces=rearSupport.source_mesh.faces.map(indices=>indices.map(i=>rearSupport.source_mesh.vertices[i]));
  furnish("rear-support-trial","Table extension · v13 pair of supports","LONGHOUSE","Finite stock comparison",
    rearFaces.map(face),center(rearSupport.source_mesh.vertices),
    "Two finite supports for the v13 rear extension. This historical witness cannot substitute for the four independent contacts of the circular Table.",
    source.casing,{faces:rearFaces,standing:"Historical · detached two-support trial",related:["table-supports","table"]});
  const receivers=perch.materialWitnesses;
  const tableTarget=receivers.tableReceiver?.origin??[top[0]+.75,top[1],top[2]];
  const footprint=squareAt(tableTarget,[1,0,0],[0,0,-1],.125);
  furnish("table-receiver","Native Table-side receiving footprint trial","LONGHOUSE","Finite surface comparison",
    [face(footprint)],tableTarget,"Inherited .25 square profile is compared to the native rim and bore. Finite receiver and handoff remain YELLOW.",
    source.camera,{faces:[footprint],standing:"Historical receiving trial · YELLOW",related:["table","table-bore","cob"]});
  const bar=[[2.65,1.75,-3.4],[3.35,1.75,-3.4]];
  furnish("transverse-support","Transverse swing support · retained span","Human Motor","Signed line",
    [bar],center(bar),"Earlier .70 +X line follows the Seat-back upper edge. Load and full-width SEAM correspondence remain YELLOW.",
    source.aperture,{dimensions:[".70 extents"],related:["seat","seam","here-square"]});
  furnish("mobile-regarding","ROUNDABOUT Regarding · alternate Snail House Stand","Human Motor","Directed datum",
    [[[7.4,1.7,-2.8],perch.holly.crown]],[7.4,1.7,-2.8],
    "Historical Holly Tree check: alternate probe clears the two native boxes. A supported mobile Regarding Stand, access and path remain YELLOW.",
    source.camera,{standing:"Historical comparison · mobile Stand YELLOW",related:["table-camera","eye"]});
  const crossingAnchor=thing.get("ball").anchor;
  const projectionEnd=thing.get("longhouse-wall").anchor;
  furnish("main-projection","Main Projectioning Thing · OVER ACROSS","Projectioning","Reference office",
    [[crossingAnchor,projectionEnd]],crossingAnchor,
    "Continuously furnishes the reference WEDGING in cahoots with the Pretend Pretend Terrestrial Computer, independently of material Standing. The line compares Crossing and STAGING references; the physical origin is unestablished.",
    source.stack,{standing:"Appointed Projectioning office · YELLOW origin and dimensions",related:["pp-computer","staging-segmentation","table-camera"]});
  const staged=thing.get("longhouse-wall");
  furnish("staging-segmentation","Segmentationing · STAGING FOR STANDING","Projectioning","Finite surface comparison",
    staged.paths,staged.anchor,"An existing LONGHOUSE receiver chart makes the standing surface available before authorship and beside material UP FOR STAGING. Its common mounting to the THREE CUBICAL remains YELLOW.",
    source.stack,{faces:staged.paths.map(p=>p.slice(0,-1)),related:["pp-computer","main-projection","staged","fresh"]});

  const mm=motor.composition;
  const sourcePoint=mm.tube.marking.atCage;
  const materialNormal=mm.tube.marking.materialFrame.axes[2];
  const fixedPlane=thing.get("here-square").paths[0].slice(0,-1);
  const witnessTarget=neutralTarget(motor.neutral);
  const throughPoint=add(mm.monitor.origin,[0,0,.34]);
  const candidates=[
    {id:"native-monitor", point:[...mm.monitor.origin.slice(0,2),world.stock["cb:monitor"].bounds[0][2]],normal:[0,0,-1]},
    {id:"beyond-native-monitor",point:throughPoint,normal:[0,0,-1]},
    {id:"monitor-edge-offset-trial",point:[4.24,1.5,-.9],normal:[0,0,-1]},
    {id:"CUBICAL-Letter-Cage",point:sourcePoint,normal:materialNormal},
    {id:"Pointing-able-Thing",point:mm.closure.bend,normal:motor.neutral.n},
    {id:"finite-JANUSITE-section",point:mm.tube.course[4].point,normal:mm.tube.course[4].tangent??materialNormal},
    {id:"fresh-IN-Stringing-Menting-extent",point:witnessTarget,normal:[0,0,-1]},
    ...fixedPlane.map((p,i)=>({id:"HERE-corner-"+(i+1),point:p,normal:[0,0,1]}))
  ];
  const relevantStock=Object.fromEntries(["cb:seat","cb:seat-back","cb:monitor","cb:glass","cb:square-axle"]
    .map(id=>[id,world.stock[id]]));
  function neutralTarget(ref) {
    return add(ref.ray[0],times(ref.n,1.8));
  }
  function optical(ref,posture,oblique=false) {
    const [eye]=ref.ray;
    const bearing=ref.n;
    const regardingDepth=2.6;
    const tan=mm.side/(2*mm.reach);
    const regardFrame=frame(eye,[ref.u,ref.v,bearing]);
    const regardingCorners=squareAt(add(eye,times(bearing,regardingDepth)),ref.u,ref.v,tan*regardingDepth);
    // An explicit exploratory comparison: World shoulder offset is retained;
    // its aim can be inspected separately from placement and head motion.
    const emitter=add(mm.eye,[oblique?.68:.38,.23,-.34]);
    const target=add(eye,times(bearing,1.8));
    const lightAxis=norm(sub(target,emitter)), lightU=norm(cross(worldAxes[1],lightAxis));
    const lightV=cross(lightAxis,lightU), lightFrame=frame(emitter,[lightU,lightV,lightAxis]);
    const lightDepth=2.8, lightTan=oblique?.62:.92;
    const lightCorners=squareAt(add(emitter,times(lightAxis,lightDepth)),lightU,lightV,lightTan*lightDepth);
    const samples=candidates.map(({id,point:targetPoint,normal})=>{
      const eyeHit=firstBoxHit(eye,targetPoint,relevantStock);
      const lightHit=firstBoxHit(emitter,targetPoint,relevantStock);
      const inRegarding=within(targetPoint,regardFrame,tan,regardingDepth);
      const inLight=within(targetPoint,lightFrame,lightTan,lightDepth);
      const visible=inRegarding&&!eyeHit, lit=inLight&&!lightHit;
      return {id,point:targetPoint,normal,inRegarding,inLight,eyeHit,lightHit,visible,lit,
        result:visible?(lit?"Visible and directly illuminated":"Geometrically visible · no direct illumination"):
          lit?"Illuminated · unavailable FROM Eye":(eyeHit?"Occluded FROM Eye":"Outside Eye comparison"),
        eyeIncidence:angle(normal,sub(eye,targetPoint)),lightIncidence:angle(normal,sub(emitter,targetPoint))};
    });
    const centerline=[eye,ref.c], extended=[eye,add(eye,times(bearing,1.3))];
    const arrowTip=extended[1], flank=add(arrowTip,times(bearing,-.16));
    const arrow=[extended,[add(flank,times(ref.u,.085)),arrowTip,add(flank,times(ref.u,-.085))]];
    const regard={posture,origin:eye,direction:bearing,extent:1.3,yaw:yaw(bearing),pitch:pitch(bearing),
      reference: motor.neutral.ray, pivot:ref.pivot,pittoning:mm.sacral,
      variance:sub(eye,motor.neutral.ray[0]),angularVariance:angle(bearing,motor.neutral.n)};
    const light={posture,origin:emitter,offsetFromEye:sub(emitter,eye),target,direction:lightAxis,
      distance:magnitude(sub(target,emitter)),depth:lightDepth,halfAngle:degrees(Math.atan(lightTan)),
      corners:lightCorners,raySeparation:angle(lightAxis,bearing),targetNormal:materialNormal,
      incidenceNormalAnchor:sourcePoint,samples};
    const label=p=>({anchor:p});
    return {
      "eye":{paths:point(eye),anchor:eye,frame:regardFrame},
      "square":{paths:[face(ref.corners)],faces:[ref.corners],anchor:ref.c,frame:frame(ref.c,[ref.u,ref.v,ref.n])},
      "regarding-ray":{paths:[centerline],anchor:ref.c,frame:regardFrame,details:{...regard,extent:magnitude(sub(ref.c,eye))}},
      "human-bearing":{paths:arrow,anchor:arrowTip,frame:regardFrame,details:regard},
      "regarding-volume":{...cone(eye,regardingCorners),...label(center(regardingCorners)),frame:regardFrame,
        details:{origin:eye,depth:regardingDepth,halfAngle:degrees(Math.atan(tan)),corners:regardingCorners,samples}},
      "staging-projection":{paths:point(emitter),...label(emitter),frame:lightFrame},
      "illumination-ray":{paths:[[emitter,target]],...label(center([emitter,target])),frame:lightFrame,details:light},
      "illuminating-wedging":{...cone(emitter,lightCorners),...label(center(lightCorners)),frame:lightFrame,details:light},
      "material-normal":{paths:[[sourcePoint,add(sourcePoint,times(materialNormal,.42))]],anchor:sourcePoint,
        details:{origin:sourcePoint,direction:materialNormal,eyeAngle:angle(materialNormal,sub(eye,sourcePoint)),
          lightAngle:angle(materialNormal,sub(emitter,sourcePoint)),posture}},
      "regarding-extent":{paths:point(target),anchor:target},
      "light-received":{paths:[[sourcePoint,eye]],anchor:center([eye,sourcePoint]),details:{witness:samples.find(sample=>sample.id==="CUBICAL-Letter-Cage")}},
      ...Object.fromEntries([[regardingCorners,eye,"regarding"],[lightCorners,emitter,"light"]].flatMap(([corners,origin,id])=>
        corners.map((corner,i)=>[id+"-boundary-"+(i+1),{paths:[[origin,corner]],anchor:center([origin,corner]),
          details:{origin,direction:norm(sub(corner,origin)),extent:magnitude(sub(corner,origin)),target:corner}}])))
    };
  }
  const onward=readMotor(mm,{...motorInitial,yaw:12,pitch:-8}).regard;
  const opticalFixtures=[
    ["clasping","CLASPING",motor.neutral],
    ["un-clasping","UN-CLASPING",motor.swept],
    ["common-onward","COMMON ONWARD",onward]
  ];
  const retained=optical(motor.neutral,"CLASPING");
  furnish("human","Constitutioning Human · seated anatomical witness","Human Motor","Articulated comparison",
    [mm.points.slice(1,6)],mm.points[4],"Persistent Seat, proposed conditional sacral PITTONING, and seated Neck, Head and Eye proxies. Source does not measure the Human's complete anatomy.",source.motor,
    {related:["seat","neck","eye","head","sacral","posture-attachment","human-bearing"]});
  furnish("posture-attachment","CLASPING · near reference attachment","Human Motor","Attachment comparison",
    [[mm.points[4],motor.neutral.c]],motor.neutral.c,"Attached source readback at the near reference. UN-CLASPING omits this connection while preserving purchase and mounted reference.",source.posture,
    {related:["seat","square","purchase"]});
  furnish("human-bearing","Human bearing FOR Regarding","Human Motor","Directed arrow",[],mm.eye,
    "Seated Eye and embodied PIVOTING supply the arrow. The external Viewer reads it from its own pose.",source.motor,retained["human-bearing"]);
  furnish("regarding-volume","Volume FOR Regarding · candidate boundary Rays","Human Motor","Comparison region",[],mm.eye,
    "Candidate full region through the trial carried Square. FOUR HERE, the .50 Eye offset, 1.80 trial Square and 2.40 × 1.80 monitor are separate. The Motor derived 1.80 from the smaller monitor dimension as a comparison choice.",source.motor,
    {...retained["regarding-volume"],related:["here-square","square","monitor","pointing","regarding-extent"]});
  furnish("pointing","Pointing-able Thing · retained bend","Material","Point",point(mm.closure.bend),mm.closure.bend,
    "Retained distinct boundary for the constrained Ray FOR Appointmenting and Stringing.",source.motor,
    {related:["appointment-ray","regarding-volume","ribbon-return"]});
  furnish("regarding-extent","IN-Stringing-Menting · candidate terminal extent","Material","Point",[],witnessTarget,
    "Comparison target at the end of the aim sample. It advances no held extent.",source.motor,retained["regarding-extent"]);
  furnish("staging-projection","THIS ONE PRETEND PROJECTIONING-ER THING · shoulder-side","Projectioning","Proposed emitter",[],mm.eye,
    "Accompanying illumination comparator over the shoulder. The Eye receives light, and the actual monitor emits its computational Presentationing. Exact linkage, offset and optics remain YELLOW.",
    source.optics,{...retained["staging-projection"],standing:"Historical shoulder office · proposed illuminator",related:["illumination-ray","eye","illuminating-wedging"]});
  furnish("illumination-ray","Ray of Light · incident comparison","Projectioning","Directed ray",[],mm.eye,
    "Separate source, aim, incidence and distance. Sampling confirms finite box obstructions only. Surface response and calibrated optics remain YELLOW.",source.optics,
    {...retained["illumination-ray"],related:["illuminating-wedging","regarding-ray","material-normal","light-received"]});
  furnish("illuminating-wedging","Illuminating WEDGING · shoulder-side comparison","Projectioning","Comparison region",[],mm.eye,
    "Independent finite angular envelope beside the region FOR Regarding. Coverage uses signed half planes and finite source stock. There is no inferred rigid linkage or reflection law.",source.optics,
    {...retained["illuminating-wedging"],related:["illumination-ray","regarding-volume","globe-obstruction"]});
  const boundaryIds=[];
  for (const [id,office,related] of [["regarding","Regarding","regarding-volume"],["light","Illuminating","illuminating-wedging"]]) {
    for (let i=1;i<=4;i++) {
      const key=id+"-boundary-"+i;
      boundaryIds.push(key);
      furnish(key,office+" boundary Ray "+i,"Projectioning","Directed ray",[],mm.eye,
        "Selectable signed side of the finite "+office+" comparison. The sampled boundary carries no installed optical law.",
        id==="regarding"?source.motor:source.optics,{...retained[key],related:[related]});
    }
    thing.get(related).related.push(...boundaryIds.slice(-4));
  }
  furnish("material-normal","Material face normal · ordered R witness","Material","Directed ray",[],sourcePoint,
    "Native material frame normal. Compare signed Eye and illumination incidence independently of the historical 45° outbearing and actual framing TURN.",source.motor,retained["material-normal"]);
  furnish("light-received","Surface TOWARD Eye · received-course inquiry","Projectioning","Directed ray",[],sourcePoint,
    "Return line from the selected material sample. A clear geometric course establishes no coefficient, reflection or visible brightness.",source.optics,retained["light-received"]);
  furnish("globe-obstruction","Native Glass and monitor · optical envelope controls","Refusals","Reference envelopes",
    [...thing.get("glass").paths,...thing.get("monitor").paths],mm.monitor.origin,
    "Known finite boxes classify Eye and source obstructions, independent of SVG order or external clipping.",source.camera,
    {related:["glass","monitor","illumination-ray"]});
  furnish("outbearing-45","FORTY-FIVE-degree inherited outbearing","Projectioning","Directed datum",
    [[mm.seat,mm.worldZERO]],mm.worldZERO,"Independent −45° DOWN signed comparator with equal UP/OUT component magnitudes. Neither lamp offset, illumination incidence nor Framing TURN is appointed by this bearing.",source.camera,
    {details:{direction:norm(sub(mm.worldZERO,mm.seat)),degrees:-45}});

  const chairPoint=projectionEnd;
  furnish("ordinary-folder","Ordinary File Folder · chair source fixture","Material","Source locality",point(mm.monitor.origin),mm.monitor.origin,
    "An ordinary folder can supply a chair reference during ordinary Computering. Distinct from the GROUNDING EN-STANDING-MENTING File Folder.",source.camera);
  furnish("groundward-file","GROUNDING EN-STANDING-MENTING File Folder · FROM","Material","Source locality",point(thing.get("gallery-floor").anchor),thing.get("gallery-floor").anchor,
    "Groundward FROM Standing of continuing File File material. The public fixture carries no operative resource grant.",source.camera,{related:["rp-computer","ordinary-folder"]});
  const chairGlyph=[[0,0],[0,.42],[.24,.42],[.24,.22],[.57,.22],[.57,0],[.51,0],[.51,.15],[.06,.15],[.06,0],[0,0]]
    .map(([x,y])=>add(chairPoint,[x,y,0]));
  furnish("chair","C-H-A-I-R · ordinary draft / retained THERE comparison","Material","Read-only illustrative marking",
    [chairGlyph],chairPoint,"The fixture shows a typed word and a chair picture. Ordinary autosaving and qualified Standing are separate offices. The same marking remains available after RE-REGARDING elsewhere.",
    source.camera,{standing:"PRETEND · ordinary draft comparison",related:["ordinary-folder","groundward-file","pointer","staged","secured"]});

  // A common centered chart compares equal-size reference outlines only.
  // The small rigid and transverse trials carry no historical deformation law.
  const cornerOffsets=[[1.5,0,1.5],[-1.5,0,1.5],[-1.5,0,-1.5],[1.5,0,-1.5]];
  const cornerPoints=cornerOffsets.map(offset=>add(table.center,offset));
  const corners=cornerPoints.map((position,i)=>{
    const offset=cornerOffsets[i], distance=magnitude(offset), bearing=yaw(offset);
    const radial=add(table.center,times(offset,table.radius/distance));
    return {id:"table-corner-"+(i+1),position,distance,bearing,radial,excess:distance-table.radius};
  });
  const compareCorner=(kind)=>{
    const a=15*Math.PI/180;
    return cornerOffsets.map(([x,y,z])=>kind==="turn"
      ? add(table.center,[x*Math.cos(a)+z*Math.sin(a),y,z*Math.cos(a)-x*Math.sin(a)])
      : add(table.center,[1.12*x+.10*z,y,.90*z]));
  };
  const detailFor=(samples,name)=>({invariant:cornerPoints,trial:name,
    referenceToParticular:samples.map((p,i)=>({id:corners[i].id,position:p,
      bearing:yaw(sub(p,table.center)),radius:magnitude(sub(p,table.center)),
      displacement:sub(p,cornerPoints[i])}))});
  const radial=corners.map(row=>[table.center,row.radial,row.position]);
  furnish("corner-reference","Invariant SIX · THREE square face comparison","LONGHOUSE","Finite surface comparison",
    [face(cornerPoints)],table.center,
    "Equal-scale transverse face in the Table datum comparison. The square extends past the circle at all four corners. Actual signed stack mounting remains YELLOW.",
    source.stack,{details:{side:3,diameter:3,radius:1.5,diagonal:Math.sqrt(18),
      centerToCorner:Math.sqrt(4.5),excess:Math.sqrt(4.5)-1.5,corners},
      related:["pp-computer","table","corner-particular","corner-radial","corner-diagonal"]});
  for(const corner of corners) furnish(corner.id,"Invariant corner "+corner.id.at(-1),"LONGHOUSE","Point",
    point(corner.position),corner.position,"Absolute bearing is measured from +Z toward +X. All four corners are 45° from their adjoining principal axes.",
    source.stack,{details:corner,related:["corner-reference","corner-radial"]});
  for (let i=0;i<4;i++) furnish("table-edge-"+(i+1),"Invariant THREE face edge "+(i+1),"LONGHOUSE","Line",
    [[cornerPoints[i],cornerPoints[(i+1)%4]]],center([cornerPoints[i],cornerPoints[(i+1)%4]]),
    "One full side of the square comparison. Inspect the tangent coincidence in the centered transverse chart.",
    source.stack,{dimensions:["THREE extents"],related:["corner-reference","table"]});
  furnish("corner-radial","Radial corner excess · four bearings","LONGHOUSE","Measuring lines",
    radial,table.center,"Center, circle on each ray, and the invariant corner are separate. Each corner is √4.5 from center and exceeds the circle by √4.5 − 1.5.",
    source.stack,{details:{corners},related:["corner-reference","corner-diagonal"]});
  furnish("corner-diagonal","Square diagonals · equal-scale comparison","LONGHOUSE","Measuring lines",
    [[cornerPoints[0],cornerPoints[2]],[cornerPoints[1],cornerPoints[3]]],table.center,
    "The diagonals each measure √18. The reference does not change when the external Viewer PIVOTS.",
    source.stack,{details:{diagonal:Math.sqrt(18)},related:["corner-reference","corner-radial"]});
  const turn=compareCorner("turn"), transverse=compareCorner("transverse");
  furnish("corner-particular","SEVEN · particular corner registration comparison","LONGHOUSE","Finite surface comparison",
    [face(turn)],table.center,
    "A rigid 15° TURN changes bearings at constant radius. The separate explicit transverse specimen changes radii and displacements. Which, if either, corresponds to the recovered historical law remains YELLOW.",
    source.stack,{details:detailFor(turn,"Rigid TURN · 15°"),related:["corner-reference","seven","corner-diagonal"]});
  const stageInside=squareAt(add(thing.get("pp-computer").anchor,[0,.45,0]),[1,0,0],[0,0,1],.6);
  furnish("distributed-staging","Interior Segmentationing · distributed WEDGING comparison","Projectioning","Finite surface comparison",
    [face(stageInside)],center(stageInside),"A local plate inside the proposed THREE volume. It is a distributed correspondence comparison FOR the held STAGING office; exact size and placement remain YELLOW.",
    source.stack,{faces:[stageInside],standing:"Proposed · YELLOW interior fit",related:["pp-computer","staging-segmentation","distributed-wedging"]});
  const wedgeExit=staged.paths[0].slice(0,-1);
  const wedgeFaces=panels(stageInside,wedgeExit);
  furnish("distributed-wedging","Architectural WEDGING standing OUT FROM THREE","Projectioning","Comparison region",
    [face(stageInside),face(wedgeExit),...stageInside.map((p,i)=>[p,wedgeExit[i]])],center(wedgeExit),
    "Distributed patch-to-patch correspondence FOR continuous Fashioning in cahoots with the Main Projectioning Thing. This bounded World comparison is separate from the Eye's Regarding and shoulder-side illuminating regions. It supplies no physical clear passage or optical law.",
    source.stack,{faces:wedgeFaces,standing:"Proposed · YELLOW common WEDGING law",
      related:["pp-computer","main-projection","distributed-staging","quadrangling","ball","rp-computer","corner-reference"]});
  const cameraHeights=[1,2,3,4].map(height=>({height,origin:add(table.center,[0,height,0]),
    cobSeparation:height-1,absoluteExtentBelow:3,appointed:height===3}));
  furnish("camera-height-study","Camera heights ONE / TWO / THREE / FOUR","Projectioning","Reference points",
    cameraHeights.map(row=>[row.origin]),cameraHeights[2].origin,
    "Height ONE equals the COB datum elevation. THREE is the appointed reference; other heights are comparisons. Symmetry of +THREE and −THREE supplies no optical or constitutional law.",
    source.camera,{details:{cameraHeights},related:["table-camera","cob-table-through","corner-reference","pp-computer"]});
  const cornerGroup=["pp-computer","table","table-supports","quadrangling","table-camera","cob","cob-table-through",
    "corner-reference","corner-particular","corner-radial","corner-diagonal","distributed-wedging","distributed-staging",
    "camera-height-study",...corners.map(row=>row.id),...corners.map((_,i)=>"table-edge-"+(i+1))];
  const cornerPose={id:"corner-circle",label:"Corner-to-circle · SIX THROUGH SEVEN",spotlight:cornerGroup,
    note:"Centered THREE-by-THREE and THREE diameter compare at equal scale. The radial excess is a Resolutioning witness; common mounting and the earlier DEFORMATIONING law remain YELLOW.",
    overrides:{},alternatives:[{id:"turn",name:"Particular comparison · rigid 15° TURN"},
      {id:"transverse",name:"Particular comparison · transverse specimen",
        overrides:{"corner-particular":{paths:[face(transverse)],details:detailFor(transverse,"Explicit affine comparison")}}}]};
  snapshot.cornerComparison={pose:cornerPose.id,center:table.center,cameraHeights,referenceIds:["corner-reference",...corners.map(row=>row.id),
    ...corners.map((_,i)=>"table-edge-"+(i+1))],particularId:"corner-particular",measureIds:["corner-radial","corner-diagonal"]};
  const landingSource="../../geometry/room-from-here-v12-2026-11-17.md";
  const landingNative=v12.circular_offices.find(row=>row.id==="cb:standing-circle");
  const groundCenter=landingNative.center;
  const sectorPaths=v12.sectors.flatMap(row=>row.lines);
  const landingParts=v12.sectors.map((row,index)=>{
    const id="standing-sector-"+(index+1);
    furnish(id,"Groundward Landinging · sector "+(index+1),"Human Motor","Circular sector boundary",
      [[groundCenter,...row.lines[0],groundCenter]],center(row.lines[0]),
      "Exact v12 rim samples in an EIGHT AROUND ABOUT register. The floor-through-wall WEDGING law and physical curvature retain YELLOW.",
      landingSource,{details:{sector:row.evidence,sourceIdentity:row.id},related:["landinging"]});
    return id;
  });
  furnish("landinging","THIS ONE STANDINGING LANDINGING","Human Motor","Circular Groundward reference",
    sectorPaths,groundCenter,
    "Circular seated locality FROM HERE around the Groundward axle foot. EIGHT sectors supply the appointed Groundward WEDGING register. Native trial radius 1.5; physical outer radius and floor thickness remain YELLOW.",
    landingSource,{frame:frame(groundCenter,[[1,0,0],[0,0,-1],[0,1,0]]),
      standing:"Appointed circular office · native signed reference · YELLOW physical survey",
      dimensions:["1.5 native trial radius","8 sectors · 45° each"],details:{center:groundCenter,radius:landingNative.radius,sectors:landingParts},
      related:["seat","groundward-zero","world-zero","seated-one","axle","here-approaching","next-approaching",
        "groundward-wedging","groundward-column","rp-computer","table",...landingParts]});
  furnish("here-approaching","THIS HERE APPROACHING LANDINGING · historical Groundward chart","Human Motor","Finite square reference",
    [face([[0,0,-6],[6,0,-6],[6,0,0],[0,0,0]])],[3,0,-3],
    "R01 persistent HERE approach. This workshop SIX chart is independent of the circular Landinging FROM UPON and the later invariant FOUR aperture chart.",
    "../../geometry/human-here-landingings.md",{standing:"Historical comparison · YELLOW HERE/NEXT interlock",related:["landinging","here-square","next-approaching"]});
  furnish("next-approaching","THIS NEXT APPROACHING LANDINGING · historical Groundward chart","Human Motor","Finite square reference",
    [face([[0,0,0],[6,0,0],[6,0,6],[0,0,6]])],[3,0,3],
    "R01 retains the differentiated square OVER ACROSS and provisional interlock. This source SIX chart does not enlarge the current FOUR TOWARD aperture.",
    "../../geometry/human-here-landingings.md",{standing:"Historical comparison · YELLOW common mount",related:["landinging","here-approaching","quadrangling"]});
  const nativePost=world.fixed.post;
  furnish("groundward-column","Continuous HERE pillar · native reference","Human Motor","Signed line",
    [nativePost],center(nativePost),"Groundward ZERO TO SIX is continuous. Keep the Seat ONE, pointing office, THREE and SIX separate. The native post and older rear-pillar chart carry distinct readings.",
    "../../geometry/human-here-landingings.md",{dimensions:["SIX vertically"],related:["landinging","groundward-zero","seat","axle"]});
  furnish("groundward-wedging","Floor THROUGH wall · Groundward WEDGING references","Human Motor","Separate signed boundaries",
    [sectorPaths[0],nativePost],groundCenter,
    "The inherited 45° sector and native vertical reference expose the proposed floor THROUGH wall correspondence. They supply no occupied link or acquired extent.",
    landingSource,{standing:"Appointed WEDGING reference · YELLOW junction",related:["landinging","groundward-column","distributed-wedging"]});
  for (const [index,f] of prior.assembly.footings.entries()) furnish("standing-footing-"+(index+1),f.id,"Material","Finite platform witness",
    [face(f.platform)],f.contact,"Retained directional witness at "+f.station+". Distinguish capacity, earlier trial qualification and an actually furnished RE-STEP.",
    "operating-witness.json",{faces:[f.platform],standing:"Historical directional witness",details:{station:f.station,phase:f.phase,contact:f.contact},
      related:["landinging","next-approaching","tube"]});
  const sixTableSquare=squareAt(table.center,[1,0,0],[0,0,-1],3);
  const measureAcross=[[table.center[0]+1.5,table.center[1],table.center[2]],[table.center[0]+3,table.center[1],table.center[2]]];
  furnish("table-six-wedging","THREE circle THROUGHBY SIX · Table WEDGING comparison","LONGHOUSE","Plan WEDGING comparison",
    [face(sixTableSquare),face(ring(table.center,1.5)),measureAcross],table.center,
    "An earlier centered plan shows the THREE diameter within a SIX reference with 1.5 extent to each side. Presented at the native Table datum for equal-scale comparison only. Physical correspondence, occupied path and load remain YELLOW.",
    "../../../workshop-three-extent-resurfacing-table.md",{standing:"Historical centered trial · YELLOW common mount",
      details:{squareSide:6,diameter:3,oneSideMargin:1.5},related:["table","six","landinging","corner-reference"]});
  const groundPose={id:"groundward-foundations",label:"Groundward commencement · both circles",overrides:{},alternatives:[],
    note:"EIGHT Groundward sectors around the axle foot. The circular Table stands at its own THREE datum. Open the THREE–SIX comparison for its separate plan witness.",
    spotlight:["landinging","groundward-zero","world-zero","seated-one","seat","axle","rp-computer","table",
      "here-approaching","next-approaching","table-six-wedging","groundward-column","groundward-wedging",
      ...landingParts,...prior.assembly.footings.map((_,i)=>"standing-footing-"+(i+1))]};
  snapshot.groundward=groundPose.id;
  const principal=["seat","landinging","human","rp-computer","pp-computer","quadrangling","table","table-supports","table-bore",
    "roundabout-gallery","main-projection","table-camera","cob","cob-table-through","here-square","monitor",
    "human-bearing","regarding-volume","illumination-ray","illuminating-wedging"];
  const optics=["human","seat","human-bearing","posture-attachment","sacral","neck","head","eye","square","here-square",
    "monitor","regarding-ray","regarding-volume","illumination-ray","illuminating-wedging","staging-projection",
    "pointing","material-normal","light-received","outbearing-45","regarding-extent",...boundaryIds];
  const poses=opticalFixtures.map(([id,label,ref])=>{
    const overrides=optical(ref,label);
    overrides.human={paths:[[...mm.points.slice(1,5),ref.ray[0]]]};
    if (id!=="clasping") overrides["posture-attachment"]={paths:[],standing:id==="common-onward"
      ? "YELLOW · COMMON ONWARD attachment unresolved" : "UN-CLASPING · attachment released"};
    const rest=id==="clasping";
    return {id,label,spotlight:optics,
      note:rest?"Attached near reference. Seated body, Eye, FOUR chart and monitor remain independently registered.":
        id==="un-clasping"?"Released attachment, retained Seat and purchase. Signed 30°/20° Motor sweep is an illustrative embodied comparison.":
          "Candidate 12°/−8° Motor pose. COMMON ONWARD retains its unresolved attachment and return mechanism.",
      overrides,alternatives:[{id:"direct",name:"Direct illumination comparison"},
        {id:"oblique",name:"Oblique illumination comparison",overrides:optical(ref,label,true)}]};
  });
  const chairPoses=[
    ["chair-draft","Ordinary draft · C-H-A-I-R",["chair","ordinary-folder","computer"],"The Human types C-H-A-I-R and reads a chair picture from an ordinary folder. Ordinary draft custody and automatic saving are illustrated."],
    ["chair-staging","Chair · Pointer and STAGING",["chair","pointer","staged","fresh","groundward-file"],"Compare fresh authored Stringing, resource Pointer, material TOWARD STAGING FROM DOWN UNDER, and material already UP FOR STAGING."],
    ["chair-return","Chair · RE-REGARDING THERE",["chair","secured","staging-segmentation"],"Qualified RE-STEP could furnish Standing. In this PRETEND comparison the same chair remains standing THERE through Regard elsewhere. No receipt was earned."]
  ].map(([id,label,spotlight,note])=>({id,label,spotlight,note,overrides:{chair:{standing:"PRETEND · "+label}},alternatives:[]}));
  const [rest]=snapshot.poses;
  Object.entries(retained).forEach(([id,values])=>Object.assign(thing.get(id),values));
  rest.spotlight=principal;
  const swept=poses[1].overrides;
  const regardPose=snapshot.poses.find(row=>row.id==="regarding");
  Object.assign(regardPose.overrides,swept);
  regardPose.spotlight=[...new Set([...regardPose.spotlight,"human-bearing","illumination-ray"])];
  snapshot.things=[...thing.values()];
  snapshot.poses.push(...poses,...chairPoses,cornerPose,groundPose);
  snapshot.principal=principal;
  snapshot.architectureRelations={
    "AR-01":{from:"table",to:"pp-computer",relation:"OVER · independent support",paths:[[table.center,thing.get("pp-computer").anchor]]},
    "AR-02":{from:"table",to:"table-supports",relation:"UPON four independent contacts",paths:point(base).concat(support.map(p=>[p]))},
    "AR-03":{from:"table",to:"table-camera",relation:"THREE UP FROM table datum",paths:[[table.center,perch.invariantCamera.provisionalWorldMapping]]},
    "AR-04":{from:"quadrangling",to:"here-square",relation:"Shared FOUR face metric; common mounting YELLOW",paths:[face(fixedPlane)]},
    "AR-05":{from:"pp-computer",to:"staging-segmentation",relation:"Holds STAGING FOR STANDING; common mounting YELLOW",paths:staged.paths},
    "AR-06":{from:"main-projection",to:"pp-computer",relation:"Conjoint WEDGING FOR fashioning; optical origin YELLOW",paths:[[crossingAnchor,projectionEnd]]},
    "AR-07":{from:"table",to:"cob-table-through",relation:"UP ONE FROM Table datum",paths:[[table.center,cobLevel]]},
    "AR-08":{from:"eye",to:"square",relation:"AT REST .50 directed comparison",paths:[motor.neutral.ray]},
    "AR-09":{from:"rp-computer",to:"axle",relation:"v13 separate cabinet retains axle bore",paths:thing.get("axle").paths},
    "AR-10":{from:"pp-computer",to:"table",relation:"Corner-to-circle · invariant radial excess and signed corner bearings",paths:radial},
    "AR-11":{from:"corner-reference",to:"corner-particular",relation:"SIX reference to SEVEN registration · bounded comparison",paths:cornerPoints.map((p,i)=>[p,turn[i]])},
    "AR-12":{from:"distributed-staging",to:"distributed-wedging",relation:"Distributed architectural WEDGING stands OUT FROM THREE",paths:stageInside.map((p,i)=>[p,wedgeExit[i]])},
    "AR-13":{from:"landinging",to:"seat",relation:"Seated ONE UP from circular Groundward axle locality",paths:[[groundCenter,mm.seat]]},
    "AR-14":{from:"landinging",to:"groundward-wedging",relation:"Eight circular sectors supply Groundward WEDGING reference",paths:sectorPaths},
    "AR-15":{from:"table",to:"six",relation:"THREE circumference within centered SIX · bounded WEDGING plan",paths:[face(sixTableSquare),face(ring(table.center,1.5)),measureAcross]},
    "AR-16":{from:"landinging",to:"table",relation:"Two distinct circular localities FROM Groundward toward OVER ACROSS",paths:[[groundCenter,table.center]]},
    "AR-17":{from:"here-square",to:"seven",relation:"Directed A and B on retained FOUR comparison",paths:[[fixedPlane[0],fixedPlane[2]],[fixedPlane[3],fixedPlane[1]]]},
    "AR-18":{from:"head-string",to:"interim-tail",relation:"Closure retains exact Head and interim Tail",paths:[[mm.closure.head,mm.closure.bend,mm.closure.tail]]},
    "AR-19":{from:"near-plane",to:"monitor",relation:"Separate Shell and monitor · signed depth",paths:[[[3,2.4,-2.5],mm.monitor.origin]]},
    "AR-20":{from:"bridge",to:"longhouse-wall",relation:"Independent Bridge and LONGHOUSE receiver · unjoined",paths:[...thing.get("bridge").paths,...staged.paths]},
    "AR-21":{from:"letter",to:"leading-toe",relation:"Ordered trailing-to-leading letter remains addressed",paths:[[mm.tube.marking.trailing,mm.tube.marking.atCage,mm.tube.marking.leading]]},
    "AR-22":{from:"landinging",to:"standing-footing-1",relation:"Groundward circle precedes qualified Footing · separate witnesses",paths:[...sectorPaths,[prior.assembly.footings[0].contact]]},
    "AR-23":{from:"seam",to:"here-square",relation:"Constitutional SEAM FOUR and physical transverse comparator",paths:[...thing.get("seam").paths,...thing.get("here-square").paths]}
  };
}
