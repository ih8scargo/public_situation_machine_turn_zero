// Explicit local export of the published synthetic Workshop packet only.
import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {spawn, execFileSync} from "node:child_process"
import {once} from "node:events"
import {mkdir, readFile, writeFile} from "node:fs/promises"
import {join} from "node:path"
import {contactTimeline} from "../assets/js/workshop/floatationing/pivot_contacts.js"

const base = process.env.DIORAMA_BASE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const chart = process.env.CR246_CHART ?? "A"
const out = process.argv[2]
assert.match(base, /^http:\/\/127\.0\.0\.1:\d+$/)
assert.match(build, /^[0-9a-f]{40}$/)
assert.ok(["A", "B"].includes(chart) && out)
await mkdir(out, {recursive: true})
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args:["--no-sandbox"]})
const digest = bytes => createHash("sha256").update(bytes).digest("hex")
const clip = join(out,"paired-pivot-contacts.mp4")
const proof = contactTimeline
let encoder

try {
  const page = await browser.newPage()
  const response = await page.goto(base + "/workshop/diorama-at-rest?regard=dimension")
  assert.equal(response.status(), 200)
  const root = page.locator("#diorama-dimensional")
  assert.equal(await root.getAttribute("data-build"), build)
  const payload = JSON.parse(await root.getAttribute("data-dimensional"))
  assert.equal(payload.access, undefined)
  assert.equal(payload.throughing.mounted_maximum, null)
  assert.equal(payload.throughing.line, undefined)
  assert.equal(new Set(payload.throughing.trials.map(trial => trial.face)).size, 2)
  const source = await readFile(new URL("../assets/js/workshop/floatationing/pivot_contacts.js", import.meta.url))
  await page.addScriptTag({type:"module",content: source.toString() + "\nwindow.drawContactClip = drawContacts;"})
  await page.waitForFunction(() => typeof window.drawContactClip === "function")
  await page.evaluate(({payload, chart}) => {
    const canvas = document.createElement("canvas")
    canvas.width = 1200
    canvas.height = 675
    window.contactPng = frame => {
      if (!window.drawContactClip(canvas, payload, {chart, frame})) throw Error("Native contact face unavailable")
      return canvas.toDataURL("image/png").split(",")[1]
    }
  }, {payload, chart})

  encoder = spawn("ffmpeg", ["-nostdin","-hide_banner","-loglevel","error","-n",
    "-f","image2pipe","-framerate",String(proof.fps),"-vcodec","png","-i","pipe:0",
    "-an","-c:v","libx264","-pix_fmt","yuv420p","-vf","pad=ceil(iw/2)*2:ceil(ih/2)*2",
    "-movflags","+faststart",clip], {stdio:["pipe","ignore","inherit"]})
  const exit = once(encoder,"exit")
  encoder.stdin.on("error", () => {})
  const contacts = []
  for (let frame = 0; frame < proof.frames; frame++) {
    const bytes = Buffer.from(await page.evaluate(frame => window.contactPng(frame),frame),"base64")
    const index = proof.contacts.indexOf(frame)
    if (index >= 0) {
      const trial = payload.throughing.trials[index]
      const file = trial.id + "-contact.png"
      await writeFile(join(out,file),bytes,{flag:"wx"})
      contacts.push({frame,timeSeconds:frame/proof.fps, file, sha256:digest(bytes), ...trial})
    }
    if (!encoder.stdin.write(bytes)) await Promise.race([
      once(encoder.stdin,"drain"),
      exit.then(() => {throw Error("Encoder exited before the frame set was complete")})
    ])
  }
  encoder.stdin.end()
  assert.equal((await exit)[0],0)
  const probe = JSON.parse(execFileSync("ffprobe",["-v","error","-show_streams","-show_format","-of","json",clip],{encoding:"utf8"}))
  assert.equal(probe.streams.length,1)
  const stream = probe.streams[0]
  assert.equal(stream.codec_type,"video")
  assert.equal(stream.r_frame_rate,proof.fps+"/1")
  assert.equal(Number(stream.nb_frames),proof.frames)
  assert.equal(Number(probe.format.duration),proof.frames/proof.fps)
  await writeFile(join(out,"manifest.json"),JSON.stringify({
    candidate:build, worldRevision:payload.digest, frameProducerSha256:digest(source), chart,
    authorization:"Explicit local export of the public synthetic Workshop source. No live capture.",
    clip:{file:"paired-pivot-contacts.mp4", sha256:digest(await readFile(clip)),
      format:probe.format.format_name, codec:stream.codec_name, frames:proof.frames,
      seconds:Number(probe.format.duration), frameRate:stream.r_frame_rate, timeBase:stream.time_base,
      width:stream.width,height:stream.height},
    contacts, separateInteriorPoint:payload.throughing.point, mountedMaximum:null
  },null,2)+"\n",{flag:"wx"})
} finally {
  if (encoder && encoder.exitCode === null) encoder.kill()
  await browser.close()
}
