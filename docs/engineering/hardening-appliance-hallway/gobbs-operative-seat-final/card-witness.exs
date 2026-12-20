alias PublicSituationMachineTurnZero.Architecture.{
  AtRestSeamAccounts,
  CardRelationings,
  EncompassingCards,
  FurnishingSurface,
  HelicalNext,
  SeatEqualization,
  TheatreStanding,
  CardMotor
}

alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

initial = CardMotor.initial()
seated = SeatEqualization.command(initial, "take_seat")

%{"taken" => true, "physicalTransmission" => nil, "delegated" => nil, "turn" => 0} =
  SeatEqualization.read(seated)

%{"taken" => false} = SeatEqualization.read(initial)
nil = TheatreStanding.current_turn(seated)

cards =
  for chart <- ~w(A B), index <- 0..9 do
    reading = EncompassingCards.shared_seat(index, chart, 0)
    %{office: "Stewardly Co-Occupancyingship"} = reading.approval
    nil = reading.supported_join
    0 = reading.material_delta
    %{id: CardMotor.face(index, chart)["id"], chart: chart, reading: reading}
  end

20 = cards |> Enum.map(& &1.id) |> Enum.uniq() |> length()
a = AtRestSeamAccounts.local_roots("A", 0, %{}, nil)
b = AtRestSeamAccounts.local_roots("B", 0, %{}, nil)

for reading <- [a, b] do
  [one, two, _, four] = reading.center_and_up.lower_axle_order
  winding = MaterialRibbon.cross(MaterialRibbon.sub(two, one), MaterialRibbon.sub(four, one))
  true = MaterialRibbon.dot(winding, reading.center_and_up.signed_up) < 0
  [one, two, _, four] = reading.center_and_up.up_axle_order
  winding = MaterialRibbon.cross(MaterialRibbon.sub(two, one), MaterialRibbon.sub(four, one))
  true = MaterialRibbon.dot(winding, reading.center_and_up.signed_up) > 0
end

for {native, signed} <-
      Enum.zip(a.center_and_up.lower_axle_order, b.center_and_up.lower_axle_order) do
  error =
    MaterialRibbon.norm(MaterialRibbon.sub(native, CardRelationings.native_point(signed, "B")))

  true = error < 1.0e-9
end

for reading <- [a, b] do
  true =
    Enum.all?(reading.center_and_up.pure_up_forward_inside, fn {_aperture, hit} -> not hit end)

  nil = reading.optics.common_forward_light
  nil = reading.road_and_gauge.realized_arrival
  nil = reading.receiving.accepted_interval
end

local = %{
  pocket: "synthetic pocket",
  address: [0, 0],
  draft_revision: "synthetic term",
  preceding: 0,
  reservation: %{"registration" => FurnishingSurface.digest("synthetic local Road fixture")}
}

plane = %{chart: "A", phase: "prepared", identity: local}
current = AtRestSeamAccounts.local_roots("A", 0, %{prepared: local}, plane)
"current prepared plane" = current.optics.local_plane
true = current.road_and_gauge.local_road_registered
nil = current.road_and_gauge.realized_arrival
nil = current.receiving.accepted_interval

stale = AtRestSeamAccounts.local_roots("A", 1, %{prepared: local}, plane)

foreign_term =
  AtRestSeamAccounts.local_roots(
    "A",
    0,
    %{prepared: local},
    put_in(plane.identity.draft_revision, "foreign synthetic term")
  )

reciprocal = AtRestSeamAccounts.local_roots("B", 0, %{prepared: local}, %{plane | chart: "B"})
true = Enum.all?([stale, foreign_term, reciprocal], &is_nil(&1.optics.local_plane))

receipt = local |> Map.delete(:preceding) |> Map.merge(%{turn: 1, material: "synthetic material"})
retained_plane = %{chart: "B", phase: "acquired", identity: receipt}
retained = AtRestSeamAccounts.local_roots("B", 1, %{acquired: receipt}, retained_plane)
"retained local receipt plane" = retained.optics.local_plane
nil = retained.optics.common_forward_light
nil = retained.receiving.accepted_interval

wrong_material =
  AtRestSeamAccounts.local_roots(
    "B",
    1,
    %{acquired: receipt},
    put_in(retained_plane.identity.material, "other synthetic material")
  )

nil = wrong_material.optics.local_plane

pivot = [3, 2.4, -3]
center = [4.5, 4, -2.5]
axis = [1, 0, 0]

center_at = fn angle ->
  MaterialRibbon.add(
    pivot,
    RoomRibbon.rotate(MaterialRibbon.sub(center, pivot), axis, angle * :math.pi() / 180)
  )
end

bottom = fn degrees -> Enum.at(center_at.(degrees), 1) - 2 end
true = abs(bottom.(90) + 0.10) < 1.0e-12
true = abs(bottom.(53.853765) - 0.94) < 1.0e-7
true = abs(bottom.(80.877413) - 0.16) < 1.0e-7
true = abs(bottom.(86.451081)) < 1.0e-7

coil = HelicalNext.reference()
17 = length(coil.stations)

IO.puts(
  Jason.encode!(
    %{
      approval: hd(cards).reading.approval,
      same_owner_local_card_count: length(cards),
      card_ids: Enum.map(cards, & &1.id),
      exact_seat_and_zero_material_change: Enum.all?(cards, &(&1.reading.material_delta == 0)),
      native_roots: %{a: a, b: b},
      synthetic_prepare: %{
        plane: current.optics.local_plane,
        local_road: current.road_and_gauge.local_road_registered,
        common_light: current.optics.common_forward_light,
        realized_arrival: current.road_and_gauge.realized_arrival,
        accepted_interval: current.receiving.accepted_interval
      },
      retained_local_receipt: %{
        plane: retained.optics.local_plane,
        common_light: retained.optics.common_forward_light,
        accepted_interval: retained.receiving.accepted_interval,
        wrong_material_refused: is_nil(wrong_material.optics.local_plane)
      },
      prepared_plane_refusals: ["stale TURN", "foreign TERM", "prepared A plane in B chart"],
      detached_stock_control: %{
        scope: "hypothetical upright FOUR envelope on filed center path",
        axle_top_ydatum: bottom.(53.853765),
        upper_floor_ydatum: bottom.(80.877413),
        ground_ydatum: bottom.(86.451081),
        endpoint: bottom.(90)
      },
      prepared_coil: %{source: coil.source, stations: 17, intervals: 16}
    },
    pretty: true
  )
)
