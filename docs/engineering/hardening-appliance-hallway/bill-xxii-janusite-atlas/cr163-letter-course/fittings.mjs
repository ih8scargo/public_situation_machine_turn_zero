// node fittings.mjs /path/to/native.json /path/to/archived.json
// Read-only finite section packet for the ordinary selected-Letter course.
import assert from "node:assert/strict"
import {readFileSync, writeFileSync} from "node:fs"
import {resolve} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const EPSILON = 1e-9
const add = (a, b) => a.map((x, i) => x + b[i])
const sub = (a, b) => a.map((x, i) => x - b[i])
const scale = (a, s) => a.map(x => s * x)
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const cross = ([x,y,z], [u,v,w]) => [y*w-z*v, z*u-x*w, x*v-y*u]
const norm = a => Math.hypot(...a)
const unit = a => scale(a, 1 / norm(a))
const distance = (a,b) => norm(sub(a,b))
const toB = ([x,y,z]) => [x + 3, z + 5.02, .4 - y]
const fromB = ([x,y,z]) => [x - 3, .4 - z, y - 5.02]
const vectorB = ([x,y,z]) => [x,z,-y]

function faceFrame(corners) {
  const [a,b,c,d] = corners
  const u = sub(b,a)
  const v = sub(d,a)
  const normal = unit(cross(u,v))
  assert(norm(sub(add(b,v), c)) < EPSILON, "ordered planar parallelogram required")
  const determinant = dot(u,cross(v,normal))
  assert(determinant > EPSILON)
  return {origin:a, u, v, normal, determinant}
}

function position(frame, point) {
  const {origin,u,v,normal,determinant} = frame
  const d = sub(point,origin)
  return [dot(d,cross(v,normal))/determinant, dot(d,cross(normal,u))/determinant, dot(d,normal)]
}

function edgeMargin(frame, uv) {
  const [u, v] = uv
  return Math.min(Math.min(u,1-u) * frame.determinant/norm(frame.v),
    Math.min(v,1-v) * frame.determinant/norm(frame.u))
}

function lineCut(frame, from, direction) {
  const incidence = dot(frame.normal,direction)
  const [, , initialDepth] = position(frame,from)
  if (Math.abs(incidence) <= EPSILON) {
    return {result: Math.abs(initialDepth) <= EPSILON ? "coplanar" : "parallel", initialDepth}
  }
  const t = -initialDepth/incidence
  const point = add(from,scale(direction,t))
  const uv = position(frame,point).slice(0,2)
  const margin = edgeMargin(frame,uv)
  return {result: margin >= -EPSILON ? "in finite opening" : "outside finite opening",
    t, point, uv, margin, incidence, initialDepth}
}

function inInterval(cut, extent) {
  return cut.t != null && cut.t >= -EPSILON && cut.t <= extent + EPSILON
}

export function compareSection({corners, section, direction, extent}) {
  assert(corners.length === 4 && section.length === 4 && extent > EPSILON)
  const axis = unit(direction)
  const frame = faceFrame(corners)
  const hits = section.map(p => lineCut(frame,p,axis))
  const formed = hits.every(hit => hit.t != null)
  return {
    reachesPlane: formed && hits.every(hit => inInterval(hit,extent)),
    finitePassage: formed && hits.every(hit => inInterval(hit,extent) && hit.margin >= -EPSILON),
    minimumMargin: formed ? Math.min(...hits.map(hit => hit.margin)) : null,
    corners: hits,
    signedHand: Math.sign(dot(cross(sub(section[1],section[0]),sub(section[3],section[0])),axis))
  }
}

const sameRef = (a,b) => JSON.stringify(a) === JSON.stringify(b)
export function qualifyJoint({section, receiver, extent}) {
  const seats = ["file","term","material","turn","letter"]
  if (!seats.every(key => section.binding[key] != null &&
        sameRef(section.binding[key], receiver.binding[key]))) {
    return {standing:"refused occurrence",missing:"same File/TERM/material/TURN/address"}
  }
  if (section.hand !== receiver.hand) return {standing:"refused transverse hand", missing:"same signed face hand"}
  const comparison = compareSection({corners:receiver.corners, section:section.corners,
    direction:section.direction, extent})
  if (comparison.signedHand !== section.hand) return {standing:"refused mirrored section", comparison}
  if (!comparison.finitePassage) return {standing:"refused finite section", comparison}
  if (![section.thickness, receiver.clearance].every(Number.isFinite) || !receiver.support || !receiver.phase) {
    return {standing:"geometric passage only", missing:"loaded section thickness, clearance, support and lawful phase",
      comparison}
  }
  if (section.thickness <= 0 || receiver.clearance < section.thickness) {
    return {standing:"refused stock", thicknessMargin:receiver.clearance - section.thickness, comparison}
  }
  return {standing:"signed fixture passage", thicknessMargin:receiver.clearance - section.thickness, comparison}
}

