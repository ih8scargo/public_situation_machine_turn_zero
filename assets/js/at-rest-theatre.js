import * as THREE from "three"

const shellColor = 0x71929a
const warm = 0xd5b885

export function theatrePresentation(source, line) {
  const [[a, b, c], [x, y, z]] = source.bounds
  const centerZ = source.partition.here[1]
  const group = new THREE.Group()
  const shell = new THREE.Group()
  const extensions = {}
  const corners = []
  for (const u of [a, x]) for (const v of [b, y]) for (const w of [c, z]) corners.push([u, v, w])
  for (const [i, point] of corners.entries()) {
    for (const bit of [1, 2, 4]) if (!(i & bit)) shell.add(line([point, corners[i | bit]], shellColor, 2))
  }

  const surfaces = [
    {points:[[a,b,c],[a,b,z],[x,b,z],[x,b,c]], color:0x27323a},
    {points:[[a,b,c],[x,b,c],[x,y,c],[a,y,c]], color:0x344950},
    {points:[[x,b,c],[x,b,z],[x,y,z],[x,y,c]], color:0x354c52},
    {points:[[a,b,z],[a,b,c],[a,y,c],[a,y,z]], color:0x334249},
    {points:[[x,b,z],[a,b,z],[a,y,z],[x,y,z]], color:0x2c3f47},
    {points:[[a,y,z],[a,y,c],[x,y,c],[x,y,z]], color:0x3a5057}
  ]
  let roof
  for (const [index, {points, color}] of surfaces.entries()) {
    const geometry = new THREE.BufferGeometry()
    geometry.setAttribute("position", new THREE.Float32BufferAttribute(points.flat(), 3))
    geometry.setIndex([0,1,2,0,2,3])
    const mesh = new THREE.Mesh(geometry, new THREE.MeshBasicMaterial({
      color, side:THREE.FrontSide, transparent:true, opacity:0.72, depthWrite:false
    }))
    if (index === 5) roof = mesh
    shell.add(mesh)
  }
  // The division is the same signed midplane on the floor and its enclosing face.
  shell.add(line(source.seam, warm, 2.5),
    line([[a,b,centerZ],[a,y,centerZ],[x,y,centerZ],[x,b,centerZ]], shellColor, 1))
  for (const edge of [c + 2, c + 6]) shell.add(line([[a,b,edge],[x,b,edge]], 0x536e77, 1))
  group.add(shell)

  function add(name, paths, color, width = 2) {
    const view = new THREE.Group()
    view.add(...paths.map(points => line(points, color, width)))
    extensions[name] = view
    group.add(view)
  }

  const [[l, f, n], [r, t, q]] = source.contraption
  const lower = [[l,f,n],[r,f,n],[r,f,q],[l,f,q]]
  const upper = [[l,t,n],[r,t,n],[r,t,q],[l,t,q]]
  add("contraption", [[...lower,lower[0]],[...upper,upper[0]],...lower.map((p,i) => [p,upper[i]])], warm, 2.4)

  const cornersCut = source.cutaway.corners
  add("cutaway", [[...cornersCut,cornersCut[0]],source.cutaway.hinge,source.axial.bar], warm, 2.6)
  add("gallery", [source.gallery, ...source.doors.map(door => [...door.points,door.points[0]])], 0x93b9b4)
  const curves = source.opening_slices.map(({points:p}) =>
    [p.beginning,p.end,p.furnished_end,p.furnished_beginning,p.beginning])
  extensions.gallery.add(...curves.map(points => line(points, warm, 1.5)))
  add("bellows", [source.bellows.section,source.bellows.opening,source.bellows.sight,source.rim], warm)

  group.visible = false
  return {
    group,
    show(mode) {
      group.visible = mode !== "machine"
      roof.visible = mode !== "cutaway"
      for (const [name, view] of Object.entries(extensions)) view.visible = name === mode
    }
  }
}
