# Run from the unchanged native checkout with mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  CivicInstrument,
  EmbodiedRegarding,
  OriginatingStanding,
  ProjectioningManifold,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

revision = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^revision = String.trim(head)

origin = OriginatingStanding.read()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
world = VolumetricStanding.registration()
cross_center = CivicInstrument.source()["cross"]["point"]
eye = body["eye"]["origin"]
aim_at_center = unit(sub(cross_center, eye))
native_direction = unit(body["eye"]["direction"])

native_hit =
  ProjectioningManifold.incidence(
    [[2, 1.4, -1], [4, 1.4, -1], [4, 3.4, -1], [2, 3.4, -1]],
    eye,
    native_direction
  )

ray = world["axial"]["ray"]
length = norm(sub(cross_center, eye))
axle = world["axial"]["stock"]
zero = [3, 0, -2]
crossing_return = norm(sub(add(eye, scale(aim_at_center, length)), cross_center))
true = crossing_return < 1.0e-9
true = world["axial"]["referenceRayThroughBore"]
false = world["axial"]["reverseControl"]
false = world["axial"]["exteriorControl"]
nil = world["axial"]["commonMount"]

# A pivot is separately observable for every held-pair choice. Establish the
# invariant on a deliberately off-center point using the native rotation operator.
origins = [[-2, 1, 0], [0, 0, 0], [3, -1, 0]]
point = [0.23, -0.37, 0.12]
basis = [0, 0, 1]
rotate = &PublicSituationMachineTurnZero.Workshop.RoomRibbon.rotate(&1, basis, &2)
angle = :math.pi() / 7

arrangements =
  for free <- 0..2 do
    before = Enum.map(origins, &add(&1, point))
    center = Enum.at(origins, free)
    after_pivot = List.replace_at(before, free, add(center, rotate.(point, angle)))
    returned = add(center, rotate.(sub(Enum.at(after_pivot, free), center), -angle))
    held = Enum.reject(0..2, &(&1 == free))
    true = Enum.all?(held, &(Enum.at(before, &1) == Enum.at(after_pivot, &1)))
    change = norm(sub(Enum.at(before, free), Enum.at(after_pivot, free)))
    residual = norm(sub(returned, Enum.at(before, free)))
    true = change > 0 and residual < 1.0e-9
    %{free: free, held: held, moved: change, return_residual: residual}
  end

IO.puts(
  Jason.encode!(
    %{
      revision: revision,
      seated: Map.take(body, ["seat", "sacral", "hips", "eye"]),
      native_eye_monitor_plane: native_hit,
      eye_to_cross_center_comparison: %{
        from: eye,
        to: cross_center,
        direction: aim_at_center,
        length: length,
        residual: crossing_return
      },
      registered_surface_fold: origin["squares"],
      native_transverse_seam: ProjectioningManifold.reliable()["seam"],
      under_seat: %{
        axle_world_a: axle,
        zero_world_a: zero,
        from_axle_base_to_zero: sub(zero, hd(axle)),
        crossing_normal_ray_world_b: ray
      },
      roundabout_reference_cylinder:
        Map.take(
          world["landinging"],
          ["base", "top", "axisA", "diameter", "mountedGroundwardBinding"]
        ),
      eighth_door_survey: origin["eighthDoor"],
      off_center_held_pair_examples: arrangements,
      quarter_and_footing: %{
        quarter_degrees: 90,
        eighth_degrees: 45,
        common_rise_scalar_comparison: 1.5 - :math.sqrt(2)
      }
    },
    pretty: true
  )
)
