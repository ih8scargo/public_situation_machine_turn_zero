alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  Computatorium,
  CivicInstrument,
  ProjectioningManifold,
  ResponsiveApproach,
  TraversalingPurchase,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

ninth = Computatorium.ninth_join()
reference = Computatorium.reference()
prepared = UpstandingRegarding.prepared()
pivot = CardRelationings.continuing()["pivot"]
point_b = &CardRelationings.point(&1, "B")
back = &CardRelationings.native_point(&1, "B")
vector_b = fn p -> MaterialRibbon.sub(point_b.(p), point_b.([0, 0, 0])) end

down = ninth.signed_direction
turned = RoomRibbon.rotate(down, [1, 0, 0], -:math.pi() / 2)
reversed = RoomRibbon.rotate(turned, [1, 0, 0], :math.pi() / 2)
native_points = Map.take(ninth, [:perch, :opening, :joining, :down_for_regarding, :reciprocal])
b_points = Map.new(native_points, fn {k, v} ->
  {k, if(is_list(hd(v)), do: Enum.map(v, point_b), else: point_b.(v))}
end)
source_quad = reference.perch
optics = TraversalingPurchase.medium()
perch_view = hd(source_quad)
monitor_projection = ProjectioningManifold.reliable()["monitor"]
monitor_stock = CivicInstrument.source()["registration"]["monitor"]
operative_ray = ProjectioningManifold.incidence(source_quad, ninth.perch, down)
monitor_compare = ProjectioningManifold.incidence(monitor_projection["corners"], ninth.perch, down)
seated_eye = [3, 1.63, -3]
forward_sign = MaterialRibbon.dot([0, 0, -1], MaterialRibbon.sub(seated_eye, perch_view))
world = Computatorium.native_world()

witness = %{
  "perch" => ninth,
  "ninthWorldB" => b_points,
  "directionWorldB" => vector_b.(down),
  "inverseResiduals" => Enum.map([ninth.perch, ninth.opening] ++ source_quad, fn point ->
    MaterialRibbon.norm(MaterialRibbon.sub(back.(point_b.(point)), point))
  end),
  "ninthRespondingSource" => %{
    "quadWorldA" => source_quad,
    "quadWorldB" => Enum.map(source_quad, point_b),
    "referenceBasis" => ResponsiveApproach.source()["screens"]["basis"],
    "towardSeatedViewSignForMinusZ" => forward_sign,
    "upperTrialRayInQuad" => operative_ray
  },
  "monitorProjectionCompare" => Map.put(monitor_projection, "upperTrialRay", monitor_compare),
  "monitorStock" => monitor_stock,
  "seatedEye" => seated_eye,
  "eighthBounds" => world["eight"],
  "orderedNativeControls" => %{
    "fromDownToUpOnCommonX" => [down, turned, reversed],
    "upperTrialAngleDegrees" => ninth.elevation_degrees,
    "cardPivots" => pivot,
    "cardPivotEyes" => Enum.map([-45, 0, 45], &{&1, CardRelationings.eye(&1)}) |> Enum.map(&Tuple.to_list/1),
    "gimbalizing" => Map.take(optics["gimbalizing"], ~w(origin axis)),
    "inauguralPrepared" => Map.take(prepared, ~w(source guide qualification))
  }
}

IO.puts(Jason.encode!(witness, pretty: true))
