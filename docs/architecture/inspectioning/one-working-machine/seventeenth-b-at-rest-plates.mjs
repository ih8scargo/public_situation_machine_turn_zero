import {readFileSync,writeFileSync} from "node:fs";
import {composeSeventeenthBAtRest} from "./seventeenth-b-at-rest.mjs";

const m = composeSeventeenthBAtRest();
const flex = composeSeventeenthBAtRest({deformation:{scissor:.8,bias:.3}});
const pick = id => m.subjects.find(thing=>thing.id===id);
const plane = id => m.planes.find(thing=>thing.id===id);
const pair = (a,b) => m.comparisons.planePairs.find(thing=>thing.first===a&&thing.second===b);
const close = p => [...p,p[0]];
const panel = (x,y,w,h) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="12" class="panel"/>`;
const text = (x,y,t,c="label") => `<text x="${x}" y="${y}" class="${c}">${t}</text>`;
const line = (a,b,c="axis") => `<path d="M${a.map(n=>n.toFixed(2)).join(" ")} L${b.map(n=>n.toFixed(2)).join(" ")}" class="${c}"/>`;
const path = (project,points,cls="blue") => `<polyline points="${points.map(project).map(p=>p.map(n=>n.toFixed(2)).join(",")).join(" ")}" class="geometry ${cls}"/>`;
const dot = (project,p,cls="blue",radius=4) => {
  const [x,y] = project(p);
  return `<circle cx="${x.toFixed(2)}" cy="${y.toFixed(2)}" r="${radius}" class="point ${cls}"/>`;
};
const mark = (p,a,b,d,t) => [line(p(a),b,"leader"),text(...d,t)];
const note = rows => rows.map((row,i)=>text(35,596+i*23,row,"small"));
const frame = (letter,title,description,children) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 668" role="img" aria-labelledby="title description">
<title id="title">${title}</title>
<desc id="description">${description}</desc>
<style>
  .paper{fill:#f3f6f2}.panel{fill:#fff;stroke:#c4d0c9}.axis{stroke:#a1b4ac;stroke-width:1}
  .geometry{fill:none;stroke-width:2;stroke-linejoin:round;stroke-linecap:round}.point{stroke-width:2;fill:#fff}
  .blue{stroke:#205e84}.green{stroke:#266d58}.red{stroke:#ae4c31}.violet{stroke:#725683}.gray{stroke:#6d8a80}
  .dash{stroke-dasharray:6 5}.leader{fill:none;stroke:#71877d;stroke-width:1}
  text{fill:#243b34;font-family:system-ui,sans-serif}.title{font-size:28px;font-weight:740}.head{font-size:17px;font-weight:680}
  .label{font-size:13px;font-weight:610}.small{font-size:12px}.mono{font-size:12px;font-family:ui-monospace,monospace}
</style>
<rect class="paper" width="960" height="668"/>
${text(34,48,title,"title")}
${text(35,74,`SEVENTEENTH B · CONJOINT AT REST REGISTRATIONING · PLATE ${letter}`,"mono")}
${children.flat(2).join("\n")}
</svg>
`;
const plates = {};

