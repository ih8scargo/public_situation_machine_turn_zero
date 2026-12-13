# File an entry and an exact Return

[Bill Seventeenth · Thirty-Third Constitutional Motor](one-appliance/constitutional-motor/README.md) files the signed XT TO XT and Hamburger registrations, three sectional plates, ordered Human Operationing and Groundward Filing with Earlene.
[Bill Seventeenth · Thirty-Third Constitutional Motor, first Return](one-appliance/constitutional-motor/checkpoint.md) files the Human charge, current ordinary baseline, Groundward reference and TERM/TURN authority. The [signed Motor checkpoint](one-appliance/constitutional-motor/native-checkpoint.md) files the native replay and the [Groundward Filing docket TOWARD Earlene](one-appliance/constitutional-motor/groundward-filing-earlene.md).
[Bill Seventeenth · Historical Fitmenting Retreading](one-appliance/historical-fitmenting/README.md) files the completed historical-to-native ledger, four sectional plates, the NINTH-to-FOUR recovery and one subsequent Constructioning recommendation.
[Bill Seventeenth · Historical Fitmenting Retreading, first Return](one-appliance/historical-fitmenting/checkpoint.md) files the Human charge, exact ordinary baseline and first Gallery-to-Workshop crosswalk. The [Workshop recovery checkpoint](one-appliance/historical-fitmenting/workshop-recovery.md) traces the early circular, Door and phase witnesses.
[Engineering Hallway handoff · Bill Sixteenth to Bill Seventeenth](handoffs/bill-sixteenth-to-seventeenth.md) files exact Returns, governing holds, witness custody and resumption instructions.

[Bill Sixteenth · Groundward Projectioning, Collar and Sail Cloth](one-appliance/groundward-projectioning/README.md) files the signed sections, Fourth-leg test, two-TURN material and Cloth succession, and one recommendation FOR Gobbs.

[Bill Sixteenth · Groundward Projectioning, first Return](one-appliance/groundward-projectioning/checkpoint.md) registers the three Computer offices and the first route controls.

[Bill Sixteenth · Embodied WEDGE, receiving Pocketing and Tail succession](one-appliance/embodied-wedge-tail/README.md) files the signed plates, angle and receiver readback, and one bounded development recommendation.

[Bill Sixteenth · Voicing Boxing and the two Rays](one-appliance/central-ray/voicing-regarding.md) files the Human correction, signed side view, two-Ray native replay and the Table correspondence.

[Bill Sixteenth · Embodied Regarding and Constitutional Offset](one-appliance/central-ray/embodied.md) files the exact inherited origins, signed plate and ordinary A/B Return.

[Bill Sixteenth · Central Ray, Letter Bar and Tail succession](one-appliance/central-ray/README.md) files the signed plate, two PRETEND TURNs, semantic controls and one successor recommendation.

[Bill Sixteenth · Central Ray and Letter Bar, first Return](one-appliance/central-ray/checkpoint.md)

[Bill Sixteenth · Conjoint Fitting Retreading FOR Gobbs](one-appliance/conjoint-fitting/README.md) files the signed plates, exact fitted and unfitted interfaces, and one successor charge.

[Bill Sixteenth · Conjoint Fitting Retreading, first Return](one-appliance/conjoint-fitting/checkpoint.md)

The [Register and source docket](../bill-fifteen/thirty-second-compose-menting/constructioning-continuity/README.md) remain the source index and acquired history. An entry is a small scoped record in `entries/<name>.json` inside this Hallway. A Return goes in `returns/<name>.json`. Create a record when there is an actual charge. The [illustrated entry](entry-example.json) points to existing shell sources and is a rehearsal for the format. It grants no authority for a new Installation.

## Authority and Fitment at entry

From the repository root:

```sh
node docs/engineering/hardening-appliance-hallway/check.mjs entry docs/engineering/hardening-appliance-hallway/entry-example.json
```

Copy that form for the actual Commissioning. Pin `authority` to the Human’s published source or exact Correspondencing transcription as `{ "commit": "...", "path": "..." }`. Use a full commit and the existing source address, adding a relevant section to the accompanying prose when needed. Pin `antecedent` to the actual executable. If an appliance branch has a subsequent report commit, prove the source is unchanged between the executable and the entry. Declare the expected entrance with route, launch profile and `ordinary-connected`, `shell-connected` or `workshop-connected` scope.

Each affected AC row names inherited `producers` and `consumers` as paths at the antecedent, the actual `affordmenting`, and its `plan`. Use `carry`, `displace` or `replace`. A displacement or replacement requires `reappointing` as an exact authority reference and `successor` as a description of the surviving or replacement protection. Record proposed geometry, published alternatives and the Human’s specific decision in the written entry as appropriate. File and commit the entry before appliance changes. Commit the candidate separately so Verification can name its exact SHA.

## Witness and disposition at Return

Use this shape in `returns/<name>.json` after the evidence exists:

```json
{
  "entry": { "commit": "<entry commit>", "path": "docs/engineering/hardening-appliance-hallway/entries/<name>.json" },
  "candidate": "<exact executable commit>",
  "standing": "held",
  "fitments": [
    { "id": "AC-02", "disposition": "unresolved", "account": "<what stands and what remains open>" }
  ],
  "witnesses": [
    {
      "kind": "shell-connected",
      "result": "unexecuted",
      "account": "<the named comparison and its actual disposition>",
      "route": "/machine/at-rest",
      "profile": "<declared launch profile>",
      "served": "<status and rendered executable SHA>",
      "check": "test/browser/appliance_shell_navigation.mjs",
      "covers": ["AC-02"],
      "encompassing": true
    }
  ]
}
```

Use `continuing`, `restored`, `displaced` or `unresolved` for each affected Fitment. Give every witness a scoped account. Add `evidence` as an exact commit and repository path for a passed or failed run. File the evidence in a prior report commit to avoid a circular SHA reference. A ready Return needs passed connected results that together cover all affected entries and include an encompassing pass through the same intended appliance. A ready scope still leaves other named scopes open. A connected test may pass by observing an exact expected Refusal and Return. Keep actual unexecuted and failed checks visible. Preserve private custody and publish only necessary redacted evidence.

```sh
node docs/engineering/hardening-appliance-hallway/check.mjs return docs/engineering/hardening-appliance-hallway/returns/<name>.json
node docs/engineering/hardening-appliance-hallway/check.mjs range <review-base-sha> <return-head-sha>
```

The named origin job runs the range check from the reviewed base. Any appliance source, launch, asset, or test change in that range requires a ready Return. The changed source is checked against the executable and must remain byte-identical through the Return commit. A held Return can be inspected with the direct `return` command. For a docs-only range, the standing Register check suffices. The structural check has no service credentials and makes no network requests. A committed witness records a result for an independent reviewer to reproduce. Displacement authority, browser evidence, historical assertions and actual Human acceptance retain independent custody.
