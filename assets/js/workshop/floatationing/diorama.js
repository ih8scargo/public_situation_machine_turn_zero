import {mountDimensional} from "./dimensional.js"
import {apertureCourse, apertureIncidence, crossingPose, framingWitness, signedAperture, tableRegarding, turnAbout} from "./aperture.js"
import {add, cabHit, cabRays, cross, dot, frame, look, projection, renderer, scale, scene, sectionDistance, sectionPlane, subtract, unit} from "./renderer.js"
import {address, coordinate, registry} from "./sources.js"
import {comparisonLabels, comparisonReadback, comparisonRecords, navAt} from "./commissioning_90544.js"
import {arrivingCourse, coursePose, flatMonitor} from "./arriving.js"
import {drawBunting} from "./bunting.js"
import {lanterningAppointment} from "./lanterning.js"
import {keyboardNear, keyboardTurn, lockSelection, pick, railChord, railPurchase, screenRay, surfaceHits, sweepRegarding, wheelGain} from "./inspection.js"

// A single grab is a trial quarter-turn. Further turns start at the last admitted view.
const grabLimit = Math.PI / 2
const grabThreshold = 8
const edgePositions = [[25, 4], [75, 4], [96, 25], [96, 75], [75, 96], [25, 96], [4, 75], [4, 25]]
const exterior = {yaw: .66, pitch: .39}
const ground = {yaw: -.55, pitch: .105}
const modes = ["cutaway", "native", "closed", "horizontal", "bundle"]
const views = {exterior: "AROUND ABOUT", ground: "Groundward Regarding", approach: "Approach CAB", cab: "WITHIN THE CAB"}
const sections = {td: "TD · X = 4.50 · +X half", open: "Open extent", slice: "Section · Z ≤ −1.65", closed: "Closed trial enclosure"}
const isCab = view => ["cab", "approach"].includes(view.bearing)
const clamp = (n, min, max) => Math.max(min, Math.min(max, n))
const degrees = n => n * 180 / Math.PI
const stationLabel = n => String(n).padStart(3, "0")

const ordinaryView = {arriving: null, chartPurchase: false, camera: null, nav: null, rotation: null, seam: null, seamBearing: null,
  detached: null, overlayPaths: null, standing: null, light: null, lightRay: 12, gallery: null, flat: false}

function transition(current, command) {
  const {view, previous} = current
  switch (command.type) {
    case "detached-turn":
    case "regarding-section":
      return {view: {...view, ...command.patch}, previous}
    case "detach":
      return {view: {...view, lock: null, travel: 0, detached: command.pivot, camera: command.camera},
        previous: view}
    case "return":
      return previous ? {view: previous, previous: previous.selectionOrigin ?? null} : current
    case "follow":
      return {view: {...view, ...ordinaryView, increment: "c", section: "open", lock: null, travel: 0,
        selected: command.source, arriving: command.arriving}, previous: view}
    case "arrival":
      return {view: {...view, arriving: {...view.arriving, ...command.patch}}, previous}
    case "nav":
      return {view: {...view, ...ordinaryView, bearing: "exterior", section: "open",
        lock: null, travel: 0, ...command.patch}, previous: view.nav ? previous : view}
    case "rotation":
      return {view: {...view, ...ordinaryView, lock: null, travel: 0, ...command.patch},
        previous: view.rotation ? previous : view}
    case "purchase-view":
      return {view: {...view, ...ordinaryView, lock: null, travel: 0, ...command.patch},
        previous: view.chartPurchase ? previous : view}
    case "light-ray":
      return {view: {...view, lightRay: command.index}, previous}
    case "approach":
      return view.lock
        ? {view: {...view, travel: clamp(view.travel + command.distance, 0, view.lock.limit)}, previous}
        : current
    case "view": {
      const next = {...view, ...ordinaryView, lock: null, travel: 0, ...command.patch}
      return {view: next, previous: view}
    }
    case "retained-turn":
      return {view: {...view, lock: command.lock}, previous}
    case "turn":
      return {view: {...view, ...ordinaryView, bearing: "exterior", section: view.section === "td" ? "open" : view.section, yaw: view.yaw + command.angle, lock: null, travel: 0}, previous: view}
    case "select":
      return {view: {...view, selected: command.source, lock: null, travel: 0,
        ...(command.remember ? {detached: null, selectionOrigin: {...view, selectionOrigin: null}} : {}),
        nav: null, seam: command.source.id === view.seam ? view.seam : null},
        previous: !command.remember && (view.nav || view.detached) ? previous : view}
    case "lock":
      return {view: {...view, lock: command.lock, travel: 0}, previous: view}
    default:
      return current
  }
}

export const DioramaAtRest = {
  mounted() {
    this.workshop = this.el.dataset.dimensional
      ? mountDimensional(this.el, (request, reply) => this.pushEvent("ninth-pivot-reference", request, reply))
      : mount(this.el, (request, reply) => this.pushEvent("storybooking", request, reply))
  },
  updated() {
    this.workshop?.refreshFieldside?.()
  },
  reconnected() {
    this.workshop?.sync?.()
  },
  destroyed() {
    this.workshop?.destroy()
  },
}

