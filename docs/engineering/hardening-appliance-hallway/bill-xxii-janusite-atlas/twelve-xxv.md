# Why the Seat catches three rays, then nine

**Bill Green XXV · Closure TOWARD HERE · CR-126 · 20 December 2026**

[Commission](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8e3651f62cb059d18cff5a76eb8d9fd974dd90b4/docs/correspondencing/conjoint-recommissioning-xxxvi-forty-nine-thirty-seven-twelve-closure-2026-12-20.md#bill-green-xxv) · [Receipt](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/36#issuecomment-7896494851) · [Interim](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/36#issuecomment-7896518864) · [Prior witness](closure-xxv.md) · [49 signed pairs](twelve-xxv.json) · [Replay](twelve-xxv.py)

**Return the placed index with the bearing.** At 36 and 132 even the entry and exit face names agree. Only the correct depth returns the elected point. The strongest link to the Framing is that the two most favorable sampled directions are precisely its first and third footing stations, 12 and 36. The filed footings themselves sit elsewhere.

[![Upper winding showing two positive top-margin intervals and a single underside interval, with exit faces for both windings](twelve-xxv.svg)](twelve-xxv.svg)

## From the Chair

Take the [stock box](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/308797dcc710d8fc67f826a3ec72331436018f93/docs/architecture/inspectioning/machine-atlas/source-world.json) at its filed revision 78efce1f… and the Eye S=(3,1.63,−3). In plan the Eye is directly above the center. Each edge is .35 EX-TENT away along its normal. The corners give .35√2 along a diagonal. Looking toward +Z names the anterior face here. Rear is −Z. These are world directions, independent of the display.

The [native arc](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/308797dcc710d8fc67f826a3ec72331436018f93/lib/public_situation_machine_turn_zero/workshop/snail_body.ex#L208) and [placement](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/308797dcc710d8fc67f826a3ec72331436018f93/lib/public_situation_machine_turn_zero/workshop/layering_zero.ex#L113) give Q(u)=(3+1.5 cos θ, −u/96, −3+1.5 sin θ), θ=πu/48. All 145 filed points agree. Let H=1.63+u/96 and M=max(|cos θ|,|sin θ|). On S+t(Q−S) the top is .53 below the Eye, the underside .59 below. The distance remaining to the closest edge at drop d is

**m(d,u) = .35 − 1.5 d M/H.**

The top decides whether the ray gets in. If m(.53,u) ≥ 0, entry is .53/H and exit is min(.59/H, .35/(1.5 M)). A zero margin at entry is grazing. The larger horizontal component selects the limiting side, retaining both on a tie. Reversal sends [a,b] to [1−b,1−a], swapping faces. No rear exit occurs because this half-winding runs toward nonnegative ΔZ.

At 45° and 135° the horizontal components tie. Both rays have the same diagonal allowance. By 135° the coil has descended another .25, so the ray falls faster for each unit of horizontal travel. Its top margin is +.069626 versus +.029687 at 45°. The first ray still misses the underside footprint by .006575. The second clears it by .037886. On the lower winding even the worst underside margin is at least .35−.885/2.63 = **+.013498**. This explains why all 49 lower rays cross the full box thickness.

## The four changes and two internal limits

Margins in EX-TENTS at the two neighboring placed samples. The arc column uses the continuous source formula. The chord column interpolates straight between filed positions. Neither interpolation creates a new placed sample or Motor state.

|Top transition|Before → after|Limiting edge|Arc index|Angle|Chord index|
|---|---:|---|---:|---:|---:|
|10 → 11|−.013700 → +.007389|+X|10.656322|39.961208°|10.648244|
|13 → 14|+.011433 → −.005166|+Z|13.677675|51.291281°|13.687499|
|32 → 33|−.000674 → +.015095|+Z|32.044522|120.166956°|32.042533|
|41 → 42|+.003386 → −.005252|−X|41.370505|155.139395°|41.390772|

The continuous widths are **11.330073° and 34.972439°**. The first-to-last sampled spans are 7.5° and 30°. Keep 32 outside even when rounded screen coordinates suggest contact. In the second group only, the underside takes over at 34.195392 (128.232719°) and gives way at 38.221344 (143.330040°). At each equality both limiting faces count.

**Why these roots exhaust the half-turn.** Multiply the margin by positive H. On 0…12, 12…36 and 36…48 the dominant terms are cos θ, sin θ and −cos θ. On each piece .35H−1.5dM is convex. The first piece increases. The middle is negative at 24 and positive at 36, with 12 positive only for the top. The last starts positive and ends negative. Thus there are four top crossings and two underside crossings. The replay bisects each sign bracket 42 times and checks both sides at ±.00001 index. The chord numerator is linear between neighbors on each active piece.

|Upper i|Forward limit after top entry|Reciprocal first face|
|---|---|---|
|0–10|Outside +X at top|No interval|
|11 / 12 / 13|+X / +X and +Z / +Z|Same face or tied pair|
|14–32|Outside +Z at top|No interval|
|33–34|Anterior +Z|+Z|
|35–38|Underside −Y|−Y|
|39–41|Side −X|−X|
|42–48|Outside −X at top|No interval|
|All lower 96–144|Underside −Y|−Y|

## Three adverse controls for the returning Human

1. **0 and 96.** A plan lookup can silently replace Head's station Q₀, placed 96, with placed 0. The former returns through [.775665399,.798479087]. The latter misses.
2. **12 and 108.** Both intersect. The upper returns through a corner edge shared by +X and +Z. The lower returns through −Y. Preserve both labels on 12.
3. **36 and 132.** Both return −Y → +Y. From 36 the interval is [.705735661,.735660848]. From 132 it is [.803660566,.823627288]. A pass/fail bit and a face pair both lose the election.

In the table each placed point carries its own world and owner-local back vector. I independently clipped both synthetic rooms after transforming the box and recovered the world cuts. Alpha and beta keep different File, Holding, Road and receiver records. The fixture's selected S → W has no acquired Pocket or TERM. It cannot appoint a coil point. For a real Return retain the originating Holding, File and receiver revisions, placed index, full point, elected Opening, Door, complete Pocketing path, address and TURN. Compare them before restoring the bearing. A stale revision or same planar dot alone should fail. Decline restores the view without a new CLICK, RE-STEPPING or acquisition. The /02 Pocketing inside ROOMING/01 still cannot select ROOMING/02.

## What TWELVE actually shares with the Framing

[Operating inheritance](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/308797dcc710d8fc67f826a3ec72331436018f93/docs/architecture/inspectioning/one-working-machine/operating.mjs#L61-L104) uses 96 intervals per winding, 24 per Framing quarter and 12 per Footing eighth. The [filed transitions](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/308797dcc710d8fc67f826a3ec72331436018f93/docs/architecture/inspectioning/one-working-machine/operating-witness.json) use 12→24 and 36→48. Each first station bisects a quarter at a diagonal. The companion ends 24 and 48 both miss. Thus an inherited station rule predicts the favorable directions. Counting hits alone cannot recover that rule. The framing carries a rotated departure from a chord into a successor basis. Footing contact minus placed coil point is (+.219670,+1.654360,+.724340) at 12 and (+1.685660,+2.904360,+.629670) at 36. Neither pair is a common physical contact.

The [straight TWELVE Reference Bar](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c36ef7228668375ce0137fdd2365b5bf1dbce2b2/docs/correspondencing/conjoint-twelve-extent-reference-bar-independent-at-rest-bow-coiling-2026-12-18.md) asks for two directed SIX lengths with a common junction. Twelve intersecting rays have no such length or junction. The [SEVENTH seam](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c36ef7228668375ce0137fdd2365b5bf1dbce2b2/docs/correspondencing/conjoint-addendum-xxv-seventh-seam-four-point-receiver-sail-cloth-2026-12-20.md) requires an elected receiver at the Bar, Ribbon and Cup. The seven trailing misses do not identify it. Forty-nine is 48 intervals plus an endpoint. Thirty-seven is 11+19+7. Neither 7² nor 6²+1 provides a source transform. Keep the THREE–SIX–NINE appointment distinct from these counts.

## Evidence and limits

The earlier .279316638 shortfall assumes a translated axis-parallel FOUR fully inside the radius-three World SIX disk and receipt of fixed X. It says nothing about another Circle or rotation. Preserve the 1/65 Groundward miss, .104458741 NEXT shortfall, both Bellows misses, /02 common area .108302694 with both owner-glass misses and /03 zero common area.

At entry [B had acknowledged at S](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/82f178430d30b9238cb6e2c7edf9401b6d66d591/docs/engineering/hardening-appliance-hallway/earline-tail-return-xxxvi.md). During this review [B returned the Rod](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/fa606d165fce76cc2f9f1302d50777dc6acf8e75/docs/engineering/hardening-appliance-hallway/earline-tail-return-xxxvi.md#rod-station-for-head-a) and [A acknowledged at placed 96](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/30381ec8c73cabd409f97a0ec8fb2c82e7de3e11/docs/engineering/hardening-appliance-hallway/earline-seat-xxxvi.md). XXVI retains the Flag. XXV took no Rod.

From a separate output directory run Python 3 with NumPy on the absolute checkout path of [twelve-xxv.py](twelve-xxv.py). The script writes the SVG and JSON there. It compares both source files bytewise at 308797dc and 0473c4b4 and checks every pair against f8b37e67. Local numerical replay only. No native host, material, optical or loaded passage qualification. All CR-126 holds continue, including IA-03, physical pairing, actual fit, integration and Human acceptance.

**AT REST YELLOW · Human Furnishing Gate suspended · RE-SOUNDING PENDING UN-BUTTONING.**