function controls() {
  const binding = {file:"public-fixture",term:"A",material:"fixture-a",turn:1,letter:1}
  const receiver = {binding, hand:1, corners:[[-.15,-.15,0],[.15,-.15,0],[.15,.15,0],[-.15,.15,0]],
    support:"synthetic", phase:"signed finite trial", clearance:.015}
  const section = {binding, hand:1, direction:[0,0,1], thickness:.01,
    corners:[[-.06,-.005,-.5],[.06,-.005,-.5],[.06,.005,-.5],[-.06,.005,-.5]]}
  const test = (s,r) => qualifyJoint({section:s,receiver:r,extent:1})
  const positive = test(section,receiver)
  assert.equal(positive.standing,"signed fixture passage")
  assert(positive.comparison.minimumMargin > 0)
  const displaced = test(section,{...receiver,corners:receiver.corners.map(p => add(p,[.25,0,0]))})
  assert.equal(displaced.standing,"refused finite section")
  const stock = test({...section,thickness:.04},receiver)
  assert.equal(stock.standing,"refused stock")
  assert(Math.abs(stock.thicknessMargin + .025) < EPSILON)
  const wrongOwner = test(section,{...receiver,binding:{...binding,material:"fixture-b"}})
  assert.equal(wrongOwner.standing,"refused occurrence")
  const mirrored = test({...section,corners:section.corners.map(p => [-p[0],p[1],p[2]])},receiver)
  assert.equal(mirrored.standing,"refused mirrored section")
  const support = test(section,{...receiver,support:null})
  assert.equal(support.standing,"geometric passage only")
  const reversed = compareSection({section:section.corners.map(p => add(p,[0,0,1])),
    corners:receiver.corners,direction:[0,0,-1],extent:1})
  assert.equal(reversed.finitePassage,true)
  const inverseResidual = Math.max(...positive.comparison.corners.map((c,i) =>
    distance(c.point,reversed.corners[i].point)))
  return {positive, displaced, stock, wrongOwner, mirrored, support, reversed, inverseResidual}
}

function chartPassage(surfaces, head, tail, center) {
  const upright = [0,1,0]
  const axis = unit(sub(tail,head))
  const extent = distance(head,tail)
  const cases = {centerUp:{from:center,direction:upright,extent:6},
    headToTail:{from:head,direction:axis,extent},
    tailToHead:{from:tail,direction:scale(axis,-1),extent}}
  return Object.fromEntries(Object.entries(cases).map(([name,ray]) => {
    const directions = [[ray,surfaces],[{from:toB(ray.from),direction:vectorB(ray.direction),extent:ray.extent},
      Object.fromEntries(Object.entries(surfaces).map(([key,s]) =>
        [key,{...s,corners:s.corners.map(toB)}]))]]
    const [a,b] = directions.map(([r,faces]) => Object.fromEntries(Object.entries(faces)
      .map(([id,s]) => {
        const cut = lineCut(faceFrame(s.corners),r.from,r.direction)
        return [id,{...cut,source:s.source,segment:inInterval(cut,r.extent)}]
      })))
    for (const key of Object.keys(a)) {
      assert.equal(a[key].result,b[key].result)
      if (a[key].point) assert(distance(a[key].point,fromB(b[key].point)) < EPSILON)
    }
    return [name,{ray,a,b}]
  }))
}

function roadCuts(path,corners) {
  const frame = faceFrame(corners)
  return path.slice(1).map((end,i) => {
    const direction = sub(end,path[i])
    const cut = lineCut(frame,path[i],direction)
    return {...cut,leg:i+1,segment:inInterval(cut,1)}
  })
}

