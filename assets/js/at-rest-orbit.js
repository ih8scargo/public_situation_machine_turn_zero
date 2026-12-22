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

// The camera offset is expressed in the renderer's native world frame.
export function orbitOffset({yaw, elevation, range}) {
  const horizontal = range * Math.cos(elevation)
  return [horizontal * Math.sin(yaw), range * Math.sin(elevation), horizontal * Math.cos(yaw)]
}

// Use the same angular change for both comparisons. The look changes the
// target at the original distance. The orbit changes the camera position.
export function comparePivots(view, turn) {
  const pose = (state, target, eye) => {
    const offset = orbitOffset(state)
    const position = eye ?? target.map((value, index) => value + offset[index])
    return {
      eye: position,
      target,
      direction: offset.map(value => -value / state.range),
      yaw: state.yaw,
      elevation: state.elevation,
      range: state.range,
      zoom: state.zoom
    }
  }
  const turned = {...view, ...turn}
  const starting = pose(view, view.center)
  const toward = orbitOffset(turned)
  return {
    starting,
    orbit: pose(turned, view.center),
    fixedEye: pose(turned, starting.eye.map((value, index) => value - toward[index]), starting.eye),
    yawAxis: [0, 1, 0],
    elevationAxis: [-Math.cos(turned.yaw), 0, Math.sin(turned.yaw)]
  }
}
