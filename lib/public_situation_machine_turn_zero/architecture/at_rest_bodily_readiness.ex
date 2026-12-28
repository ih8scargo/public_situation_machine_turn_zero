defmodule PublicSituationMachineTurnZero.Architecture.AtRestBodilyReadiness do
  @moduledoc "Three directly available Regardings on one signed prepared Purchase."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestCenteredCourse,
    AtRestCenteredPurchase,
    AtRestHalfPassageway,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @modes ~w(zero within along)
  @ceiling 1.75
  @midpoint 1.275

  def read(touch, chart, choice, mode) when mode in @modes do
    p = AtRestHalfPassageway.centered_source()
    body = body(touch, chart)
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    thin = AtRestCenteredPurchase.finite_stock(p.point, p.direction, chart, 0.005)
    seam = AtRestCenteredPurchase.finite_stock(p.point, p.direction, chart, 0.020)

    {:ok,
     %{
       mode: mode,
       ready: @modes,
       occasion: touch["occasion"],
       identity: "Centered .01 on the original FIRST TOUCH",
       center: sign.(p.point),
       direction: vector.(p.direction),
       inverse: p.point,
       axial: axial(p, sign),
       thin: finite(thin),
       seam: finite(seam),
       controls: controls(p, thin, sign, vector),
       body: body,
       rooms: rooms(chart),
       pin: pin(p, choice && choice.elevation, sign),
       lower_control: pin(p, 1.17, sign),
       ceiling_addresses:
         Enum.map([0.520, 0.505, 0.500, 0.495, 0.480], &%{down: &1, elevation: @ceiling - &1}),
       collar_offset: %{
         above_trial_seam: @midpoint - (@ceiling - 0.480),
         below_seventh: 1.32 - @midpoint
       },
       measure: %{
         within: 0.09,
         already_counted: 0.01,
         companion: 0.09,
         along_sum: 0.10,
         contributions: [-0.005, 0.005],
         expenditure: 0
       },
       intervals: %{
         curved_overlap: p.terminal_chord,
         filed_straight: 0.055312777,
         shortfall: 0.045 - p.terminal_chord,
         excess: 0.055312777 - 0.045,
         excess_after_cent: 0.055312777 - 0.055,
         straight_binding: nil
       },
       caging: %{datum: nil, retaining_faces: nil, scale: nil},
       road: nil,
       actual_bodily_mount: nil,
       render: %{faces: thin.native_faces}
     }}
  end

  def read(_, _, _, nil), do: {:ok, nil}

  def read(_, _, _, _),
    do: {:error, "Choose TURN ZERO, WITHIN or ALONG WITH for PRETEND Regarding."}

  defp axial(p, sign) do
    Enum.map([0.455, 0.480, 0.495, 0.500, 0.505, 0.520, 0.545], fn address ->
      %{address: address, point: sign.(add(p.point, scale(p.direction, address - 0.5)))}
    end)
  end

  defp finite(stock) do
    [a, b] = stock.faces
    travel = if a.incidence && b.incidence, do: abs(a.incidence.parameter - b.incidence.parameter)

    %{
      normal: stock.square_normal,
      stock: stock.thickness,
      along: travel,
      faces: stock.faces,
      supported: nil
    }
  end

  defp controls(p, stock, sign, vector) do
    [face | _] = stock.native_faces
    [corner, adjacent | _] = face
    v = vector.(p.direction)
    origin = add(p.point, scale(p.direction, -0.5))
    grazing = add(corner, scale(p.direction, -0.5))
    outside = add(grazing, scale(unit(sub(corner, adjacent)), 0.10))
    face = Enum.map(face, sign)

    %{
      parallel:
        ProjectioningManifold.finite_incidence(
          face,
          sign.(origin),
          vector.(sub(adjacent, corner))
        ),
      grazing: ProjectioningManifold.finite_incidence(face, sign.(grazing), v),
      outside: ProjectioningManifold.finite_incidence(face, sign.(outside), v),
      reversed: ProjectioningManifold.finite_incidence(face, sign.(origin), scale(v, -1))
    }
  end

  defp pin(_, nil, _), do: nil

  defp pin(%{point: [x, y, z] = point, direction: [_, rise, _] = direction}, elevation, sign) do
    address = (elevation - y) / rise

    %{
      elevation: elevation,
      vertical: sign.([x, elevation, z]),
      signed_address: address,
      line: sign.(add(point, scale(direction, address))),
      inside: abs(address) <= 0.5,
      line_source: "Filed curved terminal and inherited tangent",
      vertical_source: "Detached native UP through P"
    }
  end

  defp body(touch, chart) do
    filed = AtRestBendingableOne.references("A").hips
    seated = get_in(touch, ["inauguralRegistrations", "pair", Access.at(0)])
    seat = get_in(seated, ["seat", "A"]) || filed.seat
    sacral = get_in(seated, ["sacral", "A"]) || filed.sacral
    [xt, yt] = filed.points
    original = [xt, sacral, yt]
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    plan = fn [x, _, z] -> [x, 0, z] end

    trials =
      Enum.map([-45, 0, 45], fn pitch ->
        read = AtRestCenteredCourse.hip_trial(%{points: original}, pitch, %{}, "A")
        [a, _, b] = read.out_reading.after
        mid = scale(add(a, b), 0.5)
        displacement = plan.(sub(mid, seat))
        span = norm(displacement)
        direction = unit(displacement)
        rise = Enum.at(sub(b, a), 1)
        cut = horizontal_cut(a, b, 1.23)

        %{
          pitch: pitch,
          hips: Enum.map([a, b], sign),
          midpoint: sign.(mid),
          displacement: vector.(displacement),
          span: span,
          plan_bearing: azimuth(displacement),
          minus: span - 0.01,
          plus: span + 0.01,
          minus_vector: vector.(sub(displacement, scale(direction, 0.01))),
          plus_vector: vector.(add(displacement, scale(direction, 0.01))),
          residual: span - 0.09,
          rise: rise,
          rise_excess: abs(rise) - 0.04,
          crossing: cut && %{cut | point: sign.(cut.point)},
          inverse: Enum.map(read.returned, sign),
          inverse_residual:
            Enum.zip_with(read.returned, original, &norm(sub(&1, &2))) |> Enum.max()
        }
      end)

    [negative, neutral, _] = trials
    hip_offset = plan.(sub(scale(add(xt, yt), 0.5), sacral))

    %{
      source: filed.source,
      seat: sign.(seat),
      sacral: sign.(sacral),
      eye: sign.(filed.eye),
      seated_source:
        if(seated, do: "Retained Seat and Sacral registration", else: "Prepared Seat reference"),
      quarter_seat: 0.7 / 4,
      sacral_setback: norm(plan.(sub(sacral, seat))),
      hip_half_span: norm(sub(yt, xt)) / 2,
      hip_offset: norm(hip_offset),
      hip_bearing: azimuth(hip_offset),
      neutral_delta: neutral.residual,
      trial_half_delta: neutral.residual / 2,
      pitch_difference: negative.rise_excess - neutral.residual,
      trials: trials
    }
  end

  defp azimuth([x, _, z]), do: :math.atan2(x, z) * 180 / :math.pi()

  defp horizontal_cut([_, y, _] = from, [_, yy, _] = toward, elevation) do
    if abs(yy - y) > 1.0e-9 do
      t = (elevation - y) / (yy - y)

      %{
        point: add(from, scale(sub(toward, from), t)),
        parameter: t,
        inside: t > 0 and t < 1,
        inverse: 1 - t
      }
    end
  end

  defp rooms(chart) do
    rows = ResponsiveApproach.source()["doors"]
    [a, b] = Enum.map([0, 4], &Enum.at(rows, &1)["bearing"])
    resultant = scale(add(a, b), 0.045)

    %{
      source: "ResponsiveApproach.source/0 · ROOMINGS /01 and /05 surveyed bearings",
      azimuths: [azimuth(a), azimuth(b)],
      reversal_delta: abs(azimuth(a) - azimuth(b) - 180),
      resultant: ClaspedSections.vector(resultant, chart),
      magnitude: norm(resultant)
    }
  end
end
