import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync,writeFileSync} from "node:fs";
import {add,dot,scale,sub} from "./seventeenth-d-material.mjs";
import {fWitness,predecessor} from "./seventeenth-f-geometry.mjs";
import {workshop} from "./seventeenth-e-rail.mjs";
import registrations from "../../constitutional-operationings/seventeenth-f-registrationings.json" with {type:"json"};

const mode=process.argv[2];
assert.ok(["--write","--check"].includes(mode));
const state=fWitness();
const {needle:n,bridge:b,seam:s,frozen:f,catchUp:c,seat,evidence=workshop}=state;
const observation=state.observation[2];
const num=(n,d=6)=>Number(n.toFixed(d));
const v=p=>"("+p.map(n=>num(n)).join(", ")+")";
const xyz=[[1,0,0],[0,1,0],[0,0,1]];
const plan=[xyz[0],xyz[2]], section=[xyz[2],xyz[1]], front=[xyz[0],xyz[1]];
const oblique=[[.86,0,-.51],[.25,.87,.43]];
const basisNames=new Map([[plan,"X right · Z up"],[section,"Z right · Y up"],[front,"X right · Y up"],[oblique,"Signed oblique chart"]]);
const mark=(...points)=>points.map(p=>[p]);
const set=(name,...paths)=>({name,paths});
const safe=value=>String(value).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;");
const txt=(x,y,text,className="note")=>'<text x="'+x+'" y="'+y+'" class="'+className+'">'+safe(text)+"</text>";
const rect=(x,y,w,h,sc)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="7" class="'+sc+'"/>';
const style=`
svg{background:#eff4f0;font-family:system-ui,sans-serif} text{fill:#23383e}
.heading{font-weight:720;font-size:25px}.over{font-weight:720;font-size:12px;letter-spacing:1px}.panelTitle{font-weight:650;font-size:16px}
.note{font-size:12px}.small{font-size:11px;fill:#406168}.panel{fill:#fff;stroke:#cad8d1}.field{fill:#e3eeeb}.field2{fill:#d8e9e4}
.trace{fill:none;stroke:#355d66;stroke-width:1.5;stroke-linejoin:round}
.control{stroke:#718886;opacity:.64}.trial{stroke:#a43e2e;stroke-width:1.9}.pair{stroke:#104c8e;stroke-width:1.8}
.hit{fill:#e1ac65;stroke:#653905}.stage{stroke:#80608e;stroke-dasharray:4 3}
`;
function plate(letter,title,description,body,height) {
  return '<svg xmlns="http://www.w3.org/2000/svg" width="1140" height="'+height+'" viewBox="0 0 1140 '+height+'" role="img" aria-labelledby="title description">'+
    '<title id="title">'+safe(title)+'</title><desc id="description">'+safe(description)+'</desc><style>'+style+'</style>'+
    txt(20,27,"SEVENTEENTH F · "+letter.toUpperCase(),"over")+txt(20,61,title,"heading")+txt(20,83,description)+
    body+txt(20,height-14,"Exact finite sources, coordinates, and approval boundaries stand in the F EVIDENCE.","small")+"</svg>\n";
}
function panel(entry,index) {
  const x=18+index%2*559,y=105+Math.floor(index/2)*278;
  const {title,basis,scale:gain,origin,layers,notes}=entry;
  const map=point=>[num(272+dot(sub(point,origin),basis[0])*gain,3),num(124-dot(sub(point,origin),basis[1])*gain,3)];
  const shape=path=>{
    assert.ok(path.every(p=>p.length===3&&p.every(Number.isFinite)),title);
    const points=path.map(map);
    if(points.length===1) return '<circle cx="'+points[0][0]+'" cy="'+points[0][1]+'" r="4"/>';
    return '<polyline points="'+points.map(p=>p.join(",")).join(" ")+'"/>';
  };
  return '<g transform="translate('+x+','+y+')">'+rect(0,0,544,264,"panel")+txt(16,25,title,"panelTitle")+
    txt(16,44,basisNames.get(basis)+" · "+gain+" px / extent","small")+rect(13,54,518,141,"field")+
    '<clipPath id="section-'+index+'"><rect x="13" y="54" width="518" height="141"/></clipPath><g clip-path="url(#section-'+index+')">'+
    layers.map(({name,paths})=>'<g class="trace '+name+'">'+paths.filter(path=>path.length).map(shape).join("")+"</g>").join("")+
    "</g>"+notes.map((line,i)=>txt(16,216+i*16,line)).join("")+"</g>";
}
const row=(title,basis,origin,gain,layers,notes)=>({title,basis,origin,scale:gain,layers,notes});
const panels=(letter,title,description,entries)=>plate(letter,title,description,entries.map(panel).join(""),126+Math.ceil(entries.length/2)*278);
const boxes=(title,body)=>txt(20,118,title,"panelTitle")+body;
const onRoad=scene=>scene.cupToNeedle;
const control=sheet=>set("control",...sheet);
const bodyFrame=workshop.world.paths;
const link=(letter)=>"seventeenth-f-plate-"+letter+".svg";
const drawing={
  a:plate("a","Four independent Registrationings","An exact Appointmenting, a constrained PRETEND fitting, Human approval, and physical correspondence retain their own offices.",
    boxes("Bounded approvals and the invitation for further Regarding",[
      ["Constitutional Appointmenting","Authority and scope are retained through every later physical inquiry."],
      ["PRETEND Registrationing","Each named trial has source geometry, signed constraints and an independently reproducible comparison."],
      ["Human approval","The first bounded enforcement remains accepted. The Human recognizes the usable E Atlas."],
      ["Physical correspondence","Fitted support, load and occupying material have independent YELLOW or HELD standing."],
    ].map(([name,line],i)=>rect(18,139+i*57,1103,49,"panel")+txt(32,160+i*57,name,"panelTitle")+txt(280,160+i*57,line)).join("")+
      registrations.map((r,i)=>txt(22+i%2*553,393+Math.floor(i/2)*19,r.id+" · "+r.humanApproval.standing+" · "+r.physical.standing,"small")).join("")),595),
  b:plate("b","Reservationing and catch-up","The 25-letter source and the recorded TERM and TURN precede the sampled PRETEND material catch-up.",
    boxes("TEN equal cage addresses independent of developed extent",
      c.letters.map(({letter,index})=>txt(25+(index-1)*44,152,letter+index,"small")).join("")+
      c.stages.map(({office,developed,reserved,difference},i)=>{
        const y=179+i*45;
        return txt(22,y+17,office)+rect(375,y+4,366,18,"field")+
          (reserved?rect(375,y+4,developed*366,18,"field2"):"")+
          txt(759,y+17,"Reserved "+(reserved??"—")+" · developed "+num(developed)+" · remaining "+(difference===null?"—":num(difference)));
      }).join("")+txt(22,470,"Opening slice: X 3.6, thickness .04, .18 × .14 finite hole. Source leading and trailing Toe faces persist separately.")+
      txt(22,492,"D issuance .382876570. The .40 comparison is separately developed. The last difference closes by election, without a rate.")+
      txt(22,514,"Anchored value and succession rule for this issued interval remain unresolved. No Atlas ordinal is substituted.")),548),
  c:panels("c","Resolutioning boundary and the reciprocal Projectioning","COMMON ONWARD comparison of the same registered investigative material. FT and TF retain independent charts.",[
    row("View A · signed finite source and SEVEN",oblique,[4,2,-2],21,
      [control(bodyFrame),set("trial",f.boundary.readbacks[2].seven.from,...f.boundary.readbacks[2].material.a.slice(0,2)),set("pair",f.boundary.readbacks[2].seven.rigid)],
      ["SIX and Table Camera retained. HALF interpolation "+num(f.boundary.readbacks[2].seven.side[0])+" vs rigid FOUR.","F(q,u,v) = P(q) + uB(q) + vR(q). Source station remains explicit."]),
    row("View B · corresponding mapped source and SEVEN",oblique,[6,3,-1.5],21,
      [control(bodyFrame),set("pair",f.boundary.readbacks[2].seven.to,...f.boundary.readbacks[2].material.b.slice(0,2))],
      ["Same exact TERM, TURN, Purchase, and elected station.","Corner interpolation commutes with the A/B chart. Mounted station YELLOW."]),
  ]),
  d:panels("d","Cup-to-Needle · three independent comparisons","Exact source points, finite nearest point and companion axis. Historical +35° Purchase remains independent.",[
    ...[n.baseline,n.common,n.carried,n.succession.steps[1]].map((entry,i)=>row(
      ["Native antecedent","A · common proper RE-Referencing","B · carried Cup with native shaft","C · particular Pocketing ordered trial"][i],
      section,[3,1.4,-2.55],55,[set("trial",entry.shaft,[entry.cup,onRoad(entry).finite]),set("pair",[entry.collar,entry.collarToNeedle.finite]),set("hit",...mark(entry.cup,entry.collar))],
      ["Cup finite "+num(onRoad(entry).distance)+" · axis "+num(onRoad(entry).axisDistance)+".",
        "Nearest finite "+v(onRoad(entry).finite)+".",i===3?"TWO prepared addresses share a ray. 12° then 18° is a bounded trial.":"Retains the same inherited anchor identities."])),
  ]),
  e:panels("e","Groundward and seated Registrationing","Sacral PITTONING, Waist, bilateral HIP, carried ZERO and ONE ON ONE retain differentiated sources.",[
    row("Carried +15° and independently fixed World",plan,[3,1,-2.5],48,
      [control(bodyFrame),set("trial",[seat.before.zero,seat.afterward.zero],[seat.before.cup,seat.afterward.cup]),
        set("hit",...mark(seat.worldZero,seat.groundward,seat.hip,seat.sacral,seat.seatedOne))],
      ["Carried ZERO "+v(seat.afterward.zero)+" · independent World ZERO "+v(seat.worldZero)+".",
        "Native HIP .35 and constitutional proxy 1.50; signed trial returns."]),
    row("Square axle, Pan and independent ONE ON ONE",section,[3,1,-3],64,
      [control(evidence.world.pan),set("trial",[seat.support.support.low,seat.support.support.high]),
        set("hit",...mark(seat.support.support.pivot,seat.sacral,seat.hip,seat.seatedOne))],
      [".10 PRETEND bearing block joins axle top .94 to native Pan underside 1.04.","Original native Pan station 24 continues to refuse with −.15 margin."]),
  ]),
  f:panels("f","Mixing Region, Bridge and receiving","One bounded Door alignment preserves the retained resource, two independent Lockings and the separate receiving Wall.",[
    row("Door, axle and Pan plan",plan,[3,.5,-3],82,
      [set("control",...workshop.mixing.axle,...evidence.world.pan),set("trial",...b.mixing.cylinders,b.door.trialRim),set("pair",b.sections[0])],
      ["Survey .12 to .85, radius .40; Pan underside 1.04.","Finite profile .12 × .02. Conservative Door width margin "+num(b.door.clearance[0])+"."]),
    row("Bridge first, then the LONGHOUSE receiving side",section,[3,2.45,-1.9],27,
      [control(bodyFrame),set("trial",b.stages,...b.sections),set("pair",b.staging.wall,...b.staging.apron),set("hit",...mark(b.tuple.cross.point,b.tuple.table.surface))],
      ["E centerline "+num(b.bridgeFirst.ancestorLength)+"; F loft with Wall approach "+num(b.bridgeFirst.developed)+".",
        "Native Pan and axle candidate envelope clear. Width .17 control refuses.", "Actual fitted supports and receipt remain separate."]),
  ]),
  g:panels("g","HERE lip, receiver and adjoining WEDGING","The new hinge uses the retained FOUR edge, while the independent original hinge miss remains evidence.",[
    row("Native FOUR hinge · rotate and recover",section,[3,1.9,-2.4],26,
      [set("control",s.hinge.oldHinge,s.hinge.source),set("trial",s.hinge.open,[s.hinge.from,s.hinge.toward]),set("pair",s.hinge.refold)],
      ["Native edge hinge extent FOUR. Original miss "+num(s.hinge.oldMiss)+".","Finite rigid Return at "+num(s.hinge.degrees)+"° preserves the appointed corners."]),
    row("Table-side receiving tangent and two finite faces",oblique,[6,3,-2.5],38,
      [set("trial",s.receiver.route),set("pair",...s.wedging.faces),set("hit",...mark(s.receiver.from,s.receiver.toward))],
      ["Earlier COB offset "+v(s.receiver.comparisonOffset)+". Terminal tangent +Y.","Cages 3 and 4 meet with zero finite section residual. Both faces retained."]),
  ]),
  h:panels("h","Frozen TURN · RE-STEP Wall and EIGHT","The real FT boundary already exists. Comparing its antecedent and consequent preserves its exact material authority.",[
    ...[["before",f.bow.before],["at",f.bow.at],["subsequent",f.bow.subsequent]].map(([key,record],i)=>row(
      ["Immediately before RE-STEP","At the atomic recorded RE-STEP","Subsequent SEVEN · supported comparison"][i],oblique,[4,2,-2.3],23,
      [control(bodyFrame),set("trial",record.centerline,...record.supports.map(v=>v.section)),set("pair",f.boundary.readbacks[i].seven.from)],
      ["Bow sampled length "+num(record.developed)+" · chord "+num(record.chord)+".",
        i===1?"Material 1 → 2. Groundward 7 → 8. Incoming closes.":"Sample support and curvature have a separately labeled PRETEND office."])),
    row("Particular RE-STEP Wall and reciprocal office",section,[3,2.3,-2.4],24,
      [set("control",...workshop.world.reliableWall),set("trial",...f.wall.path.map(leg=>leg.path)),set("pair",...f.wall.reciprocal)],
      ["XT TOWARD YT TOWARD YT TOWARD YT.","The first leg is native. Two further legs are constructed comparisons.",
        "UP ONE THROUGHBY OUT BY ONE · "+v(f.record.delta)+"."]),
  ]),
  i:panels("i","Bellows and Observationary Netting","The native 24° center ray is obstructed. A bounded alternative window witnesses the signed necessary aperture.",[
    row("Seated Eye, separate Light and native refusal",section,[3,2.5,-1.75],45,
      [control(bodyFrame),set("trial",observation.regarding.line),set("pair",observation.light.line),set("hit",...mark(observation.inherited.nativeHit))],
      ["Eye and Ray of Light have independent signed coordinates.","Four inherited sections, zero authored intersections, three casing occlusions."]),
    row("PRETEND aperture and signed finite section",front,[3,2.8,-1],76,
      [set("trial",observation.aperture.opening,observation.section.boundary),set("pair",...observation.netting.exactSourceSlices,...observation.comparator.sections),
        set("hit",...mark(observation.comparator.sectionPoint))],
      ["Finite .18 × .14 opening, .02 casing thickness, and oblique Ray transport.","An independent material specimen meets the plane. Temporal recording HELD."]),
  ]),
};

