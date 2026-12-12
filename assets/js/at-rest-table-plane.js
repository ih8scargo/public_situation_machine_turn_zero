import paper from "paper/dist/paper-core"
import {Plane, Raycaster, Vector2, Vector3} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"

const vector = point => new Vector3(...point)
const amber = 0xe7c783
const blue = 0x83dfd3

export class AtRestTablePlane {
  constructor(appliance, panel) {
    this.app = appliance
    this.panel = panel
    this.surface = panel.querySelector("[data-paper-surface]")
    this.status = panel.querySelector("output")
    this.buttons = panel.querySelector("[data-table-vertices]")
    appliance.listen(panel, "toggle", () => panel.open ? this.open() : this.release())
    appliance.listen(this.buttons, "click", event => {
      const key = event.target.closest("[data-table-vertex]")?.dataset.tableVertex
      if (key !== undefined && this.reading) this.elect(Number(key))
    })
    appliance.listen(panel.querySelector("[data-table-return]"), "click", () => {
      this.release()
      this.panel.open = false
      this.panel.querySelector("summary").focus()
    })
    appliance.listen(panel, "keydown", event => {
      if (event.key !== "Escape") return
      event.preventDefault()
      this.release()
      this.panel.open = false
      this.panel.querySelector("summary").focus()
    })
  }

  synchronize(id) {
    this.release()
    this.panel.open = false
    this.panel.hidden = id !== "table"
  }

  request(action, payload, callback) {
    const context = this.app.context
    this.app.sendPreference("at-rest-sensory", {
      action, source: context.selected.source, revision: this.app.root.dataset.build, ...payload
    }, result => {
      if (this.app.context === context && this.panel.open) callback(result)
    })
  }

  open() {
    if (this.app.selected !== "table" || this.reading || !this.app.scene) return
    const request = this.pending = Symbol()
    this.request("table", {}, ({reading, refusal}) => {
      if (this.pending !== request) return
      if (refusal) {
        this.status.textContent = refusal
        return
      }
      const canvas = document.createElement("canvas")
      canvas.id = "at-rest-paper-table-canvas"
      canvas.width = 360
      canvas.height = 228
      canvas.setAttribute("aria-label","Signed Table vertices and prospective lift")
      this.surface.replaceChildren(canvas)
      this.canvas = canvas
      this.events = new AbortController()
      canvas.addEventListener("pointerup", event => this.pickPaper(event), {signal:this.events.signal})
      this.scope = new paper.PaperScope()
      this.scope.setup(canvas)
      this.reading = reading
      this.layout = new ResizeObserver(() => this.paint())
      this.layout.observe(this.canvas)
      const prior = this.app.model.view
      this.prior = {...prior, center: prior.center.clone()}
      const frame = reading.table
      const origin = vector(frame.origin)
      const eye = origin.clone().addScaledVector(vector(frame.basis[2]), 6)
        .addScaledVector(vector(frame.basis[0]), 1.7)
      this.app.viewFrom(eye.toArray(), origin.toArray())
      this.buttons.hidden = false
      this.status.textContent = "Signed Table · Elect a vertex in Paper or Three."
      this.paint()
      this.draw()
    })
  }

  paint() {
    if (!this.reading || !this.canvas.clientWidth) return
    const {scope} = this
    scope.activate()
    const width = this.canvas.clientWidth
    const height = this.canvas.clientHeight
    scope.view.viewSize = new scope.Size(width, height)
    scope.project.clear()
    const table = this.reading.table
    const span = Math.max(...table.points.flatMap(([u,v]) => [Math.abs(u),Math.abs(v)]))
    this.scale = Math.min(width,height) / (2 * (span + .45))
    const position = ([u,v]) => new scope.Point(width / 2 + u * this.scale, height / 2 - v * this.scale)
    this.contour = new scope.Path({segments:table.points.map(position),closed:true,strokeColor:"#e7c783",strokeWidth:2})
    new scope.Path({segments:table.middleTrace.map(position),strokeColor:"#83dfd3",dashArray:[4,4]})
    for (const [index, entry] of this.contour.segments.entries()) {
      new scope.Path.Circle({center:entry.point,radius:index === this.vertex ? 7 : 4,
        fillColor:index === this.vertex ? "#83dfd3" : "#e7c783"})
    }
    if (this.lifted) new scope.Path({segments:[this.lifted.original,this.lifted.towardLocal].map(position),
      strokeColor:"#eeac82",strokeWidth:2})
    this.panel.dataset.paper = "ready"
    this.panel.dataset.points = JSON.stringify(this.contour.segments.map(s => [s.point.x,s.point.y]))
    this.panel.dataset.table = table.id
    scope.view.update()
  }

