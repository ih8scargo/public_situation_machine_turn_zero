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
      initialThing: params.get("thing") ?? this.el.dataset.ninthFieldside,
      ninthHandoff: JSON.parse(this.el.dataset.ninthHandoff ?? "null"),
      confirm: callback => this.pushEvent("confirm_readback", {}, callback),
    })
    if (this.el.dataset.ninthFieldside) {
      this.readFieldside = () => {
        const fieldside = document.getElementById("ninth-conjoint-standing")
        this.composition.regardFieldside(fieldside ? JSON.parse(fieldside.dataset.state) : null)
      }
      this.el.addEventListener("ninth-conjoint-updated", this.readFieldside)
      this.readFieldside()
    }
  },
  disconnected() {
    this.el.querySelector("#conjoint-authority").textContent = "Disconnected from shared Repo readback"
  },
  reconnected() {
    this.composition.reconnect()
  },
  destroyed() {
    if (this.readFieldside) this.el.removeEventListener("ninth-conjoint-updated", this.readFieldside)
    this.composition.destroy()
  },
}

export const NinthConjoint = {
  mounted() {
    this.carry = async event => {
      const input = event.target
      if (input.id !== "ninth-conjoint-file") return
      const [file] = input.files
      if (!file) return
      const expected = this.el.dataset.revision
      const payload = file.size <= 180000 ? await file.text() : ""
      input.value = ""
      this.pushEvent("ninth_command", {action:"carry", expected, payload})
    }
    this.el.addEventListener("change", this.carry)
  },
  updated() {
    document.getElementById("machine-composition")?.dispatchEvent(new Event("ninth-conjoint-updated"))
  },
  destroyed() {
    this.el.removeEventListener("change", this.carry)
  },
}
