alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge, CardMotor, CardRelationings, CollarRegistration, Computatorium,
  ConstitutionalAlignment, FurnishingSurface, NinthPerch, TransverseRegarding
}

cards = CardMotor.initial()
reference = Computatorium.reference()
ready = FurnishingSurface.ordinary_proposal(cards)
optics = NinthPerch.read().optics
road = FurnishingSurface.road_registration(ready)
limit = TransverseRegarding.limit()
charts = for chart <- ~w(A B), into: %{} do
  signed = CollarRegistration.prospective(ready, ConstitutionalAlignment.read(cards, chart), chart)
  {
    chart,
    %{
      collar: Map.take(signed, ~w(xtToXt xtTowardYt ytTowardYt ytToXt pocket apertureBearing pinning)),
      bar: Enum.map(reference.bar, &CardRelationings.point(&1, chart)),
      seam: Enum.map(reference.seam, &CardRelationings.point(&1, chart)),
      road: Enum.map(road["path"], &CardRelationings.point(&1, chart)),
      endpoint_controls:
        Map.new(~w(from toward), fn lock ->
          sample = TransverseRegarding.locked_curve(reference, %{bar_scan: limit, curvature_lock: lock}, ready, chart)
          {lock, sample}
        end)
    }
  }
end
report = %{
  charts: charts,
  gauge: AtRestTableGauge.gauge(),
  optics: Map.take(optics, [:eye, :aimed_light]),
  road_identity: Map.take(road, ~w(identity receivingAddress developed)),
  build: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim()
}
[path] = System.argv()
File.write!(path, Jason.encode!(report, pretty: true) <> "\n")
