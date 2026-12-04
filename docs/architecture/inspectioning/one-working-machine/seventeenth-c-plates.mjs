import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";
import {composeFourteenthGeometry} from "./fourteenth-geometry.mjs";
import {composeFifteenthTheatre} from "./fifteenth-theatre.mjs";
import {composePerspective} from "./seventeenth-b-perspectives.mjs";
import {composeSeventeenthCRegistration,SEVENTEENTH_C_PREDECESSOR} from "./seventeenth-c-registration.mjs";
import {composeSeventeenthCQuarter} from "./seventeenth-c-quarter.mjs";
import {composeSeventeenthCPassage} from "./seventeenth-c-passage.mjs";
import witness from "./seventeenth-c-authored-witness.json" with {type:"json"};

const r=composeSeventeenthCRegistration();
const q=composeSeventeenthCQuarter();
const p=composeSeventeenthCPassage();
const door=composeFifteenthTheatre(composeFourteenthGeometry().theatre).doors;
const groups=[...r.stations,...q.stations,...p.stations];
const at=id=>groups.find(subject=>subject.id===id);
const paths=id=>at(id).paths;
const n=value=>Number(value.toFixed(6));
const signed=values=>`(${values.map(n).join(", ")})`;
const loop=points=>[...points,points[0]];
const flat=([x,,z])=>[x,z];
const side=([,y,z])=>[-z,y];
const front=([x,y])=>[x,y];
const oblique=([x,y,z])=>[x-.57*z,y+.27*z];
const dot=(a,b)=>a.reduce((sum,value,index)=>sum+value*b[index],0);
const glyphs=["#225770","#bd5a35","#40857e","#91629a","#8a5936"];
const layers=(...sets)=>sets.map((paths,index)=>({paths,color:glyphs[index%glyphs.length]}));
const escape=value=>String(value).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;");
const text=(x,y,value,style="copy")=>`<text class="${style}" x="${x}" y="${y}">${escape(value)}</text>`;
const panel=(title,project,sets,notes,labels=[])=>({title,project,sets,notes,labels});

function canvas(spec,x,y) {
  const w=511,h=294,viewHeight=178;
  const coordinates=spec.sets.flatMap(layer=>layer.paths.flat()).concat(spec.labels.map(([point])=>point)).map(spec.project);
  const ext=[0,1].map(index=>{
    const values=coordinates.map(point=>point[index]);
    return [Math.min(...values),Math.max(...values)];
  });
  const scale=Math.min((w-54)/Math.max(ext[0][1]-ext[0][0],.2),viewHeight/Math.max(ext[1][1]-ext[1][0],.2));
  const device=point=>{
    const [u,v]=spec.project(point);
    return [n(w/2+(u-(ext[0][0]+ext[0][1])/2)*scale),n(137-(v-(ext[1][0]+ext[1][1])/2)*scale)];
  };
  const plots=spec.sets.map(({paths,color})=>paths.map(path=>{
    if (path.length===1) {
      const [cx,cy]=device(path[0]);
      return `<circle cx="${cx}" cy="${cy}" r="3.8" fill="${color}" />`;
    }
    return `<polyline points="${path.map(point=>device(point).join(",")).join(" ")}" stroke="${color}" />`;
  }).join("")).join("");
  return `<g transform="translate(${x},${y})">
<rect class="panel" width="${w}" height="${h}" rx="11" />
${text(19,27,spec.title,"panel-title")}
<rect class="field" x="16" y="40" width="${w-32}" height="194" rx="6" />
<g class="plots">${plots}</g>
${spec.labels.map(([point,label])=>{const [x,y]=device(point);return text(x+6,y-5,label,"mark");}).join("\n")}
${spec.notes.map((line,i)=>text(19,253+i*16,line)).join("\n")}
</g>`;
}

