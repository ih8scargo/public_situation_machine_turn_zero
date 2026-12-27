// Read-only replay of public registered geometry at the sealed executable.
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync,writeFileSync} from "node:fs";
import {join,resolve} from "node:path";
import {pathToFileURL} from "node:url";

const executable="8bcf1b3e474f8ead2acf349864f8c96710e7d55b";
assert.ok(process.argv[2],"Supply a checkout of the exact ordinary executable");
const checkout=resolve(process.argv[2]);
assert.equal(execFileSync("git",["rev-parse","HEAD"],{cwd:checkout,encoding:"utf8"}).trim(),executable);

const prefix="docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/";
const constitution="docs/architecture/constitutional-invariants/";
const architecture="lib/public_situation_machine_turn_zero/architecture/";
const source=path=>execFileSync("git",["show",executable+":"+path],{cwd:checkout,encoding:"utf8",maxBuffer:64*1024*1024});
const importExact=async path=>{
  assert.equal(readFileSync(join(checkout,path),"utf8"),source(path));
  return import(pathToFileURL(join(checkout,path)));
};
const {prepare,sources}=await importExact(prefix+"model.mjs");
const {originate}=await importExact(prefix+"embodied-geometry.mjs");
const {furnishTheatre}=await importExact(prefix+"theatre.mjs");
const {embodied,collarTransfer}=await importExact(prefix+"impression.mjs");
const {bodyPlacement,composePretend,registeredCamera,foldedNinth,returnNinth,verifyPlacement}=
  await importExact(constitution+"pretend-registration.mjs");

const g=prepare(Object.fromEntries(Object.entries(sources).map(([key,path])=>[key,JSON.parse(source(path))])),{minLevel:-2});
const origin=originate(g),theatre=furnishTheatre(g,origin);
const model=composePretend(g,origin,theatre,axis=>collarTransfer(g,embodied(g),axis,true).transfer);
const p=JSON.parse(readFileSync(new URL("./gallery-bearings-evidence.json",import.meta.url)));
const exact=JSON.parse(readFileSync(new URL("./common-eight-evidence.json",import.meta.url)));
const world=JSON.parse(source("docs/architecture/inspectioning/machine-atlas/source-world.json"));
const [zero,foot,seat]=world.fixed.zero_one;
const [stanchionFoot,roof]=world.fixed.post;
const eye=p.native.fixed.eye.origin;
const light=p.native.fixed.light.origin;
const camera=registeredCamera(model,"table");
const snail=registeredCamera(model,"snail");
const tableDatum=model.table.datum;
const vector=([x,y,z])=>[x,z,-y];
const sign=([x,y,z])=>[x+3,z+5.02,.4-y];
const native=([x,y,z])=>[x-3,.4-z,y-5.02];
const add=(a,b,t=1)=>a.map((x,i)=>x+t*b[i]);
const sub=(a,b)=>add(a,b,-1);
const dot=(a,b)=>a.reduce((sum,x,i)=>sum+x*b[i],0);
const norm=a=>Math.hypot(...a);
const near=(a,b)=>assert.ok(norm(sub(a,b))<1e-9,JSON.stringify({a,b}));
const read=(name,A)=>({name,A,B:sign(A)});
function uses(path,...tokens){
  const contents=source(path);
  for (const token of tokens) assert.ok(contents.includes(token),path+" lacks "+token);
  return path;
}

near(stanchionFoot,foot);
near(sub(zero,foot),[0,0,1]);
near(sub(camera.eye,tableDatum),[0,3,0]);
near(sub(eye,seat),[0,.63,0]);
near(snail.eye,model.seam.eye);
assert.equal(model.snail.mount,null);
assert.equal(origin.standing.mount,null);
assert.equal(origin.standing.radius,4);
assert.equal(origin.standing.native.radius,1.5);
assert.equal(origin.standing.paths.length,8);

const from=eye, raised=add(from,[0,.1,0]);
const vertical=exact.gallery.map(row=>{
  const bearing=row.own.ray;
  const nominal=dot(from,bearing), trial=dot(raised,bearing);
  assert.ok(Math.abs(trial-nominal)<1e-12);
  near(sub(sign(raised),sign(from)),[0,0,-.1]);
  near(native(add(sign(raised),vector([0,-.1,0]))),from);
  return {door:row.name,nominal,trial};
});

