import {
  centeredFourteenthPoint,
  composeFourteenthGeometry,
  examineFourteenthCornerCard,
} from "../../../docs/architecture/inspectioning/one-working-machine/fourteenth-geometry.mjs"
import {fountainGaugeGeometry} from "../../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs"
import {fourteenthAccount} from "../../../docs/architecture/inspectioning/one-working-machine/fourteenth-relationings.mjs"
import {composeFifteenthTheatre} from "../../../docs/architecture/inspectioning/one-working-machine/fifteenth-theatre.mjs"
import {fifteenthOffices} from "./fifteenth-appliance"
import {sixteenthOffices} from "./sixteenth-offices"
import {sixteenthObservationing} from "./sixteenth-observationing"
import {seventeenthRegarding} from "./seventeenth-regarding"
import {seventeenthBRegarding} from "./seventeenth-b-regarding"

const repository = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
const sourceRevision = "0c60b2060dbafde7f9c3eb10f46922f3256a1902"
const svgNS = "http://www.w3.org/2000/svg"
const size = 600
const center = size / 2
const half = 243
const radius = half * .9
const theatre = composeFifteenthTheatre(composeFourteenthGeometry().theatre)
const rooms = theatre.doors
const radians = degrees => degrees * Math.PI / 180
const screen = ([x, y]) => [center + x * 68, center + y * 68]
const points = samples => samples.map(point => point.map(value => Number(value.toFixed(3))).join(",")).join(" ")
const adjacentRoom = (index, step) => (index + step + rooms.length) % rooms.length
const swipeStep = (dx, dy) => Math.abs(dx) >= 8 && Math.abs(dx) > Math.abs(dy) ? -Math.sign(dx) : 0

const story = [
  {
    id: "quiet",
    label: "THIS ONE SOME SUCH QUIET ALCOVE",
    office: "The Machine has prepared a place for the Human to rest.",
    lines: [
      "THE GENERAL OFFICES OF THE APPLIANCE HERE STAND PROVISIONING THIS ONE SOME QUIET ALCOVE FOR THIS ONE CONSTITUTIONING HUMAN.",
      "HERE YOU MAY SIT WITHIN RESTFULLYINGINGLYMENT.",
      "WHEN YOU ARE READY, YOU MAY PRESS UN-FOLD TO STAND WITHIN THE SITTINGING-IN ROOM.",
    ],
    source: `${repository}${sourceRevision}/giraffe/video-one/GIRAFFE-VIDEO-ONE.md#L2330-L2375`,
    thing: "seat",
  },
  {
    id: "sitting",
    label: "THE SITTINGING-IN ROOM",
    office: "At the Traversaling Seat, the Human sits WITH their Situationing FROM HERE.",
    lines: ["WHAT ARE YOU SITTING WITH WITHIN YOUR SITUATIONING FROM HERE?"],
    source: `${repository}${sourceRevision}/giraffe/video-one/GIRAFFE-VIDEO-ONE.md#L2824-L2875`,
    thing: "seat",
  },
  {
    id: "chapel",
    label: "This One Little Weddinginging Chapelling by the Sea.",
    office: "The curved approach carries this historic Noticing-Menting.",
    lines: ["An installed Stationing for this historical notice is not yet registered."],
    source: `${repository}${sourceRevision}/giraffe/video-one/GIRAFFE-VIDEO-ONE.md#L840-L879`,
  },
  {
    id: "parking",
    label: "FOR FREE PUBLIC PARKINGING LANDINGING STANDINGING.",
    office: "BEFORE BEFORE BEFORE precedes the parking arrival of the Terrestrial Computers.",
    lines: ["An installed Stationing for this historical notice is not yet registered."],
    source: `${repository}${sourceRevision}/giraffe/video-one/GIRAFFE-VIDEO-ONE.md#L473-L499`,
  },
  {
    id: "tunnel",
    label: "THIS ONE TRULY BORINGINGING PUFFINGINGING TUNNELING THING",
    office: "Horn Honking affords the prepared PUFFING toward Standing WITHIN.",
    thing: "tube",
  },
]

function svg(name, attributes = {}, children = []) {
  const node = document.createElementNS(svgNS, name)
  for (const [key, value] of Object.entries(attributes)) node.setAttribute(key, value)
  node.append(...children)
  return node
}

function element(name, attributes = {}, text = "") {
  const node = document.createElement(name)
  for (const [key, value] of Object.entries(attributes)) node.setAttribute(key, value)
  node.textContent = text
  return node
}

function label(x, y, text, cls = "fourteenth-label") {
  return svg("text", {x, y, class: cls}, [document.createTextNode(text)])
}

function button(action, text, attributes = {}) {
  return element("button", {
    type: "button",
    id: `fourteenth-${action}`,
    "data-fourteenth-action": action,
    ...attributes,
  }, text)
}

const dot = (a, b) => a.reduce((sum, value, index) => sum + value * b[index], 0)
const walls = theatre.doors.map((door, index) => ({
  room: door,
  left: theatre.flooring[(index + rooms.length - 1) % rooms.length],
  right: theatre.flooring[index],
  corners: door.corners,
}))

function visiblePolygon(vertices) {
  const admitted = []
  for (let index = 0; index < vertices.length; index++) {
    const last = vertices[(index + vertices.length - 1) % vertices.length]
    const here = vertices[index]
    const delta = here[2] - last[2]
    if ((here[2] > .12) !== (last[2] > .12)) {
      admitted.push(last.map((value, axis) => value + (.12 - last[2]) * (here[axis] - value) / delta))
    }
    if (here[2] > .12) admitted.push(here)
  }
  return admitted.map(([x, y, z]) => [center + 310 * x / z, center - 310 * y / z])
}

