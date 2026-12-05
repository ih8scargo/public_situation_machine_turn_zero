import assert from "node:assert/strict";
import {readFile, writeFile} from "node:fs/promises";
import {composeSeventeenthSuccession, SEVENTEENTH_SUCCESSION_SOURCE} from "./seventeenth-succession.mjs";
import {composeSeventeenthPurchase} from "./seventeenth-purchase.mjs";

const model=composeSeventeenthSuccession({embodied:composeSeventeenthPurchase()});
const stations=new Map(model.stations.map(s=>[s.id,s]));
const {wall,consequent,needle,footing,holding,onward,gallery}=model;
const project={
  oblique:([x,y,z])=>[x+.40*z,-y+.24*z],
  section:([,y,z])=>[z,-y],
  plan:([x,,z])=>[x,-z],
};
const edit=(id,paths,kind="native")=>({id,paths,kind});
const sourceRef="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"+SEVENTEENTH_SUCCESSION_SOURCE+"/";
const signed=(point,decimals=4)=>point.map(n=>n.toFixed(decimals).replace("-","−")).join(", ");
const html=text=>String(text).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll('"',"&quot;");
const points=coords=>coords.map(p=>p.map(n=>n.toFixed(2)).join(",")).join(" ");

function plot(panel,index) {
  const projection=project[panel.view];
  const all=panel.layers.flatMap(layer=>layer.paths.flat()).map(projection);
  const low=[Math.min(...all.map(p=>p[0])),Math.min(...all.map(p=>p[1]))];
  const high=[Math.max(...all.map(p=>p[0])),Math.max(...all.map(p=>p[1]))];
  const chart=panel.single ? [42,161,823,398] : [42+420*index,161,403,398];
  const [x,y,width,height]=chart;
  const scale=Math.min((width-90)/Math.max(.001,high[0]-low[0]),(height-86)/Math.max(.001,high[1]-low[1]));
  const map=point=>projection(point).map((n,i)=>
    (i===0?x+width/2:y+height/2+13)+(n-(low[i]+high[i])/2)*scale);
  const layers=panel.layers.flatMap(layer=>layer.paths.map(path=>{
    const vertices=path.map(map);
    const local=html(path.map(p=>signed(p)).join(" · "));
    const attrs='class="'+layer.kind+'" data-constituent="'+html(layer.id)+'"';
    const title="<title>"+html(layer.id)+" · "+local+"</title>";
    return vertices.length===1 ? '<circle '+attrs+' cx="'+vertices[0][0].toFixed(2)+'" cy="'+vertices[0][1].toFixed(2)+'" r="4">'+title+'</circle>'
      : '<polyline '+attrs+' points="'+points(vertices)+'">'+title+'</polyline>';
  }));
  return '<g role="group" aria-label="'+html(panel.name)+'">'+
    '<rect x="'+x+'" y="'+y+'" width="'+width+'" height="'+height+'" rx="12" class="field"/>'+
    '<text class="panel" x="'+(x+20)+'" y="'+(y+32)+'">'+html(panel.name)+'</text>'+layers.join("\n")+'</g>';
}

