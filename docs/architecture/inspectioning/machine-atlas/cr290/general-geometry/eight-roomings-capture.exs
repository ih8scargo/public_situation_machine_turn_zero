alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestCenteredCourse,
  AtRestDocenting,
  AtRestFiveStations,
  AtRestFootings,
  AtRestNativeIII,
  AtRestStanchion,
  CagingPassage,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EighteenthFiling,
  EmbodiedRegarding,
  HelicalNext,
  InauguralComingAboard,
  OrdinaryFraming,
  ResponsiveApproach,
  RoomingFashion,
  SensoryRegarding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

[expected] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == expected
source = ResponsiveApproach.source()
world = Computatorium.native_world()
approach = ResponsiveApproach.initial()
[original, second] = InauguralComingAboard.pockets(InauguralComingAboard.prepared())
{:ok, filing} = EighteenthFiling.fetch()
centered = EighteenthFiling.initial(filing)
inspect_filing = fn state, data -> EighteenthFiling.inspect(state, filing, data) end
{:error, _} = inspect_filing.(centered, %{"operation" => "poof"})
{:ok, within} = inspect_filing.(centered, %{"operation" => "puff"})
{:error, _} = inspect_filing.(within, %{"operation" => "poof"})

signed = fn point -> Map.new(~w(A B), &{&1, CardRelationings.point(point, &1)}) end

outcome = fn
  {:ok, read} ->
    %{result: :prepared, evidence: Map.take(read, ~w(door pocket address doorSource))}

  {:error, reason} ->
    %{result: :refused, reason: reason}
end

rows =
  Enum.map(source["doors"], fn door ->
    id = door["id"]
    rotated = CardThreshold.gallery_rotation(id)
    selected = rotated.selected_plan
    [u, _, w] = door["bearing"]
    yaw = :math.atan2(u, w) * 180 / :math.pi()
    aimed = Enum.reduce(1..2, approach, fn _, pose -> ResponsiveApproach.sweep(pose, yaw / 2) end)
    gallery = ResponsiveApproach.fixed_gallery_plan(aimed, source["origin"])
    local = InauguralComingAboard.pockets(id)
    empty = %{"inaugural_coming_aboard" => %{"phase" => "within"}}
    {:ok, elected, _, _} = InauguralComingAboard.elect_rooming(empty, %{"door" => id})
    true = AtRestNativeIII.locative_receipts(elected).first == nil
    {:ok, filing_regard} = inspect_filing.(within, %{"operation" => "point", "id" => id})
    {:ok, poof} = inspect_filing.(filing_regard, %{"operation" => "poof"})
    true = filing_regard.stage == "within" and poof.stage == "pocketing" and poof.room == id

    prepared = fn pocket ->
      Map.take(pocket, [
        :ordinal,
        :antecedent,
        :center,
        :basis,
        :footprint,
        :eight_plan,
        :extent,
        :shell_margin,
        :inverse_residual,
        :pretend,
        :table_camera,
        :optics,
        :eye_monitor
      ])
    end

    %{
      id: id,
      survey: Map.take(door, ~w(id bearing first threshold points source width height installed)),
      bearings:
        Map.take(selected, [
          :entered_azimuth,
          :centered_azimuth,
          :cut,
          :door_center,
          :door_distance,
          :remaining_to_shell,
          :opposite,
          :corners,
          :before_door
        ]),
      opening_rays:
        Map.take(selected.opening, [
          :own,
          :moved_origin,
          :centered_ray,
          :camera_door,
          :camera_shell
        ]),
      selected_in_plan: Enum.find(gallery.doors, &(&1.id == id)),
      responsive: %{
        yaw: aimed.yaw,
        threshold_projected: ResponsiveApproach.project([door["threshold"]], aimed)
      },
      seat: signed.(rotated.pivot),
      rotation:
        Map.take(rotated, [
          :degrees,
          :inverse_degrees,
          :signed_axis,
          :rotated_seat,
          :first_residual,
          :threshold_residual,
          :outline_residual,
          :post_inverse_residual,
          :post_pivot_residual,
          :mounted
        ]),
      face: rotated.pretend,
      candidates: Enum.map(rotated.pockets, prepared),
      live_registry:
        Enum.map(local, &Map.take(&1, ~w(key ordinal room center basis footprint distance))),
      entered_receipt: nil,
      ordinary_election: InauguralComingAboard.elected_rooming(elected)["id"],
      inspection_events: [
        Map.take(filing_regard, [:room, :stage, :subject]),
        Map.take(poof, [:room, :stage, :subject])
      ],
      opening_probe:
        outcome.(InauguralComingAboard.prospect(id, original["key"], [0, 0], approach)),
      second_footprint_probe:
        outcome.(InauguralComingAboard.prospect(id, second["key"], [0, 0], approach)),
      beyond_footprint:
        outcome.(InauguralComingAboard.prospect(id, original["key"], [0.500001, 0], approach))
    }
  end)