{
  const side = ([,y,z])=>[238+157*(z+3),511-157*y];
  const hipPlan = ([x,,z])=>[723+96*(x-3),328-96*(z+3.09)];
  const upper = m.body.knees.left;
  const floor = m.origin.ground;
  const base = m.volume.origin;
  plates.a = frame("A","The originating Groundward registration",
    "Signed sagittal and plan views show the independently held World ZERO, Ground and ONE, the sacral point, Cushioning, Hip centers, knee trial and the proposed unit volume. The dimensional Hip turning proxy is wider than the native anatomical spacing.",[
      panel(28,96,477,464),panel(524,96,408,464),
      text(45,125,"Native side section · +Z, +Y","head"),
      text(541,125,"HIP turning proxy · native ground plan","head"),
      line([54,511],[471,511]),
      path(side,[m.origin.zero,floor,m.origin.one,m.origin.sacral],"violet"),
      ...m.body.axle.paths.slice(0,4).map(q=>path(side,q,"gray")),
      ...m.volume.box.edges.map(q=>path(side,q,"green dash")),
      path(side,[upper.hip,upper.knee,m.body.knees.left.nativeKnee],"blue"),
      path(side,[upper.knee,[3.175,.245,-2.57]],"blue"),
      ...mark(side,m.origin.zero,[420,520],[409,541],"World ZERO"),
      ...mark(side,floor,[163,520],[66,535],"Groundward purchase"),
      ...mark(side,m.origin.sacral,[178,310],[60,298],"Sacral PITTONING"),
      ...mark(side,m.origin.one,[335,354],[340,359],"Seated ONE"),
      ...mark(side,base,[151,363],[67,379],"Cushioning"),
      ...mark(side,m.volume.box.high,[340,178],[333,164],"Unit volume"),
      ...mark(side,upper.knee,[349,405],[352,420],"Native knee"),
      dot(side,base,"green"),dot(side,m.origin.sacral,"violet"),
      dot(side,m.origin.one,"violet"),dot(side,m.origin.zero,"violet"),
      line([554,328],[896,328]),line([723,164],[723,489]),
      path(hipPlan,m.hip.outline,"gray"),
      path(hipPlan,[m.body.knees.left.hip,m.body.knees.right.hip],"blue"),
      ...[m.body.knees.left,m.body.knees.right].map(leg=>dot(hipPlan,leg.hip,"blue")),
      ...[flex.body.knees.left,flex.body.knees.right].map(leg=>path(hipPlan,[leg.hip,leg.knee],"green")),
      ...mark(hipPlan,m.hip.origin,[666,405],[561,429],"HIP midpoint"),
      ...mark(hipPlan,m.body.knees.left.hip,[803,359],[801,379],"Anatomical HIP"),
      text(541,512,"Turning radius 1.50 · native HIP spacing 0.35","mono"),
      ...note(["The unit trial is centered at the Cushioning contact and rises exactly ONE into HERE.",
        "The native sacral point lies on its lower face. Knees lie 0.314624653 extent below; installed finite seating remains YELLOW.",
        "Native Ground, ZERO, ONE, square axle and sacral purchase retain distinct sources and offices."])
    ]);
}

{
  const worldSection = ([,y,z])=>[236+151*(z+2.6),649-92*y];
  const wallView = ([,y,z])=>[712+154*(z+1),486-154*(y-3.3)];
  const s=m.material.seat;const t=m.material.table;const w=m.material.stage;
  plates.b = frame("B","The two material Standings",
    "A world section compares the upright material from Cushioning with the independent Table axes. A section through the registered LONGHOUSE receiver shows the rigidly transferred unit running 0.10 extent beyond its finite .90 support. The demonstrated rotation preserves length and inverse.",[
      panel(28,96,475,464),panel(522,96,410,464),
      text(48,125,"The upright ONE and Table levels","head"),
      text(541,125,"LONGHOUSE STAGING section · +45°","head"),
      line([62,560],[473,560]),
      path(worldSection,[s.from,s.toward],"green"),
      path(worldSection,t.related,"violet dash"),
      path(worldSection,[t.from,t.toward],"blue"),
      path(worldSection,[[0,3.02,-3.4],[0,3.02,-1.15]],"gray"),
      dot(worldSection,s.from,"green"),dot(worldSection,t.related[0],"violet"),dot(worldSection,t.from,"blue"),
      ...mark(worldSection,t.related[1],[370,182],[289,164],"Translated ONE"),
      ...mark(worldSection,t.from,[390,374],[366,396],"Table surface"),
      ...mark(worldSection,s.from,[126,531],[49,551],"Seat Cushioning"),
      text(54,424,"Cushioning upright and Table are one-extent","small"),
      text(54,445,"comparators in different native localities.","small"),
      path(wallView,[w.from,w.nativeEnd],"blue"),
      path(wallView,[w.nativeEnd,w.toward],"red"),
      path(wallView,[[3,3.3,-1.65],w.from],"gray dash"),
      dot(wallView,w.from,"blue"),dot(wallView,w.nativeEnd,"blue"),dot(wallView,w.toward,"red"),
      ...mark(wallView,w.from,[671,515],[545,537],"Shared lower reference in the trial"),
      ...mark(wallView,w.nativeEnd,[748,349],[666,331],"Native upper edge"),
      ...mark(wallView,w.toward,[861,330],[807,302],"ONE endpoint"),
      text(541,190,"Native V extent   .90","mono"),
      text(541,219,"Rigid transfer   1.00","mono"),
      text(541,248,"Finite overrun    .10","mono"),
      ...note(["The proper +45° rotation preserves the source ONE and recovers the original endpoints through its inverse.",
        "The receiving edge refuses the last .10. The inherited translation leaves the seated material 1.08 above the Table surface.",
        "The native LONGHOUSE Wall and detached historical Stage Apron retain their own source charts."])
    ]);
}

