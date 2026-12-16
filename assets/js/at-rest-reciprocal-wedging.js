// Screen and Aperture are CSS pixels. Only the readback changes on resize.
// Fit the seated transverse section uniformly, independent of signed cut order.
export function transverse(section, width, height) {
  const [[left,bottom],[right],[,top]] = section
  if (!(width > 0 && height > 0 && right > left && top > bottom)) return null
  const k = Math.min(width / (right-left),height / (top-bottom))
  return section.map(([x,y]) => [width/2 + k*(x-(right+left)/2),height/2 - k*(y-(top+bottom)/2)])
}

export function reference(story, canvas, project) {
  const {width,height} = canvas.getBoundingClientRect()
  const near = transverse(story.optics.wedging.openings[0],width,height)
  if (!near) return null
  const projected = story.receiver.native.map(point => {
    const {x,y,z} = project(point)
    if (!(z >= -1 && z <= 1 && Math.abs(x) <= 1 && Math.abs(y) <= 1)) return null
    return [(1+x)*width/2,(1-y)*height/2]
  })
  return {screen:[window.innerWidth,window.innerHeight], aperture:[width,height], near, projected}
}

export function describeRegion({eye,light}) {
  const area = section => section ? section.area.toPrecision(5) : "none"
  const label = office => "Perch " + area(office.perch) + ", ordered passage " + area(office.passage)
  return "Both private directions received · shared EIGHTH area in native square units. Eye · " +
    label(eye) + ". Light · " + label(light) + ". No outward signal."
}
