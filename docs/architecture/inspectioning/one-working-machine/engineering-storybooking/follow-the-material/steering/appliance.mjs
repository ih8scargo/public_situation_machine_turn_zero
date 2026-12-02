import {addressAt, currentTerm, present, updateTerm} from "./model.mjs"
import {moveNavigation, reading} from "./computation.mjs"
import {depart, opportunity} from "./inhabit.mjs"
import {executiveReadiness, harborReadback} from "./harbor.mjs"
import {transverseRibbon} from "./reciprocal.mjs"
import {collarTransfer, embodied} from "./impression.mjs"
import {exchangeSide, exchangeWitness, pocketingTube} from "./registration.mjs"
import {subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

const $ = id => document.getElementById(id)
export const installAppliance = state => ({...state, appliance: {relation: "HERE ALONGSIDE", chain: null, workingFrom: null, exchange: null, floorings: {}, divisions: []}})

function prospectiveReceiver(state, geometry) {
  const term = currentTerm(state)
  const room = state.inhabitation.rooms[term?.fashioning?.receivingRoom]
  if (!term || !room) return null
  const sameRoom = state.grounding[state.held.pocket]?.room === room.id
  const target = sameRoom ? state.grounding[state.held.pocket] :
    Object.values(state.grounding).find(pocket => pocket.room === room.id)
  const reference = target?.center ?? room.opening.edge
  return {id: target?.key ?? room.opening.id, room: room.id, pocket: target?.key ?? null, reference,
    term: term.id, revision: term.revision, bearing: target?.signedRay ?? room.opening.ray,
    referenceAppointment: state.harbor.pockets[target?.key]?.references.at(-1) ?? null,
    about: state.harbor.pockets[target?.key]?.abouts.at(-1) ?? null}
}

export function moveCob(state, geometry, destination) {
  if (!state.aboard || state.computing.operation || !["well", "here"].includes(destination)) return state
  const seam = transverseRibbon(geometry)
  const witness = exchangeWitness(geometry)
  const drawingIn = destination === "well"
  const about = drawingIn ? "FROM-STANDING" : "HERE ALONGSIDE"
  const course = drawingIn ? witness.incoming : witness.returning
  const point = drawingIn ? course.path.at(-1) : course.seamSample
  const receiver = drawingIn ? null : prospectiveReceiver(state, geometry)
  const exchange = {office: drawingIn ? "FURNISHING TRAVERSALING" : "TRAVERSALING FURNISHING",
    course, point, side: exchangeSide(point, geometry), receiver,
    grounding: geometry.operating.datum.worldZero, committed: false, receipt: null}
  return {...state, appliance: {...state.appliance, relation: about, exchange,
    chain: drawingIn ? {from: seam.center, toward: seam.groundCenter, source: seam.id,
      drawn: null, references: witness.incoming.chainer, scope: "Chaining correspondence · paid-out length unappointed"} : null},
  cob: {...state.cob, side: about}}
}

export function appointFlooring(state, geometry, name) {
  if (!state.aboard || state.computing.operation || typeof name !== "string" ||
      !name.trim() || name.length > 36) return state
  const {room} = reading(state, geometry)
  const level = state.inhabitation.fashionLevel
  if (!room || room.level !== level) return state
  const history = state.appliance.floorings[level] ?? []
  const next = {id: "flooring:" + level, version: history.length + 1, name: name.trim(),
    from: "flooring:0", room: room.id, opening: room.opening.id,
    gallery: "FLOORING correspondence · ROUNDABOUT Gallery", previous: history.at(-1) ?? null,
    authority: "Explicit Human PRETEND Flooring relation"}
  return {...state, appliance: {...state.appliance, floorings: {...state.appliance.floorings, [level]: [...history, next]}}}
}

export function relateDivision(state, geometry, bugIndex, division) {
  const {target} = reading(state, geometry)
  if (!state.aboard || !target || state.computing.operation || ![1, 2, 3].includes(division)) return state
  const condition = state.harbor.pockets[target.key]?.elections.at(-1)
  const bug = condition?.bugs[bugIndex]
  if (!bug) return state
  const records = state.appliance.divisions
  const next = {bug: bug.id, condition: condition.id, pocket: target.key, division,
    previous: records.findLast(record => record.bug === bug.id) ?? null,
    authority: "Human appointed comparable Table division; predicate and awakening stay independent"}
  return {...state, appliance: {...state.appliance, divisions: [...records, next]}}
}

export function registerBodilyStanding(state, geometry, settings, explicit = false) {
  const term = currentTerm(state)
  const target = state.grounding[state.held?.pocket]
  if (!state.aboard || !term || !target || state.view.pocket !== target.key || state.computing.operation) return state
  const prior = term.originatingImpression?.at(-1) ?? null
  if (prior && !explicit) return state
  const body = embodied(geometry, settings)
  const rail = geometry.joints.needle
  const direction = unit(subtract(target.center, rail.inkwell))
  const transfer = state.embodied ? collarTransfer(geometry,body,direction,true).transfer : null
  const reading = {id: term.id + "/bearing/" + ((term.originatingImpression?.length ?? 0) + 1),
    eye: body.eye, heading: body.headDirection, regard: unit(subtract(target.center, body.eye)),
    bearing: target.signedRay, target: target.key, room: target.room, cup: body.cup,
    collar: {reference:rail.inkwell,direction,scope:"signed Impressioning",...(transfer ? {transfer} : {})},
    constitution: {reliable: geometry.motor.composition.six, particular: "SEVENTH", aperture: "EIGHTH"},
    predecessor: prior?.id ?? null, authority: explicit ? "Explicit Human RE-appointment" : "Commencement through the Needle"}
  return updateTerm(state, {...term, originatingImpression: [...(term.originatingImpression ?? []), reading]})
}

export function reStandCob(state) {
  if (!state.aboard || state.computing.operation) return state
  return {...present(state, "Globular"), appliance: {...state.appliance, relation: "RE-STANDING", chain: null, exchange: null},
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
  const exchange = state.appliance.exchange
  const receiver = exchange?.receiver?.term === term?.id && exchange?.receiver?.revision === term?.revision && !exchange?.committed
    ? exchange?.receiver : null
  return {berth, localHeld, conditionable, about, work: work?.kind ?? null,
    opening: offer.address && {id: offer.address.key, ordinal: offer.address.ordinal + 1, level: offer.address.turn,
      source: offer.address.source.id, point: offer.address.edge},
    locality: locality.id, material: presentTerm?.id ?? null, room: locality.room?.id ?? null,
    receiving: presentTerm?.fashioning?.receivingRoom ?? null,
    seat: geometry.operating.datum.seat, cylinder: target.helicalPoint, cylinderIndex: target.index,
    pocket: locality.target?.key ?? null,
    tube: pocketingTube(geometry, locality.target, presentTerm), ready,
    phase: about === "FROM-STANDING" ? "Square" : receiver && !work ? "Globular"
      : term || work ? state.view.presentation : "Globular",
    chain: state.appliance.chain, exchange, preparedReceiver: receiver,
    flooring: state.appliance.floorings[locality.level]?.at(-1) ?? null,
    originatingImpression: term?.originatingImpression ?? presentTerm?.originatingImpression ?? [],
    workingFrom: state.appliance.workingFrom, cob: state.cob.id}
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
  place("human-opening-action", "mobile-room")
  $("human-well").after($("human-flooring"))
  $("human-groundward").append($("human-well-actions"))
  place("human-flooring-controls", "mobile-level")
  $("mobile-level").setAttribute("aria-label", "Flooring issuing extent")
  $("human-flooring-appoint").onclick = () => apply(appointFlooring(read(), geometry, $("human-flooring-input").value))
  place("human-navigation", "mobile-back", "mobile-next")
  place("human-well-actions", "mobile-well", "mobile-draw", "mobile-read-source")
  place("human-seam", "mobile-seam")
  place("human-files", "mobile-files")
  place("human-work", "mobile-editor")
  $("human-bearing-tools").prepend($("head"))
  $("head").setAttribute("aria-label", "Head bearing for the next Fashioning")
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
  $("human-seam").after($("human-inspection-tools"), $("human-table-study"))
  $("human-locality").append($("human-table-compare"))
  $("human-locality").after($("human-netting-tools"))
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
    if (read().theatre) {
      panel("inspection")
      inspect("ball")
      return
    }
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
  $("human-table-compare").onclick = () => inspect(currentScene() === "table-division" ? "ball" : "table-division")
  let division = 3
  $("geometry").addEventListener("click", event => {
    const ring = event.target.closest("[data-table-division]")
    if (ring) {
      division = Number(ring.dataset.tableDivision)
      $("human-table-division").value = String(division)
      $("human-table-study").dataset.division = String(division)
      $("human-table-relation").textContent = "Table " + ["ONE", "TWO", "THREE"][division - 1] + " selected for comparative Regarding."
    }
  })
  $("human-table-division").onchange = event => {
    division = Number(event.target.value)
    $("human-table-study").dataset.division = String(division)
  }
  $("harbor-entry").addEventListener("click", () => {
    if (executiveReadiness(read()).ready) {
      inspect("ball")
      aperture.scrollIntoView({block: "start"})
    }
  })
  const divisionPurchase = $("human-bug-relation")
  const relateSelectedBug = () => apply(relateDivision(read(), geometry, Number($("human-table-bug").value), division))
  let divisionStart = null
  let divisionDrag = false
  divisionPurchase.onpointerdown = event => {
    if (!event.isPrimary || event.button !== 0) return
    divisionStart = [event.clientX, event.clientY]
    divisionDrag = false
    divisionPurchase.setPointerCapture(event.pointerId)
  }
  divisionPurchase.onpointerup = event => {
    if (!divisionStart) return
    divisionDrag = Math.hypot(event.clientX - divisionStart[0], event.clientY - divisionStart[1]) > 8
    divisionStart = null
    if (!divisionDrag) return
    const ring = document.elementFromPoint(event.clientX, event.clientY)?.closest("[data-table-division]")
    if (!ring) return
    division = Number(ring.dataset.tableDivision)
    $("human-table-division").value = String(division)
    relateSelectedBug()
  }
  divisionPurchase.onpointercancel = () => {
    divisionStart = null
    divisionDrag = true
  }
  divisionPurchase.onclick = event => {
    if (!divisionDrag || !event.detail) relateSelectedBug()
    divisionDrag = false
  }
  $("human-depart").onclick = () => apply(depart(read()))
  $("human-restand").onclick = () => {
    $("mobile-editor").hidden = true
    apply(reStandCob(read()))
    inspect("ball")
  }
  $("human-well-open").onclick = () => { apply(moveCob(read(), geometry,
    read().appliance.relation === "FROM-STANDING" ? "here" : "well")); inspect("ball") }

  let down = null, moved = false, beforeGesture = null
  body.addEventListener("pointerdown", event => {
    if (!event.isPrimary || event.button !== 0) return
    moved = false
    const {appliance: {relation, chain, exchange}, cob} = read()
    beforeGesture = {relation, chain, exchange, side: cob.side}
    down = event.clientY
    body.setPointerCapture(event.pointerId)
  })
  body.addEventListener("pointermove", event => {
    if (down === null || Math.abs(event.clientY - down) < 26 || moved) return
    moved = true
    if (read().aboard) {
      apply(moveCob(read(), geometry, event.clientY > down ? "well" : "here"))
      if (currentScene() !== "ball") inspect("ball")
    }
  })
  body.addEventListener("pointerup", () => { down = null; beforeGesture = null })
  const cancelGesture = () => {
    if (down === null) return
    if (moved && beforeGesture) {
      const current = read(), {side, ...presentation} = beforeGesture
      apply({...current, appliance: {...current.appliance, ...presentation}, cob: {...current.cob, side}})
    }
    down = null
    beforeGesture = null
    moved = true
  }
  body.addEventListener("pointercancel", cancelGesture)
  body.addEventListener("lostpointercapture", cancelGesture)
  body.onclick = event => {
    if (moved && event.detail) { moved = false; return }
    if (read().theatre && read().aboard && !reading(read(), geometry).room) {
      $("theatre-fresh").click()
      return
    }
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
    $("geometry").setAttribute("aria-label", state.theatre
      ? "Situationing Dollhouse Theatre. Drag to Regard ROUNDABOUT or UP OVER; use the Door or Pointing-able Thing to select."
      : scene === "ball"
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
    $("mobile-room").textContent = opening ? (state.theatre ? "Select ROOMING " : "Furnish ROOMING ") + opening.ordinal : "Opening unavailable"
    const floors = state.appliance.floorings
    const floorLabel = index => {
      const appointed = floors[index]?.at(-1)?.name
      return index === 0 ? "FLOORING ZERO" + (appointed ? " · " + appointed : "")
        : appointed ?? "Flooring " + (index > 0 ? "+" : "−") + Math.abs(index)
    }
    for (const option of $("mobile-level").options) option.textContent = floorLabel(Number(option.value))
    $("human-flooring").hidden = !state.aboard || inWell || Boolean(data.preparedReceiver) || scene !== "ball"
    $("human-flooring-name").textContent = state.aboard ? floorLabel(state.inhabitation.fashionLevel) + " · Issuing FROM ZERO" : ""
    $("human-flooring-appoint").disabled = !locality.room || locality.level !== state.inhabitation.fashionLevel
    $("human-opening-where").textContent = opening ? floorLabel(opening.level) :
      (opportunity(state, geometry).reason ?? "").replace("LEVEL ZERO", "FLOORING ZERO")
    $("human-place").textContent = locality.room ? "ROOMING " + locality.room.ordinal + (locality.target ? " · Pocketing " + locality.target.ordinal : "") : "Toy Box · FROM HERE"
    $("human-net-source").textContent = locality.term ? locality.term.text || locality.term.source?.title || "Standing File File" : ""
    $("human-pick").hidden = !conditionable
    $("human-regard").hidden = !state.aboard || !locality.room
    $("human-bearing-tools").hidden = !state.aboard || !locality.room || Boolean(work)
    $("human-bearing-appoint").hidden = !data.localHeld || Boolean(work)
    $("human-bring-file").hidden = !conditionable || Boolean(currentTerm(state))
    const currentFeet = state.framework.footings
    $("human-adjacent-action").hidden = !currentFeet.some(footing => footing.pocket === locality.target?.key)
    $("human-pick").dataset.glow = conditionable ? "appointment" : "withheld"
    $("human-well-actions").hidden = !inWell
    $("human-exchange-offices").hidden = !state.aboard || (!inWell && !data.preparedReceiver)
    $("human-yt-context").textContent = data.exchange?.receiver?.id ?? locality.room?.id ?? "Awaiting ROOMING"
    $("human-table-compare").hidden = !state.aboard || !conditionable
    $("human-table-study").hidden = scene !== "table-division"
    $("human-table-material").textContent = locality.term ? (locality.term.text || locality.term.source?.title || "Inscriptioning") +
      " · ONE / TWO / THREE · source diameter compared" : "Table divisions ONE / TWO / THREE"
    const latestDivision = state.appliance.divisions.findLast(item => item.pocket === data.pocket)
    if (latestDivision) $("human-table-relation").textContent = "Bug related to division " + latestDivision.division + " · Conditioning retained."
    const situated = state.aboard && (data.ready.ready || Boolean(data.preparedReceiver))
    $("human-prepared-receiver").hidden = !data.preparedReceiver || Boolean(work)
    if (!$("human-prepared-receiver").hidden) {
      $("human-prepared-receiver").textContent = "Receiving WEDGING · " + data.exchange.receiver.id +
        " · " + data.exchange.receiver.reference.map(value => value.toFixed(3)).join(", ")
    }
    const actionHost = situated && scene === "ball" ? "human-executive-at-cob" : "human-frame-action"
    if ($("harbor-step").parentElement.id !== actionHost) place(actionHost, "harbor-green", "harbor-step")
    $("mobile-draw").disabled = locality.source.id !== "fixture:local-field-note" ||
      Boolean(work || currentTerm(state) || state.theatre && !state.theatre.groundward?.appointed)
    $("mobile-well").hidden = Boolean(state.theatre && !state.theatre.groundward?.file)
    if (state.theatre) $("mobile-text-label").childNodes[0].textContent = "Human Consoling Surface · IN-Stringing-Mentings"
    $("mobile-draw").dataset.glow = $("mobile-draw").disabled ? "withheld" : "appointment"
    $("human-well-open").hidden = !state.aboard || scene !== "ball"
    $("human-well-open").textContent = inWell ? "Return COB toward HERE" : "Bring COB toward the Well"
    $("human-restand").hidden = !state.aboard
    $("human-restand").disabled = Boolean(work) || data.about === "RE-STANDING" && data.phase === "Globular"
    $("human-depart").hidden = !state.aboard
    $("human-geometry").textContent = state.theatre ? "Inspect Things" : scene === "ball" ? "Material geometry" : "Return to Ball"
    $("human-geometry").disabled = Boolean(state.theatre && !state.theatre.opened)
    if (state.theatre) $("human-geometry").setAttribute("aria-expanded", String(selectedPanel === "inspection"))
    body.setAttribute("aria-pressed", String(data.about === "FROM-STANDING"))
    $("human-frame").hidden = !state.aboard
    $("human-frame").dataset.ready = String(data.ready.ready)
    $("harbor-step").textContent = "RE-STEP"
    $("harbor-step").hidden = !data.ready.ready
    $("human-executive-at-cob").dataset.ready = String(data.ready.ready)
    $("human-executive-at-cob").hidden = !situated || scene !== "ball"
    $("mobile-action").textContent = $("mobile-action").textContent.replace(/LEVEL /g, "FLOORING ")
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
