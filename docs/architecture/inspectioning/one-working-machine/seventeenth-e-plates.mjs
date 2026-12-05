import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync,writeFileSync} from "node:fs";
import {registeredEvidence} from "./seventeenth-e-evidence.mjs";
import {boundaries,cages,compareRail,defaultElection,railElection,rotate,workshop} from "./seventeenth-e-rail.mjs";
import {add,dist,dot,scale,sub,tableImage} from "./seventeenth-d-material.mjs";

const mode=process.argv[2];
assert.ok(mode==="--check"||mode==="--write","Choose --check or --write.");
const atlas="docs/architecture/inspectioning/one-working-machine/";
const root="docs/architecture/";
const geometry=root+"geometry/";
const inv=root+"constitutional-invariants/";
const at=(state={})=>compareRail({...defaultElection,...state});
const flat=at(), gathered=at({card:6,gathered:6,opened:false}), alternative=at({card:6,gathered:6,opened:false,fold:"toward"});
const lifted=at({card:4,perch:9,sheet:15,gathered:4,opened:false,face:"back",moment:"pair"});
const before=at({card:8,gathered:8,opened:false,moment:"before"});
const immediate=at({card:8,gathered:8,opened:false,moment:"at-step"});
const after=at({card:8,gathered:8,opened:false,moment:"pair"});
const door=at({card:9,sheet:15,door:2,bridge:true,needle:"new-pocketing"});
const length=n=>Number(n.toFixed(6));
const tuple=p=>p?"("+p.map(length).join(", ")+")":"YELLOW";
const precision=n=>Number(n.toFixed(3));
const esc=s=>String(s).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;");
const txt=(x,y,label,style="note",align="start")=>'<text x="'+x+'" y="'+y+'" class="'+style+'" text-anchor="'+align+'">'+esc(label)+'</text>';
const rc=(x,y,w,h,style)=>'<rect class="'+style+'" x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="6"/>';
const plane=(u,v)=>({u,v});
const x=[1,0,0], y=[0,1,0], z=[0,0,1];
const plan=plane(x,z), elevation=plane(x,y), section=plane(z,y);
const tilted=plane([.86,0,-.51],[.25,.87,.43]);
const axisLabel=new Map([[plan,"X right · Z up"],[elevation,"X right · Y up"],[section,"Z right · Y up"],[tilted,"signed oblique comparison"]]);
const key=(name,paths)=>({name,paths});
const standard=[key("fixed",workshop.world.paths)];
const points=(...p)=>key("mark",p.map(x=>[x]));
const dimensions=workshop.scales;
const w=workshop.world;
const o=workshop.origins;
const d=workshop.discrepancies;

function poly(path,project) {
  const xy=path.map(project);
  if (xy.length===1) return '<circle cx="'+xy[0][0]+'" cy="'+xy[0][1]+'" r="3.5"/>';
  return '<polyline points="'+xy.map(p=>p.join(",")).join(" ")+'"/>';
}

function frame(title,basis,layers,notes,{zoom=27,center=[3,1.7,-2.4]}={}) {
  return {title,basis,layers,notes,zoom,center};
}

function panel(p,xloc,yloc,index) {
  const width=546, height=283;
  const project=vec=>[precision(width/2+dot(sub(vec,p.center),p.basis.u)*p.zoom),
    precision(133-dot(sub(vec,p.center),p.basis.v)*p.zoom)];
  const shapes=p.layers.map(layer=>'<g class="trace '+layer.name+'">'+
    layer.paths.filter(path=>path.length).map(path=>poly(path,project)).join("")+"</g>").join("");
  const clip="panel-clip-"+index;
  return '<g transform="translate('+xloc+','+yloc+')">'+rc(0,0,width,height,"panel")+
    txt(16,28,p.title,"panel-title")+txt(16,48,axisLabel.get(p.basis)+" · "+p.zoom+" px / extent","minor")+
    rc(13,58,width-26,151,"field")+
    '<clipPath id="'+clip+'"><rect x="13" y="58" width="'+(width-26)+'" height="151"/></clipPath>'+
    '<g clip-path="url(#'+clip+')">'+shapes+'</g>'+
    p.notes.map((note,i)=>txt(16,232+17*i,note)).join("")+"</g>";
}

