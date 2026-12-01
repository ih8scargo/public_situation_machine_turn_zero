import {addressAt, currentTerm, present} from "./model.mjs"
import {moveNavigation, reading} from "./computation.mjs"
import {depart, opportunity} from "./inhabit.mjs"
import {executiveReadiness, harborReadback} from "./harbor.mjs"
import {transverseRibbon} from "./reciprocal.mjs"

const $ = id => document.getElementById(id)
export const installAppliance = state => ({...state, appliance: {relation: "HERE ALONGSIDE", chain: null, workingFrom: null}})

export function moveCob(state, geometry, destination) {
  if (!state.aboard || state.computing.operation || !["well", "here"].includes(destination)) return state
  const seam = transverseRibbon(geometry)
  const about = destination === "well" ? "FROM-STANDING" : "HERE ALONGSIDE"
  return {...state, appliance: {...state.appliance, relation: about,
    chain: destination === "well" ? {from: seam.center, toward: seam.groundCenter, source: seam.id,
      drawn: null, scope: "Chaining correspondence · paid-out length unappointed"} : null},
  cob: {...state.cob, side: about}}
}

export function reStandCob(state) {
  if (!state.aboard || state.computing.operation) return state
  return {...present(state, "Globular"), appliance: {...state.appliance, relation: "RE-STANDING", chain: null},
    cob: {...state.cob, ready: true, side: "HERE ALONGSIDE"}}
}

export function bringFileForward(state, geometry) {
  const {term, target} = reading(state, geometry)
  if (!state.aboard || !term?.extent || currentTerm(state) || state.computing.operation) return state
  const next = moveCob(state, geometry, "here")
  return {...next, appliance: {...next.appliance, workingFrom: {term: term.id, revision: term.revision,
    pocket: target.key, extent: term.extent.id, source: term.source?.id ?? term.material,
    table: geometry.composition.things.find(thing => thing.id === "table").anchor}}}
}

export function applianceReading(state, geometry) {
  const locality = reading(state, geometry)
  const offer = opportunity(state, geometry)
  const target = addressAt(geometry, state.view.index)
  const term = currentTerm(state)
  const localHeld = Boolean(term && state.held.pocket === locality.target?.key)
  const presentTerm = locality.term
  const conditionable = Boolean(presentTerm?.staging || presentTerm?.footing ||
    ["standing PRETEND", "computational STANDING PRETEND"].includes(presentTerm?.status))
  const about = state.appliance.relation
  const work = state.computing.operation
  const berth = !state.aboard ? "aboard" : work ? "working" : localHeld && state.view.presentation === "Square"
    ? (term.text.trim() || term.inputMode === "well" ? "confirm" : "held") :
    locality.room ? "fashion" : "regard"
  const ready = executiveReadiness(state)
  return {berth, localHeld, conditionable, about, work: work?.kind ?? null,
    opening: offer.address && {id: offer.address.key, ordinal: offer.address.ordinal + 1, level: offer.address.turn,
      source: offer.address.source.id, point: offer.address.edge},
    locality: locality.id, material: presentTerm?.id ?? null, room: locality.room?.id ?? null,
    receiving: presentTerm?.fashioning?.receivingRoom ?? null,
    seat: geometry.operating.datum.seat, cylinder: target.helicalPoint, cylinderIndex: target.index,
    pocket: locality.target?.key ?? null, phase: term || work ? state.view.presentation : "Globular", ready,
    chain: state.appliance.chain, workingFrom: state.appliance.workingFrom, cob: state.cob.id}
}

