import {ArrowHelper, Raycaster, BufferGeometry, DoubleSide, CanvasTexture, Group, Matrix4, Mesh, MeshBasicMaterial, PlaneGeometry, SRGBColorSpace, Vector3} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"
import {AtRestTupleship} from "./at-rest-tupleship"
import {comparePivots} from "./at-rest-orbit"

const colors = [0xffd18b, 0xf2ac79, 0xe3a3a3, 0xb6d9ff, 0x91e1d1, 0xd1b7fc, 0xffc9a6, 0x97c6f5, 0xffdf9a, 0xfff0cb]
const inscriptionsInk = {reference: 0xaedfff, directed: 0xffd18b, dimension: 0xa4e4cf, comparison: 0xdbbbff, held: 0xf1b2ab}
const inscriptionSource = source => typeof source === "string" ? source :
  [source.path, source.fragment, source.revision].filter(Boolean).join(" · ")
const copyView = view => ({...view, center: view.center.clone()})
const sameView = (a, b) => a.center.equals(b.center) &&
  ["yaw", "elevation", "range", "zoom"].every(axis => a[axis] === b[axis])
const sourceKey = context => JSON.stringify([context?.scope, context?.geometry_revision, context?.receiver_revision,
  context?.selected?.source])

export class AtRestConjoint {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.group = new Group()
    this.geometry = new Group()
    this.inscriptionsGeometry = new Group()
    this.tupleship = new AtRestTupleship(this, panel.querySelector("[data-conjoint-tupleship]"))
    this.group.add(this.geometry, this.inscriptionsGeometry, this.tupleship.layer)
    this.inscriptionsOverlay = appliance.aperture.querySelector(".at-rest-native-inscriptions") ??
      document.createElement("div")
    this.inscriptionsOverlay.className = "at-rest-native-inscriptions"
    this.inscriptionsOverlay.setAttribute("aria-hidden", "true")
    if (!this.inscriptionsOverlay.isConnected) appliance.aperture.append(this.inscriptionsOverlay)
    this.inscriptionLabels = []
    this.cameraProbe = new Raycaster()
    this.references = new Map()
    this.status = panel.querySelector("[data-conjoint-status]")
    const seated = panel.querySelector("[data-seated-yaw]")
    this.yawReset = seated.querySelector("[data-seated-yaw-reset]")
    this.yawPivots = seated.querySelector("[data-seated-yaw-pivots]")
    this.yawStatus = seated.querySelector("[data-seated-yaw-status]")
    this.yawReading = seated.querySelector("[data-seated-yaw-reading]")
    this.inspectionViews = new Map()
    appliance.listen(this.yawReset, "click", () => this.resetInspectionView())
    appliance.listen(this.yawPivots, "click", () => this.readInspectionPivots())

    this.facingStatus = panel.querySelector("[data-conjoint-facing]")
    this.wall = panel.querySelector("[data-seated-wall]")
    this.wallElection = this.wall?.querySelector("[data-wall-elect]")
    this.wallStatus = this.wall?.querySelector("[data-wall-status]")
    this.wallRegistration = this.wall?.querySelector("[data-wall-registration]")
    this.receivingCourse = this.wall?.querySelector("[data-receiving-course]")
    this.hereHere = this.receivingCourse?.querySelector("[data-here-here]")
    if (this.hereHere) {
      this.hereHereDirection = this.hereHere.querySelector("[data-here-here-direction]")
      this.hereHereChoices = this.hereHere.querySelectorAll("[data-here-here-choice]")
      this.hereHereReturn = this.hereHere.querySelector("[data-here-here-return]")
      for (const button of this.hereHereChoices) {
        appliance.listen(button, "click", () => {
          this.hereHereFeeling = {button, from: this.hereHereDirection.value}
          this.showHereHereReading()
        })
      }
      appliance.listen(this.hereHereDirection, "change", () => this.showHereHereReading())
      appliance.listen(this.hereHereReturn, "click", () => {
        this.hereHereDirection.value = this.hereHereFeeling?.from || "forward"
        this.hereHereFeeling = null
        this.showHereHereReading()
      })
    }
    if (this.wallElection) appliance.listen(this.wallElection, "click", () => this.electWall())
    this.summary = panel.querySelector(":scope > summary")
    this.indexStatus = panel.querySelector("[data-index-status]")
    this.circuit = panel.querySelector("[data-conjoint-circuit]")
    this.circuitStatus = this.circuit.querySelector("[data-circuit-status]")
    this.circuitLegs = this.circuit.querySelector("[data-circuit-legs]")
    this.circuitAccounts = this.circuit.querySelector("[data-circuit-accounts]")
    this.circuitReferences = this.circuit.querySelector("[data-circuit-reference-actions]")
    this.sacralFiling = panel.querySelector("[data-conjoint-sacral-filing]")
    for (const button of this.circuit.querySelectorAll("[data-circuit-read]"))
      appliance.listen(button, "click", () => this.readCircuit(button.dataset.circuitRead))
    appliance.listen(this.circuit.querySelector("[data-circuit-return]"), "click", () => {
      this.circuit.open = false
      this.circuit.querySelector(":scope > summary").focus({preventScroll: true})
    })
    appliance.listen(this.circuit, "toggle", () => {
      if (!this.circuit.open) {
        this.clearCircuit()
      } else if (!this.circuitLegs.children.length && this.token) {
        this.readCircuit("forward")
      }
    })
    for (const button of panel.querySelectorAll("[data-index-regard]"))
      appliance.listen(button, "click", () => this.indexRegard(button))
    this.filing = panel.querySelector("[data-conjoint-filing]")
    this.motorInterfaces = panel.querySelector("[data-conjoint-motor-interfaces]")
    this.seamPlates = panel.querySelector("[data-conjoint-seam-plates]")
    this.oagStudies = panel.querySelector("[data-conjoint-oag-studies]")
    this.harborOag = panel.querySelector("[data-conjoint-harbor-oag]")
    this.fifthStudies = panel.querySelector("[data-conjoint-fifth-studies]")
    this.axleStudies = panel.querySelector("[data-conjoint-axle-studies]")
    this.inscription = panel.querySelector("[data-conjoint-inscription]")
    this.offices = panel.querySelector("[data-conjoint-offices]")
    this.computering = panel.querySelector("[data-conjoint-computering]")
    this.held = panel.querySelector("[data-conjoint-held]")
    this.localities = panel.querySelector("[data-conjoint-localities]")
    this.cages = this.localities.querySelector("[data-native-cages]")
    this.cageLight = this.cages.querySelector("[data-cage-illuminate]")
    this.cageLayerStatus = this.cages.querySelector("[data-cage-layer-status]")
    this.cageViewReading = this.cages.querySelector("[data-cage-out-reading]")
    this.cageViewControl = this.cages.querySelector("[data-cage-read-view]")
    this.loadingPanel = this.cages.querySelector("[data-native-loading]")
    this.loadingSelect = this.loadingPanel.querySelector("[data-loading-occurrence]")
    this.loadingElect = this.loadingPanel.querySelector("[data-loading-elect]")
    this.loadingCancel = this.loadingPanel.querySelector("[data-loading-cancel]")
    this.loadingStatus = this.loadingPanel.querySelector("[data-loading-status]")
    appliance.listen(this.loadingSelect, "change", () => this.loadingControls())
    appliance.listen(this.loadingElect, "click", () => this.prepareLoading())
    appliance.listen(this.loadingCancel, "click", () => this.prepareLoading("cancel-loading"))

