import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const builds = [
  ["accepted", process.env.PSM_ACCEPTED_URL || "http://127.0.0.1:4390/machine/at-rest",
    "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"],
  ["refused", process.env.PSM_REFUSED_URL || "http://127.0.0.1:4395/machine/at-rest",
    "53fc04ae97d31b9e7d5eae0c8f17245815d47520"]
]

function read() {
  const shell = document.querySelector("#shell-aperture")
  const canvas = document.querySelector("#shell-theatre")
  const recess = document.querySelector("#shell-recess")
  const packet = JSON.parse(shell.dataset.source)
  const witness = JSON.parse(shell.dataset.witness)
  const bounds = el => {
    const {left, top, right, bottom, width, height} = el.getBoundingClientRect()
    return {left, top, right, bottom, width, height}
  }
  const v = bounds(canvas), r = bounds(recess)
  const sub = (a,b) => a.map((n,i) => n-b[i])
  const dot = (a,b) => a.reduce((sum,n,i) => sum+n*b[i],0)
  const norm = a => a.map(v => v/Math.hypot(...a))
  const cross = ([x,y,z],[a,b,c]) => [y*c-z*b,z*a-x*c,x*b-y*a]
  const focus = witness.view.center.map((n,i) => n + (witness.view.transverse[i] || 0))
  const eye = witness.nativeEye
  const ray = norm(sub(focus, eye))
  const right = norm(cross(ray, [0,1,0])), up = cross(right, ray)
  const gain = .5 * r.width * witness.view.zoom / Math.tan(43*Math.PI/360)
  const shift = witness.presentation?.offset || [0,0]
  const viewportCenter = [v.left + v.width/2, v.top + v.height/2]
  const project = p => {
    const d = sub(p,eye), depth = dot(d,ray)
    return [viewportCenter[0] + shift[0] + gain*dot(d,right)/depth,
      viewportCenter[1] + shift[1] - gain*dot(d,up)/depth, depth]
  }
  const box = ([lo,hi]) => [lo[0],hi[0]].flatMap(x=>[lo[1],hi[1]].flatMap(y=>[lo[2],hi[2]].map(z=>[x,y,z])))
  const flatBounds = points => {
    const x=points.map(p=>p[0]), y=points.map(p=>p[1])
    return {left:Math.min(...x), right:Math.max(...x), top:Math.min(...y), bottom:Math.max(...y)}
  }
  const world = {
    EIGHT: box(packet.theatre.bounds),
    SIX: box(packet.theatre.contraption),
    FOUR: packet.crossing.here.corners,
    opening: packet.perch.aperture.flat(),
    support: packet.perch.supports.flatMap(s=>box(s.bounds)),
    apron: packet.apron.corners,
    cutaway: packet.theatre.cutaway.corners,
    floor: box(witness.flooring.bounds),
    rail: [...packet.line.rail.map(e=>e.point),packet.line.original],
    cobEnvelope: box([packet.line.original.map(x=>x-packet.line.radius),packet.line.original.map(x=>x+packet.line.radius)]),
    things: Object.entries(packet.things).filter(([id])=>!["seat-back","waistband","gallery-floor"].includes(id))
      .flatMap(([,thing])=>thing.shapes.flatMap(s=>s.kind==="box"?box(s.points):(s.points || [])))
  }
  const projected = Object.fromEntries(Object.entries(world).map(([k,ps])=>[k,ps.map(project)]))
  const all = Object.values(projected).flat()
  if (all.some(p=>p[2] <= .05)) throw Error("Fit unavailable while a furnished contour is behind the near plane")
  const envelope = flatBounds(all)
  // One view-space similarity, preserving every native transform and using a measured aperture.
  const safe = {left:r.left+12, right:r.right-12, top:r.top+12, bottom:r.bottom-12}
  const center = [(envelope.left+envelope.right)/2, (envelope.top+envelope.bottom)/2]
  const dest = [(safe.left+safe.right)/2, (safe.top+safe.bottom)/2]
  const factor = Math.min(1,(safe.right-safe.left)/(envelope.right-envelope.left),
    (safe.bottom-safe.top)/(envelope.bottom-envelope.top))
  const map = p => [dest[0]+factor*(p[0]-center[0]),dest[1]+factor*(p[1]-center[1]),p[2]]
  const inverse = p => [center[0]+(p[0]-dest[0])/factor,center[1]+(p[1]-dest[1])/factor,p[2]]
  const fit = Object.fromEntries(Object.entries(projected).map(([k,ps])=>[k, ps.map(map)]))
  const after = flatBounds(Object.values(fit).flat())
  const excess = {left:r.left-envelope.left,right:envelope.right-r.right,top:r.top-envelope.top,bottom:envelope.bottom-r.bottom}
  const residual = Math.max(...all.map(p=>Math.hypot(...sub(p,inverse(map(p))))))
  const shown = s => [...shell.querySelectorAll(s)].filter(e=>e.getClientRects().length && getComputedStyle(e).visibility==="visible")
  const signs = shown("#shell-ninth,.shell-localities button").map(el=>({id:el.id, ...bounds(el)}))
  const controls = shown("#shell-recess button,#shell-presentation-actions button").map(el=>({id:el.id,...bounds(el)}))
  const actionablePoint = p => {
    const [x,y] = p
    if (x<0 || y<0 || x>=innerWidth || y>=innerHeight) return null
    const e = document.elementFromPoint(x,y)
    return e?.closest("#shell-ninth,.shell-localities button,#shell-recess button,#shell-presentation-actions button")?.id || null
  }
  const onTable = packet.things.table.shapes.find(x=>x.points?.length>24).points
  const samples = [packet.things.table.origin, ...onTable.slice(0,-1).filter((_,i)=>i%2===0),
    ...packet.theatre.axial.seam].map(project)
  const offered = samples.map(p=>({xy:p.slice(0,2),blockedBy:actionablePoint(p)}))
  const signOverlap = signs.filter(s=>s.left < r.right && s.right > r.left && s.top < r.bottom && s.bottom > r.top).map(s=>s.id)
  const outlines = ps => Object.fromEntries(["EIGHT","SIX","FOUR","apron"].map(k=>[k,ps[k].map(p=>p.slice(0,2))]))
  return {address:witness.address, side:witness.side, nativeEye:eye, fixedSeatedEye:packet.perch.groundward.eye,
    note: !document.querySelector("#shell-ninth").hidden, cobHeld: Boolean(witness.purchase), geometryRevision:witness.revision,
    nativeZoom:witness.view.zoom, shift, aperture:r, viewport:v, clipping:witness.clipping,
    layout:{signs, controls, signOverlap, samples:offered},
    projection:{measuredPoints:all.length,before:envelope,excess,whole_fit:{factor,from:center,to:dest,
      after,inset:safe,maximum_inverse_error:residual},outlinesBefore:outlines(projected),outlinesAfter:outlines(fit),
      afterTable:map(samples[0]),afterCOB:map(project(packet.line.original))},
    appCOB:witness.presentation?.cobPixel || null, projectedCOB:project(packet.line.original)}
}

