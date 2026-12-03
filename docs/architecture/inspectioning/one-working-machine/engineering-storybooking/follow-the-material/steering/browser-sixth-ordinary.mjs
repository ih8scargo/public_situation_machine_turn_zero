import assert from "node:assert/strict"

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const url=process.env.STEERING_URL || "http://127.0.0.1:4216/"
const mutations=[
  ["Ground displacement","ground","sixth-ordinary.mjs","point:geometry.operating.datum.worldZero",
    "point:geometry.operating.datum.worldZero.map((value,index)=>index===1 ? value+(state.embodied.localSuccessions?.length ?? 0) : value)"],
  ["ROOMING floor displacement","floor","sixth-ordinary.mjs","const floorY = geometry.cubical.model.frame.ground + address.rise",
    "const floorY = geometry.cubical.model.frame.ground + address.rise + (state.embodied.localSuccessions?.length ?? 0)"],
  ["Framinging advancement","framing","computation.mjs",'status=secured ? "secured-pretend" : "staged"',
    'if (secured) next={...next,framework:{...next.framework,frameIndex:next.framework.frameIndex+1}}; status=secured ? "secured-pretend" : "staged"'],
  ["earlier local Footing lost","earlier-footing","sixth-ordinary.mjs",
    "localSuccessions:[...(state.embodied.localSuccessions ?? []),footing]","localSuccessions:[footing]"],
  ["qualified local Footing suppressed","local-successor","sixth-ordinary.mjs","if (!footing) return state","if (footing) return state"],
  ["reciprocal presentation displaces geometry","displaced-material","embodied-drawing.mjs",
    "projectAddress(item.chart,reciprocal ? 1-i/32 : i/32).curved",
    "projectAddress(item.chart,reciprocal ? 1-i/32 : i/32).curved.map((n,index)=>n+(reciprocal && index===0 ? .2 : 0))"],
  ["substituted authored Projectioning","projectioning","computation.mjs","localProjection:seal.projection",
    'localProjection:{...seal.projection,chart:{...seal.projection.chart,law:"unrelated Projectioning"}}'],
  ["duplicate computational acquisition","acquisition","sixth-ordinary.mjs","actualAcquisitionDelta:0, receipt:null","actualAcquisitionDelta:1, receipt:null"],
  ["unauthorized added rotation","rotation","sixth-geometry.mjs","direction:scale(chart.axis,sign)",
    "direction:reverse ? scale(turnAbout(chart.axis,[0,0,0],[0,1,0],Math.PI/4),sign) : chart.axis"],
  ["earlier secured material retrospectively replaced","historical-turn","model.mjs","terms: [...file.terms, term]","terms: [term]"],
  ["earlier TURN appointment retrospectively replaced","historical-turn","theatre.mjs","turns: [...turns, appointed]",
    "turns: [...turns.filter(turn=>turn.id!==approval.priorStanding), appointed]"],
]
const reversed=point=>point.map(value=>value===0 ? 0 : -value)
const positiveZero=point=>point.map(value=>value===0 ? 0 : value)