function plate(letter,title,subhead,body,height=736) {
  const style=`
  svg{background:#f4f6f3;color:#17333b;font-family:system-ui,sans-serif}
  .paper{fill:#f4f6f3}.panel{fill:white;stroke:#cad8d0}.field{fill:#e8efed}
  text{fill:#17333b}.heading{font-size:26px;font-weight:720}.kicker{font-size:12px;font-weight:800;letter-spacing:1px}
  .panel-title{font-size:17px;font-weight:650}.minor{font-size:11px;fill:#476268}
  .note{font-size:12px}.cage-number{font-size:23px;font-weight:750}.cage-text{font-size:11px}
  .trace{fill:none;stroke:#3c746a;stroke-width:1.6;stroke-linejoin:round}
  .fixed{stroke:#788e8a;opacity:.74}.trial{stroke:#a23e21;stroke-width:1.85}
  .mate{stroke:#163f8c;stroke-width:1.9}.mark{stroke:#9c331a;fill:#e19060}
  .level{stroke:#6c5293;stroke-dasharray:4 3}.bow{stroke:#94470e;stroke-width:1.85}
  .bright{fill:#d1e8d9}.clip-note{fill:#9c331a}`;
  return '<svg xmlns="http://www.w3.org/2000/svg" width="1150" height="'+height+'" viewBox="0 0 1150 '+height+'" role="img" aria-labelledby="title desc">'+
    '<title id="title">'+esc(title)+'</title><desc id="desc">'+esc(subhead)+'</desc><style>'+style+'</style>'+
    rc(0,0,1150,height,"paper")+txt(20,28,"SEVENTEENTH E · PLATE "+letter.toUpperCase(),"kicker")+
    txt(20,64,title,"heading")+txt(20,87,subhead,"note")+body+
    txt(20,height-15,"Signed source and exact return stand in the Seventeenth E constitutional ledger.","minor")+"</svg>\n";
}

function panels(letter,title,subhead,items) {
  return plate(letter,title,subhead,items.map((p,i)=>panel(p,20+(i%2)*565,111+Math.floor(i/2)*300,i)).join(""),
    144+Math.ceil(items.length/2)*300);
}

function cagesOn(yloc,face) {
  return cages.map((c,index)=>{
    const row=workshop.cards[index];
    const ribbon=flat.material.ribbons[index];
    const bearing=face==="front"?point=>point:point=>tableImage(point,flat.out.chart);
    const base=bearing(ribbon.head);
    const plot=p=>[20+index*111+54+dot(sub(bearing(p),base),x)*83,yloc+52-dot(sub(bearing(p),base),z)*83];
    const trace=poly(face==="front"?ribbon.front:ribbon.back,plot);
    const label=face==="front"?row.name:row.reverse.office;
    const words=label.split(" ");
    const first=[];
    while(words.length&&[...first,words[0]].join(" ").length<=18) first.push(words.shift());
    return rc(20+index*111,yloc,105,105,"panel")+txt(27+index*111,yloc+27,index,"cage-number")+
      '<g class="trace '+(face==="front"?"trial":"mate")+'">'+trace+'</g>'+
      txt(27+index*111,yloc+77,first.join(" "),"cage-text")+
      txt(27+index*111,yloc+93,words.join(" "),"cage-text");
  }).join("");
}

