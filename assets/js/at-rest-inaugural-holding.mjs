const mounted = new WeakMap()

const number = n => Number(n.toFixed(9))
const point = p => p?.map(number).join(", ") ?? "NIL"

export function showInauguralHolding(host, packet, send) {
  if (!host || !packet) return
  let view = mounted.get(host)
  if (!view) {
    view = initialize(host)
    mounted.set(host, view)
  }
  view.update(packet, send)
}

function initialize(host) {
  const element = id => host.querySelector(`[data-inaugural-${id}]`)
  const purchase = element("purchase")
  const status = element("holding-status")
  const buttons = [...host.querySelectorAll("[data-inaugural-action]")]
  let packet
  let send
  let pending = false

  function act(operation, then) {
    if (pending || !packet.continuing) return
    pending = true
    send({operation, occasion: packet.occasion}, reply => {
      pending = false
      render()
      if (reply.refusal) status.textContent = reply.refusal
      else then?.()
    })
  }

  for (const button of buttons) {
    button.addEventListener("click", () => {
      act(button.dataset.inauguralAction, () => status.focus({preventScroll:true}))
    })
  }

  element("back").addEventListener("click", () => {
    const close = () => {
      purchase.open = false
      purchase.querySelector("summary").focus({preventScroll:true})
    }
    if (packet.continuing && ["held", "purchase"].includes(packet.hand.phase)) act("withhold", close)
    else close()
  })

  function render() {
    const {apparatus, registration, continuing, hand, phase} = packet
    const past = packet.occasion != null
    element("ready").textContent = phase === "rest"
      ? "AT REST · TURN ZERO. Both Pocket references stand ready through TURN TWO. Begin with FIRST TOUCH."
      : `TURN ${packet.turn} · ${past ? "Original FIRST TOUCH retained." : "No inaugural FIRST TOUCH receipt in this read."} ` +
        (continuing ? "Globular COB available for PRETEND Holding." : "Continuing Purchase unavailable.")
    if (registration) {
      const [seat, bar] = registration.pair
      element("seat").textContent = `Seat registration · FIRST TOUCH ${registration.occasion} · seated point (${point(seat.seat.A)}).`
      element("bar").textContent = `Regarding Bar reference · same FIRST TOUCH ${registration.occasion} · appointed I at TWO (${point(bar.two.A)}). Authored I and fitted attachment NIL.`
    } else {
      element("seat").textContent = past ? "Seat · earlier FIRST TOUCH receipt retained." : "Seat · ready for FIRST TOUCH."
      element("bar").textContent = past ? "Bar at TWO · earlier receipt has no paired registration." : "Regarding Bar at TWO · prepared for FIRST TOUCH."
    }
    const screen = registration?.screen
    element("offset").textContent = screen?.presentedPoint
      ? `Signed Screen presentation A (${point(screen.presentedPoint.A)}) · B (${point(screen.presentedPoint.B)}) · Eye-to-point offset (${point(screen.eyeTowardPresentedPoint.A)}). Physical Finger NIL.`
      : "Measured Screen offset NIL. The fixed Eye-to-Monitor center reference remains available."
    element("body").textContent = `Prepared XT Hip → Sacral → YT Hip triangle A ${apparatus.triangle.map(m => `(${point(m.A)})`).join(" → ")}. Seat-back appointed offset ${apparatus.seat_back_appointed_offset} EX-TENT. Actual common fitted contact NIL.`
    element("glass").textContent = `Native NEAR/REAR Glass z ${point(apparatus.pane_depths)} · stock ${number(apparatus.stock)}. Screen-normal .009 trial (${point(apparatus.screen_trial.A)}) ${apparatus.in_monitor ? "falls inside modeled Monitor stock" : "lies outside modeled Monitor stock"}. Appointed Groundward Folder origin and native pixel convention for ${apparatus.pixel_addresses.join(" → ")} remain open.`
    element("measures").textContent = `ONE UP OVER ${apparatus.one_up_over}. Deterministic ONE ${apparatus.deterministic_one.toFixed(15)} with complement ${apparatus.complementary_one.toFixed(15)}. The two 45° Purchase joins remain held.`
    element("pocket-one").textContent = `TURN ONE · prepared opening ${packet.prospective_pockets[0]?.key ?? "NIL"}. ${packet.receipt_one ? "The locative FIRST is recorded." : "Human election of the opening and qualifying Stringing remain ahead."}`
    element("pocket-two").textContent = `TURN TWO · succeeding source ${packet.prospective_pockets[1]?.key ?? "NIL"} is already filed. ${packet.receipt_two ? "The locative SECOND is recorded." : "The preceding furnishing and separate eligible succession are required."}`
    const states = {
      idle: "Idle. A prepared mark is available for Regarding.",
      held: "Globular COB held in PRETEND.",
      purchase: "Prepared Purchase selected for Regarding.",
      released: "Preview released. The original FIRST TOUCH remains available.",
      withheld: "Preview withheld at the original Holding."
    }
    status.textContent = states[hand.phase] + (hand.choice ? ` Independent SQUEEZE ${hand.choice === "here" ? "TOWARD HERE" : "OVER ACROSS"} selected. Issuing remains held.` : "")
    element("mark").textContent = `Prepared COB mark (${point(packet.mark.tip)}) · signed existing pointer mark (${point(packet.actual_mark)}) · installed Purchase and actual Issuing NIL.`
    const enabled = {
      hold: ["idle", "released", "withheld"].includes(hand.phase),
      purchase: hand.phase === "held",
      "squeeze-here": ["held", "purchase"].includes(hand.phase),
      "squeeze-across": ["held", "purchase"].includes(hand.phase),
      release: ["held", "purchase"].includes(hand.phase),
      withhold: hand.phase !== "idle"
    }
    for (const control of buttons) control.disabled = !continuing || pending || !enabled[control.dataset.inauguralAction]
  }

  return {update(data, writer) {
    packet = data
    send = writer
    render()
  }}
}
