// Use the existing helmet path, marker, native renderer and exact withdrawal.
// A finite projection may meet the sleeve after the Perch. It remains
// inspectable in the signed readback, outside the ordered Point OUT path.
export function orderedSightline(ray) {
  const sight = ray.visible
  return sight?.order.join("/") === "seventh/near/far/eighth" ? sight : null
}

export function centeredPassage(ray) {
  if (!ray.through_perch || ray.openings.length !== 3) return false
  const [near,far,eighth] = ray.openings
  return near.parameter < far.parameter && far.parameter < eighth.parameter
}

export function storyPath(story) {
  const eye = story.optics.rays.eye
  const sight = orderedSightline(eye)
  return {
    native: [eye.native[1], ...(sight ? [sight.native[1]] : []), ...(story.seventh?.carried || [])],
    points: [story.optics.receiver_center, ...(sight ? [sight.target] : []), ...(story.signed || [])]
  }
}

export function receiptLabel(receipt) {
  const visit = receipt.course ? " · Helmet B visit reference visit/" + receipt.id : ""
  return receipt.text + " · signed source " + receipt.digest + visit
}

export function storyLines(story, stroke) {
  const {eye,light} = story.optics.rays
  const lines = [
    stroke(story.receiver.native,0x76c9c6,{closed:true}),
    stroke(eye.native,0x97c6f5),
    stroke(light.native,0xf3ca83,{dashed:true})
  ]
  for (const section of story.optics.sections) lines.push(stroke(section.native,0x97c6f5))
  lines.push(stroke(story.optics.cushion,0xa1b4d3,{closed:true}))
  const sight = orderedSightline(eye)
  if (sight) {
    lines.push(stroke(sight.native,0x86d9b5),
      stroke(sight.native_boundary,0x86d9b5,{closed:true}))
  }
  if (story.seventh) {
    lines.push(stroke(story.seventh.source,0xa1b4d3,{closed:true,dashed:true}),
      stroke(story.seventh.carried,0xf3ca83,{closed:true}))
  }
  return lines
}

export function storyLabel(story) {
  const describe = ([office,ray]) => {
    const inside = ray.retained?.inside && ray.retained.parameter > 0
    const aimed = ray.aimed ? ray.aimed.uv.map(v => v.toFixed(3)).join(", ") : "parallel"
    return office + " aimed UV " + aimed + " · retained " + (inside ? "inside" : "miss") +
      " · NINTH/EIGHTH " + (centeredPassage(ray) ? "clear" : "limited") +
      (story.seventh ? " · SEVENTH " + ray.seventh_position +
        (ray.visible ? " · finite sightline " + ray.visible.order.join(" → ") : " · no finite EIGHTH sightline") : "")
  }
  return story.phase + " · TURN " + story.turn + " · " + story.count + " CUBICAL · " +
    (story.phase === "visiting" ? "Received from " + story.from + " · " + story.text + " · " : "") +
    (story.seventh ? "SEVENTH source dashed, carried gold. " : "Prospective Screen. ") +
    Object.entries(story.optics.rays).map(describe).join(". ") +
    ". Point OUT to the Screen center." +
    (orderedSightline(story.optics.rays.eye) ? " Next station follows the green Eye line through SEVENTH and NINTH." : "") +
    " No RE-STEP or Sounding."
}