function bearings(azimuth) {
  return {
    forward: [Math.sin(azimuth), Math.cos(azimuth)],
    right: [Math.cos(azimuth), -Math.sin(azimuth)],
  }
}

function roomProjection(azimuth) {
  const view = bearings(azimuth)
  const origin = rooms[0].origin
  const cameraPoint = ([x, y, z], elevation = 0) => {
    const horizontal = [x - origin[0], z - origin[2]]
    return [dot(horizontal, view.right), y - origin[1] - 1.63 + elevation, dot(horizontal, view.forward)]
  }
  const frame = (left, right, top) => visiblePolygon([
    cameraPoint(left), cameraPoint(right), cameraPoint(right,top), cameraPoint(left,top),
  ])
  return walls.map(wall => {
    const closer = frame(wall.left, wall.right, 3.05)
    const jamb = visiblePolygon(wall.corners.map(point => cameraPoint(point)))
    return {
      source: wall.room,
      wall: closer,
      door: jamb,
      floor: visiblePolygon([
        cameraPoint(wall.left, 0), cameraPoint(wall.right, 0), [0, -1.63, .14],
      ]),
    }
  }).filter(candidate => candidate.wall.length)
}

function normalizeCardPoint(path, quadrant) {
  return path.map(([x,y]) => {
    const sx = quadrant.includes("W") ? -x : x
    const sy = quadrant.includes("N") ? -y : y
    return [center + sx * half / 2, center + sy * half / 2]
  })
}

export function cardIsClear(path) {
  return examineFourteenthCornerCard(path).ok
}

function needle(svgRoot, path, id, cls, map) {
  if (!path?.length) return
  svgRoot.append(svg("polyline", {
    id, class: cls, points: points(path.map(map)),
    "data-world": JSON.stringify(path),
  }))
}

function lowerRibbon(svgRoot, geometry) {
  const seam = geometry.paths.find(record => record.type === "seam");
  const [from, toward] = seam.paths[0];
  const halfSpan = radius * 0.38;
  const samples = Array.from({length: 13}, (_, index) => {
    const worldX = from[0] + (toward[0] - from[0]) * index / 12;
    const u = 2 * (worldX - from[0]) / (toward[0] - from[0]) - 1;
    return [center + halfSpan * u, center + radius * (0.81 + 0.06 * (1 - u * u))];
  });
  const returnEdge = samples.map(([x, y]) => [x, y + radius * 0.035]).reverse();
  svgRoot.append(svg("polygon", {
    id: "fourteenth-ribbon-seam",
    class: "fourteenth-ribbon-seam",
    points: points([...samples, ...returnEdge]),
    "data-world": JSON.stringify([from, toward]),
    "data-source": seam.id,
    "aria-label": "The directed FOUR Ribbon SEAM in the lower inner aperture",
    role: "img",
  }));
}

function parseFountain() {
  const panel = document.getElementById("machine-fountain")
  return panel?.dataset.fountainReading ? JSON.parse(panel.dataset.fountainReading) : {}
}

function parseMaterial() {
  const panel = document.getElementById("machine-material-state")
  return panel?.dataset.state ? JSON.parse(panel.dataset.state) : {}
}

