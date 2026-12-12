# EARLINE · Copper Tunnel, Groundward and responsive 4402

December 12, 2026 · Independent Inspectioning and Recommendationing TOWARD Bill Green the Sixteenth.

The one ordinary entrance is [4402 AT REST](http://127.0.0.1:4402/machine/at-rest). It returned HTTP 200 on the persistent service and reported executable `4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd` and geometry `b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741`. `/machine` redirects to it. 4401 `ed022d8fb2aca38362112f00965df7c17d71f17c` served only as the inherited local comparison. The active service, existing Holding and Groundward Cabinet were preserved. The contrast change ran inside a disposable browser page. The EN-VOLUMING witness renders in an isolated Elixir process. [Human charge][charge] · [Gobbs’s exact implementation and basis][baseline]

## Findings for the next Constructioning

1. **Correct the String field and its approach.** In dark and system-dark the actual typed text and caret measured **1.05:1**. In both light modes they measured **13.38:1**. The isolated style reached **13.44:1** with a 16 px field. The landscape Edit String trigger starts **56 CSS px below the first viewport**. Put the ordinary field’s existing entry beside the canvas and preserve keyboard focus, an unobstructed CENTER and explicit saves. [Interim and images](interim.md) · [Scoped style and acceptance](architecture.md#1-first-appointment--a-legible-centered-machine)
2. **Reduce the cold asset and repeated native computation.** First operable CENTER on the local host took **1.21–1.24 s cold** and **.92–.96 s warm** across desktop, portrait and landscape. The uncompressed ordinary JavaScript response was **18.1 MB**, of which **16.1 MB** was inline source mapping. Native scene construction took **233 ms** and shell construction **74 ms** in isolated median reads. These are separate roots with overlapping costs at startup. Profile the equivalent compressed built asset and reuse/demand-load verified immutable native work before changing any authorized state. [Browser results](browser.json) · [Native results](native.json) · [HEEx and ownership plan](architecture.md)
3. **Bring the first Pocketing and pivot into the ordinary view.** The fresh read-only rehearsal reached first Pocketing in **31–32 ms** after electing the surveyed Door, and pivoted in **17–18 ms**. At the next surveyed Door, ROOMING/02, the current rehearsal explicitly refuses because it has no signed Pocketing. The short SWIRL refused, canceled touch held Seated, and the authorized rehearsal LOCK and reset recovered fresh Standing. The browser separately replayed the exact A/B view and Home return. Gesture and desktop/mobile checks below distinguish what was performed from what is still missing. [Rehearsal](interaction.json) · [Cutover recommendation](architecture.md#4-retread-the-same-entrance)
4. **Expose the geometry by its source.** The inherited coil, Copper Tunnel relation, finite Crossing, FOUR roof adjacency and mounted NINTH are recoverable. The directed Copper/Groundward mount and clearance, the signed SIXTH/SEVENTH common point, complete sixteen-corner operational circuit and installed traversal from Seat ONE to Table THREE still require their own measurements. The graph and positive/adverse ray controls record the exact existing bounds. The proposed direct and projected NINTH views share one Consoling read with the relevant Needle and signed source. Added tilt, Bar, plane or TENTH extensions need their own affirmative registration. [Family and junction ledger](geometry.md) · [Isolated HEEx result](heex-witness.json)

## Reproduction and limits

- [Browser replay](browser.mjs) uses Chromium 156 and SwiftShader on a loopback Intel i7-14700F host. It sampled three fresh contexts and three cache-warm reloads per viewport and executable, 36 observations in all. It measured one editor/open/actual typing/Return/reconnect sequence per viewport. The 12-frame keyboard replay preserved the renderer and scene with zero LiveView events. The browser measured DOM, task duration, renderer resources and serialized message bytes. GPU memory bytes, physical devices, actual touch-keyboard behavior, and WAN timing remain open.
- [Gesture replay](interaction.mjs) exercises a mouse and CDP touch path with socket-local rehearsal events, keyboard Door selection/pivot, prospective LOCK and reset. In separate instrumentation it elected the EIGHT source by native hit test and set its local fixture Sign closed. Trusted mouse/CDP long press opened its Consoling preference in **475–478 ms** inclusive of the 450 ms delay. Its attempted arrangement write was intercepted before sending. The actual persistent preference, positive second Pocketing and occupied material passage remain untested.
- [Native replay](native.exs) and [HEEx replay](heex-witness.exs) use compiled 4402 modules. Run from a checkout of this report, pointing `earline_runtime` at an exact 4402 checkout with compiled dev dependencies. These commands start disposable browsers or Elixir processes against the named exact files, using the already running local listeners.

```bash
report=docs/architecture/inspectioning/earline-responsive-4402
out=$(mktemp -d)
node "$report/browser.mjs" "$out"
node "$report/interaction.mjs" "$out/interaction.json"
earline_ebins=()
for directory in "$earline_runtime"/_build/dev/lib/*/ebin; do
  earline_ebins+=(-pa "$directory")
done
ERL_FLAGS='+S 6:6' elixir "${earline_ebins[@]}" "$report/native.exs" >"$out/native.json"
ERL_FLAGS='+S 6:6' elixir "${earline_ebins[@]}" "$report/heex-witness.exs" >"$out/heex-witness.json"
curl -fsS http://127.0.0.1:4402/assets/js/app.js -o "$out/app.js"
python3 -c 'import pathlib,sys; b=pathlib.Path(sys.argv[1]).read_bytes(); i=b.index(b"//# sourceMappingURL=data:"); print(len(b),i,len(b)-i)' "$out/app.js"
```

Set `STEERING_PLAYWRIGHT` to the installed Playwright ESM entry when it is outside Node’s lookup path, and `STEERING_CHROMIUM` for a specific installed Chromium binary. The performance harness expects the pinned 4401 comparator as well as 4402. Select the 4402-only gesture harness for the persistent route alone. Numerical timings vary by host and build profile.

## Constitutional Verification

The pre-Inspectioning declaration verified the actual restored register `constitutional-invariants/2026-12-12.1`, blob `fdd906f1a20ed1e527e398b93149864167841756`. It preserves 145 inherited CI records and 14 adopted offices, accounts for 86 affected identities, and closes over 137 total dependencies. The [pre-entry declaration](../../constitutional-invariants/rounds/earline-responsive-4402/entry.json) and [after-Inspectioning receipt](../../constitutional-invariants/rounds/earline-responsive-4402/return.json) use the existing Gate. All eleven WATCH and the E01–E16 findings retain their published authority. The new adverse observations stay with their evidence; they do not modify the register. [WATCH][watch] · [E01–E16][findings]

Isolated `mix precommit` completed with **545 ExUnit tests, zero failures, one skip**. The old hosted push at the exact served executable shows a Git-range verification failure, with downstream witness jobs skipped, before the later Gate restoration. It provides no hosted release acceptance. The restored Gate was checked locally against this round’s declared ancestry and receipt. Human Furnishing remains suspended and ordinary cutover and consequential material passage remain held. [Hosted exact executable run][hosted] · [Gate restoration][gate]

[charge]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/5d91e52862f0b0acbfad2d5057a91222d78f9404/docs/correspondencing/earline-operative-en-voluming-geometric-families.md
[baseline]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/176b281ee3eb222eed546d0c373b59bb81d78642/docs/engineering/hardening-appliance-hallway/gobbs-two-zero-localities/README.md
[watch]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/98b8c9d00915d011e2631072d39f18b2104673a8/docs/engineering/hardening-appliance-hallway/one-appliance/conjoint/constructioning.md#carry-all-eleven-earline-watch-entries-at-the-earliest-applicable-checkpoint
[findings]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/98b8c9d00915d011e2631072d39f18b2104673a8/docs/engineering/hardening-appliance-hallway/one-appliance/findings.tsv
[hosted]: https://github.com/ih8scargo/public_situation_machine_turn_zero/actions/runs/48973524629
[gate]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8aec1912f7dd000b8e789c44a854a7c1ed3ad70c/docs/architecture/constitutional-invariants/rounds/inheritance-gate-restoration/return.json
