alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  CardMotor,
  CardRelationings,
  Computatorium,
  HornTunneling,
  RailContinuity
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

rail = Computatorium.vertical_rail()
[first, second | _] = rail.stations
endpoints = Enum.map([first, second], &Map.take(&1, [:id, :point, :source, :office]))
a = Enum.map(endpoints, & &1.point)
b = Enum.map(a, &CardRelationings.point(&1, "B"))
returned = Enum.map(b, &CardRelationings.native_point(&1, "B"))
cards = CardMotor.initial()
standing = RailContinuity.read(cards, "A")
horn = HornTunneling.read(cards, "A")
contacts = AtRestBodilySection.read().feet
nil = rail.fitted_mount
nil = standing.tunnel
nil = horn["staged"]
true = Enum.all?(contacts, &is_nil(&1.contact))
true = second.predecessor == first.id

reading = %{
  comparison: "Adjacent native Rail LINE references. Contemporary Tunneling support remains open.",
  endpoints: endpoints,
  a: a,
  b: b,
  return_residual: Enum.zip_with(a, returned, &norm(sub(&1, &2))) |> Enum.max(),
  extent: norm(sub(second.point, first.point)),
  retained_rail: standing.source_rail,
  rail_mount: rail.fitted_mount,
  mounted_tunnel: standing.tunnel,
  staged_horn: horn["staged"],
  roller_feet: contacts,
  accepted_continuous_course: nil
}

IO.puts(Jason.encode!(reading, pretty: true))