async function visit(width,height,touch,mutant) {
  const context=await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch,reducedMotion:"reduce"})
  let applied=false
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    const $=id=>page.locator("#"+id)
    const square=$("geometry")
    const press=el=>touch ? el.tap() : el.click()
    const read=async()=>JSON.parse(await $("continuity-data").textContent())
    const geometryOf=term=>square.locator("[data-material-projection="+JSON.stringify(term)+"]")
    const ready=async()=>page.waitForFunction(()=>document.querySelector("#geometry").dataset.embodiedPhase==="table")
    const seal=async count=>{
      await press($("seal-particular-term"))
      await page.waitForFunction(count=>{
        const state=JSON.parse(document.getElementById("continuity-data").textContent)
        return state.retained.length>=count && !state.held
      },count)
    }
    if (mutant) {
      const [,name,file,from,to]=mutant
      await page.route("**/"+file,async route=>{
        const response=await route.fetch()
        const text=await response.text()
        assert.ok(text.includes(from),"current consumer pattern for "+name)
        applied=true
        await route.fulfill({response,body:text.replace(from,to)})
      })
    }
    await page.goto(url)
    await $("embodied-next").waitFor()
    for (const key of ["Enter","ArrowDown","Enter"]) await $("embodied-next").press(key)
    for (let step=0;step<6;step++) await press($("embodied-next"))
    await ready()
    const initial=await read()
    assert.deepEqual(initial.references.ground.point,[3,0,-2])
    assert.equal(initial.references.rooming.floor.origin[1],0)
    assert.equal(initial.references.framing.quarterTurn,.25)
    assert.equal(initial.nextUpstanding.human.toward[1]-initial.nextUpstanding.human.from[1],1)
    assert.equal(initial.nextUpstanding.cob.toward[1]-initial.nextUpstanding.cob.from[1],1)
    assert.equal(initial.worldStands.relations.length,5)

    await $("embodied-author").fill("ROAM")
    await press($("qualify-local-footing"))
    assert.ok((await read()).qualifiedLocalFooting)
    await $("mobile-text").fill("ROOM")
    assert.equal((await read()).qualifiedLocalFooting,null)
    assert.equal((await read()).localSuccessions.length,0)
    const held=await read()
    assert.equal(held.retained.length,0)
    assert.equal(held.localSuccessions.length,0)
    assert.ok(held.TWO.purchase)
    assert.equal(held.TWO.TWO.relation,"XT TOWARD YT")
    assert.deepEqual(held.TWO.head,held.TWO.TWO.start)
    assert.deepEqual(held.TWO.tail,held.TWO.TWO.end)
    assert.equal(held.TWO.turn,initial.turn)
    assert.equal(await $("ordinary-two").isVisible(),true)
    const initialPoints=(await geometryOf(held.held.term).getAttribute("points")).split(" ")

    await press($("qualify-local-footing"))
    const qualified=await read()
    assert.equal(qualified.qualifiedLocalFooting.term,held.held.term)
    assert.equal(qualified.qualifiedLocalFooting.revision,held.projection.revision)
    assert.equal(qualified.localSuccessions.length,0)
    assert.deepEqual(qualified.references,initial.references)
    await seal(1)
    const first=await read()
    assert.deepEqual(first.references.ground,initial.references.ground,"witness: ground")
    assert.deepEqual(first.references.rooming,initial.references.rooming,"witness: floor")
    assert.equal(first.frame,initial.frame,"witness: framing")
    assert.deepEqual(first.references.framing,initial.references.framing,"witness: framing")
    assert.equal(first.history,initial.history,"witness: framing")
    assert.deepEqual(first.footings,initial.footings,"witness: framing")
    assert.equal(first.localSuccessions.length,1,"witness: local-successor")
    assert.deepEqual(first.localSuccessions[0],qualified.qualifiedLocalFooting,"witness: local-successor")
    assert.equal(first.localSuccessions[0].relation.up,1)
    assert.equal(first.localSuccessions[0].relation.out,1)
    assert.equal(first.localSuccessions[0].capacity,2)
    assert.equal(first.localSuccessions[0].relation.localTurn,.125)
    assert.equal(Math.abs(first.localSuccessions[0].relation.signedLocalDegrees),45)
    assert.equal(Math.abs(first.localSuccessions[0].relation.signedFramingDegrees),90)
    assert.equal(first.localSuccessions[0].actualAcquisitionDelta,0,"witness: acquisition")
    assert.equal(first.retained[0].secured.actualAcquisitionDelta,0,"witness: acquisition")
    assert.equal(first.retained[0].secured.receipt,null,"witness: acquisition")
    assert.equal(first.nextUpstanding.localFooting,first.localSuccessions[0].id)
    assert.equal(first.cob.id,initial.cob.id)
    assert.match(await $("term-securing-status").textContent(),/RE-ZIPPERS/)
    assert.deepEqual(first.projection,held.projection,"witness: projectioning")
    assert.deepEqual(first.retained[0].secured.placement,held.projection,"witness: projectioning")
    assert.deepEqual(first.FIVE.purchase,held.TWO.purchase,"witness: displaced-material")
    assert.equal(first.FIVE.FIVE.relation,"YT TOWARD XT")
    assert.deepEqual(first.FIVE.FIVE.start,held.TWO.TWO.end)
    assert.deepEqual(first.FIVE.FIVE.end,held.TWO.TWO.start)
    assert.deepEqual(positiveZero(first.FIVE.FIVE.direction),reversed(held.TWO.TWO.direction),"witness: rotation")
    assert.deepEqual(first.FIVE.FIVE.samples.map(sample=>sample.curved),held.TWO.TWO.samples.map(sample=>sample.curved).reverse())
    assert.equal(first.FIVE.FIVE.samples[2].phase,"returning")
    assert.equal(first.FIVE.FIVE.samples[0].phase,"vanishing")
    assert.equal(first.FIVE.FIVE.samples.at(-1).phase,"vanishing")
    assert.deepEqual((await geometryOf(first.retained[0].id).getAttribute("points")).split(" "),initialPoints.reverse(),
      "witness: displaced-material")
    await press($("ordinary-mouths"))
    assert.equal(await square.locator("[data-tunnel-mouth]").count(),2)
    assert.deepEqual(await read(),first,"witness: acquisition")
    await press($("ordinary-mouths"))

    await press($("embodied-next"))
    await $("mobile-text").fill("SEAM")
    const secondHeld=await read()
    assert.equal(secondHeld.held.pocket,first.localSuccessions[0].nextPocketing.key)
    assert.notEqual(secondHeld.TWO.turn,first.FIVE.turn)
    assert.deepEqual(secondHeld.historicalTurns.slice(0,-1),first.historicalTurns,"witness: historical-turn")
    const secondTurn=secondHeld.historicalTurns.at(-1)
    assert.equal(secondTurn.target,secondHeld.held.pocket)
    assert.deepEqual(secondTurn.plane.center,secondHeld.projection.head.point)
    assert.deepEqual(secondTurn.toward,secondHeld.projection.head.point)
    assert.equal(secondHeld.cob.id,initial.cob.id)
    assert.deepEqual(secondHeld.references,first.references)
    assert.deepEqual(secondHeld.retained[0],first.retained[0],"witness: historical-turn")
    assert.equal(await geometryOf(secondHeld.held.term).getAttribute("data-reading-office"),"TWO")
    assert.equal(await geometryOf(first.retained[0].id).getAttribute("data-reading-office"),"FIVE")
    assert.match(await $("ordinary-staging-source").textContent(),/STAGING FOR STAGING · Gallery Door 1/)
    assert.equal(secondHeld.materialOffices.forStaging.galleryDoor,"theatre:door/1")
    assert.equal(secondHeld.materialOffices.forStanding.term,secondHeld.held.term)
    assert.equal(secondHeld.materialOffices.standingForStaging.term,first.retained[0].id)
    assert.match(await $("ordinary-two").textContent(),/STAGING FOR STANDING · SEAM/)
    assert.match(await $("ordinary-five").textContent(),/STANDING FOR STAGING · ROOM/)
    await $("retained-term").selectOption(first.retained[0].id)
    assert.deepEqual((await read()).projection,secondHeld.projection)
    assert.equal((await read()).regarded,first.retained[0].id)
    assert.deepEqual((await read()).view,secondHeld.view,"witness: displaced-material")
    await press($("material-return"))
    assert.deepEqual(await read(),secondHeld)

    await press($("qualify-local-footing"))
    assert.equal((await read()).qualifiedLocalFooting?.ordinal,2)
    await seal(2)
    const second=await read()
    assert.deepEqual(second.localSuccessions[0],first.localSuccessions[0],"witness: earlier-footing")
    assert.equal(second.localSuccessions.length,2,"witness: local-successor")
    assert.equal(second.localSuccessions[1].predecessor,first.localSuccessions[0].id)
    assert.deepEqual(second.references,first.references)
    assert.deepEqual(second.retained[0],first.retained[0],"witness: historical-turn")

    await $("retained-term").selectOption(first.retained[0].id)
    assert.deepEqual((await read()).FIVE,first.FIVE)
    await press($("refashion-material"))
    await $("mobile-text").fill("ROOM AGAIN")
    const third=await read()
    assert.deepEqual(third.retained,second.retained,"witness: historical-turn")
    assert.deepEqual(third.historicalTurns.slice(0,-1),second.historicalTurns,"witness: historical-turn")
    assert.equal(third.refashioning.turn,first.retained[0].secured.turn)
    assert.equal(third.refashioning.term,first.retained[0].id)
    assert.equal(third.refashioning.revision,first.retained[0].revision)
    assert.deepEqual(third.refashioning.placement,first.retained[0].secured.placement)
    assert.deepEqual(third.refashioning.source,first.retained[0].source)
    assert.notEqual(third.turn,third.refashioning.turn)
    await seal(3)
    const last=await read()
    const refashioned=last.retained.find(term=>term.id===third.held.term)
    assert.deepEqual(refashioned.refashioning,third.refashioning)
    assert.equal(refashioned.secured.turn,third.turn)
    assert.deepEqual(last.localSuccessions,second.localSuccessions)
    assert.deepEqual(last.references,first.references)
    assert.deepEqual(last.retained.slice(0,-1),second.retained,"witness: historical-turn")
    assert.deepEqual(last.historicalTurns,third.historicalTurns,"witness: historical-turn")
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
    if (mutant) assert.ok(applied,"actual mutation executed: "+mutant[0])
  }
}

try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await visit(width,height,touch)
    console.log("Sixth ordinary Machine "+width+"×"+height+" · local qualified succession, conjoint TWO/FIVE and RE-Fashioning passed.")
  }
  for (const mutant of mutations) {
    await assert.rejects(visit(1180,920,false,mutant),new RegExp("witness: "+mutant[1]),mutant[0])
    console.log("Expected actual Sixth refusal · "+mutant[0])
  }
} finally {
  await browser.close()
}
