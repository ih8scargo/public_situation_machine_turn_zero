import {addressAt, currentTerm, levelName} from "./model.mjs"
import {depart, enter, furnishRoom, opportunity} from "./inhabit.mjs"
import {advanceComputing, appointWindow, beginStringing, confirmStringing, enterStringing, evaluateWindow,
  extentReading, fashionFrom, moveNavigation, navigate, navigationStops, pivotWedging, reading,
  reappointReceiver, regardWell, relinquishComputing, shiftExtent, windowAtView} from "./computation.mjs"

const $ = id => document.getElementById(id)
const degrees = (x, y) => Math.atan2(y, x) * 180 / Math.PI
const wrap = angle => ((angle + 180) % 360 + 360) % 360 - 180
const set = (id, text) => { $(id).textContent = text }
const present = (id, show) => { $(id).hidden = !show }

function gesture(node, {start, move, end, cancel}, ignore = () => false) {
  let pointer = null
  node.addEventListener("pointerdown", event => {
    if (!event.isPrimary || event.button !== 0 || ignore(event)) return
    pointer = event.pointerId
    node.setPointerCapture(pointer)
    start(event)
  })
  node.addEventListener("pointermove", event => {
    if (event.pointerId === pointer) move(event)
  })
  node.addEventListener("pointerup", event => {
    if (event.pointerId !== pointer) return
    pointer = null
    end(event)
  })
  const release = event => {
    if (event.pointerId !== pointer) return
    pointer = null
    cancel?.()
  }
  node.addEventListener("pointercancel", release)
  node.addEventListener("lostpointercapture", release)
}