function render(passage) {
  const parts = ['<svg xmlns="http://www.w3.org/2000/svg" width="1160" height="650" viewBox="0 0 1160 650" role="img" aria-labelledby="title desc">',
    '<title id="title">CR-163 selected Letter finite section</title>',
    '<desc id="desc">Side elevation of the grounded center trial, filed Cage, Slate and Screen, and detached leading cap with finite Cage opening.</desc>',
    '<rect width="1160" height="650" fill="#f6f5ee"/>',
    '<style>text{font-family:system-ui,sans-serif;fill:#162b31;font-size:14px}.headline{font-size:29px;font-weight:700}.label{font-size:14px;font-weight:700;paint-order:stroke;stroke:#fffdf8;stroke-width:4px}.section{font-size:19px;font-weight:700}</style>']
  const text=(x,y,words,cls="")=>parts.push(`<text x="${x}" y="${y}" class="${cls}">${words}</text>`)
  const line=(coordinates,color,width,dash="")=>parts.push(`<polyline points="${coordinates.map(p=>p.join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}"${dash ? ` stroke-dasharray="${dash}"` : ""}/>`)
  const dot=([x,y],fill)=>parts.push(`<circle cx="${x}" cy="${y}" r="5" fill="${fill}"/>`)
  text(25,44,"Where the selected Letter’s passage stops","headline")
  text(26,72,"Signed elevation and cap projection for synthetic A, address 1. Distances are in EX-TENTS.")
  for (const x of [25,597]) parts.push(`<rect x="${x}" y="100" width="537" height="452" rx="11" fill="#fffdf8" stroke="#cbd5cd"/>`)
  text(42,132,"Elevation in chart A","section")
  text(614,132,"Leading Cage cap in opening coordinates","section")
  const pos=([,y,z])=>[121+(z+3.35)*119,429-y*59]
  const {surfaces,head,tail,center}=passage
  for (const [name,color,index] of [["Cage","#79539a",0],["Slate","#a77437",1],["Screen","#547e72",2]]) {
    const face=surfaces[name]
    const ring=[...face.corners,face.corners[0]].map(pos)
    line(ring,color,3)
    const [x,y]=pos(face.corners[2])
    text(x+(index===0?-42:14), name==="Screen" ? 480 : y+(index===1?-10:-14),name,"label")
  }
  line([pos(center),pos(add(center,[0,3.4,0]))],"#526b80",2,"6 4")
  line([pos(head),pos(tail)],"#168281",3,"5 4")
  for (const [p,label] of [[center,"Grounded CENTER"],[head,"Head at Cage"],[tail,"/02 receiver"]]) {
    const xy=pos(p)
    dot(xy,"#168281")
    text(xy[0]+9,xy[1]+18,label,"label")
  }
  text(43,161,"Dashed lines are reference trials. A signed mounted joint is required.")
  const {cap, capProjection}=passage
  const frame=faceFrame(surfaces.Cage.corners)
  const cornerXYZ=cap.map(p=>position(frame,p))
  const u=norm(frame.u), v=norm(frame.v)
  const metric=([s,t])=>[840+(s-.5)*u*172,304-(t-.5)*v*172]
  const box=[[0,0],[1,0],[1,1],[0,1],[0,0]].map(metric)
  const outline=cornerXYZ.map(p=>metric(p))
  line(box,"#79539a",4)
  line([...outline,outline[0]],"#168281",3)
  dot(metric([.5,.5]),"#79539a")
  text(868,295,".30 × .30 finite opening","label")
  text(615,504,`Negative cap margin ${capProjection.min.toFixed(6)}`)
  text(615,527,"The toe shares the center. The projected cap exceeds the opening.")
  text(26,588,"Cage, Slate and Screen carry their own source frames. The /02 Road comparison retains the same File/TERM.")
  text(26,615,"The reported .040 stock against .015 clearance is a separate axial fixture and retains a .025 shortage.")
  return parts.concat("</svg>").join("\n") + "\n"
}

export function inspectAddress(packet, address, chart) {
  if (!Number.isInteger(address) || address < 1 || !["A","B"].includes(chart)) return null
  const row = packet.rows[address-1]
  if (!row || row.address !== address) return null
  return {
    chart, source: packet.binding, nativeFace: packet.native_face,
    address, glyph: row.glyph, identity: row.identity,
    predecessor: row.predecessor, successor: row.successor,
    coordinate: row.position?.[chart] ?? null,
    signedFrame: address === 1 ? {
      origin: chart === "A" ? packet.fitting_head.frame.origin : toB(packet.fitting_head.frame.origin),
      basis: chart === "A" ? packet.fitting_head.frame.basis : packet.fitting_head.frame.basis.map(vectorB)
    } : null,
    orientation: row.orientation, missing: row.missing
  }
}

