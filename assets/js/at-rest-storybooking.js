// Use the existing helmet path, marker, native renderer and exact withdrawal.
export function storyPath(story) {
  const eye = story.optics.rays.eye
  return {
    native: [eye.native[1], ...(eye.visible ? [eye.visible.native[1]] : []), ...(story.seventh?.carried || [])],
    points: [story.optics.receiver_center, ...(eye.visible ? [eye.visible.target] : []), ...(story.signed || [])]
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
  if (eye.visible) {
    lines.push(stroke(eye.visible.native,0x86d9b5),
      stroke(eye.visible.native_boundary,0x86d9b5,{closed:true}))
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
      " · NINTH/EIGHTH " + (ray.through_perch ? "clear" : "limited") +
      (story.seventh ? " · SEVENTH " + ray.seventh_position +
        (ray.visible ? " · finite EIGHTH sightline" : " · no finite EIGHTH sightline") : "")
  }
  return story.phase + " · TURN " + story.turn + " · " + story.count + " CUBICAL · " +
    (story.phase === "visiting" ? "Received from " + story.from + " · " + story.text + " · " : "") +
    (story.seventh ? "SEVENTH source dashed, carried gold. " : "Prospective Screen. ") +
    Object.entries(story.optics.rays).map(describe).join(". ") +
    ". Point OUT to the Screen center." +
    (story.optics.rays.eye.visible ? " Next station follows the green Eye line through SEVENTH and NINTH." : "") +
    " No RE-STEP or Sounding."
}
