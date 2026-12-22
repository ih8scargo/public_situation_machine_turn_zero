import {marker, stroke} from "./at-rest-architecture"

const original = () => ({letter: "0", office: "trace", control: "filed", receiver: "fixed_eye"})
const unit = n => n == null ? "NIL" : Number(n.toFixed(9))
const coord = p => p?.map(unit).join(", ") ?? "NIL"
const path = p => p.map(coord).join(" → ")

export class AtRestToeCurvature {
  constructor(tuple, panel) {
    this.tuple = tuple
    this.panel = panel
    this.views = {A: original(), B: original()}
    this.fields = Object.fromEntries(["letter", "office", "control", "receiver", "status", "reading", "projection"]
      .map(key => [key, panel.querySelector(`[data-toes-${key}]`)]))
    tuple.appliance.listen(panel, "toggle", () => tuple.present())
    tuple.appliance.listen(panel, "change", ({target}) => {
      if (!tuple.ready()) return
      const key = target.dataset.toesChoice
      if (key) this.views[tuple.reading.chart][key] = target.value
    })
    tuple.appliance.listen(panel.querySelector("[data-toes-reset]"), "click", () => {
      if (!tuple.ready()) return
      this.views[tuple.reading.chart] = original()
      tuple.present()
    })
  }

  clear() {
    this.panel.open = false
    this.views = {A: original(), B: original()}
    for (const name of ["status", "reading", "projection"]) this.fields[name].textContent = ""
  }