const output={
  a:plate("a","UN-FOLDED HERE-side Atlas","TEN equal square cages. Each finite sheet uses the same developed probe and keeps its own source address.",
    cagesOn(130,"front")+txt(20,125,"Boundary ZERO","minor")+txt(1124,125,"Boundary TEN","minor","end")+
    '<circle cx="294.5" cy="246" r="4" fill="#9c331a"/>'+txt(294.5,265,"Table at TWO AND A HALF","note","middle")+
    workshop.cards.map((row,i)=>txt(22+(i%2)*563,303+Math.floor(i/2)*25,row.index+" · "+row.office)).join(""),458),
  b:plate("b","Opposite faces and the complementary course","Each row retains the same TEN identities. A reversed sheet, a complementary cage and actual View B each have their own office.",
    txt(20,124,"FOR HERE · originating addresses","panel-title")+cagesOn(135,"front")+
    txt(20,272,"FOR OVER ACROSS TOWARD LANDINGING · same addresses, distinct readings","panel-title")+cagesOn(285,"back")+
    workshop.cards.map((row,i)=>txt(22+(i%2)*563,418+Math.floor(i/2)*25,row.index+" · "+row.reverse.standing)).join(""),575),
  c:panels("c","Finite ribbons and ordered Gathering","Probe station intervals derive from a common selected developed extent. Both folds retain widths, thickness and order.",[
    frame("SIX · flat and HERE SEAM fold",tilted,[key("fixed",flat.material.ribbons.flatMap(r=>r.paths)),key("trial",gathered.out.here.joins)],
      ["Gathered 0 → 6 · end-to-start join gap "+length(gathered.material.stockGap)+".","Profile .12 × .02. Within this trial each card develops .60."],{center:[4.1,1.7,-2.5]}),
    frame("SIX · perpendicular WEDGING",tilted,[key("fixed",flat.material.ribbons.flatMap(r=>r.paths)),key("mate",alternative.out.here.joins)],
      ["Signed −45° fold comparison through the same stations.","No complete installed Snail House folding sequence is established."],{center:[4.1,1.7,-2.5]}),
    ...["four","foot"].map(id=>{
      const s=at({scale:id,card:9,gathered:9,opened:false});
      return frame(id==="four"?"FOUR · Pocketing probe":"ONE AND A HALF · Footing probe",tilted,[key("trial",s.out.here.joins)],[
        "Developed "+s.material.developed+" · each finite trial interval "+length(s.material.current.developed)+".",
        id==="foot"?"The inherited third HALF has no paired successor.":"The D eight signed half extents retain their separate office.",
        "UN-FOLDING retains all gathered source addresses."],{center:[4.1,1.7,-2.5]});
    }),
  ]),
  d:panels("d","Reliable planes FROM the Traversaling Craft Seat","Groundward, seated, HERE, TOWARD, NINTH/monitor and Table references retain signed offsets and separate scale.",[
    frame("Common-scale plan",plan,[key("fixed",workshop.planes.map(p=>p.boundary)),points(o.groundward,o.seat,o.pittoning,w.table,w.ninth)],
      ["Groundward "+tuple(o.groundward)+" · Seat "+tuple(o.seat)+".","The FOURs and two Table registrations have differentiated offices."]),
    frame("Common-scale section through the Seat",section,[key("fixed",workshop.planes.map(p=>p.boundary)),key("trial",[[o.groundward,o.seat,o.pittoning]]),points(o.worldZero,w.ninth,w.surface)],
      ["Reliable HERE FOUR · framing SIX · ROOMING SIX · Pocketing FOUR.","Footing ⅛ TURN · framing ¼ TURN · independent finite spans."]),
  ]),
  e:panels("e","Carried ZERO and ONE ON ONE","Use the HIP axis to carry the rear stock and use the Seat ONE reference independently for the Pan comparison.",[
    frame("Antecedent · common plan",plan,[...standard,key("mate",flat.turned.rear),points(o.worldZero,o.carriedZero,o.seat,o.hip,o.pittoning)],
      ["Carried ZERO begins at "+tuple(o.carriedZero)+".","Groundward purchase "+tuple(o.groundward)+" and World ZERO "+tuple(o.worldZero)+"."]),
    frame("+15° carried trial · common plan",plan,[...standard,key("trial",lifted.turned.rear),key("mate",lifted.turned.oneOnOne.pan),points(lifted.turned.moved.zero,lifted.turned.moved.pittoning)],
      ["Carried ZERO becomes "+tuple(lifted.turned.moved.zero)+".","PITTONING and Pan PIVOTING retain their independent references."]),
    frame("Antecedent · common section",section,[...standard,key("mate",flat.turned.rear),key("trial",flat.turned.anatomy),points(o.carriedZero,o.pittoning,o.cup,o.collar)],
      ["HIP anatomical spacing .35 · constitutional proxy 1.50.","Rear Cup and lower rear Sailcloth share their retained center."]),
    frame("+15° carried trial · common section",section,[...standard,key("trial",lifted.turned.rear),key("mate",lifted.turned.anatomy),points(lifted.turned.moved.cup,lifted.turned.moved.collar)],
      ["Transported ZERO stays ONE UP. Signed offsets return to precision.","Footing floor, cup contact and mounted Pan axis remain open."]),
  ]),
  f:panels("f","Mixing Region, lateral Doors and the Bridge","The square axle and native Pan precede the explicitly PRETEND cylindrical comparison.",[
    frame("Axle and side Door · plan",plan,[key("fixed",workshop.mixing.axle),key("level",w.pan),key("trial",door.door.paths),key("mate",[door.door.aperture]),points(door.door.opening,door.door.aligned)],
      ["Cylinder radius .40. Pan plan obscures "+length(door.door.planObstruction)+" square extent.","Native survey top to Pan underside .19. Elected alignment "+door.door.rotation+"°."],{zoom:80,center:[3,.55,-3]}),
    frame("Make the Bridge first · section",section,[key("fixed",[...workshop.mixing.native,...workshop.mixing.nativeBridge,...w.apron]),key("trial",[door.door.bridge.path]),key("mate",[door.door.staging])],
      ["Bridge comparator "+length(door.door.bridge.developed)+" extent · SEAM before STAGING.","Stage Apron PASSAGING WAY. LONGHOUSE Wall receives at +45°."],{zoom:28,center:[3,2.2,-1.8]}),
    frame("Needle · continuing refashioning",section,[key("fixed",[o.nativeNeedle]),key("trial",[[o.groundward,add(o.groundward,flat.needle.inherited)]]),points(o.groundward,o.cup)],
      ["Originating Groundward bearing is carried. Historical Purchase 35°.","Same Pocketing retains the inherited Bearing."],{zoom:39,center:[3,.8,-3]}),
    frame("Needle · new particular Pocketing",section,[key("fixed",[o.nativeNeedle]),key("trial",[[o.groundward,add(o.groundward,door.needle.bearing)]]),points(o.groundward,o.collar)],
      ["YT first · XT TOWARD YT follows. Signed result "+tuple(door.needle.bearing)+".","The existing independent Lockings retain their authority."],{zoom:39,center:[3,.8,-3]}),
  ]),
  g:panels("g","Live Correspondencing of a particular sheet","PRETEND Tuple TWO origin, present Regarding from NINE. The back face of cage FOUR retains the historical Purchase.",[
    frame("View A · +15° sheet and finite references",tilted,[...standard,key("trial",lifted.out.here.selected),key("mate",lifted.out.here.related),key("bow",lifted.out.here.bow)],
      ["HEAD "+tuple(lifted.material.current.head)+" · Purchase +35°.","FIELDSIDE Groundward coordinates "+tuple(lifted.out.fieldside[0])+"."]),
    frame("View B · proper Table correspondence",tilted,[...standard,key("mate",lifted.out.reciprocal.selected),key("level",lifted.out.reciprocal.related),key("bow",lifted.out.reciprocal.bow)],
      ["Same card, profile and shared investigative revision.","Repeated signed result agrees. Projectioning inverse returns within 10⁻¹²."],{center:[6,3.5,-2]}),
  ]),
  h:panels("h","Conjoint TEN cards through RE-STEP","The recorded authority changes at RE-STEP. The geometric trial remains at the same exhibited state across that atomic boundary.",[
    ...[before,immediate,after].map((s,i)=>frame(["Immediately before RE-STEP","At RE-STEP · qualified B","Subsequent SEVEN · first paired interval"][i],tilted,
      [...standard,key("trial",s.out.here.joins),key("level",s.out.here.seven),key("bow",s.out.here.bow)],
      ["Exact common TURN · recorded revision "+s.authority.recorded.revision+".",
        "SIX remains reliable · comparison SEVEN "+s.comparison.seven+" · Bow midpoint "+tuple(s.bow.original.centerline)+"." ])),
    frame("Particular RE-STEP Wall and Table B",section,[...standard,key("trial",[workshop.wall.path]),key("mate",immediate.out.reciprocal.selected),points(immediate.authority.recorded.placement)],
      ["XT TOWARD YT TOWARD YT TOWARD YT. Further finite attachments YELLOW.","Recorded B "+tuple(immediate.authority.recorded.placement)+"."]),
  ]),
  i:panels("i","Revised signed YELLOW joints","Original D measures continue in their own charts. An equal course adds a comparison for .10 and no new material qualification.",[
    frame("HERE hinge and Table-side offset",tilted,[key("trial",[d.hingeCandidate,[d.arcStart,d.cobReference]]),points(d.hingeNative,d.arcStart,d.cobReference)],
      ["Hinge miss "+length(d.hingeMiss)+" · COB offset "+tuple(d.cobOffset)+".","Signed Table passage and fitted pivot await measured localities."]),
    frame("Native Pan and separate receiving law",section,[key("fixed",w.pan),key("trial",door.door.bridge?[door.door.bridge.path]:[]),key("mate",[door.door.staging])],
      ["Native station 24 retains −.15. The proposed bridge is a centerline control.",".90 native receiver and ONE comparison differ by .10."]),
    frame("Cup, Sailcloth and Collar · carried comparison",plan,[key("trial",lifted.turned.rear),key("mate",[o.nativeNeedle]),points(o.cup,lifted.turned.moved.cup,o.collar)],
      ["Native shaft finite gap "+length(d.cupFinite)+" · axis "+length(d.cupAxis)+".","Collar plan residual .160484203. Mount and signed forward support YELLOW."]),
    frame("Bellows and bounded temporal evidence",section,[...standard,key("trial",workshop.slices.registrations.map(row=>row.section)),key("mate",after.out.reciprocal.seven)],
      ["0°, 12°, 24°, 36° · zero authored finite plane intersections.","Three center rays occluded. No fitted temporal carrier or receipt."]),
  ]),
};

