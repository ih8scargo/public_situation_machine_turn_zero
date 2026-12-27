# On the exact executable, run MIX_ENV=test mix run --no-start this_file output.json.
# This reads only public filed geometry; authenticated fixture data is separate.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBendingableOne,
  AtRestCenterRegarding,
  AtRestFiveStations,
  AtRestReadiness,
  AtRestRibbonRegistration,
  AtRestStagePlate,
  AtRestStationRegistration,
  AtRestWall,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  CubicalFaceRegistration,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  RibbonSection,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Floatationing.GlassIncidence
alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, SnailBody}

[output] = System.argv()
coil = HelicalNext.reference()
path = Enum.map(coil.roundabout.spatial, & &1.a)
length = Enum.sum(Enum.zip_with(path, tl(path), &MaterialRibbon.norm(MaterialRibbon.sub(&1, &2))))
trials = InscriptionResolution.model()
trials_by_id = Map.new(trials["letters"], &{&1["id"], &1})
section = [0.6800000000000000, 0.7200000000000000]
unsnapped = 0.6943751817112014
sample = List.last(SnailBody.prefix(path, length * unsnapped))
candidates = [2, 3, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 23, 25]

reading = fn letter, chart ->
  cage = InscriptionResolution.transported_cage(letter, nil)
  signed = CubicalFaceRegistration.read(cage, chart)
  native = cage["native"]
  face = hd(signed.faces)
  mid = div(length(native["centerline"]), 2)

  %{
    id: letter["id"],
    word: letter["word"],
    glyph: letter["letter"],
    index: letter["index"],
    interval: letter["interval"],
    center: Enum.at(native["centerline"], mid),
    point: CardRelationings.point(Enum.at(native["centerline"], mid), chart),
    basis: Enum.map(native["glyph"]["basis"], &ClaspedSections.vector(&1, chart)),
    face: face,
    toes: signed.toes,
    faces: length(signed.faces),
    side_refusals: Enum.count(signed.faces, &Map.has_key?(&1, :refusal)),
    samples: letter["samples"],
    historical: Enum.at(trials_by_id[letter["id"]]["samples"], 4),
    civic: InscriptionResolution.curved_cage(letter["id"])["native"]["glyph"]["point"]
  }
end

charts =
  for chart <- ["A", "B"], into: %{} do
    caging = AtRestCenterRegarding.caging_return(coil, chart)
    gauge = AtRestFiveStations.gauge(chart, AtRestReadiness.framing(chart), coil, caging)
    sign = &CardRelationings.point(&1, chart)
    ring = AtRestStationRegistration.ring(chart)
    body = TraversalingPurchase.medium()
    order = AtRestBendingableOne.references(chart)
    trial = FurnishingSurface.ordinary_proposal(CardMotor.initial())
    [pin | _] = AtRestBendingableOne.filed_square("constitutional:HERE")["boundary"]
    collar = CollarRegistration.prospective(trial, %{"nativePin" => pin}, chart)

    subdivision =
      for n <- [2, 4, 8], into: %{} do
        letters = InscriptionResolution.transport(path, length, n)
        selected = Enum.filter(letters, &(&1["index"] in candidates))
        {n, Enum.map(selected, &reading.(&1, chart))}
      end

    {chart,
     %{
       subdivisions: subdivision,
       ring: Map.take(ring, [:revision, :stations, :regions, :interval_degrees, :physical_join]),
       faces: length(ring.faces),
       gauge: %{
         rows: gauge.sector.rows,
         address_26:
           Map.take(gauge.sector.address_26, [:fraction, :exact, :placed_sample_offset]),
         n18: gauge.sector.n18_comparison,
         first_missing: gauge.first_missing
       },
       u13: caging.u13,
       n18: caging.n18,
       landing: ClaspedSections.landing_section(chart),
       collar: Map.take(collar, ~w(valve xtToXt xtTowardYt ytTowardYt ytToXt)),
       five: FurnishingSurface.fifth_projection(chart),
       valve_order: order.valve_order,
       sections: Map.take(order.sections, [:monitor, :glass, :tip]),
       eye: sign.(coil.eye),
       light: sign.(coil.light),
       seat: sign.(coil.seat),
       sacral: sign.(body["sacral"]),
       original: %{
         point: sign.(sample),
         inverse: CardRelationings.native_point(sign.(sample), chart)
       }
     }}
  end

