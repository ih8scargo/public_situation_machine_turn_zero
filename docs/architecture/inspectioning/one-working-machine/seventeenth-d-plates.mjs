import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";
import {architecture,authority,events,frozenLedger,frozenMoment,predecessor,specimens} from "./seventeenth-d-turn.mjs";
import {dot,loop} from "./seventeenth-d-material.mjs";
import {regardingBasis} from "./seventeenth-b-perspectives.mjs";

const ledger=frozenLedger();
const atlas=architecture;
const width=1180, panelWidth=556, panelHeight=327, header=140;
const plan=regardingBasis("plan","ft"), elevation=regardingBasis("elevation","ft");
const reciprocal=regardingBasis("elevation","tf"), transverse=regardingBasis("section","ft");
const isometric={u:[.8,0,-.6],v:[.2,.94,.266666667]};
const notes=id=>frozenMoment(id);
const pathsets=(...entries)=>entries.map(([label,paths])=>({label,paths:paths.filter(path=>path.length)}));
const panel=(title,basis,layers,notes,labels=[])=>({title,basis,layers,notes,labels});
const point=(coords,label)=>[coords,label];
const num=(n,precision=6)=>Number(n.toFixed(precision));
const tuple=point=>point ? "(" + point.map(n=>num(n)).join(", ") + ")" : "YELLOW";
const escape=value=>String(value).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;");
const text=(x,y,value,style="note",align="start")=>'<text class="'+style+'" x="'+x+'" y="'+y+'" text-anchor="'+align+'">'+escape(value)+'</text>';
const paired=({ribbon,body,seven,foregoing,layers},role)=>{
  const frame=role==="A" ? [ribbon.paths.atRest,ribbon.paths.deformed] : [ribbon.paths.projection];
  const anchors=[point(foregoing.pittoning,"Seat origin"),point(foregoing.tableDatum,"Table THREE")];
  return {frame,anchors,body,seven,foregoing,layers};
};

function drawPanel(spec,x,y,forcedScale=null,centerOn=null) {
  const box={left:20,right:panelWidth-20,top:67,bottom:240};
  const project=p=>[dot(p,spec.basis.u),dot(p,spec.basis.v)];
  const all=[...spec.layers.flatMap(layer=>layer.paths.flat()),...spec.labels.map(([p])=>p)].map(project);
  assert.ok(all.length && all.flat().every(Number.isFinite),spec.title);
  const lo=[0,1].map(i=>Math.min(...all.map(v=>v[i])));
  const hi=[0,1].map(i=>Math.max(...all.map(v=>v[i])));
  const natural=Math.min((box.right-box.left-36)/Math.max(hi[0]-lo[0],.5),
    (box.bottom-box.top-16)/Math.max(hi[1]-lo[1],.5));
  const unit=forcedScale??natural;
  const center=centerOn?project(centerOn):lo.map((n,i)=>(n+hi[i])/2);
  const at=p=>{
    const v=project(p);
    return [num((box.left+box.right)/2+(v[0]-center[0])*unit,3),
      num((box.top+box.bottom)/2-(v[1]-center[1])*unit,3)];
  };
  const shape=path=>{
    const coords=path.map(at);
    if (coords.length===1) return '<circle cx="'+coords[0][0]+'" cy="'+coords[0][1]+'" r="4"/>';
    return '<polyline points="'+coords.map(c=>c.join(",")).join(" ")+'"/>';
  };
  const colorName={body:"Human",fixed:"retained",seven:"SEVEN",material:"ribbon",b:"reciprocal",marker:"points",refusal:"refusal"};
  return '<g transform="translate('+x+','+y+')">'+
    '<rect class="panel" width="'+panelWidth+'" height="'+panelHeight+'" rx="11"/>'+
    text(18,28,spec.title,"panel-title")+
    text(18,46,(forcedScale===null?"Panel fit":"Common scale")+" · "+num(unit,1)+" px / extent · "+
      spec.layers.map(l=>colorName[l.label]).filter((v,i,a)=>a.indexOf(v)===i).join(" / "),"small")+
    '<rect class="field" x="15" y="57" rx="6" width="'+(panelWidth-30)+'" height="193"/>'+
    spec.layers.map(layer=>'<g class="trace '+layer.label+'">'+layer.paths.map(shape).join("")+'</g>').join("")+
    spec.labels.map(([p,label])=>{
      const [x,y]=at(p);
      const right=x>panelWidth*.69;
      return text(Math.max(20,Math.min(panelWidth-20,x+(right?-6:6))),Math.max(68,Math.min(240,y-5)),
        label,"label",right?"end":"start");
    }).join("")+
    spec.notes.map((note,i)=>text(18,272+i*18,note)).join("")+'</g>';
}

