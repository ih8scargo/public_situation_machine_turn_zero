alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestRegarding,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  EncompassingCards,
  HelicalNext,
  ProjectioningManifold,
  SeatEqualization,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

initial = CardMotor.initial()
owner_local = SeatEqualization.command(initial, "take_seat")
puffed = SeatEqualization.command(owner_local, "puff_seat")

%{
  "turn" => 0,
  "taken" => true,
  "prepared" => %{"towardTurn" => 1},
  "qualified" => nil,
  "physicalTransmission" => nil,
  "delegated" => nil
} = SeatEqualization.read(puffed)

%{"taken" => false, "prepared" => nil} = SeatEqualization.read(initial)
nil = TheatreStanding.current_turn(puffed)

course =
  for {chart, role, opposite} <- [{"A", :ft, "B"}, {"B", :tf, "A"}], into: %{} do
    {:ok, start} = CardMotor.command(owner_local, role, "card", %{"ordinal" => 0})

    {last, rows} =
      Enum.reduce(0..9, {start, []}, fn ordinal, {state, rows} ->
        view = CardMotor.view(state, chart)
        ^ordinal = view.card["ordinal"]
        "HELD" = view.authority
        true = view.counterpart["id"] == view.card["returnTo"]
        true = view.from.seat == CardMotor.view(state, opposite).from.seat
        true = view.from.eye != CardMotor.view(state, opposite).from.eye
        reading = EncompassingCards.shared_seat(ordinal, chart, 0)
        0 = reading.material_delta
        nil = reading.supported_join
        recovered = CardRelationings.native_point(reading.seat, chart)
        true = V.norm(V.sub(recovered, view.from.seat)) < 1.0e-9

        # A personal upper Regard can move and return while the other view stays exact.
        {:ok, regarded} =
          CardMotor.command(state, role, "cross", %{"delta" => 45, "regard_face" => chart})

        true = CardMotor.view(regarded, opposite).optics == CardMotor.view(state, opposite).optics
        true = CardMotor.view(regarded, chart).optics["cross"] != view.optics["cross"]
        {:ok, returned} = CardMotor.command(regarded, role, "return", %{"regard_face" => chart})
        true = CardMotor.view(returned, chart).optics == view.optics
        true = CardMotor.view(returned, chart).cob == view.cob
        nil = TheatreStanding.current_turn(returned)
        true = Enum.all?(returned["events"], &(&1["consequential"] == false))

        row =
          Map.merge(reading, %{
            ordinal: ordinal,
            chart: chart,
            id: view.card["id"],
            reciprocal: view.card["returnTo"],
            title: view.card["title"],
            office: view.card["office"],
            source: view.card["source"],
            filing: view.card["filing"],
            supported_standing: Map.take(view.equalization, ~w(standing taken turn delegated)),
            inherited_eye: view.eye,
            existing_cob_pointer: view.cob,
            comparison_card_sequence: state["sequence"],
            prepared_controls: view.account["accepted"],
            refused_authority: view.account["refused"],
            return_exact: true
          })

        next =
          if ordinal < 9 do
            {:ok, next} = CardMotor.command(state, role, "next", %{})
            next
          else
            {:error, _} = CardMotor.command(state, role, "next", %{})
            state
          end

        {next, [row | rows]}
      end)

    reverse =
      Enum.reduce(8..0//-1, last, fn ordinal, state ->
        {:ok, next} = CardMotor.command(state, role, "card", %{"ordinal" => ordinal})
        ^ordinal = CardMotor.view(next, chart).card["ordinal"]
        nil = TheatreStanding.current_turn(next)
        next
      end)

    0 = reverse["ordinal"]
    {:error, _} = CardMotor.command(reverse, role, "receipt", %{})
    {:error, _} = CardMotor.command(reverse, role, "re-step", %{})
    {chart, Enum.reverse(rows)}
  end

ids = Enum.flat_map(Map.values(course), &Enum.map(&1, fn row -> row.id end))
true = length(Enum.uniq(ids)) == 20

gaps =
  for {chart, rows} <- course, into: %{} do
    pairs =
      rows
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [before, after_card] ->
        true = before.next.id == after_card.id
        true = after_card.previous.id == before.id
        true = abs(before.next.endpoint_gap - after_card.previous.endpoint_gap) < 1.0e-10

        path = fn row ->
          face = CardMotor.face(row.ordinal, chart)
          hd(if(chart == "A", do: face["paths"], else: face["across"]))
        end

        [prior, seam] = Enum.take(path.(before), -2)
        [next_start, onward] = Enum.take(path.(after_card), 2)
        in_direction = V.sub(seam, prior)
        out_direction = V.sub(onward, next_start)

        bend =
          :math.atan2(
            V.norm(V.cross(in_direction, out_direction)),
            V.dot(in_direction, out_direction)
          )

        %{
          from: before.id,
          toward: after_card.id,
          endpoint_gap: before.next.endpoint_gap,
          course_deflection: bend * 180 / :math.pi()
        }
      end)

    {chart, pairs}
  end

paired_path_residual =
  for index <- 0..9 do
    path_a = hd(CardMotor.face(index, "A")["paths"])
    path_b = hd(CardMotor.face(index, "B")["across"])
    true = length(path_a) == length(path_b)

    Enum.zip_with(path_a, path_b, fn a, b ->
      V.norm(V.sub(a, CardRelationings.native_point(b, "B")))
    end)
  end
  |> List.flatten()
  |> Enum.max()

true = paired_path_residual < 1.0e-9

coil = HelicalNext.reference()
17 = length(coil.stations)
axle = AtRestAxleSection.read()

table = AtRestTableGauge.table().finished_table
up = [0, 1, 0]

center_and_up =
  for chart <- ~w(A B), into: %{} do
    origin = CardRelationings.point(table, chart)
    direction = table |> V.add(up) |> CardRelationings.point(chart) |> V.sub(origin)

    finite =
      for standing <- AtRestRegarding.standings(chart), into: %{} do
        hit = ProjectioningManifold.incidence(standing.signed, origin, direction)
        {standing.id, hit && Map.put(hit, :forward, hit.parameter > 0)}
      end

    {chart, %{origin: origin, direction: direction, finite_projection_controls: finite}}
  end

result = %{
  inherited_card_course: course,
  signed_adjacencies: gaps,
  paired_path_inverse_max: paired_path_residual,
  actual_material_turn: 0,
  native_seat_preparation:
    Map.take(
      SeatEqualization.read(puffed),
      ~w(standing turn prepared delegated qualified physicalTransmission)
    ),
  floor_coupon:
    Map.take(axle, [:origin, :basis, :width, :bore, :axial_interval, :inverse_residual]),
  prepared_helix: %{source: coil.source, stations: 17, intervals: 16},
  center_and_up_comparison: center_and_up,
  comparison:
    "Human Perch and existing COB as CH Machine Piece, one Seat relation per owner-local Holding.",
  forward_and_reverse: ["A", "B"],
  held: [
    "supported Seat-to-Table and SEAM mounting",
    "authorized finite Groundward purchase",
    "actual receipt and material authority"
  ]
}

IO.puts(Jason.encode!(result, pretty: true))