const squares=q.squares;
const perpendicularAnchors=["zero","ground","one","two","three"].map(key=>[q.registrations[key].point,key.toUpperCase()]);
const arc=key=>q.arcs[key].samples.map(sample=>sample.curved);
const sections=key=>q.sections.map(sample=>sample[key].path);
const byCourse=id=>p.course.sections.find(section=>section.id===id)?.paths ?? [];
const rear=p.needle.rear;
const camera=r.frame.table.camera.origin;
const authored=[witness.placement.path];
const retainedTableB=[[witness.qualifiedTableB]];
const prospect=[witness.prospectiveTableB,"Prospective + qualified B"];
const doorPaths=door.map(value=>loop(value.corners));
const projected=(role)=>{
  const {basis}=composePerspective({view:role==="ft"?"plan":"elevation",role,origin:r.frame.origin.sacral,registered:paths("material-throughing")});
  return point=>[dot(point,basis.u),dot(point,basis.v)];
};
const slotPaths=r.banner.slots.map(({column,row})=>[[column,-row,0]]);
const slotNames=r.banner.slots.map(({column,row,letter,index})=>[[column,-row,0],letter+index]);
const cabinet=r.support.things.mixing.paths;

const plates=[
  ["A","The constitutionalized Reliable registration","The four inherited finite clamp endpoints stand one extent from the Table axis. The seated volume and the LONGHOUSE receiver retain distinct survey footprints.",[
    panel("Appointed translation and exact ONE",flat,layers([r.frame.table.rim],[loop(r.finiteCenters),[r.frame.table.center,r.frame.reliable.centroid]]),
      ["T = (+3, +3, +1). The moved centroid stands +Z ONE.", "Two finite envelopes meet the survey and two miss."],[[r.frame.table.center,"Table"],[r.frame.reliable.centroid,"FOUR centroid"]]),
    panel("Originating ONE UP OVER the Cushioning",side,layers(r.frame.volume.box.edges,r.support.things.cushion.paths,cabinet),
      ["ONE × ONE × ONE, with exact seated PITTONING.","Groundward comparison preserves native Seat and anatomical HIPs."],[[r.frame.origin.sacral,"PITTONING"]]),
    panel("Two deliberately different plan footprints",flat,layers(r.frame.volume.box.edges,cabinet,[r.support.staging.stageFootprint]),
      [`Seated overlap ${n(r.seatOverlap)} square extent. LONGHOUSE overlap ${r.stageOverlap}.`,"Surveyed gross .46720 and selected free .35512 cubic extent."]),
    panel("Table and separate staging localities",oblique,layers([r.frame.table.rim,[camera,r.frame.table.center]],paths("c-intentional-registration")),
      ["Invariant Table radius 1.50. Camera stays on its original axis.","A mounting and a loaded basin require independent evidence."],[[camera,"Camera"]])
  ]],
  ["B","Framing, ceiling, particular Wall and two Pocketings","The Reliable framing, local finite ceiling reference, directed Wall and registered Pocketings remain differentiated.",[
    panel("Reliable UPSTANDING RE-STEPPING framing",oblique,layers(paths("c-reliable-framing"),[r.frame.table.rim]),
      ["Four Reliable Points and the continuation of its original ONE.","The particular Wall stands with the framing."]),
    panel("ONE cavity face from UPON the Table",side,layers(paths("c-local-ceiling"),[[camera,r.frame.table.center]]),
      ["Rear unit top at Y 4.02. Transported Cushioning at Y 4.10.","The .08 residual remains in comparison. Fitted ceiling YELLOW."]),
    panel("THIS NEXT APPROACHING LANDINGING FROM HERE",oblique,layers(paths("c-particular-wall")),
      ["Directed PINNING · XT TOWARD YT TOWARD YT TOWARD YT.","The qualified Tail and originating material keep separate addresses."]),
    panel("Two Pocketings in one retained ROOMING",flat,layers(paths("c-two-pocketings")),
      ["The two inherited placements keep source intervals /01 and /02.","Ordinary HERE-HERE references can be compared before RE-STEP."])
  ]],
  ["C","The three Squares and transverse Barring","Preserved four-by-four framing squares and a separate two-by-two Cross have different signed bases and localities.",[
    panel("Originating FOUR HERE",oblique,layers([squares.here.boundary],[squares.toward.boundary]),
      ["Seated HERE and complementary TOWARD keep ordered corners.","The reliable Groundward plane retains its own standing."],[[squares.here.center,"HERE"],[squares.toward.center,"TOWARD"]]),
    panel("FOUR TOWARD and transverse TWO CROSS",side,layers(paths("c-three-squares")),
      ["XT TOWARD YT frames. YT TOWARD YT transverse CROSS.","Native TWO and Table-side ONE UP are distinct chart placements."]),
    panel("Two XT TOWARD XT bars",oblique,layers(paths("c-transverse-barring")),
      [`Native finite span ${n(q.bars.native.length)}. Table-side span ${n(q.bars.upstanding.length)}.`,
        `Midpoints ${signed(q.bars.native.midpoint)} → ${signed(q.bars.upstanding.midpoint)}.`]),
    panel("Table-side ONE level and invariant Camera",front,layers(paths("c-local-ceiling"),paths("c-transverse-barring"),[[camera,r.frame.table.center]]),
      ["The nominal monitor plane keeps its differentiated office.","The measured signed offsets survive the comparison."])
  ]],
  ["D","The conjoint quarter-turn region","The two directed CI-139 comparisons share a recorded start in a tested chart. Their finite sections and different centers preserve obstructions.",[
    panel("Reliable references and ZERO through THREE",oblique,layers(paths("c-quarter-region"),perpendicularAnchors.map(([point])=>[point])),
      ["The Groundward and vertical reference planes retain their axes.","The apparent fold is a distinct directed comparison."],perpendicularAnchors),
    panel("TOWARD HERE and OVER ACROSS",side,layers([arc("towardHere")],[arc("overAcross")]),
      [`Radii ${n(q.arcs.towardHere.chart.radius)} and ${n(q.arcs.overAcross.chart.radius)} extents.`,
        "Separate centers and directions, with one shared sampled start."],[[q.arcs.towardHere.chart.center,"HERE center"],[q.arcs.overAcross.chart.center,"ACROSS center"]]),
    panel("Finite perpendicular sections",oblique,layers(sections("towardHere"),sections("overAcross")),
      ["Five common parameters compare finite section stock.","The toward-HERE last section reaches the native Seat Pan."]),
    panel("UP OVER to DOWN UNDER",side,layers(byCourse("bounded-region"),r.support.things.pan.paths,sections("towardHere"),sections("overAcross")),
      ["The Plane reference and measured stock keep separate boundaries.","UP and DOWN witnesses leave an installed passage YELLOW."])
  ]],
  ["E","Head of String and the Needle correspondence","The projected lower-left Head, retained native authored Head and the forward and rear Needle-related localities are shown in distinct signed charts.",[
    panel("Relative lower-left and the ZEROETH chord",front,layers(paths("head-zeroeth")),
      ["The projected Head keeps relative (0,0) in its Flat chart.","The inherited ZEROETH and Road B are both directed."],[[p.head.flat.head,"Flat Head"],[p.head.nativeHead,"Native Head"]]),
    panel("Rear Cup and forward Inkwell Collar",side,layers(paths("needle-correspondence"),[[rear,p.needle.vertical[1]]]),
      [`Rear-to-finite centerline ${n(p.needle.rearFiniteDistance)}. Collar plan gap ${n(p.needle.planOffset)}.`,
        "The optical issuing and vertical shaft witnesses retain separate loci."],[[rear,"Rear Cup"],[p.needle.collar,"Collar"]]),
    panel("Mounted stock and the retained +Y Bearing",oblique,layers(paths("c-needle-centers"),paths("needle-correspondence")),
      ["The ordered lower acquisitions and upper mark recover +Y.","The forward optical-to-native fitted Needle center remains YELLOW."]),
    panel("FIVE-by-FIVE ordinal Banner registration",front,layers(slotPaths),
      ["THE 3 · PUBLIC 6 · SITUATION 9 · MACHINE 7.","U13 at the middle ordinal. N18 → M19 retains RETURN."],slotNames)
  ]],
  ["F","One particular material THROUGHING","The actual ordinary authored witness keeps its Head and Tail, prospective appointment and authorized consequence. Geometry separates finite refusals from computational custody.",[
    panel("Originating authorship and Flat Projectioning",oblique,layers(byCourse("registered-seat"),byCourse("head-projecting"),authored),
      ["“UP OVER” · room-string/1 · authored revision 1.",
        `Projected ${n(witness.placement.projected)}. Developed ${n(witness.placement.developed)} extent.`],
      [[witness.placement.head,"Native Head"],[witness.placement.tail,"Tail"]]),
    panel("Finite approach and the Seat Pan refusal",side,layers([arc("towardHere")],[arc("overAcross")],byCourse("bounded-region"),r.support.things.pan.paths,authored),
      [`Native station ${witness.physicalPassage.station} refuses the Ribbon by ${witness.physicalPassage.margin} extent.`,"The authored curve and both sampled arcs retain separate localities."]),
    panel("Mixing Region and differentiated LOCKINGS",oblique,layers(paths("mixing-lockings"),cabinet),
      ["Inherited Valve-plane residual +.002269234.","Distance to finite Wall Pin .641864278. Outgoing Locking independent."]),
    panel("Retained Placementing and continuing STAGING",oblique,layers(paths("retained-placement"),byCourse("onward"),retainedTableB),
      [`The exact prospective and qualified B share ${signed(witness.qualifiedTableB)}.`,"Physical ALONGSIDE and occupied transfer remain YELLOW."],[prospect])
  ]],
  ["G","Ordinary reciprocal Machine Regarding","The same registered material address can be inspected in either existing View with independent perspective, while exact Return and ordinary Gallery Navigationing preserve custody.",[
    panel("View A · plan from the same registration",projected("ft"),layers(paths("material-throughing"),r.support.things.cushion.paths,authored,retainedTableB),
      ["RAIL LINE → Regard the quarter-turn and material passage.","Select a signed locality and retain the exact grounded basis."]),
    panel("View B · independent reciprocal elevation",projected("tf"),layers(paths("material-throughing"),r.support.things.cushion.paths,authored,retainedTableB),
      ["Matched subject, address, TERM and TURN when furnished.","Return restores the held Regarding with the consequence retained."]),
    panel("Cushioning and the DOWN UNDER passage",side,layers(paths("c-down-under-seat")),
      ["Regard the Cushioning or perpendicular Sectioning.","The exact seated PITTONING and invariant Camera stay in custody."]),
    panel("Inaugural Door 01 of FLOORING ZERO",flat,layers(doorPaths,[[door[0].origin,door[0].center]]),
      ["Right to left · 01 → 02 → … → 08 → 01.","Left to right · 01 → 08 → … → 02 → 01."],
      door.map(value=>[value.center,value.id.split("/").at(-1)]))
  ]]
];

