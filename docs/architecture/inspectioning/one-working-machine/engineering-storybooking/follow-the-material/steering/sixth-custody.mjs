const route = "/sixth-custody"
const schema = "sixth-ordinary-standing/1"

function checkpoint(state, owner) {
  const {last, operation} = state.computing
  if (operation || state.held || last?.status !== "secured-pretend" || !last.ordinarySeal) {
    throw new Error("Only a confirmed particular Standing can enter Tuple Ship custody.")
  }
  return {schema, owner, state}
}

export function installSixthCustody({apply, read}) {
  const enabled = new URLSearchParams(location.search).has("sixth-custody")
  let authorization, identity, version
  const api = {
    enabled,
    get covered() { return Boolean(identity) },
    async commit(next) {
      if (!identity) throw new Error("Buckle through your own Tuple Ship before securing the TERM.")
      status.textContent = "Retaining the confirmed Standing through your Tuple Ship."
      try {
        const {version: retained} = await request(authorization, {
          method: "PUT",
          headers: {"Content-Type": "application/json"},
          body: JSON.stringify({identity, base: version, standing: checkpoint(next, identity)}),
        })
        version = retained
        status.textContent = "Confirmed Standing retained through your own Tuple Ship."
      } catch (error) {
        status.textContent = error.message
        throw error
      }
    },
  }
  if (!enabled) return api

  const section = document.createElement("section")
  section.id = "sixth-custody"
  section.setAttribute("aria-label", "Your own Tuple Ship")
  section.innerHTML = `
    <details id="sixth-tuple-ship">
      <summary>Your own Tuple Ship · BUCKLING and RE-BUCKLING</summary>
      <form id="sixth-buckling" autocomplete="off">
        <fieldset class="controls">
          <legend>Return through your own Parkinging Stand</legend>
          <label>Parkinging Stand <input id="sixth-parkinging-stand" type="text" inputmode="numeric" pattern="[0-9]{12}" maxlength="12" required></label>
          <label>BUCKLING key <input id="sixth-buckle-key" type="password" required></label>
          <button id="sixth-rebuckle" type="submit">BUCKLE or RE-BUCKLE</button>
        </fieldset>
      </form>
    </details>
    <output id="sixth-custody-status" role="status"></output>`
  document.getElementById("diorama").before(section)
  const details = section.querySelector("#sixth-tuple-ship")
  const form = section.querySelector("#sixth-buckling")
  const stand = section.querySelector("#sixth-parkinging-stand")
  const key = section.querySelector("#sixth-buckle-key")
  const button = section.querySelector("#sixth-rebuckle")
  const status = section.querySelector("#sixth-custody-status")
  const unboundMaterial = () => Object.keys(read().towardStanding).length > 0
  form.onsubmit = async event => {
    event.preventDefault()
    if (identity || button.disabled) return
    if (unboundMaterial()) {
      status.textContent = "Begin a fresh opening to return through your own Tuple Ship. This opening has unbound material."
      return
    }
    button.disabled = true
    try {
      const credential = "Basic " + btoa(stand.value + ":" + key.value)
      const own = await request(credential)
      if (unboundMaterial()) throw new Error("Begin a fresh opening to RE-BUCKLE. This opening has unbound material.")
      if (own.standing) {
        if (own.standing.schema !== schema) throw new Error("The retained Standing requires its appointed Machine.")
        checkpoint(own.standing.state, own.identity)
        apply(own.standing.state)
      }
      authorization = credential
      identity = own.identity
      version = own.version
      form.reset()
      details.hidden = true
      status.textContent = own.standing ? "RE-BUCKLED through your own Tuple Ship. The confirmed Standing remains."
        : "BUCKLED through your own Tuple Ship. Ready for your first confirmed Standing."
    } catch (error) {
      status.textContent = error.message
    } finally {
      key.value = ""
      button.disabled = false
    }
  }
  return api
}

async function request(authorization, options = {}) {
  const response = await fetch(route, {...options, cache: "no-store", credentials: "omit",
    headers: {...options.headers, Authorization: authorization}})
  if (response.status === 403) throw new Error("BUCKLING refused. Furnish your own Parkinging Stand and key.")
  if (response.status === 409) throw new Error("The Tuple Ship already retains a different Standing. RE-BUCKLE in a fresh opening.")
  if (!response.ok) throw new Error("Tuple Ship custody could not confirm this Standing.")
  return response.json()
}
