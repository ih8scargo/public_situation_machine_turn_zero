import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {execFileSync} from "node:child_process";
import {readFileSync,writeFileSync} from "node:fs";
import native from "./composition.json" with {type:"json"};
import letters from "../../constitutional-invariants/native-inscription.json" with {type:"json"};
import {architecture,authority,frozenMoment} from "./seventeenth-d-turn.mjs";
import {registeredTable} from "./seventeenth-d-architecture.mjs";
import {compareRail,defaultElection,workshop} from "./seventeenth-e-rail.mjs";
import {composeFourteenthGeometry} from "./fourteenth-geometry.mjs";
import {finiteBridge,seamAndWedging} from "./seventeenth-f-geometry.mjs";
import {add,cross,dist,dot,lerp,loop,mean,scale,sub,tableImage,tableInverse,unit} from "./seventeenth-d-material.mjs";

export const predecessor="eff574df390b8af1c31dbe432a3658f17ce2b8aa";
export const humanSource="9657ff53c592f22ce7b2e82a8ee1ace1e750a5e57e976cd12164a7044acb2860";
const atlas="docs/architecture/inspectioning/one-working-machine/";
const constitution="docs/architecture/constitutional-operationings/";
const inputs="priv/grounding/eighteenth/";
export const configuredFilename=inputs+"configurationings.json";
export const fixtureNames=["bookshelf.json","gardening.json"];
const hash=input=>"sha256:"+createHash("sha256").update(input).digest("hex");
const origin=(path,entry,revision=predecessor)=>({path,entry,revision});
const chart=registeredTable;
const B=point=>tableImage(point,chart);
const inverse=point=>tableInverse(point,chart);
const F=architecture.apron;
const Q=architecture.quarter;
const up=[0,1,0];
const {common}=architecture;
const nativeThing=id=>native.things.find(t=>t.id===id);
const centreFrame=corners=>{
  const u=unit(sub(corners[1],corners[0]));
  const v=unit(sub(corners[3],corners[0]));
  return {center:mean(corners),u,v,normal:unit(cross(u,v)),corners};
};
const address=id=>"eighteenth:configuration/"+id;
const refs=[
  ["human","Embodied Constitutioning Human","Native bodily model and its registered references through the Seat and PITTONING."],
  ["zero","ZERO","The registered ZERO Groundward reference, with the transverse datum retained independently."],
  ["seat","Traversaling Craft Seat","Seated locality, differentiated from PITTONING and the Pan."],
  ["sacral","Sacral PITTONING","The registered Human stands UP through the originating purchase."],
  ["eye","Embodied Eye","Fixed Human bodily comparison. External optics are independent."],
  ["cob","COB","The one globular Traversaling body. Its FT and TF offices retain the CLASP."],
  ["six","Reliable SIX","Retained Framing and its signed boundaries."],
  ["landinging","THIS ONE STANDINGING LANDINGING","Independent circular constituent. Retains its native location and diameter."],
  ["here-approaching","THIS HERE APPROACHING LANDINGING","Historical independent HERE reference. Common physical interlock YELLOW."],
  ["next-approaching","THIS NEXT APPROACHING LANDINGING","Historical NEXT reference. Installed correspondence YELLOW."],
  ["here-square","HERE Square","The FOUR Square supplies the lip and issues through the SEAM."],
  ["ninth","NINTH PERCH","Centered XT TOWARD YT Working Flat, read from the exact common file."],
  ["bar","Transverse barring","Native 2.4 stock. Its datum affords the displayed offset from the FOUR SEAM."],
  ["seam","SEAM","UP ONE THROUGHBY OUT BY ONE gives the 45° comparison."],
  ["apron","Stage Apron","PASSAGING WAY. Pull toward HERE, fold down and up in the same registered comparison."],
  ["bridge","HERE Square Bridge","Separates DOWN UNDER and OVER ACROSS; all particular material retains this ancestry."],
  ["glass","Looking THROUGHING THROUGHING Glass","The source permits Regarding without issuing any Stringing."],
  ["gallery-floor","Gallery Floor","Supports the Groundward FROM file record."],
  ["gallery-door","Gallery Door","Receives the indexed material toward the LONGHOUSE."],
  ["lower-door","Cylinder Door","Little lateral Door to the REAL PRETEND TERRESTRIAL COMPUTER."],
  ["mixing","Mixing Region","Separate held mixing and Locking offices near the square axle."],
  ["rp-computer","REAL PRETEND TERRESTRIAL COMPUTER","Source Filing apparatus through its little lateral Door."],
  ["pp-computer","PRETEND PRETEND TERRESTRIAL COMPUTER","Reciprocal cabinet for the signed receiving plane and projected WEDGING."],
  ["computer","Real Terrestrial Computer","Invariant Groundward comparison. Different from the two PRETEND apparatus."],
  ["main-projection","Main Projectioning-er","Source-backed optical office and signed comparison."],
  ["staging-projection","Pretend Projectioning-er","Separate shoulder optical comparison."],
  ["table-camera","Invariant Table Camera","Independent fixed Camera retains its own World position."],
  ["table","RE-Surfacing Table","Retained World Table and Tuple TWO AND A HALF."],
  ["wall","LONGHOUSE Gallery Wall","Retained +45° upward receiver. Stage Apron has an independent passage office."],
  ["cage","XT TO XT Letter Cage","Retains native letter order and appointed receiving course."],
  ["rail","XT TO XT RAIL LINE","Ordered developed source rail, distinct from equal Configurationing."],
  ["understage","UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCE ROOM","PRETENDING FOR PRETENDING within the folded geometry."],
  ["cross","TWO Projectioning Cross","View A; the particular SEVENTH resolves a related aperture."],
  ["five","FIVE reciprocal confirmation","Differentiated Regarding back through FOUR toward THREE."],
  ["seven","Particular SEVEN","Source-bound interpolation and particular Pocketing recovery."],
  ["pointing","Pointing-able Thing","Direct identification and LIGHTING UP recover the registered identity."],
  ["axle","Square axle","Fixed native stock, with the Pan obstruction independently retained."],
  ["pan","Seat Pan","Original station 24 refusal at −.15; fitted support YELLOW."],
];
const aliases={ninth:"monitor",bar:"seam",apron:"stage-apron",understage:"stage-apron",cross:"cage-projection",
  five:"reliable",wall:"longhouse-wall"};
