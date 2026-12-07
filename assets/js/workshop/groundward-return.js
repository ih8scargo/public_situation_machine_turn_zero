export const GroundwardReturn = {
  mounted() {
    this.focusSurface = () => {
      if (this.el.open) {
        const affordance = this.el.querySelector("#profile_name, #steward-relinquish button")
        affordance?.focus({preventScroll: true})
      }
    }
    this.dismiss = event => {
      if (event.key === "Escape" && this.el.open) {
        event.preventDefault()
        this.el.open = false
        this.el.querySelector("summary").focus({preventScroll: true})
      }
    }
    this.el.addEventListener("toggle", this.focusSurface)
    this.el.addEventListener("keydown", this.dismiss)
    this.focusSurface()
  },

  destroyed() {
    this.el.removeEventListener("toggle", this.focusSurface)
    this.el.removeEventListener("keydown", this.dismiss)
  }
}
