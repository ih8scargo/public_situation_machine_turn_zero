import * as THREE from "three"
import paper from "paper/dist/paper-core"

const surfaces = [
  ["nearHERE", "#648cff"],
  ["foldedTHERE", "#43bea7"],
  ["stageSEAM", "#edb25c"],
]

export function drawOriginatingCharts(element) {
  const charts = JSON.parse(element.dataset.originatingCharts)
  const three = element.querySelector("#originating-three-chart")
  const paperCanvas = element.querySelector("#originating-paper-chart")

  if (!paperCanvas.dataset.chart) drawPaper(paperCanvas, charts.B)
  if (!three.dataset.chart) drawThree(three, charts.A)
}

function drawPaper(canvas, chart) {
  const scope = new paper.PaperScope()
  scope.setup(canvas)
  const origin = chart.landmarks.crossing
  const center = scope.view.center
  const project = point => {
    const [x, y, z] = point.map((coordinate, axis) => coordinate - origin[axis])
    return new scope.Point(center.x + 35 * (x + 0.42 * z), center.y - 35 * (y + 0.54 * z) + 32)
  }

  for (const [key, color] of surfaces) {
    const fill = new scope.Color(color)
    fill.alpha = 0.22
    new scope.Path({
      segments: chart[key].map(project),
      closed: true,
      strokeColor: color,
      strokeWidth: 2,
      fillColor: fill,
    })
  }

  new scope.Path.Circle({center: project(origin), radius: 4, fillColor: "#edb25c"})
  scope.view.update()
  canvas.dataset.chart = "B"
}

function drawThree(canvas, chart) {
  let renderer
  try {
    renderer = new THREE.WebGLRenderer({canvas, alpha: true, antialias: true, preserveDrawingBuffer: true})
  } catch {
    return
  }

  const scene = new THREE.Scene()
  const aspect = canvas.width / canvas.height
  const camera = new THREE.OrthographicCamera(-3.7 * aspect, 3.7 * aspect, 3.7, -3.7, 0.1, 50)
  camera.position.set(6, 6, 9)
  camera.lookAt(0, 0, -1)
  const origin = new THREE.Vector3(...chart.landmarks.crossing)

  for (const [key, color] of surfaces) {
    const corners = chart[key].map(point => new THREE.Vector3(...point).sub(origin))
    const border = new THREE.BufferGeometry().setFromPoints(corners)
    const plane = border.clone().setIndex([0, 1, 2, 0, 2, 3])
    scene.add(new THREE.LineLoop(border, new THREE.LineBasicMaterial({color})))
    scene.add(new THREE.Mesh(plane, new THREE.MeshBasicMaterial({
      color, side: THREE.DoubleSide, transparent: true, opacity: 0.22,
    })))
  }

  renderer.render(scene, camera)
  scene.traverse(object => {
    object.geometry?.dispose()
    object.material?.dispose()
  })
  renderer.dispose()
  canvas.dataset.chart = "A"
}
