defmodule PublicSituationMachineTurnZero.Architecture.RoundaboutRegarding do
  @moduledoc "Native spatial Regarding and separately addressed Rail Line testimony."

  alias PublicSituationMachineTurnZero.Architecture.CardRelationings

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @rail_source "docs/architecture/inspectioning/machine-atlas/third/rail-source.json"
  @rail_path Path.expand("../../../" <> @rail_source, __DIR__)
  @external_resource @rail_path
  @rail @rail_path |> File.read!() |> Jason.decode!()
  @rail_addresses [0, 24, 48, 72, 96]
  @quarters [0, 24, 48, 72, 96, 120, 144]
  @epsilon 1.0e-9

  @doc "The archived remaining interval on the ordered Rail samples."
  def archived_remainder(chart) do
    first = Enum.at(@rail["samples"], 40)
    last = List.last(@rail["samples"])

    %{
      source: @rail_source,
      revision: @rail["revision"],
      interval: [first["id"], last["id"]],
      from: CardRelationings.point(first["point"], chart),
      toward: CardRelationings.point(last["point"], chart),
      developed: last["distance"] - first["distance"]
    }
  end

  @doc "Entire filed line for Regarding, including the destination beyond the five selected stations."
  def rail_path(chart),
    do: Enum.map(@rail["samples"], &CardRelationings.point(&1["point"], chart))

  # Preserve the filed tangent. The last sampled chord has a different sign
  # component and is not the derivative at the destination.
  def rail_destination(chart) when chart in ["A", "B"] do
    row = List.last(@rail["samples"])

    %{
      id: row["id"],
      point: CardRelationings.point(row["point"], chart),
      tangent:
        sub(
          CardRelationings.point(row["tangent"], chart),
          CardRelationings.point([0, 0, 0], chart)
        )
    }
  end

  def register(placed, native, seat) do
    origin = hd(placed)

    %{
      seat: seat,
      spatial:
        Enum.zip_with(placed, native.samples, fn point, sample ->
          %{a: point, developed: sample.address, chord: norm(sub(point, origin))}
        end),
      rail: register_rail(@rail["samples"], seat)
    }
  end

  def read(reference, chart) when chart in ["A", "B"] do
    seat = CardRelationings.point(reference.seat, chart)
    origin = hd(reference.spatial).a

    stations =
      reference.spatial
      |> Enum.with_index(fn point, i ->
        delta = sub(point.a, origin)
        signed = CardRelationings.point(point.a, chart)

        Map.merge(point, %{
          index: i,
          degrees: 3.75 * i,
          axial_a: Enum.at(delta, 1),
          regarded: signed,
          seat_offset: sub(signed, seat)
        })
      end)

    %{
      chart: chart,
      spatial_source: "operating-witness.json#/assembly/coil",
      quarters: @quarters,
      stations: stations,
      rail: reference.rail,
      junction: junction(reference, chart),
      next_landing: %{
        source: "flick-to-approach-v2 · NEXT APPROACHINGING LANDINGING",
        standing: "Historical Rail endpoint",
        receiving: nil,
        refusal:
          "The exact occupied transfer from the placed course to the next native Landing requires a measured receiving junction."
      },
      occupation: %{
        roller_feet: nil,
        continuing_line: nil,
        refusal:
          "COB Traversaling and material advance require the actual Roller Feet and continuing Line in the same fitted course."
      }
    }
  end

  defp junction(%{spatial: spatial, rail: %{destination: %{"point" => toward}}}, chart) do
    from = List.last(spatial).a
    point = &CardRelationings.point(&1, chart)

    %{
      placed_terminal: point.(from),
      rail_endpoint: point.(toward),
      signed_offset: sub(point.(toward), point.(from)),
      finite_entry: nil,
      support: nil,
      exit: nil
    }
  end

  defp junction(_, _), do: nil

  @doc "Check the exact Gallery map and the reciprocal inverse for every retained Rail row."
  def register_rail(rows, seat) do
    with true <- length(rows) == length(@rail["samples"]),
         true <- Enum.zip(rows, @rail["samples"]) |> Enum.all?(&registered_row?/1) do
      seat_b = CardRelationings.point(seat, "B")

      stations =
        for index <- @rail_addresses do
          %{"id" => id, "point" => point, "distance" => developed} = Enum.at(rows, index)
          b = CardRelationings.point(point, "B")

          %{
            id: id,
            a: point,
            b: b,
            seat_offset_a: sub(point, seat),
            seat_offset_b: sub(b, seat_b),
            developed: developed
          }
        end

      %{
        source: @rail_source,
        revision: @rail["revision"],
        count: length(rows),
        stations: stations,
        destination: Map.take(List.last(rows), ~w(id point distance))
      }
    else
      _ ->
        %{refusal: "A native Rail identity, oriented Gallery map or inverse does not reconcile."}
    end
  end

  defp registered_row?({%{"id" => id, "point" => point, "source" => [x, y, z]} = row, native}) do
    expected = [z + 0.4, y + 1.31, -x - 2.62]
    reversed = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")

    id == native["id"] && row == native && norm(sub(point, expected)) < @epsilon &&
      norm(sub(point, reversed)) < @epsilon
  end

  defp registered_row?(_), do: false
end
