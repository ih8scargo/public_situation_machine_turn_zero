defmodule PublicSituationMachineTurnZero.Floatationing.DioramaTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Floatationing.{Commissioning90544, Diorama}
  alias PublicSituationMachineTurnZero.Workshop.CoBuildingGeometry, as: G
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  setup_all do
    %{world: Diorama.build()}
  end

  test "EIGHT addresses resolve independently of coil stock and concealment", %{world: world} do
    cells = for x <- 0..7, y <- 0..7, z <- 0..7, do: Diorama.address([x, y, z])
    assert length(Enum.uniq_by(cells, & &1.id)) == 512
    assert Diorama.address([5, 6, 7]).center == [6.0, 6.5, 1.0]
    assert List.last(cells).center == [8.0, 7.5, 1.0]
    assert Diorama.address([8, 6, 7]) == nil
    assert world.shell.omissions == [[16, 31], [48, 55]]
    assert world.shell.circumferential_cells == 64
    assert Enum.sum(Enum.map(world.shell.stock, &length(&1.faces))) == 80
    assert length(hd(world.shell.coil.paths)) == 145
    assert_in_delta world.shell.ground_crossings.coil_min_y, -1.5, 1.0e-8
    assert_in_delta world.shell.ground_crossings.stock_min_y, -0.35, 1.0e-8
  end

  test "inherited registrations keep material, bearing, and letter order", %{world: world} do
    assert length(world.rail.samples) == 169
    assert Enum.at(world.rail.samples, 40)["id"] == "flick-to-approach-v2/040"
    assert_in_delta Enum.at(world.rail.samples, 40)["distance"], 2.724642, 1.0e-6

    assert Enum.map(world.bunting.stations, & &1["letter"]) |> Enum.join() ==
             "THEPUBLICSITUATIONMACHINE"

    assert Enum.at(world.bunting.stations, 12)["point"] == [15, 3, 0]
    assert Enum.at(world.bunting.stations, 17)["point"] == [18, 0, 0]
    assert world.bunting.curvature["twist"]["angle"] == nil
    assert length(world.sail.purchases["four_points"]) == 4

    assert length(Enum.uniq_by(world.facets, & &1.id)) == 32

    facet = Enum.find(world.facets, &(&1.id == "cb:yt-pipe/outer/28-29/2-3"))
    assert length(facet.face) == 4
    assert_in_delta V.norm(facet.frame.normal), 1, 1.0e-8
    assert_in_delta V.dot(facet.frame.u, facet.frame.v), 0, 1.0e-8
  end

  test "EIGHTH frames preserve the original and classify signs only relative to the pipe", %{
    world: world
  } do
    assert world.facet_registration.embodied_correspondence == "YELLOW"
    outer_centerline = List.last(world.seventh.regions).points

    for %{stations: [first, last], frame: frame, face: face, original: original} <- world.facets do
      first_center = Enum.at(outer_centerline, first - 28)
      last_center = Enum.at(outer_centerline, last - 28)
      radial = V.sub(frame.origin, V.scale(V.add(first_center, last_center), 0.5))
      assert V.dot(radial, frame.normal) > 0
      assert V.dot(radial, original.frame.normal) < 0
      [corner, across, opposite, along] = face
      assert original.face == [corner, along, opposite, across]
      assert original.frame.origin == corner
      assert_in_delta V.dot(V.cross(frame.u, frame.v), frame.normal), 1.0, 1.0e-8

      assert_in_delta V.dot(V.cross(original.frame.u, original.frame.v), original.frame.normal),
                      1.0,
                      1.0e-8
    end
  end

  test "rigid SIX, fixed references, and SEVENTH accommodation retain separate registration", %{
    world: world
  } do
    assert world.six.bounds == [[1.5, 0, -5.5], [7.5, 6, 0.5]]
    assert Enum.all?(world.six.edges, fn [a, b] -> V.norm(V.sub(b, a)) == 6 end)
    assert world.fixed.zero_one == [[3, 0, -2], [3, 0, -3], [3, 1, -3]]
    assert world.fixed.post == [[3, 0, -3], [3, 6, -3]]
    assert world.fixed.wall.normal == [0, 0, -1]
    assert world.seventh.low_margin == [1.0, 0, 1.0]
    assert world.seventh.high_margin == [1.0, 2, 1.0]
    assert [%{stations: [24, 28]} = seven, %{stations: [28, 32]} = eight] = world.seventh.regions
    assert seven.within_six and eight.within_six
    assert List.last(seven.points) == hd(eight.points)
    assert world.seventh.comparison.inverse == [-0.25, 0, 0]
    assert world.standing == "FROM ZERO"
    assert Diorama.build().digest == world.digest
  end

  test "Square offices, geometric sections, and posture inscriptions retain independent addresses",
       %{world: world} do
    assert Enum.map(world.squares, & &1.id) ==
             ~w(square:here square:there-for square:there-down-under)

    assert Enum.all?(world.squares, &is_nil(&1.assigned_section))
    assert Enum.all?(world.sections, &is_nil(&1.constitutional_square))

    assert Enum.all?(
             world.sections,
             &(Enum.map(&1.quadrants, fn q -> q.id end) == ~w(S1 S2 S3 S4))
           )

    assert Enum.all?(world.wedges, &is_nil(&1.constitutional_square))
    assert Enum.map(world.ball, & &1.inscription) == ["CLASPED", "UN-CLASPED", "COMMON ONWARD"]
    assert Enum.map(world.ball, & &1.yaw) == [0, 120, 240]
  end

  test "aperture WEDGES reference ordered rail samples and retain signed comparison witnesses",
       %{world: world} do
    inspection = world.inspection
    assert inspection.axis.origin == hd(world.fixed.post)
    assert inspection.axis.direction == [0, 1, 0]
    assert Enum.map(inspection.wedges, & &1.interval) == [[0, 10], [10, 20], [20, 30], [30, 40]]

    for wedge <- inspection.wedges do
      [first, last] = Enum.map(wedge.interval, &Enum.at(world.rail.samples, &1))
      assert wedge.entries == [first["id"], last["id"]]
      assert wedge.signed_tangent == first["tangent"]
      assert String.starts_with?(wedge.status, "YELLOW")
    end

    [hinge, upper] = inspection.up_over.points
    assert_in_delta Enum.at(V.sub(upper, hinge), 1), :math.sqrt(0.5), 1.0e-12
    assert_in_delta Enum.at(V.sub(upper, hinge), 2), :math.sqrt(0.5), 1.0e-12

    assert Enum.map(inspection.near_section["states"], & &1["half"]) == [
             0.15,
             0.1125,
             0.075,
             0.15
           ]
  end

  test "CAB includes positive slab incidence and the actual opaque native obstruction", %{
    world: world
  } do
    %{center: center, closed: closed, horizontal: horizontal, bundle: bundle} = world.cab.beam
    assert center.panel_hit == nil
    assert center.cutaway_hit == nil
    assert center.native_hit.id == "cb:monitor/face/0"
    assert_in_delta Enum.at(center.native_hit.point, 2), -1.01, 1.0e-8
    assert_in_delta center.minimum_margin, 0.7343256997, 1.0e-8
    assert_in_delta center.native_hit.signed_incidence, -0.9310679007, 1.0e-8
    assert closed.panel_hit.id == "cab:panel/closed/face/0"
    assert horizontal.panel_hit.id == "cab:panel/lower/face/0"
    assert_in_delta horizontal.minimum_margin, -0.020, 1.0e-8
    assert length(bundle) == 5
    assert Enum.all?(bundle, &(&1.panel_hit == nil and &1.native_hit.id == "cb:monitor/face/0"))
    assert world.cab.mounted_registration == nil
  end

  test "90544 keeps base World immutable and sections the native opaque TD stock", %{world: world} do
    c = Commissioning90544.witness()
    assert c["world_digest"] == world.digest
    assert [4.5, 0, 0] == c["section"]["plane"]["origin"]
    assert [-1, 0, 0] == c["section"]["plane"]["n"]

    crossing_faces =
      for part <- finite_stock(world, c),
          not part.transparent,
          {face, i} <- Enum.with_index(part.faces),
          {lo, hi} = face |> Enum.map(&hd/1) |> Enum.min_max(),
          (lo < 4.5 and hi > 4.5) or Enum.count(face, &(abs(hd(&1) - 4.5) < 1.0e-9)) >= 2,
          do: "#{part.id}/face/#{i}"

    sections = c["section"]["finite_sections"]
    assert length(sections) == 14
    assert Enum.sort(crossing_faces) == Enum.sort(Enum.map(sections, & &1["face"]))

    for cut <- sections, [x, _, _] <- cut["ordered_section"] do
      assert_in_delta x, 4.50, 1.0e-10
    end

    for {part, axis} <- Enum.zip(c["outer_stock"], [0, 0, 2]) do
      [lo, hi] = part["bounds"]
      assert_in_delta Enum.at(hi, axis) - Enum.at(lo, axis), 0.06, 1.0e-10
    end

    assert Enum.all?(c["roof"], &is_nil(&1["actual_mount"]))
    assert Enum.map(c["roof"], & &1["panel_gauge"]) == [0.04, 0.04]
    assert world.shell.omissions == [[16, 31], [48, 55]]
  end

  test "TF independently replays all admitted opaque ray stops and separate Glass crossings",
       %{world: world} do
    c = Commissioning90544.witness()
    native = finite_stock(world, c)
    {glass, opaque} = Enum.split_with(native, & &1.transparent)
    panels = Enum.map(world.cab.panels, &Map.put(&1, :transparent, false))
    beams = c["lighting"]["beams"]
    assert Enum.map(beams, & &1["received"]) == [0, 0, 0, 25]

    for beam <- beams do
      parts = opaque ++ panels
      cutaway = String.ends_with?(beam["id"], "/cutaway")
      parts = if cutaway, do: Enum.reject(parts, &(&1.id == "cb:monitor")), else: parts

      for ray <- beam["rays"] do
        origin = ray["origin"]
        target = ray["target"]
        {point, first_distance} = verify_finite_probe(parts, origin, target, ray["first_opaque"])
        assert V.norm(V.sub(point, ray["stop"])) < 1.0e-7
        assert ray["receives"] == is_nil(ray["first_opaque"])
        glass_hit = first_probe(glass, origin, target)

        if glass_hit && elem(glass_hit, 0) < first_distance do
          assert ray["Glass"]
          assert ray["Glass"]["id"] in elem(glass_hit, 1)
        else
          assert is_nil(ray["Glass"])
        end

        for [entry, _, exit, _] <- ray["cells"] do
          assert entry >= 0 and entry < exit and exit <= 1
        end
      end
    end

    refute Enum.any?(c["lighting"]["visibility"], & &1["same_flat_patch"])
  end

  test "paired NAV probes preserve station order, finite stock and one frozen source pose",
       %{world: world} do
    c = Commissioning90544.witness()
    frozen = c["frozen_pose"]
    digest = :sha256 |> :crypto.hash(frozen["preimage"]) |> Base.encode16(case: :lower)
    assert digest == frozen["digest"]
    assert digest == "d1f183362959b24cbccf4cbd28dc17415f607f665268372621e96f9509976415"
    assert frozen["native_state_transition"] == nil
    assert frozen["STAGING_FOR_STANDING"]
    [eight, six] = c["NAV"]
    assert [eight["id"], six["id"]] == ["NAV/EIGHTH", "NAV/SIX/outer"]
    stock = world |> finite_stock(c) |> Enum.reject(& &1.transparent)

    for station <- 28..32 do
      index = station - 28
      a = Enum.at(eight["nodes"], index)
      b = Enum.at(six["nodes"], index)
      assert a["source"] == b["source"]
      assert a["source"] == "cb:yt-pipe/#{station}"
      [x, _, z] = a["point"]
      assert [x, 5.80, z] == b["point"]
    end

    for course <- c["NAV"] do
      assert course["frozen_operationing_pose_digest"] == digest
      refute course["move_source"]
      assert length(course["regarding_poses"]) == 5

      for pose <- course["regarding_poses"] do
        assert pose["material_pose_digest"] == digest
        verify_finite_probe(stock, pose["eye"], pose["target"], pose["first_opaque"])

        if course == eight do
          assert String.starts_with?(pose["first_opaque"]["id"], "cb:yt-pipe/face/")
        else
          assert pose["first_opaque"] == nil
        end
      end
    end
  end

  defp finite_stock(world, c) do
    pipe = c["pipe"]

    world.stock ++
      Enum.map(world.shell.stock, &Map.put(&1, :transparent, false)) ++
      [%{id: pipe["id"], faces: pipe["faces"], transparent: false}]
  end

  defp verify_finite_probe(stock, origin, target, expected) do
    length = V.norm(V.sub(target, origin))

    case first_probe(stock, origin, target) do
      {distance, source_faces} ->
        assert expected
        assert expected["id"] in source_faces
        assert_in_delta distance, expected["t"] * length, 1.0e-7
        {V.add(origin, V.scale(V.unit(V.sub(target, origin)), distance)), distance}

      nil ->
        refute expected
        {target, length}
    end
  end

  defp first_probe(stock, origin, target) do
    delta = V.sub(target, origin)
    limit = V.norm(delta)
    direction = V.unit(delta)

    hits =
      for part <- stock,
          {face, index} <- Enum.with_index(part.faces),
          distance = G.ray(origin, direction, [face]),
          is_number(distance) and distance > 1.0e-8 and distance < limit - 1.0e-8,
          do: {distance, "#{part.id}/face/#{index}"}

    case Enum.min(hits, fn -> nil end) do
      nil ->
        nil

      {first, _} ->
        # Shared edges may have equal finite incidence on two source faces.
        tied = for {distance, face} <- hits, abs(distance - first) <= 1.0e-7, do: face
        {first, tied}
    end
  end
end
