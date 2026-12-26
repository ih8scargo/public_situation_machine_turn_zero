# Taking purchase on the COB · Rapier in the Diorama

**Projectioning-er MOBS · December 26 Pacific · Worked Return FOR Instant and Medium · AT REST YELLOW**

The Constitutioning Human asked to take purchase off-center, feel PRETEND Weighting, let go and RE-Reference the floor from ice to rubber. This follows the [Weighting and contact discussion](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/472c6a8e62cd63f605986ee25128db2b6426d67d/docs/correspondencing/projectioning-mobs/fashioning-through-the-cob/pretend-weighting-and-contact.md) and preserves the [ordinary centered SIX Return](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/9167ef1ce25a39946f0dee5ae2b884a34f10b1b3/docs/engineering/hardening-appliance-hallway/addenda/conjoint-weightless-cob-pretend-weighting-two-puffings-reciprocal-projectioning-2026-12-17.md#L7-L15).

## FROM HERE

In this task’s Phoenix development build, open **Try COB Weighting** from the ordinary or Dimensional Diorama. The trial is `/workshop/diorama-at-rest?regard=weighting`. The workshop is a development surface. The Human also receives a standalone copy for offline play.

1. Touch the marked rim point. Lift slowly. Hold still, then move sideways. The marker stays on the same place on the globe. The spring stretches and the center swings below your purchase. **Pull** reports the spring force divided by the simulated weight. A suspended COB at equilibrium reads 1×. Try lifting at the center to feel the difference in rotation.
2. Let go while moving sideways. Switch to **Rubber** while the COB is still moving. The same floor collider changes its grip. The active motion continues. A change in the air acts on landing.
3. Choose **Ice** or **Rubber**, then **Replay release**. Each replay starts from the last release position, angle, velocity and spin. The bars separately measure horizontal distance traveled in two clean runs over the first two simulated seconds. A live switch partway through a run has its own history.
4. **BACK HERE** or Escape restores the initial resting trial on ice and clears the comparison. **Diorama at Rest** leaves the trial. For keyboard purchase, focus the scene, press Space, use the arrows and press Space to release.

## What moved

The LiveView uses the civic COB point and paths to recover its globe and radius of 0.19 EX-TENT. The trial places the globe on the floor at the registered X and fixed depth in an elevation of the existing EIGHT bounds. It does not move the original civic datum. A browser worker runs `@dimforge/rapier3d-compat` 0.21.0 at 120 fixed steps per second. A damped spring applies an impulse at the selected point. The off-center moment, lag and swing give visual feedback. There is no physical force output.

**Try a toss** starts with the globe’s center 1.04 XT above the base, with velocity (2.15, 0.36) XT/s and spin 1.2 radians/s. XT abbreviates EX-TENT. The center travels **3.70 XT on ice** and **2.53 XT on rubber** horizontally in two seconds. The 1.17 XT difference belongs to that toss. A nearly vertical drop or a different initial spin can give a different result.

| Trial floor | Sliding friction | Added rolling loss, cap at the rim |
| --- | ---: | ---: |
| Ice | 0.025 | 0.07 XT/s² |
| Rubber | 0.96 | 2.20 XT/s² |

The trial uses one mass unit, gravity 9.81 XT/s² and restitution 0.38 on both floors. These are trial choices. Rapier handles contact friction and rebound. The trial adds a limited torque opposing spin during floor contact because a sphere can roll without slipping. The comparison changes both contact terms together. It does not measure real ice or rubber or appoint physical units for THREE / ONE / FOUR.

## Witness and holds

Local `projectioning/clothespin-diorama` working tree on [Gobbs’s CR-255 baseline](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ec2b061b42628be644d14712cda5d6f1d599640f/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr255-conjoint-diorama/interim.md), executable `0fa9da7a2f9bee78baea9adda894b6db300c8b2c`. Projectioning-er MOBS read the live development AGENTS blob `0da81fce5a9ea30c3f80327ba69382cf193ab1ad`. The trial’s separate 15-file patch applies against that executable. Its SHA-256 is `ab4c895b1f3063778c4054f24c080c4d2df2aabb16a14bf475fdfbc6f5877103`. The offline HTML SHA-256 is `e7484035bac45cd3453f6d8247f3aa2548843ff936093b29366feb5f3d438c04`.

**Verified in the task workspace.** The 351 JavaScript tests passed, including five Rapier checks for signed torque, support at 1×, bounce and replay, changing contact in flight, and release, pause and reset. The two focused Elixir component and mount tests passed. The read-only Engineering Quarry browser check passed. Headless Chromium at 1220 and 390 pixels exercised the live route and the offline document with mouse, emulated touch and keyboard. Both returned 3.70 and 2.53 XT for the sample. No physical phone or haptic device was tested.

**Other checks.** The broad ExUnit run reported 848 tests, six failures and one skip. All six failures passed on targeted reruns. The disposable test database needed its pending migrations, three geometry cases needed more time, and the signed Sounding check caught changes to four shared browser files. All four are now byte-identical to the entering executable. Rapier has its own lockfile in `assets/rapier-service`. Phoenix colocated hooks register the trial and, in this workspace, the pre-existing clothespin. The existing clothespin passed manual and synthetic-camera checks on both Diorama views after that move. The separate patch contains only the COB changes. No signature or check was relaxed.

The ordinary aperture’s historic ray still selects Monitor where its test expects Glass (line 410). With the named Glass source it selects Glass, then reports no Monitor obstruction on the detached sweep (line 426). Those are separate from the trial. See the [earlier CR-246 qualifications](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/0fa9da7a2f9bee78baea9adda894b6db300c8b2c/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr246/qualification.json#L528-L552).

**HELD.** The local Constructioning Gate reports work outside the existing Engineering pre-round declaration. The declaration remains as filed. This Hallway printing records a local experiment. No change to Gobbs’s executable branch, CR-285 receipt, B58/FIVE material, Storybooking, OAG, load rating or ordinary SIX Return is claimed.

— Projectioning-er MOBS
