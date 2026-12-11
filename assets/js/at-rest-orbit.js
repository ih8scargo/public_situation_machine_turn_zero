const clamp = (value, low, high) => Math.max(low, Math.min(high, value))

// The AT REST external Viewing law is independent of embodied Bearing and material authority.
export function pivotOrbit(view, dx, dy, width, height) {
  view.yaw -= dx / width * Math.PI * 2
  view.elevation = clamp(view.elevation + dy / height * Math.PI,
    -Math.PI / 2 + 0.03, Math.PI / 2 - 0.03)
}

export function rangeOrbit(view, factor, span) {
  view.range = clamp(view.range * factor, span * 0.03, span * 5)
}

export function wheelOrbitFactor(deltaY) {
  return Math.exp(clamp(deltaY * 0.0015, -1, 1))
}

export function orbitPanScale(view, fov, height) {
  return 2 * view.range * Math.tan(fov * Math.PI / 360) / height
}