function takeRim(node, turn) {
  let gesture = null
  node.addEventListener("pointerdown", event => {
    if (!event.isPrimary || event.button !== 0) return
    const rect = node.getBoundingClientRect()
    const angle = point => Math.atan2(point.clientY - rect.y - rect.height / 2, point.clientX - rect.x - rect.width / 2)
    gesture = {id: event.pointerId, angle, last: angle(event), distance: 0}
    node.setPointerCapture(event.pointerId)
  })
  node.addEventListener("pointermove", event => {
    if (gesture?.id !== event.pointerId) return
    const angle = gesture.angle(event)
    const delta = ((angle - gesture.last + 3 * Math.PI) % (2 * Math.PI)) - Math.PI
    gesture.last = angle
    gesture.distance += delta
    if (Math.abs(gesture.distance) < .46) return
    const direction = Math.sign(gesture.distance)
    gesture.distance -= direction * .46
    turn(direction)
  })
  for (const type of ["pointerup", "pointercancel", "lostpointercapture"]) {
    node.addEventListener(type, () => { gesture = null })
  }
  node.addEventListener("keydown", event => {
    if (!["ArrowLeft", "ArrowRight"].includes(event.key)) return
    event.preventDefault()
    turn(event.key === "ArrowRight" ? 1 : -1)
  })
}

