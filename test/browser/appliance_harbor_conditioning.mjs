import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR059_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const layouts = [[1280,920,"pointer"], [390,844,"touch"], [844,390,"keyboard"]]
const framingInscription = "This regarding framing stands up from here for your regarding from there, by way of standing up, up from here, here from up upon this one regarding framing plating, standing up here, over across from there for your regarding, up here over across toward there."

async function approach(profile, [width,height,input]) {
  const context = await browser.newContext({viewport:{width,height}, hasTouch:input === "touch", reducedMotion:"reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(18000)
  page.on("pageerror", error => errors.push(error.message))
  const button = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await button(details.locator(":scope > summary"))
  }

  assert.equal((await page.goto(entrance)).status(),200)
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    button(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await open(page.locator("#at-rest-understage"))

  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing:app.context.standing, receiver:app.context.receiver_revision,
      view:app.aperture.dataset.view, source:app.context.selected.source}
  })
  const panel = page.locator("[data-docent-furnishing]")
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const read = key => panel.locator(`[data-en-conditioning-${key}]`)
  const harbor = panel.locator("[data-en-harbor]")
  const conditioning = panel.locator("[data-en-conditioning]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const inspect = async (name, key, value, expected) => {
    await read(key).fill(value)
    await button(control(`conditioning-${name}`))
    await read("status").getByText(expected).waitFor()
    const result = await read("result").textContent()
    return result ? JSON.parse(result) : null
  }
  const pathway = async () => {
    if (!await part("controls").isVisible()) {
      await button(control("ask"))
      await part("status").getByText(/through U13/).waitFor()
      await control("yes").waitFor()
      await button(control("yes"))
      await part("controls").waitFor()
    }
    const details = part("invitation").locator("xpath=ancestor::details[1]")
    await open(details)
  }
  return {page,context,open,button,hook,snapshot,control,part,read,harbor,conditioning,inspect,pathway}
}

async function offer(actor) {
  await actor.open(actor.conditioning)
  await actor.inspect("preview","pupil",fixture.pupil,/Prepared locally/)
  await actor.button(actor.control("conditioning-offer"))
  await actor.read("status").getByText(/Invitation ready/).waitFor()
  const invitation = await actor.read("invitation").inputValue()
  assert.ok(invitation.length > 25)
  return invitation
}

