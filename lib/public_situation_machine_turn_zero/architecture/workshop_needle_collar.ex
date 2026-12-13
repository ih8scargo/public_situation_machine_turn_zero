defmodule PublicSituationMachineTurnZero.Architecture.WorkshopNeedleCollar do
  @moduledoc "Signed Workshop comparisons and the first finite dependency in the conjoint material course."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    SeatEqualization
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @inspection "../../../docs/architecture/inspectioning/one-working-machine/"
  @motor Path.expand(@inspection <> "motor-witness.json", __DIR__)
  @operating Path.expand(@inspection <> "operating-witness.json", __DIR__)
  @external_resource @motor
  @external_resource @operating

  @body @motor |> File.read!() |> Jason.decode!() |> Map.fetch!("composition")
  @stock @operating |> File.read!() |> Jason.decode!() |> Map.fetch!("assembly")
  @appointment "THIS ONE CONSTITUTIONING HUMAN–MACHINE PIECE"
  @resolutioned 35.264389683
  @prepared 45

  def read(cards, chart, needle) when chart in ["A", "B"] do
    seat = SeatEqualization.read(cards)
    [from, toward] = needle.chains.needle.path
    axis = needle.chains.needle.axis

    %{
      attachment: @appointment,
      chart: chart,
      cushion:
        Map.merge(needle.cushion, %{
          seat_taken: seat["taken"],
          occupied_travel: seat["airCourse"]["occupiedDisplacement"],
          transmission_ratio: seat["airCourse"]["transmissionRatio"],
          actual_transmission: seat["physicalTransmission"],
          loaded_center: nil,
          signed_loaded_axis: nil,
          comparisons: [
            comparison("Posterior at Cushion–Pan face", @body["contact"], from, toward, chart),
            comparison("Sacral PITTONING", @body["sacral"], from, toward, chart),
            comparison("Groundward axis foot", needle.origin.groundward, from, toward, chart)
          ]
        }),
      directed_extent: %{
        source: "Seat Cushion · paired HALF–HALF and elected ONE",
        basis: "Relative to the actual C when qualified",
        half: 0.5,
        plus: [scale(axis, -0.5), scale(axis, 0.5)],
        minus: [scale(axis, 0.5), scale(axis, -0.5)],
        one: norm(axis),
        loaded_center: nil
      },
      xt: %{
        first: needle.origin.first_xt,
        second: needle.origin.second_xt,
        mounted_joint: nil
      },
      cloth: %{
        source: "36513dcbb711cfb1cc5e28350d520916e5252a44",
        prepared_elevation: @prepared,
        appointed_seventh_elevation: @resolutioned,
        signed_elevation_difference: @resolutioned - @prepared,
        ordered_purchases: [1, 2, 3, 4],
        width_and_height: [0.96, 0.22],
        loaded_deformation: nil
      },
      approach: %{
        source: "operating-witness.json#/assembly/footings/0–1",
        comparisons:
          Enum.map(Enum.take(@stock["footings"], 2), fn stock ->
            %{
              source: stock["section"],
              center: CardRelationings.point(stock["contact"], chart),
              corners: Enum.map(stock["platform"], &CardRelationings.point(&1, chart)),
              phase: stock["phase"],
              prepared_margin: stock["footprintMargin"],
              supported_receiver: nil
            }
          end),
        first_bump: nil,
        wall: "RE-STEPPING Wall",
        reciprocal_office: "RE-STOMPING",
        terminal_wall_camera: nil
      },
      first_held:
        "Recover the loaded Needle section ON the Seat Cushion, occupied pressure and travel, signed axis and permitted sweep, and both mounted XT faces."
    }
  end

  defp comparison(office, native_point, first, second, chart) do
    {start, finish} =
      Enum.min_max_by([first, second], &Enum.at(CardRelationings.native_point(&1, chart), 1))

    vector = sub(finish, start)
    point = CardRelationings.point(native_point, chart)
    t = dot(sub(point, start), vector) / dot(vector, vector)
    projected = add(start, scale(vector, t))
    nearest_finite = add(start, scale(vector, min(1, max(0, t))))

    %{
      office: office,
      point: point,
      axis_parameter: t,
      axis_miss: norm(sub(point, projected)),
      segment_miss: norm(sub(point, nearest_finite)),
      finite_contact: t >= 0 and t <= 1 and norm(sub(point, projected)) <= 1.0e-9
    }
  end
end
