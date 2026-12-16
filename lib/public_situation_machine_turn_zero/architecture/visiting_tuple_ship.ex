defmodule PublicSituationMachineTurnZero.Architecture.VisitingTupleShip do
  @moduledoc "Re-seat at THIS profile's native Eye and Light. Test each finite cut separately."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    SeatEqualization,
    EmbodiedRegarding,
    NinthPerch,
    ProjectioningManifold,
    StorybookingCourse,
    ReciprocalWedging,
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
      basis = Enum.map(plane["basis"], &ClaspedSections.vector(&1, face))
      # All three native hip sections share the same sacral vertex.
      # Measure them as issued, without extending the Groundward shaft.
      [[left, _, far], [right, top, near]] =
        SeatEqualization.read(cards)["airCourse"]["cushionTrial"]

      cushion = [[left, top, far], [right, top, far], [right, top, near], [left, top, near]]

      hips =
        Enum.map(body["hipSections"], fn section ->
          vertices = section["vertices"]
          native = Enum.map(vertices, &CardRelationings.native_point(&1, face))
          local = Enum.map(vertices, &CardThreshold.chart(&1, center, basis))
          gap = Enum.map(native, fn [_, y, _] -> top - y end)

          %{
            source: section["materialAddress"],
            native: native,
            receiver: local,
            upper_clearance: Enum.min_max(gap) |> Tuple.to_list(),
            inverse:
              Enum.zip_with(vertices, local, fn p, q ->
                norm(sub(p, CardThreshold.resolve(q, center, basis)))
              end)
              |> Enum.max()
          }
        end)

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
             receiver_origin: CardThreshold.chart(origin, center, basis),
             direction: ray["direction"],
             native: [CardRelationings.native_point(origin, face), plane["center"]],
             aimed: hit.(screen),
             retained: ProjectioningManifold.incidence(screen, origin, ray["direction"]),
             seventh: passage,
             openings: cuts,
             seventh_position: StorybookingCourse.position(passage),
             through_seventh: StorybookingCourse.position(passage) == "through",
             through_perch: Enum.all?(cuts, &(StorybookingCourse.position(&1) == "through")),
             visible:
               if(carried, do: StorybookingCourse.visible(origin, carried, openings, face)),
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
        wedging: ReciprocalWedging.read(perch, body, rays, carried, face),
        receiver_center: center,
        receiver_basis: basis,
        sections: hips,
        cushion: cushion,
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
end
