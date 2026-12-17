import {companionPose, treadmillStep} from "./elementary_opening.js"

const dot = (a, b) => a.reduce((sum, value, i) => sum + value * b[i], 0)
const tick = 1 / 120

// Keep the archived integrator for drive dynamics. Resolve present-day station
// stops by the segment's direction, including when it ends with zero velocity.
export function fitmentTreadmillStep(state, course, command, step, settings) {
  const moved = treadmillStep(state, {...course, stations: []}, command, step, settings)
  const forward = moved.distance > state.distance
  const crossed = course.stations.filter(station => forward
    ? station > state.distance + 1e-9 && station <= moved.distance
    : station < state.distance - 1e-9 && station >= moved.distance)
  if (!crossed.length) return moved
  return {...moved, distance: forward ? Math.min(...crossed) : Math.max(...crossed), velocity: 0}
}

// This is Bill's detached BANK aperture expressed in the cab's Road frame.
// The ordinary Gauge still requires an independently registered common frame.
export function bankWorkshopSection(course, stick) {
  const bank = course.signs.find(sign => sign.id === 'banking-notice')
  if (!bank) return null
  const {center, direction, right, up} = companionPose(course, bank.distance, stick)
  return {address: bank.distance, center, direction, right, up, halfWidth: .05}
}

export function bankWorkshopCrossing(section, course, stick, before, after, station) {
  const {distance: from} = before
  const {distance: toward} = after
  const {address, center, direction, right, up, halfWidth} = section
  const forward = from < address && address <= toward
  const reverse = toward <= address && address < from
  if (!forward && !reverse) return null
  if ((forward && station !== 'EIGHT') || (reverse && station !== 'SIX'))
    return {refusal: 'Out-of-order arrival'}

  const relative = drive => companionPose(course, drive.distance, stick, drive.lateral)
    .center.map((coordinate, i) => coordinate - center[i])
  const a = relative(before)
  const b = relative(after)
  const first = dot(a, direction)
  const last = dot(b, direction)
  if (forward ? first >= 0 || last < 0 : first <= 0 || last > 0)
    return {refusal: 'The directed path missed the section plane'}
  const fraction = -first / (last - first)
  const hit = a.map((value, i) => value + (b[i] - value) * fraction)
  const uv = [dot(hit, right), dot(hit, up)]
  if (uv.some(value => Math.abs(value) >= halfWidth)) return {refusal: 'Finite BANK section miss'}

  return {station: forward ? 'SIX' : 'EIGHT', direction: forward ? 'forward' : 'reverse', from, toward, uv}
}

export function workshopBump(profile, address, velocity) {
  const phase = ((address / profile.spacing) % 1 + 1) % 1
  return {height: profile.amplitude * (1 - Math.cos(phase * 2 * Math.PI)) / 2,
    frequency: Math.abs(velocity) / profile.spacing}
}
function installFitment(cab) {
  const original = {driveLoop: cab.driveLoop, activate: cab.activate, drawAlongside: cab.drawAlongside}
  Object.assign(cab, workshop)
  cab.drawAlongside = function() {
    original.drawAlongside.call(this)
    const state = this.model.traversal
    this.drawGaugeWorkshop(!!state?.appointed && (!this.model.inaugural || this.model.inaugural.across))
  }
  configureFitment.call(cab, original)
  cab.draw()

  return () => {
    cancelAnimationFrame(cab.driveFrame)
    cab.driveFrame = null
    cab.el.removeEventListener('pointerdown', cab.workshopScrub, true)
    cab.el.removeEventListener('keydown', cab.workshopScrub, true)
    cab.el.removeEventListener('input', cab.workshopInput)
    Object.assign(cab, original)
    cab.gaugeWorkshop = null
  }
}