  present(data, occurrence, mark) {
    if (!data || !this.panel.open) return
    const {layer} = this.tuple
    const f = this.fields
    const state = this.views[data.chart]
    if (!f.letter.options.length)
      this.tuple.options(f.letter, data.letters.map((letter, index) => [index, `${letter.glyph} · ROOM ${index + 1}`]), state.letter)
    for (const key of Object.keys(state)) f[key].value = state[key]
    const letter = data.letters[Number(state.letter)]
    const image = letter.projection[state.receiver]
    const recorded = mark && data.authored?.toe_order.find(row => row.address === mark.address && row.mark_identity === mark.identity)
    const trace = state.office === "trace"
    const returned = state.office === "return"
    const swapped = state.control === "swapped"
    const noGuide = state.control === "guide"
    const reversed = state.control === "reverse"
    const absent = state.control === "missing"
    const mismatched = state.control === "address"
    const toes = swapped ? [...letter.toes].reverse() : absent ? letter.toes.slice(0, 1) : letter.toes
    const centerline = reversed ? [...letter.centerline].reverse() : letter.centerline
    const native = p => this.tuple.native(p)

    layer.add(stroke(data.shared.road.map(native), 0x688e8b),
      stroke(data.shared.incoming_rail.map(native), 0x8c899a),
      stroke(centerline.map(native), 0xeaba7d),
      stroke(letter.material.map(native), 0x89dbca, {closed: true}),
      marker(native(data.seat), 0x88bbca, .045))
    if (noGuide) layer.add(marker(native(letter.without_guide.quarter_turn_crown), 0xc28487, .043))
    else layer.add(stroke(letter.guide.points.map(native), 0xb6a2e4))
    for (const toe of toes) layer.add(marker(native(toe.attached_reference), 0xe7be83, .048))
    const cob = returned ? data.cob.alongside : trace ? centerline.at(-1) : centerline[1]
    layer.add(marker(native(cob), 0xf8e4a8, .070))
    if (returned) layer.add(stroke([native(centerline.at(-1)), native(cob)], 0xf8e4a8, {dashed: true}))
    for (const cut of image.material) {
      if (cut?.parameter > 0) layer.add(marker(native(cut.point), cut.inside ? 0x9fd9ed : 0xc28487, .035))
    }
    this.tuple.appliance.invalidate()

    const office = trace ? "COB traces the Glass" : returned ? "COB returns ALONGSIDE WITH" : "Doll holds the two Toe registrations"
    const refusal = swapped ? "REFUSED · reversed Leading and Trailing order" :
      absent ? "UNKNOWN · Trailing Toe withheld" :
      noGuide ? "UNKNOWN · roll about the two-Toe chord requires the separate guide or transverse constraint" :
      mismatched ? "REFUSED · authored address does not appoint the ROOM specimen" :
      reversed ? "Adverse read · reversed source direction changes the sign of curvature" :
      "Candidate · two ordered Toe registrations and a separate guide"
    f.status.textContent = `View ${data.chart} · ${office} · ${letter.glyph} · ${refusal} · TURN ${data.turn}.`
    f.reading.textContent = [
      mark ? `Authenticated address ${mark.address} of ${occurrence.addresses.length} · glyph ${JSON.stringify(mark.glyph)} · occurrence ${mark.identity} · File ${occurrence.file?.id ?? "NIL"} · TERM ${occurrence.term} · reciprocal debit ${occurrence.reciprocal_debit ?? "NIL"}.`
        : "No selected authored occurrence.",
      recorded ? `This exact source records the ordered Toe offices ${recorded.offices.join(" → ")}. Mounted coordinates NIL.`
        : "Authored Toe coordinates and the signed Road-to-Toe binding require the same occurrence.",
      `First unsupported joint · signed same-occurrence placement from authored Glass mark and COB pointing to the inner Projectioning Crossing and Doll carriage. The illustrative ROOM address is separate. ${data.source}.`,
      `ROOM letter ${letter.identity}. Wedge ${letter.material_id}. Fixed ${letter.allocation} nominal top-to-bottom EX-TENT, conversion held. Curved material coordinates ${path(letter.material)}.`,
      ...toes.map(toe => `${toe.office} Toe · source address ${unit(toe.address)} · signed point ${coord(toe.attached_reference)} · candidate edge residual ${unit(toe.rail_edge_residual)} EX-TENTS.`),
      `Toe spacing ${absent ? "UNKNOWN" : unit(letter.toe_spacing)} EX-TENTS. Carriage tangent ${coord(letter.frame.tangent)} · transverse ${coord(letter.frame.transverse)} · normal ${coord(letter.frame.normal)}. Upper guide offset ${unit(letter.frame.guide_offset)} EX-TENTS. ${refusal}.`,
      noGuide ? `A 90° roll about the Toe chord retains both points and displaces the crown ${unit(letter.without_guide.crown_displacement)} EX-TENTS. No new joint is assigned.` : "",
      `Straight incoming Rail ${path(data.shared.incoming_rail)}. COB and Lettering use ${data.shared.id}; same exact source samples ${data.shared.cob_same_line ? "YES" : "NO"}. Signed turn per extent ${unit(reversed ? letter.reverse_turn_per_extent : letter.signed_turn_per_extent)} rad/EX-TENT.`,
      `COB read point ${coord(cob)}. ${returned ? "The illustrative Toe points, guide and material retain their coordinates as the COB marker returns, with the Seat and Eye held." : "Glass, COB pointing and the Doll carriage retain separate sources."} ${data.cob.alongside_source}. Mounted Return NIL.`,
      `Retained finite Doll MISS ${unit(data.doll.direct_miss?.margin)} EX-TENTS. Curvingable Thing, Inkwell and Mixing remain their own offices. ${data.references.mixing}. Gauge ${data.references.gauge}.`,
      `Invariant HERE center ${coord(data.references.framing.center)} · ${unit(data.references.framing.edge)} CUBICAL · ${data.references.framing.source}.`
    ].filter(Boolean).join("\n")
    f.projection.textContent = [
      `Intended flat material coordinates ${path(letter.flat)}. This is the source flat wedge presentation; material shape stays in the source.`,
      `Comparison FROM ${coord(image.origin)}. ${state.receiver === "changed_receiver" ? data.references.screen : data.references.flat}. ${state.receiver === "substituted_origin" ? "Substituted Perch origin · adverse control." : "Fixed seated Eye."}`,
      ...image.material.map((cut, index) => `Vertex ${index + 1} · ${!cut ? "parallel" : Math.abs(cut.parameter) < 1e-9 ? "at substituted origin" : cut.parameter < 0 ? "behind origin" : cut.inside ? "finite HIT" : "finite MISS"} · UV ${coord(cut?.uv)} · signed t ${unit(cut?.parameter)}.`),
      `Projected centerline-to-chord residual ${unit(image.curvature_residual)} EX-TENTS. Projected-to-flat triangle ratio residual ${unit(image.flat_shape_residual)}. Authenticated material-to-flat registration NIL.`
    ].filter(Boolean).join("\n")
  }
}
