defmodule PublicSituationMachineTurnZero.Architecture.RoundaboutPlan do
  @moduledoc "Read-only horizontal registration of the finished rim and RoomToyBox reference paths."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ResponsiveApproach}
  alias PublicSituationMachineTurnZero.Workshop.RoomToyBox

  @composition Path.expand(
                 "../../../docs/architecture/inspectioning/one-working-machine/composition.json",
                 __DIR__
               )
  @external_resource @composition
  @rim @composition
       |> File.read!()
       |> Jason.decode!()
       |> Map.fetch!("things")
       |> Enum.find(&(&1["id"] == "roundabout-gallery"))

  @tracking RoomToyBox.tracking_reference()

  def read do
    %{
      three: three,
      four: four,
      forward: forward,
      across: across,
      outer_points: outer,
      inner: inner,
      gauge4: gauge4,
      within_points: diagonal
    } = @tracking

    [rim] = @rim["paths"]
    samples = Enum.drop(rim, -1)
    center = samples |> Enum.zip() |> Enum.map(&(Enum.sum(Tuple.to_list(&1)) / length(samples)))

    planar_radius = fn [x, _, z] ->
      [cx, _, cz] = center
      :math.sqrt((x - cx) ** 2 + (z - cz) ** 2)
    end

    [_, left, right, _] = outer
    radius = planar_radius.(hd(rim))

    %{
      source: "composition.json#/things/roundabout-gallery + RoomToyBox.tracking_reference/0",
      center: center,
      anchor: @rim["anchor"],
      radius: radius,
      rim: rim,
      pad: Enum.max([radius | Enum.map(outer ++ inner ++ diagonal, planar_radius)]),
      three: three,
      four: four,
      across: across,
      forward: forward,
      purchasing: [left, right],
      chart: CardRelationings.source()["chart"],
      doors: ResponsiveApproach.source()["doors"],
      courses: [
        %{id: "Outer U", source: "A04:u-outer/three-edge-excerpt", points: outer},
        %{id: "Inner U", source: gauge4.id, points: inner},
        %{id: "U within U", source: "A04:u-within-u/diagonal", points: diagonal}
      ]
    }
  end
end
