import { mountComposition } from "../../../docs/architecture/inspectioning/one-working-machine/composition-view.mjs"

export const MachineComposition = {
  mounted() {
    const snapshot = JSON.parse(this.el.dataset.snapshot)
    const base = new URL(
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" + snapshot.inherited +
      "/docs/architecture/inspectioning/one-working-machine/"
    )
    this.composition = mountComposition(this.el, snapshot, {
      role: this.el.dataset.role,
      sourceURL: path => new URL(path, base),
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
