export function bindLocalRegard(panel, signal) {
  const start = panel.querySelector('[data-local-regard="start"]')
  const hold = panel.querySelector('[data-local-regard="hold"]')
  const back = panel.querySelector('[data-local-regard="return"]')
  const status = panel.querySelector('[data-local-regard="status"]')
  const video = panel.querySelector("video")
  const frame = panel.querySelector("img")
  let request

  function stopCamera() {
    video.srcObject?.getTracks().forEach(track => track.stop())
    video.srcObject = null
    video.hidden = hold.hidden = true
  }

  function clear() {
    request = null
    stopCamera()
    frame.removeAttribute("src")
    frame.hidden = true
    start.disabled = false
    status.textContent = "This view stays on this device."
  }

  start.addEventListener("click", async () => {
    if (!panel.open || request) return
    if (!navigator.mediaDevices?.getUserMedia) {
      status.textContent = "This browser cannot open the camera here. The Aperture remains available."
      return
    }

    clear()
    const election = request = {}
    start.disabled = true
    status.textContent = "Waiting for camera permission."
    try {
      const stream = await navigator.mediaDevices.getUserMedia({audio: false, video: {facingMode: {ideal: "environment"}}})
      if (request !== election || !panel.open || document.hidden) {
        stream.getTracks().forEach(track => track.stop())
        return
      }
      video.srcObject = stream
      await video.play()
      if (request !== election) return
      video.hidden = hold.hidden = false
      status.textContent = "Live camera Regard on this device."
    } catch (error) {
      if (request !== election) return
      clear()
      status.textContent = error.name === "NotAllowedError" ?
        "Camera permission declined. The Aperture remains available." :
        "The camera is unavailable. The Aperture remains available."
    }
  }, {signal})

  hold.addEventListener("click", () => {
    if (video.hidden || !video.videoWidth) return
    const pixels = document.createElement("canvas")
    pixels.width = video.videoWidth
    pixels.height = video.videoHeight
    const surface = pixels.getContext("2d")
    if (!surface) return
    surface.drawImage(video, 0, 0)
    frame.src = pixels.toDataURL("image/png")
    frame.hidden = false
    request = null
    stopCamera()
    start.disabled = false
    status.textContent = "Frame held here until Return."
  }, {signal})

  back.addEventListener("click", () => {
    clear()
    panel.open = false
    panel.querySelector("summary").focus()
  }, {signal})
  panel.addEventListener("toggle", () => { if (!panel.open) clear() }, {signal})
  document.addEventListener("visibilitychange", () => { if (document.hidden) clear() }, {signal})
  window.addEventListener("pagehide", clear, {signal})
  signal.addEventListener("abort", clear, {once: true})
}