  draw() {
    this.clearDrawing()
    const native = this.reading.native
    const contours = [stroke(native, amber, {closed:true})]
    for (const [index,point] of native.entries()) contours.push(marker(point, index === this.vertex ? blue : amber, .047))
    if (this.lifted) contours.push(stroke([native[this.lifted.point],this.lifted.towardNative],blue))
    this.drawing = contours
    this.app.scene.add(...contours)
    this.app.invalidate()
  }

  elect(index) {
    this.vertex = index
    this.lifted = null
    this.panel.dataset.elected = String(index)
    this.status.textContent = "Signed vertex " + (index + 1) + " · Elect a zero-depth destination."
    for (const button of this.buttons.querySelectorAll("[data-table-vertex]"))
      button.setAttribute("aria-pressed",String(Number(button.dataset.tableVertex) === index))
    this.paint()
    this.draw()
  }

  pickPaper(event) {
    if (!this.reading || !this.contour) return
    const {scope} = this
    const bounds = this.canvas.getBoundingClientRect()
    const width = scope.view.viewSize.width
    const height = scope.view.viewSize.height
    const point = new scope.Point((event.clientX-bounds.left) * width/bounds.width,
      (event.clientY-bounds.top) * height/bounds.height)
    const hit = this.contour.hitTest(point,{segments:true,stroke:false,tolerance:14})
    if (hit?.type === "segment") this.elect(hit.segment.index)
    else if (this.vertex !== undefined) this.lift((point.x-width/2)/this.scale,(height/2-point.y)/this.scale)
  }

  pickThree(event) {
    if (!this.reading || !this.app.camera) return false
    const bounds = this.app.canvas.getBoundingClientRect()
    const known = this.reading.native.map(point => vector(point).project(this.app.camera))
    const x = (event.clientX-bounds.left)/bounds.width
    const y = (event.clientY-bounds.top)/bounds.height
    const index = known.findIndex(point => point.z >= -1 && point.z <= 1 &&
      Math.hypot((x - (point.x+1)/2)*bounds.width,(y - (1-point.y)/2)*bounds.height) < 14)
    if (index >= 0) {
      this.elect(index)
      return true
    }
    if (this.vertex === undefined) return false
    const {origin,basis} = this.reading.table
    const ray = new Raycaster()
    ray.setFromCamera(new Vector2(2*x-1,1-2*y),this.app.camera)
    const plane = new Plane().setFromNormalAndCoplanarPoint(vector(basis[2]),vector(origin))
    const point = ray.ray.intersectPlane(plane,new Vector3())
    if (!point) return false
    const relative = point.sub(vector(origin))
    this.lift(relative.dot(vector(basis[0])),relative.dot(vector(basis[1])))
    return true
  }

  lift(x,y) {
    const point = this.vertex
    const token = this.reading.token
    this.request("lift", {token, point:String(point), x,y,depth:0}, ({reading,refusal}) => {
      if (this.reading?.token !== token || this.vertex !== point) return
      if (refusal) {
        this.status.textContent = refusal
        return
      }
      this.lifted = reading
      this.panel.dataset.lift = JSON.stringify(reading)
      this.status.textContent = "Zero-depth lift · " + reading.refusal
      this.paint()
      this.draw()
    })
  }

  clearDrawing() {
    if (!this.drawing) return
    for (const part of this.drawing) {
      part.removeFromParent()
      discard(part)
    }
    this.drawing = null
  }

  release() {
    this.pending = null
    this.layout?.disconnect()
    this.layout = null
    if (!this.reading) return
    this.clearDrawing()
    this.events?.abort()
    this.scope?.remove()
    this.scope = this.canvas = null
    this.surface.replaceChildren()
    this.reading = this.lifted = this.vertex = undefined
    this.app.model.view = this.prior
    this.app.invalidate()
    this.buttons.hidden = true
    this.status.textContent = "Returned to the entering Table Regard."
    for (const key of ["paper","elected","lift","points","table"]) delete this.panel.dataset[key]
    for (const button of this.buttons.querySelectorAll("[data-table-vertex]"))
      button.setAttribute("aria-pressed","false")
  }

  destroy() {
    this.release()
  }
}
