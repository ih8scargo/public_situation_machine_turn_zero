defmodule PreIntegrationingRegarding do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestScene,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClosingFraming,
    Computatorium,
    FifteenthContraption,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

  import MaterialRibbon, only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @fixture "f04d1012ec2abf51ed56e91e8b205d55ba45f9ab"
  @atlas "docs/architecture/inspectioning/one-working-machine/composition.json"
  @up [0, 1, 0]
  @epsilon 1.0e-10

  def witness do
    {@fixture <> "\n", 0} = System.cmd("git", ["rev-parse", "HEAD"])
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    head_tail = HeadTailRegistration.read(proposal, road, nil)
    atlas = File.read!(@atlas) |> Jason.decode!()
    chairs = Map.new(atlas["things"], &{&1["id"], &1})
    door = ResponsiveApproach.rooming("ROOMING/01")
    [first, second] = InauguralComingAboard.pockets(door["id"])
    table = table(door, chairs, first, head_tail)
    browser = read_browser()

    %{
      build: @fixture,
      table: table,
      facets: facets(first, second),
      closure: succession(browser, road)
    }
  end

  defp table(door, chairs, first, head_tail) do
    scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
    optics = Computatorium.registration().optics
    table = FifteenthContraption.authority()

    table_two =
      ProjectioningManifold.square(table["table"]["surface"], table["table"]["basis"], 2)

    true = table_two["corners"] == [[5, 3.02, -1], [7, 3.02, -1], [7, 3.02, -3], [5, 3.02, -3]]
    native_pinning = AtRestBodilySection.pinning()
    four = scene["projectioning-crossing"].registration
    origin = scene["projectioning-crossing"].origin
    lower_xt = hd(four["corners"])
    from = CardThreshold.resolve([-3, -3, 0], origin, four["basis"])
    close!(norm(sub(lower_xt, from)), :math.sqrt(2))
    close!(native_pinning.radial_extent, :math.sqrt(2))

    [eye_origin, roundabout] =
      [scene["regarding-eye"].registration["origin"], optics.structural_table]

    aimed = sub(native_pinning.purchase, eye_origin)
    aperture = NinthPerch.read().aperture

    supports = Enum.map(chairs["table-supports"]["paths"], &hd/1)
    4 = length(Enum.uniq(supports))
    point = &CardRelationings.point(&1, "B")
    reverse = &CardRelationings.native_point(point.(&1), "B")
    close!(norm(sub(lower_xt, reverse.(lower_xt))), 0)

    camera = upbearing(optics, table["table"]["basis"])

    %{
      door:
        Map.take(
          door,
          ~w(id points threshold first floor floorSource bound table tablePath tableSource)
        ),
      eight: Computatorium.native_world()["eight"],
      zero: ClosingFraming.read("A")["floor"],
      groundward: NinthPerch.read().groundward.origin,
      seated: NinthPerch.read().groundward.seat,
      eye: eye_origin,
      table: Map.take(chairs["table"], ~w(id anchor paths frame)),
      fixed_camera: optics.invariant_camera,
      supports: supports,
      support_mount: nil,
      four: Map.merge(four, %{"center" => origin}),
      entrance_arrow: %{
        from: from,
        toward: lower_xt,
        extent: norm(sub(lower_xt, from)),
        reciprocal: Enum.map([from, lower_xt], point),
        office: "Regarding TOWARD the Table"
      },
      table_two: table_two,
      pocket: Map.take(first, ~w(key footprint center basis)),
      pocket_two: %{
        face: native_pinning.face,
        purchase: native_pinning.purchase,
        center: first["center"],
        aimed_aperture:
          Enum.map(aperture, &ProjectioningManifold.incidence(&1, eye_origin, aimed))
      },
      stringing: %{
        head: head_tail["head"]["projected"],
        tail: Map.take(head_tail["tail"], ~w(from point)),
        toward_center: [head_tail["tail"]["from"], first["center"]],
        roundabout_datum: roundabout,
        qualification: "Separate prepared Head/Tail and directed center comparison"
      },
      camera: camera
    }
  end

  defp upbearing(optics, [[_, _, _] = transverse, _fore, up]) do
    pivot = optics.structural_table
    radius = norm(sub(optics.invariant_camera, pivot))
    # Re-use the signed right-hand +Y qualification on the Table, with azimuth
    # measured +X toward +Z and the camera elevation measured above that plane.
    azimuth = RoomRibbon.rotate(transverse, scale(up, -1), :math.pi() / 4)
    axis = unit(cross(azimuth, up))
    baseline = scale(azimuth, radius)
    raised = RoomRibbon.rotate(baseline, axis, :math.pi() / 4)
    returned = RoomRibbon.rotate(raised, axis, -:math.pi() / 4)
    point = add(pivot, raised)
    close!(norm(sub(returned, baseline)), 0)
    close!(norm(raised), radius)
    close!(Enum.at(raised, 1), radius / :math.sqrt(2))

    %{
      pivot: pivot,
      axis: axis,
      start: add(pivot, baseline),
      up_right: point,
      up_right_b: CardRelationings.point(point, "B"),
      returned: add(pivot, returned),
      degrees: 45,
      disposition: "Optical comparison only. The invariant camera remains on its datum."
    }
  end

  defp facets(first, second) do
    [u, v, n] = first["basis"]
    inward = first["center"]
    [half_u, half_v] = first["halfSpans"]
    true = first["halfSpans"] == second["halfSpans"]
    close!(dot(sub(second["center"], inward), n) |> abs(), norm(sub(second["center"], inward)))
    span = :math.sqrt(half_u * half_u + half_v * half_v)
    unfashioned = norm(sub(second["center"], inward))
    true = unfashioned > 2 * span

    axis = scale(@up, -1)
    left = bearing(45, axis)
    right = bearing(135, axis)
    close!(norm(sub(RoomRibbon.rotate(left, axis, :math.pi() / 2), right)), 0)
    close!(norm(sub(RoomRibbon.rotate(right, axis, -:math.pi() / 2), left)), 0)

    # Re-reference the two finite outlines to one deliberately elected comparison
    # pivot. This preview explicitly records both original separate Pocketings.
    first_face = outline(inward, [left, v, cross(left, v)], half_u, half_v)
    second_face = outline(inward, [right, v, cross(right, v)], half_u, half_v)
    a_hit = ProjectioningManifold.incidence(first_face, sub(inward, right), right)
    b_hit = ProjectioningManifold.incidence(second_face, sub(inward, left), left)
    true = a_hit.inside && b_hit.inside && a_hit.parameter > 0 && b_hit.parameter > 0
    close!(norm(sub(a_hit.point, b_hit.point)), 0)
    close!(norm(sub(left, RoomRibbon.rotate(right, axis, -:math.pi() / 2))), 0)

    %{
      first: Map.take(first, ~w(key center footprint basis signedRay)),
      second: Map.take(second, ~w(key center footprint basis signedRay)),
      native_separation: unfashioned,
      native_extent: [half_u * 2, half_v * 2],
      native_axis: u,
      native_normal: n,
      comparison_axis: axis,
      pivot: inward,
      toward_135: [left, right],
      toward_45: [right, left],
      first_preview: first_face,
      second_preview: second_face,
      coincident_incidence: [sub(inward, scale(v, half_v)), add(inward, scale(v, half_v))],
      first_against_second: b_hit,
      second_against_first: a_hit,
      occupied_passage: nil
    }
  end

  defp bearing(degrees, axis) do
    RoomRibbon.rotate([1, 0, 0], axis, degrees * :math.pi() / 180)
  end

  defp outline(pivot, basis, u, v) do
    Enum.map([[-u, -v, 0], [u, -v, 0], [u, v, 0], [-u, v, 0]], fn uv ->
      CardThreshold.resolve(uv, pivot, basis)
    end)
  end

  defp read_browser do
    evidence = System.fetch_env!("PSM_PREINTEGRATION_BROWSER") |> File.read!() |> Jason.decode!()
    @fixture = evidence["build"]
    [desktop | _] = evidence["results"]
    closure = get_in(desktop, ["onOn", "closure"])
    true = closure["exactReturn"]
    closure
  end

  defp succession(closure, road) do
    full = closure["full"]
    fit = full["fit"]
    boundary = full["receiving_boundary"]
    nil = fit["mounted"]
    nil = fit["receipt"]
    nil = boundary["support"]["installed"]
    true = boundary["carrier"] == fit["carriers"]["second"]["address"]
    close!(boundary["shared"]["separation"], 0)
    true = boundary["light"]["incidence"]["parameter"] < 0
    [from, toward] = road["interval"]
    mid = (from + toward) / 2
    close!(mid - from, toward - mid)

    %{
      boundary: boundary,
      carriers:
        Map.new(fit["carriers"], fn {key, carrier} ->
          {key, Map.take(carrier, ~w(address section margins centered_clear))}
        end),
      surveyed_next_ceiling: ClosingFraming.read("A")["nextApproachingCeiling"],
      offset_margin: fit["offset_margin"],
      simultaneous_refusal: fit["interference"],
      final_half_light: full["light"]["crossing"],
      entered: false,
      standing_separate:
        "Two prepared registrations. Counterpart position and withdrawn clearance remain open.",
      reservation: %{
        road: road["identity"],
        interval: [from, toward],
        here: [from, mid],
        projection_toward_here: [toward, mid],
        developed: road["developed"],
        remainder: road["developed"] - toward,
        scope:
          "Prospective split of one registered interval, with neither profile nor mouth altered."
      }
    }
  end

  defp close!(a, b), do: true = abs(a - b) < @epsilon
end

IO.puts(
  "window.preintegration = " <> Jason.encode!(PreIntegrationingRegarding.witness(), pretty: true)
)
