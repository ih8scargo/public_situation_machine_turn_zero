export const ReciprocalRegarding = {
  mounted() {
    this.listeners = new AbortController()
    const options = {signal: this.listeners.signal}
    this.el.addEventListener("pointerdown", event => {
      if (event.button !== 0 || this.purchase) return
      this.purchase = {id: event.pointerId, x: event.clientX, y: event.clientY}
      this.el.setPointerCapture(event.pointerId)
    }, options)
    this.el.addEventListener("pointerup", event => {
      const start = this.purchase
      if (!start || event.pointerId !== start.id) return
      this.purchase = null
      const x = event.clientX - start.x
      const y = event.clientY - start.y
      if (Math.hypot(x, y) < 7) return
      const width = this.el.getBoundingClientRect().width
      this.regard(Math.abs(x) >= Math.abs(y) ? 85 * x / width : 0,
        Math.abs(y) > Math.abs(x) ? y / width : 0)
    }, options)
    this.el.addEventListener("pointercancel", () => { this.purchase = null }, options)
    this.el.addEventListener("keydown", event => {
      const changes = {ArrowLeft: [-20, 0], ArrowRight: [20, 0], ArrowUp: [0, -0.18], ArrowDown: [0, 0.18]}
      if (changes[event.key]) {
        event.preventDefault()
        this.regard(...changes[event.key])
      } else if (event.key === "Home") {
        event.preventDefault()
        this.pushEvent("reciprocal-registration", {operation: "return-view", side: this.el.dataset.side})
      }
    }, options)
  },
  regard(yaw, distance) {
    this.pushEvent("reciprocal-registration", {
      operation: "regard", side: this.el.dataset.side,
      yaw: Math.max(-90, Math.min(90, yaw)),
      distance: Math.max(-1, Math.min(1, distance)),
    })
  },
  destroyed() { this.listeners.abort() },
}
