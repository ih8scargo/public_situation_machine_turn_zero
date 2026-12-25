import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const base = process.env.DIORAMA_BASE_URL || "http://127.0.0.1:4001"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM || process.env.BROWSER_BIN || "/usr/bin/chromium",
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function exercise(path) {
  const page = await browser.newPage({viewport: {width: 390, height: 844}, isMobile: true, hasTouch: true})
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  await page.addInitScript(() => {
    window.jaws = [205, 40]
    window.cameraRequests = 0
    window.framesPainted = 0
    navigator.mediaDevices.getUserMedia = async ({audio}) => {
      if (audio !== false) throw new Error("The trial requested audio")
      window.cameraRequests++
      const canvas = document.createElement("canvas")
      canvas.width = 320
      canvas.height = 192
      const ctx = canvas.getContext("2d")
      const paint = () => {
        ctx.fillStyle = "#444"
        ctx.fillRect(0, 0, canvas.width, canvas.height)

        if (window.jaws) {
          for (const [sign, color] of [[-1, "#f5279c"], [1, "#11d0ed"]]) {
            ctx.beginPath()
            ctx.fillStyle = color
            ctx.arc(window.jaws[0] + sign * window.jaws[1] / 2, 100, 6, 0, Math.PI * 2)
            ctx.fill()
          }
        }

        window.framesPainted++
      }
      paint()

      const stream = canvas.captureStream(25)
      const timer = setInterval(paint, 40)
      const [track] = stream.getVideoTracks()
      window.cameraTrack = track
      const stop = track.stop.bind(track)
      track.stop = () => {
        clearInterval(timer)
        stop()
      }
      if (window.deferCamera) {
        await new Promise(resolve => { window.resolveCamera = resolve })
      }
      return stream
    }
  })

  try {
    const response = await page.goto(base + path, {waitUntil: "domcontentloaded"})
    assert.equal(response.status(), 200)
    const panel = page.locator(".clothespin-panel")
    await page.locator("[data-phx-main].phx-connected .clothespin-panel").waitFor()
    assert.equal(await panel.count(), 1)
    assert.equal(await page.evaluate(() => window.cameraRequests), 0)
    assert.match(await panel.textContent(), /PRETEND/)

    const button = name => panel.getByRole("button", {name, exact: true})
    const travel = panel.locator("[data-toy-travel]")
    const lid = panel.locator("[data-toy-lid]")
    const angle = () => lid.getAttribute("transform")
    const cameraVideo = panel.locator("[data-clothespin-video]")
    const status = message => page.waitForFunction(pattern =>
      new RegExp(pattern).test(document.querySelector("[data-clothespin-status]")?.textContent),
    message.source)
    const jaws = async value => {
      const count = await page.evaluate(v => { window.jaws = v; return window.framesPainted }, value)
      await page.waitForFunction(n => window.framesPainted >= n + 6, count)
    }

    await button("Squeeze clothespin").click()
    await travel.fill("50")
    assert.equal(await angle(), "rotate(27.5 107 127)")
    const incoming = await panel.locator("[data-toy-incoming]").getAttribute("d")
    const folded = await panel.locator("[data-toy-folded]").getAttribute("d")
    assert.match(incoming, /319 101$/)
    assert.match(folded, /^M319 101 /)
    await button("Release handle").click()
    assert.equal(await travel.isDisabled(), true)
    await travel.evaluate(input => {
      input.value = "90"
      input.dispatchEvent(new Event("input", {bubbles: true}))
    })
    assert.equal(await angle(), "rotate(27.5 107 127)")
    await button("Squeeze clothespin").click()
    await travel.fill("0")
    await button("Release handle").click()

    await button("Use clothespin camera").click()
    await button("Set open jaws").click()
    await jaws([205, 14])
    await button("Set squeezed jaws").click()
    await status(/Open the jaws/)
    await jaws([160, 40])
    await jaws([205, 14])
    await status(/Open the jaws to take hold again/)
    assert.equal(await angle(), "rotate(0 107 127)")
    await jaws([205, 40])
    await jaws([205, 14])
    await status(/Handle held/)
    await jaws([66, 14])
    await status(/Toy Box open FROM HERE/)
    assert.equal(await angle(), "rotate(55 107 127)")

    await jaws(null)
    await status(/held in place/)
    await jaws([98, 14])
    await status(/Open the jaws to take hold again/)
    assert.equal(await angle(), "rotate(55 107 127)")
    await jaws([98, 40])
    await jaws([98, 14])
    await status(/Open the jaws to let go/)
    assert.equal(await panel.locator("[data-toy-grip]").getAttribute("aria-pressed"), "true")
    await button("Stop camera").click()
    assert.equal(await page.evaluate(() => window.cameraTrack.readyState), "ended")
    assert.equal(await cameraVideo.evaluate(video => video.srcObject), null)
    assert.equal(await angle(), "rotate(55 107 127)")

    await page.evaluate(() => { window.deferCamera = true })
    await button("Use clothespin camera").click()
    await button("Cancel camera").click()
    await page.evaluate(() => window.resolveCamera())
    await page.waitForFunction(() => window.cameraTrack.readyState === "ended")
    assert.equal(await cameraVideo.evaluate(video => video.srcObject), null)

    assert.deepEqual(errors, [])
    console.log(path + " · manual, PRETEND fold, camera, loss, reacquisition and cleanup passed")
  } finally {
    await page.close()
  }
}

try {
  await exercise("/workshop/diorama-at-rest")
  await exercise("/workshop/diorama-at-rest?regard=dimension")
} finally {
  await browser.close()
}
