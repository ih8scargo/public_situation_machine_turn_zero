export const OrdinaryFurnishing = {
  mounted() {
    this.input = new AbortController()
    const options = {signal: this.input.signal}
    const cross = this.el.querySelector("#ordinary-swipe-cross")
    const camera = this.el.querySelector("#ordinary-book-camera")
    const preview = this.el.querySelector("#ordinary-book-preview")
    const release = this.el.querySelector("#ordinary-book-release")
    const appoint = this.el.querySelector("#ordinary-book-appoint")

    this.clearPreview = () => {
      if (this.previewURL) URL.revokeObjectURL(this.previewURL)
      this.previewURL = null
      preview.removeAttribute("src")
      preview.hidden = true
      release.hidden = true
      appoint.hidden = true
    }

    camera.addEventListener("change", () => {
      this.clearPreview()
      const image = camera.files[0]
      if (!image || !image.type.startsWith("image/")) return
      this.previewURL = URL.createObjectURL(image)
      preview.src = this.previewURL
      preview.hidden = false
      release.hidden = false
      appoint.hidden = false
    }, options)

    appoint.addEventListener("click", async () => {
      const image = camera.files[0]
      const draft = this.el.closest("#civic-instrument")?.querySelector("#ordinary-waist-reading")
      const revision = draft?.dataset.draftDigest
      if (!image || !revision) return
      const bytes = await crypto.subtle.digest("SHA-256", await image.arrayBuffer())
      if (camera.files[0] !== image || draft.dataset.draftDigest !== revision) return
      const image_digest = Array.from(new Uint8Array(bytes), value => value.toString(16).padStart(2, "0")).join("")
      this.pushEvent("ordinary-image", {revision, image_digest})
    }, options)

    release.addEventListener("click", () => {
      camera.value = ""
      this.clearPreview()
      camera.focus()
    }, options)

    cross.addEventListener("pointerdown", event => {
      if (!event.isPrimary || event.button !== 0) return
      this.swiped = false
      this.start = {id: event.pointerId, x: event.clientX, y: event.clientY}
      cross.setPointerCapture(event.pointerId)
    }, options)

    cross.addEventListener("pointerup", event => {
      const start = this.start
      this.start = null
      if (start?.id !== event.pointerId) return
      const up = start.y - event.clientY
      if (up < 48 || up <= Math.abs(start.x - event.clientX)) return
      this.swiped = true
      this.el.closest("#civic-instrument")?.querySelector("#ordinary-re-step")?.click()
    }, options)

    cross.addEventListener("pointercancel", () => {this.start = null}, options)
    cross.addEventListener("click", event => {
      if (!this.swiped || event.detail === 0) return
      event.stopPropagation()
      this.swiped = false
    }, options)
  },

  destroyed() {
    this.input.abort()
    this.clearPreview()
  },
}
