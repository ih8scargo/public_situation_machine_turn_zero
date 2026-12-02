import {reading, regardWell} from "./computation.mjs"
import {enter, opportunity} from "./inhabit.mjs"
import {appoint, choosePocket, currentTerm, pocket, targetsFor} from "./model.mjs"
import {fixture} from "./impression.mjs"
import {navSquare, openTheatre, prepareApproach, registerTurn, selectDoor, standWithin} from "./theatre.mjs"

const $ = id => document.getElementById(id)

function drawGesture(control, complete) {
  let start = null
  let keyboard = false
  control.onpointerdown = event => {
    if (!event.isPrimary || event.button !== 0) return
    start = [event.clientX, event.clientY]
    control.setPointerCapture(event.pointerId)
  }
  control.onpointermove = event => {
    if (!start) return
    control.style.setProperty("--pull", Math.min(48, Math.max(-14, event.clientY - start[1])) + "px")
  }
  control.onpointerup = event => {
    if (!start) return
    complete({dx: event.clientX - start[0], dy: event.clientY - start[1]})
    reset()
  }
  function reset() {
    start = null
    keyboard = false
    control.style.removeProperty("--pull")
  }
  control.onpointercancel = control.onlostpointercapture = reset
  control.onkeydown = event => {
    if (!["Enter", " ", "Escape", "ArrowDown"].includes(event.key)) return
    event.preventDefault()
    if (event.key === "Escape") return reset()
    if (event.key === "ArrowDown" && keyboard) {
      control.style.setProperty("--pull", "34px")
      return
    }
    if (event.key === "ArrowDown") return
    if (keyboard && control.style.getPropertyValue("--pull")) {
      complete({dx: 0, dy: 34})
      reset()
    } else keyboard = true
  }
}

