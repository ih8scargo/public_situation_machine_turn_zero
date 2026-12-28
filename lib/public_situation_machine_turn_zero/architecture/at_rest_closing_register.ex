defmodule PublicSituationMachineTurnZero.Architecture.AtRestClosingRegister do
  @moduledoc "Source-backed closing comparisons of the Groundward Post, shared floor and ceiling."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCornering,
    AtRestSeamRegarding,
    AtRestStanchion,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon
  import MaterialRibbon, only: [norm: 1, sub: 2]

  @commission "37af75ebac94e0fb1be1d264daa3441fb231368d"
  @ceiling 1.75

  def read(chart, reciprocal) do
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    [_, eye_y, eye_z] = eye = native.(reciprocal.symmetric_references.eye)
    [cx, _, cz] = native.(reciprocal.groundward.common_center)
    [x0, _, z0] = hd(reciprocal.groundward.here.corners) |> native.()
    [_, _, z1] = Enum.at(reciprocal.groundward.next.corners, 2) |> native.()
    [[a, _, _], [b, _, _]] = Enum.map(reciprocal.groundward.common_edge, native)
    [x_min, x_max] = Enum.sort([a, b])
    width = x_max - x_min
    center = sign.([cx, @ceiling, cz])
    origin = sign.(eye)
    ray = sub(center, origin)
    slope = (@ceiling - eye_y) / (cz - eye_z)
    shared_face = [[x_min, 0, cz], [x_max, 0, cz], [x_max, width, cz], [x_min, width, cz]]
    fixed = Computatorium.native_world()
    [foot, roof] = fixed["fixed"]["post"]
    rail = Computatorium.vertical_rail()
    water = AtRestCornering.water_table(chart)
    glass = fixed["stock"]["cb:glass"]["bounds"]
    [[_, low, rear], [_, _, front]] = glass
    [[_, table_bottom, _], [_, table_top, _]] = fixed["stock"]["cb:table"]["bounds"]

    %{
      authority: @commission,
      floor: %{
        source: reciprocal.groundward.source,
        here: reciprocal.groundward.here.corners,
        next: reciprocal.groundward.next.corners,
        shared_face: Enum.map(shared_face, sign),
        candidate_edges:
          Enum.zip_with(shared_face, tl(shared_face) ++ [hd(shared_face)], fn from, toward ->
            %{
              endpoints: Enum.map([from, toward], sign),
              inverse: Enum.map([toward, from], sign),
              direction: ClaspedSections.vector(sub(toward, from), chart),
              groundward_endpoints: Enum.map([from, toward], &(Enum.at(&1, 1) == 0)),
              supported_post: nil
            }
          end),
        length: z1 - z0,
        threes: Enum.map(0..4, &sign.([x0, 0, z0 + 3 * &1])),
        one_and_a_halves: Enum.map(0..8, &sign.([x0, 0, z0 + 1.5 * &1])),
        common_floor_center: reciprocal.groundward.common_center,
        fixed_six: reciprocal.groundward.native_six,
        reference_ones: reciprocal.groundward.reference_ones
      },
      post: %{
        source: "source-world.json#/fixed/post · Computatorium.vertical_rail/0",
        foot: sign.(foot),
        roof: sign.(roof),
        stanchion: AtRestStanchion.reference_line(chart),
        forward: Enum.map([foot, roof], sign),
        inverse: Enum.map([roof, foot], sign),
        native_inverse: Enum.map([roof, foot], &native.(sign.(&1))),
        normal: reciprocal.up,
        authored_rail_predecessors:
          Enum.map(
            rail.stations,
            &%{id: &1.id, predecessor: &1.predecessor, point: sign.(&1.point), source: &1.source}
          ),
        over_across_mate: nil,
        bottom_post_comparison: %{cited_values: [0.40, 0.04], ordered_physical_edges: nil},
        folder_file_source: "AtRestLive.conjoint_groundward/1 · Grounding.ordinary_resources/6",
        folder_world_point: nil,
        fitted_mount: nil
      },
      ceiling: %{
        source: "CR-292 closing PRINT · TWO · direct neutral Eye trial",
        proposed_fifth_point: center,
        trial_forward: [origin, center],
        coordinate_inverse: [center, origin],
        native_inverse: native.(center),
        ray: ray,
        slope_from_native_z: slope,
        near_monitor_reference: %{
          point: sign.([cx, eye_y + slope * (-1 - eye_z), -1]),
          signed_elevation_shortfall: @ceiling - (eye_y + slope * (-1 - eye_z))
        },
        glass: [
          glass_trial(glass, rear, origin, ray, chart),
          glass_trial(glass, front, origin, ray, chart)
        ],
        same_elevation_distinct_depths: %{
          cap: reciprocal.cap.face.corners,
          inclined_four: reciprocal.cap.inclined_center,
          lower_glass: Enum.map([rear, front], &sign.([cx, low, &1]))
        },
        water_table: Map.take(water, [:source, :structural, :finished, :normal, :thickness]),
        appointed_one: 1.10 * (1 - 1 / :math.sqrt(2)),
        qualified_needle_line: nil,
        actual_issuer: nil,
        actual_receiver: nil,
        actual_returning_light: nil,
        required:
          "File the held issuer and its same-occurrence finite face, depth and supported Fifth Point. Returning Light needs its own directed receiver-to-reference ray."
      },
      measures: %{
        monitor_cubical: AtRestSeamRegarding.prepared_monitor_entry(),
        ribbon_thickness: MaterialRibbon.new().thickness,
        table_stock_thickness: table_top - table_bottom,
        water_table_plane_thickness: water.thickness,
        seat_three_intervals: %{
          count: 3,
          length: 0.04,
          direction: ClaspedSections.vector([1, 0, 0], chart)
        },
        normalized_u: [0.48, 0.52],
        normalized_u_width: 0.52 - 0.48,
        quartered_sacral_depth: %{part: 0.175, sum: 4 * 0.175},
        summed_cap_comparison: %{part: 1.75, sum: 4 * 1.75},
        owner_bound_correspondence: nil
      }
    }
  end

  defp glass_trial([[x0, y0, _], [x1, y1, _]], depth, origin, ray, chart) do
    sign = &CardRelationings.point(&1, chart)
    corners = Enum.map([[x0, y0, depth], [x1, y0, depth], [x1, y1, depth], [x0, y1, depth]], sign)
    cut = ProjectioningManifold.finite_incidence(corners, origin, ray)
    [_, native_y, _] = CardRelationings.native_point(cut.point, chart)

    %{
      native_z: depth,
      face: corners,
      signed_normal: ProjectioningManifold.finite_basis(corners).normal,
      cut: cut,
      shortfall: y0 - native_y,
      original_reference_residual:
        norm(sub(sub(cut.point, Enum.map(ray, &(&1 * cut.parameter))), origin)),
      mounting: nil
    }
  end
end
