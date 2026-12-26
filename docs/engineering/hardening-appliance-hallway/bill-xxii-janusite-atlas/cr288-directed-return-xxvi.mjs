import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { signedFive } from "../../../../assets/js/five-purchase-comparison.js"
import { turnAbout } from "../../../../assets/js/workshop/floatationing/aperture.js"

const read = path => JSON.parse(readFileSync(new URL("../../../../" + path, import.meta.url)))
const positions = "priv/grounding/twentieth/lawful-relationings.json"
const courses = "priv/grounding/twentieth/twentieth-c-relationings.json"
const world = "docs/architecture/inspectioning/machine-atlas/source-world.json"
const lawful = read(positions)
const registered = read(courses)
const stock = read(world).stock
const square = lawful.squares.find(row => row.id === "constitutional:HERE")
const origin = square.boundary[0]
const basis = [square.u, square.v, square.normal]
const source = { affine: lawful.chart }
const add = (a,b) => a.map((x,i) => x + b[i])
const sub = (a,b) => a.map((x,i) => x - b[i])
const scale = (a,b) => a.map(x => x * b)
const dot = (a,b) => a.reduce((sum,x,i) => sum + x * b[i], 0)
const norm = a => Math.hypot(...a)
const unit = a => scale(a, 1 / norm(a))
const neg = a => scale(a,-1)
const cross = ([x,y,z],[a,b,c]) => [y*c-z*b,z*a-x*c,x*b-y*a]
const near = (a,b) => assert.ok(Math.abs(a-b) < 1e-12)
const close = (a,b) => near(norm(sub(a,b)),0)
const sign = (point,chart,vector=false) => signedFive(source,point,chart,vector)
const inWorld = (local,o=origin) => local.reduce((v,amount,i) => add(v,scale(basis[i],amount)),o)
const seam = [[0,4,0],[4,0,0]]
const axis = unit(sub(seam[1],seam[0]))
const center = [2,2,0]
const turn = (point,degrees) => turnAbout(point,center,[0,0,1],degrees * Math.PI / 180)
const yt = turn([3,1,0],22.5)
const xt = turn([1,1,0],22.5)
const upper = turn([3,3,0],22.5)
const total = norm(sub(xt,yt))
near(total,2)
const unbentTangent = unit(sub(xt,yt))
const eFraction = (4 - yt[0] - yt[1]) / (xt[0] + xt[1] - yt[0] - yt[1])
const e = add(yt,scale(sub(xt,yt),eFraction))
const half = add(yt,scale(sub(e,yt),.5))
close(e,[2.7653668647301797,1.2346331352698203,0])
near(total*eFraction,2-Math.SQRT2)
near(norm(sub(xt,e)),Math.SQRT2)
const hingeDistance = norm(cross(sub(upper,seam[0]),axis))
const angle = Math.asin(.010 / hingeDistance)
const fold = (point,angle) => point[0] + point[1] > 4 + 1e-12
  ? turnAbout(point,seam[0],axis,angle)
  : point
const positive = [upper,yt,half,e,xt].map(p => fold(p,angle))
const negative = [upper,yt,half,e,xt].map(p => fold(p,-angle))
near(positive[0][2],.010)
near(positive[1][2],.004142135623731)
near(positive[2][2],.0020710678118655)
near(positive[3][2],0)
near(positive[4][2],0)
positive.forEach((p,i) => near(p[2],-negative[i][2]))
const incoming = unit(sub(positive[3],positive[1]))
const outgoing = unit(sub(positive[4],positive[3]))
const foldedNormal = turnAbout([0,0,1],[0,0,0],axis,angle)
near(dot(incoming,foldedNormal),0)
near(dot(outgoing,[0,0,1]),0)
near(incoming[2],-.0070710678118655)
assert.ok(norm(sub(outgoing,incoming)) > .007)
near(norm(sub(positive[1],positive[3])) + norm(sub(positive[3],positive[4])),total)
const bendByChart = Object.fromEntries(["A","B"].map(chart => {
  const points = positive.map(p => sign(inWorld(p),chart))
  const angularAxis = sign(inWorld(axis,[0,0,0]),chart,true)
  const hinge = sign(inWorld(seam[0]),chart)
  const returned = points.map((p,i) => i < 3 ? turnAbout(p,hinge,angularAxis,-angle) : p)
  const expected = [upper,yt,half,e,xt].map(p => sign(inWorld(p),chart))
  returned.forEach((p,i) => close(p,expected[i]))
  const signVector = p => sign(inWorld(p,[0,0,0]),chart,true)
  return [chart,{ points, returned, incoming: signVector(incoming), outgoing: signVector(outgoing),
    crease: [sign(inWorld(seam[0]),chart),sign(inWorld(seam[1]),chart)],
    normals: [signVector(foldedNormal),signVector([0,0,1])] }]
}))