const fileRecords=[
  [workshop.predecessor,"AGENTS.md"],
  ["60a1beea2a4691b2612032300b51808af29576f8","giraffe/toykitassemblementing/toy-kit-moving-image"],
  [workshop.predecessor,"giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md"],
  ["ec05d91d3ba186a3c92db8abbc339e3a3f46bd7b",atlas+"bill-eleven.md"],
  ["ec05d91d3ba186a3c92db8abbc339e3a3f46bd7b",atlas+"conjoint-build-plan.md"],
  ["f7f92af14503f040576e502c0723b0310730b49e",root+"inspectioning/machine-atlas/third/reciprocal-offices/README.md"],
  [workshop.predecessor,"priv/tuple/canonical_tuple_positions.md"],
  ...["layering-zero-round-one.md","layering-zero-continuation.md","six-extent-framing.md"].map(path=>[workshop.predecessor,geometry+path]),
  ...["seventeenth-d-architecture.mjs","seventeenth-d-material.mjs","seventeenth-d-lip.mjs","seventeenth-d-frozen-ledger.json",
    "seventeenth-d-authority.json","seventeenth-d-turn.mjs","seventeenth-c-quarter.mjs","seventeenth-c-passage.mjs",
    "seventeenth-b-support.mjs","composition.json","motor-witness.json","operating-witness.json"].map(path=>[workshop.predecessor,atlas+path]),
  [workshop.predecessor,inv+"seventeenth-d-protection-register.json"],
  [workshop.predecessor,"lib/public_situation_machine_turn_zero/workshop/layering_zero_opening.ex"],
];
const records=fileRecords.map(([revision,path])=>({revision,path,
  blob:execFileSync("git",["rev-parse","--verify",revision+":"+path],{encoding:"utf8"}).trim()}));

