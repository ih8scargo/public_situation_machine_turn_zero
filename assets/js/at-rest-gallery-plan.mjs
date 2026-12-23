// Clockwise as seen from NINTH. The survey measures +Z toward +X.
// Keep the ordered arc unwrapped so SIX cannot switch addresses at 247.5°.
const degrees = 180 / Math.PI
const azimuth = ([x,,z]) => Math.atan2(x,z) * degrees
export function registerDoors(things) {
  const doors = Array.from({length: 8}, (_, i) =>
    things.get("ROOMING/" + String(i + 1).padStart(2, "0")))
  if (doors.some(d => !d?.registration?.bearing?.every(Number.isFinite))) return null
  const bearings = doors.map(d => azimuth(d.registration.bearing))
  const rows = doors.map((door,i) => ({
    door, regular: i * 45, survey: (bearings[0] - bearings[i] + 360) % 360,
    bearing: (bearings[i] + 360) % 360
  }))
  return rows.every(({survey},i) => Number.isFinite(survey) && (!i || survey > rows[i-1].survey))
    ? rows : null
}

export function position(row, fraction) {
  const angle = row.regular + (row.survey - row.regular) * fraction
  return {angle, right: Math.sin(angle / degrees), forward: Math.cos(angle / degrees)}
}

export function monitorPoint({eye, center, faces}) {
  const t = (faces.A.origin[2] - eye[2]) / (center[2] - eye[2])
  return eye.map((v,i) => v + t * (center[i] - v))
}

// Fixed /01 prepared comparison. The native shaft has its own independent axis.
export function collarFrame([center,end], [x,,z]) {
  const basis = [[z,0,-x],[0,1,0],[x,0,z]]
  const shaft = end.map((v,i) => v - center[i])
  const local = basis.map(axis => axis.reduce((sum,v,i) => sum + v * shaft[i],0) / Math.hypot(...shaft))
  const half = .02
  const exit = local.map(v => v * half / Math.max(...local.map(Math.abs)))
  return {center, basis, local, exit, wMargin: half - Math.abs(local[1] * half / local[2])}
}
