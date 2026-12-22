import {marker, stroke} from "./at-rest-architecture"

const format = point => point?.map(n => Number(n.toFixed(9))).join(", ") ?? "NIL"
const number = value => value == null ? "NIL" : Number(value.toFixed(9))
const result = value => ({hit: "HIT", miss: "MISS", unknown: "UNKNOWN", not_due: "No finite incidence due",
  behind: "MISS · behind origin", parallel: "MISS · parallel", skew: "MISS · skew", resolved: "Resolved"})[value] ?? value

const principalRoles = {
  thing: ["Thing OVER ACROSS", "Seated Regarding FROM HERE", "The finite Screen and the two modeled Eye references stand ALONGSIDE WITH."],
  screen: ["Finite Screen", "Thing OVER ACROSS", "Ordered Screen edges supply the finite support."],
  head: ["FOR Head", "Tail or prepared receiving reference", "The bodily Eye and signed receiver frame stand ALONGSIDE WITH. A Head endpoint has its own source."]
}

export class AtRestFourPoints {
  constructor(tuple, panel) {
    this.tuple = tuple
    this.panel = panel
    this.fields = Object.fromEntries(["candidate", "principal", "case", "status", "reading", "phase", "joint", "register",
      "card", "motor", "cob-choice", "cob"].map(key => [key, panel.querySelector(`[data-four-${key}]`)]))
    tuple.appliance.listen(panel, "toggle", () => tuple.present())
    tuple.appliance.listen(panel, "change", event => {
      if (event.target === this.fields.principal && this.fields.principal.value !== "head")
        this.fields.case.value = this.fields.principal.value
      if (event.target === this.fields.phase) this.fields.joint.replaceChildren()
      tuple.present()
    })
    tuple.appliance.listen(panel.querySelector("[data-four-reset]"), "click", () => {
      this.reset()
      tuple.present()
    })
  }

  reset() {
    const f = this.fields
    f.candidate.value = "eyes_hips"
    f.principal.value = f.case.value = "thing"
    f.phase.value = "Elected Regarding"
    f.joint.replaceChildren()
    f.card.value = "0"
    f["cob-choice"].value = "cross"
  }

  clear() {
    this.panel.open = false
    this.reset()
    for (const name of ["status", "reading", "register", "motor", "cob"])
      this.fields[name].textContent = ""
  }

