const clamp = (value, minimum, maximum) => Math.max(minimum, Math.min(maximum, value));

export function readyVamp() {
  return {progress: 0, velocity: 0, target: 0, rate: 1, mode: "ready"};
}

export function setVampRate(motor, rate) {
  return {...motor, rate: clamp(rate, .25, 2.5)};
}

export function setVampTarget(motor, target, mode = "playing") {
  const bounded = clamp(target, 0, 1);
  if (motor.progress === bounded) return {...motor, velocity: 0, target: bounded, mode: "parked"};
  return {...motor, target: bounded, mode};
}

export function holdVamp(motor, progress = motor.progress, mode = "held") {
  const bounded = clamp(progress, 0, 1);
  return {...motor, progress: bounded, velocity: 0, target: bounded, mode};
}

export function tickVamp(motor, seconds) {
  const distance = motor.target - motor.progress;
  const direction = Math.sign(distance);
  const step = clamp(seconds, 0, .05);
  // Positive and negative travel use the same rail, speed bound and stopping law.
  const acceleration = .52;
  const speed = Math.min(.19 * motor.rate, Math.sqrt(2 * acceleration * Math.abs(distance)));
  const velocity = motor.velocity + clamp(direction * speed - motor.velocity,
    -acceleration * step, acceleration * step);
  const progress = motor.progress + velocity * step;
  if (direction * (motor.target - progress) <= 0) return holdVamp(motor, motor.target, "parked");
  if (progress < 0 || progress > 1) return {...motor, progress: clamp(progress, 0, 1), velocity: 0};
  return {...motor, progress, velocity};
}

/** Displacement and elapsed time measure a direction; actual force is outside this reading. */
export function measureVampGrip(previous, next, span) {
  const displacement = (next.x - previous.x) / Math.max(span, 1);
  const elapsed = Math.max(8, next.time - previous.time) / 1000;
  return {displacement, elapsed, velocity: displacement / elapsed};
}
