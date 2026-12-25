defmodule PublicSituationMachineTurnZero.Floatationing.GlassIncidence do
  @moduledoc "Retained 90544 Projectioning and a separately aimed I comparison at finite Glass."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    Computatorium,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Floatationing.Commissioning90544

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, scale: 2]

  def read do
    beam =
      Enum.find(
        Commissioning90544.witness()["lighting"]["beams"],
        &(&1["id"] == "LIGHT/forward-side/retained")
      )

    [ray | _] = beam["rays"]
    stock = Computatorium.native_world()["stock"]["cb:glass"]
    [[left, down, front], [right, up, _]] = stock["bounds"]
    face = [[left, down, front], [right, down, front], [right, up, front], [left, up, front]]
    basis = ProjectioningManifold.finite_basis(face)
    projection = arm(ray["origin"], ray["target"], face)
    eye = CivicInstrument.source()["registration"]["eye"]
    trial = arm(eye, projection.cut.point, face)

    %{
      source: beam["id"] <> " · ray 0 · commissioning-90544.json",
      face: ray["Glass"]["id"],
      revision: stock["revision"],
      outline: face,
      projectioning: projection,
      aimed_i: trial,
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
