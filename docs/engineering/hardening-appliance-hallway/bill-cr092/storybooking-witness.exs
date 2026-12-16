alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  ResponsiveApproach,
  SameMaterialCourse,
  SameMaterialGeometry,
  SameMaterialSource,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

holding = "test"

command = fn cards, operation, attrs ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
  next
end

door = InauguralComingAboard.prepared()
[_, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, prospect} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

seated =
  Enum.reduce(
    [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => prospect}}
    ],
    CardMotor.initial(),
    fn {operation, data}, cards -> command.(cards, operation, data) end
  )

file = %{
  "path" => ["garden"],
  "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
}

draft = fn cards, text, index ->
  cards
  |> command.("ordinary_text", %{
    "draft_source" => file,
    "text" => text,
    "turn" => Integer.to_string(index)
  })
  |> command.("ordinary_square", %{"index" => 3})
end

first_stage = seated |> command.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

first_stage =
  command.(first_stage, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(first_stage),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })

first_proposal = FurnishingSurface.ordinary_proposal(first_stage)

first =
  command.(first_stage, "surface_open", %{
    "token" => FurnishingSurface.token(first_stage, first_proposal)
  })

%{"index" => 1} = prior = TheatreStanding.current_turn(first)
next_stage = draft.(first, "R SECOND · synthetic String", 1)

%{prepared: %{preceding: 1} = prepared, acquired: %{turn: 1}} =
  AtRestRestep.read(next_stage, holding, nil)

^prior = TheatreStanding.current_turn(next_stage)
true = first["piece"] == next_stage["piece"]
nil = AtRestRestep.read(next_stage, "foreign", nil).prepared

bearing = prior["bearing"] - 1.25
proposal = FurnishingSurface.ordinary_proposal(next_stage, bearing)
token = FurnishingSurface.token(next_stage, proposal)

{:error, _} =
  CardMotor.command(next_stage, :ft, "surface_open", %{
    "token" => token,
    "holding" => "foreign",
    "bearing" => bearing
  })

cards = command.(next_stage, "surface_open", %{"token" => token, "bearing" => bearing})
%{"index" => 2} = current = TheatreStanding.current_turn(cards)

{:error, _} =
  CardMotor.command(cards, :ft, "surface_open", %{
    "token" => token,
    "holding" => holding,
    "bearing" => bearing
  })

%{binding: binding, marks: [mark | _]} = SameMaterialSource.read(cards)
a = SameMaterialCourse.read(cards, "A", binding.token, 1)
b = SameMaterialCourse.read(cards, "B", binding.token, 1)
^a = SameMaterialCourse.read(cards, "A", binding.token, 1)
true = a.binding == b.binding and a.occurrence == b.occurrence
true = a.occurrence.identity == mark["identity"]
true = a.seventh == b.seventh and a.seventh == current["deformation"]
"re-seated" = b.staging.phase
nil = a.sleeve
nil = b.pinning
nil = SameMaterialCourse.read(CardMotor.initial(), "B", binding.token, 1)
nil = SameMaterialGeometry.mount(cards, "A").mounted

receipt = current["reciprocalSuccession"]
road = receipt["road"]
frames = [road["fromFrame"], road["receivingFrame"]]
determinant = fn %{"basis" => [u, v, w]} -> V.dot(V.cross(u, v), w) end
true = Enum.all?(frames, &(abs(determinant.(&1) - 1) < 1.0e-10))
signed_b = &CardRelationings.point(&1, "B")

crossing_points = Enum.zip(List.flatten(a.crossing.faces), List.flatten(b.crossing.faces))
j06_inverse = Enum.max([a.crossing.inverse, b.crossing.inverse])

j06_chart_error =
  Enum.map(crossing_points, fn {native, reciprocal} ->
    V.norm(V.sub(signed_b.(native.native), reciprocal.signed))
  end)
  |> Enum.max()

presentation_inverse =
  Enum.concat(List.flatten(a.presentation.faces), List.flatten(b.presentation.faces))
  |> Enum.map(& &1.inverse_error)
  |> Enum.max()