function run(nativePath,archivePath) {
  const native = JSON.parse(readFileSync(nativePath))
  const archived = JSON.parse(readFileSync(archivePath))
  assert.equal(native.executable,"7d1d0c15b0d8f269e2bfc2bb2def82e3b8a4f491")
  assert.equal(archived.build,"10429fed8203683229db68378c7488942164ef42")
  assert.deepEqual(native.fixtures.map(f=>[f.owner,f.marks.length]),[["B",17],["A",31]])
  const source = native.fixtures[1]
  const ordinary = source.signed_views[0]
  const {cage,longhouse}=ordinary.ray
  const surfaces = {Slate:cage.slate,Cage:cage.aperture,Screen:cage.screen_reference,
    Wall:longhouse.wall,NINTH_front:longhouse.ninth_near,NINTH_rear:longhouse.ninth_far}
  const head = source.fitting_head.openingCenter
  const tail = source.fitting_head.needle.toward
  const center = cage.machine_center
  const cap = source.fitting_head.leadingCap
  const capProjection = {min: Math.min(...source.fitting_head.capRimMargins.flat()),
    maxNormalResidual: Math.max(...source.fitting_head.capSignedDepths.map(Math.abs)),
    width:surfaces.Cage.width,height:surfaces.Cage.height}
  const fit = chartPassage(surfaces,head,tail,center)
  const sweptCap = compareSection({corners:surfaces.Cage.corners,section:cap,
    direction:sub(tail,head),extent:distance(tail,head)})
  assert.equal(sweptCap.finitePassage,false)
  assert(fit.centerUp.a.Cage.margin < 0)
  assert.equal(fit.centerUp.a.Slate.result,"parallel")
  assert.equal(fit.centerUp.a.Screen.result,"parallel")
  assert(capProjection.min < 0)
  const displaced = add(tail,[.25,0,0])
  const path = source.retained_source.road.path
  const wall = roadCuts(path,surfaces.Wall.corners)
  const wallReturn = roadCuts(path.slice().reverse(),surfaces.Wall.corners)
  const forwardContacts = wall.filter(c=>c.segment)
  assert.deepEqual(forwardContacts.map(c=>c.result),wallReturn.filter(c=>c.segment).slice().reverse().map(c=>c.result))
  const fixturePackets = native.fixtures.map(f => {
    const rows=f.marks.map((mark,i)=>({
      address:mark.address, glyph:mark.mark, identity:mark.identity,
      predecessor:f.marks[i-1]?.address??null, successor:f.marks[i+1]?.address??null,
      position:i===0 ? {A:f.fitting_head.toe,B:toB(f.fitting_head.toe)} : null,
      orientation:null, missing:i===0 ? "received material orientation and support" : "per-address signed point and oriented section"
    }))
    assert.deepEqual(rows.map(row=>row.address), rows.map((_,i)=>i+1))
    assert.equal(rows.at(-1).successor,null)
    assert.equal(f.authored_head.identity,rows[0].identity)
    const {road,headTail}=f.retained_source
    return {...f,rows,roadShape:{developed:road.developed,chord:road.chord,segments:road.path.length-1},
      angle:headTail.receiving.signedTailPurchase}
  })
  for (const fixture of fixturePackets) {
    for (const chart of ["A","B"]) {
      const first=inspectAddress(fixture,1,chart)
      assert(first.coordinate && first.signedFrame)
      assert.equal(first.predecessor,null)
      const final=inspectAddress(fixture,fixture.rows.length,chart)
      assert.equal(final.successor,null)
      assert.equal(final.coordinate,null)
      assert.equal(inspectAddress(fixture,fixture.rows.length+1,chart),null)
      assert.equal(inspectAddress(fixture,0,chart),null)
    }
  }
  assert.notEqual(inspectAddress(fixturePackets[0],1,"A").identity,inspectAddress(fixturePackets[1],1,"A").identity)
  const archivedAddresses=Object.fromEntries(["original_31","retained_17"].map(key=>{
    const record=archived.address_occurrences[key]
    assert(record.address_rows[0].position.A)
    assert(record.address_rows.slice(1).every(row=>row.position.A===null))
    return [key,record]
  }))
  const data={executable:native.executable, constructed:fixturePackets, archivedAddresses,
    selectedReadback:fixturePackets.map(packet=>({
      firstA:inspectAddress(packet,1,"A"), firstB:inspectAddress(packet,1,"B"),
      finalA:inspectAddress(packet,packet.rows.length,"A"), finalB:inspectAddress(packet,packet.rows.length,"B")
    })),
    historicalPhases:archived.new_31_phase_history, ordinaryGeometry:native.geometry,
    syntheticFitControls:controls(), refusal:native.refusals, surfaces, cap, capProjection,
    passage:fit, sweptCap, wall, wallReturn, displacedTail:{point:displaced,misregistration:distance(displaced,tail)},
    blocked:{forward:"Cage computational Head has no supported loaded exit through Slate",
      reverse:"retained /02 Tail is computational; supported receiver and Leading Toe Loop are absent",
      machineLight:"machine-side Light/SEAM binding not demonstrated",
      humanLight:"withdrawn"},
    liveWrites:0,liveAdvances:0}
  const out=fileURLToPath(new URL(".",import.meta.url))
  writeFileSync(resolve(out,"evidence.json"),JSON.stringify(data,null,2)+"\n")
  writeFileSync(resolve(out,"section.svg"),render({surfaces,head,tail,center,cap,capProjection}))
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  run(...process.argv.slice(2))
}