const hinge=seamAndWedging().hinge;
const bridgeRecord=finiteBridge();
const sourceGeometry={
  human:[architecture.ante.pittoning,architecture.anatomy[0].paths],
  zero:[Q.squares.ground.center,[[Q.squares.ground.center,architecture.ante.pittoning]]],
  ninth:[Q.squares.monitorFlat.center,[Q.squares.monitorFlat.boundary]],
  bar:[mean(F.nativeBar[0]),F.nativeBar],
  seam:[mean(F.seam),[F.seam]],
  apron:[mean(hinge.source),[loop(hinge.source)]],
  bridge:[architecture.ante.pittoning,[[architecture.ante.pittoning,...bridgeRecord.stages.slice(1)]]],
  "here-square":[Q.squares.here.center,[Q.squares.here.boundary]],
  "lower-door":[bridgeRecord.door.aligned,[bridgeRecord.door.trialRim]],
  understage:[mean(F.seam).map((n,i)=>n-(i===1?.7:0)),[F.toward,...F.panels]],
  cross:[Q.squares.cross.center,[Q.squares.cross.boundary,[[1,2.4,-1],[5,2.4,-1]],[[3,.4,-1],[3,4.4,-1]]]],
  five:[witnessFive(),[[witnessFive(),Q.squares.here.center]]],
  seven:[frozenMoment("pair").seven.center,[loop(frozenMoment("pair").seven.corners)]],
};
function witnessFive(){ return Q.wall.pins.from; }
const links={
  human:["seat","sacral","eye","cob"],zero:["bar","ninth","seam","here-square"],
  "ninth":["bar","seam","apron","understage","computer","cross","cob"],
  "seam":["bar","apron","here-square","bridge","wall"],"bar":["ninth","seam","cob"],
  "apron":["seam","here-square","understage","bridge"],"understage":["ninth","rp-computer","gallery-floor","bridge"],
  "rp-computer":["lower-door","mixing","pan","gallery-floor"],"lower-door":["rp-computer","mixing","gallery-floor","gallery-door"],
  "pp-computer":["main-projection","table-camera","table","cross"],"gallery-floor":["gallery-door","lower-door","understage"],
  "cob":["ninth","seat","bar","here-square"],"here-square":["bridge","apron","seam","here-approaching","next-approaching"],
  "bridge":["seat","here-square","rail","cage","wall"],"cross":["five","seven","ninth"],"seven":["cross","five","table"],
  "wall":["gallery-door","seam","rail"],"pointing":["eye","cob"],
};
const special={
  cob:["puff","clarify-clasp"],apron:["fold"],"lower-door":["door"],"rp-computer":["door"],"pp-computer":["cabinet"],
  understage:["door","cabinet"],ninth:["unfold"],bridge:["approach"],cross:["regard-five"],seven:["hold"],
};
const colors={cob:"cob",ninth:"glass",bar:"bar",seam:"seam",apron:"seam",understage:"auxiliary",cross:"card",seven:"accent",
  "rp-computer":"ground","lower-door":"door","pp-computer":"reciprocal","gallery-floor":"ground","gallery-door":"door",
  "here-square":"card",bridge:"seam",landinging:"ground",wall:"accent",table:"reciprocal",pointing:"accent",
  seat:"body",sacral:"body",eye:"body"};
