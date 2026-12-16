const number = n => Number(n.toFixed(9))
const point = p => "[" + p.map(number).join(", ") + "]"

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
    ". Navigation only."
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
