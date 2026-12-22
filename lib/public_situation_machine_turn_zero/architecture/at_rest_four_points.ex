defmodule PublicSituationMachineTurnZero.Architecture.AtRestFourPoints do
  @moduledoc "Read-only FOUR-point, finite Regarding, and existing Motor Card comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEmbodying,
    AtRestRelationRegister,
    CardMotor,
    CardRelationings,
    CivicInstrument,
    ClaspedPassage,
    EmbodiedRegarding,
    ProjectioningManifold,
    SeatEqualization,
    TheatreMotor,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @zero [0, 0, 0]
  @tolerance 1.0e-9
  @print "CR-165 · FOUR identities remain open"

  def read(tuple, reading, cards) do
    chart = tuple.chart
    sign = &CardRelationings.point(&1, chart)
    vector = &sub(sign.(&1), sign.(@zero))
    native = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
    medium = TraversalingPurchase.medium()
    body = tuple.groundward_gallery.hips
    screen = tuple.curved_leaves.references.screen
    target = tuple.curved_leaves.references.table
    eye = native["eye"]["origin"]
    left = sub(eye, vector.([0.03, 0, 0]))
    right = add(eye, vector.([0.03, 0, 0]))
    screen_pair = lines(left, right, screen.center)
    thing_pair = lines(left, right, target.point)
    five = tuple.groundward_gallery.projection.fifth
    moved_thing = add(target.point, vector.([0.25, 0, 0]))

    cases = [
      {:screen, "Screen interception", screen_pair},
      {:thing, "Working Table THROUGHBY Screen", thing_pair},
      {:five, "FIVE OVER ACROSS with finite Screen challenge", lines(left, right, five)},
      {:displaced, "Supporting target displaced +.25 across", lines(left, right, moved_thing)},
      {:withheld, "Second reference withheld", [hd(thing_pair)]},
      {:parallel, "Parallel directions",
       [hd(thing_pair), %{origin: right, direction: hd(thing_pair).direction}]},
      {:skew, "Second origin displaced out of plane",
       [hd(thing_pair), %{List.last(thing_pair) | origin: add(right, vector.([0, 0.04, 0]))}]},
      {:behind, "Rays reversed at the same origins",
       Enum.map(thing_pair, &Map.update!(&1, :direction, fn d -> scale(d, -1) end))},
      {:outside, "Supporting-plane point outside the finite Screen",
       lines(left, right, add(screen.center, vector.([screen.width, 0, 0])))}
    ]

    cases =
      Map.new(cases, fn {key, label, rays} ->
        result = resolve(rays)

        intended =
          case key do
            :screen -> %{point: screen.center, source: screen.source}
            :five -> %{point: five, source: tuple.groundward_gallery.projection.source}
            _ -> target
          end

        {key,
         %{
           label: label,
           target: intended,
           rays: rays,
           resolve: result,
           screen: Enum.map(rays, &incidence(screen, &1)),
           target_residual: if(result.point, do: norm(sub(result.point, intended.point)))
         }}
      end)

    head = head(tuple)
    cob = cob(cards, tuple, sign, vector)

    %{
      chart: chart,
      frame: tuple.frame,
      build: tuple.state.build,
      turn: tuple.state.turn,
      authority: @print,
      upper: %{
        source: "EmbodiedRegarding.read/4 · TraversalingPurchase.medium/0 · human-bearing",
        native: Map.take(native, ~w(eye sacralRay light cross residual rayParameters)),
        eye_tip:
          medium["machinePiece"]["fittings"]["human-bearing"] |> hd() |> List.last() |> sign.(),
        drawing_points:
          medium["machinePiece"]["fittings"]["human-bearing"]
          |> Enum.drop(1)
          |> Enum.map(fn line -> Enum.map(line, sign) end),
        chart_eyes: CardMotor.source()["pairedEyes"],
        two_eye_span_pretend: 0.06,
        measured_bilateral: nil,
        cases: cases,
        screen: screen,
        thing: target
      },
      lower: %{
        source: body.comparator,
        seat: native["seat"],
        eye: eye,
        pivot: native["sacral"],
        signed_pivot_axis: native["axis"],
        hips: body,
        centered_span: norm(sub(body.centered[:YT], body.centered[:XT])),
        eye_pair_span: norm(sub(right, left)),
        supported_axial_transform: nil
      },
      candidates: %{
        eyes_hips: [
          point("XT Eye · PRETEND", :origin, left, "Pair from the registered single Eye"),
          point("YT Eye · PRETEND", :origin, right, "Pair from the registered single Eye"),
          point("XT Hip", :pivot_reference, body.centered[:XT], body.comparator),
          point("YT Hip", :pivot_reference, body.centered[:YT], body.comparator)
        ],
        head_eye: [
          point("Eye", :origin, eye, "EmbodiedRegarding.read/4 · single bodily Ray"),
          head,
          point("Sacral PITTONING", :pivot, native["sacral"], "TraversalingPurchase.medium/0"),
          point(
            "Eye–Sacral intersection",
            :derived_intersection,
            native["cross"],
            "EmbodiedRegarding.read/4"
          )
        ]
      },
      phase: Map.take(reading.phase, [:posture, :buttoning, :pending]),
      conditions: conditions(cards),
      motor: Enum.map(0..9, &motor_card(&1, sign)),
      cob: cob,
      register: AtRestRelationRegister.read(tuple, cases, cob),
      independent_here:
        "An authenticated owner-local read and its coordinate chart have separate scope.",
      reciprocal_election: nil
    }
  end

  defp head(tuple) do
    if filed = tuple.reseating_purchase.acquired do
      point(
        "FOR Head · filed computational reference",
        :endpoint,
        filed.section.head.point,
        filed.section.head.source
      )
    else
      prepared = tuple.reseating_purchase.prepared

      point(
        "FOR Head · prepared comparison",
        :endpoint,
        get_in(prepared, [:section, :head, :point]),
        prepared.source || "Prepared Head position unregistered"
      )
    end
  end

  defp point(label, kind, location, source),
    do: %{name: label, kind: kind, point: location, source: source}

  defp lines(left, right, target),
    do: Enum.map([left, right], &%{origin: &1, direction: unit(sub(target, &1))})

  defp resolve([%{origin: a, direction: u}, %{origin: b, direction: v}]) do
    delta = sub(b, a)
    n = cross(u, v)
    d = dot(n, n)

    if d <= @tolerance do
      %{result: :parallel, point: nil, parameters: nil, residual: norm(cross(delta, u))}
    else
      t = dot(cross(delta, v), n) / d
      s = dot(cross(delta, u), n) / d
      x = add(a, scale(u, t))
      y = add(b, scale(v, s))
      residual = norm(sub(x, y))

      result =
        cond do
          residual > @tolerance -> :skew
          min(t, s) < -@tolerance -> :behind
          true -> :resolved
        end

      %{
        result: result,
        point: if(result == :resolved, do: x),
        parameters: [t, s],
        closest: [x, y],
        residual: residual
      }
    end
  end

  defp resolve(_), do: %{result: :unknown, point: nil, parameters: nil, residual: nil}

  defp incidence(face, ray) do
    case ProjectioningManifold.incidence(face.corners, ray.origin, ray.direction) do
      nil ->
        %{result: :parallel, cut: nil, margin: nil}

      %{uv: [u, v], parameter: t, inside: inside} = cut ->
        margin =
          Enum.min([u * face.width, (1 - u) * face.width, v * face.height, (1 - v) * face.height])

        result =
          cond do
            t < -@tolerance -> :behind
            inside -> :hit
            true -> :miss
          end

        %{result: result, cut: cut, margin: margin}
    end
  end

  defp cob(cards, tuple, sign, vector) do
    [from, toward] = AtRestEmbodying.read(cards).charts["A"].pointer.endpoints
    origin = tuple.groundward_gallery.origin
    civic = CivicInstrument.source()["registration"]["cob"]
    native_out = [0, 0, 1]

    {lo, hi} =
      civic["paths"]
      |> Enum.concat()
      |> Enum.map(&dot(sub(sign.(&1), origin), vector.(native_out)))
      |> Enum.min_max()

    %{
      inscription: [
        "THIS ONE STEWARDLY CO-CAPTAIN CO-BOBBINING THING",
        "STANDING UP FROM HERE",
        "FOR BE-HOLDING",
        "A ROUND ABOUT",
        "AROUND ABOUT FROM HERE."
      ],
      short: civic["name"],
      cross:
        reach(sign.(from), sign.(toward), vector.(unit(sub(toward, from))), vector.([0, 1, 0])),
      model:
        Map.put(
          reach(origin, sign.(civic["point"]), vector.(native_out), vector.([0, 1, 0])),
          :sampled_out,
          [lo, hi]
        ),
      keyboard: %{
        curved: 0.10046500978778147,
        chord: -0.02427777777777815,
        gain: 0.12474278756555962,
        source: "Bill XXVI · CR-164 BE-HOLDING · finite Keyboard signed margins"
      },
      mounted_extremity: nil,
      paired_hailing: nil
    }
  end

  defp reach(from, toward, axis, up) do
    delta = sub(toward, from)

    %{
      from: from,
      toward: toward,
      axis: axis,
      out: dot(delta, axis),
      transverse: dot(delta, [1, 0, 0]),
      up: dot(delta, up),
      chord: norm(delta),
      developed: nil
    }
  end

  defp conditions(cards) do
    seat = SeatEqualization.read(cards)
    material = ClaspedPassage.active(cards)
    rule = TheatreMotor.read_rule(cards)

    %{
      source: "TheatreMotor.read_rule/1 · signed prior Wall election, condition, effect",
      prepared_seat: seat["prepared"] != nil,
      active_passage: material != nil,
      purchase_taken: get_in(material, ["purchaseTaken"]) == true,
      particular_Wall: is_map(get_in(cards, ["theatre_standing", "election"])),
      rule: rule && Map.take(rule, ~w(if then ready result)),
      separate_owner_election: nil,
      authority: "Existing seated, owner and native RE-STEP guards",
      executive_effect: nil
    }
  end

  defp motor_card(n, sign) do
    %{
      ordinal: n,
      predecessor: if(n > 0, do: n - 1),
      successor: if(n < 9, do: n + 1),
      active:
        if(n < 9,
          do: "Card Motor · Adjacent Card Reservationing",
          else: "NINTH · held end of the filed Card course"
        ),
      transition:
        if(n < 9,
          do: "Native next changes the Card ordinal for PRETEND Regarding",
          else: "No successor in ZEROETH–NINE"
        ),
      refusal: "Motor purchase and RE-STEP require their separate native appointment",
      mounted_wedging: nil,
      faces:
        Map.new(["A", "B"], fn course ->
          face = CardMotor.face(n, course)
          path = hd(face["paths"])
          source = Map.take(face, ~w(id title office standing source boundary course related))

          {course,
           Map.merge(source, %{incoming: sign.(hd(path)), outgoing: sign.(List.last(path))})}
        end)
    }
  end
end
