import { mountComposition } from "../../../docs/architecture/inspectioning/one-working-machine/composition-view.mjs"

export const MachineComposition = {
  mounted() {
    const snapshot = JSON.parse(this.el.dataset.snapshot)
    const sourceURL = (path, revision = snapshot.inherited) => new URL(path,
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" + revision +
      "/docs/architecture/inspectioning/one-working-machine/"
    )
    const params = new URL(location.href).searchParams
    this.composition = mountComposition(this.el, snapshot, {
      role: this.el.dataset.role,
      sourceURL,
      inspection: params.get("inspection"),
      initialThing: params.get("thing"),
      confirm: callback => this.pushEvent("confirm_readback", {}, callback),
    })
  },
  disconnected() {
    this.el.querySelector("#conjoint-authority").textContent = "Disconnected from shared Repo readback"
  },
  reconnected() {
    this.composition.reconnect()
  },
  destroyed() {
    this.composition.destroy()
  },
}
