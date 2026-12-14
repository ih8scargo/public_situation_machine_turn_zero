# Gobbs · Native Letter-Cage picks from NINTH

Engineering Hallway · December 13, 2026

The Constitutioning Human issued the first bounded Gobbs Constructioning after the [Receiving Return][receiving]. This round compares the inherited Appliance at `fb64afe4789287271ce34316d3e68a94aafea95a` with the private candidate at `790be0a3a409ccebddd5dd52e3292fa718c35340`. The registered geometry on both is `b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741`.

## Course and finding

1. The Elixir Inscriptioning account furnishes the native anchor, basis and extent, and the signed local disclosure. The existing LiveView and Three aperture carry those records to the Letter-Cage planes in the ordinary NINTH course.
2. The inherited executable reproduced Earline’s obstruction across desktop, portrait touch and landscape touch. The DOM target at the projected N18 center was the COB action, the source details panel and the office paragraph respectively. The original signed reading and exact Return remained available through the named choice. [Independent inherited witness][earline]
3. The candidate extends the existing screen placement clearance to the projected cage centers. Temporary Sign placement during Letter-Cage Regarding leaves the retained placement available on Return. The ordinary focus address continues to come from the selected native mesh. An additional portrait trace showed the touch pick successfully focus N18, followed by a compatibility mouse event that focused the canvas again. The accepted touch press now suppresses that default focus change through the same ray and foreground admission used by the pick.
4. The committed browser witness exercises O17, N18 and M19, the signed result and focus, a foreground occlusion control, the responsive named choice, and same-state Return. The independent Eye and forward Light retain their separate readings. The browser limits transport to the read-only course.

The [browser account](browser.json) records the inherited obstruction and the exact connected candidate. Occupied passage, consequential material RE-STEP, internal RE-SOUNDING, Registry succession, production cutover and final Human Furnishing remain under their separate authority. The Standing machine stays on its inherited executable pending qualification of a candidate switch.

## Reproduce

Use the exact candidate in a clean detached checkout with the existing pinned dependencies. The tested ordinary entrance is [private Machine AT REST](http://127.0.0.1:14554/machine/at-rest). Start it with a separate migrated database and empty Cabinet as in the [Groundward runbook](../gobbs-groundward-standing/operations.md).

```sh
mix assets.build
PSM_DEV_DATABASE=psm_thirtieth_gobbs_n18 mix ecto.create
PSM_DEV_DATABASE=psm_thirtieth_gobbs_n18 mix ecto.migrate
mkdir -p /tmp/psm-gobbs-n18-cabinet
PSM_DEV_DATABASE=psm_thirtieth_gobbs_n18 \
  PSM_GROUNDWARD_CABINET_ROOT=/tmp/psm-gobbs-n18-cabinet \
  PSM_APPLIANCE_SECRET="$(openssl rand -hex 48)" \
  PSM_THIRTIETH_PORT=14554 PSM_CONSTITUTIONAL_SHELL=1 \
  PSM_CONSTITUTIONAL_SUCCESSION=1 PSM_TWO_ZERO_LOCALITIES=1 \
  mix run --no-start --no-halt scripts/thirtieth-at-rest.exs
```

In the same checkout and a separate terminal, use the installed Playwright and Chromium configured through the repository’s `STEERING_PLAYWRIGHT` and `STEERING_CHROMIUM` variables.

```sh
export PSM_BROWSER_MACHINE_URL=http://127.0.0.1:14554/machine/at-rest
export THIRTIETH_EXPECT_BUILD=790be0a3a409ccebddd5dd52e3292fa718c35340
node test/browser/appliance_native_cage_picking.mjs /tmp/gobbs-n18-witness.json
node test/browser/appliance_inherited_conjoint.mjs
```

[receiving]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/94c62d9c9b99046110f4914c3936b0cc75b2057e/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/receiving.md
[earline]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d5b9501f721205b34d31d71cd6d2d7684682a7ec/docs/architecture/inspectioning/earline-next-standing/ordinary.json
