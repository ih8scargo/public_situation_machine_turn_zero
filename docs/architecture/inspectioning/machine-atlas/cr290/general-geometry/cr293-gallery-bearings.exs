alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRoomingSequence,
  AtRestRoomingSurvey,
  AtRestStanchion,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  NinthPerch,
  ResponsiveApproach,
  TraversalingPurchase
}

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
[expected] = System.argv()
true = build == expected

order = Enum.map(ResponsiveApproach.source()["doors"], & &1["id"])
two = Enum.at(order, 1)
cycle = Enum.drop(order, 1) ++ Enum.take(order, 2)
priors = [two | Enum.drop(cycle, -1)]

pocket_keys = [
  :ordinal,
  :antecedent,
  :center,
  :footprint,
  :basis,
  :extent,
  :shell_margin,
  :inverse_residual,
  :eye_cap,
  :camera_cap,
  :light_cap,
  :eye_monitor,
  :optics
]

camera = fn signed ->
  Map.new(signed, fn {chart, plan} ->
    {chart, Map.take(plan, [:owner, :source, :occasion, :target, :mount, :aimed, :vertical])}
  end)
end

stops =
  Enum.map(Enum.zip(priors, cycle), fn {prior, id} ->
    native = CardThreshold.gallery_rotation(id)
    survey = AtRestRoomingSurvey.read(native)
    route = AtRestRoomingSequence.regard(native, survey, two, prior)
    true = route.from == two and route.toward == id and route.surveyed == order
    true = route.charts["A"].from_prior_door.from == prior
    opening = native.own_aperture

    %{
      id: id,
      previous: prior,
      regarding: native.regarding,
      signed_axis: native.signed_axis,
      door_bearing: native.bearing,
      parent_degrees: native.degrees,
      door_source: native.door_source,
      door_center: native.selected_plan.door_center,
      entered_azimuth: native.selected_plan.entered_azimuth,
      door_winding: native.pretend.opening,
      finite_shell_limit: native.finite_shell_limit,
      survey: Map.take(survey, [:opening, :native_receivers, :pair, :charts]),
      route: route,
      door_table_camera: camera.(opening.table_camera),
      door_seated_aperture: opening.charts,
      pockets:
        Enum.map(native.pockets, fn pocket ->
          Map.take(pocket, pocket_keys)
          |> Map.put(:table_camera, camera.(pocket.table_camera))
        end)
    }
  end)

medium = TraversalingPurchase.medium()
perch = NinthPerch.read()

IO.puts(
  Jason.encode!(%{
    build: build,
    source_order: order,
    cycle: cycle,
    stops: stops,
    purchasing_five: Map.new(~w(A B), &{&1, FurnishingSurface.fifth_projection(&1)}),
    stanchion: Map.new(~w(A B), &{&1, AtRestStanchion.reference_line(&1)}),
    groundward: medium["groundward"],
    native_axes: Computatorium.axes(),
    perch: Map.take(perch, [:source, :id, :origin, :readable, :aperture, :eighth_reference]),
    nil_rails: for(chart <- ~w(A B), i <- 0..9, do: CardMotor.nav_regard(i, chart).cob_course),
    signed_groundward: CardRelationings.point(medium["groundward"], "B")
  })
)
