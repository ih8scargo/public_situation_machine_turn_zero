defmodule PublicSituationMachineTurnZero.Architecture.AtRestTableGauge do
  @moduledoc "The invariant Table, retained Gauge sources and reciprocal Flat comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, norm: 1]

  @office "docs/architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json"
  @gauge_file Path.expand("../../../#{@office}", __DIR__)
  @external_resource @gauge_file
  @gauge @gauge_file |> File.read!() |> Jason.decode!()
  @rise 0.5

  def table do
    registration = Computatorium.registration()

    Map.merge(registration.optics, %{
      support: Enum.find(registration.joins, &(&1.id == "cubical-table")),
      relation: %{
        toward: "gauge",
        office: "Regard the Gauge from this Table",
        refusal: "THREE retains the Table, FOUR reads against SIX. The sensor fit remains open."
      }
    })
  end

  def gauge do
    section = @gauge["returnSection"]

    %{
      title: @gauge["canonicalInscriptioning"],
      source: @office,
      section: [section["fromThere"], section["towardTwo"]],
      stock: section["seatBack"],
      office: @gauge["sourceOffice"],
      fixed: @gauge["referenceOffice"]
    }
  end

  def signed_half do
    origin = Computatorium.registration().optics.finished_table
    [[_, _, near], [_, _, far]] = Computatorium.native_world()["eight"]
    [x, y, z] = origin
    points = [origin, [x, y, (near + far) / 2]]

    %{
      source: "Finished Table to the EIGHT midplane",
      a: points,
      b: Enum.map(points, &CardRelationings.point(&1, "B")),
      extent: (near + far) / 2 - z
    }
  end

  def flats do
    native = ProjectioningManifold.reliable()
    from = native["here"]
    toward = native["monitor"]
    hinge = native["guide"]["origin"]
    axis = native["guide"]["axis"]

    points =
      Enum.map(from["corners"], fn original ->
        [u, v, n] = CardThreshold.chart(original, hinge, from["basis"])
        prospect = FurnishingSurface.coupled_corner([u, v, n], hinge, from["basis"], @rise)
        reciprocal = CardRelationings.point(prospect, "B")
        returned = CardRelationings.native_point(reciprocal, "B")
        [p, q, r] = CardThreshold.chart(returned, hinge, from["basis"])
        restored = CardThreshold.resolve([p, q, r - @rise * q / 2], hinge, from["basis"])

        %{
          original: original,
          toward: add(hinge, RoomRibbon.rotate(sub(original, hinge), axis, -:math.pi() / 2)),
          prospect: prospect,
          reciprocal: reciprocal,
          returned: restored,
          residual: norm(sub(restored, original))
        }
      end)

    %{from: from, toward: toward, common_edge: native["seam"], rise: @rise, points: points}
  end
end
