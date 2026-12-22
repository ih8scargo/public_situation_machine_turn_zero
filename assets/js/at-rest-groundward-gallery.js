import {ArrowHelper, Vector3} from "three"
import {marker, stroke} from "./at-rest-architecture"

const coords = point => point?.map(value => Number(value.toFixed(7))).join(", ") ?? "NIL"
const path = points => points.map(coords).join(" → ")
const style = {ground: 0x67d6be, projected: 0xffc17b, ring: 0xc9abff, ledger: 0xffead0}

export class AtRestGroundwardGallery {
  constructor(tuple, panel) {
    this.tuple = tuple
    this.panel = panel
    this.wedging = panel.querySelector("[data-groundward-wedging]")
    this.view = panel.querySelector("[data-groundward-view]")
    this.mode = panel.querySelector("[data-groundward-mode]")
    this.canvas = panel.querySelector("[data-groundward-drawing]")
    this.status = panel.querySelector("[data-groundward-status]")
    this.reading = panel.querySelector("[data-groundward-reading]")
    this.back = panel.querySelector("[data-groundward-back]")
    this.forward = panel.querySelector("[data-groundward-forward]")
    const frame = panel.querySelector("[data-groundward-frame]")
    const leave = panel.querySelector("[data-groundward-return]")
    tuple.appliance.listen(frame, "click", () => this.frame())
    tuple.appliance.listen(leave, "click", () => tuple.restore())
    const reset = panel.querySelector("[data-groundward-reset]")
    this.step = 0
    tuple.appliance.listen(panel, "toggle", () => tuple.present())
    tuple.appliance.listen(panel, "change", () => tuple.present())
    tuple.appliance.listen(this.back, "click", () => this.move(-1))
    tuple.appliance.listen(this.forward, "click", () => this.move(1))
    tuple.appliance.listen(reset, "click", () => {
      this.step = 0
      tuple.present()
    })
  }

  move(delta) {
    if ((delta < 0 ? this.back : this.forward).disabled) return
    this.step += delta
    this.tuple.present()
  }

  frame() {
    if (!this.tuple.ready()) return
    const data = this.tuple.reading.groundward_gallery
    const [x, y, z] = this.tuple.native(data.origin)
    const fittings = {
      plan: [[x, y + 12, z + .01], [x, y, z]],
      under: [[x - 5, y - 5, z + 5], [x, y - .5, z]],
      section: [[x + 12, y + 4, z], [x, y + 3, z]]
    }
    const prior = this.tuple.appliance.viewFrom(...fittings[this.view.value])
    this.tuple.entry ??= prior
    this.tuple.appliance.invalidate()
  }

  clear() {
    this.panel.open = false
    this.step = 0
    this.mode.value = "applied"
    this.view.value = "plan"
    this.wedging.replaceChildren()
    this.status.textContent = this.reading.textContent = ""
  }

