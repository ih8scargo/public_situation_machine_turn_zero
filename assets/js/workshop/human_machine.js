import {mountVampStage} from "../../../docs/architecture/inspectioning/one-working-machine/vamp-stage.mjs"
import {mountComposition} from "../../../docs/architecture/inspectioning/one-working-machine/composition-view.mjs"

export const HumanMachine = {
  mounted() {
    const snapshot = JSON.parse(this.el.dataset.snapshot)
    const address = new URL(location.href).searchParams
    const geometryRegister = JSON.parse(this.el.dataset.geometryRegister || "null")
    const sourceURL = (path, revision = snapshot.inherited) => new URL(path,
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" + revision +
      "/docs/architecture/inspectioning/one-working-machine/"
    )

    this.viewer = mountComposition(this.el, snapshot, {
      role: this.el.dataset.regard,
      sourceURL,
      initialThing: address.get("thing"),
      initialPose: address.get("pose"),
      ninthHandoff: geometryRegister?.handoff,
      geometryRegister,
      confirm: callback => this.pushEvent("confirm_readback", {}, callback),
      humanAppliance: true,
      mountVamp: mountVampStage,
    })

    this.input = event => {
      if (event.target.id === "machine-words") this.viewer.previewWords(event.target.value)
    }
    document.addEventListener("input", this.input)
    this.material = document.getElementById("machine-material-state")
    if (this.material) {
      this.readMaterial()
      this.observer = new MutationObserver(() => this.readMaterial())
      this.observer.observe(this.material, {attributes:true, attributeFilter:["data-state", "data-regard", "data-vamp-authority"]})
    }
  },

  readMaterial() {
    this.viewer.setRegard(this.material.dataset.regard)
    this.viewer.regardFieldside(JSON.parse(this.material.dataset.state))
    this.viewer.regardVamp(JSON.parse(this.material.dataset.vampAuthority || "null"))
    this.viewer.previewWords(document.getElementById("machine-words")?.value)
  },

  disconnected() {
    this.el.querySelector("#conjoint-authority").textContent = "Waiting for the private Machine to reconnect"
  },

  reconnected() {
    this.viewer.reconnect()
    if (this.material) this.readMaterial()
  },

  destroyed() {
    document.removeEventListener("input", this.input)
    this.observer?.disconnect()
    this.viewer.destroy()
  },
}
