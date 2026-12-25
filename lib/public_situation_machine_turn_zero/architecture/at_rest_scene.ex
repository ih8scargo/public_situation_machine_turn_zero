defmodule PublicSituationMachineTurnZero.Architecture.AtRestScene do
  @moduledoc "The signed native references consumed by the fresh AT REST aperture."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestBodilySection,
    AtRestTableGauge,
    AtRestTheatre,
    CardThreshold,
    CardRelationings,
    CardMotor,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    GroundwardUpstanding,
    NinthPerch,
    NinthInscription,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach,
    SeatEqualization,
    TraversalingPurchase,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, unit: 1]

  @world "docs/architecture/inspectioning/machine-atlas/source-world.json"
  @civic "priv/grounding/eighteenth/civic-registration.json"
  @approach "priv/grounding/eighteenth/responsive-registration.json"
  @native "d6e37b6b165f369da9bcdaa40cbe79e14483495f"

  def read do
    frame = Computatorium.reference()
    perch = NinthPerch.read()
    native = Computatorium.native_world()
    civic = CivicInstrument.source()
    survey = ResponsiveApproach.source()
    here = ProjectioningManifold.reliable()["here"]
    volume = VolumetricStanding.registration()["landinging"]
    cob = civic["registration"]["cob"]
    [from, toward] = frame.seam
    direction = sub(toward, from)
    threshold = CardThreshold.source()
    [cage | _] = threshold["paths"]["c-cage"]
    crossing = projectioning_crossing()

    [rail_from, rail_toward] = native["fixed"]["post"]

    things =
      [
        thing(
          "cob",
          "COB",
          @civic <> "#/registration/cob",
          "Measured reference",
          cob["point"],
          lines(cob["paths"]) ++
            [
              %{
                kind: :globe,
                center: cob["point"],
                radius: norm(sub(hd(hd(cob["paths"])), cob["point"]))
              }
            ]
        ),
        thing(
          "here",
          "HERE",
          "ProjectioningManifold.reliable/0 · here",
          "Reliable FOUR-by-FOUR Square",
          here["center"],
          [face(here["corners"])],
          here |> Map.take(~w(basis extent corners))
        ),
        thing(
          "working-seam",
          "Working S-E-A-M · THREE",
          "Computatorium.reference/0 · seam",
          "Directed transverse registration",
          from,
          lines([frame.seam]),
          %{
            from: from,
            toward: toward,
            axis: unit(direction),
            extent: norm(direction),
            relation: %{
              toward: "transverse-bar",
              office: "Regard the transverse Bar through the working S-E-A-M",
              interval: frame.bar,
              refusal:
                "The finite overlap carries Regarding. Supported passage and material fit remain open."
            }
          }
        ),
        thing(
          "transverse-bar",
          "Transverse Bar",
          "Computatorium.reference/0 · bar",
          "Separate transverse registration",
          hd(frame.bar),
          lines([frame.bar])
        ),
        thing(
          "projectioning-cross",
          civic["cross"]["name"],
          @civic <> "#/cross",
          civic["cross"]["standing"],
          civic["cross"]["point"],
          lines(civic["cross"]["paths"])
        ),
        crossing,
        thing(
          "table",
          survey["table"]["name"],
          @approach <> "#/table",
          "Retained World Table · AT REST",
          survey["table"]["point"],
          lines(survey["table"]["paths"]),
          AtRestTableGauge.table()
        ),
        thing(
          "groundward-cylinder",
          "Groundward Cylinder",
          @approach <> "#/cylinder",
          "Legacy opening · mounted Groundward binding open",
          survey["cylinder"]["threshold"],
          [face(survey["cylinder"]["points"])]
        ),
        thing(
          "six",
          "SIX Landinging",
          @world <> "#/six · VolumetricStanding.registration/0",
          "Inscribed cylinder · volumetric reference",
          volume["base"],
          lines(volume["ringsA"])
        ),
        thing(
          "eight",
          "EIGHT CUBICAL envelope",
          @world <> "#/eight",
          "Reference envelope · cage carrier join open",
          nil,
          [box(native["eight"], false)]
        ),
        thing(
          "letter-cage",
          "CUBICAL Letter Cage",
          "CardThreshold.source/0 · paths/c-cage",
          "Finite source comparison · mounted carrier join open",
          nil,
          lines([cage])
        ),
        thing(
          "gallery-floor",
          "Gallery Floor",
          @civic <> "#/floor",
          "Surveyed floor outline",
          nil,
          lines([civic["floor"]])
        ),
        thing(
          "tunneling-reference",
          "Tunneling reference",
          @civic <> "#/card/paths",
          "Prepared PUFFING comparison · stationary Half Pipe mount open",
          nil,
          lines(civic["card"]["paths"])
        ),
        thing(
          "rail",
          "RAIL LINE",
          @world <> "#/fixed/post · Computatorium.vertical_rail/0",
          "Vertical reference · fitted mount open",
          rail_from,
          lines([[rail_from, rail_toward]]),
          %{
            stations:
              Enum.map(
                Computatorium.vertical_rail().stations,
                &Map.take(&1, [:id, :point, :office])
              )
          }
        ),
        thing(
          "doll-source",
          "THIS ONE CO-SITUATIONING DOLL",
          GroundwardUpstanding.doll_source(),
          "Native source housing · leading and trailing Toe Stitching · fitted attachment held",
          nil,
          [box(GroundwardUpstanding.doll_bounds(), false)]
        ),
        ninth_perch(perch)
      ] ++
        optical_regards(perch, civic) ++
        body(native) ++
        surfaces(native, here) ++ doors(survey) ++ table_gauge() ++ bodily_comparisons()

    theatre = AtRestTheatre.read(native, survey)

    %{
      geometry_revision: digest({things, theatre, NinthInscription.read()}),
      theatre: theatre,
      ninth_inscription: NinthInscription.read(),
      frame: "Native World · A",
      native_source: @native,
      center: middle(native["eight"]),
      world_bounds: native["eight"],
      things: things
    }
  end

  defp ninth_perch(perch) do
    shapes = Enum.map(perch.supports ++ [perch.plate], &box(&1.bounds, true))

    readable =
      Map.put(face(perch.readable.corners), :inscription, "NINTH Presentationing Surface")

    thing(
      perch.id,
      "NINTH Presentationing Surface",
      perch.source,
      "Groundward-mounted section · readable Flat TOWARD HERE",
      perch.origin,
      [readable | shapes],
      %{
        perch: perch,
        normal: perch.readable.normal,
        basis: perch.readable.basis,
        relation: %{
          toward: "eight",
          office: "Regard the finite EIGHTH section",
          interval: [perch.groundward.eye, perch.eighth_reference],
          refusal:
            "The signed section affords optical Regarding. Material passage has its own qualification."
        }
      }
    )
  end

  defp optical_regards(perch, civic) do
    table = Computatorium.registration().optics.structural_table
    five = perch.optics.five_control.from
    four = Enum.zip_with(table, five, fn a, b -> a + (b - a) / 1.5 end)
    crossing = civic["cross"]["point"]

    [
      thing(
        "reciprocal-five",
        "Structural FIVE · finite miss comparison",
        "R59 · TWO–THREE and FOUR–FIVE · NinthPerch.read/0 negative",
        "Structural FIVE, FOUR and THREE. The legacy cast to NINTH misses its finite opening. The ordinary seated receiver remains open; the Seat back keeps its stock and its separate Gauge refusal.",
        five,
        lines([[five, four, table], [five, perch.eighth_reference]]),
        %{
          elective: true,
          from: five,
          toward: table,
          reciprocal_five: [five, four, table],
          direct_miss: perch.optics.five_control
        }
      ),
      thing(
        "lanterning-passages",
        "Lanterning · elected optical passages",
        "CivicInstrument.source/0 · Cross; NinthPerch.read/0 · the separate Eye and aimed Light",
        "Read the registered Cross and both independent NINTH passages. The carried COB emitter and first-Pocketing Monitor passage remain open.",
        crossing,
        lines([
          [table, crossing],
          [perch.optics.eye.from, perch.optics.eye.toward],
          [perch.optics.aimed_light.from, perch.optics.aimed_light.toward]
        ]),
        %{elective: true, eye: perch.optics.eye, light: perch.optics.aimed_light}
      )
    ]
  end

  defp bodily_comparisons do
    section = AtRestBodilySection.read()
    pointing = section.pointing
    waistband = AtRestBodilySection.waistband()
    pinning = AtRestBodilySection.pinning()

    [
      thing(
        "bodily-cob",
        "THIS ONE NEVER-ENDING BOBBINING STRINGING THING",
        section.source,
        "Bodily COB · registered Table bore and signed axial comparison. The historical Little Crystal Ball, current Steering Cylinder, and orange measuring globe have independent sources. Four Roller Feet are appointed. All four contacts, their earlier assembly source, axle coupling and loaded support remain open. The solid Pan and closed THREE retain their passage refusals.",
        section.cob,
        lines([section.chord, section.axial_comparison]),
        %{
          bodily: Map.take(section, [:a, :down, :b, :inverse_residual, :feet]),
          relation: %{
            toward: "pointingable",
            office: "Regard THIS ONE POINTINGABLE THING",
            refusal:
              "The held Cross-centered ray is a signed comparison. The carried origin and support remain open.",
            interval: section.optical_comparison
          }
        }
      ),
      thing(
        "pointingable",
        "THIS ONE POINTINGABLE THING",
        pointing["source"],
        "Cross-centered OUT and reciprocal comparison. The carried COB mount, TENTH S-E-A-M and under-Table sweep remain open. The faint line uses the comparative bodily COB center and the appointed Cross. It confers no optical or material receipt.",
        pointing["origin"],
        lines([pointing["outComparison"], pointing["reciprocalComparison"]]),
        %{
          from: pointing["origin"],
          toward: List.last(pointing["outComparison"]),
          axis: unit(sub(List.last(pointing["outComparison"]), pointing["origin"])),
          extent: pointing["extent"],
          optical_comparison: section.optical_comparison
        }
      ),
      thing(
        "waistband",
        "Waistband Affordmentings",
        "TransverseRegarding.waistband/3 · inaugural proposal at zero station",
        "Held HERE and the prospective receiving comparison retain their separate normals. WEDGING, supported contact and THERE–HERE ENGAGING-MENTING remain open.",
        waistband.grip,
        [face(waistband.outline)] ++ lines(waistband.crossing),
        %{
          waistband:
            Map.take(waistband, [:seam, :bar, :held, :comparison, :here_direction, :sources]),
          relation: %{
            toward: "prepared-pinning",
            office: "Regard the prepared Seat-local HALF and Tail",
            refusal: "Exact fitted passage between the held Waistband and the Tail remains open.",
            interval: waistband.bar
          }
        }
      ),
      thing(
        "prepared-pinning",
        "PINNING · YT TOWARD YT FROM THERE, STANDING FROM HERE",
        "Thirtieth PINNING · 93caf75 · CardThreshold and CollarRegistration",
        "Prepared signed comparison at LOCK ONE / RELATION TWO. Keep original seated arranging and earlier XT directed office. The three .13 advances are measured stations on the one appointed course. The supported path, material Tail, developed curving PITTONING and consequential receipt remain open. Qualified RE-STEP requires the third station fully STAGED.",
        List.last(pinning.translated),
        [face(pinning.face)] ++ lines([pinning.half, pinning.translated, pinning.there]),
        %{
          pinning: Map.drop(pinning, [:face]),
          out_bearing: Computatorium.axes().out,
          relation: %{
            toward: "table",
            office: "Return from the prepared PINNING to the invariant Table",
            refusal:
              "This comparison restores the read-only Table context. Acquired material Return needs its own original receipt.",
            interval: pinning.translated
          }
        }
      )
    ]
  end

  defp table_gauge do
    gauge = AtRestTableGauge.gauge()
    flats = AtRestTableGauge.flats()

    [
      thing(
        "gauge",
        gauge.title,
        gauge.source,
        "FOUR return-inspection with SIX fixed. The finite Seat-back test and reciprocal read are available. Material and sensing receipt are empty.",
        hd(gauge.section),
        lines([gauge.section]),
        %{
          reference: gauge.fixed,
          stock: gauge.stock,
          relation: %{
            toward: "paired-flats",
            office: "Regard the paired Flats",
            refusal:
              "The paired Flats carry a separate signed comparison. Physical passage stays open."
          }
        }
      ),
      thing(
        "paired-flats",
        "FROM and TOWARD · paired reliable Flats",
        "ProjectioningManifold.reliable/0 · FurnishingSurface.coupled_corner/4",
        "The finite common edge retains all four ordered points through the signed prospect and inverse.",
        middle(flats.common_edge),
        [face(flats.from["corners"]), face(flats.toward["corners"])] ++
          lines([flats.common_edge]),
        %{
          flats: flats,
          relation: %{
            toward: "table",
            office: "Return to the invariant Table",
            refusal: "Read-only Return."
          }
        }
      )
    ]
  end

  defp surfaces(native, here) do
    stock = native["stock"]
    [[x, bottom, z], [xx, top, zz]] = stock["cb:seat"]["bounds"]
    [[bx, by, bz], [bxx, byy, _]] = stock["cb:seat-back"]["bounds"]
    pan = [[x, bottom, z], [xx, bottom, z], [xx, bottom, zz], [x, bottom, zz]]
    back = [[bx, by, bz], [bxx, by, bz], [bxx, byy, bz], [bx, byy, bz]]
    cushion = get_in(SeatEqualization.read(CardMotor.initial()), ~w(airCourse cushionTrial))
    mixing = ReciprocalRegistration.source()["mixing"]
    axle = stock["cb:square-axle"]["bounds"]
    here_frame = here["basis"]
    center = middle([[x, top, z], [xx, top, zz]])
    factor = (xx - x) / here["extent"]

    hips =
      for {id, name, u} <- [
            {"left-xt-hip", "Left XT hip corner", 2},
            {"right-yt-hip", "Right YT hip corner", -2}
          ] do
        local = [u, 2, 0]
        reliable = CardThreshold.resolve(local, here["center"], here_frame)

        pan_trial =
          CardThreshold.resolve([u * factor, 2 * factor, bottom - top], center, here_frame)

        marker =
          for axis <- [[0.06, 0, 0], [0, 0, 0.06]],
              do: [sub(reliable, axis), Enum.zip_with(reliable, axis, &+/2)]

        thing(
          id,
          name,
          "Full PITTONING · f412118 · FOUR HERE hip-corner registration",
          "Reliable FOUR HERE source · rear lower Pan comparison. The supported bodily corner and normal offset remain open.",
          reliable,
          lines(marker),
          %{
            local: local,
            basis: here_frame,
            reciprocal: CardRelationings.point(reliable, "B"),
            pan_trial: pan_trial,
            pan_trial_reciprocal: CardRelationings.point(pan_trial, "B")
          }
        )
      end

    [
      thing(
        "seat-back",
        "Back of the Traversaling Seat",
        @world <> "#/stock/cb:seat-back",
        "Native rear face and appointed KNOTTING RAIL locality. The inherited Stitching is available. The fitted rail and Crossing remain open.",
        middle(back),
        [face(back)],
        %{corners: back, normal: [0, 0, -1]}
      ),
      thing(
        "seat-underside",
        "Traversaling Seat Pan · DOWN UNDER",
        @world <> "#/stock/cb:seat",
        "Native lower face. ONE/TWO load path and mounted WEDGING remain open.",
        middle(pan),
        [face(pan)],
        %{corners: pan, normal: [0, -1, 0]}
      ),
      thing(
        "seat-cushion",
        "Seat Cushion · supporting Relationings",
        "SeatEqualization.read/1 · airCourse/cushionTrial",
        "Signed Cushion trial registered to the Pan comparison. Actual contact and loaded transmission remain open.",
        middle(cushion),
        [box(cushion, false)],
        %{bounds: cushion}
      ),
      thing(
        "mixing-down-under",
        "Mixing Region · DOWN UNDER",
        "nineteenth-registration.json#/mixing",
        "Frozen reciprocal reference. Mounted Valve actuation and physical receipt remain open.",
        hd(mixing["through"]),
        lines(mixing["shape"]),
        %{through: mixing["through"]}
      ),
      thing(
        "seat-axle",
        "Seat-side square Axle",
        @world <> "#/stock/cb:square-axle",
        "Native stock beside the Seat Pan. The mounted load path and supported material passage remain open.",
        middle(axle),
        [box(axle, false)],
        %{bounds: axle, coupon: AtRestAxleSection.read()}
      )
    ] ++ hips
  end

  defp body(native) do
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    fittings = TraversalingPurchase.medium()["machinePiece"]["fittings"]
    chest = FurnishingSurface.chest_reference()

    [
      thing(
        "seat",
        "Traversaling Seat",
        @world <> "#/stock/cb:seat",
        "Native stock · keyed load path open",
        body["seat"],
        Enum.map(
          ~w(cb:seat cb:seat-back cb:square-axle),
          &box(native["stock"][&1]["bounds"], true)
        )
      ),
      thing(
        "seated-human",
        "Seated Human",
        "EmbodiedRegarding.read/4 · seated landmarks",
        "Bodily reference · independent of the Viewing camera",
        body["sacral"],
        lines([
          [body["hips"]["left"], body["sacral"], body["hips"]["right"]],
          [body["seat"], body["sacral"], body["eye"]["origin"]]
        ])
      ),
      thing(
        "regarding-eye",
        "Eye · Ray FOR Regarding",
        "TraversalingPurchase.medium/0 · machinePiece/fittings/human-bearing",
        "Finite source ray comparison",
        body["eye"]["origin"],
        lines(fittings["human-bearing"]),
        body["eye"]
      ),
      thing(
        "un-vanishing",
        "UN-VANISHING Point · embodied reference",
        "StringingStanding.read/3 · unVanishing/chestLandmark",
        "Read the chest landmark and seated relation. The actual bodily origin and mounted axial transform remain open.",
        chest,
        lines([[chest, body["sacral"]]]),
        %{reciprocal: CardRelationings.point(chest, "B")}
      ),
      thing(
        "projectioning-light",
        "Projectioning Light",
        "TraversalingPurchase.medium/0 · machinePiece/fittings/main-projection",
        "Directed source comparison · receiver qualification open",
        body["light"]["origin"],
        lines(fittings["main-projection"]),
        body["light"]
      )
    ]
  end

  defp doors(survey) do
    Enum.with_index(survey["doors"], fn door, index ->
      thing(
        door["id"],
        door["id"],
        @approach <> "#/doors/#{index}",
        "Surveyed Door. The registered comparison is available. Exact Gallery Floor binding and mounted receiving remain open.",
        nil,
        [face(door["points"])],
        Map.take(door, ~w(threshold bearing width height))
      )
    end)
  end

  @doc "The historically registered FOUR Projectioning Crossing."
  def projectioning_crossing do
    four = CardThreshold.source()["here"]

    square =
      ProjectioningManifold.square(
        four["center"],
        four["basis"],
        Computatorium.measures().contiguous_square
      )

    thing(
      "projectioning-crossing",
      "FOUR Projectioning Crossing",
      "CardThreshold.source/0 · historical HERE frame",
      "Signed framing comparison · mounted binding open",
      square["center"],
      [face(square["corners"])],
      Map.take(square, ~w(basis extent corners))
    )
  end

  defp thing(id, label, source, standing, origin, shapes, registration \\ %{}) do
    %{
      id: id,
      label: label,
      source: source,
      standing: standing,
      origin: origin || middle(hd(shapes).points),
      shapes: shapes,
      registration: registration
    }
  end

  defp middle(points) do
    points |> Enum.zip_with(fn coordinates -> Enum.sum(coordinates) / length(coordinates) end)
  end

  defp lines(paths), do: Enum.map(paths, &%{kind: :line, points: &1})
  defp face(points), do: %{kind: :face, points: points}
  defp box(points, solid), do: %{kind: :box, points: points, solid: solid}

  defp digest(term) do
    :sha256
    |> :crypto.hash(:erlang.term_to_binary(term, [:deterministic]))
    |> Base.encode16(case: :lower)
  end
end
