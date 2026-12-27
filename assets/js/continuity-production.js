const number = n => Number(n.toFixed(9))
const point = p => "[" + p.map(number).join(", ") + "]"

export function foldedSquareCanvasPoint([u, v, depth]) {
  return [304 + u * 37 + v * 14, 174 - v * 27 - depth * 140]
}

function writeList(node, rows) {
  node.replaceChildren(...rows.map(text => {
    const row = document.createElement("li")
    row.textContent = text
    return row
  }))
}

function showSeated(item, seated) {
  if (!seated) return
  const agar = seated.agar
  item("seated").hidden = false
  item("seated-center").textContent =
    `Square Axle foot ${point(seated.axle.foot)} · registered extent ${point(seated.axle.extent)} EX-TENT. ` +
    `Cabinet CENTER toward seated Eye ${agar.sight.map(point).join(" → ")} · signed bearing ${point(agar.direction)}. ` +
    `Groundward ZERO and axle foot retain separate offices. Ribbon attachment and mounted closure pending.`
  writeList(item("seated-offsets"), seated.offices.map(row =>
    `${row.id} ${point(row.point)} · from axle ${point(row.offset)} · reliable Monitor distance ${number(row.monitor_distance)} EX-TENT`))
}

export function showRoadPosition(item, course, index, direction) {
  const row = course.intervals[index - 1]
  const signed = row?.point ?? course.zero
  item("road-position").value = String(index)
  item("road-position").setAttribute("aria-valuetext",
    index === 0 ? "ZERO" : `Road position ${index} of ${course.intervals.length}`)
  item("road-pull").disabled = index === 0
  item("road-push").disabled = index === course.intervals.length
  item("road-zero").disabled = index === 0
  item("road-reading").textContent = `${index === 0 ? "ZERO" : `Road knot ${index} after ${row.predecessor}`} · signed ${point(signed)} · ${number(row?.distance ?? 0)} EX-TENT from ZERO` +
    (row ? ` · interval ${number(row.extent)} · forward ${point(row.tangent)} · reverse ${point(row.reverse_tangent)}` : "") +
    (direction ? ` · ${direction > 0 ? "PUSH" : "PULL"}` : "")
}

export function showFileMark(item, surfacing, address) {
  const row = surfacing.marks[address - 1]
  item("file-mark").value = String(address)
  item("file-mark").setAttribute("aria-valuetext", `Grapheme ${address} of ${surfacing.marks.length}`)
  item("file-detail").textContent = `Address ${row.address} · ${JSON.stringify(row.mark)}. ` +
    `Signed SIX normal ${point(surfacing.receiver.normal)} · reliable Glass normal ${point(surfacing.glass.normal)}. ` +
    "Letter-to-plane position and physical Gallery attachment unregistered."
}

export function showFileSurfacing(item, surfacing, address) {
  if (!surfacing) return
  item("file-surfacing").hidden = false
  item("file-mark").max = String(surfacing.marks.length)
  item("file-text").textContent = surfacing.marks.map(row => row.mark).join("")
  showFileMark(item, surfacing, address)
}

function cutReading(cut) {
  if (!cut) return "Monitor directions parallel."
  return `Monitor at t ${number(cut.parameter)} · ${cut.finite ? "finite comparison meets" : "finite miss"}.`
}

export function showSourceSection(item, sections) {
  if (!sections) return
  const selector = item("section-index")
  const kind = item("section-kind").value
  const rows = {
    bellows: sections.bellows.slices,
    bearings: sections.bellows.bearings,
    bunting: sections.bunting.letters,
    body: sections.body.rows
  }
  const options = rows[kind]
  selector.max = String(options.length - 1)
  const row = options[Number(selector.value)]
  const readings = {
    bellows: () => `Bellows ${row.index} · ${row.angle}° · ${row.office} · plane origin ${point(row.origin)} · normal ${point(row.normal)} · post margin ${number(row.post_section.margin)} EX-TENT. ` + cutReading(row.monitor_cut),
    bearings: () => `${row.address} · surveyed FROM ${point(row.from)} · TOWARD ${point(row.toward)} · Seat offset ${point(row.seat_offset)}. ` + cutReading(row.monitor_cut),
    bunting: () => `${row.letter} · ${row.id} · ${row.samples.length} ordered samples · ${point(row.samples[0].point)} → ${point(row.samples.at(-1).point)}. Workshop frame. Owner-frame attachment and physical twist unregistered.`,
    body: () => `${row.id} ${point(row.point)} · TOWARD finished Table ${point(row.toward_table)} · signed Groundward height ${number(row.ground_clearance)}. ` +
      `Table projection ${row.table_projection.inside ? "inside" : "outside"} the finite surface · rim margin ${number(row.table_projection.rim_margin)}. ` +
      (row.monitor ? `Monitor normal projection ${point(row.monitor.point)} · ${row.monitor.inside ? "inside" : "outside"} the finite face.` : "Monitor projection unavailable.") +
      " Archived Body comparison · installed contact unregistered."
  }
  item("source-sections").hidden = false
  item("section-reading").textContent = readings[kind]()
}

