import {RoundaboutTracking} from "./at-rest-tracking-plan.mjs"
import {lantern, describeBug, across} from "./at-rest-bars.js"
import {registerDoors, position, monitorPoint, collarFrame} from "./at-rest-gallery-plan.mjs"

const point = values => values.map(v => v.toFixed(6)).join(", ")
const longPressMs = 550

// This plan reads the mounted survey. Its focus never dispatches a selection or a native command.
export class GalleryPlan {
  constructor(app, panel) {
    this.app = app
    this.panel = panel
    this.rows = registerDoors(app.things)
    if (!this.rows) return
    this.index = 0
    const find = selector => panel.querySelector(selector)
    this.reference = JSON.parse(panel.dataset.reference)
    this.monitor = JSON.parse(app.element("first-touch-purchase").dataset.monitor)
    this.body = JSON.parse(panel.dataset.body)
    this.ring = find("[data-ring]")
    this.side = find("[data-chart]")
    this.tracking = new RoundaboutTracking(app, panel, this.side)
    this.bugs = this.rows.map(row=>lantern(row,this.body.table,this.monitor.center))
    for (const control of [this.ring,this.side]) app.listen(control,"change",()=>this.draw())
    this.range = find("input")
    this.output = find("output")
    this.depth = find("[data-plan-depth]")
    this.source = find("[data-plan-source]")
    this.buttons = [...panel.querySelectorAll("[data-plan-door]")]
    this.rays = this.buttons.map((button,index) => {
      button.dataset.bugId = this.bugs[index].id
      button.title = this.bugs[index].id
      const line = document.createElementNS("http://www.w3.org/2000/svg", "line")
      find("[data-rays]").append(line)
      const choose = () => {
        this.index = index
        this.draw()
      }
      app.listen(button, "click", event => {
        if (event.detail && this.canceledButton === button) {
          this.canceledButton = null
          return
        }
        choose()
      })
      app.listen(button,"contextmenu",event => event.preventDefault())
      app.listen(button,"pointerdown",event => {
        if (!event.isPrimary || event.button !== 0) return
        this.cancelPress()
        this.canceledButton = null
        const {pointerId, clientX, clientY} = event
        this.press = {pointerId, clientX, clientY, button}
        button.setPointerCapture(event.pointerId)
        this.timer = setTimeout(() => {
          choose()
          this.move(100)
        }, longPressMs)
      })
      app.listen(button, "pointermove", event => {
        const press = this.press
        if (press?.pointerId === event.pointerId &&
            Math.hypot(event.clientX - press.clientX, event.clientY - press.clientY) > 5)
          this.cancelPress(true)
      })
      app.listen(button, "pointerup", () => this.cancelPress())
      for (const type of ["pointercancel", "lostpointercapture", "blur"])
        app.listen(button, type, () => this.cancelPress(true))
      return line
    })
    app.listen(window, "pointerdown", event => {
      if (this.press && this.press.pointerId !== event.pointerId) this.cancelPress(true)
    }, {capture: true})
    app.listen(this.range,"input",() => {
      cancelAnimationFrame(this.frame)
      this.draw()
    })
    app.listen(find("[data-resolve]"),"click",() => this.move(100))
    app.listen(find("[data-regular]"),"click",() => this.move(0))
    app.listen(panel,"keydown",event => {
      if (event.key === "Escape") this.move(0)
    })
    app.listen(app.element("native-iii"),"toggle",() => this.sync())
    app.abort.signal.addEventListener("abort",() => this.stop())
  }

  cancelPress(suppressClick = false) {
    clearTimeout(this.timer)
    if (suppressClick && this.press) this.canceledButton = this.press.button
    this.press = null
  }

  stop() {
    this.cancelPress()
    cancelAnimationFrame(this.frame)
  }

  move(target) {
    this.stop()
    const start = performance.now()
    const from = this.range.valueAsNumber
    const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches
    const step = now => {
      const t = reduced ? 1 : Math.min(1,Math.max(0,(now-start)/420))
      this.range.value = from + (target-from)*t
      this.draw()
      if (t < 1) this.frame = requestAnimationFrame(step)
    }
    step(start)
  }

