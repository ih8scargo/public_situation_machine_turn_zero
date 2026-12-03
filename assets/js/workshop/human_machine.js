import {mountFountainStage} from "../../../docs/architecture/inspectioning/one-working-machine/fountain-stage.mjs"
import {registeredInscriptionThings} from "../../../docs/architecture/inspectioning/one-working-machine/inscription-placement.mjs"
import {mountNativeCobStage} from "../../../docs/architecture/inspectioning/one-working-machine/native-cob-stage.mjs"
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

    const inscriptionThings = Object.values(registeredInscriptionThings(snapshot) ?? {}).map(record => ({...record,
      standing: "Registered reference", group: "Projectioning", nativeOffice: true}))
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
      mountFountain: mountFountainStage,
      mountNativeCob: mountNativeCobStage,
      inscriptionThings,
    })

    this.station = event => this.viewer.regardStation(event.detail)
    this.composed = event => this.viewer.regardFourteenth(event.detail)
    this.el.addEventListener("machine:composed-regarding", this.composed)
    this.el.addEventListener("machine:regard-station", this.station)
    this.input = event => {
      if (event.target.id === "machine-words") this.viewer.previewWords(event.target.value)
    }
    document.addEventListener("input", this.input)
    this.material = document.getElementById("machine-material-state")
    this.fountain = document.getElementById("machine-fountain")
    if (this.fountain) {
      this.readFountain()
      this.fountainObserver = new MutationObserver(() => this.readFountain())
      this.fountainObserver.observe(this.fountain, {attributes: true, attributeFilter: ["data-fountain-reading"]})
    }
    const story = document.getElementById("machine-story")
    if (story) {
      this.fashionObserver = new MutationObserver(() => this.viewer.fountainFashion(story.dataset.inAperture === "true"))
      this.fashionObserver.observe(story, {attributes: true, attributeFilter: ["data-in-aperture"]})
    }
    if (this.material) {
      this.readMaterial()
      this.observer = new MutationObserver(() => this.readMaterial())
      this.observer.observe(this.material, {attributes:true, attributeFilter:["data-state", "data-regard", "data-vamp-authority"]})
    }
  },

  readFountain() {
    this.viewer.regardFountain(JSON.parse(this.fountain.dataset.fountainReading || "null"))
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
    if (this.fountain) this.readFountain()
  },

  destroyed() {
    document.removeEventListener("input", this.input)
    this.el.removeEventListener("machine:regard-station", this.station)
    this.el.removeEventListener("machine:composed-regarding", this.composed)
    this.observer?.disconnect()
    this.fountainObserver?.disconnect()
    this.fashionObserver?.disconnect()
    this.viewer.destroy()
  },
}