const start=notes("rest");
const fixed=atlas.fixedPaths;
const folded=notes("scan").lip;
const partial=notes("pair").lip;
const poseTitle=pose=>({
  "at-step":"At RE-STEP · before Resolutioning",
  pair:"First paired interval and quarter",
}[pose.id]??pose.name);
const bPose=id=>{
  const pose=notes(id);
  const B=paired(pose,"B");
  return panel("View B · "+poseTitle(pose),reciprocal,
    pathsets(["fixed",fixed],["body",B.body.paths],["seven",B.layers.seven],["b",B.frame],
      ["marker",pose.readbacks.b.placement?[pose.readbacks.b.placement]:[]]),
    [B.layers.qualified.length?"Qualified Table placement "+tuple(pose.readbacks.b.placement[0]):pose.readbacks.b.office,
      "Same canonical scene and material source. Local reciprocal elevation.",pose.status]);
};
const aPose=id=>{
  const pose=notes(id);
  const A=paired(pose,"A");
  return panel("View A · "+poseTitle(pose),elevation,
    pathsets(["fixed",fixed],["body",A.body.paths],["seven",A.layers.seven],["material",A.frame],
      ["marker",pose.emitted?[[authority.placement.head],[authority.placement.tail]]:[]]),
    [A.body.name,"Developed SIX · Head-to-Tail "+num(pose.ribbon.headTail)+".",pose.status]);
};

const dimensions=Object.keys(specimens);
const comparisonRows=dimensions.flatMap(id=>{
  const rest=frozenMoment("rest",id).ribbon;
  const final=frozenMoment("standing",id).ribbon;
  return [
    panel(rest.name+" · at rest",isometric,pathsets(["material",[rest.paths.deformed]],["marker",rest.stations.map(s=>[s.point])]),
      ["Developed "+rest.developed+" · Head-to-Tail "+num(rest.headTail)+" · "+rest.half.length+" HALF intervals.",
        "Paired offsets: HERE −.50…0. Projectioning 0…+.50.",
        rest.id==="foot"?"The third HERE half has no paired successor.":"Each pair has both offices in this bounded address chart."],
      [point(rest.head,"Head"),point(rest.tail,"Tail")]),
    panel(final.name+" · deformed",isometric,pathsets(["fixed",[rest.paths.deformed]],["material",[final.paths.deformed]],["marker",final.stations.map(s=>[s.point])]),
      ["Retained "+final.held+" · developed "+final.developed+" · chord "+num(final.headTail)+".",
        "Constant .12 width and .02 thickness. Circles carry analytical length.",
        "The frozen profile and this reference graph remain investigative."],
      [point(final.head,"Head"),point(final.tail,"Tail")]),
  ];
});