const present={
  human:1,zero:0,
  "ninth":9, "seam":3,"bar":3,"apron":3,"here-square":4,"bridge":4,cross:2,five:5,seven:7,
  "pp-computer":9,"rp-computer":9,"lower-door":9,understage:9,
  "gallery-floor":0, "gallery-door":9, rail:6,cage:2,wall:3,table:5,"table-camera":5,
  seat:1,sacral:0,eye:2,cob:9,six:6,pointing:2,axle:1,pan:1,
};
const retainedDrawing=new Set(["human","zero","rp-computer","computer","seat","cob","six","landinging","here-square","ninth","bar","seam","apron","bridge","gallery-floor","lower-door","mixing","pp-computer","main-projection","table-camera","table","wall","cross","seven","pointing","axle","pan"]);

function references() {
  return Object.fromEntries(refs.map(([id,name,office])=>{
    const key=aliases[id]??id;
    const thing=nativeThing(key);
    const [point,paths]=sourceGeometry[id]??[thing.anchor,thing.paths];
    const relating=links[id]??["ninth","seat"];
    return [id,{id,name,office,point,paths,variant:"constitutional-reference",
      filing:origin(atlas+(sourceGeometry[id]?"seventeenth-d-turn.mjs":"composition.json"),key),
      registeredAddress:address("here/"+(present[id]??9)),chart:id==="table"||id==="table-camera"?"Table":"World",
      bearing:id==="bar"?[1,0,0]:id==="seam"||id==="wall"?unit([0,1,1]):[0,0,1],
      related:relating,affordments:["point","approach","return",...(special[id]??[])],
      standing:thing?.standing??"Inherited signed constitutional PRETEND reference",
      tone:colors[id]??"structure",visible:retainedDrawing.has(id)}];
  }));
}

export function loadFiles() {
  return fixtureNames.map(filename=>{
    const bytes=readFileSync(inputs+filename);
    const content=JSON.parse(bytes);
    assert.equal(content.filename,filename);
    return {...content,source:origin(inputs+filename,content.id,hash(bytes))};
  });
}

