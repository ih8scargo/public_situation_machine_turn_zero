export function initialView(pose, side) {
  const [x, y, z] = pose.eye.map((value, i) => value - pose.focus[i])
  const range = Math.hypot(x, y, z)
  return {
    center: [...pose.focus],
    transverse: [0, 0, 0],
    yaw: Math.atan2(x, z) + (side === "B" ? Math.PI : 0),
    elevation: Math.asin(y / range),
    range,
    zoom: 1
  }
}

export function focusFrom({center, transverse = [0, 0, 0]}) {
  return center.map((value, i) => value + transverse[i])
}

export function eyeFrom(view) {
  const {yaw, elevation, range} = view
  const center = focusFrom(view)
  const horizontal = range * Math.cos(elevation)
  return [center[0] + horizontal * Math.sin(yaw), center[1] + range * Math.sin(elevation),
    center[2] + horizontal * Math.cos(yaw)]
}

export function railPoint(line, segment, fraction) {
  const stations = [...line.rail, {id: "cob", point: line.original}]
  const from = stations[segment], toward = stations[segment + 1]
  const point = from.point.map((value, i) => value + (toward.point[i] - value) * fraction)
  return {
    from: from.id, toward: toward.id, fraction, point, segment, source: line.source,
    extent: Math.hypot(...toward.point.map((value, i) => value - from.point[i])) * fraction
  }
}

const distance = (a, b) => Math.hypot(a.x - b.x, a.y - b.y)
const position = event => ({x: event.clientX, y: event.clientY})

export class ShellNavigation {
  constructor(canvas, wedges, commands, signal) {
    this.canvas = canvas
    this.commands = commands
    this.contacts = new Map()
    for (const surface of [canvas, ...wedges]) {
      for (const type of ["pointerdown", "pointermove", "pointerup", "pointercancel", "lostpointercapture"]) {
        surface.addEventListener(type, event => this.pointer(event), {signal})
      }
    }
    canvas.addEventListener("pointerleave", () => commands.hover(false), {signal})
    canvas.addEventListener("wheel", event => {
      if (event.ctrlKey || this.gesture) return
      event.preventDefault()
      const unit = event.deltaMode === 1 ? 16 : event.deltaMode === 2 ? canvas.clientHeight : 1
      commands.wheel(event.deltaY * unit)
    }, {signal, passive: false})
  }

  pointer(event) {
    const id = event.pointerId
    const {canvas, commands, contacts} = this
    const point = position(event)
    const surface = event.currentTarget
    if (event.type === "pointerdown") {
      this.suppressWedge = null
      if (!commands.available() || event.button !== 0 || contacts.size >= 2 || this.gesture?.ending ||
          (this.gesture && (this.gesture.wedge || surface !== canvas))) return
      if (!this.gesture) {
        const wedge = surface.dataset.wedge
        this.gesture = {previous: commands.snapshot(), purchase: wedge ? null : commands.hit(event),
          wedge, moved: false, paired: false, ending: false}
        surface.focus({preventScroll: true})
      } else {
        this.gesture.paired = true
      }
      contacts.set(id, {start: point, last: point, surface})
      surface.setPointerCapture(id)
      return
    }
    const contact = contacts.get(id)
    if (!contact) {
      if (event.type === "pointermove" && event.pointerType === "mouse" && !this.gesture) {
        commands.hover(Boolean(commands.hit(event)))
      }
      return
    }
    if (event.type === "pointercancel" || event.type === "lostpointercapture") {
      this.cancel()
      return
    }
    const gesture = this.gesture
    if (event.type === "pointermove") {
      if (gesture.ending || (!gesture.moved && distance(point, contact.start) <= 5)) return
      const dx = point.x - contact.last.x
      const dy = point.y - contact.last.y
      if (!gesture.moved && !gesture.paired && gesture.purchase && !gesture.previous.purchase) {
        commands.take(gesture.purchase)
      }
      gesture.moved = true
      if (contacts.size === 2) {
        const [, peer] = [...contacts].find(([other]) => other !== id)
        const before = distance(contact.last, peer.last), after = distance(point, peer.last)
        if (before > 4 && after > 4) commands.pinch(before / after)
      } else {
        commands.drag(dx, dy, Boolean(gesture.wedge) || event.shiftKey)
      }
      contact.last = point
      return
    }

    contacts.delete(id)
    if (contacts.size) {
      gesture.ending = true
      return
    }
    this.gesture = null
    if (gesture.moved) {
      if (gesture.wedge) this.suppressWedge = gesture.wedge
      commands.commit(gesture.previous)
    }
    else if (gesture.paired) commands.return()
    else if (!gesture.wedge && distance(point, contact.start) <= 5) commands.tap(event, gesture.purchase)
  }

  cancel() {
    if (!this.gesture) return false
    const previous = this.gesture.previous
    if (this.gesture.wedge) this.suppressWedge = this.gesture.wedge
    const captured = [...this.contacts.entries()]
    this.contacts.clear()
    this.gesture = null
    for (const [id, {surface}] of captured) if (surface.hasPointerCapture(id)) surface.releasePointerCapture(id)
    this.commands.restore(previous)
    return true
  }
}