presentation_chart_error =
  Enum.zip(List.flatten(a.presentation.faces), List.flatten(b.presentation.faces))
  |> Enum.map(fn {here, there} -> V.norm(V.sub(here.native, there.native)) end)
  |> Enum.max()

true =
  Enum.max([j06_inverse, j06_chart_error, presentation_inverse, presentation_chart_error]) <
    1.0e-10

%{"center" => center, "basis" => [_, _, normal]} = current["plane"]

plane_distances =
  Enum.map(a.crossing.faces, fn face ->
    Enum.map(face, &V.dot(V.sub(&1.native, center), normal))
  end)

[first_corner, second_corner, _, fourth_corner] = current["plane"]["corners"]
receiver_u = V.sub(second_corner, first_corner)
receiver_v = V.sub(fourth_corner, first_corner)

[screen_face, far_face] = a.crossing.faces
{screen_depths, far_depths} = List.to_tuple(plane_distances)
true = Enum.all?(screen_depths, &(abs(&1) < 1.0e-10))
true = Enum.all?(far_depths, &(abs(&1 - 1) < 1.0e-10))

screen_footprint =
  Enum.map(screen_face, fn %{native: corner} ->
    delta = V.sub(corner, first_corner)

    [
      V.dot(delta, receiver_u) / V.dot(receiver_u, receiver_u),
      V.dot(delta, receiver_v) / V.dot(receiver_v, receiver_v)
    ]
  end)

margin = screen_footprint |> List.flatten() |> Enum.map(&min(&1, 1 - &1)) |> Enum.min()
true = abs(margin - 0.375) < 1.0e-10
true = length(far_face) == 4

cell = CageCensus.resolve("EIGHT/0/0/0")
face = Enum.find(cell["faces"], &(&1["id"] == "EIGHT/0/0/0/face/X/1"))

other =
  CageCensus.resolve(face["neighbor"])["faces"] |> Enum.find(&(&1["id"] == face["opposite"]))

true = face["interface"] == other["interface"]
true = face["origin"] == other["origin"]
true = MapSet.new(face["corners"]) == MapSet.new(other["corners"])
[_, _, opposite_normal] = other["basis"]
true = opposite_normal == V.scale(List.last(face["basis"]), -1)
nil = HeadTailRegistration.selected_cell(cell)["latticeToCarrier"]

face_return =
  Enum.map(face["corners"], fn point ->
    local = CardThreshold.chart(point, face["origin"], face["basis"])
    into_neighbor = Enum.map(face["forward"], &V.dot(&1, local))
    recovered = CardThreshold.resolve(into_neighbor, other["origin"], other["basis"])
    V.norm(V.sub(recovered, point))
  end)
  |> Enum.max()

true = face_return < 1.0e-10

IO.puts(
  Jason.encode!(
    %{
      prepared: %{
        pocket: prepared.pocket,
        predecessor: prepared.preceding,
        turn_held: prior["index"]
      },
      acquired: %{
        turn: binding.turn,
        occurrence: a.occurrence.address,
        authored_extent: a.occurrence.extent,
        road: binding.road["interval"],
        staging_after: b.staging.phase,
        return_exact: true
      },
      separate_viewing_context: %{
        foreign_step_refused: true,
        token_without_material_refused: true
      },
      j06: %{
        source: hd(frames),
        receiver: List.last(frames),
        basis_determinants: Enum.map(frames, determinant),
        inverse: j06_inverse,
        chart_error: j06_chart_error,
        received_face_distances: plane_distances,
        screen_uv: screen_footprint,
        normalized_screen_margin: margin
      },
      reciprocal: %{
        uv: b.presentation.center.uv,
        inverse: presentation_inverse,
        chart_error: presentation_chart_error,
        horn_margin: b.presentation.historical.horn_margin
      },
      native_cage: %{
        face: face["id"],
        opposing_face: other["id"],
        interface: face["interface"],
        origin: face["origin"],
        inverse: face_return,
        latticeToCarrier: nil
      }
    },
    pretty: true
  )
)