function materialFile(file,index) {
  const registered=Q.pocketings.records[index];
  const lower=Q.squares.ground;
  const groundCenter=add(lower.center,add(scale(lower.u,file.address[0]),scale(lower.v,file.address[1])));
  const ground=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>
    add(groundCenter,add(scale(lower.u, .15*u),scale(lower.v,.1*v))));
  const prepared=registered.footprint;
  const outcome=prepared.map(B);
  const plane=centreFrame(prepared);
  const receiving=centreFrame(outcome);
  const source=centreFrame(ground);
  const bridge=[architecture.ante.pittoning,mean(Q.squares.here.corners),mean(F.seam)];
  const centreline=[groundCenter,bridge[0],bridge[1],bridge[2],mean(prepared)];
  const rings=[ground,ground.map((p,i)=>add(lerp(p,prepared[i],.28),[0,.13,0])),
    ground.map((p,i)=>add(lerp(p,prepared[i],.61),[0,.27,0])),prepared];
  const sourceAnchor=letters.letters[0].samples[0].point;
  const sourceTail=letters.letters.at(-1).samples.at(-1).point;
  const channelDir=unit(sub(bridge[2],bridge[1]));
  const railLength=dist(bridge[2],bridge[1]);
  const turnLetter=letters.letters.map(({id,index,letter,word,samples})=>({
    id,index,letter,word,from:samples[0].purchase,toward:samples.at(-1).purchase,
    point:add(bridge[1],scale(channelDir,railLength*(samples[0].purchase+.5)/25)),
    toes:[samples[0].edges,samples.at(-1).edges]
  }));
  const local=(corners,[u,v])=>add(corners[0],add(scale(sub(corners[1],corners[0]),u),scale(sub(corners[3],corners[0]),v)));
  const fromStrokes=file.strokes.map(path=>path.map(p=>local(ground,p)));
  const appointedStrokes=file.strokes.map(path=>path.map(p=>local(prepared,p)));
  const seven=frozenMoment("pair").seven;
  const crosses={from:plane.center,world:Q.squares.cross.id,onTable:receiving.center};
  const recovering=add(lerp(crosses.from,seven.center,.35),[0,.16,0]);
  return {id:file.id,filename:file.filename,title:file.title,filing:file.source,
    term:file.term,turn:file.turn,address:file.address,sourceId:registered.key,
    anchor:groundCenter,here:appointedStrokes,across:appointedStrokes.map(path=>path.map(B)),
    ground:fromStrokes,source,plane,receiving,
    direction:{from:unit(registered.signedRay),reciprocal:sub(B(add(plane.center,unit(registered.signedRay))),B(plane.center)),
      reading:file.orientation,displayReflection:file.orientation==="rtl"?[1,0,0]:[-1,0,0]},
    projection:{chart,inverseResidual:Math.max(...prepared.map((p,i)=>dist(p,inverse(outcome[i])))),
      rings,ringsOver:rings.map(row=>row.map(B)),cross:crosses,
      volumeEdges:Array.from({length:4},(_,i)=>rings.map(r=>r[i])),
      developed:registered.distance,anchoredTurnIndex:null},
    bridge:{id:"bridge",path:bridge,ordered:[file.id,"groundward-folder","bridge","rail","cage",file.id+"/staging"],
      centreline},
    cage:{id:"cage",rail:"rail",from:sourceAnchor,tail:sourceTail,source:origin("docs/architecture/constitutional-invariants/native-inscription.json","3/6/9/7; N18 TOWARD M19"),
      letters:turnLetter},
    recovery:{cross:crosses.from,seven:seven.center,locus:recovering,
      returnPath:[recovering,lerp(recovering,architecture.ante.pittoning,.55),architecture.ante.pittoning],
      retained:{id:file.id+"/retained-pretend",term:file.term,turn:file.turn,hereHere:file.address,
        source:file.id,aperture:prepared,lastRezippering:file.id+"/registered-pretend-reread",
        actualQualification:null,receipt:null}},
    standing:"PRETEND · retained specimen",authority:newlyReadOnly(),related:["understage","bridge","rail","cross","seven","wall"],
    affordments:["point","approach","hold","return"],whatFor:"Inspect the filed specimen and its exact retained Pocketing."
  };
}

const newlyReadOnly=()=>({writes:false,receipt:null,acquisition:false});
const configSource=origin(configuredFilename,"20 signed Configurationings","eighteenth:configurationings/1");
const configs=()=>["here","across"].flatMap(course=>workshop.cards.map(card=>{
  const ribbon=compareRail({...defaultElection,card:card.index}).material.current;
  const paths=ribbon.paths;
  return {id:address(course+"/"+card.index),register:card.id,ordinal:card.index,span:1,boundary:[card.index,card.index+1],course,
    title:course==="here"?card.name:card.reverse.office,
    office:course==="here"?card.office:card.reverse.standing,standing:card.standing,
    source:origin(card.source.path,card.id,card.source.revision),filing:configSource,paths,across:paths.map(p=>p.map(B)),
    face:course==="here"?ribbon.front:ribbon.back,profile:{width:ribbon.width,thickness:ribbon.thickness},
    probeInterval:ribbon.station,permanentStockLength:null,anchoredTurnIndex:null,profileAuthority:"E bounded analytical comparison",
    object:["sacral","seat","cross","seam","here-square","five","six","seven","ninth","ninth"][card.index],
    returnTo:address((course==="here"?"across":"here")+"/"+card.index),
    related:["ninth","bridge","rail"],affordments:["point","approach","return"]};
}));