function bodySheets(list){
  return list.flatMap(body=>[plan,elevation].map((basis,i)=>{
    const name=({
      "medium-up":"Medium STEADY PLUS STEADY · UP",
      "medium-down":"Medium signed DOWN comparison",
      "scissor-xt":"Scissoring · apparent LEAN XT",
      "scissor-yt":"Scissoring · apparent LEAN YT",
    })[body.id]??body.name;
    const ankle=body.landmarks;
    const labels=i===0?[point(body.sacral,"PITTONING"),
      point(ankle.Lhip,"L HIP"),point(ankle.Rhip,"R HIP"),
      point(body.scissoredKnees?.left.knee??ankle.Lknee,"L knee"),
      point(body.scissoredKnees?.right.knee??ankle.Rknee,"R knee"),
      point(ankle.Lankle,"L ankle"),point(ankle.Rankle,"R ankle"),
      point(ankle.Ltoe,"L foot"),point(ankle.Rtoe,"R foot")]:[point(ankle.eye,"Eye"),point(body.sacral,"PITTONING")];
    return panel(name+" · "+(i===0?"plan":"elevation"),basis,
      pathsets(["fixed",atlas.support.things.seat.paths],["body",body.paths],["material",body.kneePaths],
        ["marker",labels.map(([p])=>[p])]),
      ["HIP .35 · constitutional turning proxy 1.50 · yaw "+body.settings.hip+"° · look "+body.settings.head+"°.",
        "Operative "+body.footRoles.operativeFoot+" · resting "+body.footRoles.restingFoot+
        " · apparent LEAN "+num(body.lean.apparentValue,3)+"°.",
        body.scissoredKnees?"Native ankles/toes shown. A new below-knee fit remains YELLOW.":"Signed PRETEND body from the archived segments."],labels);
  }));
}

