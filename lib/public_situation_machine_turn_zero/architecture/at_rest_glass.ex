defmodule PublicSituationMachineTurnZero.Architecture.AtRestGlass do
  @moduledoc "Glass chart and source-addressed ONE to TWO Projectioning."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    AtRestRibbon,
    AtRestRegarding,
    CivicInstrument,
    AtRestTableGauge,
    HelicalNext,
    Bearingings,
    CardRelationings,
    CardThreshold,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    HeadTailRegistration,
    InscriptionResolution,
    ProjectioningManifold,
    RibbonSection,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  @historical_receiver "32b01dabbc1d4bdde645db126100f35fa2313646 · Bill XV Receiving and Regarding"
  @historical_glass (
                      body = SnailBody.model(SnailBody.new())
                      near = Enum.find(body.surfaces, &(&1.id == "inner-aperture"))
                      far = Enum.find(body.surfaces, &(&1.id == "ordinary-flat-monitor"))
                      [eye | _] = Enum.find(body.lines, &(&1.id == "projection-ray-0")).points
                      %{eye: eye, near: near, far: far}
                    )

  @source "af3e49c5d8dace7fe781a0bd90dc013ab8966f00"
  @framing_authority "ed12a5fc67972742296f0a01d6c3a3d42bd41214"
  @framing_inscription "This regarding framing stands up from here for your regarding from there, by way of standing up, up from here, here from up upon this one regarding framing plating, standing up here, over across from there for your regarding, up here over across toward there."
  @composition Path.expand(
                 "../../../docs/architecture/inspectioning/one-working-machine/composition.json",
                 __DIR__
               )
  @external_resource @composition
  @things @composition |> File.read!() |> Jason.decode!() |> Map.fetch!("things")
  @plan_table Enum.find(@things, &(&1["id"] == "table-six-wedging"))
  @paired_arcs @things
               |> Enum.filter(&(&1["id"] in ["glass-reference", "glass-particular"]))
               |> Map.new(fn %{"id" => id, "source" => source, "paths" => [path]} ->
                 {id, %{source: source <> " · " <> id, path: path}}
               end)

  @doc "Regard the inherited ordered comparison and the elected Human's actual Road in their source frames."
  def paired_arcs(cards, chart, helical \\ HelicalNext.reference()) when chart in ["A", "B"] do
    reference = Map.fetch!(@paired_arcs, "glass-reference")
    excursion = Map.fetch!(@paired_arcs, "glass-particular")
    turn = TheatreStanding.current_turn(cards)

    %{
      chart: chart,
      reference: paired_arc(reference.source, reference.path, chart),
      pocketing: arc_registration(reference.path, excursion.path, turn, chart, helical),
      excursion: paired_arc(excursion.source, excursion.path, chart),
      sided_comparison: sided_comparison(reference.path, excursion.path, chart),
      local_frame: HeadTailRegistration.acquired(turn, chart),
      acquired: acquired_arc(turn, FurnishingSurface.acquired_road(turn), chart),
      framing: regarding_framing(chart),
      limits: %{
        region:
          "Two signed WEDGINGS in a common frame are required for a Correspondencing Region.",
        receiving_pan:
          "The other Seat Pan, independent Light and second directed YT await a common signed placement."
      }
    }
  end

  defp sided_comparison(reference, particular, chart) do
    framing = regarding_framing(chart)
    [first, second, _, last] = framing.native_boundary
    normal = unit(cross(sub(second, first), sub(last, first)))
    signed_normal = signed_vector(normal, chart)
    signed_origin = CardRelationings.point(first, chart)
    table = AtRestTableGauge.table().finished_table
    finished = CardRelationings.point(table, chart)
    plan = CardRelationings.point(@plan_table["anchor"], chart)

    paired =
      Enum.zip_with(reference, particular, fn ref, arc ->
        ref_depth = dot(sub(ref, first), normal)
        arc_depth = dot(sub(arc, first), normal)

        %{
          reference_depth: ref_depth,
          particular_depth: arc_depth,
          relation: sides(ref_depth, arc_depth),
          inverse_residual:
            max(
              abs(
                ref_depth -
                  dot(sub(CardRelationings.point(ref, chart), signed_origin), signed_normal)
              ),
              abs(
                arc_depth -
                  dot(sub(CardRelationings.point(arc, chart), signed_origin), signed_normal)
              )
            )
        }
      end)

    %{
      phase: "filed originating Glass comparison",
      appointed_relation: :same_side_of_this_glass,
      filed_pair_same_side: Enum.all?(paired, &(&1.relation == :same_side)),
      glass: %{
        source: framing.geometry_source,
        corners: framing.signed_boundary,
        normal: signed_normal
      },
      paired_depths: paired,
      crossings: %{
        reference: crossings(reference, framing.native_boundary, chart),
        particular: crossings(particular, framing.native_boundary, chart)
      },
      table: %{
        finished_reference: finished,
        finished_source: "AtRestTableGauge.table/0#finished_table",
        centered_plan_reference: plan,
        centered_plan_source: "one-working-machine/composition.json · table-six-wedging",
        separation: norm(sub(finished, plan)),
        bound_common_center: nil
      },
      actual_ft_cob_arc: nil
    }
  end

  defp sides(a, b) when abs(a) < 1.0e-9 or abs(b) < 1.0e-9, do: :on_glass
  defp sides(a, b) when a * b < 0, do: :opposite_sides
  defp sides(_, _), do: :same_side

  defp crossings(path, face, chart) do
    for {[from, toward], index} <- Enum.with_index(Enum.chunk_every(path, 2, 1, :discard)),
        %{parameter: t, point: point, inside: inside} <-
          [ProjectioningManifold.incidence(face, from, sub(toward, from))],
        t >= 0 and t <= 1 do
      %{segment: index, parameter: t, point: CardRelationings.point(point, chart), inside: inside}
    end
  end

  # Compare ordered sections in the same chart. Neither the first nor the
  # last historical Glass sample can appoint the current physical COB tip.
  defp arc_registration(reference, excursion, turn, chart, helical) do
    projected = HelicalNext.regarding(helical, chart).stations
    reservations = AtRestFitment.reservations()
    sign = &CardRelationings.point(&1, chart)

    samples =
      Enum.zip_with(reference, excursion, fn a, b ->
        %{reference: sign.(a), traversaling: sign.(b), gap: norm(sub(a, b))}
      end)

    last = List.last(excursion)

    %{
      reservations: reservations,
      samples: samples,
      terminal_comparison: traversaling_reservation(chart),
      helical_source: helical.source,
      stations:
        Enum.zip_with(helical.stations, projected, fn station, frame ->
          %{
            index: station.index,
            point: frame.point,
            basis: frame.basis,
            reference_gap: norm(sub(station.point, last))
          }
        end),
      binding: arc_binding(turn),
      fit: :finite_tip_and_fold_unqualified
    }
  end

  def traversaling_reservation(chart) when chart in ~w(A B) do
    excursion = Map.fetch!(@paired_arcs, "glass-particular").path
    sign = &CardRelationings.point(&1, chart)
    # One traversal reservation measured back along the terminal segment.
    [last, previous | _] = Enum.reverse(excursion)
    segment = sub(previous, last)
    interval = AtRestFitment.reservations().over_across

    if norm(segment) >= interval do
      along = add(last, scale(unit(segment), interval))
      %{from: sign.(along), toward: sign.(last), extent: norm(sub(along, last))}
    end
  end

  defp arc_binding(%{"index" => index, "reciprocalSuccession" => receipt}) when is_map(receipt) do
    ledger = receipt["authoredMarks"]
    pointer = get_in(receipt, ~w(groundwardCoursing pointer))

    marks =
      if is_map(ledger) do
        ordered = Enum.map(ledger["marks"], &Map.take(&1, ~w(identity address)))

        %{
          revision: ledger["revision"],
          count: length(ordered),
          digest: FurnishingSurface.digest(:erlang.term_to_binary(ordered, [:deterministic])),
          road: ledger["road"],
          extent: ledger["markDerivedExtent"]
        }
      end

    %{
      turn: index,
      material: receipt["material"],
      revision: receipt["revision"],
      file: get_in(receipt, ~w(authoredOrigin descriptor revision)),
      marks: marks,
      pointer:
        if(pointer && pointer["authoredRevision"] == receipt["revision"],
          do: Map.take(pointer, ~w(authoredRevision pointerInterval preparedSeventh))
        )
    }
  end

  defp arc_binding(_), do: nil

  def regarding_framing(chart) when chart in ["A", "B"] do
    world = Computatorium.native_world()
    [_, _, z] = origin(world)
    boundary = face_at(world["stock"]["cb:glass"]["bounds"], z)

    %{
      authority: @framing_authority,
      inscription: @framing_inscription,
      locality: "NINTH · finite Glass face",
      geometry_source: "Computatorium.native_world/0#/stock/cb:glass/bounds",
      chart: chart,
      native_boundary: boundary,
      signed_boundary: Enum.map(boundary, &CardRelationings.point(&1, chart))
    }
  end

  defp acquired_arc(
         %{
           "index" => index,
           "reciprocalSuccession" => %{"revision" => term, "material" => material}
         },
         %{"path" => [_, _ | _] = path, "registration" => registration, "source" => source} =
           road,
         chart
       ) do
    paired_arc(source, path, chart)
    |> Map.merge(%{
      registration: registration,
      turn: index,
      term: term,
      material: material,
      interval: road["interval"],
      receiving_address: road["receivingAddress"]
    })
  end

  defp acquired_arc(_, _, _), do: nil

  defp paired_arc(source, native, chart) do
    arc = Bearingings.arc(native, chart)

    %{
      source: source,
      native: native,
      points: arc["path"],
      developed: arc["developed"],
      inverse_residual:
        Enum.zip_with(native, arc["path"], fn original, point ->
          norm(sub(original, CardRelationings.native_point(point, chart)))
        end)
        |> Enum.max()
    }
  end

  def origin(world) do
    [_, [_, _, z]] = world["stock"]["cb:glass"]["bounds"]
    [left, right] = ProjectioningManifold.reliable()["seam"]
    [x, y, _] = scale(add(left, right), 0.5)
    [x, y, z]
  end

  def read(cards) do
    world = Computatorium.native_world()
    glass = world["stock"]["cb:glass"]["bounds"]
    [left, right] = edge = ProjectioningManifold.reliable()["seam"]
    [_, _, z] = head = origin(world)
    across = unit(sub(right, left))
    up = Computatorium.axes().up
    basis = [across, up, cross(across, up)]
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    eye = body["eye"]["origin"]
    sight = body["eye"]["direction"]
    one_normal = scale(sight, -1)
    hip = sub(body["hips"]["right"], body["hips"]["left"])
    one_across = unit(sub(hip, scale(one_normal, dot(hip, one_normal))))

    one =
      ProjectioningManifold.square(
        body["cross"],
        [one_across, cross(one_normal, one_across), one_normal],
        1
      )

    [pocket | _] = CardThreshold.source()["pockets"]
    two = ProjectioningManifold.square(pocket["center"], pocket["basis"], 2)
    [[_, _, monitor_z], _] = monitor = world["stock"]["cb:monitor"]["bounds"]
    needle = RibbonSection.head(pocket["center"], eye)
    profile = AtRestRibbon.comparison()

    context = %{
      head: head,
      basis: basis,
      glass: glass,
      one: one,
      two: two,
      receiver: pocket["footprint"]
    }

    toward = EmbodiedRegarding.receiving(pocket, [0, 0], 0, "A")

    %{
      source: @source,
      glass: %{
        head: head,
        head_b: reciprocal(head),
        basis: basis,
        post: [head, add(head, up)],
        face: face_at(glass, z),
        edge: edge,
        issuing_separation: 0,
        bounds: glass
      },
      body: %{
        chest: FurnishingSurface.chest_reference(),
        sacrum: body["sacral"],
        hips: body["hips"],
        voice: [
          needle["voiceTerminus"],
          needle["bodilyOrigin"]["neck"],
          needle["bodilyOrigin"]["rearCup"]
        ]
      },
      cage: cage(head, basis),
      needle: Map.take(needle, ~w(cageSource opening openingCenter needle frame)),
      ribbon: %{
        width: profile["profile"]["sourceWidth"],
        alternate_width: 0.12,
        thickness: profile["profile"]["mountedThickness"],
        comparison_thickness: profile["profile"]["borrowedComparisonThickness"],
        profile: trial_profile(needle, profile["profile"]),
        opening_margin: profile["lip"]["comparisonMargins"] |> List.flatten() |> Enum.min(),
        road: InscriptionResolution.road_identity(),
        held_tail: nil,
        prospect: prospect(cards)
      },
      one: one,
      two: two,
      receiver: pocket["footprint"],
      eye: %{
        from: eye,
        direction: sight,
        one: ProjectioningManifold.incidence(one["corners"], eye, sight),
        monitor: ProjectioningManifold.incidence(face_at(monitor, monitor_z), eye, sight),
        direct_two: ProjectioningManifold.incidence(two["corners"], eye, sight),
        aimed_monitor_through: toward["monitorThrough"]
      },
      light: toward["projection"],
      addresses:
        for(
          {label, address} <- [
            {"Center", [0, 0]},
            {"Interior", [0.1, -0.05]},
            {"Finite receiver refusal", [0.2, 0]},
            {"Lower-left XT", [-1, -1]}
          ],
          do: relay(context, label, address)
        )
    }
  end

  @doc "Read the inherited Glass Pair and the native finite receiver in their separate frames."
  def engagingmenting(cards, chart) when chart in ~w(A B) do
    local = read(cards)
    native = &CardRelationings.point(&1, chart)
    [[_, _, low], [_, _, high]] = local.glass.bounds
    [_, _, normal] = local.glass.basis

    %{
      archive: historical_glass(),
      current: %{
        source: "AtRestGlass.read/1 · cb:glass and native TWO receiver",
        zero: native.(local.glass.head),
        front: Enum.map(face_at(local.glass.bounds, high), native),
        back: Enum.map(face_at(local.glass.bounds, low), native),
        normal: signed_vector(normal, chart),
        stock_depth: high - low,
        receiver: Enum.map(local.receiver, native),
        monitor: native_hit(local.eye.monitor, native),
        eye: %{
          origin: native.(local.eye.from),
          direction: signed_vector(local.eye.direction, chart)
        },
        light: %{
          origin: native.(local.light["origin"]),
          direction: signed_vector(local.light["direction"], chart)
        },
        samples:
          Enum.map(Enum.take(local.addresses, 3), fn sample ->
            %{
              address: sample.address,
              receiver: native_hit(sample.receiving, native),
              reverse: native_hit(sample.reverse, native),
              stock: if(sample.stock_hit, do: native.(sample.stock_hit)),
              finite_computation: sample.computational,
              material_passage: sample.physical,
              inverse_residual: max(sample.source_error, sample.reciprocal_error)
            }
          end)
      },
      mounted_e3_transform: nil,
      mounted_independent_receiver: nil
    }
  end

  @doc "The seated Eye-to-Cross and fixed horizontal controls, signed in the elected chart."
  def screen_incidence(chart) when chart in ~w(A B) do
    stock = Computatorium.native_world()["stock"]
    glass = stock["cb:glass"]["bounds"]
    monitor = stock["cb:monitor"]["bounds"]
    [_, [_, _, glass_far]] = glass
    [[_, _, glass_near], _] = glass
    [_, [_, _, monitor_far]] = monitor

    eye = CivicInstrument.source()["registration"]["eye"]
    cross = CivicInstrument.source()["cross"]["point"]
    sign = &CardRelationings.point(&1, chart)
    from = sign.(eye)
    toward = sign.(cross)
    ray = sub(toward, from)
    [x, _, z] = cross
    fixed = sub(sign.([x, Enum.at(eye, 1), z]), from)
    slate = Enum.find(AtRestRegarding.standings(chart), &(&1.id == "flat"))

    faces = [
      {"Near Glass", "source-world.json#/stock/cb:glass",
       Enum.map(face_at(glass, glass_near), sign)},
      {"Far Glass", "source-world.json#/stock/cb:glass",
       Enum.map(face_at(glass, glass_far), sign)},
      {"Far Monitor", "source-world.json#/stock/cb:monitor",
       Enum.map(face_at(monitor, monitor_far), sign)},
      {"NINTH Flat", slate.source, slate.signed}
    ]

    %{
      source: "CivicInstrument.source/0 · filed Seat, Eye and Cross",
      from: from,
      toward: toward,
      faces:
        for {name, source, corners} <- faces do
          aimed = screen_hit(corners, from, ray)
          center = scale(Enum.reduce(corners, &add/2), 0.25)

          %{
            name: name,
            source: source,
            center: center,
            basis: ProjectioningManifold.finite_basis(corners),
            aimed: aimed,
            offset: if(aimed, do: sub(aimed.point, center)),
            horizontal: screen_hit(corners, from, fixed),
            reverse: screen_hit(corners, toward, scale(ray, -1)),
            physical_clearance: nil
          }
        end
    }
  end

  defp screen_hit(corners, origin, direction) do
    case ProjectioningManifold.finite_incidence(corners, origin, direction) do
      %{inside: inside, parameter: t} = hit ->
        Map.put(hit, :on_segment, inside and t > 0 and t < 1)

      nil ->
        nil
    end
  end

  defp historical_glass do
    %{eye: eye, near: near, far: far} = @historical_glass
    near_origin = layer_origin(near)
    far_origin = layer_origin(far)
    interval = sub(far_origin, near_origin)
    axis = unit(interval)
    between = scale(add(near_origin, far_origin), 0.5)

    %{
      source: @historical_receiver,
      geometry: "SnailBody.model/1 · archived Eye chart",
      eye: eye,
      near: signed_layer(near, near_origin),
      far: signed_layer(far, far_origin),
      intervening: norm(interval),
      through: %{
        between: trace_layers(near, far, eye, between),
        beyond: trace_layers(near, far, eye, add(far_origin, scale(axis, 0.20))),
        outside: trace_layers(near, far, eye, add(between, [0.33, 0, 0])),
        reverse: trace_layers(near, far, eye, sub(eye, scale(axis, 0.20)))
      },
      mounted: nil
    }
  end

  defp trace_layers(near, far, eye, target) do
    direction = sub(target, eye)

    %{
      toward: target,
      near: optical_hit(near, eye, direction),
      far: optical_hit(far, eye, direction)
    }
  end

  defp optical_hit(layer, eye, direction) do
    hit = ProjectioningManifold.incidence(layer.points, eye, direction)
    Map.put(hit, :forward, hit.inside and hit.parameter > 0)
  end

  defp signed_layer(%{id: id, points: [first, second, _, last] = points}, origin) do
    %{
      id: id,
      corners: points,
      origin: origin,
      width: norm(sub(first, second)),
      height: norm(sub(first, last))
    }
  end

  defp layer_origin(%{points: points}), do: scale(Enum.reduce(points, &add/2), 0.25)
  defp native_hit(nil, _), do: nil
  defp native_hit(hit, point), do: Map.update!(hit, :point, point)

  defp signed_vector(vector, chart),
    do: sub(CardRelationings.point(vector, chart), CardRelationings.point([0, 0, 0], chart))

  defp face_at([[low_x, low_y, _], [high_x, high_y, _]], z) do
    [[low_x, low_y, z], [high_x, low_y, z], [high_x, high_y, z], [low_x, high_y, z]]
  end

  defp trial_profile(needle, profile) do
    [axis, across, normal] = get_in(needle, ~w(proposedVoiceTransform receiver basis))
    opening = Enum.take(needle["opening"], 4)
    center = needle["openingCenter"]

    corners =
      for {u, v} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}] do
        offset =
          add(
            scale(across, u * profile["sourceWidth"] / 2),
            scale(normal, v * profile["borrowedComparisonThickness"] / 2)
          )

        add(center, offset)
      end

    %{
      corners: corners,
      hits: Enum.map(corners, &ProjectioningManifold.incidence(opening, &1, axis))
    }
  end

  defp cage(head, [across, up, outward]) do
    cage = InscriptionResolution.leading_cage()
    native = cage["native"]
    source_basis = native["from"]["basis"]
    source_toe = native["leadingToe"]
    chart = [outward, across, up]

    transform = fn point ->
      point |> CardThreshold.chart(source_toe, source_basis) |> CardThreshold.resolve(head, chart)
    end

    toes = Enum.map([source_toe, native["trailingToe"]], transform)

    %{
      source: cage["source"],
      id: cage["id"],
      interval: cage["interval"],
      letter: cage["letter"],
      allocation: cage["allocation"],
      ordered_faces: Enum.map(native["faces"], &Enum.map(&1, transform)),
      toes: toes,
      native_toes: [source_toe, native["trailingToe"]],
      ribbon: Enum.map(native["ribbon"], &Enum.map(&1, transform)),
      native_basis: source_basis,
      glass_basis: chart,
      inverse_residual:
        norm(
          sub(
            CardThreshold.resolve(
              CardThreshold.chart(hd(toes), head, chart),
              source_toe,
              source_basis
            ),
            source_toe
          )
        ),
      support: nil
    }
  end

  defp relay(
         %{head: head, basis: basis, one: one, two: two, receiver: receiver, glass: glass},
         label,
         [u, v] = address
       ) do
    local = [u, v, 0]
    input = CardThreshold.resolve(local, one["center"], one["basis"])
    screen = CardThreshold.resolve(local, head, basis)
    target = CardThreshold.resolve(local, two["center"], two["basis"])
    direction = sub(target, screen)
    [[low_x, low_y, low_z], [high_x, high_y, high_z]] = glass
    parameter = ((low_z + high_z) / 2 - high_z) / List.last(direction)
    [sx, sy, _] = stock = add(screen, scale(direction, parameter))

    stock_hit =
      parameter > 0 and parameter < 1 and sx > low_x and sx < high_x and sy > low_y and
        sy < high_y

    qualified = abs(u) <= 0.5 and abs(v) <= 0.5
    recovered = CardThreshold.chart(target, two["center"], two["basis"])

    reverse =
      ProjectioningManifold.incidence(face_at(glass, high_z), target, scale(direction, -1))

    target_b = reciprocal(target)
    screen_b = reciprocal(screen)
    incidence = ProjectioningManifold.incidence(receiver, screen, direction)

    incidence_b =
      ProjectioningManifold.incidence(
        Enum.map(receiver, &reciprocal/1),
        screen_b,
        sub(target_b, screen_b)
      )

    %{
      label: label,
      address: address,
      one: input,
      glass: screen,
      two: target,
      b: %{one: reciprocal(input), glass: screen_b, two: target_b, receiving: incidence_b},
      receiving: incidence,
      reverse: reverse,
      returned: recovered,
      source_error:
        norm(sub(CardThreshold.resolve(recovered, one["center"], one["basis"]), input)),
      reciprocal_error: norm(sub(CardRelationings.native_point(target_b, "B"), target)),
      xt_extent: norm(sub(target, two["center"])),
      in_one: qualified,
      in_two: abs(u) <= 1 and abs(v) <= 1,
      computational: qualified and incidence.inside,
      physical: false,
      stock_hit: if(stock_hit, do: stock)
    }
  end

  defp prospect(cards) do
    with {:ok, proposal, road} <- AtRestRibbon.registered_prospect(cards) do
      head_tail = HeadTailRegistration.read(proposal, road, nil)

      %{
        draft: proposal["draftDigest"],
        road: head_tail["road"],
        head: head_tail["head"],
        tail: head_tail["tail"],
        receiving: head_tail["receiving"]
      }
    else
      _ -> nil
    end
  end

  defp reciprocal(point), do: CardRelationings.point(point, "B")
end
