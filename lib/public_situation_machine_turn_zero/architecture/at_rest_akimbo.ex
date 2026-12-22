defmodule PublicSituationMachineTurnZero.Architecture.AtRestAkimbo do
  @moduledoc "The filed Hip–Sacral THREE and single-sided Pointing comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestTableGauge,
    AtRestWedgingNeedle,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    GroundwardUpstanding,
    InscriptionResolution,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach,
    TransverseCircuit,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "8ca3b00bd3bd3c64c4d9691f4557f95e98cb18f9"
  @body_authority "3d6fb4e5626687e883b0189a161918ca784814de"

  def read(reading, chart) do
    %{left_hip: left, sacral: sacral, right_hip: right} =
      Enum.at(reading.motor_course.interfaces, 2).reference.landmarks

    lr = sub(left, right)
    normal = cross(sub(sacral, left), sub(right, left))
    u = unit(sub(sacral, left))
    n = unit(normal)
    basis = [u, unit(cross(n, u)), n]
    reference = Computatorium.reference()
    stock = FurnishingSurface.geometry(0)
    eye_a = CardRelationings.native_point(reading.conjoint_zero.upper.native_eye, chart)
    sign = &CardRelationings.point(&1, chart)
    local = fn point -> Enum.map(basis, &dot(sub(point, sacral), &1)) end

    registration =
      ReciprocalRegistration.initial()
      |> ReciprocalRegistration.command("plane", %{"plane" => "constitutional:HERE"})

    square = ReciprocalRegistration.read(registration).tamping

    tamp =
      registration
      |> ReciprocalRegistration.command("pose", %{"pose" => "tamp"})
      |> ReciprocalRegistration.read()
      |> Map.fetch!(:tamping)

    axis = sub(tamp.where, square.where)
    flat = Enum.find(TransverseCircuit.ordinary(chart, "forward").legs, &(&1.id == "flat"))
    return = Enum.find(TransverseCircuit.ordinary(chart, "reverse").legs, &(&1.id == "flat"))

    %{
      authority: @authority,
      chart: chart,
      body: %{
        authority: @body_authority,
        source: "AtRestConjoint.motor_course/2 · filed Hip–Sacral landmarks",
        order: ["L", "S", "R"],
        points: [left, sacral, right],
        left_minus_right: lr,
        area: norm(normal) / 2,
        basis: basis,
        origin: sacral,
        eye_in_triangle_frame: local.(reading.conjoint_zero.upper.native_eye),
        installed_pose: nil
      },
      holding: %{
        source: "Computatorium.reference/0 · working transverse Bar",
        bar: Enum.map(reference.bar, sign),
        native_marks: Enum.map(stock.native_bar, sign),
        marks_body_local: Enum.map(stock.native_bar, &local.(sign.(&1))),
        table_nozzle: sign.(AtRestTableGauge.table().finished_table),
        coupling: nil,
        required:
          "Supply the common signed Handle contact, load and axis between Table/Nozzle and both appointed Pointing ends."
      },
      tamping: %{
        source: "ReciprocalRegistration.read/1 · constitutional:HERE · Square and TAMP OUT",
        before: Enum.map(Enum.take(square.boundary, 4), sign),
        after: Enum.map(Enum.take(tamp.boundary, 4), sign),
        axis: ClaspedSections.vector(axis, chart),
        extent: norm(axis)
      },
      correspondence: %{
        source: "TransverseCircuit.ordinary/2 · CollarRegistration.prospective/3",
        forward: flat,
        reciprocal: return,
        appointed_side_to_xt_yt: nil
      },
      elections: %{
        left: trial(reference, stock.upper, eye_a, sign, :left),
        right: trial(reference, stock.upper, eye_a, sign, :right)
      },
      advancement: %{
        source: "AtRestRestep.lock/3 → AtRestRestep.sweep/6",
        allowed_from_this_view: false,
        reason:
          "These single-sided previews do not elect a rectangular source-bound Cross. Use the existing signed originating Cross on Face A for the deliberate synthetic RE-STEP."
      }
    }
  end

  def seam(reading, %{chart: chart, body: %{points: [xt, _, yt]}}, marks, cards) do
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    wedge = AtRestWedgingNeedle.wedge()
    [a, b] = wedge.seam
    axis = unit(sub(b, a))
    seat = reading.appointed_body.body.seat
    root = native.(seat)
    feet = Enum.map([xt, yt], &add(root, scale(axis, dot(sub(native.(&1), root), axis))))

    %{center: center, fixed_bearing: bearing} = hd(reading.motor_course.interfaces).reference
    here = ProjectioningManifold.reliable()["here"]["corners"]
    [p, q, r, s] = here
    fixed = Enum.map([a, b], sign)

    %{
      source: "AtRestWedgingNeedle.wedge/0 · reliable W S-E-A-M and separate Waistband",
      w_seam: fixed,
      w: scale(add(hd(fixed), List.last(fixed)), 0.5),
      working_waistband: Enum.map(Computatorium.reference().seam, sign),
      axes: %{
        seam: ClaspedSections.vector(axis, chart),
        up: ClaspedSections.vector([0, 1, 0], chart)
      },
      seat: seat,
      seat_line: Enum.map(feet, sign),
      hip_elevations: Enum.map([xt, yt], &(Enum.at(native.(&1), 1) - Enum.at(root, 1))),
      hip_offices: %{
        appointment: "XT toward YT · YT Hip UP OVER XT Hip",
        source: "issuecomment-7966872056 · Human handedness correction",
        points: %{xt: xt, yt: yt},
        signed_difference: sub(yt, xt),
        coupled_bar_purchase: nil
      },
      bar_course: bar_course(cards, chart),
      registry: %{
        center: center,
        direction: bearing,
        normalized_center: 0.50,
        outgoing_boundary: 0.52,
        authored_adjacency: ["Trailing 26", "Leading 27"],
        placeholders: [
          %{office: "HEAD UP", letter: "I11", proposed_eye: "I26"},
          %{office: "TAIL UP FOR DOWN", letter: "I16", proposed_eye: "I27"}
        ],
        civic_comparison: civic_toes(chart, center),
        mounted_stitch: nil
      },
      squares:
        Enum.map(CardRelationings.source()["squares"], fn square ->
          %{id: square["id"], corners: Enum.map(Enum.take(square["boundary"], 4), sign)}
        end),
      diagonals: Enum.map([[p, r], [q, s]], &Enum.map(&1, sign)),
      halves: GroundwardUpstanding.plate(chart).prepared_step,
      lip_discrepancy: wedge.lip_discrepancy,
      marks: %{cob: marks.cob, bar: marks.bar, acquired: marks.acquired},
      netting: netting(chart, marks.cob)
    }
  end

  defp bar_course(cards, chart) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    reference = Computatorium.reference()
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    original = Enum.map(proposal["wedgings"], &CardRelationings.point(&1["center"], chart))

    [push, pull] =
      for {lock, station, order} <- [{"from", 1, :approaching}, {"toward", -1, :returning}] do
        elected = %{pose | curvature_lock: lock, bar_scan: station}
        curve = TransverseRegarding.locked_curve(reference, elected, proposal, chart)
        path = Map.fetch!(curve, order)
        inverse_angle = -curve.degrees * :math.pi() / 180

        inverse =
          Enum.map(path, fn point ->
            add(curve.held, RoomRibbon.rotate(sub(point, curve.held), curve.axis, inverse_angle))
          end)

        expected = if(order == :approaching, do: original, else: Enum.reverse(original))

        %{
          lock: lock,
          station: station,
          source: curve.source,
          axis: curve.axis,
          degrees: curve.degrees,
          held: curve.held,
          path: path,
          inverse: inverse,
          residual: Enum.zip_with(inverse, expected, &norm(sub(&1, &2))) |> Enum.max()
        }
      end

    %{
      push: push,
      pull: pull,
      exchanged_end_residual:
        Enum.zip_with(Enum.reverse(push.path), pull.path, &norm(sub(&1, &2))) |> Enum.max()
    }
  end

  defp civic_toes(chart, u13) do
    [first, second] =
      for index <- [11, 16] do
        cage = InscriptionResolution.curved_cage("inscription-letter-#{index}")["native"]

        for {toe, source, frame} <- [
              {"leading", "leadingToe", "from"},
              {"trailing", "trailingToe", "toward"}
            ] do
          address = cage[frame]["address"]
          point = CardRelationings.point(cage[source], chart)
          axes = Enum.map(cage[frame]["basis"], &ClaspedSections.vector(&1, chart))

          %{
            letter: index,
            toe: toe,
            address: address,
            point: point,
            axes: axes,
            offset_to_u13: sub(u13, point)
          }
        end
      end

    middle = sub(hd(second).point, List.last(first).point)

    %{
      source: "InscriptionResolution.curved_cage/1 · independent civic I11 and I16",
      toes: first ++ second,
      interior_displacement: middle,
      separation: norm(middle)
    }
  end

  defp netting(chart, %{point: from, tip: tip}) do
    sign = &CardRelationings.point(&1, chart)
    direction = sub(tip, from)

    sections =
      Enum.map(CardThreshold.source()["bellows"], fn frame ->
        opening = Enum.map(Enum.take(frame["opening"], 4), sign)
        hit = ProjectioningManifold.incidence(opening, from, direction)

        %{
          angle: frame["angle"],
          center: sign.(frame["reference"]),
          opening: opening,
          hit: hit,
          finite_forward: match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, hit),
          reverse: ProjectioningManifold.incidence(opening, tip, scale(direction, -1))
        }
      end)

    %{
      source: "CardThreshold.source/0 · twentieth-c-relationings.json#/bellows",
      sections: sections,
      flat_reference: hd(sections).opening,
      directed_tip: [from, tip],
      inverse_tip: [tip, from],
      civic_control: civic_ground_control(sign),
      fitted_clearance: nil,
      capture: nil
    }
  end

  defp civic_ground_control(sign) do
    [path | _] = CivicInstrument.source()["card"]["paths"]

    first_ground =
      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.with_index()
      |> Enum.find_value(fn {[[_, y, _] = from, [_, z, _] = toward], segment} ->
        if y > 0 and z <= 0 do
          t = y / (y - z)

          %{
            segment: segment,
            point: sign.(add(from, scale(sub(toward, from), t))),
            t: t,
            inverse_t: 1 - t
          }
        end
      end)

    %{
      source: "civic-registration.json#/card/paths/0",
      samples: length(path),
      first_ground: first_ground
    }
  end

  defp trial(reference, face, eye, sign, side) do
    samples =
      for index <- 0..8 do
        station = index / 8
        [left, right] = if(side == :left, do: [station, 0], else: [0, station])
        sample(reference, face, eye, sign, left, right)
      end

    fields = [:stations, :fold_degrees, :corners, :corner_error, :finite_cut, :inverse_residual]
    Map.put(List.last(samples), :sweep, Enum.map(samples, &Map.take(&1, fields)))
  end

  defp sample(reference, face, eye, sign, left, right) do
    result = AtRestOnOn.wall_registration(reference, left, right, face, eye)
    registration = result.registration

    %{
      source: "AtRestOnOn.wall_registration/5 · FurnishingSurface.geometry(0).upper",
      stations: result.stations,
      fold_degrees: result.degrees,
      corners: Enum.map(result.corners, sign),
      restored: Enum.map(result.inverse, sign),
      common: registration.common,
      differential: registration.differential,
      corner_error: registration.corner_error,
      grip_margins: registration.margins,
      inverse_residual: registration.residual,
      finite_cut: registration.cuts,
      operative_receipt: nil
    }
  end
end