const atlas="docs/architecture/inspectioning/one-working-machine/";
const docs="docs/architecture/";
const incoming=atlas+"engineering-storybooking/follow-the-material/";
const files=[
  ...["AGENTS.md","giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md","giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md",
  "giraffe/GIRAFFE-M01-M18-ADJUDICATIONS.md","docs/workshop-milestone-one.md","test/browser/seventeenth_e_machine.mjs",
  docs+"constitutional-invariants/seventeenth-e-conformity.mjs",docs+"constitutional-invariants/native-inscription.json",
  docs+"constitutional-invariants/round-two.md",docs+"constitutional-operationings/round-five-appointmenting.txt",
  docs+"constitutional-operationings/round-eight-appointmenting.txt",docs+"constitutional-operationings/round-nine-appointmenting.txt",
  docs+"constitutional-operationings/prepositioning-register.md",docs+"constitutional-operationings/README.md",
  docs+"geometry/opening-slice-recovery-2026-11-17.txt",docs+"geometry/diagrams/opening-slice-projection-v15-witness.json",
  docs+"geometry/re-step-wall-canonical-inheritance-2026-11-16.md",incoming+"human-using/acceptance.md",
  incoming+"human-using/viewer-cross-reference.md",...["viewer-requirements.md","second-appliance-aligning/README.md","roundabout.mjs","fourteenth-gauge.md",
  "seventeenth-e-evidence.json","seventeenth-e-rail.mjs","seventeenth-d-authority.json","seventeenth-d-turn.mjs",
  "seventeenth-c-quarter.mjs","motor-witness.json","operating-witness.json","composition.json"].map(file=>atlas+file)].map(path=>[predecessor,path]),
  ["60a1beea2a4691b2612032300b51808af29576f8","giraffe/toykitassemblementing/toy-kit-moving-image"],
];
const references=files.map(([revision,path])=>({revision,path,
  blob:execFileSync("git",["rev-parse","--verify",revision+":"+path],{encoding:"utf8"}).trim()}));
