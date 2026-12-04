import assert from "node:assert/strict";
import {readFile, writeFile} from "node:fs/promises";
import {composeSeventeenthBSupport} from "./seventeenth-b-support.mjs";

const model=composeSeventeenthBSupport();
const {things,staging,returnBearing}=model;
const format=n=>(Math.round(n*1e9)/1e9).toString().replace("-","−");
const coordinate=point=>point.map(format).join(", ");
const escape=value=>String(value).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll('"',"&quot;");
const chart=(label,projection,layers,markers)=>({label,projection,layers,markers});
const native=id=>({label:id,style:"native",paths:things[id].paths});
const geometry=(label,style,paths)=>({label,style,paths});
const references=[
  [things.cloth.source,"Archived curved Sail Cloth and its four purchases"],
  [things.cloth.originalConnector.source,"Native Seat-back and inherited trial connector"],
  [things.mixing.source,"Under-Seat survey and the measured R58 refusals"],
  [staging.source,"Exact LONGHOUSE, Door and Floor source charts"],
];
const figures=[
  chart("Seat and Holding · elevational section",([,y,z])=>[z,-y],[
    ...["seat","seatBack","cushion","cloth","axle","pan","mixing","collar","soundingCup"].map(native),
    geometry("ONE cubic-extent registration","trial",staging.unitVolume.box.edges),
    geometry("Material UP ONE from the Cushioning","derived",[[staging.seat.from,staging.seat.toward]]),
    geometry("Native Ribbon station 24 refusal","refusal",[[things.pan.nativeRefusal.from,things.pan.nativeRefusal.hit,things.pan.nativeRefusal.toward]]),
  ],[
    [things.soundingCup.point,"Sounding Cup"],
    [staging.seat.toward,"UP ONE"],
    [things.mixing.point,"Mixing survey"],
  ]),
  chart("Seated purchase and Cloth · oblique",([x,y,z])=>[x+.43*z,-y+.31*z],[
    ...["seatBack","cushion","cloth","pan","collar","soundingCup"].map(native),
    geometry("Traversaling Cup comparison","trial",things.traversalingCup.paths),
    geometry("Rear Sounding Cup and distinct signed chord","derived",[[things.cloth.rearLowerMidpoint,things.cloth.chordCenter]]),
    geometry("Four antecedent Sail Cloth purchases","valid",things.cloth.purchases.map(p=>[p])),
  ],[
    [things.collar.point,"Collar"],
    [things.cloth.chordCenter,"Cloth chord"],
    [things.traversalingCup.point,"Seated purchase"],
  ]),
  chart("STAGING and Mixing survey · plan",([x,,z])=>[x,-z],[
    ...["mixing","pan","axle","cloth"].map(native),
    geometry("Upper material above the survey","derived",[[staging.seat.toward]]),
    geometry("LONGHOUSE STAGING","trial",[staging.stageFootprint]),
    geometry("Separate STAGING plan address and receiving chart","trial",[[staging.stage.from,staging.stage.toward]]),
  ],[
    [staging.stage.toward,"STAGING"],
    [staging.seat.toward,"UP ONE plan"],
  ]),
];
const reciprocalFigures=[
  ["View A · lower rail and reciprocal Bearing",returnBearing.axisOffers.signedReference.basisA],
  ["View B · same signed references",returnBearing.axisOffers.signedReference.basisB],
].map(([label,basis])=>{
  const center=returnBearing.axisOffers.centerAndLine.center;
  const signed=point=>basis.map(axis=>axis.reduce((sum,value,i)=>sum+value*(point[i]-center[i]),0));
  const projection=point=>{
    const [u,v,n]=signed(point);
    return [u+.40*n,-v+.10*n];
  };
  const layers=returnBearing.layers.filter(record=>!["sacral-through-cloth","optical-counterpart"].includes(record.id)).map(record=>
    geometry(record.id,record.kind==="comparison"?"trial":record.kind,record.paths));
  const markers=[
    [center,"Lower rear center"],
    [returnBearing.rail.from,"Cloth /1"],
    [returnBearing.rail.toward,"Cloth /3"],
    [returnBearing.needle.nativeShaft[1],"Native Needle"],
  ];
  return chart(label,projection,layers,markers);
});