const reversed=returnNinth(model,90);
for(const [i,corner] of reversed.entries())near(corner,model.fold.vertices[i]);
const tableBody=bodyPlacement(model,g,"table");
const terms=[{id:"trial 1",material:"public local control 1",revision:1,extent:{interimTail:{point:[3,1.63,-2.62]}}},
  {id:"trial 2",material:"public local control 2",revision:2,extent:{interimTail:{point:[4,1.83,-2.12]}}}];
const withTerms=terms.map(term=>bodyPlacement(model,g,"table",term));
for(const result of withTerms){
  near(result.body.origin,tableBody.body.origin);
  assert.equal(result.material.receipt,null);
}
const substituted=structuredClone(withTerms[1]);
substituted.body.origin=add(terms[1].extent.interimTail.point,[0,1,0]);
assert.throws(()=>verifyPlacement(model,substituted),/same native JANUSITE section/);

const offices=[
  {id:"CI-001",title:"Standinging Landinging",reference:origin.standing.center,
    disposition:"Repaired in the registered PRETEND drawing",
    limit:"The appointed radius 4 draws at Groundward F. The historical radius 1.5 and the SIX cylinder are separate. Installed binding remains open.",
    files:[uses(constitution+"origin-registration.mjs","export function appointedCircle","mount: null"),
      uses(prefix+"embodied-drawing.mjs","verifyCircle(standingForView","data-appointed-landinging"),
      uses(architecture+"at_rest_scene.ex",'lines(volume["ringsA"])')]},
  {id:"CI-026",title:"Perpendicular NINTH Flat",reference:[1.97,3.91,-1],
    disposition:"Ordered native Flat available after selection",
    limit:"The initial opening sheet has an independent XY chart. The NINTH drawing uses the registered Flat when explicitly selected. Physical support is open.",
    files:[uses(architecture+"ninth_perch.ex","basis: [[-1, 0, 0], [0, 1, 0], [0, 0, -1]]"),
      uses("assets/js/at-rest-aperture.js","toggleNinthInscription()","this.viewFrom(perch.groundward.eye, perch.origin)"),
      uses(prefix+"embodied-drawing.mjs","Original opening XY")]},
  {id:"CI-027",title:"INNER FACE OF NINE",reference:[3.666666667,3.794444444,-1],
    disposition:"Qualified local opening and finite optical Regard",
    limit:"The legacy phase requires the exact SEAM occasion and renewed passage. Current THROUGH is an optical selection. The same mounted INNER face and ceiling remain unjoined.",
    files:[uses(prefix+"embodied-use.mjs",'action === "step-within"',"opening?.witness === origin.seam.id"),
      uses("assets/js/at-rest-aperture.js",'if (mode === "through-ninth")',"perch.optics.eye.from, perch.optics.eye.toward")]},
  {id:"CI-031",title:"Snail House ceiling Camera",reference:snail.eye,
    disposition:"Registered PRETEND Camera remains distinct from TABLE",
    limit:"The SEAM midpoint is registered. The local 45° comparison uses an adapted rear section. The real ceiling hinge, optical calibration and rendered ordinary ceiling office remain open.",
    files:[uses(constitution+"pretend-registration.mjs","const eye=mean(...endpoints)","nativeRear","mount:null"),
      uses(prefix+"embodied-drawing.mjs",'cameraRole:"addressed-door"')]},
  {id:"CI-032",title:"Regarding THROUGH NINE",reference:eye,
    disposition:"Signed finite front and rear NINTH receive the seated ray",
    limit:"The raised FIVE control misses both front and rear. Native Monitor and the blocked upper path retain their own conditions.",
    files:[uses(architecture+"ninth_perch.ex","aperture ++ [eight]","five_control: passage"),
      uses(architecture+"reciprocal_optics.ex","through_ninth_clearance?","forward: hit.inside and hit.parameter > @epsilon")]},
  {id:"CI-033",title:"UP OVER Diorama",reference:[4.5,6,0],
    disposition:"Ordinary comparison switches have a saved view",
    limit:"The through-NINTH, addressed Door and whole model render in different views. Full ordinary glance into the appointed furnished Grand Theatre remains unverified.",
    files:[uses("assets/js/at-rest-aperture.js","showTheatre(mode)", "this.model.view = this.theatreView","this.theatre.show(mode)"),
      uses(prefix+"embodied-drawing.mjs","plotRegistered(targets,camera)")]},
  {id:"CI-069",title:"COB UP BY ONE FROM TABLE",reference:tableBody.body.origin,
    disposition:"Repaired in the registered articulated placement",
    limit:"Two material terminal substitutions change the material report and leave the root at (6, 4, −2). The terminal-relative root fails verification. Loaded fitting remains open.",
    files:[uses(constitution+"pretend-registration.mjs",'kind==="table" ? add(model.table.datum,appointed.body.tableUp)'),
      uses(prefix+"embodied-drawing.mjs","table.place(placement.body.origin)")]},
  {id:"CI-034",title:"Invariant TABLE Camera",reference:camera.eye,
    disposition:"Banked on the exact TABLE and Crossing controls",
    limit:"THREE UP from (6, 3, −2). All four rendered corners agree in native space in A and B. Installed Camera support remains held.",
    files:[uses(architecture+"computatorium.ex",'invariant_camera: cup["camera"]'),
      uses("assets/js/at-rest-aperture.js","this.viewFrom(reading.render.origin, reading.render.target)")]},
];