const sets=[
  ["a","Common AT REST Diorama","The originating registered Seat, Human, perpendicular planes, independent apertures and invariant Table Camera.",[
    panel("View A · plan",plan,pathsets(["fixed",fixed],["body",start.body.paths]),
      ["Originating common axes and exact seated PITTONING.","The invariant Table datum and the two independent perpendicular planes."],
      [point(start.foregoing.pittoning,"PITTONING"),point(start.foregoing.tableDatum,"Table")]),
    panel("View B · reciprocal elevation",reciprocal,pathsets(["fixed",fixed],["body",start.body.paths]),
      ["Prepared reciprocal readback from the same scene.","View B retains its local perspective and invariant Table Camera."],
      [point(start.foregoing.invariantCamera.origin,"Camera"),point(start.foregoing.pittoning,"PITTONING")]),
    panel("Perpendicular section with the Seat and Cushioning",transverse,pathsets(["fixed",fixed],["body",start.body.paths]),
      ["Groundward and perpendicular reference planes stay registered.","Their finite common line is four extents where the charts coincide."],
      [point(start.foregoing.cushion,"Cushioning"),point(start.foregoing.groundward,"Groundward")]),
    panel("Shared signed world references",isometric,pathsets(["fixed",fixed],["body",start.body.paths]),
      ["Table center (6,3,−2), actual upper surface Y 3.02.","The Reliable centroid stays intentionally +Z ONE."]),
  ]],
  ["b","Three determinate PRETEND ribbons","A common oblique scale shows distinct boundary conditions, ordered half intervals and conserved developed material length.",comparisonRows,{scale:46}],
  ["c","Human postures · retained Seat and HIP origin","Common scale around the same sacral PITTONING. Original landmark geometry and historical articulated settings.",bodySheets(atlas.anatomy.slice(0,3)),{scale:90,center:start.foregoing.pittoning}],
  ["c2","Human postures · scissoring and apparent LEAN","The named left/right foot roles and Lanterning readings carry independent status from native anatomy.",bodySheets(atlas.anatomy.slice(3)),{scale:90,center:start.foregoing.pittoning}],
  ["d","The discrete TURN before and at RE-STEP","A reads and acts through FT. B receives the same identified passage. At-RE-STEP geometry isolates the atomic change.",["rest","fashion","before","at-step"].flatMap(id=>[aPose(id),bPose(id)]),{scale:25}],
  ["e","Deformationing through SEVEN","The first paired half interval and the second comparison scan retain both signed roles.",["pair","scan","standing"].flatMap(id=>[aPose(id),bPose(id)]),{scale:25}],
  ["f","Bellows Camera and prospective pieces of the COB","The Bellows sectional charts relate to elected material and Netting addresses. Their angles have no recovered elapsed-time law.",[
    panel("Retained Eye and paired Bellows sections",transverse,pathsets(["fixed",fixed],["marker",atlas.slices.frames.map(f=>[f.observedFrom,f.reference])],
      ["seven",atlas.slices.frames.map(f=>f.section)]),
      ["Four source angles · 0°, 12°, 24°, 36° on radius .90.","Casing occludes three of the tested center rays from the retained Eye."]),
    panel("Candidate OVER ACROSS image and terminal COB",isometric,pathsets(["fixed",[atlas.common.table.rim]],["b",[atlas.slices.frames.map(f=>f.proposedCOB)]],
      ["marker",[[atlas.slices.frames[0].retainedTerminalCOB]]]),
      ["Table-image candidate · proper registered inverse.","Terminal COB remains an independent retained point."]),
    ...atlas.slices.frames.map(f=>panel("Bellows section "+f.index+" · "+f.angle+"°",
      {u:f.basis[0],v:f.basis[1]},pathsets(["seven",[f.section]],["body",f.netting.exactSourceSlices],["marker",[[f.reference]]]),
      ["Netting inherits exact source C-H-A-I-R and recovered vertices.",
        "No authored UP OVER intersection occurs in this sampled plane.",
        "Temporal correspondence and actual optical mounting remain YELLOW."])),
  ]],
  ["g","NINTH, Stage Apron and reciprocal inheritance","The upper aperture, NINTH Flat and UNDERSTAGE relation keep separate sources and altitudes. Architectural comparison only.",[
    panel("NINTH Flat and upper aperture",elevation,pathsets(["fixed",atlas.apron.flats],["seven",atlas.apron.upperAperture],
      ["marker",[atlas.apron.seam,atlas.apron.nativeBar[0]]]),
      ["The SEAM and lower transverse bar retain separate finite spans.","NINTH remains between the upper Regarding and the Stage Apron."]),
    panel("TOWARD face and Stage Apron",isometric,pathsets(["fixed",[atlas.apron.toward]],["material",atlas.apron.panels],
      ["marker",[atlas.apron.seam,atlas.apron.bracket]]),
      ["Stage Apron PASSAGING WAY toward LONGHOUSE.",
        "UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCE ROOM",
        "stands DOWN UNDER the SEAM."]),
    panel("Native oblique 45° and plane readback",transverse,pathsets(["fixed",[atlas.apron.seam]],["material",[atlas.apron.foldedBar]],
      ["marker",[loop(atlas.apron.nearAperture),loop(atlas.apron.complementaryAperture)]]),
      ["The relative near threshold and its reverse are geometrical certificates.","Hinge mount and human Standing FROM UNDERSTAGE remain YELLOW."]),
    panel("Common staged and reciprocal reference",reciprocal,pathsets(["fixed",fixed],["seven",atlas.apron.panels],["b",[atlas.apron.bracket]]),
      ["The ordinary interface overhaul remains deferred.","The private witness elects a pose through the existing Machine address."]),
  ]],
  ["g2","HERE Square downfold, arc and UPSTANDING COB","Common sagittal display scale and origin. The HERE and Table charts retain distinct lateral world planes.",[
    panel("View A · Reliable HERE and retained pivot references",transverse,pathsets(["fixed",[folded.paths.reliable,folded.paths.near]],
      ["marker",[folded.paths.seam,folded.paths.bar]],["seven",[partial.paths.lip]]),
      ["The lip is the same FOUR-by-FOUR HERE Square. Native on X = 3.",
        "Projected FOUR SEAM and native 2.4 bar share the displayed center.",
        "The half-fold comparison starts from the retained transverse SEAM."],
      [point(folded.paths.seam[0],"SEAM"),point(folded.folding.folded[0],"folded lip")]),
    panel("View A · orientation match and separate arc",transverse,pathsets(["fixed",[folded.paths.reliable]],
      ["material",[folded.paths.lip]],["seven",[folded.paths.arc]],["marker",[[folded.arc.center]]]),
      ["The orientation comparison reaches 59.133191°.",
        "Hinge and reliable upper-edge center differ by .733052 extent.",
        "Fold free-edge radius 4.00 · CI-139 comparison radius 1.791734."],
      [point(folded.arc.center,"Arc center")]),
    panel("View B · corresponding Table-side readback",transverse,pathsets(["fixed",[atlas.common.table.rim]],
      ["b",[folded.paths.projected]],["marker",[folded.paths.table,[folded.cob.imageFrom]]]),
      ["Reciprocal readback starts at (6,4.02,−2). The retained COB stands on X = 6.90.",
        "World discrepancy (+.90,+.01,0). The transformed tangent is distinct from UP.",
        "The sampled arc meets the Table plane at radial distance 1.194890."],
      [point(folded.cob.standing,"Native COB top"),point(folded.arc.tableCrossings[0].point,"Table crossing")]),
    panel("The Stage Apron as Passaging Way",transverse,pathsets(["fixed",folded.passage.apron],
      ["seven",folded.passage.shapeOffices.slice(1,3).flatMap(office=>office.paths)],
      ["material",[folded.paths.towardWall]],["marker",[folded.passage.seam]]),
      ["The Stage Apron furnishes a PASSAGING WAY toward LONGHOUSE.",
        "The Wall retains the inherited +45° UP Bearing and receives STAGING.",
        "Globular Traversaling and square Fashioning have separate source offices."]),
  ],{scale:35,center:[3,2.2,-2]}],
  ["h","Revised YELLOW joints","The native obstructions constrain the missing common time, mounting and signed transport laws.",[
    panel("Native Needle and the missing optical incidence",transverse,pathsets(["fixed",atlas.support.things.cloth.paths],
      ["refusal",atlas.quarter.stations.find(s=>s.id==="c-needle-centers").paths]),
      ["Rear finite distance 2.408672 · axis distance 2.394598.","Collar plan miss .160484. A forward fitted center remains YELLOW."]),
    panel("Two arcs and the native Seat Pan refusal",transverse,pathsets(["refusal",atlas.support.things.pan.paths],
      ["seven",[atlas.quarter.arcs.towardHere.points,atlas.quarter.arcs.overAcross.points]]),
      ["Two nonconcentric CI-139 comparisons. Native station 24 remains −.15.","Changing the viewing chart preserves the finite refusal."]),
    panel("Ceiling, Valve and separate outgoing Locking",isometric,pathsets(["fixed",atlas.support.things.mixing.paths],
      ["seven",atlas.quarter.stations.find(s=>s.id==="c-local-ceiling").paths],
      ["marker",[[atlas.support.wall.valve.reference]]]),
      ["Ceiling lateral gap 2.44 and vertical gap 1.261425.","Valve +.002269234 to plane · .641864278 to finite pin."]),
    panel("Exact B and the fitted LONGHOUSE inquiry",isometric,pathsets(["fixed",atlas.support.staging.stage.wall.points.length?
      [loop(atlas.support.staging.stage.wall.points)]:[]],["marker",[[authority.afterStep.placement]]],["b",[atlas.common.table.rim]]),
      ["Exact computational Table B persists through the atomic command.","The native .90 Wall receiver remains short of the comparison ONE."]),
  ]],
];

