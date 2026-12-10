import wasmPath from "manifold-3d/manifold.wasm"
import paper from "paper"
import {measureAxleCoupon} from "../js/at-rest-manifold-coupon"
import {measureNinthPerch} from "../js/at-rest-manifold-ninth"

let modulePromise

async function module() {
  if (!modulePromise) {
    modulePromise = import("manifold-3d").then(async ({default: load}) => {
      const binary = new URL(wasmPath, new URL("/assets/js/", window.location.origin))
      const api = await load({locateFile: () => binary.href})
      api.setup()
      return api
    }).catch(error => { modulePromise = null; throw error })
  }
  return modulePromise
}

function paperSection(result, comparison) {
  const canvas = document.createElement("canvas")
  canvas.width = 240
  canvas.height = 172
  const scope = new paper.PaperScope()
  scope.setup(canvas)
  try {
    const layer = (polygons, color) => {
      for (const contour of polygons) {
        const path = new scope.Path({
          segments: contour.map(([x, y]) => [120 + 178 * x, 82 - 178 * y]),
          closed: true, strokeColor: color, strokeWidth: 2
        })
        path.strokeJoin = "round"
      }
    }
    layer(result.floor, "#8bb5b6")
    layer(comparison.shaft, "#ffcf89")
    layer(comparison.contact, "#e87670")
    scope.view.update()
    return canvas.toDataURL()
  } finally {
    scope.project.remove()
  }
}

export async function readAxleSection(coupon) {
  const api = await module()
  const result = measureAxleCoupon(api, coupon)
  const displaced = result.cases.find(comparison => comparison.id === "displaced")
  return {...result, paper: paperSection(result, displaced), displaced}
}

export async function readNinthPerch(perch) {
  return measureNinthPerch(await module(), perch)
}