const sample=({state,card,material,out,authority,planes,turned,bow,needle,door,slice})=>({
  state,card:card.id,identity:material.current.id,developed:material.developed,prefix:material.prefix,
  signedCells:material.ribbons.map(({id,station,developed,head,tail,leading,trailing,width,thickness,front,back})=>
    ({id,station,developed,head,tail,leading,trailing,width,thickness,front,back})), axes:material.axis,
  source:out.originTuple,regarding:out.presentTuple,purchase:out.purchase,fieldside:out.fieldside,present:out.present,original:out.original,
  a:out.here,b:out.reciprocal,authority,planes,turned,bow,needle,door,bellows:slice.angle,returnResidual:out.roundTrip,
});
const inverse=m=>m.out.roundTrip;
const hingeMid=scale(add(...d.hingeCandidate),.5);
const carriedDistances={
  reliableHinge:dist(d.hingeNative,hingeMid),
  commonChartHinge:dist(rotate(d.hingeNative,y,15),rotate(hingeMid,y,15)),
  commonChartCOB:rotate(d.cobOffset,y,-15),
  cupSailcloth:dist(lifted.turned.moved.cup,lifted.turned.moved.cloth),
  needleFiniteRelativeToCarriedCup:(()=>{
    const [a,b]=o.nativeNeedle, segment=sub(b,a), ray=sub(lifted.turned.moved.cup,a);
    return dist(lifted.turned.moved.cup,add(a,scale(segment,Math.max(0,Math.min(1,dot(segment,ray)/dot(segment,segment))))));
  })(),
};
const signed={
  baseline:workshop.predecessor,boundaries,cages,courses:["FOR HERE","FOR OVER ACROSS TOWARD LANDINGING"],
  cards:workshop.cards,tableRegistration:{tuple:2.5,world:w.table,surface:w.surface},
  developedAndSigned:DComparison(),planes:workshop.planes,
  moments:workshop.frozen,material:workshop.material,scales:dimensions,wall:workshop.wall,
  comparators:[flat,gathered,alternative,lifted,before,immediate,after,door,at({card:9,moment:"at-step",slice:2})].map(sample),
  return:{repeat:JSON.stringify(at(lifted.state))===JSON.stringify(lifted),projectionResidual:inverse(lifted),
    unfoldPrefix:at(railElection(gathered.state,"unfold")).material.prefix,
    refoldMatches:JSON.stringify(at(railElection(railElection(gathered.state,"unfold"),"refold")))===JSON.stringify(gathered),
    consecutiveAuthority:[before.authority.recorded,immediate.authority.recorded]},
  discrepancies:{native:d,carried15:carriedDistances},slices:workshop.slices,
};

function DComparison() {
  return [6,4,1.5].map((developed,i)=>({developed,
    slices:developed*2,unpairedFinalHalf:i===2,
    office:"D half extents remain independent of the trial ten-card interval allocation"}));
}
function publish(name,text) {
  const path=new URL(name,import.meta.url);
  if (mode==="--write") writeFileSync(path,text);
  else assert.equal(readFileSync(path,"utf8"),text,name+" differs from registered derivation.");
}
publish("seventeenth-e-evidence.json",JSON.stringify(registeredEvidence())+"\n");
const ledgerRows=Object.entries(signed).map(([key,value])=>
  "  "+JSON.stringify(key)+": "+(key==="comparators"?"[\n    "+value.map(row=>JSON.stringify(row)).join(",\n    ")+"\n  ]":JSON.stringify(value)));
publish("seventeenth-e-ledger.json","{\n"+ledgerRows.join(",\n")+"\n}\n");
publish("seventeenth-e-sources.json",JSON.stringify(records,null,2)+"\n");
for(const [letter,svg] of Object.entries(output)) publish("seventeenth-e-plate-"+letter+".svg",svg);
console.log("Seventeenth E · nine plate families, exact source inventory and signed ledger "+(mode==="--write"?"written.":"verified."));