  present(data, occurrence, mark) {
    if (!data || !this.panel.open) return
    const hold = this.wedging.value
    if (!this.wedging.options.length) {
      this.wedging.replaceChildren(...data.wedgings.map(row => new Option(row.id, row.id)))
      if (hold) this.wedging.value = hold
    }
    const ground = data.wedgings.find(row => row.id === this.wedging.value)
    const {projection, ring, elevations, lily, hips, levels, authority} = data
    const mode = data.offsets.modes[this.mode.value]
    const last = mode.steps.length
    const row = mode.steps[this.step - 1]
    const next = mode.steps[this.step]
    const position = row?.after ?? mode.initial
    this.back.disabled = this.step === 0
    this.forward.disabled = this.step === last

    const native = point => this.tuple.native(point)
    const {layer} = this.tuple
    const [underCenter, underPost, foot, table, top, target] = ground.points
    const figures = [
      [ring.helical, style.ring, "Wedding Ring"],
      [ring.table_rim, style.ring, "Table rim"],
      [ring.top_rim, style.ring, "EIGHT reference rim"],
      [ground.points.slice(0, 5), style.ground, "Ground-first"],
      [[table, target], style.ground, "Toward WEDGING"],
      [projection.post, style.projected, "Bellows/FIVE Post"],
      [ground.face, style.ground, "WEDGING face", true],
      [ground.plane, style.ground, "Ground-first plane", true],
      [projection.plane, style.projected, "Projectioning plane", true],
      ...ring.rises.map(points => [points, style.ring, ""]),
      ...projection.slices.flatMap(slice => [
        [slice.sight, style.projected, slice.office], [slice.section, style.projected, "", true],
        [slice.opening, style.projected, "", true]
      ]),
      [[projection.from, projection.fifth], style.projected, "FIVE"],
      [[projection.fifth, projection.fifth_drop], style.projected, "FIVE drop"],
      [[mode.initial, ...mode.steps.map(entry => entry.after)].slice(0, this.step + 1), style.ledger, "Offset replay"]
    ]
    for (const [points, color, label, closed] of figures)
      if (points.length > 1) layer.add(stroke(points.map(native), color, {closed, dashed: !label}))
    layer.add(marker(native(position), style.ledger, 0.055))
    layer.add(marker(native(foot), style.ground, 0.045))
    for (const pad of lily.lily_points) {
      const start = new Vector3(...native(pad.point))
      const tip = native(pad.point.map((value, i) => value + pad.pointing[i]))
      const direction = new Vector3(...tip).sub(start).normalize()
      layer.add(new ArrowHelper(direction, start, .45, style.projected))
    }
    this.tuple.appliance.invalidate()
    this.draw(figures, data, position)

    const {restep} = this.tuple.appliance.context
    const count = occurrence?.addresses.length ?? 0
    const guard = restep?.token ? "existing native lock is present" : "no active native lock"
    this.status.textContent = `View ${data.chart} · ${ground.id} · ${row?.phase_degrees ?? 0}° of the PRETEND comparison · TURN ${data.turn} → ${data.turn} · debit 0.`
    this.reading.textContent = [
      `${data.source} · ${this.tuple.appliance.root.dataset.build} · ${data.chart} · EX-TENTS. Origin ${coords(mode.origin)}. Frame ${data.frame.axes.map(coords).join(" / ")}.`,
      `Ground ${coords(levels.ground)} · Table ${coords(levels.Table)} · Seat ${coords(levels.Seat)} · Monitor ${coords(levels.Monitor)}. SIX roof ${coords(levels.SIX_roof)}. EIGHT rail ${coords(levels.EIGHT_rail)}. Actual room enclosure NIL. ${levels.source}.`,
      `Ground-first ${ground.id} · ${ground.source}. Extension ${path([underCenter, underPost])} bends UP to Ground ${coords(foot)} and reaches Table ${coords(table)} then EIGHT ${coords(top)}. The vertical comparison plane is perpendicular to the radial extension ${coords(ground.normal)}. Toward the surveyed opening ${coords(target)}. Installed Theatre receiver and mounted Post NIL.`,
      `Wedding Ring · ${ring.source} · native pitch ${coords(ring.native_pitch)}. Table-to-EIGHT span ${ground.from_table_to_rail.toFixed(6)}. Projected rims are bounding comparisons. Installed circular enclosure NIL.`,
      ...projection.slices.map(slice => `Bellows ${slice.index} ${slice.office} · sight ${path(slice.sight)} · finite comparator ${path(slice.comparator)} · opening ${path(slice.opening)}. Signed bearing ${coords(slice.direction)}. The paired-plane Post reaches this section at ${coords(slice.post_section.point)}, signed finite margin ${slice.post_section.margin.toFixed(9)}.`),
      `The two Bellows planes independently intersect along Post ${path(projection.post)} with axis ${coords(projection.post_axis)}. The compared plane normal ${coords(projection.plane_normal)} comes from the 36° section. Independent prepared FIVE drops to ${coords(projection.fifth_drop)} with residual from paired Post ${coords(projection.fifth_drop_residual)}. COB pointer ${coords(projection.pointer)} toward prepared FIVE ${coords(projection.prepared_fifth)}. Angle ${projection.angle_degrees.toFixed(6)}°. ${projection.source}.`,
      projection.resolved_purchase
        ? `Existing guarded receiver gives Purchasing Angle ${projection.resolved_purchase.signed_degrees.toFixed(9)}° · ${projection.resolved_purchase.source}. Angular difference to detached FIVE ${(projection.resolved_purchase.signed_degrees - projection.angle_degrees).toFixed(9)}°.`
        : "Guarded Purchasing Angle and operative FIVE support NIL in this state.",
      `Post residual ${coords(ground.comparison.post_residual)} · distance ${ground.comparison.post_distance.toFixed(7)}. Ground target→FIVE residual ${coords(ground.comparison.target_to_FIVE)}. Signed angle between planes ${ground.comparison.signed_plane_degrees.toFixed(7)}° and hand residual ${ground.comparison.hand_residual.toFixed(7)}. Common mounted origin NIL.`,
      `Quarter WEDGING ${elevations.quarter}°. PRETEND ${elevations.pretend.degrees}° along ${coords(elevations.pretend.vector)}. CUBICAL ${elevations.cubical.degrees.toFixed(9)}° along ${coords(elevations.cubical.vector)}. These elevations use the same signed axes and distinct vectors.`,
      `Little stick ${path(lily.stick)}. Macaroni endpoints ${path(lily.tube_endpoints)}. Its travel tangents ${lily.tube_tangents.map(coords).join(" and ")}. Mounted end-face normals NIL. Lily Pad directions ${lily.lily_points.map(pad => coords(pad.pointing)).join(" and ")} · dot ${lily.appointed_pair_dot.toFixed(6)} (opposed control ${lily.opposed_control_dot.toFixed(6)}). Terminal travel tangents ${coords(lily.leaf_terminal_tangents.issuing)} and ${coords(lily.leaf_terminal_tangents.returning)}. Pad mounting and leaf hand NIL.`,
      `Native XT ${coords(hips.native.XT)} and YT ${coords(hips.native.YT)}. ${hips.appointed_order}. ${hips.comparator}, applied to both through centering as a common translation ${coords(hips.centered.displacement)}. Centered XT ${coords(hips.centered.XT)} and YT ${coords(hips.centered.YT)}. Measured differential NIL.`,
      row
        ? `Parent /${row.parent} · present /${row.station} · before ${coords(row.before)} · inherited offset ${coords(row.inherited_offset)} · new offset ${coords(row.new_offset)} · cumulative ${coords(row.cumulative)} · after ${coords(position)}. ${mode.order.replaceAll("_", " ")} by ${data.offsets.signed_rotation_degrees.toFixed(0)}°. Radius ${row.radial.toFixed(7)} · rise ${row.height_from_start.toFixed(7)}. Native source sample ${coords(row.registered_sample)} · residual ${coords(row.sample_residual)}. Inverse ${coords(row.exact_inverse)} · residual ${row.inverse_residual.toExponential(3)}.`
        : `Saved offset comparison baseline /0 ${coords(position)}. First source-derived displacement ${coords(data.offsets.displacement)}. ${data.offsets.source}.`,
      `Next PRETEND ${next ? "/" + next.station + " at " + next.phase_degrees + "°" : "NIL at the bounded end"}. ${authority.trigger}. Actual mechanical initiator NIL. ${guard}. ${authority.consequential_trigger}.`,
      mark ? `Address ${mark.address} · ${JSON.stringify(mark.glyph)} · identity ${mark.identity}. File ${occurrence.file?.id ?? "NIL"}, TERM ${occurrence.term}. Whole reservation ${count}, other ${count - 1} · reciprocal debit ${occurrence.reciprocal_debit ?? "NIL"}. Measured supply, gathering and Chaining loads NIL.` :
        "No authored occurrence selected. The PRETEND comparison has no material issue."
    ].join("\n")
  }

