export const GroundwardReturn = {
  mounted() {
    this.focusSurface = () => {
      if (this.el.open) {
        const affordance = this.el.querySelector("#profile_name, #steward-relinquish button")
        affordance?.focus({preventScroll: true})
      }
    }
    this.el.addEventListener("toggle", this.focusSurface)
    this.focusSurface()
  },

  destroyed() {
    this.el.removeEventListener("toggle", this.focusSurface)
  }
}
