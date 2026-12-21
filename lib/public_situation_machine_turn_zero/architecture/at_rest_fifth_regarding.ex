defmodule PublicSituationMachineTurnZero.Architecture.AtRestFifthRegarding do
  @moduledoc "Synthetic Storybooking and finite FIFTH source comparisons in the existing Regard."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    FurnishingSurface,
    ProjectioningManifold,
    RetainedFifth,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, SnailBody}
  import MaterialRibbon, only: [cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "39ae83b03267b0f4552dd417918e2a01ab66e07c"

  def read(%{chart: chart, seam_regarding: seam, motor_course: motor} = reading, cards) do
    turn = TheatreStanding.current_turn(cards)

    standing = [
      %{owner: "Synthetic A", locality: "A's TupleShip", cob: "A's own COB"},
      %{owner: "Synthetic B", locality: "B's TupleShip", cob: "B's own COB"}
    ]

    stock = get_in(Enum.at(seam.plates, 4), [:evidence])
    [_, zero, sacral, transmission, ground, _, continuity] = motor.interfaces

    views = [
      {"01", "ONE ordinary Coming-Aboard",
       %{
         source: "Ordinary NINTH entrance · Grounding.situation_pathway/5",
         standing: standing,
         offered_regard: nil,
         received_regard: nil,
         story:
           "A may furnish a particular Regarding. B approaches the Bobbing Thing from B's own Perch. B's own COB may point toward an authorized source."
       }},
      {"02", "Synthetic Registrationing",
       registration(chart, Enum.at(reading.oag_regarding.studies, 1).evidence)},
      {"03", "A–B–A Resounding",
       %{
         source: "Grounding.situation_pathway/5 · read, offer, receive, withdrawal",
         ordinary_pocketings: "Stay with their originating TupleShip.",
         standing: standing,
         order: [
           "A offers",
           "B independently receives within scope",
           "A separately receives a permitted Return"
         ],
         authorized_exchange: nil,
         current_consent: nil,
         return_receipt: nil,
         held_requirements: [
           "Current authenticated recipient and source",
           "Separate reciprocal permission",
           "Current expiry and withdrawal check"
         ]
       }},
      {"04", "Seated sources and finite .04 incidence", incidence(reading, stock, chart)},
      {"05", "Sailcloth, Sounding Cup and Valve–Collar",
       %{
         source: transmission.source,
         prepared_needle: transmission.reference.trial_forward,
         reverse: transmission.reference.trial_reverse,
         residual: transmission.reference.inverse_residual,
         cloth: transmission.reference.cloth,
         physical_cup_receiver: nil,
         loaded_joint: nil,
         reciprocal_material_receipt: nil
       }},
      {"06", "Bellows FOUR and FIFTH OUT", fifth(cards, turn, chart)},
      {"07", "JANUSITE and Footing curvature", curvature(chart)},
      {"08", "ONE Diorama from Groundward",
       %{
         groundward: ground.reference,
         seat_and_body: sacral.reference.landmarks,
         zero: zero.reference,
         table: Enum.at(seam.plates, 12).evidence.table,
         folder: Enum.at(seam.plates, 2).evidence.square,
         continuity: continuity.reference,
         read_only: true
       }}
    ]

    %{
      authority: @authority,
      chart: chart,
      units: "EX-TENT; curvature in inverse EX-TENT",
      synthetic: true,
      share: nil,
      motor_turned: false,
      studies:
        Enum.map(views, fn {id, title, evidence} ->
          %{id: id, title: title, evidence: evidence}
        end)
    }
  end

  defp registration(chart, %{basis: basis, controls: [east | _]}) do
    # Arbitrary fixture-local displacement and heading. Neither originates in a device sample.
    position = [0.25, 0, 1]
    heading = [1, 0, 0]
    signed_position = CardRelationings.point(position, chart)
    signed_heading = ClaspedSections.vector(heading, chart)
    returned_position = CardRelationings.native_point(signed_position, chart)
    origin = CardRelationings.native_point([0, 0, 0], chart)
    returned_heading = sub(CardRelationings.native_point(signed_heading, chart), origin)

    %{
      source: "Synthetic local fixture · CardRelationings point map and OAG direction basis",
      local_position: position,
      local_heading: heading,
      signed_position: signed_position,
      signed_heading: signed_heading,
      returned_position: returned_position,
      returned_heading: returned_heading,
      heading_basis: Map.take(basis, [:east, :north, :up]),
      heading_comparison: Map.take(east.bearing, [:native_azimuth, :preview_azimuth, :elevation]),
      position_residual: norm(sub(position, returned_position)),
      heading_residual: norm(sub(heading, returned_heading)),
      terrestrial_position: nil,
      terrestrial_transform: nil,
      validity: "Fixture only; no device sample or timestamp",
      synthetic_uncertainty: 0.05,
      confirmed: false,
      publication_preview: %{precision: nil, recipient: nil, duration: nil},
      published: false
    }
  end

  defp incidence(reading, stock, chart) do
    eye = reading.ray_line.regarding
    light = reading.ray_line.projectioning
    [mouth, toward | _] = voice_path = hd(CardThreshold.source()["paths"]["c-voice"])
    signed_mouth = CardRelationings.point(mouth, chart)

    voice = %{
      origin: signed_mouth,
      direction: sub(CardRelationings.point(toward, chart), signed_mouth),
      path: Enum.map(voice_path, &CardRelationings.point(&1, chart))
    }

    rays = [{"Eye", eye}, {"Light", light}, {"Voicing comparison", voice}]

    surfaces =
      for part <- [stock.monitor, stock.glass],
          {indices, plane} <- [{[0, 2, 6, 4], "lower Z"}, {[1, 5, 7, 3], "upper Z"}] do
        corners = Enum.map(indices, &Enum.at(part.corners, &1))
        readings = Map.new(rays, fn {name, ray} -> {name, ray_hit(corners, ray)} end)

        %{
          source: part.source,
          face: plane,
          corners: corners,
          hits: readings,
          eye_to_voicing: hit_delta(readings["Eye"], readings["Voicing comparison"])
        }
      end

    %{
      eye: Map.take(eye, [:origin, :direction]),
      light: Map.take(light, [:origin, :direction]),
      voicing: voice,
      surfaces: surfaces,
      stock: %{ribbon: 0.04, open_axial: 0.015, excess: 0.025},
      clearance: nil,
      supported_wedging: nil
    }
  end

  defp ray_hit(corners, ray) do
    with %{parameter: t, point: point} = hit <-
           ProjectioningManifold.incidence(corners, ray.origin, ray.direction) do
      reverse = ProjectioningManifold.incidence(corners, ray.origin, scale(ray.direction, -1))

      %{
        parameter: t,
        point: point,
        uv: hit.uv,
        signed: hit.signed,
        forward_inside: t > 0 and hit.inside,
        reverse_parameter: reverse.parameter,
        inverse_residual: norm(sub(point, reverse.point))
      }
    end
  end

  defp hit_delta(%{forward_inside: true, point: eye}, %{forward_inside: true, point: voice}) do
    forward = sub(voice, eye)
    %{forward: forward, reverse: scale(forward, -1)}
  end

  defp hit_delta(_, _), do: nil

  defp fifth(cards, turn, chart) do
    source = FurnishingSurface.fifth_projection()
    proposal = FurnishingSurface.ordinary_proposal(cards)
    retained = RetainedFifth.read(cards, turn, chart)
    signed = &CardRelationings.point(&1, chart)
    offset = ClaspedSections.vector(source.offset, chart)
    start = signed.(source.table.center)
    point = signed.(source.point)
    returned = sub(point, offset)
    bellows = Enum.at(CardThreshold.source()["bellows"], cards["slice"] || 0)

    %{
      source: "FurnishingSurface.fifth_projection/0 · RetainedFifth.read/3",
      bellows: %{
        source: "CardThreshold.source/0#/bellows",
        section: bellows["index"],
        projection_axis: ClaspedSections.vector(source.axis, chart),
        sight: Enum.map(bellows["sight"], signed),
        comparator: Enum.map(bellows["comparator"], signed)
      },
      surrounding_four: Enum.map(get_in(proposal, ["plane", "corners"]) || [], signed),
      retained_four: get_in(retained, [:purchase, "four"]),
      reference: %{
        from: start,
        toward: point,
        forward: offset,
        reverse: scale(offset, -1),
        tangent: unit(offset),
        axis: ClaspedSections.vector(source.axis, chart),
        angle_radians: source.angle,
        returned: returned,
        inverse_residual: norm(sub(returned, start))
      },
      actual_fifth: get_in(retained, [:purchase, "fifthPoint"]),
      actual_support: nil
    }
  end

  defp curvature(chart) do
    source = SnailBody.reference_arc()
    [a, b, c] = points = Enum.map(Enum.slice(source.samples, 23, 3), & &1.point)
    ab = sub(b, a)
    bc = sub(c, b)
    ac = sub(c, a)
    area_vector = cross(ab, bc)
    denominator = norm(ab) * norm(bc) * norm(ac)

    %{
      source: source.version,
      stations: [23, 24, 25],
      points: Enum.map(points, &CardRelationings.point(&1, chart)),
      tangent: ClaspedSections.vector(unit(ac), chart),
      binormal: ClaspedSections.vector(unit(area_vector), chart),
      reference_curvature: 2 * norm(area_vector) / denominator,
      lattice_join: nil,
      occupied_clearance: nil,
      material_curvature_binding: nil
    }
  end
end