export const FourteenthMachine = {
  ...fifteenthOffices,
  ...sixteenthOffices,
  ...sixteenthObservationing,
  ...seventeenthRegarding,
  ...seventeenthBRegarding,

  mounted() {
    this.app = this.el.closest("#human-machine")
    this.root = this.el.querySelector("#fourteenth-opening")
    this.scene = this.el.querySelector("#fourteenth-aperture")
    this.actions = this.el.querySelector("#fourteenth-affordments")
    this.readback = this.el.querySelector("#fourteenth-readback")
    this.notice = this.el.querySelector("#fourteenth-announcement")
    const live = this.app.querySelector("#machine-viewer")
    this.snapshot = JSON.parse(live.dataset.snapshot)
    this.centers = JSON.parse(live.dataset.geometryRegister || "null")?.measures
    this.role = live.dataset.regard
    this.pose = {phase:"rest", room:null}
    this.regardingDoor = 0
    this.azimuth = radians(rooms[this.regardingDoor].angle)
    this.cob = [432, 343]
    this.gaugeAddress = 12
    this.currentWedge = null
    this.reading = null
    const accounting = fourteenthAccount(this.snapshot.things)
    this.stations = new Map(accounting.things.map(thing => [thing.thing, thing]))
    this.prepareFifteenth()
    this.prepareSixteenth()
    this.prepareObservationing()
    this.prepareSeventeenth()
    this.prepareSeventeenthB()
    this.click = event => {
      if (this.suppressPointerClick && event.detail !== 0) {
        this.suppressPointerClick = false
        event.preventDefault()
        return
      }
      this.use(event.target.closest("[data-fourteenth-action]")?.dataset)
    }
    this.key = event => this.keys(event)
    this.down = event => this.hold(event)
    this.move = event => this.drag(event)
    this.up = event => this.release(event)
    this.cancel = event => this.cancelDrag(event.pointerId)
    this.el.addEventListener("click", this.click)
    this.el.addEventListener("keydown", this.key)
    this.root.addEventListener("pointerdown", this.down)
    this.root.addEventListener("pointermove", this.move)
    this.root.addEventListener("pointerup", this.up)
    this.root.addEventListener("pointercancel", this.cancel)
    this.fountainObserver = new MutationObserver(() => this.paint())
    const ground = document.getElementById("machine-fountain")
    if (ground) this.fountainObserver.observe(ground, {attributes:true, attributeFilter: ["data-fountain-reading"]})
    const material = document.getElementById("machine-material-state")
    this.materialObserver = new MutationObserver(() => {
      this.role = material.dataset.regard
      this.paint()
    })
    if (material) this.materialObserver.observe(material, {attributes:true, attributeFilter: ["data-state","data-regard"]})
    this.paint()
    this.sync("read")
  },

  reconnected() {
    this.pending = false
    this.fifteenthPending = false
    this.sync("read")
    if (this.rehearsal) this.requestContraption("read")
  },

  destroyed() {
    this.closeRibbonPair()
    this.fountainObserver.disconnect()
    this.materialObserver.disconnect()
    this.el.removeEventListener("click", this.click)
    this.el.removeEventListener("keydown", this.key)
    this.root.removeEventListener("pointerdown", this.down)
    this.root.removeEventListener("pointermove", this.move)
    this.root.removeEventListener("pointerup", this.up)
    this.root.removeEventListener("pointercancel", this.cancel)
  },

  sync(action, room, focus) {
    if (this.pending) return
    this.pending = true
    this.pushEvent("fourteenth_pose", {action, room}, reply => {
      this.pending = false
      if (!reply?.ok) {
        this.notice.textContent = "This operationing does not follow the current Standing."
        return
      }
      this.pose = reply.pose
      this.notice.textContent = this.announcement()
      this.paint()
      if (focus) this.el.querySelector(`#fourteenth-${focus}`)?.focus({preventScroll:true})
    })
  },

  announcement() {
    switch (this.pose.phase) {
      case "pulled": return "The Toy Box stands open. HERE is available."
      case "within": return this.galleryAnnouncement()
      case "rooming": return `${this.pose.room} is selected through its WEDGING.`
      case "pocketing": return `The Pocketing through ${this.pose.room} is available FOR prospective Regarding.`
      default: return "The Machine stands AT REST in NINTH."
    }
  },

  galleryAnnouncement() {
    return this.regardingDoor === 0
      ? "Standing FROM WITHIN, regarding Door ONE of FLOORING ZERO."
      : `Standing FROM WITHIN, regarding Gallery Door ${rooms[this.regardingDoor].id.slice(-2)}.`
  },

  regardAdjacentDoor(step, focus = false) {
    this.regardingDoor = adjacentRoom(this.regardingDoor, step)
    const room = rooms[this.regardingDoor]
    this.azimuth = radians(room.angle)
    this.notice.textContent = this.galleryAnnouncement()
    this.draw()
    if (focus) this.scene.querySelector(`[data-room="${room.id}"]`)?.focus({preventScroll: true})
  },

  galleryVisible() {
    return this.pose.phase === "within" && !this.diorama && !this.rehearsal
      && !this.isSeventeenthBVisible() && !this.isSeventeenthVisible()
      && !this.sixteenthIsVisible?.() && this.reading?.kind !== "observationing"
  },

  reader(kind, subject = null, focus = true) {
    const hadToyBox = this.toyIsVisible()
    const office = subject => ["working-cards","working-card","working-accounts","exterior-stand"].includes(subject)
    const hadOffice = office(this.reading?.kind)
    this.reading = this.reading?.kind === kind && this.reading.subject === subject
      ? null : {kind, subject}
    if (hadToyBox || this.toyIsVisible() || hadOffice || office(kind)) this.draw()
    this.refreshReader()
    if (focus && this.reading) this.readback.querySelector("h2")?.focus({preventScroll:true})
  },

  use(action) {
    if (!action) return
    if (this.useSeventeenthBAction(action) || this.useSeventeenthAction(action) || this.useObservationingAction(action) || this.useSixteenthAction(action)) return
    switch (action.fourteenthAction) {
      case "pull": this.sync("pull", null, "puff"); break
      case "puff": this.sync("puff", null, "cob"); break
      case "door": this.sync("select", action.room, "poof"); break
      case "return-theatre": this.sync("return", null, "cob"); break
      case "leave-diorama": this.regardDiorama(false); break
      case "diorama-rail": {
        const selected = this.app.querySelector("#conjoint-scene")?.dataset.selected
        if (this.stations.has(selected)) this.reader("station", selected)
        else this.reader("rail")
        break
      }
      case "pan": this.reader("pan"); break
      case "gauge-step":
        this.gaugeAddress = Math.max(0, Math.min(24, this.gaugeAddress + Number(action.step)))
        if (this.rehearsal) this.draw()
        this.refreshReader()
        this.readback.querySelector(`[data-fourteenth-action="gauge-step"][data-step="${action.step}"]`)?.focus({preventScroll:true})
        break
      case "diorama": this.regardDiorama(true); break
      case "poof": this.sync("poof", this.pose.room, this.pose.room === "ROOMING/01" ? "fashion" : "return-theatre"); break
      case "silent-return": this.reader(this.reading?.kind, this.reading?.subject, false); break
      case "toybox": this.openToyBox(); break
      case "toy-station": this.selectToy(action.office, action.address); break
      case "contraption-camera": this.regardContraption(); break
      case "contraption": this.requestContraption("start"); break
      case "contraption-step": this.requestContraption(action.step); break
      case "alcove": this.reader("story", "quiet"); break
      case "sitting": this.reader("story", "sitting"); break
      case "historical-card": this.reader("story", action.notice); break
      case "cob":
        if (this.reading?.kind === "working-cards") {
          this.notice.textContent = "Take hold of the COB toward a signed Exterior Stand, or elect the Stand directly."
        } else this.reader("question")
        break
      case "rail": this.reader("rail"); break
      case "ground": this.openOffice("fountain"); break
      case "station": this.reader("station", action.station); break
      case "station-diorama": this.regardDiorama(true, action.station); break
      case "read-material": this.openOffice("story"); break
      case "fashion":
        this.root.dispatchEvent(new CustomEvent("machine:stage-native-thing", {
          bubbles:true, detail:{thing:"seat"},
        }))
        break
    }
  },

  openOffice(office) {
    this.root.dispatchEvent(new CustomEvent("machine:open-native-office", {
      bubbles:true, detail:{office, room: office === "fountain"},
    }))
  },

  regardDiorama(elected, station) {
    this.diorama = elected
    this.app.dataset.fourteenthDiorama = String(elected)
    this.paint()
    if (elected) {
      const target = this.app.querySelector("#machine-viewer")
      const geometry = this.geometry
      target.dispatchEvent(new CustomEvent("machine:composed-regarding", {detail:geometry}))
      if (station) target.dispatchEvent(new CustomEvent("machine:regard-station", {detail:station}))
      target.scrollIntoView({block:"nearest"})
    }
  },

  keys(event) {
    if (event.key === "Enter" || event.key === " ") {
      if (event.target.matches(".fourteenth-door,.fifteenth-disc,.sixteenth-route-station,.sixteenth-stand-pick,.seventeenth-pick")) {
        event.preventDefault()
        this.use(event.target.dataset)
      }
      return
    }
    if (event.key === "Escape") {
      if (this.diorama) this.regardDiorama(false)
      else if (this.rehearsal) this.requestContraption("return")
      else if (this.isSeventeenthBVisible()) this.use({fourteenthAction:"seventeenth-b-return"})
      else if (this.isSeventeenthVisible()) this.use({fourteenthAction:"seventeenth-return"})
      else if (this.reading?.kind === "observationing") this.returnObservationing()
      else if (this.sixteenthIsVisible?.()) this.use({fourteenthAction:"working-return"})
      else if (this.reading) this.reader(this.reading.kind, this.reading.subject, false)
      return
    }
    if (!this.galleryVisible() || event.target.closest("input,select,textarea")) return
    if (event.key === "ArrowLeft" || event.key === "ArrowRight") {
      event.preventDefault()
      this.regardAdjacentDoor(event.key === "ArrowLeft" ? 1 : -1,
        Boolean(event.target.closest(".fourteenth-door")))
    }
  },

  hold(event) {
    if (!event.isPrimary) return
    this.suppressPointerClick = false
    if (this.rehearsal || this.isSeventeenthBVisible() || this.isSeventeenthVisible() || this.reading?.kind === "observationing") return
    if (event.button !== 0 || event.target.closest("button:not(#fourteenth-cob, #fourteenth-pull), input")) return
    const target = event.target.closest("[data-fourteenth-action]")?.dataset
    const opening = this.root.getBoundingClientRect()
    const grip = event.target.closest("#fourteenth-cob")
    this.dragging = {
      pointer:event.pointerId, x:event.clientX, y:event.clientY,
      azimuth:this.azimuth, grip, origin:this.cob.slice(),
      action:target?.fourteenthAction, room:target?.room, size:opening.width,
      gallery:this.galleryVisible() && !grip && this.scene.contains(event.target),
    }
    if (grip) this.el.dataset.gripping = "true"
  },

  drag(event) {
    const state = this.dragging
    if (!state || state.pointer !== event.pointerId) return
    if (!state.moved && Math.hypot(event.clientX - state.x, event.clientY - state.y) < 8) return
    state.moved = true
    if (!this.root.hasPointerCapture(event.pointerId)) this.root.setPointerCapture(event.pointerId)
    const dx = event.clientX - state.x
    const dy = event.clientY - state.y
    if (state.gallery) {
      const step = swipeStep(dx, dy)
      const target = radians(rooms[adjacentRoom(this.regardingDoor, step)].angle)
      // Interpolate along the short signed interval, including across the angle wrap.
      const difference = target - state.azimuth
      const interval = Math.atan2(Math.sin(difference), Math.cos(difference))
      this.azimuth = state.azimuth + interval * Math.min(1, Math.abs(dx) / (state.size / 8))
    }
    if (state.grip) {
      const start = state.origin
      this.cob = [
        Math.max(55,Math.min(545,start[0] + dx * size / state.size)),
        Math.max(55,Math.min(545,start[1] + dy * size / state.size)),
      ]
      this.paintCob()
    }
    if (state.gallery) this.draw()
  },

  release(event) {
    const state = this.dragging
    if (!state || state.pointer !== event.pointerId) return
    this.dragging = null
    this.el.dataset.gripping = "false"
    if (this.root.hasPointerCapture(event.pointerId)) this.root.releasePointerCapture(event.pointerId)
    if (!state.moved) {
      // A touch can end on the Door after a swipe without producing a browser click.
      const tappedDoor = state.gallery && event.pointerType === "touch" && state.action === "door"
        && event.target.closest(".fourteenth-door")
      if (tappedDoor && tappedDoor.dataset.room === state.room) {
        this.suppressPointerClick = true
        this.use(tappedDoor.dataset)
      }
      return
    }
    this.suppressPointerClick = true
    if (state.gallery) {
      const step = swipeStep(event.clientX - state.x, event.clientY - state.y)
      if (step) this.regardAdjacentDoor(step)
      else {
        this.azimuth = state.azimuth
        this.draw()
      }
    } else if (state.grip) {
      if (this.releaseSixteenthAt?.(this.cob) || this.releaseToyAt(this.cob)) {
        this.paintCob()
        return
      }
      if (this.pose.phase === "within" && this.selectDoorAt(event.clientX, event.clientY)) return
      const [x,y] = this.cob.map(value => value - center)
      if (Math.hypot(x,y) >= radius && Math.abs(x) > half/2 && Math.abs(y) > half/2) {
        const quadrant = `${y < 0 ? "N" : "S"}${x < 0 ? "W" : "E"}`
        this.currentWedge = quadrant
        if (quadrant === "NE") this.regardDiorama(true)
        if (quadrant === "NW") this.reader("story", "quiet")
        if (quadrant === "SW" && this.pose.phase !== "rest") this.openOffice("fountain")
        if (quadrant === "SE") this.reader("rail")
      } else this.cob = state.origin
      this.paintCob()
    } else if (this.pose.phase === "rest" && state.action === "pull" && event.clientY - state.y > 24) {
      this.sync("pull", null, "puff")
    } else if (this.pose.phase === "pulled" && state.action === "ground" && event.clientY - state.y > 24) {
      this.openOffice("fountain")
    }
  },

  selectDoorAt(x, y) {
    const transform = this.scene.getScreenCTM()
    if (!transform) return false
    const local = new DOMPoint(x, y).matrixTransform(transform.inverse())
    if (Math.hypot(local.x - center, local.y - center) > radius) return false
    const matching = [...this.scene.querySelectorAll(".fourteenth-door")].find(door =>
      door.querySelector("polygon").isPointInFill(local))
    if (!matching) return false
    this.sync("select", matching.dataset.room, "poof")
    return true
  },

  cancelDrag(pointer) {
    if (this.dragging?.pointer === pointer) {
      const {gallery} = this.dragging
      this.azimuth = this.dragging.azimuth
      this.cob = this.dragging.origin
      this.dragging = null
      this.el.dataset.gripping = "false"
      this.paintCob()
      if (gallery) this.draw()
    }
  },

  paint() {
    this.el.dataset.phase = this.pose.phase
    this.el.dataset.room = this.pose.room || ""
    this.root.hidden = Boolean(this.diorama)
    this.draw()
    this.refreshActions()
    this.refreshReader()
  },

  draw() {
    const active = this.pose.phase
    const title = this.rehearsal ? "RE-STEPPING AND MAY BE RE-STOMPING CONTRAPTION"
      : this.isSeventeenthBVisible() ? "Reciprocal Regarding of the registered Machine AT REST"
      : this.isSeventeenthVisible() ? "Particular WEDGING and continuing Standing"
      : this.reading?.kind === "observationing" ? "Observe the same Machine AT REST and in its elected posture"
      : active === "within" ? "Standing FROM WITHIN the octagonal Theatre comparison"
      : "Centered NINTH · XT TOWARD YT"
    const titleNode = svg("title", {id:"fourteenth-aperture-title"}, [document.createTextNode(title)])
    this.scene.replaceChildren(titleNode)
    this.scene.dataset.azimuth = (this.azimuth * 180 / Math.PI).toFixed(6)
    this.scene.dataset.sourceRevision = this.snapshot.revision
    this.scene.append(svg("defs", {}, [
      svg("clipPath", {id:"fourteenth-circle"}, [svg("circle", {cx:center, cy:center, r:radius})]),
    ]))
    const canvas = svg("g", {class:"fourteenth-canvas"})
    canvas.append(svg("rect", {x:center-half, y:center-half, width:half*2, height:half*2, class:"fourteenth-square"}))
    canvas.append(svg("circle", {cx:center, cy:center, r:radius, class:"fourteenth-circle"}))
    const inside = svg("g", {"clip-path":"url(#fourteenth-circle)"})
    if (this.rehearsal) {
      this.drawContraption(inside)
    } else {
      if (active === "within") {
        this.geometry = composeFourteenthGeometry({phase:"within",snapshot:this.snapshot})
        this.drawRooms(inside)
      } else this.drawFourteenth(inside)
      lowerRibbon(inside, this.geometry)
    }
    canvas.append(inside)
    canvas.append(svg("circle",{cx:center,cy:center,r:radius, class:"fourteenth-rim"}))
    this.drawWedges(canvas)
    this.drawToyBox(canvas)
    this.drawSixteenthOffice(canvas)
    this.drawObservationing(canvas)
    this.drawSeventeenth(canvas)
    this.drawSeventeenthB(canvas)
    this.scene.append(canvas)
  },

  drawFourteenth(layer) {
    const selected = this.pose.room && rooms.find(room => room.id === this.pose.room)
    const phase = {rooming:"selected",pocketing:"selected"}[this.pose.phase] || this.pose.phase
    const material = parseMaterial()
    const geometry = composeFourteenthGeometry({
      phase,
      selection:selected,
      snapshot:this.snapshot,
      appointment:material?.draft ?? null,
      standing:material?.standing ?? null,
    })
    const map = point => screen(centeredFourteenthPoint(point, geometry.here))
    this.geometry = geometry
    const face = geometry.here.receivingFace
    const broad = [...face.corners, face.corners[0]]
    needle(layer, broad, "fourteenth-here-face", "fourteenth-here-face", map)
    if (this.pose.phase === "pulled") {
      const figure = layer.querySelector("#fourteenth-here-face")
      figure.setAttribute("data-fourteenth-action", "ground")
      figure.setAttribute("style", "touch-action:none")
    }
    needle(layer, face.diagonal, "fourteenth-xt-yt", "fourteenth-axis", map)
    const [top, bottom] = face.diagonal.map(map)
    layer.append(label(top[0], top[1] + 20, "XT"), label(bottom[0], bottom[1] - 12, "YT"))
    for (const record of geometry.paths ?? []) {
      if (this.pose.phase === "rest" && !["transverse", "seam"].includes(record.type)
          && record.id !== geometry.barring.hereFace.id) continue
      if (record.type === "native" || record.type === "door" || record.type === "seam") continue
      if (record.id === face.id) continue
      const type = record.type || "inherited"
      for (let index=0; index<record.paths.length; index++) {
        needle(layer, record.paths[index], `fourteenth-geometry-${record.id}-${index}`,
          "fourteenth-geometry " + type, map)
      }
    }
    const bar = geometry.barring.hereFace
    const [first, last] = bar.inscription.map(map)
    const x = (first[0] + last[0]) / 2
    const y = (first[1] + last[1]) / 2
    const bearing = Math.atan2(last[1] - first[1], last[0] - first[0]) * 180 / Math.PI
    layer.append(svg("text", {
      id: "fourteenth-barring-here",
      class: "fourteenth-barring-here",
      x, y, transform: `rotate(${bearing} ${x} ${y})`,
      "data-world": JSON.stringify(bar.inscription),
      "data-source": bar.id,
    }, [document.createTextNode(bar.text)]))
    if (this.pose.room) {
      if (this.centers?.cross?.corners) {
        const {id, corners} = this.centers.cross
        needle(layer,[...corners,corners[0]],"fourteenth-two-cross","fourteenth-geometry fourteenth-two-cross",map)
        layer.querySelector("#fourteenth-two-cross").setAttribute("data-office",id)
      }
      const here = this.pose.room.replace("/", " ")
      layer.append(label(center, 128, here, "fourteenth-room-label"))
    } else if (this.pose.phase === "pulled") {
      layer.append(label(center, 132, "HERE", "fourteenth-room-label"))
    }
  },

  drawRooms(layer) {
    const visible = roomProjection(this.azimuth)
    const regarded = rooms[this.regardingDoor]
    layer.setAttribute("data-regarding-door", regarded.id)
    if (this.regardingDoor === 0) layer.setAttribute("data-flooring-office", "flooring:0")
    for (const result of visible) {
      if (result.floor.length) layer.append(svg("polygon", {points:points(result.floor), class:"fourteenth-flooring"}))
    }
    for (const result of visible) {
      layer.append(svg("polygon", {points:points(result.wall), class:"fourteenth-wall"}))
      if (!result.door.length) continue
      const group = svg("g", {
        class:"fourteenth-door",
        role:"button", tabindex:"0",
        "aria-label":`Select Gallery Door ${result.source.id.slice(-2)}`,
        "aria-current":String(result.source.id === regarded.id),
        "data-fourteenth-action":"door", "data-room":result.source.id,
        "data-source-bearing":result.source.angle,
        "data-world":JSON.stringify(result.source.corners),
      })
      const x = result.door.reduce((sum, entry) => sum + entry[0], 0)/result.door.length
      const y = result.door.reduce((sum, entry) => sum + entry[1], 0)/result.door.length
      group.append(svg("polygon", {points:points(result.door)}), label(x, y, result.source.id.slice(-2)))
      layer.append(group)
    }
    layer.append(label(center, 211, this.regardingDoor === 0 ? "FLOORING ZERO" : "FROM WITHIN", "fourteenth-room-label"))
    layer.setAttribute("data-fifteenth-envelope", String(theatre.nativeCommonEnvelope))
    layer.setAttribute("data-inherited-conflicts",JSON.stringify(theatre.inheritedConflicts.map(row => row.id ?? row)))
  },

  drawWedges(canvas) {
    const carriers = [[1.36,1.36],[1.64,1.42],[1.7,1.70],[1.42,1.64]]
    if (!cardIsClear(carriers)) return
    for (const quadrant of ["NE","NW","SE","SW"]) {
      canvas.append(svg("polygon", {
        class:`fourteenth-rail-carrier${this.currentWedge === quadrant ? " active" : ""}`,
        points:points(normalizeCardPoint(carriers,quadrant)), "data-quadrant":quadrant,
      }))
    }
  },

  refreshActions() {
    const active = this.pose.phase
    const actions = []
    if (this.rehearsal || this.isSeventeenthBVisible() || this.isSeventeenthVisible() || this.observationWorking ||
        ["observationing","working-cards","working-card","working-accounts","exterior-stand"].includes(this.reading?.kind)) {
      if (this.reading?.kind === "working-cards") {
        actions.push(button("cob", "COB", {class:"fourteenth-cob", "aria-label":"Take hold of the COB toward a signed Exterior Stand"}))
      }
      this.actions.replaceChildren(...actions)
      this.paintCob()
      return
    }
    if (this.diorama) {
      actions.push(button("leave-diorama", "Return from Diorama"))
      actions.push(button("diorama-rail","Regard this Thing’s RAIL LINE"))
    }
    else {
      actions.push(button("alcove", "Quiet Alcove", {class:"on-rail nw"}))
      actions.push(button("diorama", "Regard the Diorama", {class:"on-rail ne"}))
      actions.push(button("rail", "RAIL LINE", {class:"on-rail se"}))
      if (active === "rest") {
        actions.push(button("pull", "PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE.", {class:"centered-action pull-tab"}))
      } else if (active === "pulled") {
        actions.push(button("puff", "PUFF UP", {class:"centered-action puff-up"}))
      } else if (active === "rooming") {
        actions.push(button("poof", "POOF toward the Pocketing", {class:"centered-action"}))
      } else if (active === "pocketing") {
        if (this.role !== "tf" && this.pose.room === "ROOMING/01")
          actions.push(button("fashion", "Fashion from the Traversaling Seat", {class:"centered-action"}))
        else if (this.role === "tf")
          actions.push(button("read-material", "Regard retained View B", {class:"centered-action"}))
      }
      if (this.role === "tf" && active === "rest") {
        const words = parseMaterial()?.standing ? "Regard retained View B" : "View B awaits View A"
        actions.push(button("read-material", words, {class:"reciprocal-ordinary"}))
      }
      if (["pocketing","rooming"].includes(active)) {
        actions.push(button("return-theatre", "Return to the Gallery Floor", {class:"return-theatre"}))
      }
      if (active !== "rest") {
        const folder = parseFountain()?.folder
        const source = folder ? `Groundward · ${folder.label}` : "Groundward · Folder office"
        actions.push(button("ground", source, {class:"on-rail sw"}))
      }
      actions.push(button("cob", "COB", {class:"fourteenth-cob", "aria-label":"Take hold of or question the COB"}))
    }
    if (this.diorama) {
      this.returnControl?.remove()
      this.returnControl = element("div", {class:"fourteenth-elected-actions"})
      this.returnControl.append(...actions)
      this.el.prepend(this.returnControl)
    } else {
      this.returnControl?.remove()
      this.returnControl = null
      this.actions.replaceChildren(...actions)
      this.paintCob()
    }
  },

  paintCob() {
    const cob = this.el.querySelector("#fourteenth-cob")
    if (!cob) return
    cob.style.left = `${this.cob[0] / 6}%`
    cob.style.top = `${this.cob[1] / 6}%`
  },

  refreshReader() {
    const reading = this.reading
    if (!reading) {
      this.readback.hidden = true
      this.readback.replaceChildren()
      return
    }
    this.readback.hidden = false
    const children = []
    const heading = title => children.push(element("h2", {tabindex:"-1"}, title))
    const notice = text => children.push(element("p", {}, text))
    const source = (href, text = "Exact source") => children.push(element("a", {href, target:"_blank", rel:"noopener"}, text))
    const builders = {heading,notice,source,button,element}
    if (this.seventeenthBReader(reading, children, builders) ||
        this.seventeenthReader(reading, children, builders) ||
        this.observationingReader(reading, children, builders) ||
        this.sixteenthReader(reading, children, builders)) {
      this.readback.replaceChildren(...children)
      return
    }
    if (this.fifteenthReader(reading, children, builders)) {
      if (reading.kind !== "contraption")
        children.push(button("silent-return", "Return to Regarding"))
      this.readback.replaceChildren(...children)
      return
    }
    if (reading.kind === "question") {
      heading("What is available FROM HERE?")
      notice(this.announcement())
      notice("THE COB IS THE CONSTITUTIONING HUMAN’S VERY OWN WORDS, TOGETHER WITH WHAT THE MACHINE FURNISHES FOR THOSE WORDS TO STAND UPON FROM HERE.")
      const current = parseMaterial()
      const whoseWords = this.role === "tf" ? current?.standing : current?.draft ?? current?.standing
      if (whoseWords?.term) notice(`Words held at ${whoseWords.term} · ${whoseWords.source}.`)
      if (this.currentWedge) notice(`The held Regard is toward the ${this.currentWedge} WEDGING.`)
      if (this.pose.room) notice(`HERE-HERE stands through ${this.pose.room}, its Gallery FLOORING and Groundward Relationing.`)
      children.push(button("rail", "Regard the applicable RAIL LINE Stationing"))
      if (this.pose.phase === "pocketing") {
        notice("The available opening is prospective. Table-center Fashioning awaits RE-STEP.")
        children.push(button("pan", "Regard the native Seat Pan refusal"))
      }
      children.push(button("sitting", "The Sittinging-In Room"))
    }
    if (reading.kind === "story") {
      const record = story.find(item => item.id === reading.subject)
      if (!record) return
      heading(record.label)
      notice(record.office)
      for (const line of record.lines || []) notice(line)
      if (record.source) source(record.source)
      if (record.thing) {
        children.push(button("station", "Regard its RAIL LINE", {"data-station":record.thing}))
      }
      if (record.id === "quiet") children.push(button("sitting", "UN-FOLD toward the Sittinging-In Room"))
    }
    if (reading.kind === "rail") {
      heading("RAIL LINE · Particular Stationings")
      children.push(button("toybox","Open the Toy Box of Affordmentings",{id:"fifteenth-open-toy-box"}))
      children.push(button("working-cards","Working-ABLE cards & Exterior Stands",{id:"sixteenth-open-working-cards"}))
      children.push(button("observation-open","Observe the Walking Contraption",{id:"sixteenth-open-observationing"}))
      children.push(button("seventeenth-open","Particular WEDGING and continuing Standing",{id:"seventeenth-open"}))
      children.push(button("seventeenth-b-open","Regard the common AT REST registration",{
        id:"seventeenth-b-open","data-subject":"seated-pittoning",
      }))
      children.push(button("seventeenth-b-open","Regard the quarter-turn and material passage",{
        id:"seventeenth-c-open","data-subject":"material-throughing",
      }))
      const field = element("input", {type:"search", placeholder:"Find an inherited Thing", "aria-label":"Find an inherited Thing"})
      const results = element("ul", {class:"fourteenth-stations"})
      this.populateStations(results, "")
      field.addEventListener("input", () => this.populateStations(results, field.value))
      children.push(field, results)
      for (const item of story.slice(2)) children.push(button("historical-card", item.label, {"data-notice":item.id,id:`fourteenth-notice-${item.id}`}))
      children.push(button("station", "The OSCILLATIONING AIRINESS GAUGE", {"data-station":"gauge", id:"fourteenth-gauge-station"}))
    }
    if (reading.kind === "pan") {
      const pan = this.geometry?.nativeRefusal
      heading("Native Seat Pan refusal")
      if (pan) {
        notice(`Station ${pan.station} · signed margin ${pan.margin.toFixed(2).replace("-", "−")} extent.`)
        notice("The inherited station has no physical receipt.")
      }
      children.push(button("diorama", "Regard the composed Machine"))
    }
    if (reading.kind === "station") {
      if (reading.subject === "gauge") {
        const gauge = fountainGaugeGeometry(0,this.gaugeAddress)
        heading(gauge.id)
        notice("The Reliable Reference Arc retains SIX as the signed comparator across FOUR and EIGHT.")
        const station = gauge.station
        notice(`Signed Sectioning ${station.address} · ${station.angle}° · ${station.readings.map(row => `${row.bearing} ${row.delta >= 0 ? "+" : ""}${row.delta}`).join(" · ")}`)
        const diagram = svg("svg", {viewBox:"0 0 360 145",class:"fourteenth-gauge-section","aria-label":"Signed Gauge Sectioning through the Reliable Reference Arc",role:"img"})
        for (const row of station.readings) {
          const map = ([x,,z]) => [48 + 178 * (x - gauge.center[0]), 118 + 56 * (z - gauge.center[2])]
          needle(diagram, [row.from, row.toward], `fourteenth-gauge-bearing-${row.bearing}`,"fourteenth-axis",map)
          const [x,y] = map(row.toward)
          diagram.append(label(x,y - 10,row.bearing))
        }
        children.push(diagram)
        children.push(button("gauge-step","Earlier Sectioning",{id:"fourteenth-gauge-earlier","data-step":"-1"}))
        children.push(button("gauge-step","Next Sectioning",{id:"fourteenth-gauge-next","data-step":"1"}))
        source(`${repository}${sourceRevision}/docs/architecture/inspectioning/one-working-machine/second-appliance-aligning/13-material-passage.svg`,"Inherited Bellows and material plate")
        children.push(button("ground", "Regard its appointed Groundward office"))
      } else {
        const record = this.stations.get(reading.subject)
        if (!record) return
        heading(record.canonical)
        notice(record.whatFor)
        notice(record.address)
        if (Array.isArray(record.locality)) notice(`Signed locality ${record.locality.map(value => Number(value.toFixed(4))).join(", ")}`)
        if (typeof record.constitutionalOffice === "string") notice(record.constitutionalOffice)
        for (const edge of [...record.following, ...record.returning]) {
          const outward = edge.from === record.thing
          const adjoining = outward ? edge.toward : edge.from
          const name = this.stations.get(adjoining)?.canonical ?? adjoining
          children.push(button("station", `${outward ? edge.office : "Return through the source Relationing"} · ${name}`,
            {"data-station":adjoining, id:`fourteenth-${edge.id}`}))
        }
        if (record.source?.path && record.source.revision) {
          const root = `${repository}${record.source.revision}/`
          const path = record.source.path.replace(/^\//, "")
          const href = new URL(path, path.startsWith(".") ? `${root}docs/architecture/inspectioning/one-working-machine/` : root)
          if (record.source.fragment && !href.hash) href.hash = record.source.fragment
          source(href.href)
        }
        if (this.snapshot.things.some(thing => thing.id === record.thing))
          children.push(button("station-diorama", "Regard this Thing through the Diorama", {"data-station":record.thing}))
        if (record.groundward.length) children.push(button("ground", "Groundward correspondence"))
      }
      children.push(button("rail", "Return to RAIL LINE"))
    }
    children.push(button("silent-return", "Return to Regarding"))
    this.readback.replaceChildren(...children)
  },

  populateStations(list, query) {
    const normal = query.trim().toLowerCase()
    const records = [...this.stations.values()].filter(record =>
      !normal || record.canonical.toLowerCase().includes(normal) || record.address.toLowerCase().includes(normal))
    list.replaceChildren(...records.map(record => {
      const row = element("li")
      row.append(button("station", record.canonical, {"data-station":record.thing, id:`fourteenth-station-${record.thing}`}))
      return row
    }))
  },
}