export function connectComputing({geometry, read, apply, inspect, beginFresh = state => beginStringing(state,geometry,"fresh")}) {
  const dial = $("mobile-dial")
  const wedge = $("mobile-wedge")
  const well = $("mobile-well")
  const apron = $("mobile-files")
  let editor = false
  let timer = null
  let folderKey = ""
  let receiverKey = ""
  let rotaryAngle = 0
  let rotaryRemainder = 0
  let pivot = null
  let drag = null
  let dragged = false

  const invoke = (fn, ...args) => apply(fn(read(), ...args))
  function navigateBy(offset) {
    invoke(moveNavigation, geometry, offset)
    inspect("regard")
  }

  const pointerAngle = event => {
    const box = dial.getBoundingClientRect()
    return degrees(event.clientX - box.x - box.width / 2, event.clientY - box.y - box.height / 2)
  }
  gesture(dial, {
    start(event) { rotaryAngle = pointerAngle(event); rotaryRemainder = 0 },
    move(event) {
      const angle = pointerAngle(event)
      rotaryRemainder += wrap(angle - rotaryAngle)
      rotaryAngle = angle
      if (Math.abs(rotaryRemainder) < 26) return
      const direction = Math.sign(rotaryRemainder)
      rotaryRemainder -= direction * 26
      navigateBy(direction)
    },
    end() {},
  }, event => Boolean(event.target.closest("#mobile-cob")))
  dial.onkeydown = event => {
    if (event.target !== dial) return
    if (!["ArrowLeft", "ArrowRight"].includes(event.key)) return
    event.preventDefault()
    navigateBy(event.key === "ArrowLeft" ? -1 : 1)
  }
  $("mobile-back").onclick = () => navigateBy(-1)
  $("mobile-next").onclick = () => navigateBy(1)
  function openStringing(kind, reveal = true) {
    const prior = currentTerm(read())
    editor = true
    if (kind==="fresh" && !prior) apply(beginFresh(read()))
    else invoke(beginStringing, geometry, kind)
    if (!$("mobile-editor").hidden) {
      if (!prior) $("mobile-transcript").value = ""
      if (reveal && !document.querySelector(".human-composition")) $("mobile-editor").scrollIntoView({block: "nearest"})
    }
  }
  $("mobile-cob").onclick = () => openStringing("fresh")
  $("mobile-aboard").onclick = () => {
    apply(read().aboard ? depart(read()) : enter(read()))
  }
  $("mobile-level").replaceChildren(...geometry.levels.map(level => new Option(levelName(level), level)))
  $("mobile-level").onchange = event => { invoke(fashionFrom, geometry, Number(event.target.value)); inspect("regard") }
  $("mobile-room").onclick = () => { invoke(furnishRoom, geometry); inspect("regard") }

  gesture(wedge, {
    start(event) { pivot = {x: event.clientX, y: event.clientY, bearing: read().computing.bearing, axis: null} },
    move(event) {
      const dx = event.clientX - pivot.x, dy = event.clientY - pivot.y
      if (!pivot.axis && Math.hypot(dx, dy) > 8) pivot.axis = Math.abs(dx) >= Math.abs(dy) ? "bearing" : "extent"
      if (pivot.axis === "bearing") invoke(pivotWedging, pivot.bearing + dx * 1.5)
    },
    end(event) {
      if (pivot.axis === "extent" && Math.abs(event.clientY - pivot.y) >= 24) {
        invoke(shiftExtent, event.clientY < pivot.y ? 1 : -1)
      }
      pivot = null
    },
    cancel() { pivot = null },
  })
  wedge.onkeydown = event => {
    const {bearing} = read().computing
    if (event.key === "ArrowLeft" || event.key === "ArrowRight") invoke(pivotWedging, bearing + (event.key === "ArrowLeft" ? -20 : 20))
    else if (event.key === "ArrowUp" || event.key === "ArrowDown") invoke(shiftExtent, event.key === "ArrowUp" ? 1 : -1)
    else return
    event.preventDefault()
  }

  function resetDrag() {
    delete well.dataset.dragging
    drag?.ghost?.remove()
    drag = null
  }
  gesture(well, {
    start(event) {
      dragged = false
      drag = {x: event.clientX, y: event.clientY, crossed: false}
    },
    move(event) {
      const x = event.clientX - drag.x, y = event.clientY - drag.y
      if (Math.hypot(x, y) < 5 && !dragged) return
      dragged = true
      well.dataset.dragging = ""
      if (!drag.ghost) {
        const box = well.getBoundingClientRect()
        const ghost = well.cloneNode(true)
        ghost.removeAttribute("id")
        ghost.removeAttribute("data-dragging")
        ghost.setAttribute("aria-hidden", "true")
        ghost.tabIndex = -1
        ghost.classList.add("draw-ghost")
        Object.assign(ghost.style, {left: box.x + "px", top: box.y + "px", width: box.width + "px", height: box.height + "px"})
        document.body.append(ghost)
        drag.ghost = ghost
      }
      drag.ghost.style.transform = `translate(${x}px, ${y}px)`
      const seam = $("mobile-seam").getBoundingClientRect()
      if (drag.y > seam.bottom && event.clientY <= seam.top &&
          event.clientX >= seam.left && event.clientX <= seam.right) drag.crossed = true
    },
    end(event) {
      const seam = $("mobile-seam").getBoundingClientRect()
      if (drag.crossed && event.clientY <= seam.top &&
          event.clientX >= seam.left && event.clientX <= seam.right) openStringing("well", false)
      resetDrag()
    },
    cancel: resetDrag,
  })
  well.onclick = event => {
    if (dragged && event.detail > 0) { dragged = false; return }
    invoke(regardWell)
  }
  $("mobile-draw").onclick = () => openStringing("well")
  $("mobile-text").oninput = event => invoke(enterStringing, event.target.value)
  $("mobile-use-transcript").onclick = () => invoke(enterStringing, $("mobile-transcript").value, "simulated voice transcript")
  $("mobile-reappoint").onclick = () => invoke(reappointReceiver, $("mobile-receiver").value)
  $("mobile-release").onclick = () => invoke(relinquishComputing)
  function confirm(route) {
    invoke(confirmStringing, geometry, route)
    if (read().computing.operation?.kind === "stringing") {
      inspect("regard")
      if (!document.querySelector(".human-composition")) $("mobile-cob").scrollIntoView({block: "center"})
    }
  }
  $("mobile-confirm").onclick = () => confirm("computational")
  $("mobile-native").onclick = () => confirm("native")
  $("mobile-appoint-window").onclick = () => {
    invoke(appointWindow, geometry, $("mobile-bow").value)
    if (windowAtView(read(), geometry)) inspect("netting")
  }
  $("mobile-evaluate").onclick = () => {
    invoke(evaluateWindow, geometry, $("mobile-evaluation").value)
    if (read().computing.operation?.kind === "netting") inspect("regard")
  }
  $("mobile-view-gauge").onclick = () => inspect("gauge")

  function paint(state) {
    const term = currentTerm(state)
    const {operation, last, notice} = state.computing
    const position = reading(state, geometry)
    const extent = extentReading(state, geometry)
    const window = windowAtView(state, geometry)
    const stops = navigationStops(state, geometry)
    const offer = opportunity(state, geometry)
    const bearing = position.bearing
    const sourceLabel = position.source.title ?? position.source.id
    present("mobile-read-source", position.source.id === "fixture:local-field-note")
    const shownFile = position.term?.text || position.term?.source?.title || position.file?.id || "Awaiting a particular File File."
    const paired = bearing === "TOWARD FROM" ? sourceLabel : shownFile
    const locator = position.next ? position.next.label : position.room ? "ROOMING " + position.room.ordinal : levelName(position.level)
    const sharedHeadline = locator + " · " + bearing
    for (const side of ["mobile-upper", "mobile-lower"]) {
      $(side).dataset.reference = position.id
      $(side).dataset.file = position.file?.id ?? ""
      $(side).dataset.grounding = position.source.id
      $(side).dataset.bearing = bearing
      $(side).dataset.extent = extent.extent
    }
    set("mobile-upper-reading", paired)
    set("mobile-lower-reading", paired)
    set("mobile-reference", sharedHeadline + (position.term ? " · revision " + position.term.revision : ""))
    const staging = position.term?.staging
    const receiver = staging && state.inhabitation.rooms[staging.here.id]
    set("mobile-landing", receiver ? "HERE · " + levelName(receiver.level) + " ROOMING " + receiver.ordinal +
      " → NEXT · material UPSTANDING FOR STAGING" : "")
    set("mobile-extent", sharedHeadline + " · " + extent.extent + (extent.extent === 6 ? " · STEADY PLUS STEADY" : " · source comparison"))
    set("mobile-action", notice || state.inhabitation.notice ||
      (offer.address ? "Next lawful opening " + (offer.address.ordinal + 1) + " FROM " + levelName(offer.address.turn) : offer.reason))
    wedge.style.setProperty("--pivot", state.computing.bearing + "deg")
    dial.style.setProperty("--turn", 360 * Math.max(0, stops.findIndex(stop => stop.id === position.id)) / (stops.length || 1) + "deg")
    dial.style.setProperty("--travel", operation ? 360 * operation.station / (operation.path.length - 1) + "deg" : "0deg")
    $("mobile-cob").dataset.form = operation ? "travelling" : state.view.presentation.toLowerCase()
    $("mobile-cob").disabled = !state.aboard || Boolean(operation)
    dial.dataset.station = operation ? String(operation.station) : ""
    $("mobile-level").value = state.inhabitation.fashionLevel
    $("mobile-level").disabled = !state.aboard
    $("mobile-room").disabled = !state.aboard
    $("mobile-aboard").textContent = state.aboard ? "Take myself out" : state.inhabitation.departed ? "Return aboard" : "Come aboard"
    for (const id of ["mobile-back", "mobile-next"]) $(id).disabled = !state.aboard || stops.length < 2

    const files = stops.filter(stop => stop.pocket)
    const key = JSON.stringify([files.map(({id, label}) => [id, label]), position.id, state.aboard])
    if (key !== folderKey) {
      const scroll = apron.scrollLeft
      apron.replaceChildren(...files.map(stop => {
        const button = document.createElement("button")
        button.type = "button"
        button.className = "file-tile"
        button.textContent = stop.label
        button.setAttribute("aria-pressed", String(stop.id === position.id))
        button.disabled = !state.aboard
        function recall() {
          invoke(navigate, geometry, stop.id)
          inspect("regard")
        }
        button.onclick = recall
        // Some touch releases deliver PointerEvents without a synthesized click.
        // Keep horizontal scrolling and cancelled purchases free of selection.
        let touch = null
        button.onpointerdown = event => {
          if (event.isPrimary && event.pointerType === "touch") touch = {id: event.pointerId, x: event.clientX, y: event.clientY}
          else touch = null
        }
        button.onpointermove = event => {
          if (touch && Math.hypot(event.clientX - touch.x, event.clientY - touch.y) > 8) touch = null
        }
        button.onpointercancel = () => { touch = null }
        button.onpointerup = event => {
          const released = touch?.id === event.pointerId &&
            Math.hypot(event.clientX - touch.x, event.clientY - touch.y) <= 8 &&
            button.contains(document.elementFromPoint(event.clientX, event.clientY))
          touch = null
          if (released && !button.disabled) recall()
        }
        return button
      }))
      apron.scrollLeft = scroll
      folderKey = key
    }
    const local = term?.inputMode && state.held?.pocket === state.view.pocket
    present("mobile-editor", Boolean(editor && local))
    if (local) {
      set("mobile-held", (term.inputMode === "well" ? "Held source · Local Field Note" : "Held authored revision " + term.revision) +
        " · receiver " + term.fashioning?.receivingRoom)
      present("mobile-text-label", term.inputMode === "fresh")
      present("mobile-voice", term.inputMode === "fresh")
      const input = $("mobile-text")
      if (input.value !== term.text) input.value = term.text
      const rooms = Object.values(state.inhabitation.rooms)
      const key = JSON.stringify([term.id, term.fashioning?.receivingRoom, rooms.map(room => room.id)])
      if (receiverKey !== key) {
        const receiver = $("mobile-receiver")
        receiver.replaceChildren(...rooms.map(room => new Option(levelName(room.level) + " · ROOMING " + room.ordinal, room.id)))
        receiver.value = term.fashioning.receivingRoom
        receiverKey = key
      }
      for (const id of ["mobile-text", "mobile-use-transcript", "mobile-confirm", "mobile-native", "mobile-receiver", "mobile-reappoint", "mobile-release"]) {
        $(id).disabled = !state.aboard || Boolean(operation)
      }
    }
    set("mobile-window", window ? window.condition.authored + " · " + window.bow.orientation : "Appoint a region at a staged File File.")
    $("mobile-bug").dataset.awake = String(Boolean(window?.evaluation?.awake))
    set("mobile-bug", !window ? "" : !window.evaluation ? "Prospective · unevaluated" :
      window.evaluation.awake ? "Fulfilled · Lanterning Bug awake" : "Unfulfilled · Lanterning Bug at rest")
    $("mobile-evaluate").disabled = !window || !state.aboard || Boolean(operation)
    $("mobile-appoint-window").disabled = !position.term || !state.aboard || Boolean(operation)
    const records = {reference: {id: position.id, from: position.source, toward: position.file,
      regarding: addressAt(geometry, state.view.index).key, bearing, next: position.next,
      mixing: ["TWO TOWARD THREE", "ONWARD", "UPSTANDING"], staging: position.term?.staging ?? null},
    extent, held: term, operation, last, window, windows: state.computing.windows}
    set("mobile-readback", JSON.stringify(records, null, 2))
    if (state.aboard && operation && operation.kind !== "harbor" && timer === null) timer = setTimeout(() => {
      timer = null
      invoke(advanceComputing, geometry)
    }, 105)
  }

  $("computing").hidden = false
  function openPrepared(next, length=0) {
    editor=true
    $("mobile-transcript").value=""
    apply(next)
    $("mobile-text").focus({preventScroll:true})
    $("mobile-text").setSelectionRange(length,length)
  }
  function acceptDirectEdit(author,text) {
    const prior=read()
    const next=author(prior,geometry,text)
    if (next===prior) return false
    openPrepared(next,text.length)
    return true
  }
  return {paint,acceptDirectEdit,openPrepared}
}