export function showAcquiredRoad(item, line) {
  const source = line.source_line
  if (!source?.course) return
  const address = source.addresses.find(row => row.address === line.toward.id)
  const cup = source.resounding
  const reservation = source.mark_reservation
  const nearest = source.regarding.bar.nearest
  item("acquired").hidden = false
  item("road-position").max = String(source.course.intervals.length)
  item("acquired-source").textContent = `${source.pocket} · TURN ${source.turn} · Card ${address.address}` +
    (address.predecessor ? ` after ${address.predecessor}` : "") +
    ` · ${source.segmentationings.count} Card addresses · ${source.marks.length} retained authored marks. ` +
    `Acquired extent ${number(source.course.interval[1])} of ${number(source.course.filed.developed)} EX-TENT filed. ` +
    (reservation ? `Reserved Mark addresses ${reservation.count} · next ${reservation.next_address} · ${reservation.condition}.` :
      "Current signed Mark reservation unavailable.")
  const e = source.e_appointment
  item("road-regarding").textContent = `FOR RECEPTING FRAMING · signed receiver normal ${point(source.course.receiver_reference.normal)}. ` +
    (e ? `E14 appointment ${e.extent} EX-TENT · ${e.allocation.here} HERE · ${e.allocation.over_across} OVER ACROSS. ` : "") +
    "E14 needs two ordered segments attached to this Road and Bar pivot. U17 Bar binding pending. " +
    (nearest ? `Finite Bar comparison ${number(nearest.residual)} EX-TENT at ${nearest.address}. ` : "") +
    `Groundward SEAM mount pending. Local Monitor SEAM read separately. ${cup.retained.length} retained Cupping records. ` +
    (cup.qualified_resounding ? "Separate RE-SOUNDING qualified." : "RE-SOUNDING pending UN-BUTTONING.")
  writeList(item("interim"), (source.interim || []).map(row =>
    `${row.glyph} · temporary ${row.office} reference ${point(row.reference)}`))
  const crossing = source.crossing
  if (crossing) {
    item("crossing").textContent = `Working and registered Bar midpoint gap ${number(crossing.midpoint_distance)} EX-TENT. ` +
      `Head 0 / Tail I finite distances to working Bar ${number(crossing.working.head.residual)} / ${number(crossing.working.tail.residual)}, ` +
      `to registered Bar ${number(crossing.registered.head.residual)} / ${number(crossing.registered.tail.residual)}. ` +
      "Opposite receiver and Crossing LOCK receipt pending."
  }
  const collar = source.collar
  if (collar) {
    item("collar").textContent = `Retained Collar opened at TURN ${collar.opened_at} · ${collar.cloth.purchases.length} signed Sailcloth points · Cup ${point(collar.cloth.cup)} · Collar ${point(collar.cloth.collar)}. ` +
      collar.tracks.map(track => `${track.address} ${number(track.extent)}`).join(" · ") +
      (collar.successor ? ". Consecutive terminal read available." : ". Next acquired PIN pending.") +
      " Groundward cavity closure and fitted valve remain held."
  }
  const {fifth, phase, seventh, potential_cob_mark, receiver_27} = source.succession
  item("succession").textContent =
    `FIVE ${point(fifth)} · SIX in the retained receiver frame · SEVENTH prepared ${seventh?.prepared?.fraction ?? phase?.prepared ?? "unfiled"} · filed ${seventh?.filed?.fraction ?? "unfiled"} · carried ${phase?.carried ?? "unavailable"}. ` +
    (potential_cob_mark ? `Prospective COB mark ${point(potential_cob_mark)}. ` : "Prospective COB mark unelected. ") +
    (receiver_27 ? "" : "Same-course receiver at Station 27 pending.")
}

