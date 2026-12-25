(() => {
  const repo = "https://github.com/ih8scargo/public_situation_machine_turn_zero";
  const build = "38948b56a2fe3c0529a4cb26af4fd2c051fd44b3";
  const seal = "0b9197fe9cf07e9a204dbe1aa1eb7c7a352d218f";
  const code = (name, line) =>
    `${repo}/blob/${build}/lib/public_situation_machine_turn_zero/architecture/${name}.ex${line ? "#L" + line : ""}`;
  const source = (ref, path) => `${repo}/blob/${ref}/${path}`;
  const engineering = source(seal, "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr233/interim.md");
  const appointment = source("7e2c3430f04be2e80c3f2b7d09aa76bb1e416aea", "docs/correspondencing/conjoint-cr234-fourth-machine-atlas-navigable-platings-yellow-joints-three-point-thirteen-up-down-2026-12-24.md");
  const continuation = source("3953f507edfffa8e9458dbd27561cdee43d3cd39", "docs/correspondencing/conjoint-cr235-projectioning-manifold-four-framing-24-28-re-clasping-at-rest-three-turns-2026-12-24.md");
  const stanchion = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/5bb304e6c512df663bdda2cdd742a04acc36c533/docs/correspondencing/conjoint-cr237-same-horse-stanchion-aperture-xt-toward-yt-pinning-both-tuple-ships-2026-12-24.md";
  const angular = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/39c4cbfa8e4a625baac0fe3500f4a3114422ef72/docs/correspondencing/conjoint-cr238-prepared-aperture-angular-relationing-tf-electioning-toward-ft-rest-standing-2026-12-24.md";
  const evidence = {
    engineering, appointment, continuation,
    needle: source("6347216541066e3f2483b67b2965f5acac26af89", "docs/correspondencing/conjoined-cr235-addendum-two-needle-purchasings-e-merging-menting-grounding-folder-2026-12-24.md"),
    bank: source("ce1f4e2f66a98ecb9c176dfa7a93ba6e45d12a8a", "docs/correspondencing/medium-banked-registrationings-register.md"),
    independent: source("ce1f4e2f66a98ecb9c176dfa7a93ba6e45d12a8a", "docs/correspondencing/inspectioning-er-mobs-cr234-independent-worked-return.md"),
    independentB: source("ce1f4e2f66a98ecb9c176dfa7a93ba6e45d12a8a", "docs/correspondencing/inspectioning-er-mobs-cr234-plating-b.md"),
    detached: source("d2d62ab8d087b83308fbc6f3ce344d08d894bdc2", "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr234-plates/"),
    newElevation: source("0d2fa725ee12ff0a2f288c1e4f8d11c6f0cbb51d", "docs/correspondencing/conjoint-cr224-three-point-thirteen-advances-m-w-u13-helical-bobbining-oag-2026-12-24.md"),
    optical: source("99a36bfd60d32d492f7fbe8e752d8e6fad2d3330", "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr232-worked-xxvi.md"),
    geometry: source(build, "docs/architecture/inspectioning/one-working-machine/composition.json")
  };
  const joint = (id, label, status, scope, witness, next, rows, links) =>
    ({id, label, status, scope, witness, next, rows, links});

  globalThis.AtlasRegister = {build, seal, evidence, plates: [
    {
      id: "a", short: "One Working Machine", title: "One Working Machine at Rest",
      deck: "Orient from the retained World, SIX, Seat and Groundward references. Each Tuple Ship keeps its own HERE, COB and two HALF Lines.",
      paths: ["world", "six", "seat", "groundward-zero", "table", "seam", "monitor", "here-square"],
      frame: "Inherited Native World · signed chart reference",
      joints: [
        joint("a-origins", "Two independent HEREs", "BANKED", "Bounded authenticated directed Harbor study",
          "Two directed pairs each read both signed charts. Recipient TURN remained 0. The independent exact CR-233 terminal replay is banked. The inherited World drawing gives reference stock only.",
          "Recover both current owner-local seats and ordered frame receipts together on the joined ordinary course.", "1, 8", [["Exact directed replay", engineering], ["Native World", evidence.geometry]]),
        joint("a-incidences", "Two Incidences", "YELLOW", "Finite Monitor and PRETEND comparisons",
          "Native near/far stock and the reliable −90° PRETEND relation retain separate origins, normals and scope.",
          "Join each current owner-local incidence to the elected shared aperture with finite support.", "2, 9, 14", [["Incidence producer", code("at_rest_incidence_plate")], ["Plate B", "#plate=b&joint=b-elevation"]])
      ]
    },
    {
      id: "b", short: "Elevation & the .13 course", title: "The .13 Relationing",
      deck: "Follow 24 → 25 → 26 in order. Compare the retained Tail, three .13 PRETEND advances and opposite UP and DOWN UNDER from the same source.",
      paths: ["seat", "here-square"], frame: "Native signed elevation · EX-TENT",
      joints: [
        joint("b-stanchion", "Horse Stanchion and XT→YT", "OWNER-LOCAL READ", "Ordinary NINTH · same apparatus for both owners",
          "The directed Collar line starts at the owner's own PINNING. Each chart represents that owner's ordered XT→YT endpoints, with inverse Return.",
          "Recover the same-occurrence receiving YT, selected Door and ordered finite interface. The 27→28 station and mounted Seat remain unbound.", "1, 9, 13, 14",
          [["CR-237 same apparatus", stanchion], ["Ordinary Collar lineage", code("collar_registration")]]),
        joint("b-elevation", "UP / DOWN UNDER · 24–26", "BANKED", "Ordered arithmetic staging, paired historical optical control",
          "Native staged heights are 2.63 → 2.76 → 2.89 → 3.02. The 24/25/26 correspondence is the Human’s appointment. The physical mount remains unqualified.",
          "Join each lexical address, actual and prepared endpoints, selected owner frame and eligible support. Use source-qualified UPPOINTING for the same NINTH occurrence.", "12–14", [["Staged advance producer", code("at_rest_staged_advance", 56)], ["Paired elevation reader", code("at_rest_center_through", 228)], ["Three .13 authority", evidence.newElevation], ["Exact optical control", evidence.optical], ["Independent Plating B", evidence.independentB]]),
        joint("b-terminal", "U13 ZERO · terminal ONE", "BANKED", "Exact CR-233 authorized PRETEND",
          "The prepared final Road segment 4 meets the ordered Screen. t=.9999999999999998, reverse t=2.1865547177480903e−16. Signed incidence is ±.5077499390312827 and point and terminal residuals were zero.",
          "Retain ZERO prepared U13 cuts and separate historical .6/.4 ray. Join the owner’s elected UPPOINTING, signed plane/quadrant and actual 45° through NINTH.", "12, 13", [["Terminal producer", code("at_rest_hairpin")], ["Signed Crossing and FOUR/SIXTEEN", code("at_rest_ninth_resolution")], ["Exact qualification", engineering]]),
        joint("b-stock", "Projected FOUR and finite stock", "ADVERSE / REFUSED", "Historical Eye → EIGHTH; finite face comparison",
          "Projected FOUR admits the historical Eye ray. Reliable Monitor and real near/far stock miss finite height. The 44.245608° angle and linear .1265835 EX-TENT difference are separate measures.",
          "Recover the elected native angle and finite ordered interface. The .0034164903 EX-TENT residual to .13 leaves only a near miss.", "13, 14", [["Exact optical control", evidence.optical], ["Monitor incidence", code("at_rest_incidence_plate")]])
      ]
    },
    {
      id: "c", short: "Aperture & furnishing TWIST", title: "Shared Aperture and one furnishing TWIST",
      deck: "Regard the Door, Seat and aperture references from A, B and overhead. Each projection keeps the same inherited stock while the paired mounting remains open.",
      paths: ["seat", "gallery-door", "gallery-floor", "slate", "near-plane", "monitor", "aperture"],
      frame: "Inherited Gallery and Monitor stock · matched views",
      joints: [
        joint("c-normal", "Prepared FT/TF angular relation", "PREPARED · TF ELECTIONING TOWARD", "Common CENTER with distinct ordered normals",
          "Both directed PRETEND fixtures share native CENTER (5.498361316136, 1.63, −.955886195889). The normals are 50.986759909204° apart, with dot +.6294999596038312. The common CENTER supplies no directed center-to-center ray.",
          "Keep the prepared angular difference for TF Electioning TOWARD. This comparison remains adverse to final opposed fit. The ordinary local Collar aperture comparison is separately parallel.", "3, 9", [["Detached matched normal figures", evidence.detached + "C.md"], ["Exact CR-233 readback", engineering]]),
        joint("c-election", "TF Electioning TOWARD and later LOCKING", "ACTUAL SOURCE HELD", "TF Seat and Stanchion remain fixed",
          "Prepared approach carries the angular relation. Actual election, LOCKING, RE-CLASPING and resolved Aperture are separate phases.",
          "Recover the same-occurrence elected Door, ordered receiving YT, mounted signed pivot and finite faces. Final opposition and physical eligibility stay guarded.", "3, 9, 14, 15", [["CR-238 prepared relation", angular], ["Native phase source", code("responsive_approach")]]),
        joint("c-shared", "SIX + SIX Correspondencing Aperture", "YELLOW", "Historical sources and paired CENTER PRETEND",
          "Both fixed HEREs and the exact prepared receiving terminal carry. The common finite SIX + SIX interface is unbound.",
          "Recover both owner-local ordered screens, same shared joint, YT TOWARD YT TOWARD HERE and signed inverse in the same authorized occurrence.", "2, 9, 12", [["RE-SEATING THROUGH SIX", code("re_seating_through_six")], ["Exact terminal", engineering]]),
        joint("c-twist", "One 180° furnishing TWIST", "PROSPECTIVE — NOT QUALIFIED", "Readiness; applied false",
          "One 180° furnishing TWIST uses the same 90° UPPOINTING axis from the supplying owner’s Traversaling Seat. The two Stanchions stay fixed. Actual mounted axis, Door, signed intermediates and supported Cup remain open.",
          "For the filed transverse prepared normals, conditional dots are +.629499959604 at 0°, −.777000515353 at +90°, +.777000515353 at −90°, and −.629499959604 at 180°. This still misses opposition.", "3, 15, 17", [["Native readiness", code("resounding_readiness")], ["Door and World stock", evidence.geometry], ["CR-237 same apparatus", stanchion]])
      ]
    },
    {
      id: "d", short: "Hairpin & Tail PINNINGS", title: "Hairpin, WOBBLE and two Tail PINNINGS",
      deck: "Separate the retained common Reference and the student’s particular Traversaling Arc from the historical comparisons and prepared Tail.",
      paths: ["glass-reference", "glass-particular", "head-string", "initial-tail", "interim-tail", "needle", "cup"],
      frame: "Comparative Glass, Tail and Needle source",
      joints: [
        joint("d-arcs", "Reference and particular Arc", "BANKED", "Five-sample Glass comparison and separate historical WOBBLE",
          "Gaps 0, .0375, .05, .0375, 0. Equal endpoints leave a different middle. An earlier 65-point fixed Reference and .30 WOBBLE is a distinct witness.",
          "Bind teacher-authorized common Reference and student-owned particular through exact ordered source, mounted Stitch and lawful Return.", "2, 15", [["Paired Arc producer", code("at_rest_glass")], ["CR-233 source packet", source("4cf5efd6fbebb5403cf3dbf3a704c51d797e8534", "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr233-worked-xxvi.md")]]),
        joint("d-glass-sides", "Glass sides and the Resurfacing Table CENTER", "FILED COMPARISON · NATIVE JOIN HELD", "FT regard of COB UPSTANDING OVER ACROSS",
          "The five filed pairs stand on the same side of THIS originating Glass as appointed in CR-240. Their equal signed depths preserve the distinct middle arc profiles. Other Glass and finite-stock controls retain their own scope.",
          "The finished Table datum and centered plan are separate references. Recover the signed common Resurfacing Table CENTER and source-bound current COB arc from the furnishing owner’s own HERE.", "2, 12, 15",
          [["Native Glass read", code("at_rest_glass")], ["CR-240 same-side appointment", "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/74d855c585c900043f017af1473f163c59d4dfd6/docs/correspondencing/conjoint-cr240-interim-head-interim-interim-tail-four-five-same-glass-table-zeroeth-both-tuple-ships-2026-12-24.md"]]),
        joint("d-pins", "First and second Tail PINNING", "YELLOW", "Prepared retained locality and saved election ticket",
          "Ordinary saved receiver/PINNING ticket and re-LOCK were reached. The isolated eligible once-only TURN 1→2 retains its own fixture scope. The separate prepared Cushion margin was −.027539882582141254 EX-TENT.",
          "Verify the loaded Cushion and mounted Needle, first finite opening, then actual end of instringing menting FROM DOWN UNDER with its own receipt.", "4, 5, 11", [["Native reservations", code("rooming_fashion")], ["Exact carried ticket", source("0a79e42005f6bb55a1c21251ba61a1f450cd17b6", "docs/engineering/hardening-appliance-hallway/earline-tail-cr231-worked.md")]])
      ]
    },
    {
      id: "e", short: "Screen & Consoling", title: "Hailing, Screen and Consoling Surfacing",
      deck: "Separate the protected preview, the accepted Hailing and the actual receiving FIVE change that the ordinary selection must cause.",
      paths: ["slate", "near-plane", "table", "gallery-door", "seat", "monitor"],
      frame: "Inherited presentation apparatus · no private Screen payload",
      joints: [
        joint("e-screen", "Retained Screen and authorized subset", "YELLOW", "Acquired Hailing vs earlier prepared RETURN",
          "The grant seals the selected acquired section; current preview and accepted registration are established in their own scope. The particular pending Screen identity is absent from that provenance.",
          "Bind retained PENDING UN-BUTTONING Screen, exact selected ordered marks and current Hailing to the one eligible ordinary selection. Reject stale, foreign and unselected source.", "16", [["Acquired Hailing", code("received_hailing", 39)], ["Prepared pending Return", code("conditional_correspondencing", 56)], ["Exact missing operand", engineering]]),
        joint("e-interim", "Interim Head and Interim Interim Tail", "PROSPECTIVE · SIGNED LOCAL FOUR", "Current ordinary Road through the signed WEDGE",
          "The authorized prepared Road carries the prospective Head and terminal before election. Signed local FOUR retains that same Head/Tail source. The automatic authoring index is a local read.",
          "The ordinary changed FIVE, retained Screen and ordered-grant receipt and both COB accounts remain held.", "6, 8, 16–19",
          [["Native receiving course", code("at_rest_receiving_course")], ["CR-240 appointment", "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/74d855c585c900043f017af1473f163c59d4dfd6/docs/correspondencing/conjoint-cr240-interim-head-interim-interim-tail-four-five-same-glass-table-zeroeth-both-tuple-ships-2026-12-24.md"]]),
        joint("e-five", "Ordinary FIVE & Consoling", "PROSPECTIVE — NOT QUALIFIED", "BEFORE is the existing owner-local ordinary read; operative AFTER remains open",
          "Current native NINTH reads own Purchase and geometry. Receipt or staged study alone does not establish changed receiving content. Teacher keeps the unselected private extent.",
          "Witness one ordinary Selectioning, actual changed Consoling Surfacing upon own FIVE, repeat read before any command, exact Return and separate owner-local COB readbacks.", "6, 10, 17–19", [["Ordinary consumer", source(build, "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex#L2060")], ["One-election authority", source("daf9ba9a85ef96f650d6f0b0e8c2b2beaf0a171e", "docs/correspondencing/conjoint-cr233-road-arriving-at-screen-ordinary-selection-five-particular-arcs-motor-cards-2026-12-24.md")]])
      ]
    },
    {
      id: "f", short: "Continuity & Lockings", title: "Two Continuity Production Lines and three LOCKINGS",
      deck: "Stay with the exact owner's Road, ordered marks, Groundward Folder/File and distinct TERM and TURN.",
      paths: ["here-square", "measure-here", "measure-over", "measure-three", "seam", "stringing-line", "quadrangling"],
      frame: "Local Crossing and signed continuity references",
      joints: [
        joint("f-lines", "Both HALF Lines in each Tuple Ship", "BANKED", "Native signed Crossing reference",
          "The two Diagonals and four owner-local HALF offices carry distinct FROM HERE/FOR OVER ACROSS sources.",
          "Supply actual source-bound outgoing Road marks and next eligible section while retaining current B and independent holdings.", "7, 14", [["Native Crossing", code("projectioning_manifold", 138)], ["Readback", engineering]]),
        joint("f-lockings", "Three distinct LOCKINGS", "YELLOW", "Ordinary Tongue, Cross and saved ticket provenance",
          "Bar/Tongue/Cross and the saved receiver ticket are banked. Three actual held and free motion identities have not been joined.",
          "Verify each retained relation, lawful motion, finite support, signed tangent, exact cancel/Return and separately eligible material operation.", "6, 7, 11", [["Existing RE-STEP source", code("at_rest_restep")], ["Banked register", evidence.bank]])
      ]
    },
    {
      id: "g", short: "Postures & Lanterning", title: "Three Postures, S-E-A-M and Lanterning Bugs",
      deck: "CLASPING, UN-CLASPING and COMMON ONWARD describe differentiated Human postures. The SEAM and COB attending office keep their own triggers.",
      paths: ["seam", "stage-apron", "cob", "cob-trace", "rail", "seat"],
      frame: "Historical SEAM and COB trace",
      joints: [
        joint("g-postures", "CLASPING → UN-CLASPING → COMMON ONWARD", "BANKED", "Protected posture morphology and historical apparatus",
          "Approach, voluntary attending through the SEAM and furnished traversaling have distinct offices. The pictured SEAM is an inherited reference.",
          "Recover exact current owner-local posture, selection and event when citing an actual ordinary occurrence.", "1, 8", [["Protected morphology", source("a8e686ffa25127c14e617450c1ea3461ab933718", "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md#L126")], ["SEAM apparatus", evidence.geometry]]),
        joint("g-lantern", "Lanterning Bugs and Observationing Class Bell", "YELLOW", "Existing documentary and guarded Bell/Bug source",
          "The appointed attending and bringing-to-attention offices carry. This Plate has no current owner-scoped emitted event witness.",
          "Recover exact existing trigger, phase, owner, privacy and event receipt before marking an emission; retain the Human's voluntary attention.", "8, 18", [["Ordinary event consumer", source(build, "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex")], ["Appointed G scope", appointment]])
      ]
    }
  ]};
  for (const plate of globalThis.AtlasRegister.plates) {
    plate.detached = evidence.detached + plate.id.toUpperCase() + ".md";
  }
})();