{
  const bodySide = ([,y,z])=>[146+155*(z+3.1),570-139*y];
  const plan = ([x,,z])=>[548+62*(x-1.8),309-62*(z+1)];
  const monitor=plane("monitor");
  const p=pair("table","monitor");
  const eye=m.optics.centeredRegard;
  const issue=m.optics.issue;
  const [nearEnd]=p.finite.first[0].slice().sort((a,b)=>a[0]-b[0]);
  const mEnd=p.finite.second[0].slice().sort((a,b)=>b[0]-a[0])[0];
  plates.c = frame("C","Reliable planes and Projectioning extent",
    "A side section locates the seated references, Eye, independent issuing line, pointing reach, glass and monitor. The plan establishes the extended Table and monitor intersection and the finite gap between their true bounds. The fixed Table Camera is located on the Table axis.",[
      panel(28,96,470,464),panel(518,96,414,464),
      text(46,125,"Seated reference and monitor","head"),
      text(536,125,"Table and monitor · finite section","head"),
      path(bodySide,[m.origin.one,m.origin.sacral,m.hip.origin],"violet"),
      path(bodySide,[eye.from,eye.toward],"blue"),
      path(bodySide,[issue.local.from,issue.local.toward,issue.continuedPoint],"red dash"),
      path(bodySide,[m.optics.pointingReach.from,m.optics.pointingReach.toward],"green"),
      path(bodySide,[monitor.boundary[0],monitor.boundary[3]],"gray"),
      path(bodySide,[plane("glass-here-face").boundary[0],plane("glass-here-face").boundary[3]],"violet"),
      dot(bodySide,m.optics.eye.point,"blue"),
      dot(bodySide,m.hip.origin,"violet"),
      dot(bodySide,issue.continuedPoint,"red"),dot(bodySide,eye.toward,"blue"),
      ...mark(bodySide,m.optics.eye.point,[112,327],[57,314],"Embodied Eye"),
      ...mark(bodySide,m.hip.origin,[103,424],[55,445],"HIP proxy"),
      ...mark(bodySide,issue.continuedPoint,[426,151],[271,150],"Extended issuing chord"),
      ...mark(bodySide,eye.toward,[408,238],[289,220],"Screen center"),
      text(46,488,"Signed Eye depth 2.00 · reach .50","mono"),
      text(46,511,"Issuing chord center miss .525918367","mono"),
      path(plan,plane("table").boundary,"blue"),
      path(plan,p.finite.first[0],"green"),
      path(plan,p.finite.second[0],"violet"),
      path(plan,[mEnd,nearEnd],"red dash"),
      dot(plan,m.table.center,"blue"),
      ...mark(plan,m.table.center,[852,416],[777,440],"Camera axis in plan"),
      ...mark(plan,nearEnd,[751,277],[729,259],"Finite gap"),
      text(535,176,"Extended planes meet at 90°.","small"),
      text(535,198,"They share no finite section here.","small"),
      text(535,508,"Projected chart gap   .681966011","mono"),
      text(535,532,"Native face gap       .673101602","mono"),
      ...note(["The signed planes share a common coordinate system. Parallel faces retain actual offsets and thickness.",
        "The Table Camera remains at (6, 6, −2), THREE above the independent Table datum. Neither moves with Regarding.",
        "Native issuing, Human Eye Regarding, accompanying light and Pointing retain their distinct bearings."])
    ]);
}

for(const [plate,svg] of Object.entries(plates)) {
  const destination = new URL(`seventeenth-b-at-rest-${plate}.svg`,import.meta.url);
  if(process.argv.includes("--check")) {
    if(readFileSync(destination,"utf8")!==svg) throw new Error(`Plate ${plate.toUpperCase()} differs from the signed composition`);
  } else {
    writeFileSync(destination,svg);
  }
}
