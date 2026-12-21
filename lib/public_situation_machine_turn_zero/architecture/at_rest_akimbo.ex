defmodule PublicSituationMachineTurnZero.Architecture.AtRestAkimbo do
  @moduledoc "The filed Hip–Sacral THREE and single-sided Pointing comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestTableGauge,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    ReciprocalRegistration,
    TransverseCircuit
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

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
        left: trial(reference, stock.upper, eye_a, sign, 1, 0),
        right: trial(reference, stock.upper, eye_a, sign, 0, 1)
      },
      advancement: %{
        source: "AtRestRestep.lock/3 → AtRestRestep.sweep/6",
        allowed_from_this_view: false,
        reason:
          "These single-sided previews do not elect a rectangular source-bound Cross. Use the existing signed originating Cross on Face A for the deliberate synthetic RE-STEP."
      }
    }
  end

  defp trial(reference, face, eye, sign, left, right) do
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
