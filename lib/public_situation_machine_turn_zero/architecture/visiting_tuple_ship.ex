defmodule PublicSituationMachineTurnZero.Architecture.VisitingTupleShip do
  @moduledoc "Re-seat at THIS profile's native Eye and Light. Test each finite cut separately."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    EmbodiedRegarding,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  def regard(cards, face, plane, sleeve) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    with locality when is_binary(locality) <- pose.locality,
         %{locality: ^locality} = seated <-
           ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => locality}) do
      body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, face)
      perch = NinthPerch.read()
      point = &CardRelationings.point(&1, face)
      polygon = &Enum.map(&1, point)
      openings = Enum.map(perch.aperture ++ [perch.eighth], polygon)
      screen = polygon.(plane["corners"])
      carried = sleeve && polygon.(sleeve)
      center = point.(plane["center"])

      rays =
        for office <- ~w(eye light), into: %{} do
          ray = body[office]
          origin = ray["origin"]
          toward = sub(center, origin)
          hit = &ProjectioningManifold.incidence(&1, origin, toward)
          cuts = Enum.map(openings, hit)
          passage = if carried, do: hit.(carried)

          {office,
           %{
             origin: origin,
             direction: ray["direction"],
             native: [CardRelationings.native_point(origin, face), plane["center"]],
             aimed: hit.(screen),
             retained: ProjectioningManifold.incidence(screen, origin, ray["direction"]),
             seventh: passage,
             openings: cuts,
             through_seventh: finite?(passage),
             through_perch: Enum.all?(cuts, &finite?/1),
             projection:
               if(carried,
                 do:
                   Enum.map(carried, fn p ->
                     ProjectioningManifold.incidence(screen, origin, sub(p, origin))
                   end)
               )
           }}
        end

      %{
        rays: rays,
        pivot: pose.human_pivot,
        distance: norm(sub(rays["eye"].origin, rays["light"].origin)),
        seated: Map.take(seated, [:locality, :phase]),
        sacral: body["sacral"],
        common: body["cross"],
        reference: perch.source
      }
    else
      _ -> nil
    end
  end

  defp finite?(%{inside: true, parameter: t}) when t > 0 and t <= 1, do: true
  defp finite?(_), do: false
end