export function showWinding(item, line) {
  const stations = line?.stations
  if (!stations) return
  const row = stations[Number(item("winding").value)]
  const gap = row.point.a[1] - stations[0].point.a[1]
  const filed = row.office === "projection-both" ? "FOR Projectioning · both Tuple Ships" :
    "Gallery " + row.gallery + (row.office === "boundary" ? " · shared boundary" : " · material reference")
  item("recurrence").textContent =
    "Station " + row.index + " · " + row.degrees + "° · angular " + (row.ordinal || "ZERO") +
    " · " + filed + " · signed " + point(row.point.regarded) + " · rise in A +" + number(gap) +
    ". Axial step " + point(line.optics.station_step.up) + " · fixed Eye " + point(line.optics.fixed_eye.regarded) +
    " · separate Light " + point(line.optics.independent_light.regarded) + " · prepared ray " + point(row.ray) +
    ". No rewind, Card assignment or RE-STEP."
}

function following(f) {
  if (!f) return ""
  return "FIVE " + point(f.fifth) + (f.tip ? " · leading Tip " + point(f.tip) : " · Pointer unelected") +
    " · Table handle " + f.degrees + "°. OAG follows only. "
}

function standing(material) {
  const staged = material?.staged
  const c = material?.confirmed
  const stage = staged ? "LOCK staged after TURN " + staged.preceding + " · " + staged.marks +
    " marks TOWARD. Confirmation pending. " + following(staged.following) : ""
  if (!c) return stage || "No confirmed Line in this reading. FOUR remains a prospective crossing."
  const route = c.receipt.approach
  return stage + (route ? "Regarded " + route.from + " → " + route.toward + ". " : "") + "FROM TURN " + c.turn + " · " + c.receipt.toward +
    " · Motor " + c.receipt.occasion + " · trajectory " + c.receipt.trajectory + " · custody " + c.receipt.custody +
    ". " + (c.tail.previous ? "Prior Tail " + point(c.tail.previous.tail) : "Reliable HERE " + point(c.tail.current.here)) +
    " → PIN " + point(c.tail.pin) + " → Tail " + point(c.tail.current.tail) +
    ". " + (c.cob ? "COB · " + following(c.cob.following) +
      "SEVENTH carried " + c.cob.phase.carried + " · SECOND YT " + point(c.cob.yt_toward_yt[1]) +
      " from opening TURN " + c.cob.opening + " · Head " + point(c.cob.head) +
      (c.cob.first_xt_lineage ? " · FIRST XT Seat occasion " + c.cob.first_xt_lineage.seat_occasion +
        " → SECOND XT Motor occasion " + c.cob.first_xt_lineage.receiver_occasion +
        " · Tip fold open" : "") +
      ". Physical fit and release held. " : "") + "Buttoning " + c.opening + " · Tunnel " + c.tunnel + " · SEVENTH " + c.phase.carried +
    " · " + c.sixth.length + " SIX references. ALONG THROUGH · ordered normal " + point(c.receiver.axes.receipt_normal) +
    ". Sacral " + point(c.bodily.sacral) + " · pivot " + c.bodily.pivot + "° · fixed Cup " + point(c.cup.cup) +
    ". Individual hip update, second Cup and Letter phase held. Whole frames acquired " + c.frame.completed.length + "."
}

export function showLine(item, line) {
  item("unfollow").hidden = false
  item("route").textContent = "Motor FROM " + line.from.id + " · looking TOWARD " + line.toward.id +
    " · reciprocal " + line.reciprocal.id + " · " + (line.next ? "next " + line.next.id : "last Card") +
    ". Navigation only." + (line.source_line?.course ? "" : " Acquired Road unavailable in this reading.")
  showSeated(item, line.seated)
  showSourceSection(item, line.sections)
  if (!line.stations) return
  item("confirmation").textContent = standing(line.material)
  item("renewal").hidden = false
  item("winding").max = line.stations.length - 1
  showWinding(item, line)
  const f = line.preparation
  item("footings").textContent = "TENTH · ONE COB · two prepared Footings. Both FROM WITHIN and ALONGSIDE WITH are lawful. " +
    f.trials.map(t => "/" + t.station + " · extent " + t.extent + " · trial minimum " + number(t.minimum_center_height) +
      " · margin " + number(t.margin) + " · normal " + point(t.normal)).join(" / ") +
    ". " + f.reverse + " references · " + f.wedges + " prospective wedges · framing " + f.extent.framing +
    ". Filed ceiling → floor " + point(f.filed.approachingFloor) +
    ". Occupied aperture interference. No acquired Footing or proved Ground support."
}
