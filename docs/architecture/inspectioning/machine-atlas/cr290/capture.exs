# Read-only public geometry extraction on the numbered-Wall executable.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBendingableOne,
  AtRestCenterRegarding,
  CardThreshold,
  Computatorium,
  HelicalNext,
  InscriptionResolution,
  NinthPerch,
  ProjectioningLaw,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

letters =
  for letter <- InscriptionResolution.letters() do
    %{
      id: letter["id"],
      index: letter["index"],
      glyph: letter["letter"],
      word: letter["word"],
      points: Enum.map(letter["samples"], & &1["point"]),
      tangents: Enum.map(letter["samples"], & &1["tangent"])
    }
  end

length_along = fn points ->
  points |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> V.norm(V.sub(b, a)) end)
end

opening =
  for range <- [0..2, 3..8, 0..8] do
    letters |> Enum.slice(range) |> Enum.sum_by(&length_along.(&1.points))
  end

coil = HelicalNext.reference()
coil_points = Enum.map(coil.roundabout.spatial, & &1.a)
bunting = AtRestCenterRegarding.caging_return(coil, "A")
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
{:error, law_holds} = ProjectioningLaw.require_integrated(law)
{:ok, workshop} = ProjectioningLaw.workshop_projection(law, "A")
perch = NinthPerch.read()
world = Computatorium.native_world()

survey =
  for door <- ResponsiveApproach.source()["doors"] do
    view = CardThreshold.gallery_rotation(door["id"])

    view
    |> Map.take([:door, :door_source, :threshold, :degrees, :finite_shell_limit, :pivot])
    |> Map.put(:face, door["points"])
    |> Map.put(
      :pockets,
      Enum.map(view.pockets, fn pocket ->
        pocket
        |> Map.take([
          :ordinal,
          :center,
          :basis,
          :footprint,
          :extent,
          :shell_margin,
          :inverse_residual,
          :optics
        ])
        |> Map.put(
          :pretend,
          Map.take(pocket.pretend, [
            :address,
            :inside_opening,
            :opening_margins,
            :inverse_residual
          ])
        )
      end)
    )
  end

wall = AtRestBendingableOne.fold("A", 30)

stock =
  world["stock"]
  |> Map.take(
    ~w(cb:seat cb:seat-back cb:table cb:glass cb:monitor cb:square-axle cb:stanchion cb:valve)
  )
  |> Map.new(fn {key, value} -> {key, value["bounds"]} end)

result = %{
  executable: "354af692b9d176e7eec9e6d35a519aaee59e8993",
  seal: "d4def29845e8c1c5e5ef9d6b2eee43ce169d58e2",
  world: %{
    bounds: world["eight"],
    stock: stock,
    seat: perch.groundward.seat,
    eye: perch.optics.eye.from,
    light: perch.optics.aimed_light.from,
    opening: perch.eighth_reference
  },
  optics: Map.take(perch.optics, [:eye, :aimed_light, :reciprocal_eye, :five_control]),
  gallery: survey,
  wall:
    Map.take(wall, [
      :origin,
      :basis,
      :before,
      :after,
      :angle,
      :inverse_residual,
      :diagonals,
      :mounted_hinge
    ]),
  civic_letters: letters,
  opening_lengths: opening,
  coil_points: coil_points,
  stations: Enum.map(coil.stations, &Map.take(&1, [:index, :sample, :point, :degrees])),
  bunting: %{
    u13: bunting.u13,
    n18: bunting.n18,
    developed: bunting.developed,
    dense_points: bunting.dense_points,
    tines: law.u13.tines,
    zeroeth: law.u13.zeroeth,
    maximum_up: law.u13.maximum_projectioning_height,
    holds: law_holds,
    workshop: Map.take(workshop, [:forward, :reverse])
  }
}

IO.puts(Jason.encode!(result))