function renderFigure(figure,index,box=[30+340*index,157,324,410]){
  const all=figure.layers.flatMap(item=>item.paths.flat()).map(figure.projection);
  const low=[0,1].map(i=>Math.min(...all.map(point=>point[i])));
  const high=[0,1].map(i=>Math.max(...all.map(point=>point[i])));
  const [x,y,width,height]=box;
  const scale=Math.min((width-79)/Math.max(.05,high[0]-low[0]),(height-90)/Math.max(.05,high[1]-low[1]));
  const map=vertex=>figure.projection(vertex).map((n,i)=>
    (i===0?x+width/2:y+height/2+24)+(n-(high[i]+low[i])/2)*scale);
  const lines=figure.layers.flatMap(record=>record.paths.map(path=>{
    const css=' class="'+record.style+'" data-constituent="'+escape(record.label)+'"';
    const desc="<title>"+escape(record.label)+" · "+escape(path.map(coordinate).join(" / "))+"</title>";
    return path.length===1?'<circle'+css+' cx="'+map(path[0])[0]+'" cy="'+map(path[0])[1]+'" r="4">'+desc+'</circle>':
      '<polyline'+css+' points="'+path.map(p=>map(p).map(n=>n.toFixed(2)).join(",")).join(" ")+'">'+desc+'</polyline>';
  }));
  const markers=figure.markers.map(([point,label])=>{
    const [px,py]=map(point);
    return '<circle cx="'+px+'" cy="'+py+'" r="3" class="marker"/><text x="'+(px+7)+'" y="'+(py-6)+'" class="annotation">'+escape(label)+'</text>';
  });
  return '<g role="group" aria-label="'+escape(figure.label)+'"><rect class="panel" x="'+x+'" y="'+y+'" width="'+width+'" height="'+height+'" rx="11"/>'+
    '<text class="panel-title" x="'+(x+17)+'" y="'+(y+32)+'">'+escape(figure.label)+'</text>'+[...lines,...markers].join("\n")+'</g>';
}

const narrative=[
  "The independently archived curved Sail Cloth has 32 faces. Its lower rear midpoint coincides with the Sounding Cup.",
  "The four Cloth purchases and the trial Seat-back connector retain separate signed localities. Fitted attachment and load remain YELLOW.",
  "The surveyed under-Seat gross and selected free extents are .46720 and .35512 cubic extents.",
  "The UP-ONE seat-side material stands over the survey. The LONGHOUSE-side STAGING footprint retains its own plan locality.",
  "The directed /1→/3 rail and off-rail center recover the signed +Y Needle Bearing. The lower rail alone leaves roll free.",
  "The native finite Needle misses the lower rear center by 2.408671833 extents. The Collar glyph returns independently through both views.",
];
const citations=references.map(([record,label],i)=>{
  const href="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"+record.revision+"/"+record.path+
    (record.fragment?"#"+record.fragment:"");
  return '<a href="'+href+'"><text class="reference" x="31" y="'+(1043+22*i)+'">'+escape(label)+'</text></a>';
});

const svg=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1064 1140" lang="en" role="img" aria-labelledby="title desc">
<title id="title">Plate E · Conjoint supporting and Holding architecture</title>
<desc id="desc">${escape(narrative.join(" "))}</desc>
<style>
  .background { fill:#101e30; } .panel { fill:#152b40; stroke:#496177; }
  text { fill:#e7f0f8; font:14px system-ui,sans-serif; }
  .title { font-size:31px; font-weight:700; } .panel-title { font-size:16px; font-weight:650; }
  .native, .derived, .trial, .refusal, .valid { stroke-width:2.3; fill:none; stroke-linecap:round; stroke-linejoin:round; }
  .native { stroke:#97e6d5; } .derived { stroke:#a5c9ff; } .trial { stroke:#f7cf7f; stroke-dasharray:7 5; }
  .refusal { stroke:#ffaa99; stroke-dasharray:3 4; } .valid { stroke:#ccf4b3; }
  .reference { fill:#a5c9ff; font-size:13px; text-decoration:underline; }
  .annotation { font-size:12px; paint-order:stroke fill; stroke:#101e30; stroke-width:3px; }
  .marker { fill:#f7cf7f; }
</style>
<rect class="background" width="1064" height="1140"/>
<text class="title" x="30" y="58">Plate E · Conjoint supporting and Holding architecture</text>
<text x="30" y="88">Seventeenth B · Signed common AT REST geometry and the differentiated material Standing</text>
<g aria-label="Geometry legend">
  <line class="native" x1="31" x2="58" y1="125" y2="125"/><text x="67" y="129">Native</text>
  <line class="derived" x1="157" x2="184" y1="125" y2="125"/><text x="193" y="129">Derived</text>
  <line class="trial" x1="290" x2="317" y1="125" y2="125"/><text x="326" y="129">Comparison</text>
  <line class="refusal" x1="480" x2="507" y1="125" y2="125"/><text x="516" y="129">Refusal</text>
</g>
${figures.map((figure,index)=>renderFigure(figure,index)).join("\n")}
${reciprocalFigures.map((figure,index)=>renderFigure(figure,index,[30+510*index,583,494,275])).join("\n")}
${narrative.map((line,i)=>'<text x="30" y="'+(892+23*i)+'">'+escape(line)+'</text>').join("\n")}
${citations.join("\n")}
</svg>
`;
const destination = new URL("seventeenth-b-plate-e.svg", import.meta.url);
if (process.argv.includes("--check")) {
  assert.equal(await readFile(destination, "utf8"), svg, "Plate E must match the signed support model");
} else {
  await writeFile(destination, svg);
}