function perchPassage(things) {
  const ground=Q.squares.ground.corners;
  const cylinder=things["rp-computer"];
  const pointCloud=cylinder.paths.flat();
  const [x,y,z]=cylinder.point;
  const radius=Math.min(...[0,2].map(axis=>(Math.max(...pointCloud.map(p=>p[axis]))-
    Math.min(...pointCloud.map(p=>p[axis])))/2));
  const rim=[[x-radius,y,z],[x,y,z-radius],[x+radius,y,z],[x,y,z+radius]];
  const meridian=things.cob.paths[0].slice(0,-1);
  const quarters=[0,.25,.5,.75].map(fraction=>meridian[Math.round(fraction*meridian.length)]);
  return {
    office:"The COB furnishes the NINTH PERCH through ZERO",
    sequence:["zero","rp-computer","bridge","cross","ninth","cob"],
    stations:["zero","rp-computer","bridge","cross","ninth","cob"].map(id=>things[id].point),
    sections:[ground,rim,Q.squares.cross.corners,quarters],
    flat:Q.squares.monitorFlat.corners,
    cob:things.cob.id,ground:things.zero.id,surface:things.ninth.id,
    source:[things.zero.filing,cylinder.filing,things.cross.filing,things.cob.filing],
    finiteMount:null,standing:"PRETEND finite comparison",
  };
}

export function assemble(files=loadFiles()) {
  const theatre=composeFourteenthGeometry().theatre;
  const things=references();
  assert.ok(theatre.flooring.length===9&&theatre.doors.length===8);
  const floor=theatre.flooring;
  const rooms=theatre.doors.map((door,i)=>({id:door.id,index:i,title:door.name??"ROOMING "+String(i+1).padStart(2,"0"),
    path:door.corners.concat([door.corners[0]]),floor:[floor[i],floor[(i+1)%8]],point:mean(door.corners),
    filing:origin(atlas+"fourteenth-geometry.mjs","theatre/"+door.id)}));
  const anchor=Q.squares.monitorFlat.center;
  const record={schema:"eighteenth-theatre/1",predecessor,humanSource,
    referenceScope:Object.keys(things),things,configuration:configs(),boundary:[0,1,2,3,4,5,6,7,8,9,10],
    sourceFiles:files.map(file=>file.source),materials:files.map(materialFile),
    fixing:{readOnly:newlyReadOnly(),standingFixture:authority.material.term,consequence:authority.afterStep,
      earlierTurn:authority.material.turn,holds:"Actual acquisition, qualified RE-STEP, COB RE-ZIPPERING and new durable material remain HELD."},
    optical:{center:anchor,perch:Q.squares.monitorFlat,basis:[1,0,0],vertical:[0,1,0],alignedEye:common.optics.eye,
      signedSeam:[0,1,1],bearing45:45,chart,tableCamera:common.table.camera.origin,
      barOffset:sub(mean(F.nativeBar[0]),mean(F.seam)),compareFold:sub(hinge.center,mean(F.nativeBar[0])),
      flatOffset:sub(anchor,mean(F.nativeBar[0])),barLength:dist(...F.nativeBar[0]),seamLength:dist(...F.seam),
      currentCob:things.cob.point,clasp:{anchor:architecture.ante.pittoning,
        officeA:"FT",officeB:"TF",identity:things.cob.id,chart}},
    perch:perchPassage(things),
    folding:{hinge:hinge.from,toward:hinge.toward,axis:hinge.axis,folded:hinge.source,down:hinge.open,degrees:hinge.degrees,
      physicalMount:null,nativeThickness:architecture.apron.apronDepth,source:things.apron.filing},
    theatre:{floor,rooms,centered:anchor,supportScale:1,source:origin(atlas+"fourteenth-geometry.mjs","theatre"),
      roomingType:"PRETEND centered approach; native octagonal FLOORING"},
    canopy:{staging:bridgeRecord.staging,pan:bridgeRecord.mount.nativePan,trialClearance:bridgeRecord.supports}};
  return {...record,revision:hash(JSON.stringify(record))};
}

