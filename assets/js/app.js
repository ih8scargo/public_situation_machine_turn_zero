// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/public_situation_machine_turn_zero"
import {FountainDisclosures} from "./workshop/fountain_disclosures"
import {ApplianceFashion} from "./workshop/appliance_fashion"
import {HumanMachine} from "./workshop/human_machine"
import {CivicGesture} from "./workshop/civic-gesture"
import {SeventhBar} from "./workshop/seventh-bar"
import {SeventhSounding} from "./workshop/seventh-sounding"
import {TablePlaneRegarding} from "./workshop/table-plane-regarding"
import {ReciprocalRegarding} from "./workshop/reciprocal-regarding"
import {DirectArrival} from "./workshop/direct-arrival"
import {ToyBoxOpening} from "./workshop/toy-box-opening"
import {EighteenthTheatre} from "./workshop/eighteenth-theatre"
import {FourteenthMachine} from "./workshop/fourteenth_machine"
import {MachineComposition, NinthConjoint} from "./workshop/machine_composition"
import {ClothespinToyBox} from "./workshop/clothespin-toy-box"
import {DioramaAtRest} from "./workshop/floatationing/diorama"
import {LayeringZero} from "./workshop/layering_zero"
import {CommonMaterial} from "./workshop/common_material"
import {PullingRing} from "./pulling_ring"
import {ComingAboardComposition, ComingAboardNativeReference} from "./workshop/coming_aboard_composition"
import {GalleryRegistration} from "./workshop/gallery_registration"
import {SnailWeave} from "./workshop/snail_weave"
import {SnailBody} from "./workshop/snail_body"
import {WedgingRoom} from "./workshop/wedging_room"
import {ApproachingRegarding} from "./workshop/inspection_hook"
import {WorkshopRenderer} from "./workshop/hook"
import topbar from "../vendor/topbar"
import {CrossingRehearsal} from "./crossing_rehearsal"
import {ElementaryOpening} from "./elementary_opening"

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
import {GroundwardReturn} from "./workshop/groundward-return"
import {OrdinaryFurnishing} from "./workshop/ordinary-furnishing"
import {FurnishingSurface} from "./workshop/furnishing-surface"
import {SheetAugmentation} from "./workshop/sheet-augmentation"

const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, GroundwardReturn, FurnishingSurface, OrdinaryFurnishing, SheetAugmentation, FountainDisclosures, ApplianceFashion, HumanMachine, FourteenthMachine, EighteenthTheatre, ToyBoxOpening, DirectArrival, CivicGesture, SeventhBar, SeventhSounding, TablePlaneRegarding, ReciprocalRegarding, MachineComposition, NinthConjoint, DioramaAtRest, ClothespinToyBox, LayeringZero, ElementaryOpening, CrossingRehearsal, WorkshopRenderer, ApproachingRegarding, WedgingRoom, SnailBody, SnailWeave, GalleryRegistration, CommonMaterial, PullingRing, ComingAboardComposition, ComingAboardNativeReference},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