function configureFitment(original) {
  this.gaugeWorkshopProfiles = {A: {amplitude: .02, spacing: .25}, B: {amplitude: .04, spacing: .5}}
  this.gaugeWorkshopGear = 'A'

  // The retained handlers resolve this method when a purchase starts.
  this.driveLoop = () => {
    if (this.driveFrame) return
    let last = performance.now(), accumulator = 0
    const step = now => {
      this.driveFrame = null
      if (this.gone || this.offline) return
      accumulator += Math.min(.1, (now - last) / 1000)
      last = now
      const state = this.model.traversal
      if (state?.appointed && (!this.model.inaugural || this.model.inaugural.across)) {
        const command = this.purchase !== 'rest' && now - this.purchaseSince >= this.settings.dwell * 1000
          ? this.purchase : 'rest'
        while (accumulator >= tick) {
          const before = {...this.drive, distance: this.navDistance}
          this.drive = fitmentTreadmillStep(before, state.course, command, tick, this.settings)
          this.navDistance = this.drive.distance
          this.gaugeWorkshopTick(state, before, this.drive, command)
          if (this.model.inaugural?.across && !this.model.inaugural.detent && Math.abs(before.velocity) > 0 &&
              Math.abs(this.navDistance - state.course.base_length) < 1e-7 && this.drive.velocity === 0) {
            this.purchase = 'rest'
            this.purchasePointer = null
            this.inauguralOperate('detent', {distance: this.navDistance})
          }
          accumulator -= tick
        }
        this.motion.progress = this.navDistance / state.course.length
        this.draw()
      }
      if (this.purchase !== 'rest' || Math.abs(this.drive.velocity) > .00001)
        this.driveFrame = requestAnimationFrame(step)
    }
    this.driveFrame = requestAnimationFrame(step)
  }

  this.activate = target => {
    if (this.offline) return
    if (target.closest('#gauge-workshop-enter')) return this.enterGaugeWorkshop()
    if (target.closest('#gauge-workshop-return')) return this.returnGaugeWorkshop()
    if (target.closest('#gauge-workshop-replay')) return this.replayGaugeWorkshop()
    if (target.closest('#reset-cob-rehearsal,#skate-forward,#skate-reverse'))
      this.invalidateGaugeWorkshop('Play and reset are outside the elected Treadmill purchase')
    original.activate.call(this, target)
  }
  this.workshopScrub = event => {
    if (event.target.closest('#cob-skate-purchase') && (event.type === 'pointerdown' ||
        ['ArrowRight','ArrowLeft','ArrowUp','ArrowDown','Home','End',' '].includes(event.key)))
      this.invalidateGaugeWorkshop('Scrub is outside the elected Treadmill purchase')
  }
  this.el.addEventListener('pointerdown', this.workshopScrub, true)
  this.el.addEventListener('keydown', this.workshopScrub, true)

  this.workshopInput = event => {
    const {id, value} = event.target
    if (id === 'gauge-workshop-gear') this.gaugeWorkshopGear = value
    else if (id === 'gauge-workshop-amplitude' || id === 'gauge-workshop-spacing') {
      const key = id.endsWith('amplitude') ? 'amplitude' : 'spacing'
      this.gaugeWorkshopProfiles[this.gaugeWorkshopGear][key] = Number(value)
    } else if (id !== 'gauge-workshop-visual') return
    this.draw()
  }
  this.el.addEventListener('input', this.workshopInput)
}


export const AtlasCabFitment = {
  mounted() {
    const install = () => {
      const opening = this.el.closest('main')?.querySelector('#opening-geometry')
      const cab = opening && window.liveSocket?.owner(opening)?.getHook(opening)
      if (!cab?.model) {
        this.attachFrame = requestAnimationFrame(install)
        return
      }
      this.detachFitment = installFitment(cab)
    }
    this.attachFrame = requestAnimationFrame(install)
  },
  destroyed() {
    cancelAnimationFrame(this.attachFrame)
    this.detachFitment?.()
  }
}