function mount(host, sendStory) {
  const el = id => host.querySelector("#diorama-" + id)
  const all = selector => host.querySelectorAll(selector)
  const {registration, state: initialStory} = JSON.parse(host.dataset.storybooking)
  let story = initialStory
  let storyPending = false
  let cancelWhenReady = false
  let purchaseView = false
  let inkwell = false
  const engineering = host.dataset.engineering === "true"
  const comparisons = JSON.parse(host.dataset.comparisons)
  const world = {...JSON.parse(host.dataset.world), commissioning: comparisons}
  const groups = Object.values(registry(world)).flat()
  const byId = new Map(groups.flatMap(group => group.entries).map(record => [record.id, record]))
  const comparisonSources = comparisonRecords(comparisons)
  for (const source of comparisonSources) byId.set(source.id, source)
  const axis = world.inspection.axis
  const guide = world.inspection.up_over
  const rail = world.rail.samples
  const railIndices = new Map(rail.map((sample, index) => [sample.id, index]))
  const wedges = new Map(world.inspection.wedges.map(wedge => [wedge.id, wedge]))
  const pilot = world.inspection.wedges[0]
  const [railStart, railEnd] = pilot.interval
  const railRevision = world.sources["Directed RAIL addresses.csv"]
  const sectors = world.facets.filter(facet => facet.stations[0] === 28 && facet.stations[1] === 29)
  const sectorCenter = scale(sectors.reduce((sum, facet) => add(sum, facet.frame.origin), [0, 0, 0]), 1 / sectors.length)
  const canvas = el("world")
  const course = arrivingCourse(world)
  const groundward = JSON.parse(host.dataset.groundward)
  const flat = flatMonitor(world)
  const aperture = signedAperture(world, flat)
  const stations = apertureCourse(world)
  const framing = framingWitness(world, comparisons)
  const lanterning = JSON.parse(host.dataset.lanterning)
  let station = 0, crossing = -1, crossingSide = "front", table = null, framingOpen = false
  let operation = null, entrance = null, assistance = false
  let lanterns = lanterningAppointment(lanterning, lanterning.inaugural)
  const presentation = () => ({station, crossing, crossingSide, table, framingOpen, entrance, assistance})
  const restorePresentation = saved => { ({station, crossing, crossingSide, table, framingOpen, entrance, assistance} = saved) }
  const human = world.fixed.zero_one.at(-1)
  const flatImage = document.createElement("canvas")
  Object.assign(flatImage.style, {width: "384px", height: "384px", position: "fixed", left: "-9999px", pointerEvents: "none"})
  flatImage.setAttribute("aria-hidden", "true")
  const flatPanel = document.createElement("canvas")
  flatPanel.width = flatPanel.height = 512
  const flatInk = flatPanel.getContext("2d")
  let flatDrawing, followAnimation, arrivalDeparture
  let fieldReciprocal = false

  byId.set(guide.id, {
    id: guide.id, label: "LONGHOUSE UP OVER", point: guide.points[1], path: guide.points,
    fields: [["Gallery source", guide.gallery.id], ["Signed Gallery tangent", unit(subtract(guide.gallery.points[1], guide.gallery.points[0]))],
      ["Signed comparison UP", unit(subtract(guide.points[1], guide.points[0]))],
      ["Shared edge", "+45° about +X · Flat +Y toward +Z"], ["Flat witness", guide.flat_id],
      ["Status", guide.status]], raw: guide,
  })

  // Earlier session data included Ball controls and parallel per-mode sources.
  // This version starts AROUND ABOUT on reload; no Regarding state is stored.
  try {
    for (const key of Object.keys(sessionStorage)) {
      if (key.startsWith("diorama-at-rest:")) sessionStorage.removeItem(key)
    }
  } catch { /* Independent of storage availability. */ }

  let state = {view: {...ordinaryView, body: "upper", partition: null, increment: "a", bearing: "exterior", ...exterior, section: "open",
    selected: engineering ? null : stations[0], cabCase: "cutaway", copy: false, lock: null, travel: 0,
    presentation: presentation()}, previous: null}
  let drag, drawing, rendered, animation
  let sweepView, sweepStock, lastActivation, sectorRecord, railReciprocal
  let notice = ""
  let choices = []
  let lastReadback = null
  let lastAnchor = null
  const controller = new AbortController()
  const on = (node, kind, callback, options = {}) => node.addEventListener(kind, callback, {...options, signal: controller.signal})

  function dispatch(command) {
    if (drag?.aperture && !drag.cancelled) cancelDrag()
    lastActivation = null
    if (!engineering && !["approach", "detached-turn", "arrival"].includes(command.type)) {
      operation = {command: command.type, from: state.view.selected?.id ?? stations[station].id,
        toward: command.source?.id ?? command.patch?.selected?.id ?? state.view.selected?.id,
        plane: aperture.reference, arc: command.arc ?? null, reciprocal: "Return Regarding",
        frozenPose: comparisons.frozen_pose.digest, authority: "Regarding only"}
    }
    const next = transition(state, command)
    if (!engineering && command.type === "return" && next !== state) restorePresentation(next.view.presentation)
    state = engineering ? next : {...next, view: {...next.view, presentation: presentation()}}
    notice = ""
    choices = []
    update()
  }

  function sourceStation(next) {
    if (next < 0 || next >= stations.length) return
    const from = station
    const target = stations[next]
    const direction = next >= from ? 1 : -1
    const sequence = direction > 0 ? stations.slice(from, next + 1) : stations.slice(next, from + 1).reverse()
    station = next
    crossing = -1
    table = null
    framingOpen = false
    const length = sequence.slice(1).reduce((extent, entry, i) =>
      extent + Math.hypot(...subtract(entry.point, sequence[i].point)), 0)
    dispatch({type: "view", patch: {increment: target.increment, bearing: "exterior",
      section: next === 1 ? "slice" : "open", selected: target},
      arc: {kind: "addressed WEDGING · digital", signedDirection: direction, addresses: sequence.map(entry => entry.id),
        comparisonChordLength: length, reciprocal: stations[from].id}})
  }

  function lockReference() {
    const reference = aperture.reference
    const selected = {id: "cab:reference/near", point: reference.center, frame: reference,
      revision: world.digest, label: "Behind-display reference", kind: "finite aperture", clip: false}
    view({increment: "c", bearing: "exterior", section: "open", selected,
      camera: look(world.cab.eye, reference.center, 2.05)})
    attemptLock()
  }

  function apertureAction(action) {
    const v = state.view
    if (action === "rail-opposed") {
      if (railReciprocal === v) {
        railReciprocal = null
        return dispatch({type: "return"})
      }
      const from = v.selected
      const target = rail[railStart].point
      const {camera} = coursePose(course, railEnd, 0, true)
      dispatch({type: "view", patch: {increment: "a", bearing: "exterior", section: "open", camera, selected: from},
        arc: {kind: "Registered RAIL reciprocal comparison", addresses: [...pilot.entries].reverse(), eye: camera.eye,
          target, forward: camera.forward, right: camera.right, up: camera.up,
          inverse: "Return Regarding · restores the exact retained chart"} })
      railReciprocal = state.view
      return
    }
    if (action === "forward" || action === "back") {
      if (crossing > 0 && action === "back") return regardingCrossing(crossing - 1)
      return sourceStation(station + (action === "forward" ? 1 : -1))
    }
    if (action === "detach") {
      if (!v.lock || !rendered) return
      return dispatch({type: "detach",
        pivot: {point: v.lock.point, source: v.selected.id, revision: v.selected.revision}, camera: {...rendered.camera},
        arc: {kind: "explicit detachment", origin: v.lock.point, extent: v.travel,
          furnishedComparison: v.lock.limit, remainingComparison: v.lock.limit - v.travel,
          reciprocal: "Restore the retained LOCK and travel", physicalRetraction: "YELLOW · no measured mount"}})
    }
    if (action === "glass-reference") {
      if (!rendered || v.selected?.id !== "cab:reference/near" || v.lock) return
      const {camera} = rendered
      const part = world.stock.find(piece => piece.id === "cb:glass" && piece.transparent)
      if (!part?.faces[0]) return
      const center = scale(part.faces[0].reduce(add), 1 / part.faces[0].length)
      const ray = unit(subtract(center, camera.eye))
      const geometry = scene(world, {...v, section: "open"}, v.selected)
      const hit = surfaceHits(geometry, camera.eye, ray, sectionPlane({section:"open"}))
        .find(source => source.id === "cb:glass/face/0" && source.transparent)
      if (hit) takeHit(hit)
      else {
        notice = "The exact published Glass face is unavailable from this view."
        update()
      }
      return
    }
    if (action === "reference") {
      crossing = -1
      table = null
      framingOpen = false
      return lockReference()
    }
    if (action === "crossing") {
      table = null
      framingOpen = false
      return regardingCrossing((crossing + 1) % 3)
    }
    if (action === "opposed") {
      table = null
      framingOpen = false
      crossingSide = crossingSide === "front" ? "reciprocal" : "front"
      return regardingCrossing(Math.max(0, crossing))
    }
    if (action === "ground") {
      crossing = -1
      table = null
      framingOpen = false
      return view({bearing: "ground", ...ground, increment: "b", selected: addressed(byId.get("cab-post/zero"))})
    }
    if (action === "section") {
      if (v.detached || v.lock) return dispatch({type: "regarding-section",
        patch: {section: v.section === "slice" ? "open" : "slice"}})
      crossing = -1
      table = null
      framingOpen = false
      return view({bearing: "exterior", increment: "b", section: v.section === "slice" ? "open" : "slice", selected: v.selected})
    }
    if (action === "framing") {
      framingOpen = true
      crossing = -1
      table = null
      dispatch({type: "view", patch: {bearing: "ground", ...ground, increment: "b", section: "open",
        selected: addressed(byId.get("cab-post/zero")), overlayPaths: [[framing.ground, framing.zero, framing.one, framing.end], framing.ramp]},
        arc: {kind: "signed OUT-STANDING comparison", world: framing.out, angle: framing.signedDegrees,
          inverse: scale(framing.out, -1), extent: framing.extent}})
      notice = framing.refusal
      return update()
    }
    if (action === "entrance") {
      entrance = 0
      return view({increment: "c", bearing: "exterior", selected: addressed(byId.get("cab-post/zero"))})
    }
    if (action === "puff" && entrance !== null) {
      entrance += 1
      if (entrance === 1) return regardingCrossing(0)
      if (entrance === 2) return regardingCrossing(2)
      if (entrance === 3) {
        crossingSide = "reciprocal"
        return regardingCrossing(0)
      }
      crossingSide = "front"
      entrance = null
      return sourceStation(0)
    }
    if (action === "lanterns") {
      const controls = el("lanterning-appointments")
      controls.hidden = !controls.hidden
      el("lanterns").setAttribute("aria-expanded", String(!controls.hidden))
      return
    }
    if (action === "assistance" && table) {
      assistance = !assistance
      state = {...state, view: {...state.view, presentation: presentation()}}
      return update()
    }
    if (action === "table") return showTable(table?.height ?? 1)
    if (action === "cob") return follow(course.samples.some((sample, i) => i > 0 && sample.id === v.selected?.id)
      ? v.selected.id : course.samples.at(-1).id)
  }

  function regardingCrossing(index) {
    const from = crossing
    crossing = index
    const camera = crossingPose(aperture, flat, index, crossingSide)
    dispatch({type: "view", patch: {bearing: "exterior", increment: "c", section: "open", camera,
      selected: addressed(byId.get(guide.id)), flat: index === 0 ? "monitor" : "volume"},
      arc: {kind: "signed Flat / Crossing hinge", axis: aperture.seam, index, from, angle: camera.angle,
        signedStep: from < 0 ? 0 : (index - from) * Math.PI / 8,
        developed: from < 0 ? 0 : Math.hypot(...cross(subtract(camera.eye, aperture.seam.origin), aperture.seam.tangent)) *
          Math.abs(index - from) * Math.PI / 8,
        reciprocal: from < 0 ? null : crossingPose(aperture, flat, from, crossingSide)}})
  }

  function showTable(height) {
    table = tableRegarding(world, comparisons, height)
    assistance = false
    crossing = -1
    framingOpen = false
    const {point, source, revision, origin, up, line, camera, qualification} = table
    dispatch({type: "view", patch: {bearing: "exterior", increment: "c", section: "open", camera,
      selected: {id: source, revision, point, frame: {origin, up}, kind: "Table comparison", clip: false,
        label: "Table · " + height + " UP"}, overlayPaths: line.length ? [line] : null},
      arc: {kind: "Table UP · receiver comparison", height, up, inverse: scale(up, -height)}})
    notice = qualification
    update()
  }

  function view(patch) {
    dispatch({type: "view", patch})
  }

  function addressed(record, hit = {}, via) {
    const path = record.path ?? record.paths?.[0]
    const point = hit.point ?? record.point ?? path?.[Math.floor(path.length / 2)]
    const frame = hit.frame ?? record.raw?.frame ?? (path?.length > 1 ? {u: unit(subtract(path[1], path[0]))} : null)
    return {id: record.id, label: hit.label ?? record.label ?? record.id,
      point, frame, clip: Boolean(hit.clip || record.face || record.path || record.raw?.points || railIndices.has(record.id) || record.id.startsWith("cb:yt-pipe/outer/")), revision: hit.revision ?? record.raw?.revision ?? world.digest, via,
      kind: hit.distance ? "finite hit" : "addressed witness"}
  }

  function selection(record, hit, via) {
    dispatch({type: "select", source: addressed(record, hit, via), remember: !engineering})
  }

  function choose(id, via) {
    const record = byId.get(id)
    if (!record) return
    if (id === "90544:Post/EIGHTH" || id === "90544:EIGHTH/ZERO") {
      view({bearing: "exterior", section: "open", increment: "b", selected: addressed(record)})
    } else selection(record, {}, via)
  }

  function trace(index, via) {
    const n = clamp(index, 0, rail.length - 1)
    const sample = rail[n]
    if (state.view.selected?.id === sample.id && !via) return
    selection(byId.get(sample.id), {
      frame: {u: sample.tangent, up: sample.up}, revision: world.sources["Directed RAIL addresses.csv"],
    }, via)
  }

  function selectAt(x, y, activation) {
    if (!rendered || state.view.arriving) return
    if (state.view.chartPurchase) {
      if (!purchaseView || story.purchase?.second) return
      const {camera, geometry, width, height} = rendered
      const expected = story.purchase ? registration.crossing.id : registration.near.id
      const ray = screenRay(camera, x, y, width, height)
      const hits = surfaceHits(geometry, camera.eye, ray, sectionPlane(state.view))
      const opaque = hits.find(hit => !hit.transparent)
      const purchase = hits.find(hit => hit.id === expected)
      if (purchase && (!opaque || purchase.distance <= opaque.distance + 1e-7)) return takeHit(purchase)
      notice = opaque ? `No admitted purchase here. First opaque stock · ${opaque.id}` : "Select inside the marked finite chart."
      update()
      return
    }
    choices = pick(rendered, state.view, x, y)
    if (choices.length === 1) return takeHit(choices[0], activation)
    lastActivation = null
    notice = choices.length
      ? "More than one source meets this purchase. Choose the admitted face or trace."
      : "No admitted source at this point. Use a WEDGE, an addressed witness, or a section."
    update()
  }

  function takeHit(hit, activation) {
    if (state.view.chartPurchase) {
      if (!purchaseView || story.purchase?.second) return
      const action = story.purchase ? "crossing" : "near"
      const expected = action === "near" ? registration.near.id : registration.crossing.id
      if (hit.id === expected) {
        requestStory(action, {source: hit.id, point: hit.point, source_revision: world.digest}, () => {
          if (action === "near") presentPurchase(registration.crossing.id)
          else {
            purchaseView = false
            el("return").focus({preventScroll: true})
          }
        })
        return
      }
      notice = action === "near" ? "Choose the finite near Square first." : "Choose the finite Crossing for the second purchase."
      update()
      return
    }

    const railIndex = railIndices.get(hit.id)
    const record = byId.get(hit.id) ?? hit
    const revision = railIndex === undefined ? hit.revision : world.sources["Directed RAIL addresses.csv"]
    const source = addressed(record, {...hit, revision})
    if (activation && !engineering) return activate(source, activation)
    selection(record, {...hit, revision})
  }

  function activate(source, {channel, count = 0, pixel = null} = {}) {
    const v = state.view
    const now = performance.now()
    const previous = lastActivation
    const same = v.selected?.id === source.id && v.selected.revision === source.revision
    const stable = same && previous?.id === source.id && previous.revision === source.revision &&
      previous.channel === channel && (!pixel || !previous.pixel || Math.hypot(...subtract(pixel, previous.pixel)) <= 18)
    if (stable && (channel === "keyboard" || count === 2 || channel === "touch" && now - previous.time <= 520)) {
      lastActivation = null
      return attemptLock()
    }
    lastActivation = {id: source.id, revision: source.revision, channel, pixel, time: now}
    if (count >= 2) {
      notice = "LOCK withheld · the two activations must resolve the same locality."
      return update()
    }
    if (same && !v.lock && !v.detached) return update()
    const captured = lastActivation
    dispatch({type: "select", source, remember: true})
    lastActivation = captured
  }

  function selectSector(button, activation) {
    const facet = sectors[Number(button.dataset.sector)]
    if (!facet || !rendered) return
    const record = byId.get(facet.id)
    activate(addressed(record, {point: facet.frame.origin, frame: facet.frame, revision: facet.revision}), activation)
  }

  function requestStory(action, payload = {}, done = () => {}) {
    if (storyPending) return
    storyPending = true
    sendStory({action, revision: story.revision, ...payload}, reply => {
      storyPending = false
      story = reply.state
      if (cancelWhenReady) {
        cancelWhenReady = false
        return releasePurchase()
      }
      if (reply.status === "ok") done()
      update()
    })
  }

  function releasePurchase() {
    purchaseView = false
    if (state.view.chartPurchase) dispatch({type: "return"})
    if (storyPending) cancelWhenReady = true
    else if (engineering || story.purchase || story.hold) requestStory("cancel", {}, () => {
      el("slate-form").reset()
      if (!engineering) operation = {command: "RE-SET the Line", authority: "Prospective hold release",
        source: story.sealed, retainedStanding: registration.standing,
        frozenPose: comparisons.frozen_pose.digest}
    })
    update()
  }

  function presentPurchase(id) {
    const record = byId.get(id)
    const {origin, n} = record.raw
    // A finite chart comparison. This viewpoint does not certify a receiving installation.
    dispatch({type: "purchase-view", patch: {...localView, gallery: id, chartPurchase: true,
      camera: look(add(origin, scale(n, 1.4)), origin, 2.05), selected: addressed(record)}})
    canvas.focus()
  }

  function follow(destination = state.view.selected?.id) {
    const v = state.view
    const goal = course.samples.findIndex(sample => sample.id === destination)
    if (goal < 1 || course.stops.length || !flatDrawing || !flatInk || v.nav || story.hold || storyPending) {
      const first = course.stops[0]
      notice = first ? `YELLOW · ${first.office} gauge meets ${first.stock} between ${first.from} and ${first.to}.` :
        !flatDrawing || !flatInk ? "Bug-Eyed Regarding needs the Flat rendering context." :
        "Select an addressed RAIL destination 001–013, outside another active operationing."
      return update()
    }
    const revision = world.sources["Directed RAIL addresses.csv"]
    const source = addressed(byId.get(destination), {revision})
    const pose = coursePose(course, 0)
    const terminal = coursePose(course, goal).arrival
    arrivalDeparture = state
    dispatch({type: "follow", source, arriving: {index: 0, goal, phase: "approaching", mode: "concave",
      office: "eight", aim: "onward", angle: 0, pose, terminal}})
    const started = performance.now()
    const duration = matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : 420 + goal * 95
    const advance = now => {
      followAnimation = null
      if (state.view.arriving?.phase !== "approaching") return
      const progress = duration ? Math.min(1, (now - started) / duration) : 1
      const index = goal * progress
      if (progress < 1) {
        dispatch({type: "arrival", patch: {index, pose: coursePose(course, index)}})
        followAnimation = requestAnimationFrame(advance)
      } else {
        // Render the endpoint under the approaching office before standing at rest on that same frame.
        const endpoint = coursePose(course, goal)
        dispatch({type: "arrival", patch: {index, pose: endpoint}})
        followAnimation = requestAnimationFrame(() => {
          followAnimation = null
          if (state.view.arriving?.phase === "approaching") {
            dispatch({type: "arrival", patch: {phase: "arrived", lastApproaching: endpoint.camera, firstRest: endpoint.camera}})
          }
        })
      }
    }
    followAnimation = requestAnimationFrame(advance)
  }

  function arrivedPose(a, angle, aim) {
    const pose = coursePose(course, a.index, angle, aim === "departure")
    if (aim === "human") {
      const camera = look(pose.camera.eye, add(human, [0, .24, 0]), pose.camera.lens)
      return {...pose, camera}
    }
    return pose
  }

  function returnRegarding() {
    cancelAnimationFrame(followAnimation)
    followAnimation = null
    if (!arrivalDeparture) return
    state = arrivalDeparture
    if (!engineering) restorePresentation(state.view.presentation)
    arrivalDeparture = null
    notice = ""
    choices = []
    update()
  }

  function turnCommand(origin, angle, requested = angle) {
    const v = origin.view
    if (v.chartPurchase) return null
    if (v.arriving) {
      const a = v.arriving
      if (a.phase !== "arrived") return null
      const yaw = a.angle + angle
      const aim = a.aim === "human" ? "onward" : a.aim
      return {type: "arrival", patch: {angle: yaw, aim, pose: arrivedPose(a, yaw, aim)}}
    }
    if (!engineering) {
      if ((!v.detached && !v.lock) || !rendered) return null
      const pivot = v.detached ?? {point: v.lock.point, source: v.lock.source, revision: v.lock.revision}
      const {point: origin, source, revision} = pivot
      const axis = world.inspection.axis.direction
      const base = frame(world, v, rendered.width / rendered.height)
      if (sweepView !== v) {
        sweepView = v
        sweepStock = scene(world, {...v, section: "open"}, v.selected)
      }
      const sweep = sweepRegarding(sweepStock, base.eye, origin, axis, angle)
      const obstruction = sweep.obstruction
      const limit = requested !== angle ? grabLimit : null
      const reason = obstruction ? `Turning stops at ${obstruction.id}. Last admitted Regarding held.` :
        sweep.reason ?? (limit && "This grab stops at a quarter-turn. Release to keep this Regarding.")
      const radius = Math.hypot(...cross(axis, subtract(base.eye, origin)))
      const transport = vector => turnAbout(vector, [0, 0, 0], axis, sweep.angle)
      const camera = sweep.angle ? {...base, eye: sweep.eye,
        forward: transport(base.forward), right: transport(base.right), up: transport(base.up)} : base
      return {type: "detached-turn",
        patch: sweep.angle ? {camera, yaw: v.yaw + sweep.angle,
          lock: null, detached: pivot, travel: 0} : null,
        arc: {origin, axis, source, revision,
          requested, limit, angle: sweep.angle, developed: radius * Math.abs(sweep.angle), samples: sweep.samples,
          eye: camera.eye, target: origin, forward: camera.forward, right: camera.right, up: camera.up,
          lens: camera.lens, reciprocal: -sweep.angle,
          obstruction: obstruction && {id: obstruction.id, point: obstruction.point, attempted: sweep.attempted}},
        reason}
    }
    if (!v.lock) return {type: "turn", angle}
    if (v.lock.source !== registration.axis.id || !rendered) return null

    const pivot = registration.axis.origin
    const radius = point => Math.hypot(point[0] - pivot[0], point[2] - pivot[2])
    const stockRadius = rendered.geometry.surfaces.reduce((outer, surface) => surface.transparent
      ? outer : Math.max(outer, ...surface.face.map(radius)), 0)
    const occupiedEye = add(v.lock.eye, scale(v.lock.forward, v.travel))
    if (radius(occupiedEye) <= stockRadius + v.lock.clearance || radius(v.lock.eye) <= stockRadius + v.lock.clearance) return null

    const c = Math.cos(angle), s = Math.sin(angle)
    const rotate = ([x, y, z]) => [c*x + s*z, y, -s*x + c*z]
    const eye = add(pivot, rotate(subtract(v.lock.eye, pivot)))
    const camera = {...v.lock, eye, forward: rotate(v.lock.forward), right: rotate(v.lock.right), up: rotate(v.lock.up)}
    const lock = lockSelection(v, camera, rendered.geometry, v.selected, world.digest, world.inspection.near_section)
    return lock.error || lock.limit < v.travel ? null : {type: "retained-turn", lock}
  }

  function applyTurn(command) {
    if (command?.type === "detached-turn") {
      if (command.patch) state = transition(state, command)
      operation = {command: "Detached AROUND ABOUT", ...command.arc, authority: "Regarding only"}
      notice = command.reason ?? ""
      choices = []
      update()
    } else if (command) {
      dispatch(command)
    } else {
      notice = !engineering && !state.view.detached ?
        "Take Regarding LOCK at a locality before turning." :
        "YELLOW · the signed turning Arc meets a retained boundary."
      update()
    }
  }

  function turn(angle) {
    applyTurn(turnCommand(state, angle))
  }

  function attemptLock() {
    const v = state.view
    if (!v.selected || v.lock || v.detached || v.nav || v.chartPurchase || !rendered) return
    const {width, height} = rendered
    const lock = lockSelection(v, frame(world, v, width / height), scene(world, v, v.selected),
      v.selected, world.digest, world.inspection.near_section)
    if (lock.error) {
      notice = lock.error
      update()
      return
    }
    if (!engineering) {
      const near = apertureIncidence(aperture.reference, lock.eye, lock.forward)
      const exit = apertureIncidence(aperture.tunnelingExit, lock.eye, lock.forward)
      const cabDepth = Math.max(near.depth ?? Infinity, exit.depth ?? Infinity)
      const blocked = lock.obstruction && lock.obstruction.distance < cabDepth
      const aligned = near.admitted && exit.admitted && !blocked
      const isRail = railIndices.has(v.selected.id)
      const faceIncidence = id => {
        const piece = world.stock.find(part => part.id === id)
        const face = piece.faces[0]
        const right = unit(subtract(face[1], face[0])), up = unit(subtract(face.at(-1), face[0]))
        const center = scale(face.reduce((sum, point) => add(sum, point), [0, 0, 0]), 1 / face.length)
        const chart = {center, right, up, normal: unit(cross(right, up)),
          halfSpans: [Math.hypot(...subtract(face[1], face[0])) / 2, Math.hypot(...subtract(face.at(-1), face[0])) / 2]}
        return {id: id + "/face/0", revision: piece.hash, chart,
          incidence: apertureIncidence(chart, lock.eye, lock.forward)}
      }
      const planes = {monitor: faceIncidence("cb:monitor"), glass: faceIncidence("cb:glass")}
      if ((!aligned && (!isRail || lock.obstruction)) || lock.limit <= 0) {
        notice = lock.obstruction ? `LOCK withheld · ${lock.obstruction.id} occludes the ray.` :
          "LOCK withheld · the bearing misses a finite CAB section or has no clear travel."
        operation = {authority: "Regarding only", permitted: false, source: v.selected.id, near, exit, planes, obstruction: lock.obstruction}
        return update()
      }
      lock.aperture = {near, exit, lens: lock.lens, reference: aperture.reference, planes,
        presentationOnly: !aligned, qualification: aligned ? "Digital CAB incidence" :
          "RAIL presentation only · finite CAB incidence withheld; no embodied clearance"}

      state = {...state, previous: state.view}
    }
    dispatch({type: "lock", lock, arc: {bearing: lock.forward, extent: lock.limit, aperture: lock.aperture}})
    if (lock.aperture?.presentationOnly) {
      notice = "RAIL presentation only · finite CAB incidence withheld."
      update()
    }
  }

  function approach(distance) {
    if (!state.view.lock) return
    const from = state.view.travel
    const lock = state.view.lock
    dispatch({type: "approach", distance})
    if (!engineering) {
      const to = state.view.travel
      operation = {command: "LOCK travel", from: lock.source, toward: lock.source,
        plane: aperture.reference, bearing: lock.forward, requested: distance, signedTravel: to - from,
        fromTravel: from, travel: to, retained: lock.point, reciprocal: from - to,
        approachExtent: {furnished: lock.limit, remaining: lock.limit - to,
          withdrawn: to, physical: "YELLOW · signed digital extent only"},
        limit: lock.limit, obstruction: lock.obstruction?.id ?? null, authority: "Regarding only"}
      if (Math.abs(to - from) < 1e-8 && distance) notice = "Reached the signed limit of this Regarding."
      update()
    }
  }

  const localView = {bearing: "exterior", section: "open", increment: "b"}

  function navigate(course, index, direction) {
    const nav = navAt(comparisons, course, index, direction)
    const {node, pose} = nav
    const camera = nav.camera ?? look([9, 6.6, 4], pose.target)
    const source = addressed({id: node.source, label: node.source, point: node.point},
      {clip: true, revision: comparisons.sources["Native YT pipe stock.json"],
        frame: {origin: node.point, u: unit(subtract(
          comparisons.NAV[course].nodes[Math.min(4, index + 1)].point,
          comparisons.NAV[course].nodes[Math.max(0, index - 1)].point))}})
    dispatch({type: "nav", patch: {...localView, nav, camera, selected: source}})
  }

  function rotation(order, index) {
    const pose = comparisons.roundabout[(order === "THERE–HERE" ? 9 : 0) + index]
    const selected = state.view.selected ?? addressed(byId.get(pose.selection))
    const target = pose.camera.origin.map((n, i) => n + pose.camera.n[i])
    dispatch({type: "rotation", patch: {...localView, rotation: {order, index}, camera: look(pose.eye, target), selected}})
  }

  function seamRegarding(id, bearing) {
    const record = byId.get(id), pose = record.raw[bearing]
    const selected = state.view.selected?.id === id ? state.view.selected : addressed(record)
    view({...localView, seam: id, seamBearing: bearing, camera: look(pose.eye, pose.target, 1.8), selected})
  }

  function writeFields(node, fields) {
    node.replaceChildren(...fields.flatMap(([title, value]) => {
      const key = document.createElement("dt"), definition = document.createElement("dd")
      key.textContent = title
      definition.textContent = coordinate(value)
      return [key, definition]
    }))
  }

  function fieldside() {
    const [here, next, landing] = groundward.references
    const center = part => scale(part.points.reduce(add), 1 / part.points.length)
    const a = center(here), b = center(next)
    const [from, toward] = fieldReciprocal ? [b, a] : [a, b]
    const delta = subtract(toward, from)
    const direction = unit(delta)
    const side = [0, fieldReciprocal ? -1 : 1, 0]
    const axle = world.stock.find(part => part.id === "cb:square-axle")
    const [p, q, r] = axle.faces[0]
    const normal = unit(cross(subtract(q, p), subtract(r, p)))
    const trace = {frame: groundward.revision, from, toward, direction, length: Math.hypot(...delta), side, axle: axle.id, normal}
    host.dataset.fieldside = JSON.stringify(trace)
    writeFields(el("fieldside-fields"), [
      ["Scope", "R01 / R51 signed source comparison · Regarding only"],
      ["THIS HERE Square", `${here.label} · center [${coordinate(a)}] · Groundward retained`],
      ["THIS ONE STANDINGING LANDINGING", `R01 · same center · radius ${coordinate(Math.hypot(...subtract(landing.points[0], a)))}`],
      ["THERE / Fieldside", `${next.label} [${coordinate(b)}] · prospective reference; physical Fieldside standing YELLOW`],
      ["Regarding Ray / extent", `[${coordinate(from)}] → [${coordinate(toward)}] · bearing [${coordinate(direction)}] · ${coordinate(trace.length)} extents`],
      ["Shared plane / viewed side", side],
      ["Wedging", `${axle.id} · rear face normal [${coordinate(normal)}] · signed reception and actual phone frame YELLOW`],
      ["Folder File / FROM Folder", "Retained FROM and Rooming · exact compound Inscriptioning YELLOW"],
      ["File File / FROM File", "Particular TOWARD and revision · no resource appointed here"],
      ["Projectioning FOR THIS ONE SITUATIONING", "No consequence issued. Fixture preserves both chart coordinates on reciprocal Regarding."],
    ])
    el("field-reciprocal").setAttribute("aria-pressed", String(fieldReciprocal))
  }

  function cabinet(v) {
    const selected = v.selected
    el("cabinet").hidden = !selected
    if (!selected) return
    const railIndex = railIndices.get(selected.id)
    const cell = selected.point && address(world, selected.point.map((n, i) => Math.floor(n - world.eight.bounds[0][i])))
    const a = v.arriving
    writeFields(el("cabinet-fields"), [
      ["Source / revision", `${selected.id} · ${selected.revision}`],
      ["CUBICAL", cell?.id ? `${cell.id} · containing engineering cell` : "YELLOW · no registered containing cell"],
      ["RAIL / constitutional Card", railIndex === undefined ? "YELLOW · no appointed station or Card" : `${selected.id} · engineering sample; Card YELLOW`],
      ["Geometry", selected.point ?? "Local placement YELLOW"],
      ["Signed course bearing / UP", a ? [a.pose.arrival.forward, a.pose.arrival.up] : rail[railIndex]?.tangent ?? "See source and active Regarding"],
      ["Reciprocal", a ? "Regard departure recovers the course's FROM address" : "Return Regarding when a predecessor is retained"],
      ["ONWARD", a && a.goal === course.samples.length - 1 ? "YELLOW · beyond the admitted observer section" : rail[railIndex + 1]?.id ?? "No qualified onward sample from this record"],
      ["Folder File / File File", "YELLOW · no authorized source association furnished for this locality"],
      ["Projectioning consequences", "Regarding only · frozen operationing pose retained"],
      ["Available", a ? "Bug-Eyed Regarding, signed turns, Flat monitor, and Return. Return to inspect prospective Square / Crossing purchases." : "Select, inspect and qualify Regarding LOCK"],
      ["YELLOW", "Mounted receiver, constitutional Card, and physical optical fitting"],
    ])
  }

  function readback(v) {
    const key = JSON.stringify([v, story.revision, presentation()])
    if (lastReadback === key) return
    lastReadback = key
    const selected = v.selected
    const record = byId.get(selected?.id)
    const fields = []
    cabinet(v)
    const full = {authority: "Regarding only", selected, source: record?.raw,
      storybooking: {standing: registration.standing, purchase: story.purchase,
        sealed_revision: story.sealed.revision, acquisition: null}}
    if (v.arriving) {
      const a = v.arriving
      full.arriving = {...a, route: course.samples.slice(0, a.goal + 1), gauge: course.gauge, testedStock: course.stock,
        offset: course.eyeOffset, retainedDeparture: frame(world, arrivalDeparture.view, 1), monitor: flat, post: axis, human: {ONE: human, TWO: world.cab.eye}, authority: "Regarding only"}
      fields.push(["COB", `THIS ONE COB stands ${a.phase === "arrived" ? "FROM" : "TOWARD"} ${selected.id}.`],
        ["Human", "THIS ONE CONSTITUTIONING HUMAN retains seated ONE and Regarding TWO."],
        ["Terrestrial Computer", "The Flat monitor carries this same addressed Regarding."],
        ["Approaching", `${course.samples[0].id} → ${selected.id} · ${a.phase}`],
        ["Station Card / fitting", "YELLOW · bounded observer comparison"])
    }
    if (story.purchase) {
      fields.push(["First purchase · near Square", story.purchase.first],
        ["Second purchase", story.purchase.second?.id ?? "Awaiting the Crossing"],
        ["Confirmationing", registration.qualification])
    }
    if (selected) {
      fields.push(["Address", selected.id], ["Authority", "Regarding only"], ["Revision", selected.revision])
      if (selected.point) fields.push(["Source point", selected.point])
      fields.push(...(record?.fields ?? []))
      const wedge = wedges.get(selected.via)
      if (wedge) {
        fields.push(["Receiving WEDGE", `${wedge.order} · ${wedge.office} · ${wedge.id}`],
          ["Ordered source interval", wedge.entries.join(" → ")], ["Signed entry tangent", wedge.signed_tangent],
          ["Binding", wedge.status])
        full.binding = wedge
      } else if (selected.via) fields.push(["Course", selected.via])
    }
    if (v.lock) {
      fields.push(["LOCK travel / limit · extents", [v.travel, v.lock.limit]],
        ["Signed LOCK bearing", v.lock.forward], ["First finite obstruction", v.lock.obstruction?.id ?? "Clear to admitted limit"])
      if (v.lock.sectionBoundary !== null) fields.push(["Signed section stop · extent", v.lock.sectionBoundary])
      fields.push(["Archived S-HERE fixed-eye depths", v.lock.archivedFixedEye.sections.map(s => s.depth)])
      full.lock = v.lock
      if (state.previous) {
        full.precedingRegarding = {view: state.previous, camera: frame(world, state.previous, 1)}
      }
    }
    if (isCab(v)) {
      const rays = cabRays(world, v.cabCase), hits = rays.map(ray => cabHit(ray, v.cabCase))
      const first = hits.filter(Boolean).sort((a, b) => a.distance - b.distance)[0]
      fields.push(["Trial opening margin · extent", Math.min(...rays.map(ray => ray.minimum_margin))],
        ["CAB first obstruction", first?.id ?? "Clear to +Z SIX face in the registered cutaway"],
        ["Signed incidence", first?.signed_incidence ?? rays[0].signed_positive_z])
      if (first) fields.push(["CAB hit", first.point])
      if (v.cabCase === "cutaway") fields.push(["Retained native stock control", rays[0].native_hit?.id ?? "Clear"])
      if (rays.length > 1) fields.push(["Bundle", `${rays.length - hits.filter(Boolean).length}/${rays.length} reach target`])
      full.cab = {mode: v.cabCase, rays}
    }

    const comparison = comparisonReadback(world, v)
    fields.push(...comparison.fields)
    full.comparison = comparison.evidence
    el("readback-title").textContent = selected?.label ?? "Choose a source"
    const content = document.createDocumentFragment()
    for (const [name, value] of fields) {
      const keyNode = document.createElement("dt"), val = document.createElement("dd")
      keyNode.textContent = name
      val.textContent = coordinate(value)
      content.append(keyNode, val)
    }
    el("readback").replaceChildren(content)
    el("bunting").hidden = !record?.chart
    if (record?.chart) drawBunting(el("bunting"), world, record.letters)
    el("record").hidden = fields.length === 0
    el("record-text").textContent = JSON.stringify(full, null, 2)
  }

  function update() {
    const v = state.view
    if (!engineering) el("glass-reference").disabled = v.selected?.id !== "cab:reference/near" || Boolean(v.lock)
    for (const [key, value] of Object.entries({increment: v.increment, bearing: v.bearing, section: v.section,
      selectedSource: v.selected?.id ?? "", restDigest: world.six.digest, cabControl: v.cabCase,
      yaw: degrees(v.yaw), travel: v.travel, locked: Boolean(v.lock),
      frozenPoseDigest: comparisons.frozen_pose.digest, navCourse: v.nav?.course ?? "",
      navIndex: v.nav?.index ?? "", nativeTransition: ""})) host.dataset[key] = value
    const a = v.arriving
    host.dataset.ballMode = a?.mode ?? ""
    host.dataset.arrivalPhase = a?.phase ?? ""
    el("ball-views").hidden = el("ball-offices").hidden = !a
    el("follow").disabled = Boolean(a || v.chartPurchase || v.nav || story.hold)
    el("table-trial").disabled = Boolean(a || v.chartPurchase)
    for (const button of all("[data-ball]")) button.setAttribute("aria-pressed", String(button.dataset.ball === a?.mode))
    for (const button of all("[data-office]")) button.setAttribute("aria-pressed", String(button.dataset.office === a?.office))
    for (const [id, aim] of [["reciprocal-regarding", "departure"], ["regard-human", "human"]]) {
      el(id).disabled = a?.phase !== "arrived"
      el(id).setAttribute("aria-pressed", String(a?.aim === aim))
    }
    for (const button of all("[data-turn]")) button.disabled = a?.phase !== "arrived"
    el("ball-reading").textContent = a ? (a.phase === "arrived" ?
      `THIS ONE COB stands FROM ${v.selected.id}. The seated Human remains at ONE.` :
      `THIS ONE COB is Approaching ${v.selected.id}.`) :
      notice || "Select a RAIL station 001–013 to follow the COB from station 000."
    const viewTitle = a ? `Bug-Eyed Ball · ${a.mode} · ${a.phase}` : v.nav ? comparisons.NAV[v.nav.course].id :
      comparisonLabels[v.standing] ?? (v.gallery || (v.seamBearing === "aft" ? "Aft view" : v.seamBearing ? "Foreview" : views[v.bearing]))
    el("view-title").textContent = v.chartPurchase ? (story.purchase?.second ? "YELLOW · Confirmationing withheld" :
      story.purchase ? "Second purchase · Crossing" : "First purchase · near Square") :
      v.lock ? "LOCK · " + viewTitle : viewTitle
    for (const control of ["views", "90544", "trace", "cab-tools", "source-addresses"]) el(control).inert = Boolean(v.chartPurchase || a)
    for (const button of all("[data-wedge], .diorama-datum[data-source]")) button.disabled = Boolean(v.chartPurchase || a)
    el("axis-note").textContent = a ? "Local UP · fixed Post retained" : "Fixed Post · +Y · YELLOW"
    el("section-note").textContent = a?.office === "section" ? sections.slice : isCab(v) ? el("cab-case").querySelector(`[value="${v.cabCase}"]`).textContent : sections[v.section]
    el("angle").textContent = `${degrees(a ? a.angle : v.yaw - exterior.yaw).toFixed(1)}°`
    el("cab-tools").hidden = !engineering || v.increment !== "c" && !isCab(v)
    el("cab-case").value = v.cabCase
    el("section").setAttribute("aria-pressed", String(v.section !== "open"))
    el("copy").setAttribute("aria-pressed", String(v.copy))
    el("lock").disabled = !v.selected?.point || Boolean(v.lock || v.detached || v.nav || v.chartPurchase || a)
    el("steer").disabled = Boolean(v.chartPurchase || a?.phase === "approaching" ||
      (!engineering && !a && !v.detached && !v.lock))
    if (!engineering) {
      const help = a?.phase === "arrived" ? "Grab and drag sideways to turn from the COB." :
        v.chartPurchase ? "Choose a point on the marked purchase chart." :
        v.detached ? "Grab to continue turning. Return restores the pre-LOCK Regarding." :
        v.lock ? "Wheel or sweep up to approach. Grab sideways to turn from the purchase." :
        "Select a locality, then double-click to LOCK. Trace the projected RAIL to Regard along it."
      const regardingStatus = el("regarding-help")
      const message = notice || help
      if (regardingStatus.textContent !== message) regardingStatus.textContent = message
      el("detach").disabled = !v.lock || !!a
      el("detach").hidden = !["cab:reference/near", "cb:glass/face/0"].includes(v.lock?.source)
      el("course-forward").textContent = station === 0 ? "THROUGH SEVENTH" : "TOWARD SIXTH"
      el("course-forward").disabled = station === 2 || !!a || v.chartPurchase
      el("course-back").disabled = (station === 0 && crossing < 1) || !!a || v.chartPurchase
      const locality = table
        ? {id: table.source, purpose: "Regard the signed Table height and its receiving Line."}
        : stations[station]
      el("station-purpose").textContent = locality.purpose
      el("cob").textContent = a ? "Regard seated ONE" : "Follow the COB"
      el("crossing").textContent = a ? "Change arrived Regarding" : "Flat ⇄ Crossing"
      for (const button of all("[data-aperture]")) {
        if (!a || ["forward", "back", "detach"].includes(button.dataset.aperture)) continue
        button.disabled = a.phase !== "arrived" || !["cob", "crossing"].includes(button.dataset.aperture)
      }
      if (!a) {
        for (const button of all("[data-aperture]:not(#diorama-course-forward, #diorama-course-back, #diorama-detach)")) button.disabled = false
      }
      el("table-places").hidden = !table
      el("assistance-preview").hidden = !table
      el("puff").hidden = entrance === null
      el("puff").textContent = ["First PUFFING", "Second PUFFING", "Read opposed depth", "POOFING FROM WITHIN"][entrance] ?? ""
      el("lanterns").textContent = "Lanterning · " + lanterns.label
      el("footholding").textContent = [lanterns.inscription, lanterns.shoe].filter(Boolean).join(" ")
      for (const button of all("[data-lantern-count]"))
        button.setAttribute("aria-pressed", String(Number(button.dataset.lanternCount) === lanterns.count))
      const entranceText = [
        "Situationing Dollhouse Theatre · Toy Box approach",
        "THIS ONE SOME SUCH QUIET ALCOVE · first screen",
        "THERE · whole WEDGING and second screen comparison",
        "Third signed depth · finite reference planes and reciprocal incidence"
      ][entrance]
      const warrant = assistance ? "YELLOW · assistance/this-extent · Which signed authored interval will you appoint at the Table station?" : null
      el("aperture-reading").textContent = a ?
        (a.phase === "arrived" ? `COB stands FROM ${v.selected.id}. Seated ONE remains addressed.` : "Following the COB") :
        warrant || notice || entranceText || (v.lock ? "Wheel or sweep vertically to bring the LOCK TOWARD HERE." :
          v.detached ? "Drag AROUND ABOUT from the detached purchase." : "Take an addressed purchase within the aperture.")
      const record = {station: locality.id, whatFor: locality.purpose,
        qualification: "View office · constitutional Card and independent FOUR/SIX transform withheld",
        bounds: {SIX: world.six.bounds, FOUR: "YELLOW · no mounted chart transform"},
        aperture, operation, sector: sectorRecord, table, framing: framingOpen ? framing : null,
        lanterning: {count: lanterns.count, source: v.selected?.id, Footings: framing.acquiredFootings,
          appointment: lanterning.id, inscription: lanterns.inscription, shoe: lanterns.shoe ?? null,
          footingLights: lanterning.footingLights},
        entrance: entrance === null ? null : {step: entrance, office: entranceText,
          scope: "Digital approach · Alcove mount and embodied optics YELLOW",
          signedDepth: entrance === 3 ? aperture.signedDepth : null},
        assistance: {address: "rail/assistance-aperture", card: "assistance/this-extent", preview: assistance,
          appointment: null, confirmation: null, exercise: null, scope: "Preview only",
          availability: "YELLOW · Table receiver, constitutional station and signed authored interval not appointed"}}
      el("aperture-record").textContent = JSON.stringify(record, null, 2)
      host.dataset.apertureRecord = JSON.stringify(record)
      canvas.dataset.grab = v.lock ? "approach" : v.detached || a?.phase === "arrived" ? "turn" : ""
      el("rail-trace-surface").hidden = Boolean(v.lock || v.detached || a || v.chartPurchase)
      canvas.dataset.dragging = String(Boolean(drag?.aperture && drag.moved && !drag.cancelled))
    }
    el("near").hidden = el("far").hidden = !v.lock
    el("purchase").classList.toggle("diorama-locked", !!v.lock)
    const cue = el("purchase-cue")
    cue.hidden = !v.selected?.point || Boolean(v.nav || v.chartPurchase || a)
    cue.textContent = v.lock ? (engineering ? "LOCK · Nearer / Farther ↓" : "LOCK · Wheel or sweep") : "Regarding LOCK ↓"
    el("td").setAttribute("aria-pressed", String(v.section === "td"))
    el("flat-disclosure").setAttribute("aria-pressed", String(v.flat === "volume"))
    el("upper").setAttribute("aria-pressed", String(v.body === "upper"))
    el("lower").setAttribute("aria-pressed", String(v.body === "lower"))
    el("standing").value = v.standing ?? ""
    el("partition").value = v.partition ?? ""
    el("light").value = v.light ?? ""
    el("light-ray").disabled = !v.light
    el("light-ray").value = v.lightRay
    el("gallery").value = v.gallery ?? ""
    el("seam").value = v.seam ?? ""
    el("bug").value = v.selected?.id.startsWith("Bug/candidate/") ? v.selected.id : ""
    el("fore").disabled = el("aft").disabled = !v.seam
    el("nav-back").disabled = !v.nav || v.nav.index === 0
    el("nav-next").disabled = !v.nav || v.nav.index === 4
    el("nav-eight").setAttribute("aria-pressed", String(v.nav?.course === 0))
    el("nav-six").setAttribute("aria-pressed", String(v.nav?.course === 1))
    el("return").disabled = !state.previous && !a
    el("notice").textContent = notice
    el("story-tools").inert = Boolean(a)
    el("story-notice").textContent = story.notice ?? ""
    el("slate-form").hidden = !story.hold
    el("hold-slate").disabled = Boolean(story.hold || v.chartPurchase)
    el("near-square").disabled = Boolean(story.hold || v.chartPurchase || a)
    el("release-purchase").hidden = !(story.purchase || purchaseView || story.hold)
    el("inkwell").disabled = !story.sealed.letters || v.chartPurchase
    el("inkwell").setAttribute("aria-pressed", String(inkwell))
    const reading = el("slate-reading")
    reading.hidden = !story.sealed.letters
    if (story.sealed.letters) {
      const nodes = inkwell ? story.sealed.letters.map(letter => {
        const cell = document.createElement("span")
        cell.className = "diorama-letter-cubical"
        cell.dataset.letterId = letter.id
        cell.title = letter.id
        cell.textContent = letter.grapheme
        return cell
      }) : [document.createTextNode(story.sealed.text)]
      reading.replaceChildren(...nodes)
      reading.setAttribute("aria-label", inkwell ? "Ordered Letter CUBICAL references · local mixing comparison" : "Authored Slate revision")
    }
    for (const name of ["increment", "bearing", "wedge"]) {
      for (const button of all(`button[data-${name}]`)) {
        button.setAttribute("aria-pressed", String(button.dataset[name] === (name === "wedge" ? v.selected?.via : v[name])))
      }
    }
    const index = railIndices.get(v.selected?.id)
    // The slider reflects the selected rail address. Non-rail records carry no independent cursor.
    el("rail").value = index ?? 0
    el("station").textContent = index === undefined ? "—" : stationLabel(index)
    el("rail-back").disabled = index === 0
    el("rail-next").disabled = index === rail.length - 1
    const chooser = el("hit-choices")
    chooser.hidden = !choices.length
    chooser.replaceChildren(...choices.map((hit, i) => {
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.hit = i
      button.textContent = hit.id
      return button
    }))
    readback(v)
    schedule()
  }

  function locate(point, clip = false, shown = state.view) {
    const {camera, geometry, width, height} = rendered
    const p = projection(point, camera, width, height)
    const behind = p.depth <= .035
    const delta = subtract(point, camera.eye)
    const finite = Math.hypot(...delta)
    const cut = clip && sectionDistance(point, sectionPlane(shown)) > 1e-7
    const obstruction = !behind && !cut && surfaceHits(geometry, camera.eye, unit(delta), sectionPlane(shown))
      .find(hit => !hit.transparent && hit.distance < finite - .045)
    const outside = p.x < 14 || p.x > width - 14 || p.y < 14 || p.y > height - 14
    return {x: clamp(p.x, 24, width - 24), y: clamp(p.y, 24, height - 24),
      tag: behind ? "behind" : cut ? "sectioned" : obstruction ? "occluded" : outside ? "off-screen" : "visible",
      obstruction: obstruction?.id}
  }

  function position(node, placement) {
    node.style.left = placement.x + "px"
    node.style.top = placement.y + "px"
    node.dataset.visibility = placement.tag
  }

  function schedule() {
    if (animation) return
    animation = requestAnimationFrame(() => {
      animation = null
      if (!drawing) return
      const v = state.view
      const a = v.arriving
      let displayed = v, texture
      if (a) {
        const local = {...v, camera: a.pose.camera}
        flatDrawing.draw(world, local, v.selected)
        const camera = a.mode === "monitor" ? flat.front : a.mode === "monitor-reciprocal" ? flat.reciprocal :
          a.mode === "concave" ? a.pose.camera : null
        displayed = {...v, camera, ...(a.mode.startsWith("monitor") ? {increment: "c", section: "open"} :
          a.mode === "convex" ? {increment: a.office === "six" ? "b" : a.office === "cab" ? "c" : "a",
            ...(a.office === "ground" ? ground : {}), ...(a.office === "section" ? {section: "slice", increment: "b"} : {})} : {})}
        flatInk.drawImage(flatImage, 0, 0, 512, 512)
        // The Inscriptioning reads along the signed UP/RIGHT axes of the finite monitor patch.
        flatInk.fillStyle = "#14242c"
        flatInk.fillRect(0, 470, 512, 42)
        flatInk.fillStyle = "#ffe4bd"
        flatInk.font = "600 15px system-ui"
        flatInk.textAlign = "center"
        flatInk.fillText(`THIS ONE COB · ${a.phase === "arrived" ? "FROM" : "TOWARD"} ${v.selected.id}`, 256, 496)
        texture = {...flat, image: flatPanel}
      }
      rendered = drawing.draw(world, displayed, v.selected ?? {}, texture)
      if (v.section === "td" && rendered) {
        const ids = new Set(rendered.geometry.paths.map(p => p.id))
        host.dataset.tdCutFaces = comparisons.section.finite_sections.filter(cut => ids.has(cut.face)).length
      } else delete host.dataset.tdCutFaces
      if (!rendered) return
      for (const [id, label, point] of [
        ["zero", "ZERO", world.fixed.zero_one[0]],
        ["up", "+Y UP", world.fixed.post[1]],
        ["longhouse", "LONGHOUSE UP OVER", guide.points[1]],
      ]) {
        const datum = el(id), placement = locate(point)
        position(datum, placement)
        const text = placement.tag === "visible" ? label : `${label} · ${placement.tag}`
        datum.textContent = text
        datum.title = `${text} [${coordinate(point)}]`
      }

      if (a) {
        const observer = rendered.camera, vector = subtract(flat.center, observer.eye)
        const occlusion = surfaceHits(rendered.geometry, observer.eye, unit(vector), sectionPlane(displayed))
          .find(hit => !hit.transparent && hit.distance < Math.hypot(...vector) - 1e-5)
        const humanStanding = locate(human, false, displayed)
        host.dataset.seatedVisibility = humanStanding.tag
        if (a.aim === "human" && a.mode === "concave") {
          el("ball-reading").textContent = humanStanding.obstruction ?
            `Seated ONE remains at its source · occluded by ${humanStanding.obstruction}.` :
            `Seated ONE remains at its source · ${humanStanding.tag} from alongside the COB.`
        }
        host.dataset.flatRegarding = JSON.stringify({source: v.selected.id, revision: v.selected.revision,
          camera: a.pose.camera, face: flat.id, side: Math.sign(-dot(vector, flat.normal)),
          fiducials: flat.fiducials.map(point => projection(point, observer, rendered.width, rendered.height)),
          occlusion: occlusion?.id ?? null})
        if (a.mode.startsWith("monitor")) {
          el("ball-reading").textContent = occlusion ?
            `Flat monitor · ${v.selected.id} · occluded by ${occlusion.id}` :
            `Flat monitor · ${v.selected.id} · the same Regarding from alongside the COB`
        }
      } else {
        delete host.dataset.flatRegarding
        delete host.dataset.seatedVisibility
      }
      const selected = v.selected
      const target = el("target")
      target.hidden = !selected?.point
      let anchorText = "Take a WEDGE or select a surface or trace within the Square."
      const camera = rendered.camera
      if (selected?.point) {
        const placement = locate(selected.point, selected.clip, displayed)
        position(target, placement)
        if (!engineering && placement.tag !== "visible") el("purchase-cue").hidden = true
        position(el("purchase-cue"), {...placement, x: clamp(placement.x, 84, rendered.width - 84),
          y: clamp(placement.y + 34, 60, rendered.height - 48)})
        const direction = unit(subtract(selected.point, camera.eye))
        anchorText = `Source pointer · ${placement.tag}${placement.obstruction ? " by " + placement.obstruction : ""} · bearing [${coordinate(direction)}]`
      } else if (selected) anchorText = "Source record · local material-to-World placement YELLOW."
      if (anchorText !== lastAnchor) {
        lastAnchor = anchorText
        el("anchor").textContent = anchorText
      }
      host.dataset.regarding = JSON.stringify({eye: camera.eye, forward: camera.forward, right: camera.right, up: camera.up,
        lens: camera.lens, target: v.detached?.point ?? selected?.point ?? null, selected, section: v.section, lock: v.lock, travel: v.travel})
      if (!engineering) {
        const forward = apertureIncidence(aperture.reference, camera.eye, camera.forward)
        const reversed = apertureIncidence(aperture.reference, add(camera.eye, scale(camera.forward,
          forward.depth === undefined ? 0 : forward.depth + 1)), scale(camera.forward, -1))
        host.dataset.signedAperture = JSON.stringify({reference: aperture.reference.source,
          forward, reversed, projection: projection(aperture.reference.center, camera, rendered.width, rendered.height)})
      }
      if (!engineering) furnishEdgeAndTrace(displayed)
      host.dataset.ready = "true"
      el("render-status").hidden = true
    })
  }

  function furnishEdgeAndTrace(displayed) {
    const {camera, width, height} = rendered
    const lensCenter = projection(sectorCenter, camera, width, height)
    const sectorSelected = sectors.find(facet => facet.id === state.view.selected?.id)
    for (const button of all("[data-sector]")) {
      const i = Number(button.dataset.sector), [x, y] = edgePositions[i]
      button.style.left = `${x}%`
      button.style.top = `${y}%`
      button.setAttribute("aria-pressed", String(sectorSelected === sectors[i]))
      button.disabled = Boolean(state.view.chartPurchase || state.view.arriving)
    }
    sectorRecord = sectorSelected && {
      source: sectorSelected.id, revision: sectorSelected.revision, sectors: sectorSelected.sectors,
      span: sectorSelected.stations, original: sectorSelected.original.frame, corrected: sectorSelected.frame,
      mapping: {order: "Clockwise from top left · trial", aperturePercent: edgePositions[sectorSelected.sectors[0]]},
      projectedCenter: lensCenter, projectedFacet: projection(sectorSelected.frame.origin, camera, width, height),
      signedIncidence: dot(camera.forward, sectorSelected.frame.normal),
      eye: camera.eye, ray: camera.forward, authority: "Regarding only · shell outward and embodied fit YELLOW"
    }
    const record = el("roundabout-record")
    if (record) record.textContent = sectorRecord ? JSON.stringify(sectorRecord, null, 2) : ""
    host.dataset.sectorRecord = JSON.stringify(sectorRecord ?? null)
    const surface = el("rail-trace-surface")
    if (drag?.rail || surface.hidden) return
    const strips = []
    for (let index = railStart; index < railEnd; index++) {
      const chord = railChord(rendered, displayed, rail[index].point, rail[index + 1].point)
      if (chord.reason) continue
      const strip = document.createElement("span")
      const [[x, y]] = chord.points
      const angle = Math.atan2(chord.vector[1], chord.vector[0])
      strip.style.cssText = `left:${x}px;top:${y - 7}px;width:${chord.length}px;transform:rotate(${angle}rad)`
      strips.push(strip)
    }
    surface.replaceChildren(...strips)
  }

  function options(id, entries, empty) {
    if (empty) entries = [["", empty], ...entries]
    el(id).replaceChildren(...entries.map(([value, label]) => new Option(label, value)))
  }
  options("standing", Object.entries(comparisonLabels), "Choose EIGHTH bearing")
  options("partition", [["Z", "Z = −2.50"], ["X", "X = 4.50"]], "Whole EIGHT")
  options("light", comparisons.lighting.beams.map(b => [b.id, b.id.replace("LIGHT/center", "Lower").replace("LIGHT/forward-side", "Forward-side")]), "Choose TF probe")
  options("light-ray", comparisons.lighting.beams[0].rays.map((r, i) => [i, `Ray ${i + 1} · ${r.order.join(", ")}`]))
  options("gallery", [...comparisons.gallery, ...comparisons.planes, comparisons.next_square].map(p => [p.id, p.id]), "Choose Gallery or Square")
  options("seam", comparisons.seams.map(s => [s.id, `/${s.index} · ${s.id}`]), "Choose native seam")
  options("bug", comparisons.lighting.Bug_purchases.map(b => [b.id, b.rail.split("/").at(-1)]), "ONE · native default")

  for (const group of [...groups, {name: "90544 fixed source comparisons", entries: comparisonSources.slice(0, 2)}]) {
    if (group.name === "RAIL LINE addresses") continue
    const section = document.createElement("section")
    const heading = document.createElement("h3"), controls = document.createElement("div")
    heading.textContent = group.name
    controls.className = "diorama-controls"
    for (const source of group.entries) {
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.source = source.id
      button.textContent = source.label
      controls.append(button)
    }
    section.append(heading, controls)
    el("witnesses").append(section)
  }

  function activateButton(button, activation) {
    if (button.dataset.sector !== undefined) return selectSector(button, activation)
    const id = button.dataset.locality
    const sample = rail[railIndices.get(id)]
    activate(addressed(byId.get(id), {point: sample.point, revision: railRevision,
      frame: {origin: sample.point, u: sample.tangent, up: sample.up}}), activation)
  }

  for (const button of all("[data-locality], [data-sector]")) {
    on(button, "keydown", event => {
      if (button.dataset.locality && ["ArrowUp", "ArrowDown"].includes(event.key) && !drag) {
        const v = state.view
        if (v.lock || v.detached || v.arriving || v.chartPurchase || !rendered) return
        event.preventDefault()
        const n = railIndices.get(v.selected?.id) ?? railStart
        const next = n + (event.key === "ArrowUp" ? 1 : -1)
        const edge = next >= railStart && next <= railEnd && railChord(rendered, v, rail[n].point, rail[next].point)
        if (edge && !edge.reason) return trace(next)
        notice = edge?.reason ?? "The signed RAIL interval ends here."
        return update()
      }
      if (!["Enter", " "].includes(event.key) || event.repeat || drag) return
      event.preventDefault()
      if (!state.view.chartPurchase && !state.view.arriving) activateButton(button, {channel: "keyboard"})
    })
  }

  on(host, "click", event => {
    const button = event.target.closest("button")
    if (!button) return
    const data = button.dataset, v = state.view
    if (!engineering && button.closest("#diorama-views, #diorama-ball, #diorama-90544, #diorama-trace, #diorama-source-addresses, #diorama-cab-tools")) return
    if (!engineering && !v.chartPurchase) {
      if (data.lanternCount && !v.arriving) {
        const next = lanterningAppointment(lanterning, Number(data.lanternCount))
        if (!next) return
        lanterns = next
        return update()
      }
      if (data.aperture && !v.arriving) return apertureAction(data.aperture)
      if (data.tableHeight && table && !v.arriving) return showTable(Number(data.tableHeight))
    }
    if (v.chartPurchase && data.hit === undefined) {
      if (["return", "cancel-purchase"].includes(data.action)) releasePurchase()
      return
    }
    if (data.action === "field-reciprocal") {
      fieldReciprocal = !fieldReciprocal
      return fieldside()
    }
    if (data.action === "table-trial") {
      notice = "YELLOW · No registered RAIL join or receiving support at the Table. The closest engineering sample is /036."
      return update()
    }
    if (data.action === "follow") return follow()
    if (v.arriving) {
      const a = v.arriving
      if (data.aperture === "crossing" && a.phase === "arrived") {
        const modes = ["concave", "convex", "monitor", "monitor-reciprocal"]
        return dispatch({type: "arrival", patch: {mode: modes[(modes.indexOf(a.mode) + 1) % modes.length]}})
      }
      if (data.aperture === "cob" && a.phase === "arrived") {
        const aim = a.aim === "human" ? "onward" : "human"
        return dispatch({type: "arrival", patch: {aim, angle: 0, pose: arrivedPose(a, 0, aim)}})
      }
      if (data.action === "return") return returnRegarding()
      if (data.ball) return dispatch({type: "arrival", patch: {mode: data.ball,
        ...(data.ball === "convex" ? {office: "eight"} : {})}})
      if (data.turn) return turn(Number(data.turn) * keyboardTurn)
      if (data.office) {
        if (data.office === "section") return dispatch({type: "arrival", patch: {office: "section", mode: "convex"}})
        const mode = data.office === "around" ? "concave" : data.office === "cab" ? "monitor" : "convex"
        return dispatch({type: "arrival", patch: {office: data.office, mode}})
      }
      if (a.phase === "arrived" && ["regard-departure", "regard-human"].includes(data.action)) {
        const requested = data.action === "regard-departure" ? "departure" : "human"
        const aim = a.aim === requested ? "onward" : requested
        return dispatch({type: "arrival", patch: {aim, angle: 0, pose: arrivedPose(a, 0, aim)}})
      }
      return
    }
    if (data.increment) return view({increment: data.increment, bearing: "exterior",
      section: data.increment === "b" ? "slice" : "open"})
    if (data.bearing) return view({bearing: data.bearing, ...(data.bearing === "ground" ? ground :
      data.bearing === "exterior" ? exterior : {})})
    if (data.body) return view({bearing: "exterior", increment: "a", body: data.body,
      section: v.section === "td" ? "td" : "open", camera: v.section === "td" ? v.camera : null})
    if (data.nav !== undefined) return navigate(Number(data.nav), v.nav?.index ?? 0, "course comparison")
    if (data.seamView && v.seam) return seamRegarding(v.seam, data.seamView)
    if (data.locality || data.sector !== undefined) {
      const activation = {channel: event.detail === 0 ? "keyboard" : event.pointerType || "mouse", count: event.detail}
      return activateButton(button, activation)
    }
    if (data.source) return choose(data.source)
    if (data.wedge) {
      if (suppressWedgeClick === data.wedge && event.detail !== 0) {
        suppressWedgeClick = null
        return
      }
      return trace(wedges.get(data.wedge).interval[0], data.wedge)
    }
    if (data.hit !== undefined && choices[data.hit]) return takeHit(choices[data.hit])
    switch (data.action) {
      case "section": return view({bearing: isCab(v) ? "exterior" : v.bearing,
        section: {open: "slice", slice: "closed", closed: "open", td: "slice"}[v.section]})
      case "td": return v.section === "td" ? dispatch({type: "return"}) :
        view({bearing: "exterior", increment: "a", section: "td", body: v.body,
          camera: look([-10, 5.55, 1.75], [5.2, 3.2, -2.5], 2.35)})
      case "disclose": {
        const flat = v.flat === "monitor" ? "volume" : "monitor"
        return view({bearing: "exterior", increment: "c", section: "open", flat,
          camera: look([3, 2.4, 3.5], world.cab.target, 2.75)})
      }
      case "rotation-next": {
        const index = v.rotation?.order === "HERE–THERE" ? (v.rotation.index + 1) % 9 : 0
        return rotation("HERE–THERE", index)
      }
      case "rotation-back": {
        const index = v.rotation?.order === "THERE–HERE" ? (v.rotation.index + 1) % 9 : 0
        return rotation("THERE–HERE", index)
      }
      case "nav-back": return navigate(v.nav.course, v.nav.index - 1, "reciprocal")
      case "nav-next": return navigate(v.nav.course, v.nav.index + 1, "forward")
      case "purchase-focus": return el(v.lock ? "near" : "lock").focus()
      case "near-square":
        purchaseView = true
        return presentPurchase(registration.near.id)
      case "hold-slate":
        return requestStory("hold_slate", {source: registration.slate.id, source_revision: registration.slate.revision}, () => {
          const slate = registration.slate
          view({bearing: "exterior", increment: "c", section: "open", camera: look(world.cab.eye, slate.point, 1.6),
            selected: addressed({...slate, label: "Windbag Keyboard Slate"}, {revision: slate.revision})})
          el("slate-form").hidden = false
          el("slate-form").querySelector("input").focus()
        })
      case "cancel-purchase": return releasePurchase()
      case "inkwell":
        inkwell = !inkwell
        return update()
      case "copy": return view({increment: "b", copy: !v.copy})
      case "lock": return attemptLock()
      case "near": return approach(keyboardNear)
      case "far": return approach(-keyboardNear)
      case "return": return dispatch({type: "return"})
      case "rail-back": return trace((railIndices.get(v.selected?.id) ?? 1) - 1)
      case "rail-next": return trace((railIndices.get(v.selected?.id) ?? -1) + 1)
    }
  })
  on(el("standing"), "change", event => {
    const pose = comparisons.standings.find(s => s.id === event.target.value)
    if (!pose) return view(localView)
    const record = byId.get("cb:yt-pipe/outer/28-29/2-3")
    view({...localView, light: state.view.light, lightRay: state.view.lightRay, standing: pose.id, camera: look(pose.eye, pose.target, 1.6),
      selected: addressed(record, {point: pose.target, clip: true})})
  })
  on(el("partition"), "change", event => view({partition: event.target.value || null}))
  on(el("light"), "change", event => {
    const light = event.target.value
    if (!light) return view(localView)
    const beam = comparisons.lighting.beams.find(b => b.id === light)
    const {standing, camera, selected} = state.view
    view({...localView, light, standing, camera: standing ? camera : look([6.6, 4.8, 2.75], [3, 1.65, -1.8], 2.5),
      ...(standing ? {selected} : {
      selected: addressed({id: beam.parent_section, label: light, point: comparisons.lighting.emitter_and_receiver.origin})})})
  })
  on(el("light-ray"), "change", event => dispatch({type: "light-ray", index: Number(event.target.value)}))
  on(el("gallery"), "change", event => {
    const record = byId.get(event.target.value)
    if (!record) return view(localView)
    const part = record.raw
    const eye = part.face_on_eye ?? [4.25, 2.9, -.5]
    view({...localView, gallery: part.id, camera: look(eye, part.origin, 1.7), selected: addressed(record)})
  })
  on(el("seam"), "change", event => {
    if (event.target.value) seamRegarding(event.target.value, "fore")
    else view(localView)
  })
  on(el("bug"), "change", event => {
    const record = byId.get(event.target.value)
    if (record) view({...localView, selected: addressed(record, {clip: true})})
    else view(localView)
  })
  on(el("rail"), "input", event => trace(Number(event.target.value)))
  on(el("cab-case"), "change", event => {
    if (modes.includes(event.target.value)) view({bearing: state.view.bearing === "approach" ? "approach" : "cab",
      cabCase: event.target.value})
  })
  on(el("slate-form"), "submit", event => {
    event.preventDefault()
    const form = event.currentTarget
    requestStory("seal", {text: new FormData(form).get("slate[text]")}, () => {
      form.reset()
      inkwell = false
    })
  })
  on(el("address-form"), "submit", event => {
    event.preventDefault()
    const values = new FormData(event.target)
    const record = address(world, ["x", "y", "z"].map(axis => Number(values.get(`address[${axis}]`))))
    if (record) {
      byId.set(record.id, record)
      selection(record)
    }
  })

  let suppressApertureClick = false
  on(canvas, "click", event => {
    if (suppressApertureClick && event.detail !== 0) {
      suppressApertureClick = false
      return
    }
    const r = canvas.getBoundingClientRect()
    const pixel = [event.clientX - r.left, event.clientY - r.top]
    if (!engineering && state.view.lock && event.detail >= 2) return
    selectAt(...pixel, {channel: event.pointerType || "mouse", count: event.detail, pixel})
  })
  const keyboard = event => {
    if (drag) return
    if (["ArrowLeft", "ArrowRight"].includes(event.key)) {
      event.preventDefault()
      turn(event.key === "ArrowRight" ? keyboardTurn : -keyboardTurn)
    } else if (event.currentTarget === canvas && event.key === "Enter" && rendered) {
      event.preventDefault()
      selectAt(rendered.width / 2, rendered.height / 2, {channel: "keyboard"})
    } else if (["+", "=", "-"].includes(event.key) && state.view.lock) {
      event.preventDefault()
      approach(event.key === "-" ? -keyboardNear : keyboardNear)
    }
  }
  const steer = el("steer")
  for (const node of [canvas, steer, el("near"), el("far")]) on(node, "keydown", keyboard)
  on(engineering ? el("near") : canvas, "wheel", event => {
    if (drag || !state.view.lock || event.ctrlKey) return
    const pixels = event.deltaY * (event.deltaMode === 1 ? 16 : event.deltaMode === 2 ? el("square").clientHeight : 1)
    if (!pixels) return
    event.preventDefault()
    approach(-pixels * wheelGain)
  }, {passive: false})

  function localPixel(event) {
    const box = canvas.getBoundingClientRect()
    return [event.clientX - box.left, event.clientY - box.top]
  }
  function traceHit(view, standing, pixel, first, last) {
    const hits = [], refusals = []
    for (let i = first; i <= last; i++) {
      const hit = railPurchase(view, standing, rail, i, pixel)
      if (hit.reason) refusals.push(hit.reason)
      else hits.push(hit)
    }
    hits.sort((a, b) => a.gap - b.gap)
    const closest = hits[0]
    if (!closest) return {reason: refusals.find(reason => reason.includes("occluded")) ??
      "The pointer left the connected, visible RAIL interval."}
    if (hits.some(hit => Math.abs(hit.index - closest.index) > 1 && hit.gap < closest.gap + 1 &&
        hit.t > .05 && hit.t < .95 && closest.t > .05 && closest.t < .95)) {
      return {reason: "Multiple disconnected RAIL chords meet this purchase."}
    }
    return closest
  }

  if (!engineering) {
    const surface = el("rail-trace-surface")
    const begin = event => {
      if (drag || !event.isPrimary || event.button !== 0 || !rendered) return
      suppressApertureClick = false
      const v = state.view
      if (v.chartPurchase) return
      const pixel = localPixel(event)
      const hit = !v.lock && !v.detached && !v.arriving ? traceHit(rendered, v,
        pixel, railStart, railEnd - 1) : null
      const mode = v.lock ? "locked" : v.detached || v.arriving?.phase === "arrived" ? "turn" :
        hit && !hit.reason ? "trace" : null
      drag = {id: event.pointerId, aperture: mode ?? "pending", x: event.clientX, y: event.clientY,
        width: canvas.clientWidth, origin: state, operation, notice, choices, angle: 0, moved: false,
        captureTarget: mode ? event.currentTarget : null,
        rail: mode === "trace" ? {view: rendered, interval: pilot.entries, current: hit, source: hit} : null}
      if (mode) {
        canvas.focus({preventScroll: true})
        event.currentTarget.setPointerCapture(event.pointerId)
      }
    }
    on(canvas, "pointerdown", begin)
    on(surface, "pointerdown", begin)
    on(surface, "click", event => {
      if (suppressApertureClick) {
        suppressApertureClick = false
        return
      }
      if (!rendered) return
      const pixel = localPixel(event)
      const hit = traceHit(rendered, state.view, pixel, railStart, railEnd - 1)
      if (!hit.reason) activate(sourceFromTrace(hit), {channel: event.pointerType || "mouse", pixel, count: event.detail})
    })
  }
  let suppressWedgeClick = null
  for (const button of all("[data-wedge]")) {
    on(button, "pointerdown", event => {
      if (drag || !event.isPrimary || event.button !== 0 || state.view.chartPurchase) return
      suppressWedgeClick = null
      const wedge = wedges.get(button.dataset.wedge), [start, end] = wedge.interval
      const index = railIndices.get(state.view.selected?.id)
      drag = {id: event.pointerId, x: event.clientX, width: el("square").clientWidth,
        origin: state, wedge, start, end, index: index >= start && index <= end ? index : start}
      button.setPointerCapture(event.pointerId)
    })
  }
  function restoreDrag() {
    state = drag.origin
    const snapshot = drag.aperture ? drag : null
    if (snapshot) ({operation, notice, choices} = snapshot)
  }

  function sourceFromTrace(hit) {
    const id = hit.pair[hit.t < .5 ? 0 : 1]
    return addressed(byId.get(id), {point: hit.point, revision: railRevision, clip: true,
      frame: {origin: hit.point, u: hit.tangent, up: hit.up}})
  }

  function tracePilot(active, event) {
    const {view, source, current} = active.rail
    const pixel = localPixel(event)
    const next = traceHit(view, active.origin.view, pixel,
      Math.max(railStart, current.index - 1), Math.min(railEnd - 1, current.index + 1))
    const refusal = next.reason ?? null
    if (!refusal) {
      active.rail.current = next
      const selection = sourceFromTrace(next)
      state = transition(active.origin, {type: "select", source: selection, remember: true})
    }
    const target = active.rail.current
    operation = {command: "Projected RAIL Regarding", interval: active.rail.interval,
      from: source.pair, pair: target.pair, t: target.t, revision: railRevision,
      target: target.point, orderedTangent: target.tangent, up: target.up,
      signedProgress: target.progress - source.progress, signedStep: target.progress - current.progress, progress: target.progress,
      projectedChord: target.chord.vector, eye: view.camera.eye, forward: view.camera.forward,
      right: view.camera.right, cameraUp: view.camera.up, aperture: aperture.reference,
      requestedPixel: pixel, refusal, authority: "Regarding only"}
    notice = refusal ?? ""
    update()
  }

  function cancelDrag() {
    if (!drag || drag.cancelled) return
    restoreDrag()
    drag.cancelled = true
    lastActivation = null
    update()
  }

  on(window, "pointerdown", event => {
    if (drag?.aperture && event.pointerId !== drag.id) cancelDrag()
  }, {capture: true})

  on(window, "keydown", event => {
    if (event.key !== "Escape") return
    if (drag) {
      cancelDrag()
    } else if (state.view.arriving) returnRegarding()
    else if (purchaseView || story.purchase || story.hold) releasePurchase()
  })
  on(steer, "pointerdown", event => {
    if (drag || !event.isPrimary || event.button !== 0) return
    event.preventDefault()
    steer.focus({preventScroll: true})
    steer.setPointerCapture(event.pointerId)
    drag = {id: event.pointerId, x: event.clientX, width: el("square").clientWidth, origin: state, angle: 0}
  })
  on(window, "pointermove", event => {
    if (drag?.id !== event.pointerId || drag.cancelled) return
    const distance = event.clientX - drag.x
    if (drag.aperture === "pending") {
      if (Math.hypot(distance, event.clientY - drag.y) >= grabThreshold) cancelDrag()
      return
    }
    if (drag.aperture === "trace") {
      if (Math.hypot(distance, event.clientY - drag.y) < 3 && !drag.moved) return
      drag.moved = true
      return tracePilot(drag, event)
    }
    if (drag.aperture === "locked") {
      const dy = event.clientY - drag.y
      if (Math.hypot(distance, dy) < grabThreshold) return
      drag.aperture = Math.abs(dy) > Math.abs(distance) && event.pointerType === "touch" ? "approach" : "turn"
    }
    if (drag.aperture === "approach") {
      const sweep = drag.y - event.clientY
      if (Math.abs(sweep) < 8 && !drag.moved) return
      drag.moved = true
      drag.sweep = sweep * wheelGain
      state = transition(drag.origin, {type: "approach", distance: drag.sweep})
      return update()
    }
    if (drag.aperture && Math.abs(distance) < grabThreshold && !drag.moved) return
    if (drag.aperture) drag.moved = true
    if (drag.wedge) {
      if (Math.abs(distance) < grabThreshold && !drag.moved) return
      drag.moved = true
      drag.target = clamp(drag.index + Math.round(distance * (drag.end - drag.start) / drag.width * 4),
        drag.start, drag.end)
      state = drag.origin
      trace(drag.target, drag.wedge.id)
      return
    }
    drag.angle = distance * 2 * Math.PI / drag.width
    if (drag.aperture === "turn") {
      restoreDrag()
      const boundedAngle = clamp(drag.angle, -grabLimit, grabLimit)
      const command = turnCommand(drag.origin, boundedAngle, drag.angle)
      if (command?.type === "detached-turn") return applyTurn(command)
      if (command) state = transition(drag.origin, command)
      return update()
    }
    const command = turnCommand(drag.origin, drag.angle)
    state = command ? transition(drag.origin, command) : drag.origin
    update()
  })
  for (const eventName of ["pointerup", "pointercancel", "lostpointercapture"]) {
    on(window, eventName, event => {
      if (drag?.id !== event.pointerId) return
      // Chromium may deliver the preceding gesture's release after a new down.
      if (eventName === "lostpointercapture" && (!drag.moved || drag.captureTarget !== event.target || event.target.hasPointerCapture?.(event.pointerId))) return
      const completed = drag
      const keepPreview = eventName === "pointerup" && !completed.cancelled &&
        (completed.aperture === "turn" || completed.aperture === "trace")
      if (!keepPreview) restoreDrag()
      drag = null
      if (completed.aperture && (completed.moved || completed.cancelled)) {
        suppressApertureClick = true
        lastActivation = null
        if (completed.aperture === "approach" && eventName === "pointerup" && !completed.cancelled) return approach(completed.sweep)
      }
      if (completed.wedge && (completed.moved || completed.cancelled)) {
        suppressWedgeClick = completed.wedge.id
        if (eventName === "pointerup" && !completed.cancelled) return trace(completed.target, completed.wedge.id)
      }
      if (eventName === "pointerup" && completed.angle && !completed.cancelled && !keepPreview) turn(completed.angle)
      else update()
    })
  }
  on(window, "blur", event => {
    if (event.target !== window || !drag) return
    restoreDrag()
    if (drag.aperture && drag.moved) suppressApertureClick = true
    if (drag.wedge && drag.moved) suppressWedgeClick = drag.wedge.id
    drag = null
    update()
  })

  try {
    drawing = renderer(canvas)
    host.append(flatImage)
    flatDrawing = renderer(flatImage)
  } catch (error) {
    console.warn("Diorama rendering unavailable", error)
  }
  if (!drawing) el("render-status").textContent = "WebGL is unavailable. Addressed witnesses remain available."
  const observer = new ResizeObserver(schedule)
  observer.observe(canvas)
  fieldside()
  update()

  return {
    refreshFieldside() {
      // LiveView patches can remove client-only data attributes from the ignored root.
      if (!host.hasAttribute("data-fieldside")) fieldside()
    },
    sync() {
      storyPending = false
      requestStory("sync")
    },
    destroy() {
      controller.abort()
      observer.disconnect()
      cancelAnimationFrame(animation)
      cancelAnimationFrame(followAnimation)
      flatDrawing?.destroy()
      flatImage.remove()
      drawing?.destroy()
    },
  }
}