export function validate(pack) {
  assert.equal(pack.predecessor,predecessor);
  const {revision,...content}=pack;
  assert.equal(revision,hash(JSON.stringify(content)),"The same exact constituent record governs FT and TF.");
  assert.deepEqual(pack.optical.center,Q.squares.monitorFlat.center,"The centered NINTH Perch retains its originating reference.");
  assert.deepEqual(pack.theatre.floor,composeFourteenthGeometry().theatre.flooring,"The native octagon retains its uncompressed points.");
  assert.deepEqual(pack.optical.signedSeam,[0,1,1]);
  assert.equal(pack.optical.bearing45,45);
  assert.equal(pack.configuration.length,20);
  assert.deepEqual(pack.materials.map(r=>r.filename),fixtureNames);
  for(const course of ["here","across"]){
    const own=pack.configuration.filter(row=>row.course===course);
    assert.deepEqual(own.map(r=>r.ordinal),pack.boundary.slice(0,-1));
    assert.ok(own.every(c=>c.span===1&&c.anchoredTurnIndex===null&&c.filing.path===configuredFilename));
  }
  assert.deepEqual(pack.fixing.readOnly,newlyReadOnly());
  assert.deepEqual(pack.theatre.floor.at(-1),pack.theatre.floor[0]);
  assert.equal(pack.theatre.rooms.length,8);
  assert.ok(JSON.stringify(pack.perch)===JSON.stringify(perchPassage(references())),"The COB must furnish the Perch through ZERO and the registered WEDGING.");
  for(const r of pack.materials){
    assert.ok(pack.sourceFiles.some(file=>file.entry===r.id&&file.path===r.filing.path),"Groundward Filing required.");
    assert.deepEqual(r.bridge.ordered.slice(1,5),["groundward-folder","bridge","rail","cage"],"HERE Square Bridge and native rail ancestry required.");
    assert.deepEqual(r.cage.letters.map(l=>l.id),letters.letters.map(l=>l.id),"The inherited 25-letter Cage and ordered Rail remain operative.");
    assert.equal(r.source.corners.length,4,"WEDGING requires the exact finite Groundward Square.");
    assert.deepEqual(r.projection.rings[0],r.source.corners,"WEDGING starts from its filed Groundward Square.");
    assert.deepEqual(r.projection.rings.at(-1),r.plane.corners,"WEDGING terminates at its particular registered Plane.");
    assert.deepEqual(r.receiving.corners,r.plane.corners.map(B),"Reciprocal direction is a transformation of the same exact material.");
    assert.deepEqual(r.projection.ringsOver.at(-1),r.receiving.corners);
    assert.equal(r.recovery.retained.actualQualification,null);
    assert.equal(r.recovery.retained.receipt,null);
    assert.equal(r.projection.inverseResidual<1e-10,true);
    assert.equal(r.recovery.retained.source,r.id);
    assert.deepEqual(r.recovery.retained.hereHere,r.address);
    assert.deepEqual(r.authority,newlyReadOnly());
  }
  assert.deepEqual(Object.keys(pack.things),refs.map(([id])=>id),"The bounded reference exception preserves each applicable Thing.");
  assert.deepEqual(Object.keys(pack.things),pack.referenceScope);
  assert.ok(Object.values(pack.things).every(t=>pack.configuration.some(c=>c.id===t.registeredAddress)));
  assert.ok(Object.values(pack.things).every(t=>t.office&&t.related.every(id=>pack.things[id])),"The Thing furnishes its own registered office and relations.");
  assert.ok(Object.values(pack.things).every(t=>t.filing&&t.bearing&&t.related.length&&t.affordments.includes("point")));
  return pack;
}

const files=[
 "AGENTS.md","giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md","giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md",
 atlas+"composition.json",atlas+"seventeenth-d-turn.mjs",atlas+"seventeenth-e-rail.mjs",atlas+"seventeenth-f-geometry.mjs",
 atlas+"roundabout.mjs",atlas+"viewer-requirements.md",atlas+"conjoint-build-plan.md",
 atlas+"fourteenth-geometry.mjs",atlas+"second-appliance-aligning/README.md",
 atlas+"engineering-storybooking/follow-the-material/human-using/acceptance.md",
 atlas+"engineering-storybooking/follow-the-material/human-using/viewer-cross-reference.md",
 "docs/architecture/inspectioning/constitutional-appliance-alignment.md",
 "docs/architecture/constitutional-invariants/native-inscription.json",
 constitution+"pre-commissioning-morphology.md",constitution+"seventeenth-f-registrationings.json",
];
export const sources=()=>[...files.map(path=>[predecessor,path]),
 ["60a1beea2a4691b2612032300b51808af29576f8","giraffe/toykitassemblementing/toy-kit-moving-image"]
].map(([revision,path])=>({path,revision,blob:execFileSync("git",["rev-parse",revision+":"+path],{encoding:"utf8"}).trim()}));

if(["--write","--check"].includes(process.argv[2])){
  const record=validate(assemble());
  for(const [file,value] of [[configuredFilename,record],[atlas+"eighteenth-sources.json",sources()]]){
    const desired=JSON.stringify(value)+"\n";
    if(process.argv[2]==="--write") writeFileSync(file,desired);
    else assert.equal(readFileSync(file,"utf8")===desired,true,file+" differs from its exact source construction.");
  }
  console.log("Eighteenth Groundward Filing · exact common configuration, references and two independent Pocketings.");
}
