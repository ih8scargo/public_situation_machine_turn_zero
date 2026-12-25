const handleX = .64
const handleY = .52
const travelWidth = .36
const frameInterval = 45
const staleFrame = 300

function jawMark(data, width, height, pink) {
  let count = 0, sumX = 0, sumY = 0
  let left = width, right = -1, top = height, bottom = -1

  for (let y = 0, index = 0; y < height; y++) {
    for (let x = 0; x < width; x++, index += 4) {
      const r = data[index], g = data[index + 1], b = data[index + 2]
      const matches = pink
        ? r > 135 && r - g > 65 && b - g > 35 && b > r * .42
        : g > 108 && b > 120 && g - r > 55 && b - r > 75
      if (!matches) continue
      count++
      sumX += x
      sumY += y
      left = Math.min(left, x)
      right = Math.max(right, x)
      top = Math.min(top, y)
      bottom = Math.max(bottom, y)
    }
  }

  const boxWidth = right - left + 1, boxHeight = bottom - top + 1
  if (count < 9 || count > width * height * .08) return null
  if (count / (boxWidth * boxHeight) < .42 || boxWidth > 2.7 * boxHeight ||
      boxHeight > 2.7 * boxWidth || !left || !top || right === width - 1 || bottom === height - 1) return null

  return {x: sumX / count, y: sumY / count, diameter: Math.sqrt(count)}
}

export function readClothespinFrame({data, width, height}) {
  const pink = jawMark(data, width, height, true)
  const cyan = jawMark(data, width, height, false)
  if (!pink || !cyan) return null
  const scale = (pink.diameter + cyan.diameter) / 2
  if (Math.max(pink.diameter, cyan.diameter) / Math.min(pink.diameter, cyan.diameter) > 2.2) return null
  const gap = Math.hypot(pink.x - cyan.x, pink.y - cyan.y) / scale

  return {x: (pink.x + cyan.x) / (2 * width), y: (pink.y + cyan.y) / (2 * height), gap}
}

const clamp = value => Math.max(0, Math.min(1, value))

