# EARLINE · Responsive 4402 and String legibility, interim

December 12, 2026 · Independent read-only Inspectioning. [Exact Human charge][charge] · [Restored Gate declaration](../../constitutional-invariants/rounds/earline-responsive-4402/entry.json)

I reproduced the reported String entry contrast failure on exact 4402 `4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd` and the available 4401 comparison. CSS gives the field dark ink from the parchment panel while the shared input surface follows the selected theme. In dark and system-dark, the text and caret measure **1.05:1**. Light and system-light measure **13.38:1**. The field is **12 px** in all cases. A style applied only in the browser session gave the actual typed String a **13.44:1** ratio at **16 px**, including an explicit caret, outline and selection palette. [4402 dark field](portrait-system-dark.png) · [4402 light field](portrait-system-light.png) · [Isolated palette replay](portrait-palette-preview.png)

## First connected draw

Measure from navigation start to the first visible renderer draw with current LiveView context. Chromium 156 with SwiftShader on the local host. Each median is from three new browser contexts and three successive reloads per viewport, with no writes and no authenticated Holding.

| Exact build | Desktop cold / warm | Portrait cold / warm | Landscape cold / warm |
| --- | ---: | ---: | ---: |
| **4402** | 1,242 / 957 ms | 1,208 / 926 ms | 1,207 / 917 ms |
| **4401** | 1,248 / 954 ms | 1,223 / 929 ms | 1,214 / 930 ms |

On 4402 the cold app bundle weighs **18,074,254 bytes** on the actual uncompressed response. CSS adds **663,686 bytes**. Warm requests observed revalidation without retransmitting those bodies. Cold portrait long-task totals were around **272 ms**. The server reports roughly **0.30–0.32 s** in the scene/shell/stage preparation that precedes its context and JSON work. The first LiveView join carries **155,624 serialized bytes**. One later context reply carries **563 bytes**. The ordinary DOM already contains **289 buttons** and **20 disclosures**. The landscape editor button begins **56 px below** the viewport.

The first connected draw measures technical readiness. Human time to reach the correct local editor, recognize the Door/Pocketing course, or establish an authorized material record is a separate measure. The 12-frame navigation probe used no LiveView events and retained the same renderer and scene. In this bounded run, fresh local typed text survived one intentional reconnect per viewport. [Measured browser data](browser.json) · [Reproduction](browser.mjs) · [Current ordinary HEEx][heex]

The persistent entrance remains [4402 AT REST](http://127.0.0.1:4402/machine/at-rest). This inspection used disposable browser contexts. Its browser-only palette is a measured recommendation. Native work, actual occupied fitments, Human Furnishing and consequential release retain their own scope.

[charge]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/5d91e52862f0b0acbfad2d5057a91222d78f9404/docs/correspondencing/earline-operative-en-voluming-geometric-families.md
[heex]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd/lib/public_situation_machine_turn_zero_web/live/at_rest_live_ordinary.html.heex
