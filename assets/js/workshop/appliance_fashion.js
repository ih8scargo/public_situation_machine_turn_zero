export const ApplianceFashion = {
  mounted() {
    this.open = false
    this.wasRegard = this.regard()
    this.place = () => this.placeFashioning()
    this.show = () => {
      const scene = this.el.querySelector("#conjoint-scene")
      if (!scene) return
      this.open = true
      scene.scrollIntoView({block:"nearest",behavior:"instant"})
      this.placeFashioning()
      this.el.querySelector("#machine-words, #appliance-fashion-close")?.focus({preventScroll:true})
    }
    this.close = () => {
      this.open = false
      this.placeFashioning()
      this.el.querySelector("#appliance-fashion-open")?.focus({preventScroll:true})
    }
    this.compare = () => {
      if (this.open) {
        this.open = false
        this.placeFashioning()
      }
    }
    this.click = ({target}) => {
      if (target.closest("#appliance-fashion-open")) this.open ? this.close() : this.show()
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
    this.el.addEventListener("machine:historical-comparison",this.compare)
    this.resize = new ResizeObserver(this.place)
    this.resize.observe(this.el.querySelector("#machine-at-rest"))
    this.placeFashioning()
  },

  updated() {
    const next = this.regard()
    if (this.wasRegard !== next) {
      this.wasRegard = next
      this.open = false
    }
    this.placeFashioning()
  },

  regard() {
    return this.el.querySelector("#machine-material-state")?.dataset.regard
  },

  placeFashioning() {
    const story = this.el.querySelector("#machine-story")
    const scene = this.el.querySelector("#conjoint-scene")
    const trigger = this.el.querySelector("#appliance-fashion-open")
    const close = this.el.querySelector("#appliance-fashion-close")
    if (!(story && scene && trigger && close)) return
    story.dataset.inAperture = String(this.open)
    trigger.setAttribute("aria-expanded",String(this.open))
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
    this.el.removeEventListener("machine:historical-comparison",this.compare)
    this.resize.disconnect()
  }
}
