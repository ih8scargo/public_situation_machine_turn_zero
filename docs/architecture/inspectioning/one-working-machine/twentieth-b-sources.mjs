import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";
const root=new URL("../../../../",import.meta.url);
const atlas="docs/architecture/inspectioning/one-working-machine/";
const read=path=>JSON.parse(readFileSync(new URL(path,root),"utf8"));
const source={
  atlas:atlas+"composition.json", planes:atlas+"seventeenth-e-evidence.json",
  finite:atlas+"seventeenth-f-ledger.json", footing:atlas+"operating-witness.json",
  filing:"priv/grounding/eighteenth/configurationings.json",
  responsive:"priv/grounding/nineteenth-registration.json"
};
const c=read(source.atlas), e=read(source.planes), f=read(source.finite), o=read(source.footing);
const {things,configuration}=read(source.filing);
const r=read(source.responsive);
const atlasThings=Object.fromEntries(c.things.map(thing=>[thing.id,thing]));
const select=ids=>Object.fromEntries(ids.map(id=>[id,atlasThings[id].paths]));
const plane=id=>e.planes.find(p=>p.id===id);
const chart=e.world.chart;
const image=point=>chart.table.map((value,k)=>value+chart.basis.reduce((sum,axis,i)=>sum+axis[k]*(point[i]-chart.native[i]),0));
const next=plane("constitutional:NEXT");
const groups=[
  [0,"FROM HERE","sacral",["rest","groundward-foundations","rest"]],
  [1,"UP UPON","seat",["seated","disengaged","clasping","un-clasping","common-onward"]],
  [2,"TOWARD","cross",["regarding","appoint","closure"]],
  [3,"ALONG THROUGH","seam",["author","fashion","fashioning-measure"]],
  [4,"OVER ACROSS","here-square",["materials","alongside","three"]],
  [5,"BY WAY OF THERE OVER ACROSS ENGAGING-MENTING","five",["return-material","up-staging","chair-return"]],
  [6,"THROUGHBY","six",["ribbon","withheld"]],
  [7,"UP OVER ACROSS","seven",["collar","bridge","chair-staging"]],
  [8,"ROUNDABOUT","glass",["globular","corner-circle"]],
  [9,"DOWN UNDER","understage",["fold","chair-draft"]]
];
const cards=configuration.map(face=>{
  const [n,bearing,thing,poses]=groups[face.ordinal];
  const predecessor=n===0?null:configuration.find(c=>c.ordinal===n-1&&c.course===face.course);
  return {id:face.id,previous:predecessor?.id??null,reciprocal:face.returnTo,bearing,thing,
    office:face.office,from:things.sacral.point,toward:face.paths[0].at(-1),
    source:face.source,poses:[...new Set(poses)]};
});
const frozen=Object.fromEntries(c.poses.map(({id,label,spotlight})=>[
  id,{label,paths:select(spotlight.filter(id=>atlasThings[id]))}
]));
assert.ok(Object.keys(frozen).every(id=>groups.some(group=>group[3].includes(id))));
const foot=f.bridge.receiver;
assert.ok(Math.abs(foot.difference-.1)<1e-10);
assert.deepEqual(foot.native[0],foot.comparative[0]);
const packed={source,cards,frozen,
  separateFrozen:e.frozen.map(p=>({id:p.id,name:p.name})),
  squares:[
    {...plane("grounded-HERE"),office:"FROM OUT OF THE GROUND FROM HERE"},
    {...plane("constitutional:HERE"),office:"UP OVER ACROSS FROM HERE"},
    {...plane("monitor-FOUR-projected-HERE"),office:"HERE HERE · transverse purchase"},
    {id:"field-side",office:"THROUGH FROM HERE OVER ACROSS TOWARD THERE",center:image(next.center),boundary:next.boundary.map(image),sourceBoundary:next.boundary}
  ],
  chart,pivot:e.origins.pittoning,seat:e.origins.seat,groundward:e.origins.groundward,
  piece:{id:"one-machine-piece",fixed:select(["world","six","seat","axle","landinging","groundward-zero","table","table-camera","quadrangling","seam","stage-apron","bridge","longhouse-wall","glass","pan","tube"]),
    lower:[...f.seat.source.native.anatomy.slice(3,6),...f.seat.source.native.anatomy.slice(9,12)],upper:[...f.seat.source.native.anatomy.slice(0,3),...f.seat.source.native.anatomy.slice(6,9),...f.seat.source.native.anatomy.slice(12,15)],
    fittings:select(["cup","collar","needle","sail","cage","human-bearing","main-projection","staging-projection"])},
  cob:{center:atlasThings["cob-table-through"].paths[0].at(-1),native:things.cob},
  threshold:{mixing:f.bridge.mixing.cylinders,apertures:[f.bridge.door.nativeRim,f.bridge.door.trialRim],valve:r.mixing.valve,through:f.bridge.stages,pan:f.bridge.mount.nativePan},
  foot:{native:foot.native,comparison:foot.comparative,delta:foot.difference,coil:o.assembly.footings[0],framing:o.assembly.frames[0].id},
  diagonal:e.wall
};
const target=new URL("priv/grounding/twentieth/lawful-relationings.json",root);
const bytes=JSON.stringify(packed)+"\n";
if(process.argv.includes("--write")) writeFileSync(target,bytes);
else assert.equal(readFileSync(target,"utf8"),bytes);