export function connectTheatre({theatre, geometry, read, apply, inspect, resetView, redraw}) {
  const box = $("theatre-opening")
  const floor = $("theatre-world-actions")
  const doors = new Map(theatre.gallery.map(door => [door.id, door]))
  const choices = $("theatre-door-choice")
  choices.replaceChildren(new Option("Choose a Gallery Door", ""),
    ...theatre.gallery.map(door => new Option("Gallery Door " + door.ordinal, door.id)))
  let openingAmount = 1
  drawGesture($("theatre-tab"), pull => {
    const state = read()
    const next = openTheatre(state, theatre, pull)
    if (next === state) return
    const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches
    openingAmount = reduced ? 1 : 0
    apply(next)
    const began = performance.now()
    function unfold(now) {
      openingAmount = Math.min(1, (now - began) / 480)
      redraw()
      if (openingAmount < 1) requestAnimationFrame(unfold)
    }
    if (!reduced) requestAnimationFrame(unfold)
    $("theatre-title").focus({preventScroll: true})
  })

  function choose(id, target = null) {
    const door = doors.get(id)
    const state = read()
    const next = selectDoor(state, geometry, door, target)
    if (next !== state) apply(next)
  }
  choices.onchange = event => choose(event.target.value)
  function choosePocketing(key) {
    const state = read()
    const target = targetsFor(state, geometry).find(item => item.key === key)
    const address = geometry.addresses.find(item => item.key === target?.room)
    const door = theatre.gallery.find(item => item.room === address?.source.id)
    if (door) choose(door.id, target)
  }

  let started = null, previewAmount = 1
  const sweep = $("theatre-sweep")
  function prepare() {
    const state = read()
    const mode = state.inhabitation.rooms[state.theatre.choice?.room] ? "pocket" : "room"
    const next = prepareApproach(state, geometry, theatre, mode)
    if (next === state) return
    previewAmount = .0
    started = performance.now()
    apply(next)
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
      previewAmount = 1
      redraw()
      return
    }
    function animate(now) {
      if (next.theatre.approval !== read().theatre.approval) return
      previewAmount = Math.min(1, (now - started) / 430)
      redraw()
      if (previewAmount < 1) requestAnimationFrame(animate)
    }
    requestAnimationFrame(animate)
  }
  drawGesture(sweep, pull => {
    if (Math.abs(pull.dy) >= 25 && Math.abs(pull.dx) <= Math.abs(pull.dy)) prepare()
  })
  $("theatre-approach").onclick = prepare
  $("mobile-room").onclick = () => {
    const address = opportunity(read(), geometry).address
    const door = theatre.gallery.find(item => item.room === address?.source.id)
    if (door) {
      choose(door.id)
      prepare()
    }
  }
  $("theatre-within").onclick = () => {
    const state = read()
    if (state.theatre.approval?.mode === "pocket") {
      const address = geometry.addresses.find(item => item.key === state.theatre.choice?.room)
      const target = state.grounding[state.theatre.approval.target] ?? (address && pocket(geometry, address.index))
      if (target && state.aboard && state.view.index === address.index && !state.computing.operation) {
        const selected = state.grounding[target.key] ?? target
        const next = appoint(choosePocket(state, selected), selected)
        apply(registerTurn(next, state.theatre.approval))
      }
      return
    }
    apply(standWithin(state, geometry))
  }

  $("theatre-enter").onclick = () => apply(enter(read()))
  $("theatre-fresh").onclick = () => {
    let state = read()
    if (!state.aboard) state = enter(state)
    if (!reading(state, geometry).room && opportunity(state, geometry).address) {
      const sourceRoom = opportunity(state, geometry).address.source.id
      state = selectDoor(state, geometry, theatre.gallery.find(door => door.room === sourceRoom))
      state = standWithin(prepareApproach(state, geometry, theatre, "room"), geometry)
    }
    // Enter through the same Needle handler that opens the editor and captures its originating Impressioning.
    apply(state)
    $("mobile-cob").click()
    inspect("ball")
  }
  $("theatre-folder").onchange = event => {
    const state = read()
    const folder = event.target.value
    apply({...state, theatre: {...state.theatre, groundward: folder ?
      {folder, file: null, appointed: false, locality: "THIS ONE SOME PLACE UPON THE EARTH"} : null}})
  }
  $("theatre-file").onchange = event => {
    const state = read()
    if (!state.theatre.groundward?.folder) return
    const file = event.target.value === fixture.id ? fixture : null
    apply({...state, theatre: {...state.theatre, groundward: {...state.theatre.groundward, file, appointed: false}}})
  }
  $("theatre-appoint-file").onclick = () => {
    const state = read()
    if (!state.theatre.groundward?.file || state.computing.operation) return
    const next = regardWell(state)
    apply({...next, theatre: {...state.theatre, groundward: {...state.theatre.groundward,
      appointed: true, reference: theatre.aperture.anchor, source: "Local Folder File · retained original"}}})
  }
  $("theatre-rail").onchange = event => apply(navSquare(read(), event.target.value))
  $("theatre-return-view").onclick = () => resetView()

  function paint(state) {
    const {opened, choice, approval, rail, railView, groundward} = state.theatre
    box.hidden = Boolean(opened)
    floor.hidden = !opened
    $("diorama").dataset.opened = String(Boolean(opened))
    $("human-way").hidden = !opened
    $("human-heading").hidden = !opened
    $("human-face-controls").hidden = !opened
    $("theatre-title").hidden = !opened
    $("theatre-inaugural-actions").hidden = state.aboard
    $("theatre-fresh").hidden = Boolean(currentTerm(state) || state.computing.operation)
    $("theatre-choice-actions").hidden = !choice
    $("theatre-approach").disabled = !choice
    sweep.disabled = !choice
    choices.value = choice?.id ?? ""
    $("theatre-within").disabled = !state.aboard || approval?.authority !== "STAGING only" ||
      (approval?.mode === "room" ? opportunity(state, geometry).address?.key !== choice?.room :
        geometry.byIndex.get(state.view.index)?.key !== choice?.room)
    $("theatre-selection").textContent = !choice ? "" : approval?.authority.startsWith("one")
      ? "Standing WITHIN " + choice.room : approval ? approval.mode.toUpperCase() + " · APPROACHING" :
        "Gallery Door " + doors.get(choice.id).ordinal + " · Selectioning" + (choice.available ? " · available" : "")
    const availableTable = approval?.authority.startsWith("one") ? doors.get(choice?.id)?.table : null
    $("theatre-door-table").hidden = !availableTable
    if (availableTable) {
      $("theatre-door-table-readback").textContent = "Gallery Door " + doors.get(choice.id).ordinal +
        " · particular drafting extent at " + availableTable.standing.map(value => value.toFixed(3)).join(", ") +
        " · native Table reference " + availableTable.reference.join(", ")
    }
    $("theatre-file").disabled = !groundward?.folder
    $("theatre-folder").value = groundward?.folder ?? ""
    $("theatre-file").value = groundward?.file?.id ?? ""
    $("theatre-appoint-file").disabled = !groundward?.file || Boolean(groundward.appointed)
    $("theatre-file-standing").textContent = groundward?.appointed ? groundward.file.title + " · appointed FROM HERE" :
      groundward?.file ? groundward.file.title + " · alongside the COB" : ""
    $("theatre-rail-label").hidden = !rail.length
    const railChoice = $("theatre-rail")
    if (railChoice.options.length !== rail.length + 1) railChoice.replaceChildren(
      new Option("Furnished Squares", ""), ...rail.map(entry => new Option("Square " + entry.station, entry.id)))
    railChoice.value = railView ?? ""
    const material = currentTerm(state) ?? reading(state, geometry).term
    $("theatre-cob-surface").hidden = !currentTerm(state)
    $("theatre-cob-voice").textContent = !currentTerm(state) ? "" : material.text ?
      "What shall this Stringing stand TOWARD?" : "What shall issue through the Needle?"
    $("theatre-string").hidden = !material
    $("theatre-string-material").textContent = material?.text || material?.source?.title || ""
    $("theatre-string-material").dataset.material = material?.material ?? ""
    $("theatre-quiet").textContent = railView && !currentTerm(state) ?
      "COB quietly Bobbining · " + railView + " standing" : ""
    const position = reading(state, geometry)
    const originating = material?.inputMode === "fresh" ? {
      "GROUNDING EN-STANDING-MENTING": state.grounding[position.target?.key] ?? null,
      "Originating File File": material.source,
      "TOWARD Folder File": position.file,
      actualAcquisitionDelta: 0,
    } : null
    $("theatre-readback").textContent = JSON.stringify({...state.theatre, originating,
      subject: state.cob.id, eye: theatre.eye, fit: theatre.fit, material: material?.material ?? null,
      lawfulOperation: state.computing.operation?.kind ?? null}, null, 2)
  }

  return {paint, choose, choosePocketing, openingFraction: () => openingAmount, approachFraction: () => previewAmount}
}