  draw(figures, data, position) {
    const context = this.canvas.getContext("2d")
    const section = this.view.value === "section"
    const under = this.view.value === "under"
    const project = point => {
      const [x, y, z] = this.tuple.native(point)
      return section ? [z, y] : under ? [x, -z + y * .55] : [x, z]
    }
    const lines = [...figures, [[position], style.ledger, "Present"]]
      .map(([points, color, label, closed]) => [points.map(project), color, label, closed])
    const all = lines.flatMap(([points]) => points)
    const left = Math.min(...all.map(([x]) => x))
    const right = Math.max(...all.map(([x]) => x))
    const low = Math.min(...all.map(([, y]) => y))
    const high = Math.max(...all.map(([, y]) => y))
    const width = this.canvas.width
    const height = this.canvas.height
    const scale = Math.min((width - 164) / Math.max(right - left, .25), (height - 96) / Math.max(high - low, .25))
    const xy = ([x, y]) => [width / 2 + (x - (left + right) / 2) * scale, height / 2 - (y - (low + high) / 2) * scale]
    context.fillStyle = "#16212b"
    context.fillRect(0, 0, width, height)
    context.font = "15px sans-serif"
    context.fillStyle = "#e7edf2"
    context.fillText(`View ${data.chart} · ${this.view.selectedOptions[0].textContent} · fixed-world projection`, 18, 23)
    for (const [points, color, label, closed] of lines) {
      context.beginPath()
      points.forEach((point, i) => context[i ? "lineTo" : "moveTo"](...xy(point)))
      if (closed) context.closePath()
      context.lineWidth = label ? 1.8 : .55
      context.strokeStyle = context.fillStyle = "#" + color.toString(16).padStart(6, "0")
      context.stroke()
      if (label) {
        const [x, y] = xy(points.at(-1))
        context.fillRect(x - 2, y - 2, 4, 4)
        context.fillText(label, Math.min(x + 6, width - 140), y - 5)
      }
    }
  }
}