  present(data, occurrence, mark) {
    if (!this.panel.open || !data) return
    const f = this.fields
    const {upper, lower, conditions} = data
    const selected = upper.cases[f.case.value]
    const points = data.candidates[f.candidate.value]
    const [principal, counterpart, alongside] = principalRoles[f.principal.value]
    const native = point => this.tuple.native(point)
    const layer = this.tuple.layer
    const thing = selected.target.point
    const screen = upper.screen.center
    const filedHead = data.candidates.head_eye[1]?.point

    layer.add(stroke(upper.screen.corners.map(native), f.principal.value === "screen" ? 0x67e8ca : 0x7d9aab, {closed: true}))
    layer.add(marker(native(thing), f.principal.value === "thing" ? 0xffcf8d : 0x9b9caa, .055))
    if (filedHead) layer.add(marker(native(filedHead), f.principal.value === "head" ? 0xffcf8d : 0xa594c5, .052))
    for (const ray of selected.rays) {
      const toward = ray.origin.map((value, i) => value + ray.direction[i] * Math.max(1.5,
        selected.resolve.parameters?.[0] ?? 1.5))
      layer.add(stroke([native(ray.origin), native(toward)], 0x7ddac7))
    }
    for (const point of points)
      if (point.point) layer.add(marker(native(point.point), 0xc9aef7, .031))
    if (selected.resolve.point) layer.add(marker(native(selected.resolve.point), 0xfac477, .037))
    this.tuple.appliance.invalidate()

    const account = mark
      ? `Selected address ${mark.address} of ${occurrence.addresses.length}, ${JSON.stringify(mark.glyph)} · identity ${mark.identity}. File ${occurrence.file?.id ?? "NIL"}, TERM ${occurrence.term}, reciprocal debit ${occurrence.reciprocal_debit ?? "NIL"}.`
      : "No selected authored occurrence in this phase."
    const nativeEye = upper.native.eye
    const nativeSacral = upper.native.sacralRay
    const nativeLight = upper.native.light
    const hips = lower.hips
    const actual = this.tuple.appliance.context.restep
    f.status.textContent = `View ${data.chart} · principal ${principal} · ${selected.label} · ${result(selected.resolve.result)} · TURN ${data.turn}.`
    f.reading.textContent = [
      `${data.authority} · ${data.build} · signed axes ${data.frame.axes.map(format).join(" / ")}. All measures EX-TENT unless stated.`,
      `Principal ${principal}. Counterpart ${counterpart}. ${alongside}`,
      ...points.map(point => `${point.name} · ${point.kind.replaceAll("_", " ")} · ${format(point.point)} · ${point.source}.`),
      `Actual modeled single Eye ${format(nativeEye.origin)} direction ${format(nativeEye.direction)}. Shaft tip ${format(upper.eye_tip)}. Transverse drawing attachments ${upper.drawing_points.length} remain drawing marks. Card pairedEyes are chart-local optical references.`,
      `Native Eye–Sacral resolver ${format(upper.native.cross)} · parameters ${format(upper.native.rayParameters)} · residual ${number(upper.native.residual)}. Sacral Ray ${format(nativeSacral.origin)} direction ${format(nativeSacral.direction)}. Independent Projectioning Light ${format(nativeLight.origin)} direction ${format(nativeLight.direction)}.`,
      `Two Eye references are a PRETEND .06 transverse comparison. Measured bilateral spacing NIL. ${selected.label}.`,
      ...selected.rays.map((ray, i) => {
        const hit = selected.screen[i]
        return `Ray ${i + 1} from ${format(ray.origin)} direction ${format(ray.direction)}. Finite Screen ${result(hit.result)} · point ${format(hit.cut?.point)} · signed t ${number(hit.cut?.parameter)} · UV ${format(hit.cut?.uv)} · margin ${number(hit.margin)}.`
      }),
      `Resolved point ${format(selected.resolve.point)}, signed parameters ${format(selected.resolve.parameters)}, residual ${number(selected.resolve.residual)}. Screen center ${format(screen)} · ${upper.screen.source}. Thing ${format(thing)} · ${selected.target.source}. Distance from the selected target ${number(selected.target_residual)}.`,
      `Seat ${format(lower.seat)}, sacral pivot ${format(lower.pivot)} axis ${format(lower.signed_pivot_axis)}. Native XT ${format(hips.native.XT)} and YT ${format(hips.native.YT)}. Centered PRETEND XT ${format(hips.centered.XT)} and YT ${format(hips.centered.YT)} retain YT-higher readiness. Upper span ${number(lower.eye_pair_span)} and lower span ${number(lower.centered_span)} have separate offices. HALF FOR HERE and HALF FOR PRETENDING appoint no measured ratio.`,
      `Actual native state · TURN ${data.turn}, ${actual?.token ? "Projectioning Cross locked" : "no active Projectioning Cross lock"}. ${conditions.particular_Wall ? "Current Wall election evidenced" : "Wall election not evidenced"}. Other owner's election NIL in this reading. ${account}`,
      "The modeled Eye comparison sets no requirement on eyesight, position or manner of Regarding."
    ].join("\n")
    this.presentRegister(data, occurrence, mark)
    this.presentMotor(data)
    this.presentCob(data, layer, native)
  }

