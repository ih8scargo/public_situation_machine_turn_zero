import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.ok(url && build && process.env.PSM_CR271_FIXTURE_FILE)
const owners = JSON.parse(await readFile(process.env.PSM_CR271_FIXTURE_FILE, "utf8"))
assert.equal(owners.length, 2)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const contexts = []

async function authenticate(owner) {
  const context = await browser.newContext({viewport: {width: 1280, height: 920}})
  contexts.push(context)
  const page = await context.newPage()
  page.setDefaultTimeout(90000)
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  assert.equal((await page.goto(url, {waitUntil: "domcontentloaded"})).status(), 200)
  await page.locator(".phx-connected #steward-profile > summary").click()
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(owner.name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  const ninth = page.locator("#at-rest-choice-ninth-perch")
  if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
  await ninth.click()
  await page.locator("#regard-ninth-diorama").click()
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  assert.equal(await root.getAttribute("data-build"), build)
  return {context, page, root}
}

function controls(root) {
  const field = key => root.locator(`[data-gallery-${key}]`)
  const grocery = key => field("grocery-" + key)
  const panel = field("grocery")
  const rows = grocery("rows")
  const entry = root.locator('[data-layer="gallery"]')
  const snapshots = () => root.locator("canvas[data-world]").evaluate(node => node.toDataURL())
  const frame = async () => JSON.parse(await root.getAttribute("data-dimensional")).restep_framing
  const row = ingredient => rows.locator("li").filter({hasText: new RegExp("^" + ingredient + " ·")})
  async function open(chart) {
    await entry.click()
    await field("chart").selectOption(chart)
    for (let i = 0; i < 3; i++) await field("inward").click()
    await field("authorize").click()
    await panel.waitFor()
    if (await panel.getAttribute("open") === null) await panel.locator(":scope > summary").click()
    await grocery("own-read").click()
    await grocery("own-controls").waitFor()
  }

  async function prepare(recipe, revision) {
    await grocery("recipe").selectOption(recipe)
    await grocery("prepare").click()
    await grocery("status").filter({hasText: "· local revision " + revision + " ·"}).waitFor()
  }

  async function preview(ingredient, amount) {
    await grocery("ingredient").selectOption(ingredient)
    await grocery("amount").fill(String(amount))
    await grocery("preview").click()
    await grocery("change").waitFor()
  }

  async function elect(ingredient, amount, unmet) {
    await preview(ingredient, amount)
    await grocery("elect").click()
    await row(ingredient).filter({hasText: "unmet " + unmet + " g"}).waitFor()
  }

  async function returnFromGallery(before) {
    await grocery("return").click()
    assert.equal(await panel.locator(":scope > summary").evaluate(node => document.activeElement === node), true)
    await field("leave").click()
    assert.equal(await snapshots(), before)
    assert.equal(await entry.evaluate(node => document.activeElement === node), true)
  }

  return {grocery, rows, row, snapshots, frame, open, prepare, preview, elect, returnFromGallery}
}

async function native(root, chart, inputs = [{}]) {
  return root.evaluate(async (node, {chart, inputs}) => {
    const data = JSON.parse(node.dataset.dimensional)
    const hook = window.liveSocket.owner(node).getHook(node)
    return Promise.all(inputs.map(fields => new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
      ...data.access, action: "gallery-flooring", election: "grocery-own-read",
      revision: data.digest, level: 0, room: "ROOMING/01", kind: "door",
      chart, visibility: "own", ...fields
    }, response => resolve(response.grocery_line)))))
  }, {chart, inputs})
}

try {
  const a = await authenticate(owners[0])
  const aUi = controls(a.root)
  const pixels = await aUi.snapshots()
  const frame = await aUi.frame()
  await aUi.open("A")
  await aUi.grocery("status").filter({hasText: "no appointed demand"}).waitFor()
  await aUi.prepare("one", 1)
  await aUi.prepare("two", 2)
  await aUi.elect("tomatoes", 200, 300)
  await aUi.elect("spinach", 50, 200)

  await aUi.preview("tomatoes", 350)
  await aUi.grocery("change").filter({hasText: "200 g → 350 g · proposed unmet 150 g"}).waitFor()
  await aUi.grocery("decline").click()
  assert.match(await aUi.row("tomatoes").textContent(), /unmet 300 g/)
  await aUi.elect("tomatoes", 350, 150)

  const [aHere, aReturn, ...refused] = await native(a.root, "A", [
    {}, {chart: "B"}, {visibility: "public"}, {room: "ROOMING/02"}, {revision: "stale"}
  ])
  assert.equal(aHere.operation_performed, false)
  assert.deepEqual(aHere, aReturn)
  assert.ok(refused.every(reading => ["source_held", "line_source_held"].includes(reading.status) && !reading.rows))
  assert.equal(aHere.history.at(-1).supersedes, aHere.history[0].id)
  assert.equal(aHere.history.at(-1).needle.returned, true)

  await aUi.returnFromGallery(pixels)
  await a.page.locator("#return-ninth-diorama").click()
  await a.page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
  await a.page.locator("#regard-ninth-diorama").click()
  await a.root.waitFor()
  assert.deepEqual(await aUi.frame(), frame)
  await a.context.close()

  const b = await authenticate(owners[1])
  const bUi = controls(b.root)
  const bPixels = await bUi.snapshots()
  await bUi.open("B")
  const [bForeign] = await native(b.root, "B", [
    {election: "grocery-prepare", binding: aHere.binding, expected: aHere.revision, recipe: "one"}
  ])
  assert.equal(bForeign.status, "line_source_held")
  await bUi.prepare("one", 1)
  await bUi.elect("tomatoes", 400, 0)
  await bUi.elect("tomatoes", 125, 175)
  const [bHere, bReturn] = await native(b.root, "B", [{}, {chart: "A"}])
  assert.deepEqual(bHere, bReturn)
  assert.notEqual(aHere.authored.reference, bHere.authored.reference)
  assert.equal(bHere.rows.length, 1)
  await bUi.returnFromGallery(bPixels)
  await b.context.close()

  const freshA = await authenticate(owners[0])
  const freshUi = controls(freshA.root)
  await freshUi.open("B")
  await freshUi.row("tomatoes").filter({hasText: "unmet 150 g"}).waitFor()
  await freshUi.row("spinach").filter({hasText: "unmet 200 g"}).waitFor()
  assert.deepEqual((await native(freshA.root, "B"))[0], aHere)
  const freshB = await authenticate(owners[1])
  const freshBUi = controls(freshB.root)
  await freshBUi.open("A")
  await freshBUi.row("tomatoes").filter({hasText: "unmet 175 g"}).waitFor()
  assert.deepEqual((await native(freshB.root, "A"))[0], bHere)

  console.log("CR-271 connected own grocery: both chart orders, preview and decline, private election, exact Return and fresh authentication passed")
} finally {
  await Promise.allSettled(contexts.map(context => context.close()))
  await browser.close()
}
