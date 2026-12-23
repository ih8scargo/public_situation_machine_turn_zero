const number = n => Number(n.toFixed(9))
const point = p => "[" + p.map(number).join(", ") + "]"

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

export function showAcquiredRoad(item, line) {
  const source = line.source_line
  if (!source?.course) return
  const address = source.addresses.find(row => row.address === line.toward.id)
  const cup = source.resounding
  const nearest = source.regarding.bar.nearest
  item("acquired").hidden = false
  item("road-position").max = String(source.course.intervals.length)
  item("acquired-source").textContent = `${source.pocket} · TURN ${source.turn} · Card ${address.address}` +
    (address.predecessor ? ` after ${address.predecessor}` : "") +
    ` · ${source.segmentationings.count} Card addresses · ${source.marks.length} retained authored marks. ` +
    `Acquired extent ${number(source.course.interval[1])} of ${number(source.course.filed.developed)} EX-TENT filed. Mark distances unregistered.`
  item("road-regarding").textContent = `Receiver reference normal ${point(source.course.receiver_reference.normal)}. E14 attachment unregistered. ` +
    (nearest ? `Finite Bar comparison ${number(nearest.residual)} EX-TENT at ${nearest.address}. ` : "") +
    `Groundward SEAM mount pending. Local Monitor SEAM read separately. ${cup.retained.length} retained Cupping records. ` +
    (cup.qualified_resounding ? "Separate RE-SOUNDING qualified." : "RE-SOUNDING pending UN-BUTTONING.")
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
