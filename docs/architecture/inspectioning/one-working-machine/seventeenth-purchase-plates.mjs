import {readFileSync,writeFileSync} from "node:fs";
import {composeSeventeenthPurchase} from "./seventeenth-purchase.mjs";

const root = new URL("./",import.meta.url);
const baseline = composeSeventeenthPurchase();
const wide = composeSeventeenthPurchase({scissor:1});
const opening = composeSeventeenthPurchase({scissor:.75,bias:.3,pocket:{u:.28,v:-.22}});
const apparent = ["steady","xt","yt"].map(mode=>composeSeventeenthPurchase({mode}));
const color = `<style>
  .paper{fill:#f3f6f2}.panel{fill:#fff;stroke:#c3d0c9}.axis{stroke:#a1b4ac;stroke-width:1}
  .shape{fill:none;stroke-width:2;stroke-linejoin:round;stroke-linecap:round}.dot{stroke-width:2;fill:white}
  .blue{stroke:#1a5778}.green{stroke:#27735b}.red{stroke:#aa492c}.violet{stroke:#6c587c}.gray{stroke:#80958b}
  .dash{stroke-dasharray:6 5}.leader{fill:none;stroke:#75877e;stroke-width:1}
  text{fill:#233a33;font-family:system-ui,sans-serif}.title{font-size:28px;font-weight:740}.head{font-size:17px;font-weight:670}
  .label{font-size:13px;font-weight:620}.small{font-size:12px}.mono{font-size:12px;font-family:ui-monospace,monospace}
</style>`;
const figure = (letter,title,description,body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 668" role="img" aria-labelledby="title description">
<title id="title">${title}</title>
<desc id="description">${description}</desc>
${color}
<rect class="paper" width="960" height="668"/>
${text(34,48,title,"title")}
${text(35,75,`SEVENTEENTH CONSTITUTIONAL COMPOSEMENTING · PLATE ${letter}`,"mono")}
${body.flat().join("\n")}
</svg>
`;
const text = (x,y,label,role="label")=>`<text x="${x}" y="${y}" class="${role}">${label}</text>`;
const panel = (x,y,w,h)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="12" class="panel"/>`;
const line = ([x,y],[u,v],type="axis")=>`<line x1="${x.toFixed(2)}" y1="${y.toFixed(2)}" x2="${u.toFixed(2)}" y2="${v.toFixed(2)}" class="${type}"/>`;
const poly = (projection,points,type="blue")=>`<polyline points="${points.map(projection).map(p=>p.map(n=>n.toFixed(2)).join(",")).join(" ")}" class="shape ${type}"/>`;
const dot = (projection,point,type="green",radius=4)=>{
  const [x,y]=projection(point);
  return `<circle cx="${x.toFixed(2)}" cy="${y.toFixed(2)}" r="${radius}" class="dot ${type}"/>`;
};
const loop = coordinates=>[...coordinates,coordinates[0]];
const mark = (projection,point,anchor,location,label) => [line(projection(point),anchor,"leader"),text(...location,label)];
const rows = (y,lines)=>lines.map((item,i)=>text(35,y+i*23,item,"small"));
const out = new Map();

{
  const plan = ([x,,z])=>[247+360*(x-3),418-360*(z+2.85)];
  const side = ([,y,z])=>[725+205*(z+2.8),518-205*y];
  const l = baseline.body.knees.left;
  const body = wide.body;
  const foot = baseline.feet;
  out.set("a",figure("A","The retained embodied purchase",
    "An equal-scale plan shows fixed HIP supports and symmetric knee arcs. An equal-scale section shows the sacropelvic point, square axle, ankle, and independently elected foot offices.",[
      panel(28,96,464,463),panel(512,96,420,463),
      text(46,127,"Ground plan · fixed HIPs and scissoring","head"),
      text(530,127,"Side section · resting and operative feet","head"),
      line([247,172],[247,528]),line([65,418],[432,418]),text(255,184,"+Z","mono"),text(412,410,"+X","mono"),
      poly(plan,[l.hip,body.knees.right.hip],"violet"),
      ...["left","right"].flatMap(name=>[
        poly(plan,[body.knees[name].hip,body.knees[name].nativeKnee],"gray dash"),
        poly(plan,[body.knees[name].hip,body.knees[name].knee],"blue"),
        dot(plan,body.knees[name].hip,"violet"),
        dot(plan,body.knees[name].knee,"green"),
      ]),
      ...body.kneeTracks.map(track=>poly(plan,track,"green")),
      ...mark(plan,body.knees.left.hip,[350,470],[355,475],"Fixed HIP"),
      ...mark(plan,body.knees.left.knee,[411,349],[413,344],"Knee"),
      ...mark(plan,body.sacral,[180,518],[49,527],"Sacral PITTONING"),
      dot(plan,body.sacral,"violet"),
      line([546,518],[887,518]),text(892,522,"+Z","mono"),
      poly(side,[baseline.origin.zero,baseline.origin.ground,baseline.origin.one,baseline.origin.sacral],"violet"),
      ...body.axle.paths.slice(0,4).map(path=>poly(side,path,"gray")),
      poly(side,[l.hip,l.knee,foot.operative.ankle,foot.operative.toe],"blue"),
      poly(side,[foot.floor.from,foot.floor.incidence.point],"green"),
      dot(side,foot.floor.incidence.point,"green"),
      dot(side,foot.rest.toe,"violet"),
      ...mark(side,body.sacral,[603,257],[536,245],"Sacral PITTONING"),
      ...mark(side,baseline.origin.ground,[624,503],[542,501],"Square axle"),
      ...mark(side,foot.rest.toe,[840,440],[796,426],"Resting toe"),
      ...mark(side,foot.floor.incidence.point,[832,533],[834,549],"Floor trial"),
      ...rows(593,["The two HIPs retain 0.35 extent spacing. Both upper legs keep native length and descent.",
      "The operative foot may be reappointed. The other foot retains its resting office and the Contraption has one pedal.",
      "Projected bilateral toes coincide in this section. Signed transverse separation remains visible in plan and source."])
    ]));
}

{
  const board = ([x,,z])=>[333+63*(x-6),333-63*(z+2)];
  const {table,reliable}=baseline;
  out.set("b",figure("B","Scissoring and Table staging",
    "A plan places the Table, radial THREE, native knee line, widened knee line, and four exact transformed clamp registrations in one shared horizontal comparison. The finite original clamp origins remain available in the model.",[
      panel(28,96,585,462),panel(633,96,299,462),
      text(46,126,"Common signed plan · U = +X, V = −Z","head"),
      text(650,126,"Residual from radius THREE","head"),
      line([111,333],[556,333]),line([333,140],[333,530]),
      poly(board,table.outer.ring,"gray dash"),poly(board,table.rim,"blue"),
      poly(board,[table.knees.right.point,table.knees.left.point],"green"),
      poly(board,[wide.table.knees.right.point,wide.table.knees.left.point],"violet"),
      ...reliable.points.flatMap(({point:p,stock},i)=>[
        line(board(table.center),board(p),"leader"),
        poly(board,loop([[-1,-1],[1,-1],[1,1],[-1,1]].map(([x,z])=>
          [p[0]+x*(stock.high[0]-stock.low[0])/2,p[1],p[2]+z*(stock.high[2]-stock.low[2])/2])),
        i<2?"green":"red"),
        dot(board,p,i<2?"green":"red",2),
        text(board(p)[0]+7,board(p)[1]+(i<2?14:-6),`Q${i+1}`,"mono"),
      ]),
      dot(board,table.center,"blue"),
      ...mark(board,table.knees.midpoint.point,[104,393],[55,417],"Native knee line"),
      ...mark(board,table.outer.incidences[0].point,[155,340],[54,319],"Finite ring incidence"),
      dot(board,table.outer.incidences[0].point,"green"),
      ...mark(board,[7.5,3.02,-2],[460,295],[465,288],"Table rim"),
      ...mark(board,[9,3.02,-2],[533,333],[501,357],"Radius THREE"),
      text(650,178,"+X knee       −0.076786","mono"),
      text(650,212,"Knee midpoint +0.092661","mono"),
      text(650,246,"−X knee       +0.262695","mono"),
      text(650,314,"Native clamp footprints","head"),
      text(650,345,"Q1 and Q2  −0.761759 from rim","mono"),
      text(650,371,"Q3 and Q4  +0.273415 from rim","mono"),
      text(650,417,"The aperture root maps one extent from","small"),
      text(650,438,"the Table center in the inherited chart.","small"),
      text(650,481,"Mounting remains YELLOW.","label"),
      ...rows(593,["The knee line straddles the outer 1.5 + 1.5 extent construction with one finite plan incidence.",
        "The four native clamp identities and finite dimensions are recovered. The Table correspondence preserves their measured mismatch.",
        "The Table’s center, upper surface, collar geometry and invariant Camera retain their source standing."])
    ]));
}

{
  const side = ([,y,z])=>[266+80*(z+3),494-80*y];
  const face = ([x,y])=>[702+93*(x-3),330-93*(y-2.4)];
  const {here,hereHere,pocketing,crossing,body,feet}=opening;
  out.set("c",figure("C","HERE and the complementary HERE-HERE",
    "A section relates the original FOUR square and knee plane to the separate TWO Projectioning Cross. A face readback shows the finite elected POINTING footprint and a different tilted FOUR Crossing reference.",[
      panel(28,96,471,462),panel(520,96,412,462),
      text(46,127,"Signed side section · +Z toward the center","head"),
      text(539,127,"TWO Cross · appointed monitor chart","head"),
      line([80,494],[461,494]),text(453,514,"+Z","mono"),
      poly(side,loop(here.corners),"green"),
      poly(side,loop(hereHere.corners),"blue"),
      poly(side,loop(crossing.corners),"violet dash"),
      poly(side,[here.center,hereHere.center],"gray dash"),
      poly(side,[body.hipMidpoint,body.kneeMidpoint,feet.operative.ankle,feet.operative.toe],"blue"),
      dot(side,feet.floor.incidence.point,"green"),dot(side,hereHere.center,"blue"),
      ...mark(side,here.center,[183,516],[66,531],"Grounded FOUR HERE"),
      ...mark(side,hereHere.center,[426,273],[379,261],"HERE-HERE"),
      ...mark(side,body.kneeMidpoint,[325,406],[327,403],"Knee plane"),
      poly(face,loop(hereHere.corners),"blue"),
      poly(face,[[2,2.4,-1],[4,2.4,-1]],"gray dash"),poly(face,[[3,1.4,-1],[3,3.4,-1]],"gray dash"),
      poly(face,[[2.5,1.9,-1],[3.5,1.9,-1],[3.5,2.9,-1],[2.5,2.9,-1],[2.5,1.9,-1]],"green dash"),
      poly(face,loop(pocketing.sourceFootprint),"green"),dot(face,pocketing.sourcePoint,"green",1.4),
      ...mark(face,pocketing.sourcePoint,[790,414],[788,438],"Finite reservation"),
      text(539,500,"Violet in section marks the distinct FOUR CROSSING.","small"),
      text(539,526,"Dashed green encloses the inherited WEDGING span.","small"),
      ...rows(593,["The original FOUR by FOUR HERE Square stands DOWN UNDER the knees. Its receiving transform retains exact Return.",
        "HERE-HERE is the TWO Projectioning CROSS. The anatomical foot, floor contact and consequential CROSSING have separate offices.",
        "A finite 0.06 × 0.06 POINTING reservation is shown. Installed JANUSITE occupancy and passage remain separately qualified."])
    ]));
}

{
  const frame = ([x,y,z])=>[341+113*(.8*(x-3)+.40*(z+1)),406-113*(.75*(y-2.4)-.21*(z+1))];
  const {lanterning,footings,hereHere}=baseline;
  const limits=apparent.slice(1).map(m=>m.lanterning.visible);
  out.set("d",figure("D","Lanterning and apparent Bearing",
    "The fixed COB and Footing course stand in an oblique world view. Two separately directed sight readbacks arise from one selected Footing, with a third steady readback at the center. The physical members do not roll.",[
      panel(28,96,584,462),panel(632,96,300,462),
      text(47,125,"Conjoint center, fixed COB and Footing references","head"),
      text(651,125,"Apparent Bearing comparators","head"),
      poly(frame,loop(hereHere.corners),"gray"),
      ...lanterning.cob.paths.map(p=>poly(frame,p,"blue")),
      ...footings.flatMap(foot=>[poly(frame,loop(foot.platform),foot.station===12?"green":"violet"),
        dot(frame,foot.contact,foot.station===12?"green":"violet")]),
      poly(frame,[hereHere.center,lanterning.selected.contact],"green dash"),
      ...limits.map((p,i)=>poly(frame,[hereHere.center,p],i===0?"blue":"red")),
      dot(frame,hereHere.center,"blue"),
      ...mark(frame,lanterning.cob.anchor,[490,170],[492,167],"COB fixed"),
      ...mark(frame,lanterning.selected.contact,[503,489],[504,508],"Selected /12"),
      text(651,196,`RE-STEPPING STEADY   ${lanterning.values.steady.toFixed(3)}°`,"mono"),
      text(651,244,`LEAN XT              ${lanterning.values.xt.toFixed(3)}°`,"mono"),
      text(651,292,`LEAN YT             ${lanterning.values.yt.toFixed(3)}°`,"mono"),
      text(651,350,"Four retained Footing stations","label"),
      text(651,377,"One elected station in this comparison","small"),
      text(651,403,"Two lights per retained Footing office","small"),
      text(651,451,"COB and Traversaler roll: 0°","label"),
      text(651,483,"Historical inaugural TWO stays in custody.","small"),
      ...rows(593,["The bounded angles come from the particular Lanterning locality and signed diagonal clamp bearings.",
      "The value and selected Footing may change through Regarding. The COB, Traversaler, ROOMING and Camera retain their positions.",
      "The light's loaded mounting and a constitutional magnitude of apparent LEAN beyond this comparison remain YELLOW."])
    ]));
}

for(const [plate,content] of out) {
  const file=new URL(`seventeenth-purchase-${plate}.svg`,root);
  if (process.argv.includes("--check")) {
    if(readFileSync(file,"utf8")!==content) throw new Error(`Plate ${plate.toUpperCase()} differs from its signed source`);
  } else {
    writeFileSync(file,content);
  }
}
