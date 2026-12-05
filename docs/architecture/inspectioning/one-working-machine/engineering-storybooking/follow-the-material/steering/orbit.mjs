import {add, look, scale, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

const clamp = (value, low, high) => Math.min(high, Math.max(value, low))
const radians = degrees => degrees * Math.PI / 180
const degrees = angle => angle * 180 / Math.PI
const wrap = angle => ((angle + 180) % 360 + 360) % 360 - 180

export function installOrbit(square, refresh, steer, {bind = true} = {}) {
  const initial = {yaw: 0, pitch: 0, distance: 1, zoom: 1, x: 0, y: 0}
  let state = {...initial}, moved = false
  const pointers = new Map()
  let pending = null
  function cancelPending() {
    if (pending !== null) cancelAnimationFrame(pending)
    pending = null
  }
  function notify(immediate = false) {
    square.dataset.orbit = JSON.stringify(state)
    if (immediate) {
      cancelPending()
      refresh()
    } else if (pending === null) {
      pending = requestAnimationFrame(() => {
        pending = null
        refresh()
      })
    }
  }
  function orbit(dx, dy, pan = false) {
    if (pan) { state.x += dx; state.y += dy }
    else { state.yaw = wrap(state.yaw + .48 * dx); state.pitch = clamp(state.pitch + .48 * dy, -160, 160) }
    notify()
  }
  function scaleBy(factor, magnify = false) {
    const key = magnify ? "zoom" : "distance"
    state[key] = clamp(state[key] * factor, magnify ? .28 : .15, magnify ? 8 : 5)
    notify()
  }
  function reset() { state = {...initial}; notify(true) }
  function restore(snapshot) { state = {...snapshot}; notify(true) }

  if (bind) square.addEventListener("pointerdown", event => {
    if (event.button !== 0 && event.button !== 1) return
    if (!pointers.size) moved = false
    pointers.set(event.pointerId, {x: event.clientX, y: event.clientY, startX: event.clientX, startY: event.clientY,
      pan: event.shiftKey || event.button === 1})
  })
  if (bind) square.addEventListener("pointermove", event => {
    const point = pointers.get(event.pointerId)
    if (!point) return
    if (pointers.size === 1 && !moved &&
        Math.hypot(event.clientX - point.startX, event.clientY - point.startY) < 4) return
    const dx = event.clientX - point.x, dy = event.clientY - point.y
    if (!dx && !dy) return
    moved = true
    if (!square.hasPointerCapture(event.pointerId)) square.setPointerCapture(event.pointerId)
    if (pointers.size === 2) {
      const other = [...pointers.values()].find(other => other !== point)
      const before = Math.hypot(point.x - other.x, point.y - other.y)
      const after = Math.hypot(event.clientX - other.x, event.clientY - other.y)
      if (before > 5 && after > 5) scaleBy(before / after)
    } else if (pointers.size === 1) orbit(dx, dy, point.pan)
    point.x = event.clientX
    point.y = event.clientY
  })
  const release = event => pointers.delete(event.pointerId)
  if (bind) square.addEventListener("pointerup", release)
  if (bind) square.addEventListener("pointercancel", release)
  if (bind) square.addEventListener("pointerleave", event => {
    if (!square.hasPointerCapture(event.pointerId)) release(event)
  })
  if (bind) square.addEventListener("click", event => {
    if (!moved) return
    moved = false
    event.stopImmediatePropagation()
  }, true)
  if (bind) square.addEventListener("wheel", event => {
    if (!event.deltaY || event.ctrlKey || event.metaKey) return
    if (event.shiftKey && steer(Math.sign(event.deltaY))) {
      event.preventDefault()
      return
    }
    event.preventDefault()
    const delta = clamp(event.deltaY * (event.deltaMode === 1 ? 16 : 1) / 550, -.55, .55)
    scaleBy(Math.exp(delta))
  }, {passive: false})
  if (bind) square.addEventListener("keydown", event => {
    if (event.target !== square) return
    const dirs = {ArrowLeft: [-20, 0], ArrowRight: [20, 0], ArrowUp: [0, -20], ArrowDown: [0, 20]}
    if (dirs[event.key]) orbit(...dirs[event.key], event.shiftKey)
    else if (["+", "="].includes(event.key)) scaleBy(1.18, true)
    else if (event.key === "-") scaleBy(1 / 1.18, true)
    else if (event.key === "PageUp") scaleBy(.83)
    else if (event.key === "PageDown") scaleBy(1 / .83)
    else if (event.key === "Home") reset()
    else return
    event.preventDefault()
  })
  square.dataset.orbit = JSON.stringify(state)

  function camera(eye, aim, lens = 2.05) {
    const [x, y, z] = subtract(eye, aim)
    const yaw = Math.atan2(x, z) + radians(state.yaw)
    const pitch = radians(clamp(degrees(Math.atan2(y, Math.hypot(x, z))) + state.pitch, -88, 88))
    const range = Math.hypot(x, y, z) * state.distance
    const movedEye = add(aim, scale([Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), Math.cos(yaw) * Math.cos(pitch)], range))
    const axes = look(movedEye, aim, lens * state.zoom)
    const pan = add(scale(axes.right, -state.x * range / 500), scale(axes.up, state.y * range / 500))
    return {...axes, eye: add(movedEye, pan), aspect: 1}
  }
  return {camera, atRest: () => Object.keys(initial).every(key => state[key] === initial[key]), snapshot: () => ({...state}), restore, reset, cancelPending, orbit, scaleBy, magnify: () => scaleBy(1.18, true), reduce: () => scaleBy(1 / 1.18, true),
    neutral: () => state.yaw === 0 && state.pitch === 0}
}