assert.deepEqual(Object.keys(bendByChart),["A","B"])

const minMonitor = stock["cb:monitor"].bounds[0]
const maxMonitor = stock["cb:monitor"].bounds[1]
const glass = stock["cb:glass"].bounds
const z = minMonitor[2]
const centerLine = [3,2.4,z]
const intervalRecords = ["XT","YT"].flatMap(course => [0,1].map(i => {
  const from=add(centerLine,[0,0,.02*i])
  const toward=add(centerLine,[0,0,.02*(i+1)])
  const readings = Object.fromEntries(["A","B"].map(chart => {
    const points = [from,toward].map(p => sign(p,chart))
    near(norm(sub(points[1],points[0])),.02)
    return [chart,{ from:points[0], toward:points[1], displacement:sub(points[1],points[0]), inverse:[...points].reverse() }]
  }))
  return { course, interval:i+1, depthDatum:"filed opaque Monitor approaching face", length:.02,
    readings, lateralAddress:null, mountedReceiver:null }
}))
near(maxMonitor[2]-z,.02)
near(glass[1][2]-glass[0][2],.009)

function forwardCut(bounds, x, y, depth) {
  const parameter = depth + 2
  const margin = Math.min(x-bounds[0][0],bounds[1][0]-x,y-bounds[0][1],bounds[1][1]-y)
  return { incidence:[x,y,depth], parameter, margin, admissible:parameter>0&&margin>0 }
}
const central = forwardCut(glass,3,2.4,glass[0][2])
const lateral = forwardCut(glass,4.1,2.4,glass[0][2])
const monitorAtLateral = forwardCut(stock["cb:monitor"].bounds,4.1,2.4,z)
assert.equal(central.parameter,lateral.parameter)
assert.ok(central.admissible && !lateral.admissible && monitorAtLateral.admissible)
near(lateral.margin,-.3)
near(monitorAtLateral.margin,.1)

const slate = registered.paths["c-slate"][0].slice(0,4)
const glassPivot = [3,2.4,glass[1][2]]
const xAxis = [1,0,0]
const slateTrial = Object.fromEntries(["A","B"].map(chart => {
  const original = slate.map(p=>sign(p,chart))
  const pivot = sign(glassPivot,chart)
  const direction = sign(xAxis,chart,true)
  const laid = original.map(p=>turnAbout(p,pivot,direction,Math.PI/2))
  const stood = laid.map(p=>turnAbout(p,pivot,direction,-Math.PI/2))
  const undoStand = stood.map(p=>turnAbout(p,pivot,direction,Math.PI/2))
  const back = undoStand.map(p=>turnAbout(p,pivot,direction,-Math.PI/2))
  const normal = corners => unit(cross(sub(corners[1],corners[0]),sub(corners[3],corners[0])))
  stood.forEach((p,i)=>close(p,original[i]))
  undoStand.forEach((p,i)=>close(p,laid[i]))
  back.forEach((p,i)=>close(p,original[i]))
  near(dot(normal(original),normal(laid)),0)
  const gap = dot(sub(pivot,original[0]),normal(original))
  near(Math.abs(gap),.010)
  return [chart,{ pivot, axis:direction, original, laid, stood, back, signedInitialGap:gap,
    originalNormal:normal(original), laidNormal:normal(laid), regardedOnly:original }]
}))
const result = {
  executable:"a286e0b785b0314a3f070fafb31b90fcb81c0b76", standing:"Detached A-first geometry with marked stage inputs",
  source:{ four:positions+"#/squares/1", fixedB:positions+"#/diagonal/path", slate:courses+"#/paths/c-slate", stock:world,
    appointment:"CR-288 § THREE and § FOUR" },
  intervalRecords, fold:{ original:{ yt,xt,upper,center }, angleDegrees:angle*180/Math.PI, e, movingLength:total*eFraction,
    fixedLength:norm(sub(xt,e)), movingFraction:eFraction, positiveDepths:positive.map(p=>p[2]),
    negativeDepths:negative.map(p=>p[2]), incoming,outgoing, foldedNormal, fixedNormal:[0,0,1], bendByChart, nativeDetent:null },
  optical:{ central,lateral,monitorAtLateral },
  slate:{ chart:slateTrial, actualPivot:null, mountedGlass:null }
}
console.log(JSON.stringify(result,null,2))