function svg({id,title,desc,panels,notices,refs}) {
  const label=(text,y,x=42)=>'<text x="'+x+'" y="'+y+'">'+html(text)+'</text>';
  const references=refs.map((ref,i)=>'<a href="'+sourceRef+ref.path+'" ><text x="42" y="'+(701+i*19)+'" class="ref">'+html(ref.path)+'</text></a>');
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 908 774" lang="en" role="img" aria-labelledby="title desc">
<title id="title">${html(title)}</title>
<desc id="desc">${html(desc+" "+notices.join(" "))}</desc>
<style>
  .paper { fill:#101e30; } .field { fill:#152b40; stroke:#406077; }
  text { fill:#e3eff5; font:14px system-ui,sans-serif; }
  .title { font-size:29px; font-weight:700; } .panel { font-size:18px; font-weight:600; }
  .native,.derived,.trial,.refusal { stroke-width:2.3; stroke-linejoin:round; stroke-linecap:round; fill:none; }
  .native { stroke:#92e0d5; } .derived { stroke:#a5c9ff; } .trial { stroke:#fbd78d; stroke-dasharray:6 5; }
  .refusal { stroke:#ffad9d; stroke-dasharray:3 4; }
  .ref { fill:#a5c9ff; text-decoration:underline; font-size:12px; }
</style>
<rect width="908" height="774" class="paper"/>
<text class="title" x="42" y="59">${html(title)}</text>
${label(desc,90)}
<g aria-label="Geometry legend">
<line class="native" x1="43" x2="69" y1="123" y2="123"/>${label("Native",128,76)}
<line class="derived" x1="159" x2="185" y1="123" y2="123"/>${label("Derived",128,192)}
<line class="trial" x1="287" x2="312" y1="123" y2="123"/>${label("Comparison",128,319)}
<line class="refusal" x1="486" x2="511" y1="123" y2="123"/>${label("Refusal or unresolved joint",128,518)}
</g>
${panels.map(plot).join("\n")}
${notices.map((notice,i)=>label(notice,592+23*i)).join("\n")}
${references.join("\n")}
</svg>
`;
}

const plates=[
  {id:"e",title:"Plate E · The pinned RE-STEP Wall",desc:"Originating signed FOUR chart and the retained Diagonal B.",
    panels:[{name:"Signed plan of the appointed line",view:"plan",layers:[
      edit("FOUR framed Crossing",[[...wall.pins.corners,wall.pins.corners[0]]]),
      edit("Diagonally pinned current TURN",[[wall.pins.from,wall.pins.center,wall.pins.toward]],"derived"),
      edit("Originating central PINNING",[[wall.pins.center]],"derived"),
      edit("Unfitted Valve reference and its pedal travel",[[wall.valve.reference],wall.valve.pedalEndpoints],"refusal")]},
      {name:"Pedal, plane and Valve comparison",view:"section",layers:[
        edit("Originating diagonal",[[wall.pins.from,wall.pins.toward]],"derived"),
        edit("Pedal travel", [wall.valve.pedalEndpoints],"trial"),
        edit("Signed plane incidence",[[wall.valve.planeIncidence.point]],"trial"),
        edit("Valve reference",[[wall.valve.reference]],"refusal")]}],
    notices:["XT TOWARD YT TOWARD YT TOWARD YT retains its particular TURN and Tail-of-String.",
      "FOUR, FIVE and SIX retain their distinct R62 offices. The historical profile awaits a common mount.",
      "The two successive YT extents, Gimbalizing PITON and finite Valve throat remain YELLOW."],
    refs:[wall.source,wall.pins.source,wall.ancestry]},
  {id:"f",title:"Plate F · The consequent Standing",desc:"UP ONE, THROUGHBY, OUT BY ONE along the inherited signed legs.",
    panels:[{name:"Signed section and reciprocal Regarding",single:true,view:"section",layers:[
      edit("Prior and consequent Standing",[consequent.path],"derived"),
      edit("Antecedent FROM",[[consequent.from]]),
      edit("The upper intermediary",[[consequent.through]]),
      edit("Consequent TOWARD",[[consequent.toward]])]}],
    notices:["Signed World displacement 0, +1, +1. The reciprocal readback returns the exact starting locality.",
      "RE-STEP, COB RE-ZIPPERING and access to the acquired consequence retain their separate offices.",
      "Physical receipt and the ensuing loaded material support remain HELD or YELLOW within their offices."],
    refs:[consequent.source,needle.source]},
  {id:"g",title:"Plate G · Intermediate Holding",desc:"Actual Survey envelope and differentiated Cup, Collar, Pan and square axle.",
    panels:[{name:"Section through the retained stock",view:"section",layers:[
      edit("Under-Seat survey outline",holding.sections,"trial"),
      ...holding.support.map(item=>edit(item.id,item.paths)),
      edit("Native Ribbon refusal",[[holding.nativeRefusal.from,holding.nativeRefusal.hit,holding.nativeRefusal.toward]],"refusal")]},
      {name:"Plan of the independent boundaries",view:"plan",layers:[
        edit("Under-Seat survey outline",holding.sections,"trial"),
        ...holding.support.map(item=>edit(item.id,item.paths)),
        edit("Incoming scoped Pan contact",[[holding.incoming.finiteSeatPanPoint]],"derived")]}],
    notices:["Surveyed gross 0.46720 and selected free 0.35512 cubic extents. Fitted basin contour remains YELLOW.",
      "Incoming closure checks its own authority. The outgoing Locking retains a separate release.",
      "Native station 24 refuses at −0.15 extent. Two closing faces, physical seal and actual receipt are unqualified."],
    refs:[holding.source,holding.cupCollar.earlierSignedComparison]},
  {id:"h",title:"Plate H · ONWARD and UPSTANDING",desc:"Same ordered finite R58 and the detached bend, Floor and Door comparisons.",
    panels:[{name:"Material succession and native boundaries",view:"oblique",layers:[
      edit("Ordered finite R58",stations.get("onward-bends").paths.slice(0,onward.sections.length+1)),
      edit("ONWARD and UPSTANDING comparison",onward.bends.map(bend=>bend.points),"trial"),
      edit("Gallery FLOORING and Door",stations.get("gallery-succession").paths)]},
      {name:"Signed elevation of the separated Floor",view:"section",layers:[
        edit("Onward retained material",onward.sections.filter(s=>s.station>=63).map(s=>[...s.vertices,s.vertices[0]])),
        edit("Detached bends",onward.bends.map(bend=>bend.points),"trial"),
        edit("Low Floor and Door offset",[[gallery.floorDatum,gallery.doorDatum]],"derived")]}],
    notices:["The archived /62 shared material cell is preserved once. The onward material keeps its half-twist.",
      "The onward vertices lie at least 0.459961095 above the native Floor datum. The fitted Floor inlet remains YELLOW.",
      "The low Floor-to-Door rise is +0.94 against the square axle’s +1.00. The two charts retain their native separation."],
    refs:[onward.source,onward.bends[0].source,gallery.source]},
  {id:"i",title:"Plate I · The conjoint supporting assembly",desc:"Groundward support, intermediate Holding and onward support in one signed World frame.",
    panels:[{name:"Conjoint frame · Groundward to Gallery",single:true,view:"oblique",layers:[
      ...holding.support.map(item=>edit(item.id,item.paths)),
      edit("Intermediate Holding survey",holding.sections,"trial"),
      edit("Finite Footings and R58 section",stations.get("finite-footing").paths),
      edit("Native R58 and detached onward comparison",[
        ...onward.bends.map(bend=>bend.points), stations.get("onward-bends").paths[0]],"trial"),
      edit("Gallery FLOORING and Door",stations.get("gallery-succession").paths),
      edit("Needle issuing residual",[[needle.nativeProjection,needle.issuance]],"refusal")]}],
    notices:["The Holding enclosure and Door clearances have recorded comparative standing.",
      "The Footing requires independently loaded support through the half-twist before any relinquishment.",
      "Needle mounting, two independent closure faces and occupied Gallery passage remain YELLOW."],
    refs:[holding.source,footing.source,gallery.source]},
];

for (const plate of plates) {
  const path = new URL(`seventeenth-plate-${plate.id}.svg`, import.meta.url);
  const rendered = svg(plate);
  if (process.argv.includes("--check")) {
    assert.equal(await readFile(path, "utf8"), rendered, `Plate ${plate.id.toUpperCase()} must match the signed model`);
  } else {
    await writeFile(path, rendered);
  }
}
