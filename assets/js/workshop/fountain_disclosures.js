export const FountainDisclosures = {
  beforeUpdate() {
    this.disclosures = new Map([...this.el.querySelectorAll("details[id]")].map(node => [node.id, node.open]))
  },

  updated() {
    for (const node of this.el.querySelectorAll("details[id]")) {
      if (this.disclosures.has(node.id)) node.open = this.disclosures.get(node.id)
    }
  },
}
