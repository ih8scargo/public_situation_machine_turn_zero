# Read-only on 308797dc. No card event or sweep.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  AtRestScene,
  AtRestWedgingNeedle,
  CardMotor,
  CardRelationings,
  GroundwardUpstanding,
  HeldPurchase,
  NativeNeedleLoading,
  NinthPerch,
  OriginatingStanding,
  ResponsiveApproach,
  SameMaterialSource,
  TransverseRegarding,
  FurnishingSurface,
  AtRestTableGauge,
  ReciprocalRegistration
}

alias ResponsiveApproach, as: R
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]
scene = AtRestScene.read()
w = AtRestWedgingNeedle.read(scene, NinthPerch.read())
false = w.needle.station["occupiedPassageAvailable"]
p = OriginatingStanding.read()["pointing"]
thing = Enum.find(scene.things, &(&1.id == "pointingable"))
true = thing.source == p["source"] and thing.origin == p["origin"]
cards = CardMotor.initial()
nil = SameMaterialSource.read(cards)

for chart <- ["B", "A"] do
  %{standing: "refused", registered_extent: nil, issuing: nil, material_transfer: nil} =
    NativeNeedleLoading.read(cards, nil, %{chart: chart, issuing: nil}, [])
end

start = R.initial()

runs =
  for door <- R.source()["doors"] do
    id = door["id"]
    ready = R.command(start, "arrive", %{"id" => id})
    ^id = ready.locality

    readings =
      for x <- [200, 400] do
        pose = R.command(ready, "point", %{"x" => x, "y" => 300})
        ^pose = pose |> Jason.encode!() |> Jason.decode!() |> R.restore()
        ^start = R.command(pose, "return", %{})

        ^pose =
          R.command(R.command(start, "arrive", %{"id" => id}), "point", %{"x" => x, "y" => 300})

        nil = HeldPurchase.pointer(put_in(pose, [:pointer, :extent], 6), "B")

        for side <- ["B", "A"] do
          v = HeldPurchase.pointer(pose, side)
          true = v.extent == 0.5 and v.inverse < 1.0e-9 and v.locality == id
          Map.take(v, [:origin, :tip, :inverse])
        end
      end

    [l, r] = readings
    true = l != r
    readings
  end

^cards = CardMotor.initial()
^p = OriginatingStanding.read()["pointing"]

s =
  ReciprocalRegistration.command(ReciprocalRegistration.initial(), "plane", %{
    "plane" => "constitutional:HERE"
  })

square = ReciprocalRegistration.read(s)

^square =
  s
  |> ReciprocalRegistration.command("pose", %{"pose" => "tamp"})
  |> ReciprocalRegistration.command("pose", %{"pose" => "square"})
  |> ReciprocalRegistration.read()

charts =
  for side <- ["B", "A"] do
    step = GroundwardUpstanding.plate(side).prepared_step
    glass = AtRestGlass.traversaling_reservation(side)
    true = abs(glass.extent - 0.01) < 1.0e-10

    %{
      step: step.points,
      glass: [glass.from, glass.toward],
      cross: Enum.map(p["outComparison"], &CardRelationings.point(&1, side))
    }
  end

wall = FurnishingSurface.geometry(0)
[a, b, c, d] = wall.lower

folds =
  for i <- -3..3 do
    l = TransverseRegarding.move_section(wall, %{bar_scan: -i}, [a, d])
    r = TransverseRegarding.move_section(wall, %{bar_scan: i}, [b, c])

    for {x, y} <- Enum.zip(l.inverse ++ r.inverse, [a, d, b, c]),
        do: true = norm(sub(x, y)) < 1.0e-9

    [u, v] = l.points
    [x, y] = r.points
    [u, x, y, v]
  end

alias PublicSituationMachineTurnZero.Architecture.{ProjectioningManifold, HelicalNext}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, scale: 2, unit: 1, norm: 1, sub: 2]

filed =
  File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  |> Jason.decode!()
  |> Map.fetch!("things")
  |> Map.new(&{&1["id"], &1["anchor"]})

eye = HelicalNext.reference().eye
cob = filed["cob"]
dir = unit(sub(eye, cob))
true = norm(sub(add(cob, scale(dir, 2.5 * :math.sqrt(2))), filed["main-projection"])) < 1.0e-9
face = Enum.find(scene.things, &(&1.id == "projectioning-crossing")).registration["corners"]

cuts =
  for side <- ["B", "A"] do
    sign = &CardRelationings.point(&1, side)

    hit = fn from, to ->
      ProjectioningManifold.incidence(
        Enum.map(face, sign),
        sign.(from),
        sub(sign.(to), sign.(from))
      )
    end

    along = hit.(cob, add(cob, scale(dir, 6)))
    back = hit.(eye, cob)
    [w0, w1] = p["outComparison"]
    local = hit.(w0, w1)
    true = along.parameter > 1 and back.parameter < 0 and not along.inside and not back.inside
    true = local.inside and abs(local.parameter) < 1.0e-9
    true = norm(sub(along.point, back.point)) < 1.0e-9
    %{along: along, back: back, local: local}
  end

IO.puts(
  Jason.encode!(%{
    cuts: cuts,
    cages:
      for(
        side <- ["B", "A"],
        do:
          PublicSituationMachineTurnZero.Architecture.AtRestInscriptioning.cages(
            HelicalNext.reference().roundabout,
            side
          )
          |> Enum.map(fn c -> [c["id"], c["letter"], c.signed] end)
      ),
    monitor:
      PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.reliable()["monitor"],
    charts: charts,
    runs: runs,
    folds: folds,
    blocked: w.needle.blocked,
    shaft: w.needle.shaft,
    table: AtRestTableGauge.signed_half()
  })
)
