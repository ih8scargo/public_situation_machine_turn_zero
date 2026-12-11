defmodule ConjointRegardingWitness do
  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestOnOn,
    AtRestScene,
    CardMotor,
    CardRelationings,
    ClosingFraming,
    Computatorium,
    ConjointDiorama,
    EmbodiedRegarding,
    FurnishingSurface,
    HeadTailRegistration,
    NinthPerch,
    ProjectioningManifold,
    SeatEqualization,
    SeventhReference
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    GeometryExploration,
    MaterialRibbon,
    RoomRibbon,
    SnailBody,
    SnailWeave
  }

  import MaterialRibbon, only: [add: 2, sub: 2, norm: 1, scale: 2]

  @body_path "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @atlas_path "docs/architecture/inspectioning/one-working-machine/composition.json"
  @up [0, 1, 0]
  @epsilon 1.0e-10

  def run do
    source = ClosingFraming.read("A")
    b_source = ClosingFraming.read("B")
    world = Computatorium.native_world()
    scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
    optics = AtRestOnOn.instrument(scene)
    perch = NinthPerch.read()
    upper = Computatorium.ninth_join()
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    head_tail = HeadTailRegistration.read(proposal, road, nil)
    framing = framing(source, b_source, world["six"], optics, upper)
    closure = closure(source, road)
    body = body(cards, road, head_tail)

    %{
      build: git_revision(),
      scope: "Resolutioning FOR Regarding",
      framing: framing,
      perch: %{
        camera: upper.perch,
        toward_eighth: upper.opening,
        flat: perch.readable.corners,
        flat_center: perch.origin,
        passage: perch.optics
      },
      eye: optics.eye,
      light: optics.light,
      crossing: optics.crossing,
      cob: Map.take(scene["cob"], [:origin, :source]),
      bodily_cob: Map.take(scene["bodily-cob"], [:origin, :source, :standing]),
      closure: closure,
      prepared_footings: prepared_footings(),
      body: body
    }
  end

  defp prepared_footings do
    evidence =
      System.fetch_env!("PSM_FOUR_FRAMING_CONNECTED")
      |> File.read!()
      |> Jason.decode!()

    "f6f75dd0b7822203a30d9d77e1c99fbf81b0d0ab" = evidence["build"]
    [desktop | _] = evidence["results"]
    fit = get_in(desktop, ["onOn", "closure", "starting", "fit"])
    nil = fit["mounted"]
    nil = fit["receipt"]

    %{
      source: "Exact consolidated recursive browser · current ON-ON closure trial",
      mount: fit["mounted"],
      carriers:
        for side <- ["first", "second"] do
          Map.take(fit["carriers"][side], ~w(address section source margins))
        end
    }
  end

  defp git_revision do
    {sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    String.trim(sha)
  end

  defp framing(a, b, [[left, _, near], [right, _, far]], optics, upper) do
    true = a["acquiredCeiling"] == a["approachingFloor"]
    true = b["acquiredCeiling"] == b["approachingFloor"]
    true = a["residual"] == 0

    [
      {"floor", "Grounding Flooring FROM HERE", @up},
      {"acquiredCeiling", "Acquired Ceiling FROM HERE", scale(@up, -1)},
      {"approachingFloor", "Approaching Flooring FROM HERE", @up},
      {"nextApproachingCeiling", "THIS NEXT APPROACHING CEILING FROM HERE", scale(@up, -1)}
    ]
    |> Enum.map(fn {key, name, normal} ->
      [_, y, _] = datum = Map.fetch!(a, key)
      corners = [[left, y, near], [left, y, far], [right, y, far], [right, y, near]]
      corners = if normal == @up, do: corners, else: Enum.reverse(corners)
      reciprocal = Enum.map(corners, &CardRelationings.point(&1, "B"))
      normal_b = sub(CardRelationings.point(normal, "B"), CardRelationings.point([0, 0, 0], "B"))
      residual = inverse_error(corners, reciprocal)
      true = residual < @epsilon
      true = b[key] == CardRelationings.point(datum, "B")

      %{
        key: key,
        label: name,
        datum: datum,
        datum_b: b[key],
        center: [(left + right) / 2, y, (near + far) / 2],
        extent: [right - left, far - near],
        normal: normal,
        normal_b: normal_b,
        corners: corners,
        corners_b: reciprocal,
        reciprocal_error: residual,
        incidence: %{
          eye: incidence(corners, optics.eye.origin, optics.eye.direction),
          light: incidence(corners, optics.light.origin, optics.light.direction),
          perch: incidence(corners, upper.perch, upper.signed_direction)
        }
      }
    end)
  end

  defp incidence(corners, origin, direction) do
    case ProjectioningManifold.incidence(corners, origin, direction) do
      nil ->
        %{status: "parallel"}

      hit ->
        status =
          cond do
            hit.parameter <= @epsilon -> "origin or behind"
            !hit.inside -> "outside finite Square"
            true -> "forward finite plane hit"
          end

        Map.put(hit, :status, status)
    end
  end

  defp closure(a, road) do
    floor = a["floor"]
    ceiling = a["acquiredCeiling"]
    prepared = %{"standing" => "prepared", "floor" => floor, "ceiling" => ceiling}
    registered = %{prepared | "standing" => "acquired"}
    forged = %{registered | "ceiling" => add(ceiling, [0, 0.01, 0])}

    frame = fn record ->
      ConjointDiorama.framing([%{"index" => 1, "wholeFraming" => record}], "A")
    end

    true = frame.(prepared).completed == []
    true = frame.(forged).completed == []
    true = frame.(registered).completed == [%{turn: 1, point: ceiling}]
    true = frame.(registered).floor == a["approachingFloor"]
    true = frame.(registered).ceiling == a["nextApproachingCeiling"]
    true = frame.(registered).zero == floor

    canonical = CardRelationings.native_point(CardRelationings.point(ceiling, "B"), "B")
    inverse_delta = norm(sub(canonical, ceiling))
    true = inverse_delta < @epsilon
    true = norm(sub(add(canonical, [0, 0.01, 0]), ceiling)) > @epsilon

    first = GeometryExploration.coil(1)
    second = GeometryExploration.coil(2)
    interference = GeometryExploration.interference(first, second)
    arc = SnailBody.reference_arc()
    variance = AnchoredProjectioning.variance(road["developed"], road["chord"], nil)
    reference = SeventhReference.registered_zero(CardMotor.initial())
    true = reference["A"].zero.qualified
    true = reference["B"].zero.qualified
    ordered = reference["B"].bar.inverse
    %{qualified: false} = SeventhReference.ordered_zero(1, ordered, ordered)
    %{qualified: false} = SeventhReference.ordered_zero(0, Enum.reverse(ordered), ordered)
    [head | tail] = ordered

    %{qualified: false} =
      SeventhReference.ordered_zero(0, [add(head, [0, 0.01, 0]) | tail], ordered)

    %{
      zero: floor,
      current_extent: norm(sub(ceiling, floor)),
      acquired_to_approaching: norm(sub(ceiling, a["approachingFloor"])),
      ensuing_extent: norm(sub(a["nextApproachingCeiling"], a["approachingFloor"])),
      canonical_inverse_delta: inverse_delta,
      ordered_zero: Map.new(reference, fn {face, data} -> {face, data.zero} end),
      prepared_refused: true,
      displaced_refused: true,
      receipt: nil,
      material: Map.merge(Map.take(road, ~w(identity developed chord)), variance),
      helical_reference: %{
        version: arc.version,
        developed: arc.length,
        points: Enum.map(arc.samples, & &1.point),
        address_space: "SnailBody local chart"
      },
      woven_turns: woven_turns(arc),
      trial_coils:
        Enum.map(
          [first, second],
          &Map.take(&1, [:id, :depth, :points, :width, :thickness, :radius, :entrance])
        ),
      interference: interference
    }
  end

  defp woven_turns(arc) do
    file = "docs/visual-witnesses/snail-weave/two-woven-turns.json"
    {:ok, weave} = SnailWeave.import(File.read!(file))
    [first, second] = weave["turns"]
    [_, terminal] = first["addresses"]
    [^terminal, second_terminal] = second["addresses"]
    true = first["arc"] == second["arc"] && first["arc"] == arc.version
    [first_foot, second_foot] = weave["footings"]
    true = first_foot["address"] == terminal
    true = second_foot["address"] == second_terminal
    true = first_foot["material"] == first["material"]
    true = second_foot["material"] == second["material"]

    %{
      source: file,
      intervals: Enum.map([first, second], &Map.take(&1, ~w(quarter interval addresses status))),
      remaining_reference_extent: arc.length - second_terminal,
      scope: "Historical woven-turn material and motion ledger"
    }
  end

  defp body(cards, road, head_tail) do
    seating = SeatEqualization.read(cards)
    air = seating["airCourse"]
    atlas = Jason.decode!(File.read!(@atlas_path))
    bag = Enum.find(atlas["things"], &(&1["id"] == "wind-bag"))
    body = Jason.decode!(File.read!(@body_path))["landmarks"]
    pivot = seating["sacral"]
    seated = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    axis = seated["axis"]
    [neck, head, mouth, eye] = Enum.map(~w(neck head mouth eye), &body[&1])
    source_path = road["path"]
    true = length(source_path) >= 2

    poses =
      for {yaw, pitch} <- [{-25, 10}, {0, 0}, {25, -10}] do
        native = EmbodiedRegarding.read(yaw, "monitorPlane", nil, "A")
        swing = &rotate(&1, pivot, axis, yaw)
        carried_neck = swing.(neck)
        carried_ear = MaterialRibbon.unit(sub(swing.(body["Lear"]), swing.(body["Rear"])))
        tilt = &rotate(swing.(&1), carried_neck, carried_ear, pitch)
        true = norm(sub(native["hips"]["left"], swing.(seated["hips"]["left"]))) < @epsilon
        true = native["sacral"] == pivot
        true = abs(norm(sub(tilt.(head), tilt.(eye))) - norm(sub(head, eye))) < @epsilon

        %{
          yaw: yaw,
          head_pitch: pitch,
          hip_line: [native["hips"]["left"], native["hips"]["right"]],
          shoulders: Enum.map(~w(Lshoulder Rshoulder), &swing.(body[&1])),
          spine: [pivot, swing.(body["chest"]), carried_neck],
          head: Enum.map([head, mouth, eye], tilt),
          directing_ray: [tilt.(eye), add(tilt.(eye), scale(sub(tilt.(mouth), tilt.(head)), 5))],
          supported_seat: native["seat"]
        }
      end

    reading =
      for fraction <- [0, 0.125, 0.5, 1] do
        budget = road["developed"] * fraction

        points =
          if budget == 0, do: [hd(source_path)], else: SnailBody.prefix(source_path, budget)

        %{
          fraction: fraction,
          issued: budget,
          remaining: road["developed"] - budget,
          points: points
        }
      end

    %{
      seat: seating["seat"],
      pivot: pivot,
      cushion: air["cushionTrial"],
      pan: air["seatPan"],
      windbag: Map.take(bag, ~w(id anchor paths)),
      ports: air["windbagPorts"],
      voice: air["voice"],
      poses: poses,
      stringing: %{
        road: source_path,
        succession: reading,
        head: head_tail["head"]["projected"],
        tail: Map.take(head_tail["tail"], ~w(from point)),
        source: road["identity"]
      },
      occupied_displacement: air["occupiedDisplacement"],
      transmission_ratio: air["transmissionRatio"],
      physical_transmission: seating["physicalTransmission"]
    }
  end

  defp rotate(point, pivot, axis, degrees) do
    add(pivot, RoomRibbon.rotate(sub(point, pivot), axis, degrees * :math.pi() / 180))
  end

  defp inverse_error(a, b) do
    Enum.zip_with(a, b, fn left, right ->
      norm(sub(left, CardRelationings.native_point(right, "B")))
    end)
    |> Enum.max()
  end
end

IO.puts("window.conjoint = " <> Jason.encode!(ConjointRegardingWitness.run(), pretty: true))