const browser={anatomy:{baseline:n.baseline,successor:n.succession.steps[1]},
  bridge:{stages:b.stages,sections:b.sections,door:b.door,staging:b.staging},
  seam:{hinge:s.hinge,receiver:s.receiver,wedging:s.wedging},catchUp:c.identity,
  observation:state.observation.map(row=>({aperture:row.aperture,light:row.light,regarding:row.regarding,comparator:row.comparator}))};
function emit(name,contents) {
  const path=new URL(name,import.meta.url);
  if(mode==="--write") writeFileSync(path,contents);
  else assert.equal(readFileSync(path,"utf8")===contents,true,name+" differs from its registered derivation.");
}
const ledger="{\n"+Object.entries(state).map(([key,value])=>"  "+JSON.stringify(key)+": "+JSON.stringify(value)).join(",\n")+"\n}\n";
emit("seventeenth-f-ledger.json",ledger);
emit("seventeenth-f-sources.json",JSON.stringify(references,null,2)+"\n");
emit("seventeenth-f-viewer.json",JSON.stringify(browser)+"\n");
for(const [letter,svg] of Object.entries(drawing)) emit(link(letter),svg);
console.log("Seventeenth F · signed geometry, nine plates, registered sources and Viewer evidence "+(mode==="--write"?"written.":"verified."));
