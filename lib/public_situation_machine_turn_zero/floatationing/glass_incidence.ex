defmodule PublicSituationMachineTurnZero.Floatationing.GlassIncidence do
  @moduledoc "Retained 90544 Projectioning, the EYE BAR FOR REGARDING, and a separately aimed Ray comparison at finite Glass."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestScene,
    CardRelationings,
    CivicInstrument,
    Computatorium,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Floatationing.{Commissioning90544, FiveBend, LatticeCourse}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2, scale: 2]

  def read do
    beam =
      Enum.find(
        Commissioning90544.witness()["lighting"]["beams"],
        &(&1["id"] == "LIGHT/forward-side/retained")
      )

    [ray | _] = beam["rays"]
    world = Computatorium.native_world()
    stock = world["stock"]["cb:glass"]
    [lower, _] = world["eight"]
    [[left, down, front], [right, up, back]] = stock["bounds"]
    face = [[left, down, front], [right, down, front], [right, up, front], [left, up, front]]
    basis = ProjectioningManifold.finite_basis(face)
    projection = arm(ray["origin"], ray["target"], face)
    eye = CivicInstrument.source()["registration"]["eye"]
    trial = arm(eye, projection.cut.point, face)
    instrument = AtRestScene.read().things |> Map.new(&{&1.id, &1}) |> AtRestOnOn.instrument()
    filed_eye = instrument.eye
    eye_cut = ProjectioningManifold.incidence(face, filed_eye.origin, filed_eye.direction)
    bar = Map.take(instrument.bar, [:id, :source, :endpoints])

    %{
      source: beam["id"] <> " · ray 0 · commissioning-90544.json",
      face: ray["Glass"]["id"],
      revision: stock["revision"],
      outline: face,
      projectioning: projection,
      inscriptions: %{
        projectioning: "THIS ONE EX-TENTION-ING LINE FOR PROJECTIONING",
        eye_bar: "THIS ONE EYE BAR FOR REGARDING"
      },
      eye_bar: Map.put(bar, :mounted, false),
      filed_eye: %{
        source: filed_eye.source,
        glass_cut: eye_cut,
        finite_glass_hit: match?(%{inside: true, parameter: t} when t > 0, eye_cut),
        meeting: false
      },
      aimed_i: trial,
      bend:
        FiveBend.read(face, basis, filed_eye, eye_cut, projection.cut.point, (back - front) / 2),
      glyphs: FiveBend.marks(),
      courses: %{
        light: LatticeCourse.trace(projection.origin, ray["first_opaque"]["point"], lower),
        aimed: LatticeCourse.trace(trial.origin, trial.cut.point, lower),
        filed_eye: LatticeCourse.trace(filed_eye.origin, eye_cut.point, lower)
      },
      parallel_miss: ProjectioningManifold.incidence(face, eye, [1, 0, 0]) == nil,
      filed_residual: norm(sub(projection.cut.point, ray["Glass"]["point"])),
      trial_residual: norm(sub(projection.cut.point, trial.cut.point)),
      stop: ray["first_opaque"],
      receives: ray["receives"],
      cells:
        Enum.map(ray["cells"], fn [from, cell, toward, _] ->
          %{cell: cell, from: from, toward: toward}
        end),
      charts:
        Map.new(["A", "B"], fn chart ->
          sign = &CardRelationings.point(&1, chart)
          signed_origin = sign.(hd(face))

          {chart,
           %{
             face: Enum.map(face, sign),
             basis:
               Enum.map([basis.u, basis.v, basis.normal], fn axis ->
                 sub(sign.(Enum.zip_with(hd(face), axis, &Kernel.+/2)), signed_origin)
               end),
             projectioning: signed_arm(projection, sign),
             eye_bar: Enum.map(bar.endpoints, sign),
             filed_eye: %{
               origin: sign.(filed_eye.origin),
               direction:
                 sub(sign.(add(filed_eye.origin, filed_eye.direction)), sign.(filed_eye.origin))
             },
             aimed_i: signed_arm(trial, sign),
             return: sign.(projection.cut.point)
           }}
        end)
    }
  end

  defp arm(origin, target, face) do
    direction = sub(target, origin)
    cut = ProjectioningManifold.incidence(face, origin, direction)

    %{
      origin: origin,
      target: target,
      direction: direction,
      cut: cut,
      extent: norm(sub(cut.point, origin))
    }
  end

  defp signed_arm(arm, sign) do
    origin = sign.(arm.origin)
    direction = sub(sign.(arm.target), origin)

    %{
      origin: origin,
      direction: direction,
      reverse: scale(direction, -1),
      cut: sign.(arm.cut.point)
    }
  end
end
