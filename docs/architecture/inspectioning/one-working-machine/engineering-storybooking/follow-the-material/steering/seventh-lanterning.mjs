import registry from "../../../../../../../priv/floatationing/lanterning.json" with {type:"json"}
import {lanterningAppointment} from "../../../../../../../assets/js/workshop/floatationing/lanterning.js"

export function installLanterning({node, read, apply}) {
  const button = document.createElement("button")
  button.id = "seventh-lanterning-open"
  button.type = "button"
  button.setAttribute("aria-controls", "seventh-lanterning-choices")
  button.setAttribute("aria-expanded", "false")

  const choices = document.createElement("div")
  choices.id = "seventh-lanterning-choices"
  choices.hidden = true
  choices.className = "ordinary-qualification"
  choices.setAttribute("role", "group")
  choices.setAttribute("aria-label", "RE-Appoint Lanterning FROM HERE")

  const output = document.createElement("output")
  output.id = "seventh-footholding"
  output.setAttribute("aria-live", "polite")
  const buttons = Object.values(registry.options).map(appointment => {
    const choice = document.createElement("button")
    choice.id = "seventh-lanterning-" + appointment.count
    choice.type = "button"
    choice.textContent = appointment.label
    choice.addEventListener("click", () => {
      const state = read()
      const next = lanterningAppointment(registry,appointment.count)
      if (!next || next.count === state.embodied.seventhLanterning) return
      apply({...state,embodied:{...state.embodied,seventhLanterning:next.count}})
    })
    choices.append(choice)
    return [appointment.count,choice]
  })
  node.replaceChildren(button,choices,output)

  button.addEventListener("click", () => {
    choices.hidden = !choices.hidden
    button.setAttribute("aria-expanded", String(!choices.hidden))
  })

  return {paint(state,visible) {
    node.hidden = !visible
    if (!visible) return
    const appointment = lanterningAppointment(registry,state.embodied.seventhLanterning)
      ?? lanterningAppointment(registry,registry.inaugural)
    button.textContent = "Lanterning · " + appointment.label
    output.textContent = [appointment.inscription,appointment.shoe].filter(Boolean).join(" ")
    node.dataset.appointment = registry.id
    node.dataset.count = String(appointment.count)
    node.dataset.footingLights = String(registry.footingLights)
    for (const [count,choice] of buttons) choice.setAttribute("aria-pressed", String(count === appointment.count))
  }}
}
