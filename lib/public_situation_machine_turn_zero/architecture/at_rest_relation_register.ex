defmodule PublicSituationMachineTurnZero.Architecture.AtRestRelationRegister do
  @moduledoc "Phase-specific finite tests and separate outstanding support and custody."

  @rounds "docs/architecture/constitutional-invariants/rounds/"
  @previous @rounds <> "gobbs-cr164-groundward-gallery-xxxvi/entry.json"
  @previous_file Path.expand("../../../" <> @previous, __DIR__)
  @external_resource @previous_file
  @carried @previous_file |> File.read!() |> Jason.decode!() |> Map.fetch!("holds") |> Enum.uniq()
  @hall "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/"
  @leaf_source @hall <> "curved-leaves-cr164-a-b.json"
  @gallery_source @hall <> "groundward-gallery-cr164-a-b.json"
  @letters_source @hall <> "same-authored-material-cr163-a-b.json"

  # Each historically unfitted interface keeps its own required evidence. A
  # finite result belongs to the specific comparison below, not to this list.
  @joints [
    {"AT REST", "Seat and Pan", "Same-occurrence measured under-Seat support and load",
     "Gobbs and Earline"},
    {"AT REST", "Opposed Body Models",
     "Surveyed supported B origin, pivot, UP axis and common finite receiver",
     "Bill XXVI and XXV"},
    {"AT REST", "Inaugural Hip and Sacral mount",
     "Actual YT–XT differential, common supported pivot and signed centering",
     "Bill XXVI and Earline"},
    {"AT REST", "Fixed 1.30, Table and Pocketing WHERE",
     "Elected point and exact Table and supported Pocketing mount", "Gobbs and Bill XXV"},
    {"AT REST", "COB extremity and TENTH S-E-A-M",
     "Measured occupied extremity, frame, actual mounting and uncertainty", "Bill XXVI and XXV"},
    {"AT REST", "Wedding Ring",
     "Measured full-height occupied mount and independent mutually elected approaches",
     "Gobbs and Earline"},
    {"Approach", "WEDGING and one Handle",
     "Same mounted source start at P and signed loaded two-contact Handle", "Bill XXVI"},
    {"Approach", "Civic TWO and fixed Table",
     "Registered loaded Table contact independent of 1.50 Footing", "Bill XXV"},
    {"Approach", "FIVE and SEVEN",
     "Supports for mounted TWO/THREE and a qualified loaded push before claiming actual travel",
     "Gobbs and Bill XXVI"},
    {"Approach", "K–W and YT purchase",
     "Supported local K–W link, actual third appointment and second XT, with stock clearance",
     "Bill XXVI and XXV"},
    {"Approach", "Hourglass and .04 CUBICAL",
     "Signed Axis/Collar section, loaded Segmentationing and finite opening", "Bill XXVI"},
    {"Approach", "Gauge WIDTH/E3 and TWELVE",
     "Actual mount, finite alignment, section WIDTH, A04 and PINNING", "Gobbs and Bill XXVI"},
    {"Approach", "Door-to-Flat and Bunting",
     "Elected same-occurrence Door/Flat support, corner sweep and authored binding",
     "Gobbs and Bill XXVI"},
    {"Approach", "Cage cap and Needle",
     "Authorized Loading extent, occupied cap and selected occurrence transverse hand",
     "Gobbs and Earline"},
    {"Approach", "Table to Slit and Keyboard",
     "Loaded finite entry at Slit, measured fit and matching receiving edge", "Bill XXVI"},
    {"Approach", "Keyboard to SCREEN", "Actual upright loaded section and its finite contact",
     "Gobbs and Bill XXV"},
    {"Approach", "SCREEN to Road", "Same-occurrence loaded road arrival and signed Screen exit",
     "Gobbs and Earline"},
    {"Approach", "Unelected approach and counterpart",
     "Explicit consent and exact Hailing receipt from the other Holding", "Earline"},
    {"RE-SEATING", "FT and TF",
     "Two separate receiver elections and actual consent, with matched source and phase",
     "Earline and Gobbs"},
    {"RE-SEATING", "FOR Head, Tail and Leading Toe Loops",
     "Loaded Body-to-Head viewpoint, supported Tail receiver and ordered loop contacts",
     "Bill XXV and Gobbs"},
    {"RE-SEATING", "Longhouse Wall AS Near",
     "Same mounted receiver with ordered contacts, signed support and exact local address",
     "Bill XXV"},
    {"RE-SEATING", "SEVENTH and EIGHTH S-E-A-M",
     "Finite common machine section, native K–W registration and actual bounded passage",
     "Bill XXV"},
    {"RE-SEATING", "Matched Valve and Collar",
     "Separate physical .04 Valve exit and Collar entry, actual .01/.07 attachment and loaded pull",
     "Gobbs and Bill XXVI"},
    {"RE-SEATING", "P1 and P5",
     "P1 origin and thickness, P5 occupied Collar/Horn and qualified load", "Bill XXVI"},
    {"Elected Regarding", "Signed U13 and U5 control",
     "Actual occupied U13 mounted passage and integrated Projectioning qualification",
     "Gobbs and Bill XXV"},
    {"Elected Regarding", ".72 signed OAG and .75 bodily datum",
     "Same-source mounted transport and elected U before durable inscription", "Bill XXVI"},
    {"Elected Regarding", "Eye and independent machine Light",
     "Signed actual machine-side TWO opening and receiving support", "Earline and Bill XXV"},
    {"Elected Regarding", "Standalone speech",
     "Actual independent Sounding with spoken output and evidenced Rod custody", "Earline"},
    {"Locked Projectioning Cross", "Supported moved Cross and mounted FIVE",
     "Same-source acquirable moved pair, mounted contact, actual stocked support and native LOCK",
     "Gobbs"},
    {"Locked Projectioning Cross", "135° LOCKING and sixteen Resolutioning slots",
     "Elected operative interface, face-local transforms and all sixteen supported receivers",
     "Gobbs and Bill XXVI"},
    {"Locked Projectioning Cross", "Two independent voluntary conditionings",
     "Exact conditioned election, counterpart election, predicate and effect in lawful phase",
     "Gobbs and Earline"},
    {"Guarded RE-STEPPING", "Supported actual Tail PINNING",
     "Attached loaded Tail, material receipt and supported executive source",
     "Gobbs and Bill XXV"},
    {"Guarded RE-STEPPING", "Stringing issue and Chaining",
     "Measured supply, payout, securing, tether load and actual stock balances", "Gobbs"},
    {"Guarded RE-STEPPING", "Native /03 and new Pocketing",
     "Same ROOMING, exact admitted predecessor and signed finite authority independent of /02",
     "Gobbs"},
    {"Guarded RE-STEPPING", "Occupied Horn or physical twist",
     "Same-occurrence loaded receiving face, finite rotation and no duplicate roll",
     "Bill XXV and Gobbs"},
    {"Guarded RE-STEPPING", "RE-CLASPING",
     "Machine-side mount, compatible endpoint order and finite loaded reciprocal support",
     "Gobbs"},
    {"Reciprocal read", "Physical address bindings",
     "One signed position and orientation per actually required operation, with exact occurrence source",
     "Gobbs and Earline"},
    {"Reciprocal read", "Independent Housing and Folder custody",
     "Only the owner-local elected scope and exact shared receipt", "Earline"},
    {"Return", "IA-03 and independent Sounding",
     "Independent authorization, connected Sounding and exact apparatus release boundary",
     "Earline"},
    {"Reload", "Custody, Registry and release",
     "Durable owner-local exact readback and separately evidenced Human acceptance", "Gobbs"}
  ]

  def read(tuple, cases, cob) do
    leaf = tuple.curved_leaves.hands.directed
    cage = tuple.cage_ray.cage
    gallery = tuple.groundward_gallery
    room = Enum.find(gallery.wedgings, &(&1.id == "ROOMING/02"))
    scene = tuple.curved_leaves.references
    post = hd(gallery.projection.post)
    [bellows_here, bellows_there] = gallery.projection.slices
    retained = tuple.five_seven.authored.retained
    seat = tuple.curved_leaves.references.seat.point

    specific = [
      row(
        "Elected Regarding",
        "Two-eye Screen trial",
        :hit,
        "Screen is the target of this PRETEND trial",
        "Modeled Eye pair and ordered Screen face",
        "The resolved point falls inside the finite Screen. It is the principal receiver in this relation.",
        scene.screen.source,
        from: hd(cases.screen.rays).origin,
        toward: cases.screen.resolve.point,
        margin: hd(cases.screen.screen).margin
      ),
      row(
        "Elected Regarding",
        "Thing OVER ACROSS",
        :hit,
        "Thing beyond the selected Screen is the numerical target",
        "The same finite Screen is ALONGSIDE WITH",
        "The two lines resolve at the Thing and separately intersect the Screen. Moving a supporting reference changes the resolves.",
        scene.table.source,
        from: hd(cases.thing.rays).origin,
        toward: cases.thing.resolve.point,
        margin: hd(cases.thing.screen).margin
      ),
      row(
        "Elected Regarding",
        "FIVE with finite Screen challenge",
        :miss,
        "The two molded rays resolve at prepared FIVE",
        "The finite Screen has its own footprint and remains ALONGSIDE WITH",
        "A common target and a finite interception are different tests. Both signed incoming rays miss the finite Screen in this prepared trial.",
        cases.five.target.source,
        from: hd(cases.five.rays).origin,
        toward: cases.five.resolve.point,
        margin: Enum.min(Enum.map(cases.five.screen, & &1.margin))
      ),
      row(
        "Elected Regarding",
        "Second reference withheld",
        :unknown,
        "Test the effect of withholding the right modeled reference",
        "Single bodily Eye–Sacral comparison remains separate",
        "One retained reference does not decide a two-line point.",
        "CR-165 · reversible four-point case",
        from: hd(cases.withheld.rays).origin
      ),
      row(
        "Approach",
        "Keyboard curved centerline · Bill",
        :hit,
        "Find the finite centerline cut of the issuing trial",
        "The BE-HOLDING trial Slit is the distinct earlier support",
        "Curved centerline is +.100465010 inside; physical rail and occupied cap still unqualified.",
        "Bill XXVI · bee77627c04c47a46db7e36579b541c666ab0d34",
        margin: cob.keyboard.curved
      ),
      row(
        "Approach",
        "Keyboard same-endpoint chord · Bill",
        :miss,
        "Check the alternative straight chord in Bill's matched fixture",
        "The same Keyboard corners support the adverse comparison",
        "Chord misses by −.024277778 in its own fixture. The ordinary terminal chord in Gobbs’s two-lane geometry has its own endpoint.",
        "Bill XXVI · bee77627c04c47a46db7e36579b541c666ab0d34",
        margin: cob.keyboard.chord
      ),
      row(
        "Approach",
        "Keyboard outer rail 1 · Bill",
        :miss,
        "Finite occupied edge inquiry, first outer track",
        "Independent signed Keyboard edge",
        "The first outer track remains outside.",
        "Bill XXVI · 85a4870a64f369debc2a30dc465ed810dc69fd70",
        margin: -0.304195238
      ),
      row(
        "Approach",
        "Keyboard outer rail 2 · Bill",
        :miss,
        "Finite occupied edge inquiry, second outer track",
        "Independent signed Keyboard edge",
        "The second outer track remains outside.",
        "Bill XXVI · 85a4870a64f369debc2a30dc465ed810dc69fd70",
        margin: -0.310110453
      ),
      row(
        "Approach",
        "Ordinary issuing centerline to Keyboard Slate",
        :hit,
        "Prepared virtual segment to finite Slate",
        "The CENTER Slit sample and Slate remain separately addressable",
        "The ordinary centerline meets its own terminal Slate reference. The finite quartet has no registered occupied passage.",
        @leaf_source,
        from: hd(leaf.issuing.stations).center,
        toward: hd(leaf.issuing.finite.slate.center).point
      ),
      row(
        "RE-SEATING",
        "Returning Seat-back front rails",
        :hit,
        "Check collision at the registered front depth face",
        "Seat-back stock is principal in this occupied-face test",
        "Two of four sampled tracks intersect stock. The returning center misses this finite face.",
        @leaf_source,
        from: seat,
        toward: hd(leaf.returning.finite.seat_back_front.center).point
      ),
      row(
        "RE-SEATING",
        "Returning Seat-back rear rails",
        :hit,
        "Check collision at the registered rear depth face",
        "Seat-back stock constrains a fitted route",
        "Two of four sampled tracks intersect stock. The returning center misses this finite face.",
        @leaf_source,
        from: seat,
        toward: hd(leaf.returning.finite.seat_back_rear.center).point
      ),
      row(
        "Approach",
        "CENTER/+UP to Cage",
        :miss,
        "Compare the legacy signed line to the finite Cage",
        "The Cage plane is supporting geometry, separately from Slate",
        "Finite Cage miss at the signed UV of the earlier trial. Slate and Screen are parallel for that line.",
        @leaf_source,
        from: cage.machine_center,
        toward: cage.center_upright_trial.cage.point
      ),
      row(
        "Approach",
        "Occupied Ribbon control",
        :miss,
        "Check .040 stock against the .015 opening",
        "The original Collar comparator supplies the finite width",
        "Shortage .025. Adjusting a visual line cannot open this occupied section.",
        @leaf_source,
        margin: -cage.clearance.full_edge_excess
      ),
      row(
        "Approach",
        "Selected cap at actual Cage",
        :miss,
        "Test the separate placed computational cap",
        "Address 1 Head and the native .30×.30 Cage reference",
        "Cap margin −.840109401. The authenticated occupied Letter section and supported Thickness remain due.",
        "Bill XXVI · ca6629d62bc709faeedb01acb1f7f563a7076e61",
        margin: -0.840109401
      ),
      row(
        "Approach",
        "Prepared N at face 18",
        :miss,
        "Signed finite shaft-to-Cage stock control",
        "Separate authored occurrence, address 2",
        "The elected shaft and Cage have +2.071845553 separation. No installed Loading extent follows.",
        @letters_source,
        residual: 2.071845553
      ),
      row(
        "Approach",
        "Aimed surveyed jambs",
        :hit,
        "Eight individually signed aimed finite courses",
        "Each uses its own surveyed jamb and range",
        "The 4.60 aimed comparisons are read alongside separate native Door prospect authorization.",
        @gallery_source
      ),
      row(
        "Approach",
        "Opposed surveyed jambs",
        :miss,
        "Opposed historical finite jamb control",
        "Preserves the selected departed and opposed bearings",
        "Historical opposed misses persist. Refusal of seven unbound alternatives is lawful admission behavior.",
        @hall <> "reciprocal-gallery-cr162-a-b.json"
      ),
      row(
        "Approach",
        "Seven unbound surveyed Doors",
        :not_due,
        "Native prospect scope refusal",
        "Existing /01 locative prospect",
        "Authorization is absent for seven alternative native Door openings. A geometric hit cannot make the prospect.",
        @hall <> "reciprocal-gallery-cr162-xxxvi.md"
      ),
      row(
        "Approach",
        "Bellows 0° finite section",
        :miss,
        "Test the paired-plane Post against the finite 0° slice",
        "Actual registered 0° plane and ordered section",
        "The infinite-plane intersection is outside this finite slice.",
        @gallery_source,
        from: post,
        toward: bellows_here.post_section.point,
        margin: bellows_here.post_section.margin
      ),
      row(
        "Approach",
        "Bellows 36° finite section",
        :miss,
        "Test the same paired-plane Post against the 36° slice",
        "Actual registered 36° plane and ordered section",
        "The same line remains outside the second finite slice.",
        @gallery_source,
        from: post,
        toward: bellows_there.post_section.point,
        margin: bellows_there.post_section.margin
      ),
      row(
        "Approach",
        "Ground-first /02 versus Bellows Post",
        :miss,
        "Test the hypothesis of a common Post",
        "Two independent constructions in the same chart",
        "The 2.462227129 separation survives chart transport. Mounting remains open.",
        @gallery_source,
        from: Enum.at(room.points, 2),
        toward: post,
        residual: room.comparison.post_distance
      ),
      row(
        "Elected Regarding",
        "Same-direction Lily Pads",
        :not_due,
        "Check signed pointing vectors rather than stock incidence",
        "Common little-stick direction at both Macaroni ends",
        "Dot +1. Both geometric leaves retain their own travel tangents and installed hand remains unregistered.",
        @gallery_source
      ),
      row(
        "Elected Regarding",
        "Offset on offset",
        :not_due,
        "Read applied displacement and restore independently",
        "Native +.25 UP against lateral order control",
        "Axial order commutes. The lateral control separates composition. Return needs no executive movement.",
        @gallery_source
      ),
      row(
        "Elected Regarding",
        "COB Cross-to-terminal",
        :not_due,
        "Read the bounded +.500 OUT component",
        "Cross and oblique OUT axis stay alongside the terminal",
        "This is a directed projection, with separate UP and absent surveyed physical extremity.",
        "AtRestEmbodying · signed pointer",
        from: cob.cross.from,
        toward: cob.cross.toward,
        measurement: cob.cross.out
      ),
      row(
        "Elected Regarding",
        "COB Ground-center model",
        :not_due,
        "Read distinct +4.500 OUT model component",
        "Ground CENTER and native +Z fix the model reference",
        "Sampled Civic outline bounds are +4.31 to +4.69. No implied TENTH mounted reach.",
        "CivicInstrument · registration/cob",
        from: cob.model.from,
        toward: cob.model.toward,
        measurement: cob.model.out
      ),
      row(
        "Elected Regarding",
        "Keyboard edge-clearance gain",
        :not_due,
        "Subtract signed margins in the matched fixture",
        "Two separate finite Keyboard cuts",
        "The +.124742788 difference is an edge-clearance measure. It is independent of the COB endpoint measures.",
        cob.keyboard.source,
        measurement: cob.keyboard.gain
      ),
      row(
        "Elected Regarding",
        "Human-directed Light return",
        :not_due,
        "Withdrawn by the Human",
        "Historical incidences and Light FOR Regarding retain their own scopes",
        "No acceptance criterion remains in this office.",
        "CR-162 seated-yaw corrective · 42f5daf1247e07817493cdf22ec27a0115f56eed"
      ),
      row(
        "Reciprocal read",
        "Ordered owner-local reservation",
        :not_due,
        "Inspect the same File, TERM and occurrence without material advance",
        "Retained Head supplies one computational point, with separate terminal Tail",
        if(retained,
          do:
            "#{length(retained.addresses)} ordered addresses in this owner-local receipt. Spatial placements are due only at the appointed finite operation.",
          else: "There is no retained owner-local receipt in this selected phase."
        ),
        @letters_source
      ),
      row(
        "Return",
        "Independent A/B regarding",
        :not_due,
        "Restore incoming pose and focus on exact exit",
        "Pose cache stays scoped to one inspection",
        "Camera and controls afford no receipt, debit or TURN. Independent connected Sounding of the current build is a separate test.",
        @gallery_source
      ),
      row(
        "Reload",
        "Retained 17 and 31 witnesses",
        :not_due,
        "Read the original owner-local material record again",
        "Both File and TERM keep their separate provenance",
        "The signed earlier receipts cross and reload without another debit or operation.",
        @letters_source
      )
    ]

    pending =
      Enum.map(@joints, fn {phase, joint, requirement, office} ->
        row(
          phase,
          joint,
          :unknown,
          requirement,
          "No appointed finite measurement for this interface",
          "Keep YELLOW. Re-test at this locality and phase with the named missing operand.",
          @previous,
          responsible: office
        )
      end)

    %{rows: specific ++ pending, carried: @carried, carried_source: @previous, retired: []}
  end

  defp row(phase, joint, result, principal, alongside, disposition, source, options \\ []) do
    Map.merge(
      %{
        phase: phase,
        joint: joint,
        result: result,
        principal: principal,
        alongside: alongside,
        disposition: disposition,
        source: source,
        units: "EX-TENT",
        responsible: "Gobbs",
        from: nil,
        toward: nil,
        margin: nil,
        residual: nil,
        measurement: nil
      },
      Map.new(options)
    )
  end
end