true = Enum.map(rows, &length(&1.live_registry)) == [2, 0, 0, 0, 0, 0, 0, 0]
true = Enum.map(rows, & &1.opening_probe.result) == [:prepared | List.duplicate(:refused, 7)]
true = Enum.all?(rows, &(&1.beyond_footprint.result == :refused))
true = Enum.all?(rows, &(V.norm(V.sub(&1.rotation.rotated_seat, &1.seat["A"])) < 1.0e-9))

coil = HelicalNext.reference()
feet = AtRestFootings.read(%{})
optics = Computatorium.optics()

body =
  Map.new(~w(A B), fn chart ->
    {chart,
     Map.new([0, 45, 135, 180, -45], fn angle ->
       {Integer.to_string(angle),
        EmbodiedRegarding.read(angle, "monitorPlane", nil, chart)
        |> Map.take(
          ~w(degrees axis seat sacral hips hipRegistration eye eyeBar sacralRay prospectiveReturn)
        )}
     end)}
  end)

result = %{
  executable: expected,
  grounding: %{
    origin: source["origin"],
    surveyed_floor: source["floor"],
    eight: world["eight"],
    six: world["six"],
    stanchion: world["fixed"]["post"],
    table_axis: optics,
    seat: AtRestStanchion.reference_line("A"),
    mounted: nil
  },
  rows: rows,
  body: body,
  pitch:
    Map.new(~w(A B), fn chart ->
      reference = body[chart]["0"]
      points = [reference["hips"]["left"], reference["sacral"], reference["hips"]["right"]]

      {chart,
       Enum.map([-45, 0, 45], &AtRestCenteredCourse.hip_trial(%{points: points}, &1, %{}, chart))}
    end),
  seventh_reference: %{
    readings:
      Enum.map([nil, 0, 0.125, 0.5, 1], &AnchoredProjectioning.variance_reference(3.02, 2.63, &1)),
    above_extent: SensoryRegarding.ratio(2.63, 3.02, 0.390001)
  },
  quiet: AtRestDocenting.sounding(%{}, "Station 25 prepared comparison"),
  charts:
    Map.new(~w(A B), fn chart ->
      {chart,
       %{
         stanchion: AtRestStanchion.reference_line(chart),
         camera: CardRelationings.point(optics.invariant_camera, chart),
         four:
           CagingPassage.read(%{}, chart)
           |> Map.take([:entrance, :exit, :return, :workshop, :authored, :required]),
         coil:
           Map.new([0, 1, 3, 4, 8, 16], fn i ->
             {Integer.to_string(i),
              HelicalNext.regarding_station(coil, chart, i)
              |> Map.take([
                :station,
                :step_degrees,
                :steps_per_winding,
                :samples_per_winding,
                :signed_elevation,
                :height_axis,
                :mounted_wheel,
                :gauge_station_binding
              ])}
           end),
         framing: AtRestFiveStations.prospective_framing(chart),
         direction_up: ClaspedSections.vector([0, 1, 0], chart)
       }}
    end),
  feet: %{
    filed_trials: feet.filed_trials,
    signed_intervals: feet.signed_intervals,
    footings:
      Enum.map(feet.footings, fn foot -> Map.update!(foot, :trial, &Map.delete(&1, :points)) end),
    extent: feet.extent,
    interference: feet.interference
  },
  eligibility: %{
    bare_whole_available: OrdinaryFraming.available?(%{}),
    bare_whole_inspection: OrdinaryFraming.inspect(%{}, "station25-probe"),
    bare_owner_rooming_frame: RoomingFashion.frame(%{}, "station25-probe", "station25-probe")
  }
}

normalize = fn recurse, value ->
  cond do
    is_tuple(value) -> value |> Tuple.to_list() |> Enum.map(&recurse.(recurse, &1))
    is_struct(value) -> recurse.(recurse, Map.from_struct(value))
    is_map(value) -> Map.new(value, fn {key, v} -> {key, recurse.(recurse, v)} end)
    is_list(value) -> Enum.map(value, &recurse.(recurse, &1))
    true -> value
  end
end

IO.puts(Jason.encode!(normalize.(normalize, result)))