    this.localityLayer = new Group()
    this.cageLayer = new Group()
    appliance.listen(this.localities, "toggle", () => {
      if (this.localities.open) this.readLocalities()
      else this.clearLocalities()
    })
    appliance.listen(this.cages.querySelector(":scope > summary"), "click", () => {
      if (this.cages.open) this.restoreCageView()
    })
    appliance.listen(this.cages, "toggle", () => {
      if (!this.cages.open) {
        this.restoreCageView()
        this.illuminatedCage = false
        this.cageViewReading.textContent = ""
      }
      this.drawCages()
    })
    appliance.listen(this.cageLight, "click", () => {
      this.illuminatedCage = !this.illuminatedCage
      this.presentCageLayer()
    })
    appliance.listen(this.cageViewControl, "click", () => {
      if (this.localityReading?.chart !== this.chart) return
      const cage = this.cageReading?.find(({id}) => id === this.activeCage)
      if (!cage) return
      const {faces, toes} = cage.face_registration ?? {faces: [], toes: null}
      const qualified = faces.filter(face => !face.refusal).length
      const {center, yaw, elevation, range, zoom} = appliance.model.view
      const coordinates = center.toArray().map(value => value.toFixed(6)).join(", ")
      this.cageViewReading.textContent =
        `View ${this.localityReading.chart} · ${this.activeCage} · native Regard center (${coordinates}) · ` +
        `yaw ${yaw.toFixed(6)} rad · elevation ${elevation.toFixed(6)} rad · range ${range.toFixed(6)} · zoom ${zoom.toFixed(6)}. ` +
        (toes ? `${qualified} finite FOUR references of ${faces.length} · Toe references ${toes.leading.face} and ${toes.trailing.face}.` : "")
    })
    appliance.listen(this.cages.querySelector("[data-cage-return]"), "click", () => {
      this.restoreCageView()
      this.cages.open = false
      this.cages.querySelector(":scope > summary").focus({preventScroll: true})
    })
    appliance.listen(this.localities, "click", event => {
      const cue = event.target.closest("[data-locality-id]")
      const cage = event.target.closest("[data-cage-id]")
      if (cue) this.highlightLocality(cue.dataset.localityId)
      if (cage) this.inspectCage(cage.dataset.cageId, true)
      const step = event.target.closest("[data-cage-step]")
      if (step && this.cageReading) {
        const index = this.cageReading.findIndex(entry => entry.id === this.activeCage)
        const next = this.cageReading[index + Number(step.dataset.cageStep)]
        if (next) this.inspectCage(next.id, true)
      }
    })
    this.stringPanel = panel.querySelector("[data-conjoint-string]")
    this.storyStatus = panel.querySelector("[data-story-status]")
    for (const button of panel.querySelectorAll("[data-story]"))
      appliance.listen(button,"click", () => this.story(button))
    this.stringStatus = panel.querySelector("[data-conjoint-string-status]")
    this.stringPointer = panel.querySelector("[data-conjoint-string-pointer]")
    this.fashioningReading = panel.querySelector("[data-conjoint-fashioning]")
    this.agentDrafts = panel.querySelector("[data-conjoint-agent-drafts]")
    this.zeros = panel.querySelector("[data-conjoint-zero]")
    this.zeroLower = panel.querySelector("[data-conjoint-zero-lower]")
    this.zeroUpper = panel.querySelector("[data-conjoint-zero-upper]")
    this.zeroExtent = panel.querySelector("[data-conjoint-zero-extent]")
    this.bodyOffset = panel.querySelector("[data-conjoint-body]")
    this.rayLineReading = panel.querySelector("[data-conjoint-ray-line]")
    this.opticalOrigins = panel.querySelector("[data-conjoint-optical-origins]")
    this.panReading = panel.querySelector("[data-conjoint-pan]")
    this.zeroSupport = panel.querySelector("[data-conjoint-zero-support]")
    appliance.listen(this.zeros, "toggle", () => this.showZeroes())
    this.needlePanel = panel.querySelector("[data-conjoint-needle]")
    this.needleStations = panel.querySelector("[data-conjoint-needle-stations]")
    this.needleStatus = panel.querySelector("[data-conjoint-needle-status]")
    this.purchaseStatus = panel.querySelector("[data-purchase-status]")
    for (const button of panel.querySelectorAll("[data-purchase]"))
      appliance.listen(button,"click",() => this.purchase(button))
    this.supportStatus = panel.querySelector("[data-support-status]")
    this.supportButtons = [...panel.querySelectorAll("[data-support-section]")]
    this.supportButtons.forEach((button, index) =>
      appliance.listen(button, "click", () => this.inspectSupport(index)))
    appliance.listen(this.needlePanel, "toggle", event => {
      if (event.target === this.needlePanel) this.drawNeedle()
    })
    appliance.listen(this.stringPanel, "toggle", event => {
      if (event.target === this.stringPanel) this.drawString()
    })
    this.history = panel.querySelector("[data-conjoint-history]")
    this.historyStatus = panel.querySelector("[data-conjoint-history-status]")
    appliance.listen(this.history, "toggle", event => {
      if (event.target === this.history) this.drawWorkshop()
    })
    this.measures = panel.querySelector("[data-conjoint-measures]")
    appliance.listen(this.measures.parentElement, "toggle", () => this.drawMeasures())
    appliance.listen(this.summary, "click", () => {
      if (!panel.open && !appliance.ninthDraftPrior) this.captureEntry()
    })
    appliance.listen(panel, "toggle", event => {
      if (event.target !== panel) return
      if (panel.open && !this.token && !this.request) {
        if (appliance.ninthDraftPrior) this.status.textContent = "Return from the draft editor to regard from NINTH."
        else this.read("elect")
      }
      if (!panel.open) this.release()
    })
    appliance.listen(panel, "click", event => {
      const button = event.target.closest("[data-conjoint-action]")
      if (!button) return
      if (button.dataset.conjointAction === "return") {
        this.close(true)
      } else if (["remember-regard", "recover-regard"].includes(button.dataset.conjointAction)) {
        this.retainedRegard(button.dataset.conjointAction)
      } else {
        this.read(button.dataset.conjointAction)
      }
    })
    this.toy = panel.querySelector("[data-conjoint-toy]")
    if (this.toy) appliance.listen(this.toy, "click", event => {
      const button = event.target.closest("[data-conjoint-toy-action]")
      if (button) this.toyPractice(button.dataset.conjointToyAction)
    })
    const appointment = appliance.root.querySelector("#at-rest-rooming-agent-appointment")
    if (appointment) appliance.listen(appointment, "submit", event => this.appointDraftAuthor(event))
    const escape = event => {
      if (event.key !== "Escape" || !panel.open) return
      event.preventDefault()
      event.stopImmediatePropagation()
      this.close(true)
    }
    appliance.listen(panel, "keydown", escape)
    appliance.listen(appliance.canvas, "keydown", escape, {capture: true})
  }

  toyPractice(action) {
    const {appliance} = this
    if (!this.token || this.request || this.toyRequest) return
    const context = appliance.context
    const request = this.toyRequest = {}
    const summary = this.toy.querySelector(":scope > summary")
    const status = this.toy.querySelector("[data-conjoint-toy-status]")
    this.toyEntry ??= copyView(appliance.model.view)
    appliance.sendPreference("at-rest-toy-practice", {
      action, step: this.toyReading?.revision, token: this.toyToken, revision: appliance.root.dataset.build,
      source: context.selected.source
    }, ({reading, token, refusal, released, ordinary_editor: editor}) => {
      if (this.toyRequest !== request) return
      this.toyRequest = null
      if (!this.panel.open || context !== appliance.context) return
      if (refusal) {
        status.textContent = refusal
        return
      }
      this.toyReading = reading
      this.toyToken = token
      status.textContent = editor ? "Both prepared purchases held in the rehearsal. Continue on the existing Slate." :
        reading.notice || reading.qualification
      if (released || editor) {
        appliance.model.view = this.toyEntry
        this.toyEntry = this.toyReading = null
        summary.focus({preventScroll: true})
        appliance.invalidate()
      } else if (action === "near" || action === "crossing") {
        const point = reading[action].native
        const eye = appliance.camera.position.clone().toArray()
        appliance.viewFrom(eye, point)
      }
      for (const button of this.toy.querySelectorAll("[data-conjoint-toy-action]")) {
        const enabled = {
          elect: !this.toyReading, near: Boolean(this.toyReading && !reading.purchase),
          crossing: Boolean(reading.purchase && !reading.purchase.second && this.toyReading),
          slate: Boolean(reading.purchase?.second && this.toyReading), return: Boolean(this.toyReading)
        }
        button.disabled = !enabled[button.dataset.conjointToyAction]
      }
      if (editor) appliance.element("draft-edit").click()
    })
  }

  appointDraftAuthor(event) {
    event.preventDefault()
    const {appliance} = this
    const form = event.currentTarget
    const output = form.parentElement.querySelector("#at-rest-rooming-agent-result")
    const context = appliance.context
    const frame = appliance.roomingFashion?.reading?.frame
    const holding = context?.selected?.groundward?.folder?.id
    if (!frame || !holding || context.selected.id !== "ninth-perch") {
      output.textContent = "Recover the signed ROOMING here before appointing its draft author."
      return
    }

    const agent = new FormData(form).get("agent[name]")
    const submit = form.querySelector("[type=submit]")
    submit.disabled = true
    appliance.sendPreference("at-rest-rooming-fashion", {
      action: "appoint-agent", agent, holding, frame: frame.identity, source: context.selected.source
    }, ({reading, refusal}) => {
      submit.disabled = false
      if (context !== appliance.context || !form.isConnected) return
      if (reading?.grant) {
        const {author, custodian, receipt, rooming} = reading.grant
        output.textContent = `Draft appointment · ${holding} · ROOMING ${rooming} · author ${author} · custodian ${custodian} · receipt ${receipt}.`
        form.reset()
      } else {
        output.textContent = refusal || "The draft appointment was refused."
      }
    })
  }

  retainedRegard(action) {
    const {appliance} = this
    if (!this.token || this.request || !this.chart) return
    const context = appliance.context
    const token = this.token
    const {center, yaw, elevation, range, zoom} = appliance.model.view
    appliance.sendPreference("at-rest-conjoint", {
      action, token, source: context.selected.source, revision: appliance.root.dataset.build,
      pose: {center: center.toArray(), yaw, elevation, range, zoom}
    }, ({retained, current, agent_drafts: drafts, refusal}) => {
      if (this.token !== token || context !== appliance.context || !this.panel.open) return
      if (refusal) {
        this.status.textContent = refusal
      } else if (retained && current) {
        const restore = () => {
          const {center, ...pose} = retained.pose
          appliance.model.view = {...pose, center: new Vector3(...center)}
          appliance.invalidate()
          this.agentDrafts.replaceChildren(...drafts.flatMap(draft => {
            const title = document.createElement("dt")
            title.textContent = "Appointed agent draft"
            title.title = `Author ${draft.author} · Groundward custodian ${draft.custodian}`
            const text = document.createElement("dd")
            text.textContent = draft.text
            return [title, text]
          }))
          this.agentDrafts.hidden = drafts.length === 0
          this.summary.focus({preventScroll: true})
          const former = retained.bearingBinding
          this.status.textContent = `Retained View ${retained.chart} · ${retained.rooming} · TURN ${retained.turn}. ` +
            `Current Machine · TURN ${current.turn}.` +
            (retained.draftRevision !== current.draft_revision ? " The current String has advanced." : "") +
            (former ? ` Originating File · ${former.file.label} · ${former.file.revision}.` : "")
        }
        if (retained.chart !== this.chart) this.read(retained.chart, restore)
        else restore()
      } else if (retained) {
        this.status.textContent = "This Regard is retained under the authenticated Groundward Holding."
      }
    })
  }

  restoreIndex(focus = true) {
    if (!this.indexEntry) return
    const {view, button} = this.indexEntry
    this.appliance.model.view = view
    this.indexEntry = null
    this.indexStatus.textContent = ""
    if (focus) button.focus({preventScroll: true})
    this.appliance.invalidate()
  }

  indexRegard(button) {
    const action = button.dataset.indexRegard
    if (action === "return") return this.restoreIndex()
    const app = this.appliance
    const reading = this.measurement
    const refuse = reason => { this.indexStatus.textContent = reason }
    if (!this.token || this.request || this.bound !== app.context ||
        this.entry?.source !== sourceKey(app.context) || reading?.chart !== this.chart ||
        this.storyEntry || this.cageEntry || this.toyEntry || app.ninthDraftPrior)
      return refuse("Recover the current NINTH and release any held presentation first.")
    const prior = this.indexEntry
    if (prior && !sameView(prior.last, app.model.view))
      return refuse("The view moved independently. Return before indexing again.")
    const view = copyView(app.model.view)
    const entry = prior || {view: copyView(view), button, step: 0}
    const row = reading.indexing
    let rail = entry.rail
    let step = entry.step
    if (action === "up" || action === "down") {
      rail = rail == null ? row.length - 1 : rail + (action === "up" ? 1 : -1)
      if (!row[rail]) return refuse("End of the signed Rail. The preceding station stands.")
    } else {
      step += action === "left" ? -1 : 1
      if (Math.abs(step) > 1) return refuse("End of the anchored angular sweep.")
    }
    const station = row[rail ?? row.length - 1]
    const owner = station.id === "cob" ? app.things.get("cob") : app.things.get("rail")
    const point = station.id === "cob" ? owner?.origin :
      owner?.registration.stations.find(item => item.id === station.id)?.point
    if (!point || !point.every((v,i) => v === station.point[i]))
      return refuse("The native station changed. Recover its registered source.")
    view.center.fromArray(point)
    view.yaw = entry.view.yaw + step * Math.PI * 24 / 180
    const horizontal = view.range * Math.cos(view.elevation)
    const offset = new Vector3(horizontal * Math.sin(view.yaw), view.range * Math.sin(view.elevation),
      horizontal * Math.cos(view.yaw))
    const eye = view.center.clone().add(offset)
    const ray = new Raycaster(eye, offset.negate().normalize(), 0, view.range - 1e-6)
    const blocker = ray.intersectObjects(app.opaqueParts.filter(part => !part.isLineSegments2), false).find(hit =>
      hit.object.parent.visible && hit.object.userData.id !== owner.id)
    if (blocker) return refuse(station.id + " is covered by " + blocker.object.userData.id + ". The preceding view stands.")
    this.indexEntry = {...entry, rail, step, last: copyView(view)}
    app.model.view = view
    this.indexStatus.textContent = station.id + " · " + this.chart + " (" +
      station.signed.join(", ") + ") · AROUND ABOUT " + (24 * step) + "° · UP " +
      (this.chart === "A" ? "+Y" : "−Z")
    app.invalidate()
  }

  captureEntry() {
    this.entry ??= {view: copyView(this.appliance.model.view), focus: this.summary,
      source: sourceKey(this.appliance.context)}
  }

  electWall() {
    const {appliance, token, chart} = this
    const local = this.measurement?.local_opening
    if (!local || local.wall_facing || !token || this.wallElection.disabled) return
    this.wallElection.disabled = true
    appliance.sendPreference("at-rest-conjoint", {
      action: "elect-wall", token, chart, order: ["one", "two"], local_reference: local.reference,
      source: appliance.context.selected.source, revision: appliance.root.dataset.build
    }, ({elected, refusal}) => {
      if (this.token !== token) return
      if (elected) this.close(true)
      else this.wallStatus.textContent = refusal
      this.wallElection.disabled = false
    })
  }

  showWall(opening) {
    if (!this.wall) return
    const facing = opening?.wall_facing
    this.wall.hidden = !opening
    this.wallElection.hidden = Boolean(facing)
    this.wallElection.disabled = !opening
    this.wallStatus.textContent = facing ?
      "ONE → TWO · horizontal THROUGH ALONG · " + facing.width + " u · " + facing.disposition : ""
    this.wallRegistration.hidden = !facing
    this.wallRegistration.textContent = facing ? JSON.stringify(facing, null, 2) : ""
    this.showReceivingCourse(opening?.receiving_course, facing)
  }

  showReceivingCourse(course, facing) {
    const panel = this.receivingCourse
    if (!panel) return
    panel.hidden = !course
    const terms = panel.querySelector("[data-receiving-course-terms]")
    const order = panel.querySelector("[data-receiving-course-order]")
    const squares = panel.querySelector("[data-receiving-course-squares]")
    const evidence = panel.querySelector("[data-receiving-course-verification]")
    terms.replaceChildren()
    order.replaceChildren()
    squares.replaceChildren()
    evidence.textContent = ""
    if (this.hereHere) {
      const reading = course?.here_here
      if (this.hereHereSource?.reference !== reading?.reference || this.hereHereChart !== course?.chart) {
        this.hereHereFeeling = null
        this.hereHereDirection.value = "forward"
      }
      this.hereHereSource = reading
      this.hereHereChart = course?.chart
      this.hereHere.hidden = !reading
      this.showHereHereReading()
    }
    if (!course) {
      panel.open = false
      return
    }

    const point = xyz => xyz?.map(n => Number(n.toFixed(6))).join(", ")
    const interval = ends => ends?.map(point).join(" → ") || "Unavailable"
    const {bar, sequence, regard, binding, positions, gauge, standing} = course
    const eligibility = course.eligibility
    const contact = comparison => comparison?.nearest ?
      `${comparison.distinctContacts} contacts · nearest ${comparison.nearest.residual.toFixed(6)} u` : "Unavailable"
    const wall = positions.walls.wall[0]
    const passage = positions.walls.through_along
    const rule = regard.condition
    const projectedSquare = course.squares.projectioning
    const pending = this.appliance.context.restep.pending_buttoning
    const framing = course.file_framing
    const pinning = course.pinning
    const rows = [
      ["Current Standing", `TURN ${binding.turn} · ${binding.phase.office} SEVENTH · ${facing.file.id}`],
      [framing.office, `${framing.toward.file.id} · revision ${framing.toward.revision} · TURN ${framing.turn} · View ${framing.chart}`],
      ["Prepared Screen read", `Signed opening ${framing.projectioning.opening} · ${framing.pending_operation}.`],
      ["Prepared PINNING comparison", `XT TOWARD YT at the signed Wall · ${pinning.signed_wall.xt_toward_yt?.disposition?.replaceAll("_", " ") ?? "unavailable"}. Installed common opening held.`],
      ["Receiving Bar", `${bar.extent} u · station ${bar.station} of ${bar.station_limit} · authored Road ${contact(bar.road_comparison)}`],
      ["STANDING UP FROM WITHIN", `Wall ${wall?.status === "outside_face" ? "crossing outside finite face" : wall?.status || "unavailable"} · saved TWO ${positions.walls.two[0]?.status || "unavailable"}`],
      ["FROM WITHIN", `My saved TWO at ${point(regard.center)} · elected FOUR/WEDGE · ONE → TWO · View ${course.chart}`],
      ["WITHIN HERE", `FIVE · local far side ${interval(course.squares.there.table?.over_across)} · authorized counterpart unavailable in this local Regard`],
      ["Straight COB Return", `Appointed ${standing.return.appointed_extent} u through HERE [${point(standing.return.center)}] · signed endpoints held`],
      ["Groundward → Ceiling", `Fixed post ${interval([standing.groundward_to_ceiling.from, standing.groundward_to_ceiling.toward])} · axis [${point(standing.groundward_to_ceiling.axis)}] · acquired ROOMING held`],
      ["Little ROUNDING Footings", `FROM WITHIN and ALONGSIDE WITH TOWARD · prepared stations ${standing.surfacing.prepared_footings.map(foot => foot.station).join(" / ")} · installed support held`],
      ["OAG Surfacing", "Acquired succession held · requires successive supported Footings through voluntary Traversaling"],
      ["THROUGH ALONG", passage ?
        `Prepared geometric interval · ${interval([passage.entry.point, passage.exit.point])}` :
        "Finite passage unavailable"],
      ["Prospective HERE → TWO", interval(positions.forward)],
      ["Reverse Regarding", `${interval(positions.reverse_regarding)} · preserves the current TURN`],
      ["Table and upper ZERO", `Table ${regard.table_degrees}° within 0–90° · upper ZERO ${regard.upper_zero.degrees}° · separate 180° RE-CUPPING/RE-SOUNDING`],
      ["Looking-FOR-Findinging · IF–THEN", rule ? `IF ${rule.if} THEN ${rule.then} · ${rule.station} · ${rule.status}` : "Current authored condition unavailable. Regard the existing Table or Gallery Wall before advancing."],
      ["Forward RE-STEP", pending ? "PENDING UN-BUTTONING · existing signed Cross LOCK and elected ADVANCE" : "Held · PENDING UN-BUTTONING and signed Cross LOCK required"]
    ]
    const aperture = course.tf_aperture
    if (aperture) {
      const sounding = aperture.sounding
      const browser = sounding.browser_entry === "unavailable" ? " · ordinary browser entry unavailable" : ""
      rows.push(
        ["Horse Stanchion · TF Aperture", `HELD · ${aperture.first_missing}`],
        ["Hailing", "Protected Hailing requires its own current grant and eligible source."],
        ["Historical signed SOUNDING resources",
          `${sounding.corresponding} of ${sounding.total} correspond${browser}. Quiet Regarding remains available within this course.`]
      )
    }
    if (aperture?.gate) {
      const closure = aperture.closure
      const tongue = closure?.tongue
      rows.push(
        ["Gate THROUGH the Aperture", `${aperture.gate.direction} · HELD pending the owner’s particular directed Square.`],
        ["HOLDING IN STANDING", closure?.status === "reference" ?
          `TURN ZERO · original Seat [${point(closure.seat)}] · first locative occasion ${closure.locative_occasion} · signed View ${closure.signed_chart}` :
          "Exact TURN ZERO Seat and matching locative receipt required."],
        ["Tongue · Closure Conditioning FOR TURN ZERO", tongue ?
          `PRETEND · SEAM [${point(tongue.from)}] toward fixed Seat [${point(tongue.toward)}] · developed ${tongue.developed.toFixed(6)} u · signed inverse ${tongue.inverse_residual.toExponential(3)} u · engagement held.` :
          "Source-bound Tongue comparison held."],
        ["Tunnel ROUNDABOUT", "The original Seat remains the reference. The Tunnel swing and its reciprocal view await their exact pivot and finite course."]
      )
    }
    if (eligibility) {
      const bounds = eligibility.height_domain
      const bound = bounds?.two_normalized_v.map(value => Number(value.toFixed(6)))
      const stock = positions.table_stock
      rows.push(
        ["Authored Road to lower Wall", `${eligibility.geometry === "refused" ? "Finite passage refused" : "Prepared geometric interval"} · lowest Road point ${eligibility.road.above_wall.toFixed(6)} u relative to the Wall ceiling`],
        ["Possible horizontal height at saved TWO", bound ?
          `${bound[0]} < normalized V < ${bound[1]} at the elected ${eligibility.pivot_degrees}° lower Wall. Necessary height condition. Check signed U, forward finite order and authored authority separately.` : "A vertical receiver height domain is unavailable for this Facing."],
        ["Authored scope", `My saved WEDGE · ${eligibility.authored_marks ?? "unspecified"} authored marks · Regard authorized · material custody held`]
      )
      if (stock) {
        const offset = stock.offsets.map(row => Number(row.offset.toFixed(6))).join(" / ")
        rows.push(["Table comparison at FIVE", `${offset} u inward at entry / midpoint / exit · ${stock.depth.toFixed(2)} u separation · ${Math.abs(stock.alignment) < 1e-9 ? "filed line parallel" : "filed line directed"} · separate finite transverse comparison retained`])
      }
    }
    const {upper_monitor: upper, ninth_optics: ninth, issuing} = course
    if (upper) {
      const disposition = trace => {
        if (trace.entry) {
          const {uv, address} = trace.entry
          const delta = trace.seated_up_to_two
          return `Interior at UV (${point(uv)}) · s=${address.toFixed(6)} u` +
            (delta == null ? "" : ` · ${Number(delta.toFixed(6))} u signed UP to saved TWO`)
        }
        const reasons = {
          outside_face: "outside finite face", outside_interval: "outside segment",
          edge: "at the finite edge", wrong_direction: "opposite direction",
          departure: "departure contact", parallel: "parallel"
        }
        return trace.intersections.map(hit =>
          reasons[hit.status] + (hit.uv ? ` at UV (${point(hit.uv)})` : "")).join(" · ")
      }
      rows.push(
        ["Upper Monitor · prospective HERE → TWO", `${upper.pivot_degrees}° · ${disposition(upper.chord)}`],
        ["Upper Monitor · authored Road", `${upper.pivot_degrees}° · ${disposition(upper.road)}`]
      )
    }
    if (ninth) {
      const {eye, aimed_light: light} = ninth.prepared
      const local = ninth.owner_local
      rows.push(
        ["Camera UP FROM UPON the NINTH", `Signed Perch ${point(ninth.reference)} · mounted owner-local Camera WITH Eye unavailable`],
        ["SEVENTH · Ray FOR Regarding", `TOWARD the material standing OVER ACROSS FROM HERE · prepared Eye ${interval([eye.from, eye.toward])}`],
        ["SEVENTH · Light FOR Projectioning", `ALONGSIDE WITH Ray FOR Regarding · prepared Light ${interval([light.from, light.toward])} · same-occurrence SEVENTH binding unavailable`]
      )
      if (local) {
        const finite = ray => ray.through_ninth_clearance ? "forward through both faces" : "finite passage refused"
        const near = hit => hit?.inside && hit.parameter > 0 ? "forward interior" : "finite incidence refused"
        for (const {inscription, direction} of Object.values(local.archways)) rows.push([inscription, direction])
        rows.push(
          ["Projected S-E-A-M at TWO", `${interval(local.projected_two.seam)} · Regard from NINTH`],
          ["ONE near aperture", `Eye ${near(local.near_aperture.hits.eye)} · Light ${near(local.near_aperture.hits.light)}`],
          ["NINTH clearance", `Eye ${finite(local.readings.eye)} · Light ${finite(local.readings.light)}`],
          ["Sail Cloth", `${local.sail_cloth.stock.purchases.length} registered stock purchases · NINTH facing [${point(local.sail_cloth.regarding_from_ninth.normal)}] · reciprocal mount held`]
        )
      }
    }
    if (issuing) {
      const origin = issuing.inaugural ? `Inaugural Pocketing ${issuing.inaugural.pocket}` : "Exact inaugural source unavailable"
      const cage = issuing.prepared_cage ? "prepared Cage" : "prepared Cage source unavailable"
      const receiver = issuing.receiving_pocket != null ? "saved receiving section" : "saved receiving section unavailable"
      rows.push(["YT TOWARD YT Issuing", `${origin} · ${cage} · ${receiver} · same-occurrence finite joint unavailable · material custody held`])
    }
    const writeRows = (list, values) => {
      for (const [label, value] of values) {
        const term = document.createElement("dt")
        const description = document.createElement("dd")
        term.textContent = label
        description.textContent = value
        list.append(term, description)
      }
    }
    writeRows(terms, rows)
    for (const [index, name] of ["Medium Bump", "Little Bump", "Following Tail"].entries()) {
      const item = document.createElement("li")
      const station = sequence.ordered[index]
      const contact = station.road_contact
      const disposition = contact?.developed != null ?
        ` · ${contact.disposition === "road_start" ? "Road start" : "Road endpoint"} at s=${Number(contact.developed.toFixed(9))} u` :
        contact ? ` · ${contact.disposition === "miss" ? "Road misses the reference" : "Road reference comparison"}` :
        index === 2 && !sequence.bound_intervals ? " · continuing Tail interval held" : ""
      item.textContent = `${name} · ${interval(station.directed_reference)}${disposition}`
      order.append(item)
    }
    writeRows(squares, [
      ["HERE", `Lower Wall seam ${interval(course.squares.here.lower_wall_seam)}`],
      ["THERE", "Far side of my Table · separate reciprocal Tuple Ship through a current private grant"],
      ["Real Groundward HERE", point(course.squares.groundward_here.origin)],
      ["Projectioning Square", `Signed diagonal ${interval([projectedSquare.signed[0], projectedSquare.signed[2]])} · ${projectedSquare.source}`],
      ["Airiness Gauge", `Fixed comparison ${contact(gauge.road_comparison)} · measured arrival held`],
      ["Bounded receiving sequence", sequence.bound_intervals ? interval(sequence.bound_intervals) : sequence.missing]
    ])
    const table = course.squares.there.table
    if (table?.here_extent != null) {
      const extent = value => Number(value.toFixed(6))
      writeRows(squares, [
        ["Table HALF FOR HERE", `${extent(table.here_extent)} u · ${interval(table.here)}`],
        ["Table HALF FOR OVER ACROSS", `${extent(table.over_across_extent)} u · ${interval(table.over_across)}`]
      ])
    }
    evidence.textContent = JSON.stringify(course, null, 2)
  }

  showHereHereReading() {
    const source = this.hereHereSource
    const feeling = this.hereHereFeeling
    const direction = this.hereHereDirection
    const fromReading = this.hereHere.querySelector("[data-here-here-from]")
    const output = this.hereHere.querySelector("[data-here-here-reading]")
    const medium = this.hereHere.querySelector("[data-here-here-medium]")
    const appointments = source && this.needleReading?.medium?.appointments
    medium.hidden = !appointments?.length
    medium.textContent = appointments?.length ? `Established comparison · ${appointments.join(" · ")}` : ""
    for (const button of this.hereHereChoices) {
      button.setAttribute("aria-pressed", String(feeling?.button === button))
    }
    this.hereHereReturn.disabled = !feeling && direction.value === "forward"
    const describe = value => {
      const label = [...direction.options].find(option => option.value === value).textContent
      const offset = source.comparison[value].signed.map(coordinate => Number(coordinate.toFixed(6)))
      return `${label} · signed offset (${offset.join(", ")}) u`
    }
    fromReading.hidden = !source || !feeling
    fromReading.textContent = source && feeling ? `${feeling.button.textContent.trim()} · ${describe(feeling.from)}.` : ""
    output.textContent = source ? `${source.file.id} · ${describe(direction.value)} in View ${this.hereHereChart}.` : ""
  }

  synchronize(context) {
    const available = context.selected?.id === "ninth-perch"
    this.panel.hidden = !available
    if (!available || (this.entry && this.entry.source !== sourceKey(context))) {
      const active = this.panel.open
      this.release(false, false)
      this.panel.open = false
      if (active && available)
        this.status.textContent = "The signed source changed. Recover its current View A."
    }
  }

  disconnect() {
    if (!this.entry || !this.panel.open) return
    this.clearInspectionViews()
    this.releaseStory(false)
    this.restoreIndex(false)
    this.tupleship.suspend(false)
    this.resume = this.chart || "A"
    this.restoreInspectionView({chart: "A"})
    delete this.panel.dataset.chart
    this.chart = null
    this.request = this.token = null
    this.references.clear()
    this.controls()
  }

  reconnect(context) {
    if (!this.resume || !this.panel.open) return
    if (this.entry.source !== sourceKey(context)) {
      this.synchronize(context)
      return
    }
    this.read("elect")
  }

  read(action, afterRead) {
    const {appliance, panel} = this
    const context = appliance.context
    if (!context?.selected || context.selected.id !== "ninth-perch" || !appliance.scene ||
        this.request || appliance.ninthDraftPrior) return
    this.releaseStory(false)
    this.restoreIndex(false)
    if (action === "A" || action === "B") {
      this.restoreCageView()
      this.tupleship.suspend(true)
    }
    this.captureEntry()
    const request = this.request = {}
    this.bound = context
    this.controls()
    appliance.sendPreference("at-rest-conjoint", {
      action, token: this.token, source: context.selected.source, revision: appliance.root.dataset.build,
      reference: this.references.get(action)?.id, local_reference: this.measurement?.local_opening?.reference
    }, ({reading, token, reference, reuse, refusal}) => {
      if (this.request !== request) return
      this.request = null
      if (!panel.open) return
      if (context !== appliance.context || refusal) {
        this.release(false, context === appliance.context)
        this.status.textContent = refusal || "The signed source changed. Recover its current View A."
        return
      }
      if (reuse) {
        const held = this.references.get(reading.chart)
        if (held?.id !== reference) {
          this.references.delete(reading.chart)
          this.read(action, afterRead)
          return
        }
        reading = {...held.reading, ...reading}
      }
      this.references.set(reading.chart, {id: reference, reading})
      if (!this.group.parent) appliance.scene.add(this.group)
      if (this.resume && reading.chart !== this.resume) {
        this.token = token
        this.read(this.resume)
        return
      }
      if (this.chart && reading.chart !== this.chart)
        this.inspectionViews.set(this.chart, copyView(appliance.model.view))
      if (this.resume || reading.chart !== this.chart) {
        const kept = this.inspectionViews.get(reading.chart)
        if (this.chart || this.resume) this.restoreInspectionView(reading, kept)
        this.yawReading.hidden = true
        this.yawStatus.textContent = `View ${reading.chart} · ${kept ? "retained pose" : "entry pose"}.`
      }
      this.resume = null
      this.chart = reading.chart
      this.token = token
      this.draw(reading)
      if (this.circuit.open) {
        const direction = this.circuitDirection || "forward"
        const reference = this.circuitElection
        this.clearCircuit()
        this.readCircuit(direction)
        if (reference && reading.local_opening) this.readCircuit(reference)
      }
      this.readLocalities()
      this.controls()
      afterRead?.()
    })
  }

  restoreInspectionView(reading, kept) {
    if (kept) this.appliance.model.view = copyView(kept)
    else if (reading.chart === "B")
      this.appliance.viewFrom(reading.regarding.reciprocal_from, reading.regarding.reciprocal_toward)
    else this.appliance.model.view = copyView(this.entry.view)
    this.appliance.invalidate()
  }

  resetInspectionView() {
    if (!this.token || this.request || this.bound !== this.appliance.context) return
    this.releaseStory(false)
    this.restoreIndex(false)
    this.restoreCageView()
    this.tupleship.suspend(true)
    this.inspectionViews.delete(this.chart)
    this.restoreInspectionView(this.measurement)
    this.yawReading.hidden = true
    this.yawStatus.textContent = `View ${this.chart} reset to entry.`
  }

  readInspectionPivots() {
    if (!this.token || this.request || this.bound !== this.appliance.context) return
    const view = this.appliance.model.view
    const {starting, orbit, fixedEye, yawAxis, elevationAxis} = comparePivots(
      {...view, center: view.center.toArray()},
      {yaw: view.yaw + Math.PI / 12, elevation: Math.min(view.elevation + Math.PI / 36, Math.PI / 2 - .03)}
    )
    const {frame: {origin, axes}, five_seven: {oag, sacral_comparison: sacral, five_relationings: relations}} =
      this.measurement.tupleship
    const signed = (v, base) => axes.reduce((point, axis, i) =>
      point.map((coordinate, j) => coordinate + v[i] * axis[j]), base)
    const format = vector => vector.map(value => value.toFixed(6)).join(", ")
    const travelFrom = (from, to) => Math.hypot(...to.map((v, i) => v - from[i])).toFixed(6)
    const travel = eye => travelFrom(starting.eye, eye)
    const bar = sacral.neutral.eyeBar
    this.yawReading.textContent = [
      `View ${this.chart}. Signed yaw axis ${format(signed(yawAxis, [0, 0, 0]))}. Signed elevation axis ${format(signed(elevationAxis, [0, 0, 0]))}.`,
      ...[["Current camera", starting], ["Orbit about fixed target", orbit], ["Look from fixed Eye", fixedEye]].map(([label, pose]) =>
        `${label} · Eye ${format(signed(pose.eye, origin))} · Eye travel ${travel(pose.eye)} · target ${format(signed(pose.target, origin))} · direction ${format(signed(pose.direction, [0, 0, 0]))} · yaw ${pose.yaw.toFixed(6)} rad · elevation ${pose.elevation.toFixed(6)} rad · range ${pose.range.toFixed(6)} · zoom ${pose.zoom.toFixed(6)}.`),
      `Orbital OAG PRETENDING · signed reference ${format(oag.origin)} · East / North / UP ${oag.axes.map(format).join(" / ")} · target ${format(oag.here.toward)}. Invariant ${oag.here.invariant.toFixed(2)} · apparent ${oag.here.trials.map(row => row.apparent.toFixed(2)).join(" / ")} EX-TENTS. Displaced reference ${format(oag.displaced_control.displaced)} · reference travel ${travelFrom(oag.origin, oag.displaced_control.displaced)} · fixed-origin inverse residual ${oag.displaced_control.wrong_fixed_origin_residual.toFixed(6)}.`,
      `EYE BAR FOR REGARDING · reliable seated Eye ${format(bar.origin)} · source tip ${format(bar.tip)} · direction ${format(bar.direction)} · length ${bar.length.toFixed(2)} ${bar.units}. Independent bar motion ${bar.independentMotion} · needs an appointed axis, signed travel and finite support. ${bar.source}.`,
      `Embodied Sacral PRETENDING · pivot ${format(sacral.turned.sacral)} · signed axis ${format(sacral.turned.axis)} · Eye ${format(sacral.neutral.eye.origin)} toward ${format(sacral.turned.eye.origin)} · direction after rotation ${format(sacral.turned.eye.direction)} · Eye travel ${sacral.eye_travel.toFixed(9)}. Seat ${format(sacral.turned.seat)}, Main Projectioning Light ${format(sacral.turned.light.origin)} and TABLE Camera ${format(sacral.turned.camera)} stay fixed at ${sacral.turned.degrees}°. ${sacral.source}.`,
      ...this.fiveRelationingsText(relations, format)
    ].join("\n")
    this.yawReading.hidden = false
    this.yawStatus.textContent = "Signed comparison ready. The seated locality and live view stand."
  }

  fiveRelationingsText({hip, framing, recupping, faces}, point) {
    const course = points => points.map(value => `(${point(value)})`).join(" → ")
    const transfer = recupping.transfer
    return [
      `Hip–Sacral–Hip PRETEND · fixed Seat (${point(hip.seat)}) · mounted strokes HELD. ${hip.source}.`,
      ...hip.trials.map(trial =>
        `${trial.pitch}° about (${point(trial.axis)}) · ${course(trial.out_reading.after)} · YT−XT physical UP ${trial.relative_height.toFixed(9)} EX-TENT · inverse ${course(trial.returned)}.`),
      `Prospective Framing · signed ${framing.axis} in EX-TENTS. ${framing.source}.`,
      ...framing.rows.map(row =>
        `Station ${row.station} · appointed ${row.ordinate.toFixed(3)} · native ${framing.native_source} reference ${row.native ? `(${point(row.native)})` : "unavailable"}.`),
      "HOLDING IN STANDING FROM DOWN UNDER · committed extent HELD. Needs a directed supported receiver and eligible LOCK. The filed Bump has its own comparison.",
      ...recupping.intervals.map(interval =>
        `${interval.office} · ${course([interval.from, interval.toward])} · extent ${interval.extent.toFixed(2)} EX-TENT.`),
      `Station 24 · occupied passage REFUSED · signed margin ${recupping.native_station_24.margin.toFixed(6)} EX-TENT. ${recupping.native_station_24.source}.`,
      ...(transfer ? [
        `Cup–Collar PRETEND · ${transfer.cupSource} → ${transfer.collarSource} · signed rotation ${transfer.signedDegrees.toFixed(6)}° · inverse residual ${transfer.inverseResidual.toExponential(3)} EX-TENT.`,
        ...transfer.purchases.map((purchase, i) =>
          `Sail Cloth purchase ${i + 1} · ${course([purchase, transfer.transported[i]])} · inverse (${point(transfer.recovered[i])}).`)
      ] : ["Cup–Collar transfer unavailable in this read."]),
      "RE-CUPPING HELD · requires the same-occurrence supported attachment.",
      `Four .02s · ${faces.names.join(" — ")} · signed normal (${point(faces.normal)}). Face-origin comparison ${course(faces.face_origin)} · centered comparison ${course(faces.centered)} · Return ${course(faces.exact_return)}.`,
      `Finite Glass ${faces.glass.extent.toFixed(3)} EX-TENT · opaque Monitor ${faces.monitor.extent.toFixed(3)} EX-TENT. Binding the four names to owner-local finite faces and receivers remains HELD.`
    ]
  }

  clearInspectionViews() {
    this.inspectionViews.clear()
    this.yawReading.hidden = true
    this.yawReading.textContent = this.yawStatus.textContent = ""
  }

  clearCircuit() {
    this.circuitRequest = this.accountRequest = null
    this.circuitDirection = this.circuitElection = null
    this.circuitLegs.replaceChildren()
    this.circuitAccounts.replaceChildren()
    this.circuitStatus.textContent = ""
  }

  readCircuit(choice) {
    const {appliance, token, chart} = this
    if (!this.circuit.open || !token || !chart) return
    const {context} = appliance
    const references = ["one", "two"].includes(choice)
    const slot = references ? "accountRequest" : "circuitRequest"
    const request = this[slot] = {}
    const params = {action: references ? "references" : "circuit", chart, token,
      source: context.selected.source, revision: appliance.root.dataset.build}
    if (references) {
      const other = choice === "one" ? "two" : "one"
      params.references = [choice, other]
      params.local_reference = this.measurement?.local_opening?.reference
    } else {
      params.direction = choice
    }

    appliance.sendPreference("at-rest-conjoint", params, ({circuit, ledger, refusal}) => {
      if (this[slot] !== request || token !== this.token || chart !== this.chart ||
          context !== appliance.context || !this.circuit.open) return
      this[slot] = null
      if (refusal) {
        this.circuitStatus.textContent = refusal
        return
      }
      const point = values => "(" + values.map(value => Number(value.toFixed(6))).join(", ") + ")"
      if (circuit) {
        this.circuitDirection = choice
        this.circuitLegs.replaceChildren(...circuit.legs.map(leg => {
          const row = document.createElement("li")
          const title = document.createElement("strong")
          title.textContent = leg.title
          const limits = document.createElement("details")
          const summary = document.createElement("summary")
          summary.textContent = "Source and limit"
          limits.append(summary, document.createTextNode(leg.source + " · " + leg.limit))
          row.dataset.leg = leg.id
          row.append(title, document.createTextNode(
            ` · ${point(leg.from)} → ${point(leg.toward)} · ${Number(leg.span.toFixed(6))} u`), limits)
          return row
        }))
        this.circuitStatus.textContent = "View " + chart + " · " + circuit.direction
      }
      if (ledger) {
        this.circuitElection = choice
        const {chaining, stringing, condition, balances} = ledger
        const rows = [
          ["Groundward File", ledger.file.id],
          ["Elected references", ledger.order.join(" → ").toUpperCase()],
          ...Object.entries(balances).map(([side, {from, toward}]) =>
            ["View " + side, `${point(from.point)} → ${point(toward.point)}`]),
          ["Stringing appointment", stringing.extent + " u"],
          ["Chaining reserve", `${Number(chaining.developed_reserved.toFixed(6))} u · ${chaining.source}`],
          ["Chaining remainder", Number(chaining.developed_remaining.toFixed(6)) + " u"],
          ["IF–THEN", condition ? [condition.if, condition.then, condition.status].join(" · ") : "No current election"]
        ]
        this.circuitAccounts.replaceChildren(...rows.flatMap(([label, value]) => {
          const term = document.createElement("dt")
          const description = document.createElement("dd")
          term.textContent = label
          description.textContent = value
          return [term, description]
        }))
        this.circuitStatus.textContent = "Saved references in View " + chart
      }
    })
  }

  readLocalities() {
    const {appliance, token, chart} = this
    if (!this.panel.open || !this.localities.open || !token || !chart) return
    const context = appliance.context
    const request = this.localityRequest = {}
    appliance.sendPreference("at-rest-conjoint", {
      action: "inscriptioning", token, source: context.selected.source, revision: appliance.root.dataset.build
    }, ({localities, cages, native_loading: loading, refusal}) => {
      if (this.localityRequest !== request || !this.localities.open ||
          !this.panel.open || token !== this.token || context !== appliance.context || chart !== this.chart) return
      this.localityRequest = null
      const status = this.localities.querySelector("[data-locality-witness]")
      if (refusal) {
        this.clearLocalities()
        status.textContent = refusal
        return
      }
      if (this.localityReading?.chart !== localities.chart) this.cageViewReading.textContent = ""
      this.localityReading = localities
      if (JSON.stringify(this.cageReading?.map(cage => cage.native)) !==
          JSON.stringify(cages.map(cage => cage.native))) discard(this.cageLayer)
      this.cageReading = cages
      this.drawLoading(loading)
      this.localities.querySelector("[data-locality-phrase]").textContent = localities.phrase
      const file = localities.binding
      this.localities.querySelector("[data-locality-binding]").textContent = file
        ? `View ${chart} · ${[file.folder, ...file.path].join("/")} · ${file.file.label} · ${file.file.revision}`
        : "The signed localities can be regarded. Bind this Bearing by continuing an authorized Groundward File."
      this.fillLocalityList("[data-locality-cues]", localities.cues.map(cue => [cue.id, cue.label]), "localityId")
      this.fillLocalityList("[data-native-cage-order]", cages.map(cage =>
        [cage.id, `${cage.index} · ${cage.letter} · ${cage.word}`]), "cageId")
      this.readSuccession(localities.succession)
      if (this.activeCue) this.highlightLocality(this.activeCue)
      this.drawCages()
    })
  }

  drawLoading(reading) {
    const chosen = this.loadingSelect.value
    this.loading = reading?.source ? reading : null
    this.loadingPanel.hidden = !this.loading
    const marks = this.loading?.marks ?? (this.loading?.mark ? [this.loading.mark] : [])
    this.loadingSelect.replaceChildren(new Option("Choose an occurrence", ""), ...marks.map(mark =>
      new Option(`${mark.address} · ${mark.mark}`, mark.identity)))
    this.loadingSelect.value = this.loading?.mark?.identity ??
      (marks.some(mark => mark.identity === chosen) ? chosen : "")
    this.loadingStatus.textContent = this.loading?.mark
      ? `Prepared occurrence ${this.loading.mark.address} · ${this.loading.cage_face}. ` +
        (this.loading.refusal_detail ?? "Finite Needle extent is held.")
      : ""
    const w = this.loading?.seated
    if (w) {
      const hit = w.crossing
      const span = w.interval
      if (span) {
        const depth = values => values.map(n=>n.toFixed(6)).join(" … ")
        this.loadingStatus.textContent += " Elected shaft [0,1] · "+span.length.toFixed(4)+
          " EX-TENT · offset ["+span.offset.map(n=>n.toFixed(4)).join(", ")+"] · depth "+depth(span.shaft_depth)+
          " · "+span.edges+" Cage sections "+depth(span.face_depth)+
          (span.separated_by ? " · normal separation "+span.separated_by.toFixed(6) : " · contact unresolved")+
          ". Mounted clearance held."
        const m=span.minimum
        if (m) this.loadingStatus.textContent += " Minimum to filed strips "+m.distance.toFixed(9)+
          " at t="+m.parameter.toFixed(5)+" · pair "+m.pair+" endpoint "+m.endpoint+
          " · signed offset ["+m.offset.map(n=>n.toFixed(6)).join(", ")+"]."
      }
      const plane = hit ? "plane parameter " + hit.shaft_parameter.toFixed(5) +
        (hit.inside_filed_segment ? " within shaft" : " outside shaft") : "no unique plane crossing"
      this.loadingStatus.textContent += " Seated TURN " + w.turn + " · Needle occasion " + w.occasion +
        " · " + plane + " · bounded anchor gap " + w.gap.toFixed(6) +
        " · signed offset [" + w.delta.map(x => x.toFixed(5)).join(", ") +
        "]. Support and load held. No TURN issued."
      const contacts = w.prepared_stock_contacts ?? []
      const seat = contacts.find(contact => contact.stock === "cb:seat")
      const table = contacts.find(contact => contact.stock === "cb:table")
      const cardSpan = contact => contact.bounds.map(bound => bound.toFixed(9)).join("–")
      if (seat?.begins_inside && seat.top_face_gap_at_entry < 0 && !seat.permitted_bearing) {
        this.loadingStatus.textContent += ` Prepared profile begins inside Seat stock at Card ${cardSpan(seat)}. ` +
          `Its low corner begins ${(-seat.top_face_gap_at_entry).toFixed(6)} EX-TENT below the upper Seat face. ` +
          "Permitted bearing or relief required."
      }
      if (table) {
        this.loadingStatus.textContent += ` The prepared profile crosses Table stock outside the bore at Card ${cardSpan(table)}.`
      }
      const pan = w.pan_underside
      if (pan?.standing === "miss") {
        const crossing = pan.parameter == null ? "shaft parallel to the face" : `plane parameter ${pan.parameter.toFixed(6)}`
        this.loadingStatus.textContent += ` Elected shaft misses the finite ${pan.face} (${crossing}).`
      }
      const oag = w.oag_minimum
      if (oag) {
        this.loadingStatus.textContent += ` Cage separation in OAG · ALONG ${oag.along.toFixed(6)} · ` +
          `UP BY ${oag.up_by.toFixed(6)} · OUT BY ${oag.out_by.toFixed(6)} · physical length ${oag.physical_length.toFixed(9)} EX-TENTS.`
      }
      if (w.ordered_xt_stock?.length === 2) {
        const gaps = w.ordered_xt_stock.map(part => part.gaps.map(gap => gap.toFixed(6)).join(" / "))
        this.loadingStatus.textContent += ` Ordered XT stock endpoint gaps (first ${gaps[0]}, second ${gaps[1]}). WEDGE attachments held.`
      }
    }
    this.loadingControls()
    if (this.tupleship.mode === "authored-addresses") this.tupleship.present()
  }

  loadingControls() {
    const mark = this.loading?.marks?.find(entry => entry.identity === this.loadingSelect.value)
    const cage = this.cageReading?.find(entry => entry.id === this.activeCage)
    this.loadingSelect.disabled = Boolean(this.loadingRequest || this.loading?.mark)
    this.loadingElect.disabled = Boolean(this.loadingRequest || !mark || !cage || cage.letter !== mark.mark)
    this.loadingCancel.disabled = Boolean(this.loadingRequest || !this.loading?.mark)
  }

  prepareLoading(action = "elect-loading") {
    const {appliance, token, loading} = this
    if (!token || !loading || this.loadingRequest) return
    const context = appliance.context
    const request = this.loadingRequest = {}
    const data = {action, token, source: context.selected.source, revision: appliance.root.dataset.build}
    if (action === "elect-loading") {
      const mark = loading.marks.find(entry => entry.identity === this.loadingSelect.value)
      const cage = this.cageReading.find(entry => entry.id === this.activeCage)
      data.occurrence = {identity: mark.identity, ordinal: mark.address,
        cage_face: cage.id, cage_index: cage.index, source: loading.source}
    }
    this.loadingControls()
    appliance.sendPreference("at-rest-conjoint", data, ({native_loading: prepared, cancelled, refusal}) => {
      if (this.loadingRequest !== request) return
      this.loadingRequest = null
      if (token !== this.token || context !== appliance.context || !this.localities.open) return
      if (cancelled) this.readLocalities()
      else if (prepared?.mark) this.drawLoading(prepared)
      else this.loadingStatus.textContent = refusal ?? prepared?.refusal ?? ""
      this.loadingControls()
    })
  }

  fillLocalityList(selector, entries, key) {
    const parent = this.localities.querySelector(selector)
    // Chart changes update signed readback while preserving the same focusable native address.
    if (parent.children.length) return
    parent.replaceChildren(...entries.map(([id, label]) => {
      const row = document.createElement("li")
      const button = document.createElement("button")
      button.type = "button"
      button.dataset[key] = id
      button.textContent = label
      row.append(button)
      return row
    }))
  }

  readSuccession({extent, here_half: here, across_half: across, computatorium, offices}) {
    const panel = this.localities.querySelector("[data-locality-succession]")
    panel.querySelector("[data-succession-extent]").textContent =
      `BY ONE EXTENT · ${here} TOWARD HERE + ${across} OVER ACROSS FROM HERE = ${extent} in the signed originating frame.`
    const readings = offices.map(({id, office, source, signed, limit}) => {
      const item = document.createElement("li")
      item.dataset.successionOffice = id
      const heading = document.createElement("strong")
      heading.textContent = office
      const witness = document.createElement("p")
      witness.textContent = `${source} · ${signed.map(point => point.join(", ")).join(" → ")}. ${limit}`
      item.append(heading, witness)
      return item
    })
    panel.querySelector("[data-succession-offices]").replaceChildren(...readings)
    panel.querySelector("[data-succession-computatorium]").textContent =
      [computatorium.here, computatorium.there, computatorium.tail, computatorium.limit].join(". ")
    panel.hidden = false
  }

  highlightLocality(id) {
    const reading = this.localityReading
    const cue = reading?.cues.find(entry => entry.id === id)
    if (!cue) return
    this.activeCue = id
    const discussion = this.localities.querySelector("[data-locality-discussion]")
    discussion.hidden = !cue.discussion
    discussion.textContent = cue.discussion ?
      `Working Inscriptioning · ${cue.discussion.wording} WHAT-FOR · ${cue.discussion.what_for}` : ""
    discard(this.localityLayer)
    if (cue.native.length > 1) {
      this.localityLayer.add(stroke(cue.native, 0xffd18b, {closed: cue.closed}))
    } else {
      this.localityLayer.add(marker(cue.native[0], 0xffd18b, 0.03))
    }
    if (!this.localityLayer.parent) this.group.add(this.localityLayer)
    let supplemental = ""
    if (id === "there") {
      const {prepared, appointed_seventh: appointed, difference} = this.zeroReading.signed_resolution
      supplemental = ` Distances HERE → S-E-A-M, THREE → HERE and THREE → S-E-A-M: ${reading.three.distances.map(n => n.toFixed(6)).join(", ")}.` +
        ` SEVENTH bearing · ${prepared}° PRETEND Regarding and ${appointed}° appointed · directed difference ${difference.toFixed(9)}°.`
    } else if (id === "slate") {
      supplemental = ` TAMPING: ${reading.tamping.square.join(", ")} → ${reading.tamping.tamp.join(", ")}.`
    }
    this.localities.querySelector("[data-locality-witness]").textContent =
      `${cue.source} · ${cue.invariants.join(", ")} · View ${reading.chart} · ${cue.signed.map(p => p.join(", ")).join(" → ")}. ${cue.limit}${supplemental}`
    this.appliance.invalidate()
  }

  drawCages() {
    if (!this.cages.open || !this.cageReading) {
      discard(this.cageLayer)
      this.appliance.invalidate()
      return
    }
    if (!this.cageLayer.children.length) {
      for (const cage of this.cageReading) {
        const {anchor, basis, edges} = cage.native
        const boundary = edges.map(([left]) => left).concat(edges.map(([, right]) => right).reverse())
        const outline = stroke(boundary, 0x87d0c6, {closed: true})
        outline.userData.cage = cage.id
        this.cageLayer.add(outline)
        const bitmap = document.createElement("canvas")
        bitmap.width = bitmap.height = 128
        const ink = bitmap.getContext("2d")
        ink.font = "600 100px system-ui"
        ink.textAlign = "center"
        ink.textBaseline = "middle"
        ink.fillStyle = "#fff8e4"
        ink.fillText(cage.letter, 64, 66)
        const map = new CanvasTexture(bitmap)
        map.colorSpace = SRGBColorSpace
        const mesh = new Mesh(new PlaneGeometry(cage.span, cage.span),
          new MeshBasicMaterial({map, transparent: true, depthWrite: false}))
        mesh.position.set(...anchor)
        mesh.quaternion.setFromRotationMatrix(new Matrix4().makeBasis(...basis.map(axis => new Vector3(...axis))))
        mesh.userData.cage = cage.id
        this.cageLayer.add(mesh)
      }
      if (!this.cageLayer.parent) this.group.add(this.cageLayer)
    }
    if (this.activeCage) this.inspectCage(this.activeCage)
    else this.presentCageLayer()
  }

  inspectCage(id, approach = false) {
    const cage = this.cageReading?.find(entry => entry.id === id)
    if (!cage) return false
    if (approach || id !== this.activeCage) this.cageViewReading.textContent = ""
    this.activeCage = id
    this.loadingControls()
    const index = this.cageReading.indexOf(cage)
    for (const step of this.cages.querySelectorAll("[data-cage-step]"))
      step.disabled = !this.cageReading[index + Number(step.dataset.cageStep)]
    const chart = this.localityReading.chart
    this.cages.querySelector("[data-native-cage-witness]").textContent =
      `${cage.letter} · ${cage.word} · ${cage.id} · ${cage.carrier} · ${cage.source} · ${cage.invariants.join(", ")}. ` +
      `View ${chart} · ${cage.signed.anchor.map(value => value.toFixed(6)).join(", ")} · signed transverse offset ${cage.transverse_offset.toFixed(6)}. ${cage.refusal}`
    if (approach) {
      this.cageEntry ??= copyView(this.appliance.model.view)
      const {anchor, basis} = cage.native
      const eye = new Vector3(...anchor).addScaledVector(new Vector3(...basis[2]), 0.48)
      this.appliance.viewFrom(eye.toArray(), anchor)
    }
    this.presentCageLayer()
    return true
  }

  showHarborOag(oag) {
    if (!oag) {
      this.harborOag.textContent = "Standing OAG reference. A current accepted Harbor stage is required for the conjoint terminal."
      return []
    }
    const {groundward, five, selection, eye, bar, terminal, incidence, center_through:centerThrough, material_regard:material, law_status:law, table_reference:table} = oag
    const point = p => p.map(n => Number(n.toFixed(9))).join(", ")
    const line = points => points.map(point).join(" → ")
    const angle = value => value == null ? "undefined" : value.toFixed(6) + "°"
    const lines = [
      `${oag.office} · chart ${oag.chart} · Holding ${oag.holding} · TURN ${oag.turn}`,
      `Accepted ${oag.registration} · pathway ${oag.pathway} · issuing TERM ${oag.term}`,
      `HERE HERE FROM [${point(groundward.center)}] · FIVE TOWARD [${point(five.center)}]`,
      `Eye polar origin [${point(eye.origin)}] · fixed Camera [${point(groundward.camera)}] · Table [${point(table)}]`,
      `Selected ${selection.choice} [${point(selection.tip)}] · azimuth ${angle(eye.toward_selected.native_azimuth)} · elevation ${angle(eye.toward_selected.elevation)}`,
      `Working Bar [${line(bar.course.endpoints)}] · Eye-relative angle ${angle(bar.signed_eye_angle)} · ${bar.lexical_choice}${bar.grip ? " · grip ["+point(bar.grip)+"]" : ""}`,
      `Corner ${incidence.address + 1} · near ${incidence.near.status} · further ${incidence.far.status}`,
      ...this.harborCenterThrough(centerThrough, point, line),
      ...this.harborMaterialRegard(material, point),
      ...(law ? [
        `Law · catalogue ${law.requirements.catalogue} · installed ${law.installed}`,
        `Native Bar stock ${law.bar_stock.extent.toFixed(9)} EX-TENTS · ${line(law.bar_stock.endpoints)} · ordered section bounds held`,
        ...law.requirements.obligations.map(row =>
          `${row.id} · ${row.installed} · ${row.required}${row.bounded ? " · " + row.bounded.standing : ""}`)
      ] : []),
      terminal.standing
    ]
    if (terminal.from) {
      const {from, turning, pinning, e14} = terminal
      lines.push(
        `${from.office} · ${from.source} · ${line(from.endpoints)}`,
        `Filed tangent [${point(from.tangent)}] · last sampled tangent [${point(from.sampled_tangent)}] · normal [${point(from.normal)}]`,
        `${turning.office} · ${line(turning.endpoints)} · azimuth ${angle(turning.bearing.native_azimuth)} · elevation ${angle(turning.bearing.elevation)}`,
        `Signed turn ${angle(turning.signed_angle)} · reciprocal ${line(turning.reverse_endpoints)}`,
        `${pinning.office} · independent directed source ${pinning.independent_source} · ${line(pinning.independent_endpoints)}`,
        pinning.refusal,
        `Own E14 PRETEND · TERM ${e14.term} · Bar grip [${point(e14.grip)}] · E25 separation ${e14.separation.toFixed(9)} EX-TENTS`
      )
    }
    this.harborOag.textContent = lines.join("\n")
    return lines
  }

  harborMaterialRegard(material, point) {
    if (!material) return []
    const {recorded, prepared, cob, e_material:e, finite_transition:boundary, accounting} = material
    if (!recorded) return [material.standing,material.first_missing]
    const length = value => value == null ? "unbound" : value.toFixed(9)
    const interval = values => values.map(length).join(" → ")
    const {stringing} = accounting.quantities ?? {}
    return [
      material.standing,
      `${recorded.phase} · TURN ${recorded.turn} · TERM ${recorded.term} · File revision ${recorded.file.revision}`,
      `Road ${recorded.road} · signed interval ${interval(recorded.interval)} EX-TENTS · inverse ${length(recorded.inverse)}`,
      `Native ${recorded.head.head ? "Head [" + point(recorded.head.head) + "] · " : ""}Tail [${point(recorded.tail)}] · PIN [${point(recorded.pin)}]`,
      `${prepared.phase} · TURN ${prepared.preceding_turn} → ${prepared.next_turn} · ${prepared.first_missing ?? "TERM " + prepared.term}`,
      cob.first_missing,
      `E · ${e.state} · shortfall ${length(e.shortfall)} EX-TENTS`,
      `${boundary.state} · signed upper ${length(boundary.upper_signed)} · lower ${length(boundary.lower_signed)} EX-TENTS`,
      boundary.first_missing,
      `Road account · prefix ${length(accounting.geometric_prefix)} · geometric suffix ${length(accounting.geometric_suffix)} EX-TENTS`,
      `Material account · issued ${length(stringing?.issued)} · gathered ${length(stringing?.gathered)} · returned ${length(stringing?.returned)} · remaining ${length(stringing?.remaining_supply)}`
    ]
  }

  harborCenterThrough(center, point, line) {
    if (!center) return []
    const {gallery, centers, selected, rows, bow, reference_six:six, yt_to_xt:wall, particular, cob} = center
    const measure = value => value.toFixed(12)
    const cut = value => value.parameter == null
      ? value.status
      : `${value.status} · t=${measure(value.parameter)} · UV(${point(value.uv)}) · signed ${measure(value.signed)}`
    const encounter = face => `${face.source} · ${cut(face.forward)} · reciprocal ${cut(face.reciprocal)}`
    const arc = course => `${course.source} · ${line(course.endpoints)} · reciprocal ${line(course.reciprocal)} · developed ${measure(course.developed)} · chord ${measure(course.chord)} EX-TENTS`
    const result = [
      `${center.office} · ${gallery.id} · ${selected.id}`,
      `Surveyed threshold [${point(gallery.threshold)}] · ${gallery.threshold_source} · Table [${point(gallery.table)}] · ${gallery.table_source}`,
      `Groundward [${point(centers.groundward.center)}] · FIVE [${point(centers.five.center)}] · full Screen [${point(centers.full_screen.center)}] · ${centers.full_screen.source}`,
      `Monitor FOUR [${point(centers.projected_four_center)}] · Screen edge midpoint [${point(centers.screen_edge_midpoint)}]`
    ]
    for (const [label, regard] of [["FIVE", selected.five], ["Full Screen", selected.screen]]) {
      result.push(
        `${label} · ${line(regard.ray.endpoints)} · reciprocal ${line(regard.ray.reciprocal)} · inverse ${measure(regard.ray.inverse)}`,
        `Near FOUR · ${encounter(regard.near)}`,
        `${label} · ${encounter(regard.far)}`
      )
    }
    result.push(
      ...rows.map(row => `${row.id} · FIVE ${row.five.far.forward.status} · Screen ${row.screen.far.forward.status}`),
      `Bow String · YT TOWARD XT · ${bow.stock.identity} · ${bow.stock.source}`,
      `Reference Return ${line(bow.appointed_return.endpoints)} · ${encounter(bow.reference_cut)}`,
      `Original stock reverse chord · ${encounter(bow.stock_reverse_chord)} · ${bow.stock_reverse_encounters.length} finite stock segment encounters`,
      `Same reference through near FOUR · ${encounter(bow.near_four_cut)}`,
      `Same reference through accepted FIVE · ${encounter(bow.accepted_five_cut)}`,
      bow.recorded_screen
        ? `Same reference through retained own Screen · ${encounter(bow.recorded_screen.reference_cut)}`
        : "Retained own Screen requires the exact qualified local /02 receipt.",
      bow.refusal,
      `Reference Arc OF SIX · ${arc(six)}`,
      `YT TO XT Collar · ${arc(wall)}`,
      particular.retained
        ? `Particular retained · ${particular.retained.phase} · TURN ${particular.retained.turn} · TERM ${particular.retained.term} · ${arc(particular.retained)}`
        : "Particular retained Arc held.",
      particular.acquired_pinning
        ? `Recorded PIN → Tail · ${line(particular.acquired_pinning.endpoints)} · reciprocal ${line(particular.acquired_pinning.reciprocal)}`
        : "Recorded own PIN → Tail held.",
      particular.prospective
        ? `Particular PRETEND · TURN ${particular.prospective.turn} · ${arc(particular.prospective)}`
        : "Particular prospective Arc held.",
      `${particular.selected_comparison.source} · ${line(particular.selected_comparison.endpoints)}`,
      cob.office
    )
    if (cob.comparison) {
      const {actual, pretend, up, out, normal_to_five:normal, reciprocal_up:reverseUp, reciprocal_out:reverseOut, elevation_origin:origin, actual_elevation:actualElevation, pretend_elevation:pretendElevation} = cob.comparison
      const degrees = value => value == null ? "undefined" : measure(value) + "°"
      result.push(
        `${actual.phase} [${point(actual.center)}] · ${actual.source} · TURN ${actual.turn}`,
        `${pretend.phase} [${point(pretend.center)}] · ${pretend.source}`,
        `From Groundward [${point(origin)}] · recorded elevation ${degrees(actualElevation)} · prepared elevation ${degrees(pretendElevation)}`,
        `Screen-center comparison · UP BY ${measure(up)} · OUT BY ${measure(out)} · FIVE normal ${measure(normal)} · reciprocal UP ${measure(reverseUp)} · OUT ${measure(reverseOut)} EX-TENTS`
      )
    }
    const inquiry = cob.endpoint_inquiry
    result.push(
      `.01 endpoint inquiry · ${inquiry.source} · rotated [${point(inquiry.rotated)}] · unrotated [${point(inquiry.unrotated)}] · Δ [${point(inquiry.delta)}] · ${measure(inquiry.magnitude)} EX-TENTS`,
      cob.refusal
    )
    return result
  }

  renderStudies(container, reading, group) {
    if (!container || !reading) return
    const heldOpen=new Set([...container.querySelectorAll("details[open]")].map(item=>item.dataset.plate))
    container.replaceChildren(...reading[group].map(({id,title,summary,evidence,diagram}) => {
      const plate=document.createElement("details")
      plate.dataset.plate=String(id)
      plate.open=heldOpen.has(plate.dataset.plate)
      const label=document.createElement("summary")
      label.textContent=String(id).padStart(2,"0")+" · "+title+" · View "+reading.chart
      const data=document.createElement("pre")
      data.style.whiteSpace="pre-wrap"
      data.textContent=reading.units+"\n"+JSON.stringify(evidence,null,2)
      plate.append(label)
      if (diagram) {
        const measures = document.createElement("details")
        const measureLabel = document.createElement("summary")
        measureLabel.textContent = "Signed source and measurements"
        measures.append(measureLabel, data)
        plate.append(this.studyDiagram(diagram, title, summary), measures)
      } else {
        plate.append(data)
      }
      return plate
    }))
  }

  studyDiagram(diagram, title, summary) {
    const figure = document.createElement("figure")
    figure.style.margin = "0"
    const caption = document.createElement("figcaption")
    caption.textContent = summary
    const canvas = document.createElement("canvas")
    canvas.width = 640
    canvas.height = 320
    canvas.style.width = "100%"
    canvas.style.maxWidth = "640px"
    canvas.setAttribute("role", "img")
    canvas.setAttribute("aria-label", title)
    const context = canvas.getContext("2d")
    const paths = diagram.paths.filter(path => path.points.length)
    const points = paths.flatMap(path => path.points)
    const [minX, minY] = [0, 1].map(axis => Math.min(...points.map(point => point[axis])))
    const [maxX, maxY] = [0, 1].map(axis => Math.max(...points.map(point => point[axis])))
    const scale = Math.min(576 / Math.max(maxX - minX, 0.01), 256 / Math.max(maxY - minY, 0.01))
    const project = ([x, y]) => [
      320 + (x - (minX + maxX) / 2) * scale,
      160 - (y - (minY + maxY) / 2) * scale
    ]
    const colors = ["#75ded0", "#ffba76", "#96b9f5", "#dea2ef", "#ebdf88", "#e3e8ed", "#ffa8a8"]
    const legend = document.createElement("ul")
    context.fillStyle = "#101d29"
    context.fillRect(0, 0, canvas.width, canvas.height)
    context.font = "15px system-ui"
    context.fillStyle = "#e3e8ed"
    context.fillText(`EX-TENT · horizontal [${diagram.basis[0]}] · vertical [${diagram.basis[1]}]`, 14, 21)
    for (const [index, path] of paths.entries()) {
      context.strokeStyle = colors[index % colors.length]
      context.lineWidth = 2
      context.setLineDash(path.trial ? [7, 5] : [])
      context.beginPath()
      const [first, ...rest] = path.points
      context.moveTo(...project(first))
      for (const point of rest) context.lineTo(...project(point))
      context.stroke()
      context.fillStyle = context.strokeStyle
      for (const point of [first, rest.at(-1) ?? first]) {
        const [x, y] = project(point)
        context.fillRect(x - 2, y - 2, 4, 4)
      }
      const key = document.createElement("li")
      const mark = document.createElement("span")
      mark.setAttribute("aria-hidden", "true")
      mark.style.color = context.strokeStyle
      mark.textContent = path.trial ? "┄ " : "━ "
      key.append(mark, document.createTextNode(path.label + (path.trial ? " · trial" : "")))
      legend.append(key)
    }
    figure.append(caption, canvas, legend)
    return figure
  }

  presentCageLayer() {
    const elected = this.cageReading?.find(cage => cage.id === this.activeCage)
    const isolated = Boolean(elected && this.illuminatedCage)
    this.cageLight.disabled = !elected
    this.cageViewControl.disabled = !elected
    this.cageLight.setAttribute("aria-pressed", String(isolated))
    for (const button of this.cages.querySelectorAll("[data-cage-id]"))
      button.setAttribute("aria-pressed", String(button.dataset.cageId === elected?.id))
    for (const part of this.cageLayer.children) {
      const selected = part.userData.cage === elected?.id
      part.visible = !isolated || selected
      part.material.color.setHex(part.isMesh ?
        (isolated ? 0xffd18b : 0xffffff) : (selected ? 0xffd18b : 0x87d0c6))
    }
    this.cageLayerStatus.textContent = elected
      ? `${elected.letter} · layer ${elected.index} · ${isolated ? "Elected layer illuminated" : "Prepared layers visible"}. ` +
        "The outline follows the signed prepared face. Acquired material and complementary volume require a bound Pocketing."
      : "Elect a prepared letter to illuminate its signed layer."
    this.appliance.invalidate()
  }

  cageCenters() {
    return this.cageLayer.children.filter(part => part.isMesh && part.visible)
      .map(part => part.getWorldPosition(new Vector3()).toArray())
  }

  cageHit(ray, solids) {
    if (!this.cages.open || !this.cageLayer.children.length) return null
    const meshes = this.cageLayer.children.filter(part => part.isMesh && part.visible)
    const [hit] = ray.intersectObjects(meshes, false)
    if (!hit || ray.intersectObjects(solids, false).some(solid =>
      solid.object.parent.visible && solid.distance < hit.distance - .001)) return null
    return hit
  }

  pickCage(ray, solids) {
    const hit = this.cageHit(ray, solids)
    if (!hit) return false
    if (!this.inspectCage(hit.object.userData.cage)) return false
    this.cages.querySelector(`[data-cage-id="${hit.object.userData.cage}"]`)?.focus({preventScroll: true})
    return true
  }

  restoreCageView() {
    if (!this.cageEntry) return
    this.appliance.model.view = this.cageEntry
    this.cageEntry = null
    this.appliance.invalidate()
  }

  clearLocalities() {
    this.restoreCageView()
    this.localityRequest = this.localityReading = this.cageReading = this.activeCue = this.activeCage = null
    this.illuminatedCage = false
    this.loadingRequest = null
    this.drawLoading(null)
    this.cageLight.disabled = true
    this.cageLight.setAttribute("aria-pressed", "false")
    this.cageLayerStatus.textContent = ""
    this.cageViewControl.disabled = true
    this.cageViewReading.textContent = ""
    this.cages.open = false
    const succession = this.localities.querySelector("[data-locality-succession]")
    succession.open = false
    succession.hidden = true
    for (const step of this.cages.querySelectorAll("[data-cage-step]")) step.disabled = true
    discard(this.localityLayer)
    discard(this.cageLayer)
    for (const selector of ["[data-locality-phrase]", "[data-locality-binding]", "[data-locality-cues]",
      "[data-locality-witness]", "[data-locality-discussion]", "[data-native-cage-order]", "[data-native-cage-witness]",
      "[data-succession-extent]", "[data-succession-offices]", "[data-succession-computatorium]"])
      this.localities.querySelector(selector).replaceChildren()
    this.appliance.invalidate()
  }

  drawInscriptions(inscriptions) {
    const rows = [...inscriptions.fixed, ...inscriptions.particular, ...inscriptions.comparisons]
    const key = JSON.stringify(rows)
    if (this.inscriptionsKey === key) return rows
    this.inscriptionsKey = key
    discard(this.inscriptionsGeometry)
    this.inscriptionsOverlay.replaceChildren()
    this.inscriptionLabels = []

    const priority = row => row.office === "directed" || row.measure?.value === 6 ||
      ["xt-to-xt", "xt-to-yt", "bow-return", "screen-center", "right-angle", "triangle-diagonal"].includes(row.id) ? 0 : 1
    for (const row of [...rows].sort((a, b) => priority(a) - priority(b))) {
      // YT TO YT and YT TO XT have two offices on the very same Reference.
      if (row.id === "yt-to-yt") continue
      const points = row.native.map(point => new Vector3(...point))
      const anchor = points[Math.floor((points.length - 1) / 2)].clone()
        .lerp(points[Math.ceil((points.length - 1) / 2)], 0.5)
      const color = inscriptionsInk[row.office]
      if (points.length > 1) {
        this.inscriptionsGeometry.add(stroke(row.native, color, {dashed: row.office === "held" || row.office === "comparison"}))
        const tip = points.at(-1)
        const last = points.slice(0, -1).reverse().find(point => point.distanceToSquared(tip) > 1e-12)
        if ((row.office === "directed" || row.arrow) && last) {
          const axis = tip.clone().sub(last)
          const length = Math.min(axis.length() * .28, .24)
          const direction = axis.normalize()
          const head = new ArrowHelper(direction, tip.clone().addScaledVector(direction, -length), length,
            color, length * .68, length * .44)
          head.userData.inscription = row.id
          this.inscriptionsGeometry.add(head)
        }
      } else {
        this.inscriptionsGeometry.add(marker(row.native[0], color, .026))
      }

      const label = document.createElement("span")
      label.className = "at-rest-placed-inscription"
      label.dataset.placedInscription = row.id
      label.dataset.office = row.office
      label.title = inscriptionSource(row.source)
      label.hidden = true
      label.textContent = row.id === "yt-to-xt" ? "YT TO XT / YT TO YT · SIX" : row.inscription
      const leader = document.createElement("i")
      leader.className = "at-rest-inscription-leader"
      leader.hidden = true
      this.inscriptionsOverlay.append(leader, label)
      this.inscriptionLabels.push({anchor, label, leader})
    }

    return rows
  }

  placeInscriptionLabels() {
    this.readThereHereCamera()
    if (!this.inscriptionLabels.length) return
    const {camera} = this.appliance
    const {clientWidth: width, clientHeight: height} = this.inscriptionsOverlay
    if (!width || !height) return
    const viewport = this.inscriptionsOverlay.getBoundingClientRect()
    const occupied = Array.from(this.appliance.aperture.querySelectorAll(
      "#at-rest-things > summary, #at-rest-caption, .at-rest-readback:not([hidden])"), element => {
      const bounds = element.getBoundingClientRect()
      return {left: bounds.left - viewport.left, right: bounds.right - viewport.left,
        top: bounds.top - viewport.top, bottom: bounds.bottom - viewport.top}
    })

    for (const {anchor, label, leader} of this.inscriptionLabels) {
      const point = anchor.clone().project(camera)
      const inView = Math.max(Math.abs(point.x), Math.abs(point.y)) < .98 && Math.abs(point.z) < 1
      label.hidden = leader.hidden = !inView
      if (!inView) continue

      const x = (point.x + 1) * width / 2
      const y = (1 - point.y) * height / 2
      const w = label.offsetWidth, h = label.offsetHeight
      const clamp = (n, limit) => Math.max(4, Math.min(n, limit - 4))
      const left = clamp(x - w / 2, width - w)
      const offsets = [12, -h - 12, 40, -h - 40, 68, -h - 68, 96, -h - 96, 124, -h - 124]
      const top = offsets.map(offset => clamp(y + offset, height - h)).find(t =>
        !occupied.some(b => left < b.right + 3 && left + w + 3 > b.left &&
          t < b.bottom + 4 && t + h + 4 > b.top))
      if (top == null) {
        label.hidden = leader.hidden = true
        continue
      }
      occupied.push({left, right: left + w, top, bottom: top + h})
      label.style.left = `${left}px`
      label.style.top = `${top}px`
      const dx = left + w / 2 - x
      const dy = (top > y ? top : top + h) - y
      leader.style.left = `${x}px`
      leader.style.top = `${y}px`
      leader.style.width = `${Math.hypot(dx, dy)}px`
      leader.style.transform = `rotate(${Math.atan2(dy, dx)}rad)`
    }
  }

  readThereHereCamera() {
    if (!this.thereHereCamera?.isConnected || !this.panel.open) return
    const {camera, opaqueParts} = this.appliance
    const {camera_chart: chart, points, eye} = this.thereHereLocality
    const position = camera.position
    const toward = camera.getWorldDirection(new Vector3())
    const available = {
      vertical: camera.getEffectiveFOV(),
      horizontal: Math.atan(Math.tan(camera.getEffectiveFOV() * Math.PI / 360) * camera.aspect) * 360 / Math.PI,
      near: camera.near, far: camera.far
    }

    const coordinate = (value, origin) => {
      const result = new Vector3(...origin)
      chart.basis.forEach((axis, index) => result.addScaledVector(new Vector3(...axis), value.getComponent(index)))
      return result.toArray()
    }
    const stock = opaqueParts.filter(part => !part.isLineSegments2 && part.visible && part.parent.visible)
    const obstruction = (direction, distance) => {
      this.cameraProbe.set(position, direction)
      this.cameraProbe.near = camera.near
      this.cameraProbe.far = distance
      const hit = this.cameraProbe.intersectObjects(stock, false)[0]
      return hit ? {source: hit.object.userData.id, distance: hit.distance} : null
    }
    const read = points.map(({id, native}) => {
      const point = new Vector3(...native)
      const ndc = point.clone().project(camera)
      const projected = Math.max(Math.abs(ndc.x), Math.abs(ndc.y), Math.abs(ndc.z)) < 1
      const ray = point.sub(position)
      const blocked = projected ? obstruction(ray.clone().normalize(), ray.length() - 1e-6) : null
      return {id, projected, visible: projected && !blocked, obstruction: blocked}
    })
    const report = {
      chart: this.chart,
      position: coordinate(position, chart.origin),
      direction: coordinate(toward, [0, 0, 0]),
      field: available,
      first_obstruction: obstruction(toward, camera.far),
      points: read,
      situated_eye: eye
    }
    const site = values => values.map(value => value.toFixed(6)).join(", ")
    this.thereHereCamera.dataset.reading = JSON.stringify(report)
    this.thereHereCamera.textContent = `Camera View ${this.chart} · [${site(report.position)}] → [${site(report.direction)}] · ` +
      `${available.horizontal.toFixed(1)}° × ${available.vertical.toFixed(1)}° · ` +
      `${read.filter(point => point.visible).length} visible registered points · ` +
      `${report.first_obstruction ? "first axial obstruction " + report.first_obstruction.source : "axial path clear in available scene"}`
  }

  draw(reading) {
    this.needleReading = reading.needle_mixing
    this.showWall(reading.local_opening)
    this.workshop = reading.workshop
    this.workshopFitment = reading.workshop_fitment
    this.zeroReading = reading.conjoint_zero
    this.appointedBody = reading.appointed_body
    this.seatPan = reading.phase.seat_pan
    this.rayLine = reading.ray_line
    this.originReading = reading.optical_origins
    this.showZeroes()
    this.stringReading = reading.string_regarding
    const facing = reading.local_opening?.aperture_facing
    const sections = [...reading.sections]
    if (facing) {
      for (const [name, face] of [
        ["RE-STEPPING Wall · prepared Facing", facing.squares.wall],
        ["Receiving aperture · saved TWO", facing.receiving]
      ]) {
        sections.push({name, source: facing.source, geometry: [{kind: "face", points: face.native}]})
      }
    }
    const geometryKey = JSON.stringify(sections.map(section =>
      section.geometry.map(({kind, points}) => [kind, points])))
    const repaintGeometry = this.geometryKey !== geometryKey
    if (repaintGeometry) {
      discard(this.geometry)
      this.geometryKey = geometryKey
    }
    const officeRows = sections.map(({name, source, geometry}, index) => {
      const color = colors[index % colors.length]
      if (repaintGeometry) {
        for (const {points, kind} of geometry) {
          if (kind === "point") this.geometry.add(marker(points[0], color, 0.045))
          else if (points.length > 1) this.geometry.add(stroke(points, color, {closed: kind === "face"}))
        }
      }
      const row = document.createElement("li")
      row.style.setProperty("--regard-ink", "#" + color.toString(16))
      row.textContent = name
      row.title = source
      return row
    })
    const placedRows = this.drawInscriptions(reading.placed_inscriptions).map(row => {
      const item = document.createElement("li")
      item.dataset.placedSource = row.id
      const name = document.createElement("strong")
      name.textContent = row.inscription
      const from = row.from.map(value => Number(value.toFixed(4))).join(", ")
      const toward = row.toward.map(value => Number(value.toFixed(4))).join(", ")
      const direction = row.directed
        ? `FROM (${from}) TOWARD (${toward})`
        : row.points.length > 1 ? `(${from}) → (${toward})` : `(${from})`
      const measure = row.measure && `${Number(row.measure.value.toFixed(6))} ${row.measure.unit} ${row.measure.kind}`
      const signed = row.directed && `Signed projections · UP BY ${row.directed.up_by.toFixed(6)} u · ` +
        `OUT BY ${row.directed.out_by.toFixed(6)} u · transverse ${row.directed.across_by.toFixed(6)} u`
      item.append(name, " · ", [row.over_across, row.standing, measure, signed, `View ${row.chart} ${direction}`, inscriptionSource(row.source)]
        .filter(Boolean).join(" · "))
      return item
    })
    const {xt_to_xt: transverse, xt_to_yt: stand, yt_to_xt: wall, diagonals, tunneling, toward_table: table, turn} = reading.sixth_to
    const passage = reading.caging_passage
    const {projectioning_reference: projectioningReference, gauge, purchases, scissors, succession,
      weather_shapes: weatherShapes} = reading.turn_regard
    const regardPlane = reading.placed_inscriptions.table_regarding
    const tableMotion = regardPlane.road_in_table_basis
    const {reference_bar: bar, coiling} = reading.placed_inscriptions
    const ownerScreen = reading.placed_inscriptions.bow_string.own_screen
    const crossing = reading.placed_inscriptions.crossing
    const nines = passage.authored?.three_nines
    const bridges = nines?.bridges.map(bridge => bridge.addresses.join(" → ")).join(" and ")
    const fixed = gauge.a04
    const range = projectioningReference.curvature
    const nativeDeltas = succession?.anchored_traversaling
    const authored = succession?.authored_course
    const filedBar = succession?.bar?.filed
    const preparedBar = succession?.bar?.prepared
    const sixthRows = [
      ["Projectioning Crossing", `${crossing.edge_extent}-u square · each half diagonal ${crossing.diagonals.a.halves[0].extent.toFixed(6)} u. ` +
        "HALF FOR HERE and HALF FOR OVER ACROSS. Regarding can return without a change of Standing. Fashioning requires its own election."],
      [transverse.inscription, `${transverse.transverse.chord} u through the centered ROOMING reference · local ${transverse.local_unit.chord} u`],
      [stand.inscription, `${stand.appointed} · ${stand.toward}. ${stand.required}`],
      ["Diagonals", `A ${diagonals.a.orientation}, lower left to upper right · B ${diagonals.b.orientation}, upper left to lower right`],
      ["Tunneling Regarding", `NINTH and ${tunneling.corner.corner} XT regard the same Crossing center. ${table.office}.`],
      ["CUBICAL Letter Caging", `${passage.entrance} → ${passage.exit}. ${passage.stand}. ${passage.required}`],
      [wall.inscription, `${wall.face_offices.join(" / ")} · appointed ${wall.appointed_extent} u · ` +
        `filed Wall ${wall.surveyed.developed.toFixed(6)} u · ${wall.toward}. ${wall.required}`],
      ...(nines ? [["Three NINES",
        `${passage.authored.count} occurrences · ${passage.authored.adjacency.length} Toe adjacencies · bridges ${bridges}`]] : []),
      ["Projectioning reference", `${range.positions.length} historical positions · ${range.intervals.length} intervals`],
      ["Two .01 purchases", `${purchases.map(({locality, amount}) => `${amount} ${locality}`).join(" and ")} · ${scissors.required}`],
      [gauge.office, `${fixed.addresses.length} A04 addresses · ${gauge.fixed}`],
      ["Table and Stand Regarding", `View ${reading.chart} · Table surface (${regardPlane.surface_origin.join(", ")}). ${regardPlane.required}`],
      ...(tableMotion ? [["Signed Table-normal change", `${tableMotion.displacement[2].toFixed(6)} u`]] : []),
      ...(bar && coiling ? [
        ["Reference Bar", `${bar.here_extent} HERE + ${bar.over_across_extent} OVER ACROSS · signed junction held`],
        ["Coiling", `Prepared ${coiling.from.index} → ${coiling.next.index} · UP ${coiling.up_from_here.toFixed(6)} · OUT radial chord ${coiling.radial_chord.toFixed(6)}`],
        ["Human-appointed maximal comparison", `${coiling.maximum.lanterning_bugs} Lanterning Bugs · ${coiling.maximum.upshift_extents} extents UP · election held`]
      ] : []),
      ...(ownerScreen ? [["Own Screen center", `View ${reading.chart} · (${ownerScreen.center.map(value => value.toFixed(6)).join(", ")}) · Bow String mounting held.`]] : []),
      ...(succession ? [
        ["TURN and Road", `TURN ${succession.turn} · UP BY ${succession.up_by.toFixed(6)} · OUT BY ${succession.out_by.toFixed(6)}. ${succession.oag.required}`],
        ...(nativeDeltas.first_delta == null ? [] : [["Anchored Traversaling change",
          `${nativeDeltas.first_delta.toFixed(6)}` + (nativeDeltas.successive_delta == null
            ? "" : ` · successive change ${nativeDeltas.successive_delta.toFixed(6)}`)]]),
        ...(preparedBar || filedBar ? [["WHAT-FOR UPON WHAT-FOR Bar", [
          preparedBar && `prepared station ${preparedBar.station}`,
          filedBar && `filed station ${filedBar.station}`,
          succession.light_toward_here.required
        ].filter(Boolean).join(" · ")]] : []),
        ...(succession.issuing ? [["XT TOWARD YT issuing point",
          "Signed directions both ways · " + succession.issuing.required]] : [])
      ] : []),
      ...(authored ? [["Authored curvature", `TURN ${authored.turn} FROM TURN ${authored.preceding} · ` +
        `${authored.mark_count} marks at ${authored.pocket} · developed Road ${authored.shape.developed.toFixed(6)} u · ` +
        `end chord ${authored.shape.end_chord.toFixed(6)} u.`]] : []),
      ["SIXTH and SEVENTH", turn.standing === "recorded"
        ? `TURN ${turn.index} · ${turn.quadrangling.legs.join(" → ")} · signed SEVENTH carried.`
        : turn.required ?? "Standinging Landinging AT REST · acquisition unelected."]
    ].map(([label, value]) => {
      const row = document.createElement("li")
      const heading = document.createElement("strong")
      heading.textContent = label
      row.dataset.sixthReference = label
      row.append(heading, " · ", value)
      return row
    })
    const gaugeRow = sixthRows.find(row => row.dataset.sixthReference === gauge.office)
    if (gaugeRow && weatherShapes?.length) {
      const context = document.createElement("details")
      const title = document.createElement("summary")
      title.textContent = "Historical Weather Shapes"
      const office = document.createElement("p")
      office.textContent = "Registrationing records the signed TURNs and measurements. These historical comparisons furnish resources for Outreading-Menting. Interpretationing of this Traversaling remains with the Constitutioning Human."
      const sources = document.createElement("ul")
      for (const shape of weatherShapes) {
        const row = document.createElement("li")
        row.dataset.weatherShape = shape.id
        const source = document.createElement("a")
        source.href = shape.display_source
        source.textContent = shape.label
        row.append(source, " · ", shape.context)
        sources.append(row)
      }
      const controls = document.createElement("p")
      controls.append("Regulationing Wobble-Wobbling appears in both historical paths: ")
      const archive = "https://github.com/ih8scargo/esm-situation-monitor/blob/290a196eb4d859ec8d5707d6b8cc80d26c575ec3/priv/geometry/situation_bobbin_core/"
      for (const [name, path] of [["mastery", "ribbon_mastery_path"], ["false recovery", "ribbon_false_recovery_path"]]) {
        const evidence = document.createElement("a")
        evidence.href = `${archive}${path}.csv#L11-L13`
        evidence.textContent = name
        if (controls.childElementCount) controls.append(" and ")
        controls.append(evidence)
      }
      controls.append(".")
      context.append(title, office, sources, controls)
      gaugeRow.append(context)
    }
    this.renderStudies(this.seamPlates, reading.seam_regarding, "plates")
    this.renderStudies(this.oagStudies, reading.oag_regarding, "studies")
    this.renderStudies(this.fifthStudies, reading.fifth_regarding, "studies")
    this.renderStudies(this.axleStudies, reading.axle_regarding, "studies")
    this.tupleship.update(reading.tupleship)
    this.motorInterfaces?.replaceChildren(...(reading.motor_course?.interfaces ?? []).map(joint => {
      const row = document.createElement("li")
      const title = document.createElement("strong")
      title.textContent = joint.from + " → " + joint.toward
      row.append(title, " · ", joint.relation, " · ", joint.source, ". Joint held. ", joint.required)
      return row
    }))
    const heldRows = reading.held.map(({office, required}) => {
      const row = document.createElement("li")
      const title = document.createElement("strong")
      title.textContent = office
      row.append(title, " · ", required)
      return row
    })
    const {file, acquired_file: acquiredFile, comparison, folder, provenance} = reading.groundward
    const origin = acquiredFile?.descriptor.label || folder?.label
    const acquiredLabel = acquiredFile?.descriptor.label ||
      (provenance.record?.kind === "local-string" ? "Local String" :
        provenance.standing === "historical-origin-unresolved" ? "Historical origin unresolved" : null)
    const filing = [
      ["Acquired origin", acquiredLabel],
      ["Authored draft File", file?.descriptor.label],
      ["Comparison File", comparison?.descriptor.label],
      ["Historical comparison", provenance.legacySelection?.label]
    ]
    this.filing?.replaceChildren(...filing.flatMap(([office, label]) => {
      if (!label) return []
      const term = document.createElement("dt")
      term.textContent = office
      const description = document.createElement("dd")
      description.textContent = label
      return [term, description]
    }))
    const furnished = [
      [reading.computing.real_real, origin || reading.groundward.standing],
      [reading.computing.real_pretend, "Mixing Region"],
      [reading.computing.pretend_pretend, "Main Projectioning-er"]
    ]
    this.computering.replaceChildren(...furnished.flatMap(([entry, locality]) => {
      if (!entry) return []
      const term = document.createElement("dt")
      term.textContent = entry.office
      const description = document.createElement("dd")
      description.textContent = locality
      return [term, description]
    }))
    this.thereHereLocality = reading.placed_inscriptions.there_here
    this.thereHereCamera = document.createElement("li")
    this.thereHereCamera.dataset.thereHereCamera = ""
    const opening = this.thereHereLocality.opening
    const relation = document.createElement("li")
    relation.dataset.thereHereOpening = ""
    relation.textContent = `THE PUBLIC · ${opening.developed.toFixed(6)} u · ${opening.offices.join(" · ")} · mounted E held`

    const {archive, current} = this.thereHereLocality.engagingmenting
    const glass = document.createElement("li")
    glass.dataset.glassPair = ""
    const between = archive.through.between
    const center = current.samples[0]
    const outside = current.samples[2]
    glass.textContent = `E₃ · Letter ${opening.e.developed.toFixed(6)} u in its source frame. ` +
      `Archived Glass Pair · ${archive.intervening.toFixed(2)} u between faces · ` +
      `between-plane Eye t ${between.near.parameter.toFixed(6)} / ${between.far.parameter.toFixed(6)}. ` +
      `Current Glass E zero (${current.zero.map(value => value.toFixed(6)).join(", ")}) · ` +
      `center ${center.stock ? "stock obstruction" : "stock comparison clear"} · ` +
      `offset ${outside.finite_computation ? "finite comparison" : "finite refusal"} · mounting held.`

    const doorRows = (succession?.door_sequence || []).map(step => {
      const row = document.createElement("li")
      row.dataset.purchasingTurn = step.turn
      const origin = step.inaugural?.door ? `FROM inaugural ${step.inaugural.door}` +
        (step.inaugural.bearing == null ? "" : ` at ${step.inaugural.bearing}°`) : "Inaugural Door not filed"
      const from = step.preceding == null ? "" : ` · preceding TURN ${step.preceding}`
      const purchase = step.purchase?.signed
      const angle = purchase ?
        ` · Purchase FROM TURN ${step.purchase.preceding} ${purchase.signedDegrees.toFixed(6)}° · ${step.purchase.scope}` :
        " · no registered Purchase Angle for this TURN"
      row.textContent = `${origin} · TURN ${step.turn}${from} · ${step.door || "Door unavailable"} · Bearing ${step.bearing}°${angle}`
      return row
    })
    this.offices.replaceChildren(...officeRows, ...sixthRows, this.thereHereCamera, relation, glass, ...doorRows, ...placedRows)
    this.held.replaceChildren(...heldRows)
    this.panel.dataset.chart = reading.chart
    this.status.textContent = [
      "View " + reading.chart, reading.material.standing,
      reading.local_opening && "Local HERE and saved TWO"
    ].filter(Boolean).join(" · ")
    if (this.facingStatus) {
      this.facingStatus.hidden = !facing
      if (facing) {
        const approach = facing.approach
        const stockEntry = approach.stock?.entry[0]
        const width = `Wall ${facing.squares.wall.width.toFixed(3)} u · saved TWO ${facing.receiving.width.toFixed(3)} u`
        const crossing = approach.aperture.through_along
          ? "Prepared aperture pair stands THROUGH ALONG."
          : "HERE to TWO has no ordered aperture pair."
        const stock = stockEntry?.status === "parallel"
          ? `Table stock parallel · ${Math.abs(stockEntry.offset).toFixed(3)} u from entry.`
          : (approach.stock?.pair ? "Ordered Table stock intersections." : "No ordered Table stock pair.")
        this.facingStatus.textContent =
          `Aperture Facing · ${width} · Pivot ${facing.facing.degrees}°. ${crossing} ${stock}`
      }
    }
    this.inscription.textContent = reading.material.inscription || ""
    this.inscription.hidden = !reading.material.inscription
    this.measurement = reading
    this.circuitReferences.hidden = !reading.local_opening
    this.sacralFiling.hidden = !reading.local_sacral
    this.sacralFiling.textContent = reading.local_sacral ?
      `Lower ZERO · ${reading.local_sacral.file.id} · saved revision ${reading.local_sacral.saved_revision}` : ""
    this.drawMeasures()
    this.drawNeedle()
    this.drawWorkshop()
    this.drawString()
  }

  showZeroes() {
    if (this.bodyLayer) {
      this.bodyLayer.removeFromParent()
      discard(this.bodyLayer)
      this.bodyLayer = null
    }
    if (this.zeroLayer) {
      this.zeroLayer.removeFromParent()
      discard(this.zeroLayer)
      this.zeroLayer = null
    }
    if (!this.zeros.open || !this.zeroReading) {
      if (this.token) this.appliance.invalidate()
      return
    }
    const {lower, upper, paired_extent: pair} = this.zeroReading
    const {left_hip, right_hip, sacral} = lower.bodily
    const layer = this.zeroLayer = new Group()
    layer.add(stroke([left_hip, right_hip, sacral], 0xf8c180, {closed: true}))
    layer.add(stroke(lower.through_sacral, 0xf8c180, {dashed: true}))
    layer.add(marker(lower.native_mouth, 0xf8c180, 0.035))
    layer.add(stroke(upper.pretend.reference, 0xa6caff, {dashed: true}))
    layer.add(marker(upper.native_eye, 0xa6caff, 0.035))
    layer.add(stroke(pair.stations.map(station => station.ray_target), 0xa6caff))
    layer.add(stroke(pair.stations.map(station => station.offset_target), 0x8ee5d2, {dashed: true}))
    if (this.appointedBody) {
      const {body, glass, letter} = this.appointedBody
      const bodyLayer = this.bodyLayer = new Group()
      bodyLayer.add(stroke(glass.issuing_ray, 0xe9a8f4, {dashed: true}))
      bodyLayer.add(marker(letter.stock_corner, 0xe9a8f4, 0.035))
      if (this.seatPan) {
        const {closed_stock: closed, detached_relief: detached} = this.seatPan
        bodyLayer.add(stroke(closed.face, 0xf58f7d, {closed: true}))
        bodyLayer.add(stroke(detached.aperture, 0xf2cc85, {closed: true, dashed: true}))
        this.panReading.textContent = `Seat Pan · Station 24 intentional refusal ${closed.refusal.margin.toFixed(2)}. ` +
          `Detached relief margin ${detached.margin.toFixed(8)}. ${this.seatPan.conditional_opening}`
      }
      if (this.rayLine) {
        const {regarding, projectioning, closed_crossing_witness: witnessed} = this.rayLine
        for (const [ray, color] of [[regarding, 0xa6caff], [projectioning, 0x8ee5d2]]) {
          if (ray.hit) bodyLayer.add(stroke([ray.origin, ray.hit.point], color, {dashed: !ray.hit.inside}))
        }
        this.rayLineReading.textContent = witnessed ?
          "Regarding stands UP. Projectioning stands THROUGH as the Line. The independent Light intentionally misses the finite closed Crossing." :
          "Recover the separate signed Regarding and Projectioning witnesses for this Crossing."
      }
      this.group.add(bodyLayer)
      const gap = Math.hypot(...glass.issuing_residual).toFixed(7)
      this.bodyOffset.textContent = `FROM TWO · seated Eye to issuing CENTER ${body.to_screen.eye.extent.toFixed(6)}. ` +
        `Lower-left Letter √2 in its unit chart, ${letter.stock.extent.toFixed(1)} on the stock Monitor. ` +
        `Historical issuing Ray offset at Glass ${gap}.`
    }
    this.group.add(layer)
    this.appliance.invalidate()
    const folder = lower.groundward_folder?.label
    this.zeroLower.textContent = ["Lower ZERO · Voicing Boxing TOWARD", lower.office, folder].filter(Boolean).join(" · ")
    this.zeroLower.dataset.nativeOrigin = JSON.stringify(lower.native_mouth)
    this.zeroExtent.textContent =
      `${pair.stations.length} source stations · paired offset advances at the same measured rate · mounted Lanterning held.`
    const support = this.workshopFitment?.active_fitment?.conjoint_investigation?.support
    if (support) this.zeroSupport.textContent =
      `Groundward through sacral toward Cushion · prepared projected-triangle trial ${support.support_minimum.toFixed(6)} · occupied contact and support remain to be qualified.`
    if (this.originReading) {
      const {source, signed, offsets, native_delta: delta, native_elevation: elevation} = this.originReading
      const {prepared, appointed_seventh: resolutioned, sixth} = this.zeroReading.signed_resolution
      this.opticalOrigins.textContent =
        `${source} · Eye ${signed.eye.join(", ")} · Projectioning ${signed.projectioning.join(", ")} · WEDGING ${signed.center.join(", ")}. ` +
        `Shared offset ${offsets.eye.toFixed(2)} / ${offsets.projectioning.toFixed(2)}. Native separation ${delta[1]} UP and ${delta[2]} forward at ${elevation.toFixed(0)}°. ` +
        `${prepared}° PRETEND · ${resolutioned}° Resolutioned SEVENTH · ${sixth}. The signed RE-STEPPING transfer remains for Qualificationing.`
    }
    this.updateZeroRegarding()
  }

  updateZeroRegarding() {
    if (!this.panel.open || !this.zeros.open || !this.zeroReading) return
    const {yaw, elevation} = this.appliance.model.view
    const pose = JSON.stringify([yaw, elevation])
    if (this.zeroUpper.dataset.pose === pose) return
    this.zeroUpper.dataset.pose = pose
    const degrees = value => (value * 180 / Math.PI).toFixed(1)
    this.zeroUpper.textContent =
      `Upper ZERO · Regarding TOWARD Standing · PIVOT ${degrees(yaw)}° / ${degrees(elevation)}° · 45° PRETENDING reference.`
  }

  drawMeasures() {
    this.measures.textContent = this.measures.parentElement.open && this.measurement ?
      JSON.stringify(this.measurement, null, 2) : ""
  }

  releaseStory(focus = true) {
    if (!this.storyEntry) return
    const {view, button, layer} = this.storyEntry
    layer.removeFromParent()
    discard(layer)
    this.storyEntry = null
    this.appliance.model.view = view
    this.storyStatus.textContent = ""
    if (focus) button.focus({preventScroll:true})
    this.appliance.invalidate()
  }

  story(button) {
    const action = button.dataset.story
    if (action === "release") return this.releaseStory()
    const app = this.appliance
    const frame = this.stringReading?.acquired_frame
    const identity = this.stringReading?.material_identity
    const held = this.storyEntry
    const refuse = reason => { this.storyStatus.textContent = reason }
    if (!this.token || this.request || !this.stringPanel.open || this.bound !== app.context ||
        this.entry?.source !== sourceKey(app.context) || this.indexEntry || this.cageEntry || this.toyEntry ||
        !frame || frame.chart !== this.chart || frame.inverse_error > 1e-9 ||
        frame.turn !== identity?.turn || frame.term !== identity?.revision ||
        frame.material !== identity?.material || frame.registration.roadRegistration !== identity.road)
      return refuse("Recover an acquired String and its signed Pocketing frame in this view.")
    if (held && (held.frame !== frame || !sameView(app.model.view,held.last)))
      return refuse("The entered view changed. Release before recalling this String.")
    if (action === "point") {
      if (held) return refuse("Release the present election first.")
      const layer = new Group()
      layer.add(stroke(frame.native.corners,0x9af4d8,{closed:true}))
      for (const path of frame.native.paths)
        layer.add(stroke(path,0xf9c97d,{closed:path.length > 2}))
      this.group.add(layer)
      this.storyEntry = {button, layer, frame, view:copyView(app.model.view), last:copyView(app.model.view)}
      this.storyStatus.textContent = "TURN " + frame.turn + " · acquired Pocketing and leading Cage · " +
        frame.chart + " (" + frame.center.join(", ") + "). The curved COB purchase remains unappointed."
    } else if (!held) return refuse("Point to the retained Pocketing before drawing its flat presentation.")
    else if (action === "flat") {
      const {center,normal} = frame.native
      const eye = new Vector3(...center).addScaledVector(new Vector3(...normal),held.view.range)
      app.viewFrom(eye.toArray(),center)
      held.last = copyView(app.model.view)
      this.storyStatus.textContent = "Flat Regarding · TURN " + frame.turn +
        ". Original String held. Telescoping, attenuation and bodily purchase await qualification."
    } else if (action === "withdraw") {
      app.model.view = copyView(held.view)
      held.last = copyView(held.view)
      this.storyStatus.textContent = "Withdrawn. Recall this TURN or release the held frame."
    }
    app.invalidate()
  }

  drawString() {
    if (!this.stringPanel.open) this.releaseStory(false)
    if (this.stringLayer) {
      this.stringLayer.removeFromParent()
      discard(this.stringLayer)
      this.stringLayer = null
    }

    const reading = this.stringReading
    if (!this.stringPanel.open || !reading) return

    const layer = this.stringLayer = new Group()
    const {here, points, pointing, road, tail} = reading.geometry
    layer.add(stroke(here, 0x8ee5d2, {closed: true}))
    for (const point of points) layer.add(marker(point, 0x8ee5d2, 0.045))
    layer.add(stroke(tail, 0xa6a3d6))
    if (pointing) {
      layer.add(stroke(pointing, 0xffd18b))
      layer.add(stroke(road, 0xf6a875))
    }
    this.group.add(layer)
    this.stringStatus.textContent = reading.draw_toward ?
      "POINTING OUT toward ZERO and DRAWING TOWARD through the entered String." :
      "ZERO and reliable HERE stand ready. DRAWING TOWARD requires the entered signed String."
    const {authored_fashioning: fashioned, acquired_pinning: acquired, slate} = reading
    const authored = fashioned
      ? `Authored ${fashioned.file.label} · revision ${fashioned.authored_revision} · Pocketing ${fashioned.pocketing} at ${fashioned.address.join(", ")}. ` +
        `Crossing target ${fashioned.crossing_target.join(", ")} · ${fashioned.directed_election ? "directed prospect elected" : "directed prospect awaiting election"}. ` +
        "The COB stands at the tip of the through-Fashioning toward the Pocketing. LOCK, deliberate Confirmationing and acquisition retain their own phases. " +
        `Originating PINNING ${fashioned.originating_pinning.map(point => point.join(", ")).join(" → ")}.`
      : "Fashioning through the Pointingable Thing requires the authorized authored File and its particular Pocketing."
    const pinning = acquired
      ? `Acquired PINNING ${acquired.join(", ")} through the recorded material TURN.`
      : `The prepared Tail stands at ${reading.interim_interim_tail.center.join(", ")}. Actual PINNING remains HELD.`
    this.fashioningReading.textContent = `Slate ${slate.join(", ")}. ${authored} ${pinning}`
    const pointer = reading.pointer
    this.stringPointer.hidden = !pointer
    this.stringPointer.textContent = pointer ? `${reading.entered_file.label} · ${pointer.text}` : ""
    this.appliance.invalidate()
  }

  inspectSupport(index) {
    const section = this.supports?.[index]
    const status = this.supportStatus
    if (!section || !this.token || this.request || !this.needlePanel.open ||
        this.entry?.source !== sourceKey(this.appliance.context) ||
        this.supportChart !== this.chart || this.bound !== this.appliance.context) {
      status.textContent = "Recover the current signed NINTH before reading this support."
      return false
    }
    const [pittons, cushion] = section.faces
    const signed = this.workshopFitment.active_fitment.conjoint_investigation.support.projected_support
    if (JSON.stringify(pittons.signed) !== JSON.stringify(signed) ||
        section.faces.some(face => face.inverse_error > 1e-9) || section.axis_error > 1e-9) {
      status.textContent = "The ordered support or signed inverse changed. Recover the registered face."
      return false
    }
    const clearances = face => face.edges.map(edge => edge.clearance.toFixed(7)).join(" · ")
    status.textContent = `${section.name} · chart ${this.chart}. Cushion ${cushion.contains ? "clears" : "misses"}. ` +
      `Left hip → right hip → sacral → left hip · section clearances ${clearances(pittons)}. ` +
      (section.contained ? "Section contained. " : "Section extends beyond support. ") +
      "A mounted purchase requires an appointed bearing patch and stock. No load applied."
    this.supportButtons.forEach((button, i) => button.setAttribute("aria-pressed", String(i === index)))
    this.supportLines.forEach((line, i) => line.material.color.setHex(i === index ? 0xffde78 : 0x9ea3b7))
    this.appliance.invalidate()
    return true
  }

  pickSupport(ray, solids) {
    if (!this.supportMesh || !this.needlePanel.open || !this.group.parent) return false
    const [hit] = ray.intersectObject(this.supportMesh, false)
    if (!hit || ray.intersectObjects(solids, false).some(other =>
      other.object.parent.visible && other.distance < hit.distance - 1e-6)) return false
    if (!this.inspectSupport(2)) return false
    this.supportButtons[2].focus({preventScroll:true})
    return true
  }

  clearSupport() {
    this.supportMesh = this.supports = this.supportChart = this.supportLines = null
    this.supportStatus.textContent = ""
    this.supportButtons.forEach(button => button.setAttribute("aria-pressed","false"))
  }

  drawSupport(layer, fit) {
    this.supports = fit.support_sections
    this.supportChart = this.chart
    const [triangle, cushion] = this.supports[2].faces
    const geometry = new BufferGeometry().setFromPoints(triangle.native.map(p => new Vector3(...p)))
    this.supportMesh = new Mesh(geometry, new MeshBasicMaterial({
      color: 0x66cfc3, transparent: true, opacity: .28, depthWrite: false, side: DoubleSide
    }))
    layer.add(this.supportMesh, stroke(triangle.native, 0x66cfc3, {closed:true}),
      stroke(cushion.native, 0x9dbad6, {closed:true}))
    this.supportLines = this.supports.map(section => stroke(section.shaft, 0x9ea3b7, {dashed:true}))
    layer.add(...this.supportLines)
  }

  closePurchase(focus = true) {
    const held = this.purchaseEntry
    if (held) {
      held.layer.removeFromParent()
      discard(held.layer)
      if (focus) held.button.focus({preventScroll:true})
      this.purchaseEntry = null
      this.appliance.invalidate()
    }
    this.purchaseStatus.textContent = ""
  }

  purchase(button) {
    const action = button.dataset.purchase
    if (action === "return") return this.closePurchase()
    const app = this.appliance
    const data = this.workshopFitment?.purchasing
    const held = this.purchaseEntry
    const refuse = reason => { this.purchaseStatus.textContent = reason; return false }
    if (!this.token || this.request || this.bound !== app.context || !this.needlePanel.open ||
        this.entry?.source !== sourceKey(app.context) || data?.chart !== this.chart ||
        (held && (held.data !== data || held.token !== this.token)))
      return refuse("Recover the signed NINTH and receiver before comparing FIVE.")
    const {plan, course, reservations, pivots, footing} = data
    const support = this.workshopFitment.active_fitment.support_phases
    if (support.chart !== this.chart || support.inverse > 1e-9 ||
        support.phases[0]?.phase !== "over" || support.phases[1]?.phase !== "around" ||
        footing.stations.some(row => row.error > 1e-9 || row.inverse > 1e-9))
      return refuse("Recover the original phase order and signed axle interval.")
    if (action === "around" && held?.action !== "up")
      return refuse("Turn the comparison Table UP first. The preceding phase stands.")
    if (!course.shared || course.hands <= 0 || course.max_inverse > 1e-9 ||
        course.sections.some(s => s.hand <= 0 || s.inverse > 1e-9 || s.half_error > 1e-9))
      return refuse("Recover the original ordered socket and signed section before continuing.")
    this.closePurchase(false)
    const layer = new Group()
    this.purchaseEntry = {action, data, token:this.token, layer, button:held?.button || button}
    this.needleLayer.add(layer)
    const draw = (path, color = 0xf1c382, closed = false) =>
      layer.add(stroke(path, color, {closed,dashed:!closed}))
    const number = n => Number(n.toFixed(9))
    const xyz = v => v.map(number).join(" / ")
    let text
    if (action === "plan") {
      const [start,corner,flap] = plan.native
      draw([start,corner])
      draw([start,flap],0xef9e89)
      draw(footing.native,0x90e1d3)
      draw(footing.stations.map(row => row.native))
      draw(footing.stations.map(row => row.axle),0xa3dcff)
      text = "Needle → Cushion " + xyz(plan.gap) + " · " + number(plan.norm) +
        " at " + number(plan.degrees) + "° about native +Y. Recalled sweep remains unappointed. " +
        "Groundward extension past sacral " + number(plan.extension) + " · t " + number(plan.parameter) +
        ". Valve offset " + xyz(plan.valve) + ". Footing " + number(footing.extent) +
        " · normalized diagonals " + xyz(plan.orthonormal) +
        ". /12 → axle " + footing.stations.map(row => xyz(row.signed_axle)).join(" → ") + "."
    } else if (action === "coil") {
      draw(course.centers)
      draw(course.platform,0x82ded6,true)
      for (const section of course.sections) draw(section.native,0x82ded6,true)
      draw(reservations.native,0x90b0ef)
      text = course.count + " sections · /12 margin " + number(course.platform_margin) +
        " · /48 shared socket. HERE .01 and OVER ACROSS .01 leave " + number(reservations.retained) +
        " of " + number(reservations.span) + ". Table half-thickness follows UP " + xyz(reservations.table_up) +
        ". Its ACROSS projection is zero. Tip placement unqualified. " +
        "Body control · Mixing halves " + xyz(course.reservation_control.mixing_halves) +
        " ACROSS, Table halves " + xyz(course.reservation_control.tail_halves) +
        ". Centered corner mismatch " + number(Math.max(...course.reservation_control.corner_errors)) + ". " +
        course.corner_pair.join(" → ") + " · least signed corner advance " + number(course.corner_minimum) + "."
    } else if (action === "up") {
      for (const path of pivots.table) draw(path)
      text = "Table UP " + pivots.table_degrees + "° · axis " + xyz(pivots.table_axis) +
        " · transported direction " + xyz(pivots.table_inherited) +
        ". Sacral distances to Bar and Table axes " + number(pivots.bar_gap) + " / " + number(pivots.support_gap) + "."
    } else {
      draw(pivots.table[1])
      const [,over,ordered,reverse] = pivots.native
      draw(over)
      draw(ordered,0x90e1d3)
      draw(reverse,0xef9e89)
      text = "Body comparison " + pivots.degrees.join("° → ") + "° · carried axis " + xyz(pivots.inherited) +
        ". Reversed order differs by " + number(pivots.order_gap) + ". " + pivots.limitation
    }
    if (action === "up" || action === "around") {
      const phase = support.phases[action === "up" ? 0 : 1]
      draw(phase.native,0x90e1d3,true)
      draw(phase.shaft,0xf5b996)
      text += " Sacral comparison · carried margins " + xyz(phase.carried) +
        ". Fixed vertical control " + xyz(phase.vertical_control) +
        ". Reprojection changes the support. Both carried phases refuse."
    }
    this.purchaseStatus.textContent = data.chart + " · " + text +
      " TWO toward THREE at the SEAM. THROUGH PITON FROM FOUR Wall toward FIVE Purchase. SEVEN Projectioning remains separate."
    app.invalidate()
    return true
  }

  drawNeedle() {
    this.closePurchase(false)
    this.clearSupport()
    if (this.needleLayer) {
      this.needleLayer.removeFromParent()
      discard(this.needleLayer)
      this.needleLayer = null
    }
    this.needleStations.replaceChildren()
    this.needleStatus.textContent = ""
    if (this.needlePanel.open && this.needleReading) {
      const {bar, medium, stations, shapes, prerequisite} = this.needleReading
      const ink = {needle: 0xf8c180, mixing: 0x8ee5d2, bar: 0xd6baff, flap: 0xeea1a1}
      const layer = this.needleLayer = new Group()
      for (const {points, office} of shapes)
        layer.add(stroke(points, ink[office], {closed: office === "flap"}))
      this.group.add(layer)
      this.needleStations.replaceChildren(...stations.map(station => {
        const row = document.createElement("li")
        row.textContent = station.office
        row.title = station.source
        return row
      }))
      const fit = this.workshopFitment
      const trials = fit?.active_fitment?.candidates || []
      if (trials.length) layer.add(stroke(trials[0].course.native_path.slice(1), 0xb5e2bb, {dashed:true}))
      if (fit?.active_fitment?.support_sections) this.drawSupport(layer, fit.active_fitment)
      const trialText = trials.map(trial => `${trial.name} ${trial.stock.length.toFixed(6)}.`).join(" ")
      const seat = fit ?
        ` ${fit.attachment}. Prepared Cushion miss ${fit.cushion.plan_separation.toFixed(6)}. ${trialText} ${fit.first_held}` : ""
      this.needleStatus.textContent = `${medium.appointments.join(" · ")}. ${bar.inscription}. ${prerequisite}${seat}`
    }
    if (this.token) this.appliance.invalidate()
  }

  drawWorkshop() {
    if (this.historyLayer) {
      this.historyLayer.removeFromParent()
      discard(this.historyLayer)
      this.historyLayer = null
    }
    this.historyStatus.textContent = ""
    if (this.history.open && this.workshop) {
      const {geometry, course, offset, passage} = this.workshop
      const layer = this.historyLayer = new Group()
      const ink = {course: 0xffae78, offset: 0xc7a9ff, projection: 0xf3d58b}
      for (const {points, kind, office} of geometry) {
        const color = ink[office] || 0xa1d7ef
        layer.add(kind === "point" ? marker(points[0], color, 0.028) :
          stroke(points, color, {dashed: true}))
      }
      this.group.add(layer)
      const [four, three] = offset.events
      this.historyStatus.textContent = [
        `FOUR ${four.parameter_degrees}° → THREE ${three.parameter_degrees}° · recurring FOUR HELD.`,
        `One Door · ${passage.quadranglementing.measured_count} measured boundary samples across both passes.`,
        course.loop_collision ? "Upper loop meets occupied departure stock." : ""
      ].join(" ")
    }
    if (this.token) this.appliance.invalidate()
  }

  controls() {
    const busy = !this.token || Boolean(this.request || this.resume)
    this.yawReset.disabled = this.yawPivots.disabled = busy
    for (const button of this.panel.querySelectorAll("[data-conjoint-action]")) {
      const action = button.dataset.conjointAction
      button.disabled = action === "return" ? !this.entry :
        Boolean(this.request || this.resume) || (action !== "elect" && (!this.token || action === this.chart))
      if (action === "elect") button.hidden = Boolean(this.token || this.request || this.resume)
    }
  }

  close(restoreFocus = false) {
    const focus = this.entry?.focus
    this.release()
    this.panel.open = false
    if (restoreFocus && focus?.isConnected) focus.focus({preventScroll: true})
  }

  release(notify = true, restore = true) {
    const {appliance} = this
    this.clearInspectionViews()
    this.storyEntry = null
    this.storyStatus.textContent = ""
    this.indexEntry = null
    this.indexStatus.textContent = ""
    this.cageEntry = null
    this.circuit.open = false
    this.clearCircuit()
    this.circuitReferences.hidden = true
    this.sacralFiling.hidden = true
    this.sacralFiling.textContent = ""
    this.localities.open = false
    this.clearLocalities()
    this.request = this.toyRequest = this.toyReading = this.toyEntry = this.toyToken = null
    if (this.toy) {
      this.toy.open = false
      this.toy.querySelector("[data-conjoint-toy-status]").textContent = ""
      for (const button of this.toy.querySelectorAll("[data-conjoint-toy-action]"))
        button.disabled = button.dataset.conjointToyAction !== "elect"
    }
    if (notify && this.token && this.bound === appliance.context) {
      appliance.sendPreference("at-rest-conjoint", {
        action: "return", token: this.token, source: this.bound.selected.source,
        revision: appliance.root.dataset.build
      }, () => {})
    }
    this.closePurchase(false)
    this.tupleship.clear(false)
    this.tupleship.panel.open = false
    this.group.removeFromParent()
    discard(this.group)
    this.geometry.clear()
    this.group.add(this.geometry, this.inscriptionsGeometry, this.tupleship.layer)
    this.inscriptionsOverlay.replaceChildren()
    this.inscriptionLabels = []
    this.geometryKey = this.inscriptionsKey = this.measurement = null
    this.showWall(null)
    this.references.clear()
    this.agentDrafts.replaceChildren()
    this.agentDrafts.hidden = true
    this.workshop = this.historyLayer = this.needleReading = this.needleLayer = null
    this.stringReading = this.stringLayer = this.zeroReading = this.zeroLayer = null
    this.appointedBody = this.bodyLayer = this.rayLine = this.seatPan = null
    this.zeros.open = false
    delete this.zeroUpper.dataset.pose
    delete this.zeroLower.dataset.nativeOrigin
    for (const output of [this.zeroLower,this.zeroUpper,this.zeroExtent,this.zeroSupport,this.bodyOffset,this.panReading,this.rayLineReading,this.opticalOrigins,this.fashioningReading]) output.textContent = ""
    this.stringPanel.open = false
    this.stringStatus.textContent = ""
    this.stringPointer.hidden = true
    this.stringPointer.textContent = ""
    this.clearSupport()
    this.needlePanel.open = false
    this.needleStations.replaceChildren()
    this.needleStatus.textContent = ""
    this.history.open = false
    this.historyStatus.textContent = ""
    if (restore && this.entry) appliance.model.view = this.entry.view
    appliance.invalidate()
    this.entry = this.resume = this.chart = this.token = this.bound = null
    delete this.panel.dataset.chart
    this.inscription.textContent = this.measures.textContent = this.status.textContent = ""
    if (this.facingStatus) {
      this.facingStatus.hidden = true
      this.facingStatus.textContent = ""
    }
    this.inscription.hidden = true
    this.filing?.replaceChildren()
    this.motorInterfaces?.replaceChildren()
    this.seamPlates?.replaceChildren()
    this.oagStudies?.replaceChildren()
    this.fifthStudies?.replaceChildren()
    this.axleStudies?.replaceChildren()
    this.computering.replaceChildren()
    this.offices.replaceChildren()
    this.held.replaceChildren()
    this.controls()
  }
}