for (const [id,title,description,panels] of plates) {
  const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="760" viewBox="0 0 1100 760" role="img" aria-labelledby="title desc">
<title id="title">Plate ${id} · ${escape(title)}</title>
<desc id="desc">${escape(description)}</desc>
<style>
text{font-family:Inter,system-ui,sans-serif;fill:#162e3c}.headline{font-size:28px;font-weight:650}.kicker{font-size:12px;letter-spacing:1px;fill:#cbe1e2}.subtitle{font-size:12px;fill:#dbe9ee}.panel-title{font-size:15px;font-weight:650}.copy{font-size:11.4px}.mark{font-size:10px;font-weight:650;paint-order:stroke;stroke:#f6faf8;stroke-width:3}.panel{fill:#fff;stroke:#cbd8da}.field{fill:#f4f8f6}.plots polyline{fill:none;stroke-width:1.9;stroke-linecap:round;stroke-linejoin:round}.foot{font:10.5px ui-monospace,monospace;fill:#4f6774}
</style>
<path fill="#e7eeed" d="M0 0h1100v760H0z" />
<path fill="#173747" d="M0 0h1100v109H0z" />
${text(29,28,`PUBLIC-SITUATION-MACHINE- · SEVENTEENTH C · PLATE ${id}`,"kicker")}
<text class="headline" x="29" y="63" style="fill:white">${escape(title)}</text>
${text(29,90,description,"subtitle")}
${panels.map((spec,index)=>canvas(spec,29+(index%2)*531,126+Math.floor(index/2)*305)).join("\n")}
${text(29,745,`Exact Seventeenth B source ${SEVENTEENTH_C_PREDECESSOR} · Signed Seventeenth C comparison`,"foot")}
</svg>
`;
  const file=new URL(`./seventeenth-c-plate-${id.toLowerCase()}.svg`,import.meta.url);
  if (process.argv.includes("--check")) assert.equal(readFileSync(file,"utf8"),svg,`Plate ${id} is stale`);
  else writeFileSync(file,svg);
}