function artifact(name,content) {
  const path=new URL("./"+name,import.meta.url);
  if (process.argv.includes("--check")) assert.equal(readFileSync(path,"utf8"),content,name+" is stale");
  else writeFileSync(path,content);
}

for (const [key,title,description,panels,options={}] of sets) {
  const rows=Math.ceil(panels.length/2);
  const height=header+rows*(panelHeight+12)+25;
  const source='<svg xmlns="http://www.w3.org/2000/svg" width="'+width+'" height="'+height+'" viewBox="0 0 '+width+' '+height+'" role="img" aria-labelledby="title desc">\n'+
    '<title id="title">Plate '+key.toUpperCase()+' · '+escape(title)+'</title><desc id="desc">'+escape(description)+'</desc>\n'+
    '<style>text{font-family:Inter,system-ui,sans-serif;fill:#18303b}.title{font-size:32px;font-weight:650;fill:#fff}.kicker{font-size:12px;letter-spacing:1.2px;fill:#badbde}.summary{font-size:13px;fill:#ecf4f6}.panel{fill:#fff;stroke:#c8d6da}.field{fill:#eff5f2}.panel-title{font-size:17px;font-weight:620}.small{font-size:10.5px;fill:#45606c}.note{font-size:11.7px}.label{font-size:10px;paint-order:stroke;stroke:#eff5f2;stroke-width:3;fill:#152a37}.trace{stroke-width:1.8;fill:none;stroke-linejoin:round;stroke-linecap:round}.trace circle{fill:currentColor;stroke:none}.fixed{stroke:#6c8e8d;color:#6c8e8d}.body{stroke:#a44826;color:#a44826}.seven{stroke:#635f9d;color:#635f9d}.material{stroke:#007e71;color:#007e71}.b{stroke:#224c87;color:#224c87}.marker{stroke:#ac561b;color:#ac561b}.refusal{stroke:#a0392f;color:#a0392f}.footer{font:10px ui-monospace,monospace;fill:#48616e}</style>\n'+
    '<path fill="#e1ebe9" d="M0 0h'+width+'v'+height+'H0z"/><path fill="#163745" d="M0 0h'+width+'v122H0z"/>'+
    text(24,30,"SEVENTEENTH D · PLATE "+key.toUpperCase(),"kicker")+text(24,72,title,"title")+
    text(24,105,description,"summary")+
    panels.map((spec,index)=>drawPanel(spec,24+(index%2)*576,header+Math.floor(index/2)*(panelHeight+12),options.scale,options.center)).join("\n")+
    text(24,height-11,"Exact Seventeenth C source "+predecessor+" · finite comparative witness","footer")+"</svg>\n";
  artifact("seventeenth-d-plate-"+key+".svg",source);
}
artifact("seventeenth-d-frozen-ledger.json",JSON.stringify(ledger,null,2)+"\n");