export function connectAppliance({geometry, read, apply, inspect, currentScene}) {
  const main = $("human-appliance")
  const aperture = $("diorama")
  const body = $("human-cob")
  const {pathname} = location
  const retained = pathname + "?at-rest&witness"
  $("human-engineering").href = retained
  main.hidden = false
  document.querySelector("main").classList.add("human-composition")

  const place = (into, ...ids) => $(into).append(...ids.map(id => $(id)))
  const detail = id => $(id).closest("details")
  aperture.before($("human-heading"))
  place("human-heading", "human-geometry")
  aperture.append($("human-face-controls"))
  $("human-face-controls").hidden = false
  place("human-opening-action", "mobile-room", "mobile-level")
  place("human-navigation", "mobile-back", "mobile-next")
  place("human-well-actions", "mobile-well", "mobile-draw", "mobile-read-source")
  place("human-seam", "mobile-seam")
  place("human-files", "mobile-files")
  place("human-work", "mobile-editor")
  $("mobile-text-label").after($("human-footing-inline"))
  place("human-footing-inline", "harbor-stage-foot", "harbor-confirm-foot", "harbor-frame-status")
  place("human-adjacent-action", "harbor-adjacent")
  place("human-frame-action", "harbor-green", "harbor-step")
  place("human-material-status", "mobile-action", "harbor-status")
  place("human-table", "mobile-wedge", "harbor-purchase", "mobile-view-gauge")
  place("human-return", "harbor-view-a", "harbor-view-b")
  place("human-condition-results", "harbor-terms-status", "harbor-bugs-status", "harbor-section-status")
  $("human-netting-tools").append(detail("harbor-reference"), detail("harbor-cast"), detail("harbor-run"), detail("harbor-bell"))
  place("human-framing-tools", "harbor-ceiling", "harbor-entry")
  $("human-seam").after($("human-inspection-tools"))
  const regardingTools = detail("outline")
  $("human-inspection-tools").append(regardingTools)
  regardingTools.open = true
  place("human-register", "mobile-readback", "harbor-readback")
  detail("harbor-reference").open = true
  $("mobile-seam").textContent = "TRANSVERSE SEAM · Ribbon passage"
  $("mobile-draw").textContent = "Bring toward here"
  $("mobile-view-gauge").textContent = "Gauge"
  $("harbor-purchase").textContent = "Purchase Surface"
  $("harbor-view-a").textContent = "Offer"
  $("harbor-view-b").textContent = "Harbor"
  $("harbor-step").textContent = "RE-STEP"

  let selectedPanel = ""
  function panel(name) {
    selectedPanel = selectedPanel === name ? "" : name
    for (const office of ["netting", "framing", "inspection"]) {
      $("human-" + office + "-tools").hidden = office !== selectedPanel
    }
    $("human-pick").setAttribute("aria-expanded", String(selectedPanel === "netting"))
    $("human-framing").setAttribute("aria-expanded", String(selectedPanel === "framing"))
  }

  takeRim($("human-rim"), offset => { apply(moveNavigation(read(), geometry, offset)); inspect("ball") })
  $("human-geometry").onclick = () => {
    const toward = currentScene() === "ball" ? "regard" : "ball"
    panel(toward === "regard" ? "inspection" : "")
    inspect(toward === "regard" ? "close-regarding" : toward)
  }
  $("human-pick").onclick = () => {
    panel("netting")
    if (selectedPanel === "netting") inspect("harbor")
  }
  function bringFile() {
    const before = read()
    const next = bringFileForward(before, geometry)
    if (next === before) return
    apply(next)
    $("mobile-cob").click()
    inspect("ball")
  }
  const fileHandle = $("human-bring-file")
  let fileStart = null, fileMoved = false
  fileHandle.onpointerdown = event => {
    if (!event.isPrimary || event.button !== 0) return
    fileStart = event.clientY
    fileMoved = false
    fileHandle.setPointerCapture(event.pointerId)
  }
  fileHandle.onpointerup = event => {
    if (fileStart !== null && fileStart - event.clientY >= 30) {
      fileMoved = true
      bringFile()
    }
    fileStart = null
  }
  fileHandle.onpointercancel = () => { fileStart = null }
  fileHandle.onclick = event => {
    if (!fileMoved || !event.detail) bringFile()
    fileMoved = false
  }
  $("human-framing").onclick = () => panel("framing")
  $("human-depart").onclick = () => apply(depart(read()))
  $("human-restand").onclick = () => {
    $("mobile-editor").hidden = true
    apply(reStandCob(read()))
    inspect("ball")
  }
  $("human-well-open").onclick = () => { apply(moveCob(read(), geometry,
    read().appliance.relation === "FROM-STANDING" ? "here" : "well")); inspect("ball") }

  let down = null, moved = false
  body.addEventListener("pointerdown", event => {
    if (!event.isPrimary || event.button !== 0) return
    moved = false
    down = event.clientY
    body.setPointerCapture(event.pointerId)
  })
  body.addEventListener("pointermove", event => {
    if (down === null || Math.abs(event.clientY - down) < 26 || moved) return
    moved = true
    if (read().aboard) {
      apply(moveCob(read(), geometry, event.clientY > down ? "well" : "here"))
      inspect("ball")
    }
  })
  for (const type of ["pointerup", "pointercancel", "lostpointercapture"]) {
    body.addEventListener(type, () => { down = null })
  }
  body.onclick = event => {
    if (moved && event.detail) { moved = false; return }
    if (!read().aboard) $("mobile-aboard").click()
    else $("mobile-cob").click()
    if (currentScene() === "ball" || currentScene() === "frames") inspect("ball")
  }

  function paint(state) {
    const data = applianceReading(state, geometry)
    const {berth, opening, conditionable, work} = data
    const locality = reading(state, geometry)
    const inWell = data.about === "FROM-STANDING"
    const scene = currentScene()
    main.dataset.scene = scene
    aperture.dataset.scene = scene
    $("geometry").setAttribute("aria-label", scene === "ball"
      ? "Bug-Eyed Regarding Ball and the continuing COB. Choose Material geometry for independent orbit."
      : "ROUNDABOUT material geometry. Drag or use arrow keys to orbit. Scroll or pinch to approach.")
    aperture.dataset.presence = data.about
    aperture.dataset.aboard = String(state.aboard)
    aperture.dataset.working = String(Boolean(work))
    body.dataset.glow = berth
    body.dataset.form = work ? "traversaling" : data.phase.toLowerCase()
    body.setAttribute("aria-label", berth === "aboard" ? "Come aboard with the COB" :
      berth === "working" ? "COB Traversaling" : berth === "regard" ? "COB regards the eligible opening" : "Take the Needle or recover held Stringing")
    body.disabled = Boolean(work) || berth === "regard"
    $("human-identity").textContent = "THIS ONE STEWARDLY CO-CAPTAIN COB"
    $("human-next").textContent = berth === "aboard" ? "Come aboard" : berth === "working" ? "COB Traversaling" : inWell ? "COB alongside the Groundward Well" :
      berth === "confirm" ? "Review and confirm the held material" : berth === "held" ? "Enter Stringing through the Needle" :
      berth === "fashion" ? "Take the Needle" : "Regard the eligible opening"
    $("human-opening").hidden = !state.aboard
    $("human-opening").dataset.glow = opening ? "appointment" : "withheld"
    $("mobile-room").disabled = !opening || Boolean(work)
    $("mobile-room").textContent = opening ? "Furnish ROOMING " + opening.ordinal : "Opening unavailable"
    $("human-opening-where").textContent = opening ? "LEVEL " + (opening.level === 0 ? "ZERO" : opening.level > 0 ? "+" + opening.level : opening.level) :
      opportunity(state, geometry).reason
    $("human-place").textContent = locality.room ? "ROOMING " + locality.room.ordinal + (locality.target ? " · Pocketing " + locality.target.ordinal : "") : "Toy Box · FROM HERE"
    $("human-net-source").textContent = locality.term ? locality.term.text || locality.term.source?.title || "Standing File File" : ""
    $("human-pick").hidden = !conditionable
    $("human-regard").hidden = !state.aboard || !locality.room
    $("human-bring-file").hidden = !conditionable || Boolean(currentTerm(state))
    const currentFeet = state.framework.footings
    $("human-adjacent-action").hidden = !currentFeet.some(footing => footing.pocket === locality.target?.key)
    $("human-pick").dataset.glow = conditionable ? "appointment" : "withheld"
    $("human-well-actions").hidden = !inWell
    $("mobile-draw").disabled = locality.source.id !== "fixture:local-field-note" || Boolean(work || currentTerm(state))
    $("mobile-draw").dataset.glow = $("mobile-draw").disabled ? "withheld" : "appointment"
    $("human-well-open").hidden = !state.aboard
    $("human-well-open").textContent = inWell ? "Return COB toward HERE" : "Bring COB toward the Well"
    $("human-restand").hidden = !state.aboard
    $("human-restand").disabled = Boolean(work) || data.about === "RE-STANDING" && data.phase === "Globular"
    $("human-depart").hidden = !state.aboard
    $("human-geometry").textContent = scene === "ball" ? "Material geometry" : "Return to Ball"
    $("human-frame").hidden = !state.aboard
    $("human-frame").dataset.ready = String(data.ready.ready)
    $("harbor-step").textContent = data.ready.ready ? "RE-STEP" : "Check RE-STEP"
    const readsHarbor = scene === "harbor" || scene === "purchase"
    $("mobile-action").hidden = readsHarbor
    $("harbor-status").hidden = !readsHarbor
    if (!currentTerm(state) && !work && !readsHarbor && inWell) {
      $("mobile-action").textContent = locality.source.id === "fixture:local-field-note"
        ? "Local Field Note selected. Bring its representation through the passage." : "Select the Groundward File or draw it through the passage."
    } else if (!currentTerm(state) && !work && data.about === "RE-STANDING") {
      $("mobile-action").textContent = "COB ready alongside."
    }
    $("human-frame-place").textContent = "Framing " + (state.framework.frameIndex + 1) + " · " + state.framework.footings.length + " Footings · minimum " + state.framework.registers.capacity
    $("human-chain").hidden = !inWell
    $("human-chain").textContent = inWell ? "Chaining · COB alongside the Groundward Well" : ""
    if (data.about === "RE-STANDING" && data.phase === "Globular") $("mobile-editor").hidden = true
    if (work && selectedPanel !== "netting") $("human-inspection-tools").hidden = true
    $("human-readback").textContent = JSON.stringify({...data, harbor: harborReadback(state, geometry).readiness}, null, 2)
  }
  return {paint}
}