function mountToyBox(root) {
  const get = name => root.querySelector("[data-" + name + "]")
  const camera = get("clothespin-camera"), setup = get("clothespin-setup")
  const video = get("clothespin-video"), view = get("camera-view")
  const target = get("clothespin-target"), tip = get("clothespin-tip")
  const setOpen = get("jaws-open"), setPinched = get("jaws-pinched")
  const status = get("clothespin-status"), manualGrip = get("toy-grip"), travel = get("toy-travel")
  const canvas = document.createElement("canvas")
  const pixels = canvas.getContext("2d", {willReadFrequently: true})
  const events = new AbortController()
  const attr = (element, name, value) => element.setAttribute(name, value)
  const listen = (element, name, callback) => element.addEventListener(name, callback, {signal: events.signal})
  const artwork = Object.fromEntries(
    ["tab", "pin", "wagon", "lid", "handle", "incoming", "folded", "upper", "lower"].map(name => [name, get("toy-" + name)])
  )

  let pull = 0, grip = false, armed = false, anchor = null, sample = null, opened = null, pinched = null
  let stream = null, requesting = false, generation = 0, frame = null, lastSample = 0
  let lastVideoTime = -1, lastFrameAt = 0

  function say(message) {
    if (status.textContent !== message) status.textContent = message
  }

  function draw() {
    const tabX = 185 - 77 * pull
    const cartX = 462 - 33 * pull
    const splay = grip ? 1 : 8
    attr(artwork.tab, "transform", "translate(" + tabX + " 156)")
    attr(artwork.pin, "transform", "translate(" + (tabX - (grip ? 0 : 12)) + " 156)")
    attr(artwork.wagon, "transform", "translate(" + cartX + " 0)")
    attr(artwork.lid, "transform", "rotate(" + (55 * pull) + " 107 127)")
    attr(artwork.handle, "d", "M" + (tabX + 10) + " 156H" + (cartX - 21) + "l23 12")
    attr(artwork.incoming, "d", "M" + (tabX + 6) + " 156 319 101")
    attr(artwork.folded, "d", "M319 101 " + (cartX + 53) + " " + (132 - 18 * pull))
    attr(artwork.upper, "d", "M-90 -13-49-7 6 " + (-8 - splay) + " 17 " + (-5 - splay) + " 5 " + (-splay) + " -47 0-90-7Z")
    attr(artwork.lower, "d", "M-90 13-49 7 6 " + (8 + splay) + " 17 " + (5 + splay) + " 5 " + splay + " -47 0-90 7Z")
    target.style.left = ((handleX - pull * travelWidth) * 100) + "%"
    travel.value = String(pull * 100)
    travel.disabled = Boolean(stream || requesting || !grip)
    manualGrip.disabled = Boolean(stream || requesting)
    manualGrip.textContent = grip ? "Release handle" : "Squeeze clothespin"
    attr(manualGrip, "aria-pressed", String(grip))
  }

  function letGo() {
    grip = false
    anchor = null
    draw()
  }

  function stopCamera(message) {
    generation++
    requesting = false
    if (frame !== null) cancelAnimationFrame(frame)
    frame = null
    const previous = stream
    stream = null
    previous?.getTracks().forEach(track => track.stop())
    video.srcObject = null
    armed = false
    sample = null
    opened = null
    pinched = null
    setup.hidden = true
    tip.hidden = true
    camera.textContent = "Use clothespin camera"
    letGo()
    say(message)
  }

  function readSample(next) {
    sample = next
    setOpen.disabled = !sample
    setPinched.disabled = !sample || opened === null
    tip.hidden = !sample
    if (!sample) {
      if (grip) letGo()
      armed = false
      say("Show both dots to the camera. The Toy Box is held in place.")
      return
    }

    tip.style.left = sample.x * 100 + "%"
    tip.style.top = sample.y * 100 + "%"
    if (pinched === null) {
      say(opened === null ? "Hold the jaws open, then set open jaws." :
        "Squeeze the jaws, then set squeezed jaws.")
      return
    }

    const openThreshold = pinched + (opened - pinched) * .68
    const gripThreshold = pinched + (opened - pinched) * .32
    const atRing = Math.hypot(sample.x - (handleX - pull * travelWidth), sample.y - handleY) <= .1
    if (sample.gap >= openThreshold) {
      if (grip) letGo()
      armed = atRing
      say("Bring the open jaws to the ring, then squeeze.")
    } else if (grip) {
      pull = clamp(anchor.pull + (anchor.x - sample.x) / travelWidth)
      draw()
      say(pull >= 1 ? "Toy Box open FROM HERE. Open the jaws to let go." :
        "Handle held. Move left to pull the Toy Box open.")
    } else if (armed && sample.gap <= gripThreshold) {
      armed = false
      if (atRing) {
        grip = true
        anchor = {x: sample.x, pull}
        draw()
        say("Handle held. Move left to pull the Toy Box open.")
      } else {
        say("Open the jaws and bring both dots into the ring before squeezing.")
      }
    } else if (!armed) {
      say("Open the jaws to take hold again.")
    }
  }

  function pump(now) {
    if (!stream) return
    if (now - lastSample >= frameInterval) {
      lastSample = now
      if (video.readyState >= 2 && video.videoWidth && video.currentTime !== lastVideoTime) {
        lastVideoTime = video.currentTime
        lastFrameAt = now
        const width = 240
        const height = Math.max(1, Math.round(width * video.videoHeight / video.videoWidth))
        if (canvas.width !== width || canvas.height !== height) {
          canvas.width = width
          canvas.height = height
          view.style.aspectRatio = video.videoWidth + " / " + video.videoHeight
        }
        pixels.drawImage(video, 0, 0, width, height)
        readSample(readClothespinFrame(pixels.getImageData(0, 0, width, height)))
      } else if (now - lastFrameAt >= staleFrame) {
        readSample(null)
      }
    }
    frame = requestAnimationFrame(pump)
  }

  async function startCamera() {
    if (!navigator.mediaDevices?.getUserMedia || !pixels) {
      say("Camera access needs HTTPS and a supported browser. You can still use the controls below the wagon.")
      return
    }

    requesting = true
    letGo()
    const request = ++generation
    camera.textContent = "Cancel camera"
    say("Waiting for camera permission.")
    try {
      const granted = await navigator.mediaDevices.getUserMedia({
        audio: false,
        video: {facingMode: {ideal: "environment"}, width: {ideal: 640}, frameRate: {ideal: 24}}
      })
      if (request !== generation) {
        granted.getTracks().forEach(track => track.stop())
        return
      }

      requesting = false
      stream = granted
      video.srcObject = stream
      stream.getVideoTracks().forEach(track => listen(track, "ended", () => {
        if (stream === granted) stopCamera("Camera stopped. The Toy Box is held in place.")
      }))
      setup.hidden = false
      camera.textContent = "Stop camera"
      draw()
      await video.play()
      if (request !== generation) return
      lastVideoTime = -1
      lastFrameAt = performance.now()
      frame = requestAnimationFrame(pump)
    } catch (error) {
      if (request !== generation) return
      stopCamera(error.name === "NotAllowedError"
        ? "Camera permission was declined. Use the controls below the wagon or allow camera access and try again."
        : "The camera is unavailable. The controls below the wagon are ready.")
    }
  }

  listen(camera, "click", () => {
    if (stream || requesting) stopCamera("Camera off. The Toy Box is held in place.")
    else startCamera()
  })
  listen(setOpen, "click", () => {
    if (!sample) return
    opened = sample.gap
    pinched = null
    armed = false
    letGo()
    readSample(sample)
  })
  listen(setPinched, "click", () => {
    if (!sample || opened === null) return
    if (sample.gap > opened * .8) {
      say("Squeeze the jaws further to set a distinct closed position.")
      return
    }
    pinched = sample.gap
    armed = false
    letGo()
    say("Calibration saved. Open the jaws, bring them to the ring, then squeeze.")
  })
  listen(manualGrip, "click", () => {
    if (stream || requesting) return
    grip = !grip
    draw()
    say(grip ? "Handle held. Pull the tab FROM HERE." : "Clothespin open. The Toy Box is held in place.")
  })
  listen(travel, "input", () => {
    if (travel.disabled || !Number.isFinite(travel.valueAsNumber)) {
      draw()
      return
    }
    pull = clamp(travel.valueAsNumber / 100)
    draw()
  })
  listen(travel, "change", () => {
    say(pull >= 1 ? "Toy Box open FROM HERE." : pull <= 0 ? "Toy Box closed." : "The Toy Box is partly open.")
  })
  listen(window, "pagehide", () => {
    if (stream || requesting || grip) stopCamera("Camera off. The Toy Box is held in place.")
  })
  listen(document, "visibilitychange", () => {
    if (document.hidden && (stream || requesting)) stopCamera("Camera paused. Start it again to take hold.")
  })

  draw()
  return {
    disconnect() {
      if (stream || requesting || grip) stopCamera("Connection paused. The Toy Box is held in place.")
    },
    destroy() {
      stopCamera("Camera off.")
      events.abort()
    }
  }
}

export const ClothespinToyBox = {
  mounted() { this.toyBox = mountToyBox(this.el) },
  disconnected() { this.toyBox?.disconnect() },
  destroyed() { this.toyBox?.destroy() }
}
