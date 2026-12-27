# Run with MIX_ENV=test mix run --no-start on the exact Gobbs executable.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBendingableOne,
  AtRestBodilySection,
  AtRestCenterRegarding,
  AtRestCenteredCourse,
  AtRestFiveStations,
  AtRestReadiness,
  AtRestReceivingCourse,
  AtRestStationRegistration,
  AtRestWedgingNeedle,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  HelicalNext,
  TheatreStanding
}

[output] = System.argv()
world = Computatorium.native_world()
registration = CivicInstrument.source()["registration"]
here = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "constitutional:HERE"))
ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
archive = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
body = File.read!(archive) |> Jason.decode!() |> Map.fetch!("landmarks")
reference = HelicalNext.reference()
pin = AtRestBodilySection.pinning()
scope = %{source: "CivicInstrument.source/0 · Hip–Sacral THREE", turn: 0, effect: :none}

charts =
  for chart <- ["A", "B"], into: %{} do
    signed = &CardRelationings.point(&1, chart)
    triple = [registration["hips"]["left"], registration["sacral"], registration["hips"]["right"]]
    hip = %{points: Enum.map(triple, signed)}
    ring = AtRestStationRegistration.ring(chart)
    caging = AtRestCenterRegarding.caging_return(reference, chart)
    gauge = AtRestFiveStations.gauge(chart, AtRestReadiness.framing(chart), reference, caging)
    sector = gauge.sector
    sections = AtRestBendingableOne.references(chart)

    {chart,
     %{
       affine: AtRestStationRegistration.chart_frame(chart),
       points: %{
         g: signed.(ground["center"]),
         s: signed.(registration["seat"]),
         p: signed.(registration["sacral"]),
         h: signed.(body["hip"]),
         eye: signed.(registration["eye"]),
         here: signed.(here["center"])
       },
       hip: hip.points,
       trials:
         for(pitch <- [-45, 0, 45], do: AtRestCenteredCourse.hip_trial(hip, pitch, scope, chart)),
       unsupported_pitch: AtRestCenteredCourse.hip_trial(hip, -90, scope, chart),
       ring: %{
         ring
         | faces:
             Enum.map(
               ring.faces,
               &Map.take(&1, [:address, :stations, :corners, :inverse_residual])
             )
       },
       caging: caging,
       sector: %{
         rows:
           Enum.map(
             sector.rows,
             &Map.take(&1, [:station, :address, :sample, :chart_point, :fraction, :occurrence])
           ),
         fraction: sector.address_26.fraction,
         exact: sector.address_26.exact,
         toe_separation: sector.n18_comparison.leading_toe_separation,
         gauge: Map.take(gauge, [:source, :first_missing, :comparisons])
       },
       seam: Enum.map(AtRestWedgingNeedle.wedge().seam, signed),
       valve_order: sections.valve_order
     }}
  end

result = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  charts: charts,
  here: here,
  ground: ground,
  seat: world["stock"]["cb:seat"],
  back: world["stock"]["cb:seat-back"],
  post: world["fixed"]["post"],
  optics: Computatorium.registration().optics,
  crossing: TheatreStanding.referent("crossing"),
  projectioning_cross: TheatreStanding.referent("projectioning-cross"),
  table: TheatreStanding.referent("table"),
  waist: Computatorium.reference().seam,
  bar: TheatreStanding.bar_reference(),
  archived: Map.take(body, ~w(Lseat Rseat Lhip Rhip hip back)),
  civic_back: registration["backLandmark"],
  closure: AtRestReceivingCourse.turn_zero_closure(nil, nil, nil),
  pin: Map.take(pin, [:stations, :there, :inverse_residual])
}

File.write!(output, Jason.encode!(result))