doors =
  for door <- 1..8 do
    read = CardThreshold.gallery_rotation("ROOMING/0#{door}")

    %{
      door: door,
      eye: read.regarding.eye,
      bearing: read.bearing,
      angle: read.degrees,
      pivot: read.pivot,
      axis: read.signed_axis,
      fixed_residual: read.post_pivot_residual,
      inverse_residual: read.post_inverse_residual,
      closure: read.cap_closure,
      targets:
        Enum.map(read.pockets, &Map.take(&1, [:center, :footprint, :eye_cap, :table_camera]))
    }
  end

ninth = NinthPerch.read()
parent = ResponsiveApproach.source()["screens"]["perch"]

instrument = GlassIncidence.read()
monitor = AtRestStagePlate.first_touch_monitor()
crossing = AtRestRibbonRegistration.crossing("A")
head = RibbonSection.head(crossing.point, nil)
civic = CivicInstrument.source()["registration"]
cage_face = Enum.take(hd(CardThreshold.source()["paths"]["c-cage"]), 4)
[[left, low, z], [right, high, _]] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]

monitor_face = [[left, low, z], [right, low, z], [right, high, z], [left, high, z]]
[eye_x, eye_y, _] = civic["eye"]
[cob_x, _, cob_z] = civic["cob"]["point"]
eye_at_face = [eye_x, eye_y, z]
ch_at_eye = [cob_x, eye_y, cob_z]

cuts =
  for chart <- ["A", "B"], into: %{} do
    sign = &CardRelationings.point(&1, chart)
    from = sign.(eye_at_face)
    there = sign.(ch_at_eye)
    d = MaterialRibbon.sub(there, from)

    records = [
      {"monitor", monitor_face},
      {"prepared-cage", cage_face},
      {"crossing", crossing.corners},
      {"ninth-front", hd(ninth.aperture)},
      {"ninth-back", List.last(ninth.aperture)}
    ]

    tested =
      for {id, points} <- records, into: %{} do
        # They are numeric signed-ray cuts. A valid loaded receiver needs its own record.
        face = Enum.map(points, sign)

        {id,
         %{
           forward: ProjectioningManifold.finite_incidence(face, from, d),
           back: ProjectioningManifold.finite_incidence(face, there, MaterialRibbon.scale(d, -1))
         }}
      end

    {chart, tested}
  end

result = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  coil:
    Map.take(coil, [
      :source,
      :radius,
      :next_pitch,
      :station_step,
      :mounted_wheel,
      :gauge_station_binding
    ]),
  eye_office: %{
    bar: instrument.eye_bar,
    filed_eye: instrument.filed_eye,
    projectioning: Map.take(instrument.projectioning, [:origin, :target]),
    civic_monitor: monitor.faces["A"],
    monitor_source: monitor.source,
    monitor_face: monitor_face,
    cuts: cuts,
    reliable: ProjectioningManifold.reliable()["monitor"],
    cob: Map.take(civic["cob"], ~w(id point paths)),
    crossing: crossing,
    offices: AtRestRibbonRegistration.offices(),
    head:
      Map.take(
        head,
        ~w(cageSource openingCenter needle frame inverseResidual sourceInverseResidual qualification)
      ),
    cage_face: cage_face
  },
  tested_section: section,
  compared_purchase: unsnapped,
  path: path,
  developed: length,
  charts: charts,
  inscription: %{
    source: trials["source"],
    identities: Enum.map(trials["letters"], &Map.take(&1, ~w(id index letter word))),
    twist: trials["twist"],
    trial_geometry: trials["geometry"]
  },
  table: Computatorium.registration().optics,
  stock:
    Map.take(
      Computatorium.native_world()["stock"],
      ~w(cb:seat cb:seat-back cb:table cb:monitor cb:glass cb:square-axle)
    ),
  post: Computatorium.native_world()["fixed"]["post"],
  groundward: ProjectioningManifold.reliable()["here"],
  wall: AtRestWall.scissoring(),
  doors: doors,
  ninth: %{
    parent: parent,
    flat: ninth.readable,
    aperture: ninth.aperture,
    source: ninth.source,
    wharf:
      NinthPerch.wharf_regard(
        ninth,
        %{
          source: "Public four-corner trial",
          registration: %{
            "corners" => ProjectioningManifold.reliable()["here"]["corners"]
          }
        },
        "A"
      ).outing
  }
}

File.write!(output, Jason.encode!(result))
