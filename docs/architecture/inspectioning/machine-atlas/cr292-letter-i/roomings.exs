alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRoomingSurvey,
  CardRelationings,
  CardThreshold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

scenes =
  Enum.map(ResponsiveApproach.source()["doors"], fn %{"id" => door} ->
    CardThreshold.gallery_rotation(door)
  end)

[one, two, three | _] = scenes
origin = hd(one.pockets).center
axis = one.signed_axis
pivot = one.pivot

turn = fn point, degrees ->
  MaterialRibbon.add(
    pivot,
    RoomRibbon.rotate(MaterialRibbon.sub(point, pivot), axis, degrees * :math.pi() / 180)
  )
end

steps = [two.degrees - one.degrees, three.degrees - two.degrees]
later = Enum.scan(steps, origin, &turn.(&2, &1))
direct = turn.(origin, three.degrees - one.degrees)
terminal = List.last(later)
displacement = MaterialRibbon.sub(List.last(three.pockets).center, hd(three.pockets).center)
local = MaterialRibbon.add(terminal, displacement)
parent = MaterialRibbon.sub(local, displacement)
back = Enum.scan(Enum.reverse(steps), parent, &turn.(&2, -&1))

cycle = fn _, p ->
  Enum.reduce(steps ++ Enum.map(Enum.reverse(steps), &(-&1)), p, &turn.(&2, &1))
end

repeated = Enum.reduce(1..32, origin, cycle)

history = %{
  qualification: :read_only,
  via: Enum.map([one, two, three], & &1.door),
  direct: [one.door, three.door],
  parent_steps_degrees: steps,
  inverse_steps_degrees: Enum.map(Enum.reverse(steps), &(-&1)),
  repeated_cycles: 32,
  repeated_residual: MaterialRibbon.norm(MaterialRibbon.sub(repeated, origin)),
  direct_residual: MaterialRibbon.norm(MaterialRibbon.sub(terminal, direct)),
  charts:
    Map.new(~w(A B), fn side ->
      sign = &CardRelationings.point(&1, side)

      {side,
       %{
         forward: Enum.map([origin | later] ++ [local], sign),
         inverse: Enum.map([local, parent | back], sign),
         direct: Enum.map([origin, direct], sign)
       }}
    end)
}

rows =
  Enum.map(scenes, fn gallery ->
    row = AtRestRoomingSurvey.read(gallery)
    source = gallery.selected_plan

    Map.merge(row, %{
      seat_plan: gallery.plan.horse_plan,
      middle_plan: gallery.plan.middle_plan,
      boundary: source.cut.point,
      door_corners_a: gallery.own_aperture.charts["A"].four,
      opening_incidence: gallery.own_aperture.incidence,
      optical:
        Map.new(gallery.own_aperture.table_camera, fn {chart, camera} ->
          {chart,
           %{
             mount: camera.mount,
             aim: camera.aimed.render,
             cut: camera.aimed.ray.cut,
             obstruction: camera.aimed.ray.obstruction
           }}
        end),
      stock:
        Enum.map(
          gallery.pockets,
          &Map.take(&1, [:center, :footprint, :basis, :shell_margin, :inverse_residual])
        )
    })
  end)

order = fn rec, value ->
  cond do
    is_map(value) ->
      value
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, v} -> {key, rec.(rec, v)} end)
      |> Jason.OrderedObject.new()

    is_list(value) ->
      Enum.map(value, &rec.(rec, &1))

    true ->
      value
  end
end

File.write!(
  Path.join(__DIR__, "roomings.json"),
  Jason.encode!(order.(order, %{rooms: rows, history: history}), pretty: true) <> "\n"
)