  sync() {
    if (!this.rows) return
    const {context, reciprocalNinth, native, selected} = this.app
    const key = context && JSON.stringify([context.scope,context.geometry_revision,
      context.receiver_revision.slice(0,3)])
    if (key !== this.key) {
      this.stop()
      this.key = key
      this.index = 0
      this.tracking.returnToCenter()
      this.range.value = 0
    }
    this.panel.hidden = !context || context.standing.identity !== "recognized" ||
      Boolean(reciprocalNinth) || !this.app.element("native-iii").open ||
      (selected !== "ninth-perch" && !["seated","within","rooming"].includes(native.phase))
    if (this.panel.hidden) {
      this.stop()
      this.tracking.returnToCenter()
    } else this.draw()
  }

  draw() {
    this.tracking.draw()
    const t = this.range.valueAsNumber / 100
    const {native, selected, things} = this.app
    this.rows.forEach((row,i) => {
      const {right,forward} = position(row,t)
      const button = this.buttons[i]
      button.style.left = (50 + right * 110/3) + "%"
      button.style.top = (50 - forward * 110/3) + "%"
      button.setAttribute("aria-pressed",String(i === this.index))
      // Bisect the unwrapped adjacent rays, including the 8 → 1 seam.
      const next = position(this.rows[(i+1)%8],t).angle + (i===7 ? 360 : 0)
      const mid = (position(row,t).angle + next) * Math.PI / 360
      const line = this.rays[i]
      for (const [suffix,r] of [[1,72],[2,143]]) {
        line.setAttribute("x"+suffix,r*Math.sin(mid))
        line.setAttribute("y"+suffix,-r*Math.cos(mid))
      }
    })
    const row = this.rows[this.index]
    const {door} = row
    const bug = this.bugs[this.index]
    const head = bug[this.ring.value]
    this.panel.querySelector("[data-bug]").textContent = bug.id
    this.panel.querySelector("[data-head]").textContent = this.side.value+" · "+
      point(this.side.value==="A"?head:across(head))
    this.panel.querySelector("[data-bug-rays]").textContent =
      describeBug(bug,this.body,this.monitor,this.app.context.restep,this.side.value,this.ring.value)
    const {angle,right,forward} = position(row,t)
    const prepared = native.gallery?.prepared
    const material = this.app.context.restep
    const cross = material?.token ? "LOCK · "+material.prepared.pocket+" · zero issued" :
      material?.acquired ? "Filed TURN "+material.acquired.turn+" · "+material.acquired.pocket :
      material?.prepared ? "Prospective · "+material.prepared.pocket : "No material Cross"
    this.panel.querySelector("[data-material-cross]").textContent = cross
    this.output.textContent = [
      door.id + " · " + angle.toFixed(2) + "° clockwise",
      "Selected " + (selected ?? "none") + " · Door elected " + (native.door?.id ?? "none"),
      "Door preview · " + (prepared?.pocket ?? "none") + (native.token ? " · LOCK" : "")
    ].join("\n")
    this.range.setAttribute("aria-valuetext", t===0 ? "Regular" : t===1 ? "Survey" : this.range.value+"% toward survey")
    const {ground,shaft,first} = this.reference
    const collar = collarFrame(shaft,this.rows[0].door.registration.bearing)
    const [x,,z] = door.origin
    const r = Math.hypot(x-ground[0],z-ground[2])
    const diff = door.origin.map((v,i) => v - first[door.id][i])
    this.depth.hidden = t === 0
    this.depth.textContent = "Plan right, forward " + point([r*right,r*forward]) +
      " · Fixed Door A " + point(door.origin)
    this.source.textContent = [
      "PRETEND right, forward · " + point([r*right,r*forward]),
      "Regular " + row.regular + "° · survey " + row.survey.toFixed(6) + "° · A bearing " + row.bearing.toFixed(6) + "°",
      "Door A · " + point(door.origin), "First reference A · " + point(first[door.id]),
      "Door minus first A · " + point(diff) + " · length " + Math.hypot(...diff).toFixed(9),
      "Seat A · " + point(things.get("seat").origin), "Eye A · " + point(this.monitor.eye),
      "Monitor W · " + point(this.monitor.center), "Pointer at near face · " + point(monitorPoint(this.monitor)),
      "Earlier TABLE bore · " + point(things.get("table").origin),
      "Held Collar · " + point(collar.center) + " · .04 PRETEND /01",
      ...collar.basis.map((axis,i) => "UVW"[i] + " · " + point(axis)),
      "Filed shaft in U,V,W · " + point(collar.local),
      "V face exit · " + point(collar.exit) + " · W face margin " + collar.wMargin.toFixed(9),
      "Wrist support and material PINNING unqualified.",door.source
    ].join("\n")
  }
}
