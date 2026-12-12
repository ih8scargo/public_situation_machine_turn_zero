const keySteps = {ArrowLeft: [-24, 0], ArrowRight: [24, 0], ArrowUp: [0, -24], ArrowDown: [0, 24]}

// Translate the rendered Diorama and its inverse ray through the same principal point.
export function shiftPresentation(camera, [x, y], width, height) {
  camera.projectionMatrix.elements[8] -= 2 * x / width
  camera.projectionMatrix.elements[9] += 2 * y / height
  camera.projectionMatrixInverse.copy(camera.projectionMatrix).invert()
}

export class PresentationPurchase {
  offset = [0, 0]

  constructor(grip, center, recess, render, available, signal, flush) {
    Object.assign(this, {grip, recess, render, available, flush})
    this.resize()
    const listen = (node, name, action) => node.addEventListener(name, action, {signal})
    listen(grip, "pointerdown", event => this.start(event))
    listen(grip, "pointermove", event => this.move(event))
    listen(grip, "pointerup", event => this.finish(event.pointerId))
    for (const name of ["pointercancel", "lostpointercapture"]) {
      listen(grip, name, event => this.cancel(event.pointerId))
    }
    listen(grip, "keydown", event => {
      const step = keySteps[event.key]
      if (!step || this.active || !available() || event.altKey || event.ctrlKey || event.metaKey) return
      event.preventDefault()
      this.nudge(step)
    })
    listen(center, "click", () => {
      if (!this.active && available()) {
        this.offset = [0, 0]
        this.render()
      }
    })
  }

  resize() {
    // Retain at least 70% of the centered square's span on each axis.
    this.cap = Math.floor(this.recess.clientWidth * .30)
    this.fit()
  }

  fit(offset = this.offset) {
    this.offset = offset.map(value => Math.min(this.cap, Math.max(-this.cap, value)))
    return this.offset
  }

  nudge([dx, dy]) {
    this.fit([this.offset[0] + dx, this.offset[1] + dy])
    this.render()
  }

  start(event) {
    if (this.active || !event.isPrimary || event.button !== 0 || !this.available()) return
    this.active = {
      pointer: event.pointerId, x: event.clientX, y: event.clientY, prior: [...this.offset]
    }
    this.grip.setPointerCapture(event.pointerId)
    this.grip.focus({preventScroll: true})
  }

  move(event) {
    const drag = this.active
    if (!drag || drag.pointer !== event.pointerId) return
    this.fit([drag.prior[0] + event.clientX - drag.x, drag.prior[1] + event.clientY - drag.y])
    this.render()
  }

  finish(pointer) {
    if (this.active?.pointer !== pointer) return
    this.active = null
    if (this.grip.hasPointerCapture(pointer)) this.grip.releasePointerCapture(pointer)
    this.flush()
  }

  cancel(pointer = this.active?.pointer) {
    if (!this.active || this.active.pointer !== pointer) return false
    this.fit(this.active.prior)
    this.render()
    this.finish(pointer)
    return true
  }
}
