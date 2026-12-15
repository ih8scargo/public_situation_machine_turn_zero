defmodule PublicSituationMachineTurnZero.Architecture.ResoundingReceiver do
  @moduledoc "Read the appointed centered comparison against the actual retained Gauge."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHarbor,
    CardRelationings,
    CardThreshold,
    Computatorium,
    NinthPerch,
    OperativeStringing,
    ProjectioningLaw,
    ProjectioningManifold,
    TwoZeroLocalities
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @appointment "de4a4d40636e8bf4478c39caf2dc9df5699e4be4 · CR-043-C"
  @seventh_source "9e2f7e4a9c45e0bd39c20de5a31bb16af4730793 · fitment-witness.json#/material/historicalUpper/pickup"
  @seventh [6, 4.1, -1]
  @midpoint_source "8bdf283b603b51015daf4bdc0f449924dfbb0239 · purchasing-witness.json#/fitment/centeredReceiver/twistControl"
  @mark_offset 0.32
  @pocket "rooming:pretend/01/pocketing/02"
  @address [0, 0]
  @tolerance 1.0e-9

  def read(transfer, turn, eye) do
    five = NinthPerch.read().optics.five_control.from
    structural = Computatorium.registration().optics.structural_table
    four = add(structural, scale(sub(five, structural), 1 / 1.5))
    %{face: face} = AtRestHarbor.four_reference([five, four, structural])
    direction = unit(sub(five, @seventh))

    glass =
      TwoZeroLocalities.filed_glass(%{
        "A" => %{"eye" => @seventh, "direction" => direction},
        "source" => @seventh_source
      })

    %{
      appointment: @appointment,
      five: %{
        source: "NinthPerch.read/0#/optics/five_control/from",
        a: five,
        b: CardRelationings.point(five, "B"),
        structural_table: structural
      },
      seventh: %{
        source: @seventh_source,
        a: @seventh,
        b: CardRelationings.point(@seventh, "B"),
        historical_seam_fraction: 1.25
      },
      five_comparison: %{
        glass: glass && glass.incidence,
        four: ProjectioningManifold.incidence(face, @seventh, direction),
        directed_projection: nil
      },
      gauge: gauge(transfer, turn, eye),
      historical_fitment: historical_fitment(),
      presentation: "RE-SOUNDING Cup UP OVER the Horn FROM HERE",
      motion: "FROM THIS ONE Tuple Ship TOWARD Standing FROM HERE",
      regarding:
        "FROM WITHIN THIS Tuple Ship TOWARD Standing FROM OUTING AMONG WITH THIS Tuple Ship FROM HERE",
      original_cup: CardThreshold.source()["tongue"]["cup"]["center"],
      mounting: nil
    }
  end

  defp historical_fitment do
    stock = [0.12, 0.02]
    corner_radius = norm([0.06, 0.01, 0])
    horn_radius = ProjectioningLaw.steering_column("A").bore_radius
    table = OperativeStringing.joint("A")

    %{
      source: "8c9c31b6feedec42094ec0d18a1829efcd23bf4c · CR-049 standing-witness.json",
      comparison: "Unchanged historical stock, centered and perpendicular",
      stock: stock,
      lower_three_occupied: table.lower.occupation,
      table_source: table.source,
      table_margin: table.centered_margin,
      horn_radius: horn_radius,
      horn_margin: horn_radius - corner_radius
    }
  end

  defp gauge(
         %{head: %{}} = transfer,
         %{
           "aperture" => @pocket,
           "address" => address,
           "plane" => %{"center" => center, "basis" => [_, _, normal], "corners" => corners}
         },
         %{
           "pocket" => @pocket,
           "address" => earlier_address,
           "A" => %{"eye" => prior_eye, "direction" => prior_direction}
         }
       )
       when address == @address and earlier_address == @address do
    direction = unit(sub(center, @seventh))
    a = ProjectioningManifold.incidence(corners, @seventh, direction)
    prior = ProjectioningManifold.incidence(corners, prior_eye, prior_direction)
    point_b = &CardRelationings.point(&1, "B")

    b =
      ProjectioningManifold.incidence(
        Enum.map(corners, point_b),
        point_b.(@seventh),
        vector_b(direction)
      )

    if center == transfer.charts["A"].head and centered?(a, center) and
         centered?(b, point_b.(center)) and centered?(prior, center) and
         a.signed < 0 and prior.signed > 0 and dot(normal, direction) < 0 do
      %{
        pocket: @pocket,
        address: @address,
        tail: transfer.terminal,
        from: transfer.head,
        a: a,
        b: b,
        prior_eye_signed: prior.signed,
        fixed_normal: %{a: normal, b: vector_b(normal)},
        material_presentation: %{
          a: orientation(transfer.charts["A"].head_basis, ProjectioningManifold.bearing_axis()),
          b:
            orientation(
              transfer.charts["B"].head_basis,
              vector_b(ProjectioningManifold.bearing_axis())
            )
        },
        intermediate_contacts: intermediate_contacts(center, hd(transfer.charts["A"].head_basis)),
        inverse_residual: norm(sub(CardRelationings.native_point(b.point, "B"), a.point))
      }
    end
  end

  defp gauge(_, _, _), do: nil

  defp centered?(%{inside: true, uv: uv, point: point, parameter: distance}, center) do
    distance > 0 and norm(sub(point, center)) < @tolerance and
      Enum.all?(uv, &(abs(&1 - 0.5) < @tolerance))
  end

  defp centered?(_, _), do: false

  defp intermediate_contacts(center, u) do
    directions = CardThreshold.source()["direction"]
    table = Computatorium.registration().optics.structural_table
    %{"from" => out, "bearing" => direction} = directions["out"]

    %{
      source: "035e9a8e2a0c9d1a1a45be3dc3b221401f2464d8 · CR-046 transverse-witness.json",
      hands:
        for {degrees, sign} <- [{90, 1}, {-90, -1}] do
          normal = scale(u, sign)
          incidence = dot(direction, normal)
          t = if abs(incidence) > @tolerance, do: dot(sub(center, out), normal) / incidence
          hit = if t, do: add(out, scale(direction, t))

          %{
            hand: degrees,
            normal_a: normal,
            normal_b: vector_b(normal),
            up: %{
              signed_offset: dot(sub(table, center), normal),
              parallel: abs(dot(directions["up"]["bearing"], normal)) <= @tolerance
            },
            out: %{
              incidence: incidence,
              parameter: t,
              within_native_one: not is_nil(t) and t >= 0 and t <= 1,
              a: hit,
              b: if(hit, do: CardRelationings.point(hit, "B"))
            }
          }
        end,
      bump_assignment: nil
    }
  end

  defp orientation([u, _, normal], axis) do
    %{
      axis: axis,
      original_normal: normal,
      midpoint_source: @midpoint_source,
      positive_mark_depth:
        dot(RoomRibbon.rotate(scale(u, @mark_offset), axis, :math.pi() / 2), normal),
      negative_mark_depth:
        dot(RoomRibbon.rotate(scale(u, @mark_offset), axis, -:math.pi() / 2), normal),
      rolled_u: RoomRibbon.rotate(u, axis, :math.pi()),
      rolled_normal: RoomRibbon.rotate(normal, axis, :math.pi())
    }
  end

  defp vector_b(vector) do
    sub(CardRelationings.point(vector, "B"), CardRelationings.point([0, 0, 0], "B"))
  end
end
