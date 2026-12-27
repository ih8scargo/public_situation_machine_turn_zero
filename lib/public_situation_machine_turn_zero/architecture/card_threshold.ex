defmodule PublicSituationMachineTurnZero.Architecture.CardThreshold do
  @moduledoc "Signed Twentieth C Regarding and PRETEND references through the existing Cards."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStationRegistration,
    Bearingings,
    CardRelationings,
    CapClosure,
    Computatorium,
    EmbodiedRegarding,
    GalleryInspection,
    GalleryPlan,
    InauguralComingAboard,
    ProjectioningManifold,
    SeatBackCap,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference
  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

  @file Path.expand("../../../priv/grounding/twentieth/twentieth-c-relationings.json", __DIR__)
  @external_resource @file
  @source @file |> File.read!() |> Jason.decode!()
  @seam @source["seam"]
  @seam_revision :sha256 |> :crypto.hash(File.read!(@file)) |> Base.encode16(case: :lower)
  @common ~w(interpolate regard_pocket seam_half ready_threshold tongue_sample preview_aperture)
  @personal ~w(originate_rooming elect_pocket particularize)

  def source, do: @source
  def source_revision, do: @seam_revision
  def questions, do: @source["questions"]
  def operations("A"), do: @common ++ @personal
  def operations(_), do: @common

  @doc "Compare the two inherited quarter paths while keeping the HALF ledger distinct."
  def quarter_comparison(chart) when chart in ~w(A B) do
    [toward_p, toward_n, _glass_to_perch] = @source["paths"]["c-seam-quarter"]
    p = List.last(toward_p)
    w = hd(toward_p)
    n = List.last(toward_n)
    signed = Enum.map([p, w, n], &CardRelationings.point(&1, chart))
    medium = quarter_row(Enum.reverse(toward_p), :medium_toward_here, chart)
    little = quarter_row(toward_n, :little_over_across, chart)
    direct = MaterialRibbon.norm(MaterialRibbon.sub(n, p))
    developed = medium.analytic + little.analytic
    half = seam_position(length(@seam["halfSections"]), chart)

    %{
      source: "twentieth-c-relationings.json#/paths/c-seam-quarter",
      revision: @seam_revision,
      chart: chart,
      units: "EX-TENT",
      order: [:p, :w, :n],
      toward: signed,
      reciprocal: Enum.reverse(signed),
      return: signed,
      quarters: [medium, little],
      analytic_developed: developed,
      sum_local_excess: medium.excess + little.excess,
      direct_chord: direct,
      developed_minus_direct_chord: developed - direct,
      historical_half: half,
      comparison_only: true,
      effect: :none
    }
  end

  defp quarter_row(path, office, chart) do
    from = hd(path)
    toward = List.last(path)
    chord = MaterialRibbon.norm(MaterialRibbon.sub(toward, from))
    analytic = :math.pi() * chord / (2 * :math.sqrt(2))

    sampled =
      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.sum_by(fn [a, b] -> MaterialRibbon.norm(MaterialRibbon.sub(b, a)) end)

    %{
      office: office,
      endpoints: Enum.map([from, toward], &CardRelationings.point(&1, chart)),
      chord: chord,
      appointed_tangent_degrees: 45,
      analytic: analytic,
      sampled: sampled,
      excess: analytic - chord
    }
  end

  @doc "Compare the prepared Gallery plane with the elected Door around the invariant Seat."
  def gallery_rotation(id) do
    doors = ResponsiveApproach.source()["doors"]
    [antecedent | _] = doors
    bearings = Map.new(doors, &{&1["id"], &1["bearing"]})

    with {%{"bearing" => onward} = door, index} <-
           doors |> Enum.with_index() |> Enum.find(fn {door, _} -> door["id"] == id end) do
      world = Computatorium.native_world()
      [_, _, seat] = world["fixed"]["zero_one"]
      [foot, top] = world["fixed"]["post"]
      normal = MaterialRibbon.unit(MaterialRibbon.sub(top, foot))
      [%{"signedRay" => from, "sourceEye" => eye} | _] = @source["pockets"]
      own_aperture = gallery_own_aperture(door, eye, index)
      degrees = Bearingings.signed_angle(from, onward, normal)
      radians = degrees * :math.pi() / 180
      pivot = &turn_about(&1, seat, normal, radians)
      inverse = &turn_about(&1, seat, normal, -radians)
      plan = GalleryPlan.read(world, doors, eye)
      selected_plan = Enum.at(plan.doors, index)
      limit = selected_plan.cut.distance
      fixed = [foot, top, seat, eye]
      opening = gallery_opening(door)
      source_opening = gallery_opening(antecedent)
      face_read = &chart(&1, opening.center, opening.axes)
      face_return = &resolve(face_read.(&1), source_opening.center, source_opening.axes)

      pockets =
        Enum.map(@source["pockets"], fn pocket ->
          center = pivot.(pocket["center"])
          stock = Enum.map(pocket["footprint"], pivot)
          basis = Enum.map(pocket["basis"], &RoomRibbon.rotate(&1, normal, radians))

          rotated =
            Map.merge(pocket, %{"center" => center, "footprint" => stock, "basis" => basis})

          optics =
            Map.new(~w(A B), fn side ->
              sight = EmbodiedRegarding.receiving(rotated, [0, 0], 0, side)

              {side,
               Map.take(
                 sight,
                 ~w(eye projection directedReceiving monitorThrough monitorObstruction target)
               )}
            end)

          table_camera = table_camera_reads(stock, center, pocket["key"])

          transported =
            Map.new(bearings, fn {room, direction} ->
              {room, transported_read(stock, eye, direction)}
            end)

          %{
            ordinal: pocket["ordinal"],
            antecedent: pocket["key"],
            center: center,
            footprint: stock,
            eight_plan: GalleryPlan.footprint(stock, world["eight"]),
            basis: basis,
            extent: pocket["distance"],
            shell_margin: limit - pocket["distance"],
            inverse_residual:
              gallery_residual(
                [center | stock],
                [pocket["center"] | pocket["footprint"]],
                inverse
              ),
            pretend: gallery_pocket(door, pocket, center, stock, face_read, face_return),
            optics: optics,
            eye_cap: SeatBackCap.read(eye, center),
            camera_cap: SeatBackCap.read(table_camera["A"].aimed.render.origin, center),
            light_cap:
              SeatBackCap.read(optics["A"]["projection"]["origin"], optics["A"]["target"]),
            eye_monitor:
              ProjectioningManifold.monitor_between(
                optics["A"]["eye"]["origin"],
                optics["A"]["target"]
              ),
            table_camera: table_camera,
            light_camera_contrary:
              Map.new(~w(A B), fn chart ->
                {chart, light_camera_contrary(optics[chart], table_camera[chart], onward)}
              end),
            transported_two: transported["ROOMING/02"],
            transported_bearings: transported
          }
        end)

      [first, second] = pockets
      offset = difference(second.pretend.ordinates, first.pretend.ordinates)

      %{
        door: id,
        own_aperture: own_aperture,
        opening_cap: SeatBackCap.read(eye, own_aperture.charts["A"].hit),
        cap_closure: CapClosure.read(id, eye, onward, pockets),
        door_source: door["source"],
        regarding: %{
          carrier: "Human PIVOTING of Regarding",
          eye: eye,
          toward: door["threshold"],
          direction: onward
        },
        threshold: door["threshold"],
        first: door["first"],
        bearing: onward,
        source_bearing: from,
        pivot: seat,
        signed_axis: normal,
        degrees: degrees,
        inverse_degrees: -degrees,
        rotated_seat: pivot.(seat),
        first_residual:
          MaterialRibbon.norm(MaterialRibbon.sub(hd(pockets).center, door["first"])),
        threshold_residual:
          gallery_residual([antecedent["threshold"]], [door["threshold"]], pivot),
        outline_residual: gallery_residual(antecedent["points"], door["points"], pivot),
        finite_shell_limit: limit,
        plan: %{
          plan
          | charts:
              Map.new(plan.charts, fn {side, references} ->
                {side, Map.put(references, :selected_cut, references.cuts[id])}
              end)
        },
        selected_plan: selected_plan,
        inspection: GalleryInspection.plan(world, eye, plan.middle_plan, doors),
        post_pivot_residual: gallery_residual(fixed, fixed, pivot),
        post_inverse_residual: gallery_residual(Enum.map(fixed, pivot), fixed, inverse),
        pretend: %{
          opening:
            Map.put(opening, :source, "responsive-registration.json#/doors/#{index}/points"),
          offset: offset,
          reverse_offset: MaterialRibbon.scale(offset, -1)
        },
        pockets: pockets,
        mounted: nil
      }
    end
  end

  defp transported_read(stock, eye, direction) do
    hit = ProjectioningManifold.finite_incidence(stock, eye, direction)

    limit =
      case hit do
        nil -> :parallel
        %{parameter: parameter} when parameter <= 0 -> :behind
        %{inside: false} -> :outside
        _ -> :finite_hit
      end

    %{
      parameter: hit && hit.parameter,
      finite_hit: limit == :finite_hit,
      limit: limit,
      uv: hit && hit.uv,
      side: hit && hit.signed,
      return_residual:
        if(hit, do: MaterialRibbon.norm(MaterialRibbon.sub(step_back(hit, direction), eye))),
      receiver: nil
    }
  end

  defp step_back(hit, direction) do
    MaterialRibbon.sub(hit.point, MaterialRibbon.scale(direction, hit.parameter))
  end

  defp light_camera_contrary(optics, camera, bearing) do
    %{target: %{point: target, basis: %{normal: normal}}, chart: chart} = camera
    light_origin = optics["projection"]["origin"]
    camera_origin = camera.mount.origin
    displacement = MaterialRibbon.sub(camera_origin, light_origin)

    signed_bearing =
      MaterialRibbon.sub(
        CardRelationings.point(bearing, chart),
        CardRelationings.point([0, 0, 0], chart)
      )

    camera_depth = MaterialRibbon.dot(displacement, signed_bearing)
    arrival = fn origin -> MaterialRibbon.dot(MaterialRibbon.sub(target, origin), normal) end

    %{
      light_origin: light_origin,
      camera_origin: camera_origin,
      camera_minus_light: displacement,
      origin_separation: MaterialRibbon.norm(displacement),
      depth_difference: camera_depth,
      equal_depth: abs(camera_depth) < 1.0e-9,
      light_arrival: arrival.(light_origin),
      camera_arrival: arrival.(camera_origin),
      light_distance: MaterialRibbon.norm(MaterialRibbon.sub(target, light_origin)),
      camera_distance: camera.aimed.ray.cut && camera.aimed.ray.cut.parameter,
      replacement: :refused_distinct_optical_origin
    }
  end

  defp gallery_own_aperture(
         %{"id" => id, "points" => points, "bearing" => bearing} = door,
         eye,
         index
       ) do
    own = gallery_opening(door)
    source = "responsive-registration.json#/doors/#{index}/points"
    cut = ProjectioningManifold.finite_incidence(points, eye, bearing)
    returned = cut && MaterialRibbon.sub(cut.point, MaterialRibbon.scale(bearing, cut.parameter))

    %{
      source: source,
      table_camera: table_camera_reads(points, own.center, source),
      charts:
        Map.new(~w(A B), fn side ->
          sign = &CardRelationings.point(&1, side)
          vector = &MaterialRibbon.sub(sign.(&1), sign.([0, 0, 0]))

          {side,
           %{
             four: Enum.map(points, sign),
             origin: sign.(own.center),
             basis: Enum.map(own.axes, vector),
             eye: sign.(eye),
             direction: vector.(bearing),
             hit: cut && sign.(cut.point),
             return: returned && sign.(returned)
           }}
        end),
      incidence: cut && Map.take(cut, [:inside, :parameter, :uv]),
      inverse_residual: returned && MaterialRibbon.norm(MaterialRibbon.sub(returned, eye)),
      first_missing: if(InauguralComingAboard.pockets(id) == [], do: :directed_receiver)
    }
  end

  defp table_camera_reads(four, center, source) do
    Map.new(~w(A B), fn side ->
      {side,
       four
       |> ProjectioningManifold.table_camera_regard(center, side)
       |> Map.put(:target_source, source)}
    end)
  end

  defp gallery_opening(%{"points" => [low, across, high, _], "bearing" => forward}) do
    %{
      center: low |> MaterialRibbon.add(high) |> MaterialRibbon.scale(0.5),
      axes: [
        low |> difference(across) |> MaterialRibbon.unit(),
        high |> difference(across) |> MaterialRibbon.unit(),
        forward
      ]
    }
  end

  defp gallery_pocket(door, pocket, center, stock, face_read, face_return) do
    [u, v, station] = ordinates = face_read.(center)
    corners = Enum.map(stock, face_read)
    half_width = door["width"] / 2
    half_height = door["height"] / 2
    lateral = half_width - Enum.max(Enum.map(corners, fn [u, _, _] -> abs(u) end))
    {bottom, top} = Enum.min_max(Enum.map(corners, fn [_, v, _] -> v end))
    margins = %{lateral: lateral, top: half_height - top, bottom: bottom + half_height}

    %{
      address: "#{door["id"]}/PRETEND/Pocketing/#{pocket["ordinal"]}",
      antecedent: pocket["key"],
      ordinates: ordinates,
      projected_address: [u, v],
      projection_extent: -station,
      opening_margins: margins,
      inside_opening: Enum.all?(Map.values(margins), &(&1 >= 0)),
      returned_center: face_return.(center),
      inverse_residual:
        gallery_residual([center | stock], [pocket["center"] | pocket["footprint"]], face_return)
    }
  end

  defp gallery_residual(from, toward, transform) do
    Enum.zip_with(from, toward, fn a, b ->
      MaterialRibbon.norm(MaterialRibbon.sub(transform.(a), b))
    end)
    |> Enum.max()
  end

  defp turn_about(point, pivot, axis, radians) do
    MaterialRibbon.add(pivot, RoomRibbon.rotate(MaterialRibbon.sub(point, pivot), axis, radians))
  end

  def here_chart(side),
    do: %{
      "originatingHere" => @source["here"]["center"],
      "hereChart" => CardRelationings.point(@source["here"]["center"], side),
      "hereBasis" => @source["here"]["basis"],
      "groundwardToHere" => @source["here"]["fromGround"]
    }

  def chart(point, origin, basis) do
    displacement = difference(point, origin)
    Enum.map(basis, &dot(&1, displacement))
  end

  def resolve(ordinates, origin, basis) do
    Enum.zip(ordinates, basis)
    |> Enum.reduce(origin, fn {amount, axis}, point ->
      Enum.zip_with(point, axis, &(&1 + amount * &2))
    end)
  end

  def pocket_reference(pocket, [u, v] = address, side) do
    here = @source["here"]
    [u_span, v_span] = pocket["halfSpans"]
    span = @source["address"]["addressHalf"]
    native = [u * u_span / span, v * v_span / span, 0]
    point = resolve(native, pocket["center"], pocket["basis"])
    local = chart(point, here["center"], here["basis"])
    table_chart = @source["tongue"]["cup"]["local"]
    cross = resolve([u, v, 0], @source["seam"]["throat"], [[1, 0, 0], [0, 1, 0], [0, 0, 1]])
    cross_four = resolve([u, v, 0], here["center"], here["basis"])

    here_to_pocket =
      Enum.map(here["basis"], &Enum.map(pocket["basis"], fn axis -> dot(axis, &1) end))

    %{
      "source" => pocket["key"],
      "road" => pocket["road"],
      "sourceTurn" => pocket["turn"],
      "sourceAddress" => address,
      "pocketCenter" => pocket["center"],
      "nativeOrdinates" => native,
      "pocketBasis" => pocket["basis"],
      "signedApproach" => pocket["signedRay"],
      "point" => point,
      "inHereBasis" => local,
      "hereToPocketOrigin" => chart(here["center"], pocket["center"], pocket["basis"]),
      "hereToPocketAxes" => here_to_pocket,
      "recoveredPoint" => resolve(local, here["center"], here["basis"]),
      "reciprocal" => CardRelationings.point(point, "B"),
      "reciprocalReturn" =>
        point |> CardRelationings.point("B") |> CardRelationings.native_point("B"),
      "localView" => CardRelationings.point(point, side),
      "cross" => cross,
      "crossing" => cross_four,
      "cupBearing" => table_chart["reciprocal"]
    }
  end

  def read(state, optics, side) do
    pocket = state["pocket"]
    reference = state["pocket_reference"]
    fraction = optics["interpolation"]
    half = optics["seam_half"] || 0

    %{
      rooming: state["rooming"],
      tongue: Enum.at(@source["tongue"]["chartSamples"], optics["tongue_sample"] || 0),
      bellows:
        if(optics["preview_aperture"], do: Enum.at(@source["bellows"], state["slice"] || 0)),
      pocket: pocket,
      reference: if(reference, do: pocket_reference(pocket, reference["address"], side)),
      interpolation:
        if(fraction != nil, do: Enum.find(@source["material"], &(&1["fraction"] == fraction))),
      seam_half: half,
      seam: seam_position(half, side),
      ready: optics["ready_threshold"] != nil && optics["ready_threshold"] == reference
    }
  end

  def change(state, "A", "originate_rooming", %{"name" => name} = data) when is_binary(name) do
    name = String.trim(name)
    door = data["door"] && ResponsiveApproach.rooming(data["door"])

    cond do
      state["rooming"] ->
        {:error, "Your originating ROOMING is retained. Elect a Pocketing FROM that Standing."}

      data["door"] && is_nil(door) ->
        {:error, "Elect a registered Gallery Door."}

      byte_size(name) > 480 || !Regex.match?(~r/[\p{L}\p{N}]/u, name) ->
        {:error, @source["questions"]["rooming"]}

      true ->
        room = %{
          "name" => name,
          "here" => @source["here"]["center"],
          "source" => hd(@source["pockets"])["room"]
        }

        room =
          case door do
            nil -> room
            %{"id" => "ROOMING/01"} -> Map.put(room, "door", door["id"])
            %{} -> Map.merge(room, %{"door" => door["id"], "source" => door["thresholdSource"]})
          end

        {:ok, Map.put(state, "rooming", room),
         "Originating ROOMING · THIS ONE STEWARDLY CO-CAPTAIN COB", room}
    end
  end

  def change(%{"pocket" => %{"key" => id}} = state, "A", "elect_pocket", %{"id" => id}),
    do: {:ok, state, "Regard the already elected prospective Pocketing", %{"source" => id}}

  def change(%{"rooming" => room} = state, "A", "elect_pocket", %{"id" => id})
      when is_map(room) do
    case Enum.find(@source["pockets"], &(&1["key"] == id && &1["room"] == room["source"])) do
      nil ->
        {:error,
         "This Pocketing has no inherited signed address in the elected comparative ROOMING."}

      pocket ->
        next = state |> Map.put("pocket", pocket) |> Map.put("pocket_reference", nil)
        {:ok, next, "Prospective Pocketing", pocket_reference(pocket, [0, 0], "A")}
    end
  end

  def change(_state, _side, "elect_pocket", _data), do: {:error, @source["questions"]["rooming"]}

  def change(%{"pocket" => pocket} = state, "A", "particularize", %{"u" => u, "v" => v})
      when is_map(pocket) do
    with {:ok, u} <- ordinate(u),
         {:ok, v} <- ordinate(v),
         true <- SeventeenthReference.bounded_address?([u, v]) do
      reference = %{"address" => [u, v], "pocket" => pocket["key"]}
      reading = pocket_reference(pocket, [u, v], "A")

      {:ok, Map.put(state, "pocket_reference", reference),
       "Secondary INQUIRING-MENTING · particular HERE HERE", reading}
    else
      _ ->
        {:error,
         "Use a signed u and v inside the inherited TWO footprint, including its finite stock."}
    end
  end

  def change(_state, _side, "particularize", _data),
    do: {:error, @source["questions"]["pocketing"]}

  def change(%{"pocket" => pocket} = state, side, "regard_pocket", _data) when is_map(pocket) do
    reference = state["pocket_reference"]
    reading = pocket_reference(pocket, (reference && reference["address"]) || [0, 0], side)
    {:ok, focus(state, side, reading["localView"]), "Regard the elected Pocketing", reading}
  end

  def change(_state, _side, "regard_pocket", _data),
    do: {:error, @source["questions"]["pocketing"]}

  def change(state, side, "interpolate", %{"index" => index}) when index in 0..4 do
    member = Enum.at(@source["material"], index)

    reading =
      Map.merge(member, %{
        "office" => "PRETEND embodied Interpolationing and prospective Deformationing",
        "sacral" => @source["here"]["sacral"],
        "reciprocalCorners" => Enum.map(member["corners"], &CardRelationings.point(&1, "B"))
      })

    {:ok, put_optic(state, side, "interpolation", member["fraction"]),
     "AT REST material comparison", reading}
  end

  def change(state, side, "seam_half", %{"delta" => delta}) when delta in [-1, 1] do
    previous = get_in(state, ["views", side, "seam_half"]) || 0
    next = previous + delta

    if next in 0..length(@seam["halfSections"]) do
      before = seam_position(previous, side)
      after_read = seam_position(next, side)
      scope = Map.merge(before.scope, %{from_index: previous, toward_index: next})

      reading = %{
        "from" => before.consumed,
        "toward" => after_read.consumed,
        "extent" => @seam["half"],
        "far" => @seam["far"],
        "office" => "PRETEND · inherited quarter trace",
        "out_reading" =>
          AtRestStationRegistration.out_read(scope, side, :seam_half, [before.point], [
            after_read.point
          ]),
        "before" => before,
        "after" => after_read,
        "return" => before
      }

      {:ok, put_optic(state, side, "seam_half", next), "THREE SEAM · half extent", reading}
    else
      {:error,
       "The inherited quarter trace has reached its last complete half extent in this comparison."}
    end
  end

  def change(state, side, "tongue_sample", %{"index" => index}) when index in 0..2 do
    sample = Enum.at(@source["tongue"]["chartSamples"], index)

    {:ok, put_optic(state, side, "tongue_sample", index),
     "Tongue at the Threshold · signed interval correspondence", sample}
  end

  def change(state, side, "preview_aperture", _) do
    open = get_in(state, ["views", side, "preview_aperture"]) != true
    selected = Enum.at(@source["bellows"], state["slice"] || 0)

    reading = %{
      "open" => open,
      "slate" => @source["slate"]["center"],
      "section" => selected["index"],
      "angle" => selected["angle"],
      "qualified" => false
    }

    {:ok, put_optic(state, side, "preview_aperture", open),
     "Bellows Camera · bounded PRETEND aperture", reading}
  end

  def change(%{"pocket_reference" => reference} = state, side, "ready_threshold", _data)
      when is_map(reference) do
    reading = %{
      "office" => "READYING-MENTING · qualified engagement and Needle flip HELD",
      "pocket" => reference["pocket"],
      "address" => reference["address"],
      "needle" => @source["tongue"]["needle"],
      "footing" => @source["tongue"]["footing"],
      "axle" => @source["tongue"]["axle"],
      "pan" => @source["tongue"]["pan"]
    }

    {:ok, put_optic(state, side, "ready_threshold", reference), "Tongue at the Threshold",
     reading}
  end

  def change(_state, _side, "ready_threshold", _data),
    do:
      {:error,
       "Elect a prospective Pocketing and particularize its HERE HERE before READYING-MENTING."}

  def change(_state, _side, _operation, _data),
    do: {:error, "This PRETEND Affordmenting has no such registered operation."}

  def focus(state, side, point) do
    update_in(state, ["views", side], fn optics ->
      saved =
        optics["reference_return"] ||
          Map.new(~w(focus bearing_offset eye distance joint), &{&1, optics[&1]})

      saved = Map.update!(saved, "bearing_offset", &(&1 || 0))

      optics
      |> Map.put("reference_return", saved)
      |> Map.put("focus", point)
      |> Map.put("joint", nil)
    end)
  end

  def geometry(read, side) do
    active = read.threshold_c
    joint = @source["jointDetails"][read.optics["joint"]]

    office_paths =
      case read.card["ordinal"] do
        0 -> ~w(c-voice c-cup c-cup-rail)
        1 -> ~w(c-cup c-cup-rail c-up-by)
        2 -> ~w(c-slate c-slate-square c-pane-near c-pane-far c-monitor c-two c-four)
        3 -> ~w(c-slate c-pane-far c-seam c-seam-quarter c-up-by c-out-by)
        5 -> ~w(c-voice c-mouth-to-slate c-cage c-cup c-needle-origin c-cup-rail c-seam-quarter)
        6 -> ~w(c-axle-interval c-footing-interval c-out-by c-landing-frames)
        7 -> ~w(c-slate c-two c-four c-bow c-landing-frames)
        8 -> ~w(c-slate c-slate-square c-pane-near c-pane-far c-cage c-two c-four)
        9 -> ~w(c-pane-far c-seam-quarter c-landinging c-axle-interval c-footing-interval)
        _ -> []
      end

    paths =
      Map.to_list(
        Map.take(
          @source["paths"],
          Enum.uniq(office_paths ++ List.wrap(joint && joint["geometry"]))
        )
      )

    optical =
      if active.bellows do
        section = active.bellows

        [
          {"c-open-slate", [section["opening"], section["section"]]},
          {"c-bellows-native", [section["sight"]]},
          {"c-bellows-material", [section["comparator"]]}
        ]
      else
        []
      end

    paths = paths ++ pocket_paths(active, side) ++ material_paths(active, side) ++ optical
    halves = Enum.take(@source["seam"]["halfSections"], active.seam_half)
    paths ++ if(halves == [], do: [], else: [{"c-half-course", Enum.map(halves, & &1["path"])}])
  end

  defp seam_position(index, side) do
    sections = @seam["halfSections"]

    point =
      if index == 0,
        do: @seam["perch"],
        else: List.last(Enum.at(sections, index - 1)["path"])

    consumed = index * @seam["half"]
    total = @seam["totalSampleLength"]

    %{
      scope: %{
        source: "twentieth-c-relationings.json#/seam",
        revision: @seam_revision,
        chart: side
      },
      index: index,
      point: CardRelationings.point(point, side),
      step: @seam["half"],
      units: "EX-TENT",
      total: total,
      consumed: consumed,
      remaining: total - consumed,
      terminal: index == length(sections),
      tenth_corner: @seam["tenthCorner"],
      effect: :none
    }
  end

  defp pocket_paths(%{pocket: nil}, _side), do: []

  defp pocket_paths(state, side) do
    p = state.pocket
    ref = state.reference
    pocket = [{"c-pocket", [close(p["footprint"]), [@source["here"]["center"], p["center"]]]}]

    if ref do
      directed = [List.last(@source["tongue"]["needle"]["shaft"]), ref["point"]]

      there =
        if side == "B",
          do: [{"c-pocket-b", [Enum.map(directed, &CardRelationings.point(&1, "B"))]}],
          else: []

      ready = if state.ready, do: [{"c-threshold-ready", [directed]}], else: []

      pocket ++
        [{"c-particular", [[p["center"], ref["point"]], [ref["cross"], ref["crossing"]]]}] ++
        there ++ ready
    else
      pocket
    end
  end

  defp material_paths(%{interpolation: nil}, _side), do: []

  defp material_paths(%{interpolation: step}, side) do
    contours = [close(step["corners"]), step["excursion"]]

    there =
      if side == "B",
        do: [
          {"c-interpolation-b",
           Enum.map(contours, fn path -> Enum.map(path, &CardRelationings.point(&1, "B")) end)}
        ],
        else: []

    [{"c-interpolation", contours}, {"c-rigid-control", [close(step["rigid"])]}] ++ there
  end

  defp close(points), do: points ++ [hd(points)]
  defp put_optic(state, side, key, value), do: put_in(state, ["views", side, key], value)
  defp difference(a, b), do: Enum.zip_with(a, b, &Kernel.-/2)
  defp dot(a, b), do: Enum.zip_with(a, b, &Kernel.*/2) |> Enum.sum()

  def ordinate(value) when is_number(value) and value >= -1 and value <= 1,
    do: {:ok, Float.round(value * 1.0, 6)}

  def ordinate(value) when is_binary(value) and byte_size(value) <= 12 do
    case Float.parse(value) do
      {number, ""} -> ordinate(number)
      _ -> :error
    end
  end

  def ordinate(_), do: :error
end