const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results=[]
try {
  for (const [profile,url,build] of builds) for (const [width,height,touch] of [[1280,900,false],[390,844,true],[844,390,true]]) {
    const ctx=await browser.newContext({viewport:{width,height},hasTouch:touch})
    const page=await ctx.newPage()
    await page.goto(url)
    await page.waitForFunction(()=>document.querySelector("#shell-aperture")?.dataset.witness)
    const main=page.locator("#appliance-shell")
    assert.equal(await main.getAttribute("data-build"),build)
    const native=await main.getAttribute("data-standing")
    const zero=await page.evaluate(read)
    assert.equal(zero.address,"0")
    assert.equal(zero.cobHeld,false)
    await page.locator("#shell-regard-3").press("Enter")
    const note=page.locator("#shell-ninth")
    if (!await note.isVisible()) await page.locator("#shell-theatre").press("i")
    const three=await page.evaluate(read)
    assert.equal(three.address,"3")
    assert.equal(three.note,true)
    assert.equal(three.cobHeld,false)
    assert.deepEqual(zero.fixedSeatedEye,three.fixedSeatedEye)
    assert.equal(zero.geometryRevision,three.geometryRevision)
    const cases={zero,three}
    if (profile==="refused") {
      const grip = page.locator("#shell-presentation-grip")
      for (let i=0;i<2;i++) await grip.press("ArrowDown")
      cases.threeShifted=await page.evaluate(read)
      assert.notDeepEqual(cases.threeShifted.shift,three.shift)
      await page.locator("#shell-presentation-center").press("Enter")
      assert.deepEqual((await page.evaluate(read)).shift,three.shift)
      for(const trial of Object.values(cases)) {
        // WebGL witness is in shell-local CSS pixels. The projection above uses the DOM viewport.
        const a=trial.appCOB, b=trial.projectedCOB
        assert.ok(Math.hypot(a[0]-b[0]+trial.viewport.left,a[1]-b[1]+trial.viewport.top) < .5)
      }
    }
    for (const trial of Object.values(cases)) {
      const {after,inset,maximum_inverse_error}=trial.projection.whole_fit
      assert.ok(after.left >= inset.left-1e-7 && after.right <= inset.right+1e-7)
      assert.ok(after.top >= inset.top-1e-7 && after.bottom <= inset.bottom+1e-7)
      assert.ok(maximum_inverse_error < 1e-8)
    }
    assert.equal(await main.getAttribute("data-standing"),native)
    results.push({profile,build,viewport:[width,height],touch_emulated:touch,cases})
    await ctx.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify(results,null,2))