  presentRegister(data, occurrence, mark) {
    const f = this.fields
    const rows = data.register.rows
    const phases = [...new Set(rows.map(row => row.phase))]
    if (!f.phase.options.length) this.tuple.options(f.phase, phases.map(phase => [phase, phase]), "Elected Regarding")
    const phase = f.phase.value
    const relevant = rows.filter(row => row.phase === phase)
    const value = f.joint.value
    this.tuple.options(f.joint, relevant.map((row, i) => [i, row.joint]), value)
    const row = relevant[Number(f.joint.value)]

    const entries = [
      [`${row.joint} · ${result(row.result)}`, `${phase} · ${data.chart} · ${data.build} · ${row.source}`],
      ["Principal / action due", row.principal],
      ["ALONGSIDE WITH", row.alongside],
      ["Signed FROM and TOWARD", `${format(row.from)} → ${format(row.toward)}`],
      ["Finite margin / residual / separate measure", `${number(row.margin)} / ${number(row.residual)} / ${number(row.measurement)} ${row.units}`],
      ["Disposition and next effective test", `${row.disposition} · ${row.responsible}`],
      ["Current read context", mark
        ? `Authenticated owner-local File ${occurrence.file?.id ?? "NIL"} · TERM ${occurrence.term} · selected address ${mark.address} · TURN ${data.turn}. This selection does not bind a detached fixture.`
        : "No currently selected authored occurrence."],
      ["Inherited holds", `${data.register.carried.length} source clauses retained · ${data.register.carried_source}`]
    ]
    f.register.replaceChildren(...entries.flatMap(([label, text]) => {
      const term = document.createElement("dt")
      const detail = document.createElement("dd")
      term.textContent = label
      detail.textContent = text
      return [term, detail]
    }))
  }

  presentMotor(data) {
    const f = this.fields
    if (!f.card.options.length) this.tuple.options(f.card, data.motor.map(row => [row.ordinal, row.ordinal]), 0)
    const current = data.motor[Number(f.card.value)]
    const state = data.conditions
    f.motor.textContent = [
      `Card ${current.ordinal} · predecessor ${current.predecessor ?? "NIL"} · successor ${current.successor ?? "NIL"}.`,
      ...Object.entries(current.faces).map(([course, face]) =>
        `${course} face ${face.title} · ${face.office} · support ${face.related.join(", ")} · ordered boundary ${face.boundary.join(" → ")} · FROM ${format(face.incoming)} TOWARD ${format(face.outgoing)} · ${face.standing} · ${face.source.path} · ${face.source.entry}.`),
      `${current.active}. ${current.transition}. ${current.refusal}. Mounted WEDGING NIL.`,
      `Native seated predicate: prepared Seat plus active Clasped Passage · ${state.prepared_seat ? "prepared" : "absent"} Seat · ${state.active_passage ? "active" : "absent"} passage. Purchase predicate: purchaseTaken · ${state.purchase_taken ? "present" : "absent"}.`,
      state.rule ? `Current bound rule · IF ${state.rule.if} THEN ${state.rule.then} · ready ${state.rule.ready} · result ${state.rule.result ?? "NIL"}.` :
        "Current IF–THEN rule NIL. A locally elected Wall and applicable condition precede any result.",
      "Informational Hailing and independent voluntary elections remain separate from the Card map, from archival offsets and from ordinary Regarding. NO MOTOR TURN WITHOUT RE-STEPPING."
    ].join("\n")
  }

  presentCob(data, layer, native) {
    const f = this.fields
    const study = f["cob-choice"].value
    const cob = data.cob
    const entry = cob[study]
    if (study !== "keyboard")
      layer.add(stroke([native(entry.from), native(entry.toward)], 0xffb568))
    f.cob.textContent = [
      ...cob.inscription,
      `Established short title ${cob.short}. ${study === "keyboard"
        ? `Curved margin ${number(entry.curved)} · chord margin ${number(entry.chord)} · signed gain ${number(entry.gain)}. ${entry.source}.`
        : `FROM ${format(entry.from)} TOWARD ${format(entry.toward)} · OUT axis ${format(entry.axis)} · OUT ${number(entry.out)} · UP ${number(entry.up)} · transverse ${number(entry.transverse)} · chord ${number(entry.chord)} · developed ${number(entry.developed)} EX-TENT. ${entry.sampled_out ? "Sampled OUT bounds " + format(entry.sampled_out) + " EX-TENT." : ""}`}`,
      "Actual signed mounted TENTH extremity and common support remain unregistered. Paired approach requires each owner’s evidence."
    ].join("\n")
  }
}
