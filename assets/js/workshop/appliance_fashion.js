export const ApplianceFashion = {
  mounted() {
    this.open = false
    this.inspectionEquivalents = false
    this.app = this.el.closest("#human-machine")
    const entryOffices = {"#machine-gallery": "gallery", "#machine-story":"story", "#machine-fountain-pathway":"fountain"}
    this.localOffice = entryOffices[window.location.hash] ?? null
    this.wasRegard = this.regard()
    this.place = () => this.placeFashioning()
    this.show = event => {
      const scene = this.activeAperture()
      if (!scene) return
      this.open = true
      this.originAffordment = event?.target?.closest?.("button")
      scene.scrollIntoView({block:"nearest",behavior:"instant"})
      this.placeFashioning()
      this.el.querySelector("#machine-words, #appliance-fashion-close")?.focus({preventScroll:true})
    }
    this.close = () => {
      this.open = false
      this.placeFashioning()
      const trigger = this.originAffordment?.isConnected
        ? this.originAffordment
        : this.el.querySelector("#appliance-fashion-open")
      trigger?.focus({preventScroll:true})
    }
    this.compare = () => {
      if (this.open) {
        this.open = false
        this.placeFashioning()
      }
    }
    this.nativeOffice = event => {
      const office = event.detail?.office
      if (office === "fashion") {
        this.show(event)
        return
      }
      if (office === "at-rest") {
        this.el.querySelector("#machine-at-rest")?.scrollIntoView({block:"nearest"})
        return
      }
      if (!["fountain", "gallery", "story"].includes(office)) return
      this.localOffice = office
      this.placeOffices()
      const local = this.app?.querySelector(`[data-appliance-office="${office}"]`)
      if (office === "fountain" && event.detail?.room)
        local?.querySelector("#fountain-room")?.setAttribute("open", "")
      local?.scrollIntoView({block:"nearest"})
    }
    this.stageNativeThing = event => {
      if (event.detail?.thing !== "seat" || this.regard() === "tf") return
      const ordinary = this.app.querySelector("#fourteenth-machine")
      if (ordinary && !(ordinary.dataset.phase === "pocketing" && ordinary.dataset.room === "ROOMING/01")) return
      this.pushEvent("material_stage_native", {thing: "seat"}, reply => {
        if (reply?.ready) this.show(event)
      })
    }
    this.returnNative = () => {
      this.localOffice = null
      this.placeOffices()
    }
    this.click = event => {
      const {target} = event
      if (target.closest("#machine-equivalent-controls")) {
        this.inspectionEquivalents = !this.inspectionEquivalents
        this.placeOffices()
      }

      if (target.closest("#appliance-fashion-open")) this.open ? this.close() : this.show(event)
      if (target.closest("#appliance-fashion-close")) this.close()
      if (target.closest("[data-gallery-compare]")) this.compare()
    }
    this.escape = event => {
      if (event.key === "Escape" && this.open) {
        event.preventDefault()
        this.close()
      }
    }
    this.el.addEventListener("click",this.click)
    this.el.addEventListener("keydown",this.escape)
    this.el.addEventListener("machine:open-fashion",this.show)
    this.el.addEventListener("machine:open-native-office",this.nativeOffice)
    this.el.addEventListener("machine:stage-native-thing",this.stageNativeThing)
    this.el.addEventListener("machine:native-return",this.returnNative)
    this.el.addEventListener("machine:historical-comparison",this.compare)
    this.resize = new ResizeObserver(this.place)
    this.resize.observe(this.el.querySelector("#machine-at-rest"))
    this.placeFashioning()
    this.placeOffices()
  },

  updated() {
    const next = this.regard()
    if (this.wasRegard !== next) {
      this.wasRegard = next
      this.open = false
    }
    this.placeFashioning()
    this.placeOffices()
  },

  placeOffices() {
    if (!this.app) return
    this.app.dataset.inspectionEquivalents = String(this.inspectionEquivalents)
    this.el.querySelector("#machine-equivalent-controls")?.setAttribute("aria-expanded", String(this.inspectionEquivalents))
    for (const office of this.app.querySelectorAll("[data-appliance-office]")) {
      const corresponding = office.dataset.applianceOffice
      const diagnosticTF = this.app.dataset.fourteenthOrdinary !== "true" && this.regard() === "tf"
      const native = corresponding === this.localOffice || (corresponding === "story" && diagnosticTF)
      office.dataset.applianceOpen = String(native)
    }
  },

  regard() {
    return this.el.querySelector("#machine-material-state")?.dataset.regard
  },

  activeAperture() {
    if (this.app?.dataset.fourteenthOrdinary === "true" && this.app.dataset.fourteenthDiorama !== "true")
      return this.el.querySelector("#fourteenth-aperture")
    return this.el.querySelector("#conjoint-scene")
  },

  placeFashioning() {
    const story = this.el.querySelector("#machine-story")
    const scene = this.activeAperture()
    const trigger = this.el.querySelector("#appliance-fashion-open")
    const close = this.el.querySelector("#appliance-fashion-close")
    if (!(story && scene && close)) return
    story.dataset.inAperture = String(this.open)
    trigger?.setAttribute("aria-expanded",String(this.open))
    close.hidden = !this.open
    if (!this.open) return

    const square = scene.getBoundingClientRect()
    const frame = this.el.getBoundingClientRect()
    story.style.setProperty("--fashion-side",`${square.width}px`)
    story.style.setProperty("--fashion-x",`${square.left - frame.left + square.width / 2}px`)
    story.style.setProperty("--fashion-y",`${square.top - frame.top + square.height / 2}px`)
  },

  destroyed() {
    this.el.removeEventListener("click",this.click)
    this.el.removeEventListener("keydown",this.escape)
    this.el.removeEventListener("machine:open-fashion",this.show)
    this.el.removeEventListener("machine:open-native-office",this.nativeOffice)
    this.el.removeEventListener("machine:stage-native-thing",this.stageNativeThing)
    this.el.removeEventListener("machine:native-return",this.returnNative)
    this.el.removeEventListener("machine:historical-comparison",this.compare)
    this.resize.disconnect()
  }
}