try {
  const evidence = []
  let prepared, invitation
  for (const layout of layouts) {
    const actor = await approach(fixture.teacher,layout)
    try {
      const entering = await actor.snapshot()
      const plate = actor.part("dependencies")
      const status = actor.part("dependency-status")
      const prepare = async (purpose, message) => {
        await actor.part("purpose").selectOption(purpose)
        await actor.button(actor.control("prepare"))
        await status.getByText(message).waitFor()
      }
      await actor.open(plate)
      for (const [purpose,message] of [["sky",/position and time/],["sound",/audio context/],
        ["missing",/WASM absent/],["incompatible",/incompatible binary/],["cycle",/independent adapter/]]) {
        await prepare(purpose,message)
        assert.equal(await actor.control("measure").isVisible(),false)
      }
      await prepare("solid",/Prepared for this ROOMING/)
      assert.match(await actor.part("packages").textContent(),/0.184.0.*0.12.19.*3.5.5/)
      await actor.button(actor.control("measure"))
      await status.getByText(/Measured here/).waitFor()
      await actor.hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const original = app.sendPreference.bind(app)
        app.sendPreference = (event, params, respond) => original(event,params,result => {
          if (event === "ninth-dependencies" && params.action === "prepare") {
            window.delayedPlate = () => {
              app.sendPreference = original
              respond(result)
              return new Promise(resolve => original(event,{...params,action:"confirm",ticket:result.ticket},resolve))
            }
          } else respond(result)
        })
      })
      await actor.button(actor.control("prepare"))
      await actor.page.waitForFunction(() => !!window.delayedPlate)
      await actor.button(actor.control("leave"))
      assert.ok((await actor.page.evaluate(() => window.delayedPlate())).refusal)
      assert.equal(await status.textContent(),"")
      assert.ok(await plate.locator("summary").evaluate(el => el === document.activeElement))
      assert.deepEqual(await actor.snapshot(),entering)
      assert.equal(entering.standing.turn,0)
      await actor.open(actor.conditioning)
      const read = await actor.inspect("preview","pupil",fixture.pupil,/Prepared locally/)
      if (prepared) assert.deepEqual(read,prepared)
      prepared = read
      assert.equal(read.source.id,"garden-notes")
      assert.equal(read.term,read.derivative.digest)
      assert.equal(read.derivative.text,fixture.text)
      assert.equal(read.audience,fixture.pupil)
      assert.equal(await actor.read("string").textContent(),fixture.text)
      await actor.hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const original = app.sendPreference.bind(app)
        app.sendPreference = (event, params, respond) =>
          original(event, params, result => {
            if (event === "at-rest-situation-pathway" && params.action === "preview")
              window.releaseConditioning = () => {
                app.sendPreference = original
                window.returnedPreview = result.preview
                respond(result)
              }
            else respond(result)
          })
      })
      await actor.button(actor.control("conditioning-preview"))
      await actor.page.waitForFunction(() => typeof window.releaseConditioning === "function")
      await actor.button(actor.control("conditioning-return"))
      await actor.page.evaluate(() => window.releaseConditioning())
      assert.equal(await actor.read("result").textContent(),"")
      assert.equal(await actor.read("pupil").inputValue(),"")
      assert.ok(await actor.conditioning.locator(":scope > summary").evaluate(el => el === document.activeElement))
      assert.deepEqual(await actor.snapshot(),entering)
      assert.equal(await actor.page.locator("#at-rest-canvas").count(),1)
      assert.equal(await actor.page.locator("#at-rest-cob").count(),1)
      const cancelled = await actor.hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => app.sendPreference("at-rest-situation-pathway",
          {source:app.context.selected.source,action:"offer",purpose:"situation-pathway",preview:window.returnedPreview}, resolve))
      })
      assert.match(cancelled.refusal,/Read what would be furnished again/)
      assert.equal(cancelled.invitation,undefined)

      const helmet = actor.part("helmet")
      await actor.open(helmet)
      const regardArcs = async chart => {
        await actor.part("helmet-face").selectOption(chart)
        await actor.button(actor.control("helmet-arcs"))
        await actor.part("helmet-arcs-status").getByText(new RegExp(`Chart ${chart}.*Acquired Traversaling is unavailable`)).waitFor()
        return JSON.parse(await actor.part("helmet-arc-reading").textContent())
      }
      const a = await regardArcs("A")
      const b = await regardArcs("B")
      assert.equal(await actor.part("helmet-inscription").textContent(), framingInscription)
      assert.equal(await actor.part("helmet-framing-source").textContent(), "NINTH · finite Glass face · chart B")
      assert.equal(a.framing.inscription, framingInscription)
      assert.equal(b.framing.inscription, framingInscription)
      assert.equal(a.framing.authority, "ed12a5fc67972742296f0a01d6c3a3d42bd41214")
      assert.deepEqual(a.framing.native_boundary, b.framing.native_boundary)
      assert.deepEqual(a.framing.signed_boundary, a.framing.native_boundary)
      assert.notDeepEqual(a.framing.signed_boundary, b.framing.signed_boundary)
      assert.equal(a.framing.native_boundary.length,4)
      for (const name of ["reference", "excursion"]) {
        assert.equal(a[name].source, b[name].source)
        assert.equal(a[name].points.length, 5)
        assert.deepEqual(a[name].native, b[name].native)
        assert.notDeepEqual(a[name].points, b[name].points)
        assert.ok(a[name].inverse_residual < 1e-9 && b[name].inverse_residual < 1e-9)
      }
      assert.deepEqual(a.reference.points[0], a.excursion.points[0])
      assert.deepEqual(a.reference.points.at(-1), a.excursion.points.at(-1))
      assert.notDeepEqual(a.reference.points[2], a.excursion.points[2])
      assert.equal(a.acquired, null)
      assert.deepEqual(a.mounting,b.mounting)
      for (const ray of ["eye","aimed_light","reciprocal_eye"]) assert.ok(a.mounting[ray].through)
      assert.notDeepEqual(a.mounting.eye.from,a.mounting.aimed_light.from)
      await actor.hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const original = app.sendPreference.bind(app)
        app.sendPreference = (event, params, respond) =>
          original(event, params, result => {
            if (event === "at-rest-reciprocal-helmet" && params.action === "arcs")
              window.releaseArcs = () => {
                app.sendPreference = original
                respond(result)
              }
            else respond(result)
          })
      })
      await actor.button(actor.control("helmet-arcs"))
      await actor.page.waitForFunction(() => typeof window.releaseArcs === "function")
      await actor.button(actor.control("helmet-return"))
      await actor.page.evaluate(() => window.releaseArcs())
      assert.equal(await actor.part("helmet-arc-reading").textContent(), "")
      assert.equal(await actor.part("helmet-inscription").textContent(), "")
      assert.equal(await actor.part("helmet-framing").isVisible(), false)
      await actor.open(helmet)
      await actor.part("helmet-reference").fill("unappointed-synthetic-reference")
      await actor.button(actor.control("helmet-preview"))
      await actor.part("helmet-status").getByText(/No current verified File is appointed/).waitFor()
      assert.equal(await actor.part("helmet-result").isVisible(),false)
      await actor.button(actor.control("helmet-return"))
      assert.ok(await helmet.locator(":scope > summary").evaluate(el => el === document.activeElement))
      assert.deepEqual(await actor.snapshot(),entering)
      evidence.push({layout,turn:0,exactReturn:true,lateReplyDiscarded:true,cancelledConfirmationRefused:true,
        helmetUnappointedRefused:true,helmetExactReturn:true,arcReplyDiscarded:true,
        framing: {inscription: b.framing.inscription, authority: b.framing.authority,
          locality: b.framing.locality, nativeBoundary: b.framing.native_boundary,
          signedA: a.framing.signed_boundary, signedB: b.framing.signed_boundary, clearedOnReturn: true},
        pairedArcs:{stations:a.reference.points.length, charts:[a.chart,b.chart],
          exactEndFixing:true, source:[a.reference.source,a.excursion.source],
          residuals:[a.reference.inverse_residual,a.excursion.inverse_residual,
            b.reference.inverse_residual,b.excursion.inverse_residual],acquired:a.acquired}})
      assert.equal(await actor.control("conditioning-offer").isVisible(),false)
      invitation = await offer(actor)
    } finally {
      await actor.context.close()
    }
  }

  const foreign = await approach(fixture.other,layouts[0])
  try {
    await foreign.open(foreign.conditioning)
    assert.equal(await foreign.inspect("regard","invitation",invitation,/Recover the authenticated ROOMING/),null)
  } finally {
    await foreign.context.close()
  }

  const pupil = await approach(fixture.pupil,layouts[0])
  const teacher = await approach(fixture.teacher,layouts[0])
  try {
    const entering = await pupil.snapshot()
    await pupil.open(pupil.harbor)
    await pupil.button(pupil.control("harbor-hailing"))
    const available = await pupil.inspect("regard","invitation",invitation,/Available private Hailing/)
    assert.equal(available.term,prepared.term)
    assert.deepEqual(available.originating,{rooming:prepared.originating.rooming})
    assert.deepEqual(available.source,prepared.derivative.file)
    assert.deepEqual(available.receiving,prepared.receiving)
    assert.equal(available.derivative,undefined)
    await pupil.button(pupil.control("conditioning-return"))
    assert.equal(await pupil.read("invitation").inputValue(),"")
    assert.ok(await pupil.control("harbor-hailing").evaluate(el => el === document.activeElement))
    assert.deepEqual(await pupil.snapshot(),entering)

    if (fixture.reverse) {
      // Two independent authored Files. Both invitations remain outstanding at once.
      const teacherBefore = await teacher.snapshot()
      await pupil.open(pupil.conditioning)
      const reverse = await pupil.inspect("preview","pupil",fixture.teacher,/Prepared locally/)
      assert.equal(reverse.derivative.text,fixture.reverse)
      assert.notEqual(reverse.term,prepared.term)
      await pupil.button(pupil.control("conditioning-offer"))
      await pupil.read("status").getByText(/Invitation ready/).waitFor()
      const other = await pupil.read("invitation").inputValue()
      assert.ok(other.length > 25 && other !== invitation)
      await teacher.open(teacher.conditioning)
      const inward = await teacher.inspect("regard","invitation",other,/Available private Hailing/)
      assert.deepEqual(inward.source,reverse.derivative.file)
      assert.equal(inward.term,reverse.term)
      assert.equal(inward.derivative,undefined)
      assert.equal((await pupil.inspect("regard","invitation",invitation,/Available private Hailing/)).term,prepared.term)
      for (const actor of [pupil,teacher]) await actor.button(actor.control("conditioning-return"))
      assert.deepEqual(await teacher.snapshot(),teacherBefore)
      assert.deepEqual(await pupil.snapshot(),entering)
      await pupil.pathway()
      await pupil.part("invitation").fill(other)
      await pupil.button(pupil.control("pathway-revoke"))
      await pupil.part("status").getByText(/offer is withdrawn/).waitFor()
      await teacher.open(teacher.conditioning)
      assert.equal(await teacher.inspect("regard","invitation",other,/Recover the authenticated ROOMING/),null)
      await teacher.button(teacher.control("conditioning-return"))
    }
    await teacher.pathway()
    await teacher.part("invitation").fill(invitation)
    await teacher.button(teacher.control("pathway-revoke"))
    await teacher.part("status").getByText(/offer is withdrawn/).waitFor()
    await pupil.button(pupil.control("harbor-hailing"))
    assert.equal(await pupil.inspect("regard","invitation",invitation,/Recover the authenticated ROOMING/),null)

    const next = await offer(teacher)
    assert.equal((await pupil.inspect("regard","invitation",next,/Available private Hailing/)).term,prepared.term)
    await pupil.button(pupil.control("conditioning-return"))
    await pupil.pathway()
    await pupil.part("invitation").fill(next)
    await pupil.button(pupil.control("pathway-receive"))
    await pupil.part("received").getByText(fixture.text,{exact:false}).waitFor()
    await pupil.button(pupil.control("harbor-hailing"))
    assert.equal(await pupil.inspect("regard","invitation",next,/Recover the authenticated ROOMING/),null)
    await pupil.button(pupil.control("harbor-return"))
    assert.equal(await pupil.conditioning.getAttribute("open"),null)
    assert.equal(await pupil.read("invitation").inputValue(),"")
    assert.ok(await pupil.harbor.locator(":scope > summary").evaluate(el => el === document.activeElement))
    assert.deepEqual(errors,[])
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build, evidence, source:prepared.source,
      twoWayHailing: Boolean(fixture.reverse), term:prepared.term, foreignRefused:true, withdrawRefused:true, replayRefused:true,
      optionalRegardPreservedStanding:true, separatelyElectedReceive:true, harborReturnClearsHailing:true},null,2)+"\n")
  } finally {
    await teacher.context.close()
    await pupil.context.close()
  }
} finally {
  await browser.close()
}