const workshop = {
  gaugeWorkshopKey(state) {
    if (!state?.appointed || (this.model.inaugural && !this.model.inaugural.across)) return null
    if (this.gaugeWorkshopTraversal !== state) {
      this.gaugeWorkshopTraversal = state
      this.gaugeWorkshopSource = JSON.stringify([
        location.pathname + location.search, state.revision, state.course, this.model.stick
      ])
    }
    return this.gaugeWorkshopSource
  },
  enterGaugeWorkshop() {
    const state = this.model.traversal
    const key = this.gaugeWorkshopKey(state)
    if (!key || this.gaugeWorkshop || this.drive.velocity || this.drive.attached ||
        this.motion.play || this.purchase !== 'rest') return
    const section = bankWorkshopSection(state.course, this.model.stick)
    if (!section || this.navDistance >= section.address) return
    const saved = {
      motion: {...this.motion}, drive: {...this.drive}, regard: {...this.regard},
      bearings: {...this.bearings}, navDistance: this.navDistance, zoom: this.zoom,
      cobRegarding: this.cobRegarding, signIndex: this.signIndex, signReverse: this.signReverse
    }
    this.gaugeWorkshop = {key, section, saved, station:'EIGHT', focus:document.activeElement}
    this.gaugeWorkshopNotice = 'EIGHT · regard the forward BANK crossing'
    this.draw()
  },
  invalidateGaugeWorkshop(reason) {
    if (!this.gaugeWorkshop) return
    this.gaugeWorkshop.refused = true
    this.gaugeWorkshopNotice = reason
  },
  returnGaugeWorkshop() {
    const workshop = this.gaugeWorkshop
    if (!workshop) return
    this.gaugeWorkshop = null
    this.endPurchase()
    cancelAnimationFrame(this.driveFrame)
    this.driveFrame = null
    if (workshop.key === this.gaugeWorkshopKey(this.model.traversal)) {
      Object.assign(this, workshop.saved)
      this.gaugeWorkshopNotice = 'Entering cab state restored'
    } else {
      this.drive.velocity = 0
      this.gaugeWorkshopNotice = 'Course changed · the earlier state cannot Return'
    }
    this.draw()
    workshop.focus?.focus({preventScroll:true})
  },
  gaugeWorkshopTick(state, before, after, command) {
    const workshop = this.gaugeWorkshop
    if (!workshop || workshop.refused) return
    if (workshop.key !== this.gaugeWorkshopKey(state)) {
      this.invalidateGaugeWorkshop('Course changed · elect the current course')
      return
    }
    const crossing = bankWorkshopCrossing(workshop.section, state.course, this.model.stick,
      before, after, workshop.station)
    if (!crossing) return
    if (crossing.refusal) {
      this.gaugeWorkshopNotice = crossing.refusal
      return
    }
    const replay = {key:workshop.key, fromStation:workshop.station, before, command,
      settings:{...this.settings}, gear:this.gaugeWorkshopGear,
      profile:{...this.gaugeWorkshopProfiles[this.gaugeWorkshopGear]}}
    workshop.station = crossing.station
    this.gaugeWorkshopNotice = crossing.station + ' · ' + crossing.direction + ' BANK arrival'
    try { sessionStorage.setItem('companion-bank-replay', JSON.stringify(replay)) } catch { /* storage may be disabled */ }
  },
  replayGaugeWorkshop() {
    if (this.gaugeWorkshop) return
    const state = this.model.traversal
    try {
      const record = JSON.parse(sessionStorage.getItem('companion-bank-replay'))
      if (!record || record.key !== this.gaugeWorkshopKey(state)) {
        this.gaugeWorkshopNotice = 'No replay for the current course revision'
      } else {
        const after = fitmentTreadmillStep(record.before, state.course, record.command, tick, record.settings)
        const section = bankWorkshopSection(state.course, this.model.stick)
        const crossing = bankWorkshopCrossing(section, state.course, this.model.stick,
          record.before, after, record.fromStation)
        const bump = workshopBump(record.profile, after.distance, after.velocity)
        this.gaugeWorkshopNotice = crossing?.station
          ? 'Replay · ' + crossing.station + ' · ' + crossing.direction + ' · Gear ' + record.gear +
            ' · bump ' + bump.height.toFixed(3) + ' u at ' + bump.frequency.toFixed(2) + ' Hz'
          : 'Replay refused this section'
      }
    } catch {
      this.gaugeWorkshopNotice = 'Replay data unavailable'
    }
    this.draw()
  },
  drawGaugeWorkshop(ready) {
    const get = id => this.el.querySelector('#gauge-workshop-' + id)
    const state = this.model.traversal
    const bank = state?.course.signs.find(sign => sign.id === 'banking-notice')
    const profile = this.gaugeWorkshopProfiles[this.gaugeWorkshopGear]
    const bump = workshopBump(profile, this.navDistance, this.drive.velocity)
    get('enter').disabled = !ready || !!this.gaugeWorkshop || !bank ||
      this.navDistance >= bank.distance || !!this.drive.velocity || this.drive.attached ||
      !!this.motion.play || this.purchase !== 'rest'
    get('return').disabled = !this.gaugeWorkshop
    get('replay').disabled = !ready || !!this.gaugeWorkshop
    get('amplitude').value = profile.amplitude
    get('spacing').value = profile.spacing
    get('result').textContent = this.gaugeWorkshopNotice ?? 'Start at rest before BANK'
    get('result').dataset.station = this.gaugeWorkshop?.station ?? ''
    get('bump').textContent = get('visual').checked
      ? 'Height ' + bump.height.toFixed(3) + ' u · ' + bump.frequency.toFixed(2) + ' Hz'
      : ''
  },
}