// Every office gets eight detached signed sightlines. This read cannot qualify a bearing
// as a consumer of that office. That requires the named source and its ordinary call.
for(const office of offices){
  office.views=exact.gallery.map(row=>{
    const from=add(eye,row.own.ray,-.25);
    const to=office.reference;
    const step=sub(to,from);
    near(add(to,step,-1),from);
    near(native(add(sign(to),vector(step),-1)),from);
    return {bearing:row.name,from,to,nativeExtent:norm(step),
      azimuth:Math.atan2(step[0],step[2])*180/Math.PI,
      elevation:Math.atan2(step[1],Math.hypot(step[0],step[2]))*180/Math.PI,
      signedDirection:vector(step),reverse:from};
  });
}
const places=[
  read("Constitutional HERE · reliable FOUR",[3,2.4,-3]),
  read("Groundward ZERO",zero),read("Stanchion Post foot",foot),read("Seat",seat),read("Seated Eye",eye),
  read("Stanchion roof",roof),read("Structural TABLE",tableDatum),read("Invariant TABLE Camera",camera.eye),
  read("Registered Snail House Camera",snail.eye),read("Independent Light",light),
  read("NINTH Flat",offices[1].reference),read("Reliable Monitor plane center",add(model.seam.eye,[0,-2,0])),
  read("Transverse SEAM",model.seam.eye),
  read("COB Table root",tableBody.body.origin)
];
for(const place of places)near(native(place.B),place.A);

const behind=p.native.arcs.flatMap(d=>d.pockets.filter(p=>p.transported_two.parameter<0).map(p=>({door:d.index,pocket:p.ordinal,t:p.transported_two.parameter})));
assert.deepEqual(behind.map(p=>p.door),[4,4,5,5,6,6,7,7]);
assert.ok(Math.abs(behind[1].t+26.025250876)<1e-9);
const axisFour=exact.axisTrial.cuts[3].cut;
assert.ok(axisFour.t<0 && exact.axisTrial.shell.t>0);
uses(architecture+"gallery_plan.ex","angular: opening_read(corners, eye, angular)","defp camera_read");
uses(architecture+"at_rest_five_attachment.ex","forward: nil","inverse: nil","fifth_point: nil");
const result={executable,places,offices,vertical,behind,axisFour,shell:exact.axisTrial.shell,
  monitorBounds:world.stock["cb:monitor"].bounds,
  groundSwap:{from:foot,to:zero,offset:sub(zero,foot),signed:vector(sub(zero,foot))},
  snail:{eye:snail.eye,aim:model.snail.aim,nativeRear:model.snail.nativeRear,adapter:model.snail.adapter,
    angle:model.snail.angle,nativeAngle:model.snail.nativeAngle},
  nine:{folded:foldedNinth(model,90),returned:reversed},
  cob:{tableRoot:tableBody.body.origin,section:bodyPlacement(model,g,"segmentationing").body.origin,
    substituted:substituted.body.origin,error:norm(sub(tableBody.body.origin,substituted.body.origin))}
};
writeFileSync(new URL("./eight-bearing-inspection.json",import.meta.url),JSON.stringify(result)+"\n");
console.log("Eight offices with 64 signed returns, eight vertical trials, K-03 extensions and K-04 dual endpoints.");
