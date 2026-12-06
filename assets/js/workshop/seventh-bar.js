export const SeventhBar = {
  mounted() {
    this.listeners = new AbortController()
    const options = {signal: this.listeners.signal}

    this.el.addEventListener("pointerdown", event => {
      if (event.button !== 0 || event.target.id !== "seventh-bar-draw") return
      this.draw = {
        token: this.el.dataset.stageToken,
        pointer: event.pointerId,
        x: event.clientX,
        y: event.clientY
      }
      this.el.setPointerCapture(event.pointerId)
    }, options)

    this.el.addEventListener("pointerup", event => {
      const draw = this.draw
      if (draw?.pointer !== event.pointerId) return
      this.draw = null
      const toward = event.clientY - draw.y
      const across = event.clientX - draw.x

      if (toward >= 18 && toward > Math.abs(across)) {
        this.pushEvent("card-motor", {operation: "stage_seventh", token: draw.token})
      } else if (Math.abs(across) >= 10 && Math.abs(across) > Math.abs(toward)) {
        const svg = this.el.querySelector("#shellhouse-seam")
        const range = this.el.querySelector("#transverse-regarding-station")
        const ends = svg.querySelector(".shellhouse-seam-line").points
        const point = new DOMPoint(event.clientX, event.clientY).matrixTransform(svg.getScreenCTM().inverse())
        const start = ends.getItem(0).x
        const finish = ends.getItem(1).x
        const proportion = (point.x - start) / (finish - start)
        range.value = Math.round(Number(range.min) + proportion * (Number(range.max) - Number(range.min)))
        range.dispatchEvent(new Event("input", {bubbles: true}))
      }
    }, options)

    for (const event of ["pointercancel", "lostpointercapture"]) {
      this.el.addEventListener(event, () => { this.draw = null }, options)
    }
  },

  destroyed() {
    this.listeners.abort()
  }
}
