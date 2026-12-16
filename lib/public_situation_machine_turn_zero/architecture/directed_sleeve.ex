defmodule PublicSituationMachineTurnZero.Architecture.DirectedSleeve do
  @moduledoc "Signed section tests on the retained material. No fold angle or mounted sleeve is assumed."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CardRelationings,
    ClosingFraming,
    NinthPerch,
    ProjectioningManifold,
    StorybookingCourse
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  def read(turn, face, terminal, pointer, crossing) do
    with %{prepared: prepared, office: office} <- AtRestStorybooking.phase(turn),
         {:ok, %{"carried" => seventh, "fraction" => phase}} <- AtRestStorybooking.replay(turn),
         %{faces: [near, far]} <- crossing do
      plane = turn["plane"]
      sign = &CardRelationings.point(&1, face)
      section = Enum.map(seventh, sign)
      from = sign.(NinthPerch.origin())

      sixth =
        for office <- ClosingFraming.offices() do
          target = if face == "A", do: office.a, else: office.b
          test = trace(from, target.center, section, face)
          stop = ProjectioningManifold.incidence(target.corners, from, sub(target.center, from))

          %{
            office: office.key,
            toward: stop,
            finite: StorybookingCourse.through_section(from, section, target.corners),
            seventh: test,
            seventh_first:
              test.position == "through" and StorybookingCourse.position(stop) == "endpoint"
          }
        end

      # Pair the original ordered boundaries, never the optical aiming rays.
      toward =
        Enum.zip_with(Enum.map(plane["corners"], sign), section, &trace(&1, &2, section, face))

      lattice = Enum.zip_with(near, far, &trace(&1.signed, &2.signed, section, face))
      [leading, trailing] = terminal.carrier
      toes = Enum.zip_with(leading, trailing, &trace(&1, &2, section, face))
      interval = fn [a, b] -> trace(a, b, section, face) end

      %{
        phase: phase,
        prepared: prepared,
        office: office,
        turn: turn["index"],
        fashioning: sixth,
        regarding: toward,
        center:
          trace(
            sign.(plane["center"]),
            sign.(midpoint(hd(seventh), Enum.at(seventh, 2))),
            section,
            face
          ),
        toes: toes,
        lattice: lattice,
        road: interval.(terminal.road_comparison),
        pointer: if(pointer, do: interval.(pointer.segment)),
        mounted: nil
      }
    else
      _ -> nil
    end
  end

  defp midpoint(a, b), do: Enum.zip_with(a, b, &((&1 + &2) / 2))

  def trace(a, b, section, face) do
    forward = ProjectioningManifold.incidence(section, a, sub(b, a))
    back = ProjectioningManifold.incidence(section, b, sub(a, b))

    edge =
      is_map(forward) and not forward.inside and
        Enum.all?(forward.uv, &(&1 >= -1.0e-9 and &1 <= 1 + 1.0e-9))

    interval = if forward, do: StorybookingCourse.position(%{forward | inside: true})

    position =
      cond do
        norm(sub(a, b)) < 1.0e-9 ->
          "coincident"

        edge and interval == "beyond" ->
          "beyond"

        edge ->
          "boundary"

        true ->
          StorybookingCourse.position(forward)
      end

    error =
      if forward && back do
        native = CardRelationings.native_point(forward.point, face)

        Enum.max([
          norm(sub(CardRelationings.point(native, face), forward.point)),
          norm(sub(forward.point, back.point)),
          abs(forward.parameter + back.parameter - 1)
        ])
      end

    %{
      from: a,
      toward: b,
      position: position,
      interval: interval,
      near_edge: edge,
      hit: forward,
      inverse: error
    }
  end
end
