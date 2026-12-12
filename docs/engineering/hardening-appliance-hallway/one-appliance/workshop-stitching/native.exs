alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  ResponsiveApproach,
  SeventhReference,
  TransverseRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
"241d61a88a580ba00dc1bfe206568cb56e92a969" = build

cards = CardMotor.initial()
native = Computatorium.native_world()
scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})
valve = ClaspedSections.valve()
nil = valve.installed_actuation
proposal = FurnishingSurface.ordinary_proposal(cards)
reference = Computatorium.reference()
zero = SeventhReference.registered_zero(cards)

controls =
  Map.new(["A", "B"], fn face ->
    initial = ResponsiveApproach.initial()
    local_zero = zero[face]
    true = local_zero.zero.qualified

    stations =
      for station <- [-5, 0, 5] do
        approach =
          ResponsiveApproach.command(initial, "bar-regarding", %{"station" => "#{station}"})

        curve = TransverseRegarding.locked_curve(reference, approach, proposal, face)
        back = Enum.map(curve.approaching, &CardRelationings.native_point(&1, face))
        read = SeventhReference.ordered_zero(curve.station, back, local_zero.bar.inverse)
        allowed = station == 0
        ^allowed = read.qualified

        %{
          station: station,
          curve: Map.take(curve, [:degrees, :afford, :lock, :source]),
          witness: read
        }
      end

    %{qualified: false} =
      SeventhReference.ordered_zero(
        0,
        Enum.reverse(local_zero.bar.inverse),
        local_zero.bar.inverse
      )

    {face, %{zero: local_zero.zero, stations: stations, remainder: local_zero.remainder}}
  end)

cage = things["letter-cage"].shapes |> hd() |> Map.fetch!(:points) |> Enum.take(4)
center = [0, 1, 2] |> Enum.map(fn i -> Enum.sum_by(cage, &Enum.at(&1, i)) / 4 end)
chest = FurnishingSurface.chest_reference()
offset = sub(center, chest)
in_b = sub(CardRelationings.point(center, "B"), CardRelationings.point(chest, "B"))
true = abs(norm(offset) - norm(in_b)) < 1.0e-14

visible =
  for id <-
        ~w(seat seat-axle left-xt-hip right-yt-hip rail table gallery-floor groundward-cylinder),
      thing = things[id],
      into: %{},
      do: {id, Map.take(thing, [:origin, :source])}

IO.puts(
  Jason.encode!(%{
    build: build,
    geometry: scene.geometry_revision,
    visible: visible,
    stock: Map.take(native["stock"], ~w(cb:seat cb:seat-back cb:square-axle)),
    foreground: %{
      chest_landmark: chest,
      cage_corners: cage,
      cage_center: center,
      chest_to_cage_comparison_a: offset,
      chest_to_cage_comparison_b: in_b,
      distance: norm(offset)
    },
    resolutioning_controls: controls,
    valve: Map.take(valve, [:native_margin, :relieved_margin, :installed_actuation])
  })
)