const viewEvents=events.map(({id,name})=>{
  const moment=frozenMoment(id);
  const {seven,folding,tableCOB,material,qualified}=moment.layers;
  return {id,name,event:moment.event,status:moment.status,
    body:{name:moment.body.name,paths:moment.layers.body,changed:moment.layers.changedBody},
    seven:{fraction:moment.seven.fraction,chordShortfall:moment.seven.chordShortfall},
    lip:{angle:moment.lip.folding.angle,relative:moment.lip.cob.relative},
    b:{qualified:moment.readbacks.b.qualified,placement:moment.readbacks.b.placement,
      prospective:moment.readbacks.b.prospective},
    layers:{seven,folding,tableCOB,material,qualified}};
});
const viewSpecimens=Object.fromEntries(Object.entries(specimens).map(([id,{name}])=>[id,{
  name,poses:Object.fromEntries(events.map(({id:momentId})=>{
    const {ribbon,layers,scene,emitted}=frozenMoment(momentId,id);
    return [momentId,{scene,emitted,ribbon:{name,developed:ribbon.developed,headTail:ribbon.headTail,
      held:ribbon.held,fixed:ribbon.fixed,halfCount:ribbon.half.length,
      bending:ribbon.bending.map(({station,endStation,pivotAxis,signedDegrees})=>({station,endStation,pivotAxis,signedDegrees}))},
      layers:{specimen:layers.specimen,projected:layers.projected}}];
  })),
}]));
artifact("seventeenth-d-browser.json",JSON.stringify({predecessor,events:viewEvents,specimens:viewSpecimens,
  source:{material:authority.material,pittoning:architecture.ante.pittoning,
    invariantCamera:architecture.ante.invariantCamera.origin,tableOrigin:ledger.registeredTable.table,
    fixed:architecture.fixedPaths}})+"\n");
