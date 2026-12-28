defmodule PublicSituationMachineTurnZero.Architecture.EncompassingCards do
  @moduledoc "The common read-only NINTH crosswalk for native Things and their authored Cards."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBilateralPurchasing,
    AtRestCenterThrough,
    AtRestFiveStations,
    AtRestGoldRing,
    AtRestHarbor,
    AtRestPipeFaces,
    AtRestRegarding,
    AtRestTableGauge,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClosingFraming,
    ClaspedSections,
    Computatorium,
    ConjointRegard,
    ContinuityProduction,
    CubicalFaceRegistration,
    GroundwardUpstanding,
    HelicalNext,
    OperativeStringing,
    ProjectioningManifold,
    ReciprocalBearings,
    RoundaboutRegarding,
    SeventhReference,
    TransverseRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Floatationing.CageRegarding

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @story_path Path.expand(
                "../../../priv/grounding/twentieth/encompassing-storybooking.json",
                __DIR__
              )
  @external_resource @story_path
  @story @story_path |> File.read!() |> Jason.decode!()
  @antecedent "40fcaa4ca1242091aa4a29622544e0478ec0041d"
  @seat_approval %{
    commit: "6ac218cfef41ada75d329c795e3e79c47adce151",
    office: "Stewardly Co-Occupancyingship",
    locality: "each independently constituted owner locality",
    cob: "The existing COB stands AS the CH Machine Piece alongside the Human.",
    perch: "The Human occupies the Perch in embodied PRETEND.",
    beholding: "COB stands FOR the Human’s BE-holding. The Human elects Regarding."
  }
  @correction "docs/engineering/hardening-appliance-hallway/one-appliance/encompassing-integrationing/regarding.md"
  @cob "THIS ONE STEWARDLY CO-CAPTAIN CO-BOBBINING THING STANDS UP FROM HERE FOR ATTENDING TOWARD THIS ONE CONSTITUTIONING HUMAN'S ATTENTIONING OVER ACROSS THERE FROM HERE."

  @things [
    {"rail", "rail", "Groundward and originating Needle"},
    {"seat", "seat", "Traversaling Seat"},
    {"projectioning-cross", "projectioning-cross", "Projectioning Crossing"},
    {"working-seam", "working-seam", "Table and S-E-A-M"},
    {"here-square", "here", "HERE Square and WEDGING"},
    {"purchase-surface-five", "table", "FIFTH Purchasing Surfacing"},
    {"six", "six", "Reliable AT REST"},
    {"particular-deformationing", nil, "Particular Deformationing"},
    {"bow-string", nil, "Bow String"},
    {"ninth-perch", "ninth-perch", "NINTH Flat and Perch"}
  ]

  @offices %{
    5 =>
      "FIFTH is the Purchasing Surfacing UP FROM and OUT AROUND ABOUT the Table. The supported finite surfacing remains HELD.",
    8 => "The Bow String keeps its own ordered endpoints. Loaded transfer remains HELD.",
    9 =>
      "THE CONSTITUTIONING HUMAN STANDS FOR REGARDING FROM UP UPON NINTH. The fitted TENTH corner remains HELD."
  }

  def index do
    @things
    |> Enum.with_index()
    |> Enum.map(fn {{_, _, title}, ordinal} ->
      %{
        ordinal: ordinal,
        title: title,
        charts: Map.new(["A", "B"], &{&1, CardMotor.face(ordinal, &1)["id"]})
      }
    end)
  end

  @doc "Existing AT REST datum and prepared FIFTH references, shared across signed Card elections."
  def reference(sources, body \\ TraversalingPurchase.medium()) do
    [zero | _] = Computatorium.native_world()["fixed"]["zero_one"]
    through = Computatorium.stringing_sections()["cob-table-through"] |> hd()
    [voice | _] = voice_path = hd(CardThreshold.source()["paths"]["c-voice"])
    [left, right] = bar = Computatorium.reference().bar
    cob = sources["bodily-cob"]
    eye = sources["regarding-eye"]
    light = sources["projectioning-light"]
    structural = sources["reciprocal-five"]
    path = structural.registration.reciprocal_five
    direct = structural.registration.direct_miss
    wall = AtRestHarbor.four_reference(path)
    gallery = sources["gallery-floor"]

    charts =
      Map.new(["A", "B"], fn chart ->
        sign = &CardRelationings.point(&1, chart)

        {chart,
         %{
           standings: AtRestRegarding.standings(chart),
           furnishing: %{
             cob: sign.(cob.origin),
             voice: Enum.map(voice_path, sign),
             cup: sign.(body["soundCup"]),
             bar: Enum.map(bar, sign),
             eye: signed_ray(eye.registration, chart),
             light: signed_ray(light.registration, chart)
           },
           orientation:
             PublicSituationMachineTurnZero.Architecture.NeedleMixingRegarding.terminal_orientation(
               chart
             ),
           reference: CardRelationings.references(chart),
           tenth: %{
             zero: sign.(zero),
             human:
               Map.new(Map.take(body, ~w(groundward seat sacral)), fn {key, point} ->
                 {key, sign.(point)}
               end),
             voice: sign.(voice),
             through: Enum.map(through, sign)
           },
           fifth: %{
             structural: Enum.map(path, sign),
             gallery: sign.(gallery.origin),
             stringing_joint: OperativeStringing.joint(chart),
             wall: %{
               face: Enum.map(wall.face, sign),
               contact: signed_hit(wall.center, sign),
               outside: signed_hit(wall.off_face, sign)
             },
             direct: %{
               ray: Enum.map([direct.from, direct.toward], sign),
               hits: Enum.map(direct.hits, &signed_hit(&1, sign)),
               through: direct.through
             }
           }
         }}
      end)

    %{
      charts: charts,
      doors: ConjointRegard.doors(),
      medium: body["standing"],
      calibration: GroundwardUpstanding.calibration(),
      bar_extent: norm(sub(right, left)),
      bar_limit: TransverseRegarding.limit(),
      source: %{
        cob: cob.source,
        bar: sources["transverse-bar"].source,
        eye: eye.source,
        light: light.source,
        zero: "source-world.json#/fixed/zero_one/0",
        human:
          "TraversalingPurchase.medium/0 · Groundward, Seat ONE and sacral; twentieth-c-relationings.json#/paths/c-voice/0",
        through:
          "Computatorium.stringing_sections/0 · composition.json#/things/cob-table-through",
        fifth: structural.source,
        wall: wall.source_id,
        gallery: gallery.source,
        purchase: "canonical_position_five/1 · tuple:purchase-surface-five · R62"
      },
      wall_inverse_residual: wall.inverse_residual
    }
  end

  defp signed_ray(%{"origin" => p, "direction" => d}, chart) do
    %{origin: CardRelationings.point(p, chart), direction: ClaspedSections.vector(d, chart)}
  end

  defp signed_hit(nil, _sign), do: nil

  defp signed_hit(%{point: point} = hit, sign), do: %{hit | point: sign.(point)}

  def read(params, current, things) when is_map(current) do
    ordinal = params["ordinal"]
    chart = params["chart"]

    cond do
      params["revision"] != current.revision ->
        {:error, :stale_revision}

      params["geometry_revision"] != current.geometry_revision ->
        {:error, :stale_geometry_revision}

      params["scope"] != current.scope ->
        {:error, :foreign_receiver}

      params["owner_scope"] != current.owner_scope ->
        {:error, :foreign_owner}

      params["turn"] != current.turn ->
        {:error, :stale_turn}

      params["draft_digest"] != current.draft_digest ->
        {:error, :stale_draft}

      # Re-authoring A → B → A restores the digest, not the original occasion.
      params["receiver_revision"] != current[:receiver_revision] or
        params["generation"] != current[:generation] or
          params["draft_order"] != current[:draft_order] ->
        {:error, :stale_receiver}

      chart not in ["A", "B"] ->
        {:error, :unregistered_chart}

      params["mode"] not in ["thing", "pretending"] ->
        {:error, :unregistered_mode}

      params["elected"] != true ->
        {:error, :missing_election}

      not is_integer(ordinal) or ordinal not in 0..9 ->
        {:error, :unregistered_ordinal}

      not ContinuityProduction.valid?(params["line"], ordinal, chart) ->
        {:error, :wrong_line_source}

      not ConjointRegard.valid?(params["conjoint"], ordinal) ->
        {:error, :wrong_conjoint_source}

      not ReciprocalBearings.valid?(params["bearings"]) ->
        {:error, :wrong_bearing_source}

      params["source"] != CardMotor.face(ordinal, chart)["id"] ->
        {:error, :wrong_source}

      true ->
        reading =
          ordinal
          |> reading(chart, things)
          |> Map.put(:square_office_binding, CardRelationings.square_office_binding(chart))
          |> Map.put(:nav_regard, CardMotor.nav_regard(ordinal, chart))
          |> Map.put(:shared_seat, shared_seat(ordinal, chart, current.turn))

        if params["comparison_chart"] == chart do
          {:ok, put_in(reading.measuring[:comparison_ref], chart)}
        else
          {:ok, put_in(reading.measuring[:comparison], comparisons(chart))}
        end
    end
  end

  @doc "Connect prepared readers through the authenticated ordinary Card election."
  def localities(reading, request, native, %{census: census, invariant_basis: basis}) do
    reading
    |> bilateral_read(native)
    |> cage_read(request["cage"], census, basis.letter)
    |> winding_read(request["winding"], basis.helical)
    |> station_read()
  end

  def localities(reading, _, _, _), do: reading

  defp bilateral_read(%{thing: thing, chart: chart, card: card} = reading, native)
       when thing in ["projectioning-cross", "purchase-surface-five", "ninth-perch"] do
    held = reading[:held_door] || AtRestGoldRing.card_purchase(native, chart)

    comparison =
      case held do
        %{state: :held, face: %{four: four}, reference: center, datum: datum, line: line} ->
          targets = AtRestCenterThrough.five_targets(%{center: center, corners: four})

          scope = %{
            card: card,
            datum: datum,
            line: line,
            door: held.door,
            occasion: held.occasion
          }

          comparison = AtRestBilateralPurchasing.centered(center, targets, scope, chart)
          [within, across] = comparison.sides
          last_target = List.last(across.arms).return
          wrap = sub(within.from, last_target)
          [zero | _] = Computatorium.native_world()["fixed"]["zero_one"]

          Map.merge(comparison, %{
            targets: targets,
            four: four,
            held: held.point,
            door_limit:
              AtRestBilateralPurchasing.door_limit(
                four,
                center,
                held.point,
                native.bar_cross.native_ordinates
              ),
            prepared_wrap: %{
              from: last_target,
              toward: within.from,
              gap: wrap,
              extent: norm(wrap)
            },
            first_missing: :same_occurrence_ordered_transfer_to_ten,
            filed_zero: %{
              point: CardRelationings.point(zero, chart),
              source: "source-world.json#/fixed/zero_one/0"
            },
            filed_zero_receiving: nil
          })

        _ ->
          %{first_missing: :held_door_cross}
      end

    Map.put(reading, :door_bilateral, comparison)
  end

  defp bilateral_read(reading, _), do: reading

  defp cage_read(%{thing: thing, chart: chart} = reading, request, census, letter)
       when thing in ["bow-string", "ninth-perch"] do
    registered =
      if is_map(request) do
        request
        |> Map.put("chart", chart)
        |> CageRegarding.read_with_return(%{summary: census})
      end

    [three, four] = SeventhReference.inscription_references()
    length_of = &String.length(String.replace(&1["text"], " ", ""))
    prepared_letter = CubicalFaceRegistration.read(letter, chart)

    Map.put(reading, :cage_addressing, %{
      census: census,
      pipe: AtRestPipeFaces.census(),
      prepared_letter:
        Map.merge(Map.take(prepared_letter, [:occurrence, :source, :toes]), %{
          glyph: letter["letter"],
          word: letter["word"],
          index: letter["index"]
        }),
      inscriptions: %{for: length_of.(three), four: length_of.(four)},
      registered: registered,
      first_missing: :same_occurrence_letter_face_seam_stitch_and_carrier
    })
  end

  defp cage_read(reading, _, _, _), do: reading

  defp winding_read(%{thing: thing, chart: chart} = reading, station, coil)
       when thing in ["particular-deformationing", "bow-string", "ninth-perch"] do
    Map.put(reading, :winding_addressing, %{
      range: coil.courses.prepared.indices,
      step_degrees: coil.station_step.degrees,
      signed: HelicalNext.regarding_station(coil, chart, station)
    })
  end

  defp winding_read(reading, _, _), do: reading

  defp station_read(%{thing: thing, chart: chart, card: card, shared_seat: seat} = reading)
       when thing in ["rail", "purchase-surface-five", "particular-deformationing"] do
    hip = %{points: [seat.hips["left"], seat.hips["right"]], sacral: seat.sacral}
    four = get_in(reading, [:held_door, :face, :four])
    stations = AtRestFiveStations.read(chart, hip, %{card: card, turn: seat.turn}, four)
    Map.put(reading, :prepared_stations, stations)
  end

  defp station_read(reading), do: reading

  @doc "The approved owner-local Seat relation for the elected Card."
  def shared_seat(ordinal, chart, turn) when ordinal in 0..9 and chart in ["A", "B"] do
    card = CardMotor.face(ordinal, chart)
    path = card_path(card, chart)
    seat = CardRelationings.source()["seat"]
    table = AtRestTableGauge.table().finished_table
    sign = &CardRelationings.point(&1, chart)
    body = TraversalingPurchase.medium()

    %{
      approval: @seat_approval,
      seat: sign.(seat),
      table: sign.(table),
      sacral: sign.(body["sacral"]),
      hips: Map.new(body["hips"], fn {office, native} -> {office, sign.(native)} end),
      perch: sign.(CardMotor.native_subject(CardMotor.face(9, chart))["point"]),
      from: hd(path),
      toward: List.last(path),
      signed_up: sub(sign.([0, 1, 0]), sign.([0, 0, 0])),
      previous: adjacent_card(ordinal - 1, chart, hd(path), :toward),
      next: adjacent_card(ordinal + 1, chart, List.last(path), :from),
      turn: turn,
      material_delta: 0,
      supported_join: nil
    }
  end

  defp adjacent_card(index, chart, anchor, office) when index in 0..9 do
    card = CardMotor.face(index, chart)
    path = card_path(card, chart)
    point = if office == :toward, do: List.last(path), else: hd(path)

    %{
      id: card["id"],
      title: card["title"],
      point: point,
      endpoint_gap: norm(sub(point, anchor))
    }
  end

  defp adjacent_card(_, _, _, _), do: nil

  defp card_path(card, "A"), do: hd(card["paths"])
  defp card_path(card, "B"), do: hd(card["across"])

  defp reading(ordinal, chart, things) do
    face = CardMotor.face(ordinal, chart)
    {id, anchor_id, title} = Enum.at(@things, ordinal)
    story = Enum.at(@story["entries"], ordinal)
    native = Map.get(things, anchor_id)
    path = card_path(face, chart)
    [from, toward] = [hd(path), List.last(path)]
    native_point = &CardRelationings.native_point(&1, chart)
    plan = plan_chord(from, toward, chart)

    %{
      ordinal: ordinal,
      title: title,
      chart: chart,
      card: face["id"],
      motor: CardMotor.regarding_controls(ordinal, chart),
      native_return_to: face["returnTo"],
      rail_line: face["register"],
      rail_source: face["source"],
      filing: face["filing"],
      historical_object: face["object"],
      height_station: "vertical-rail-#{ordinal}",
      thing: id,
      anchor: if(native, do: native.origin, else: anchor(ordinal, face)),
      anchor_source: if(native, do: native.source, else: face["id"]),
      direction: %{from: from, toward: toward, tangent: unit(sub(toward, from))},
      face: Enum.map(face["face"], &CardRelationings.point(&1, chart)),
      measuring: %{
        unit: "source extents",
        spatial: norm(sub(toward, from)),
        projected: norm(sub(List.last(plan), hd(plan))),
        plane: if(chart == "A", do: "X/Z through FROM", else: "X/Y through FROM"),
        developed: developed(path),
        samples: length(path),
        plan: plan,
        native: %{
          perimeter: face["face"],
          path: Enum.map(path, native_point),
          projected: Enum.map(plan, native_point)
        }
      },
      observations: observations(ordinal, chart, things),
      office: Map.get(@offices, ordinal, face["office"]),
      standing: face["standing"],
      story: story,
      story_source: Map.take(@story, ["path", "revision"]),
      story_digest:
        :crypto.hash(:sha256, :erlang.term_to_binary(story, [:deterministic]))
        |> Base.encode16(case: :lower),
      cob: @cob,
      correction: %{path: @correction, revision: @antecedent},
      bow: if(ordinal == 8, do: bow(face, chart))
    }
  end

  defp plan_chord([_, y, _] = from, [x, _, z], "A"), do: [from, [x, y, z]]
  defp plan_chord([_, _, z] = from, [x, y, _], "B"), do: [from, [x, y, z]]

  defp comparisons(chart) do
    [[x0, y0, z0], [x1, _, z1]] = Computatorium.native_world()["eight"]
    from = [x0, y0, z0]
    toward = [x1, y0, z1]
    space = norm(sub(toward, from))
    rail = RoundaboutRegarding.archived_remainder(chart)
    rail_chord = norm(sub(rail.toward, rail.from))
    [rail_from, rail_to] = plan_chord(rail.from, rail.toward, chart)
    world_edge = abs(x1 - x0)
    [lower, upper] = ReciprocalBearings.out()
    out = sub(upper, lower)

    %{
      plan: %{
        source: "source-world.json#/eight",
        from: CardRelationings.point(from, chart),
        toward: CardRelationings.point(toward, chart),
        extent: space
      },
      out: %{
        source: "twenty-sixth-computatorium.md · signed OUT",
        vector: out,
        extent: norm(out)
      },
      rail:
        Map.merge(rail, %{
          spatial_chord: rail_chord,
          projected_chord: norm(sub(rail_to, rail_from))
        }),
      world_edge: %{
        source: "source-world.json#/eight · +X lower edge",
        from: CardRelationings.point(from, chart),
        toward: CardRelationings.point([x1, y0, z0], chart),
        extent: world_edge,
        difference_from_rail_chord: world_edge - rail_chord
      },
      relative_to_ten: %{
        plan: space - 10,
        rail: rail.developed - 10,
        difference: rail.developed - space
      }
    }
  end

  defp developed(points) do
    points |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)
  end

  defp anchor(8, face), do: CardMotor.native_subject(face)["point"]
  defp anchor(_, face), do: face["paths"] |> hd() |> hd()

  defp observations(0, chart, things) do
    valve = ClaspedSections.valve()

    [
      observed("Axle foot", things["rail"].source, [things["rail"].origin], chart),
      observed(
        "PRETEND Needle FOR",
        "ClaspedSections.valve/0 · Station 24",
        [valve.route.origin, valve.references["Station 24"]],
        chart,
        "UP UPON awaits signed support and contact."
      )
    ]
  end

  defp observations(1, chart, things) do
    [
      locality("Physical Seat ONE", things["seat"], chart),
      locality("Seated Eye TWO", things["regarding-eye"], chart)
    ]
  end

  defp observations(2, chart, things) do
    [
      locality("Originating Eye", things["regarding-eye"], chart),
      locality("Civic X", things["projectioning-cross"], chart),
      locality("FOUR Projectioning Crossing", things["projectioning-crossing"], chart),
      crossing_camera(things["projectioning-crossing"], chart)
    ]
  end

  defp observations(3, chart, things) do
    table = AtRestTableGauge.table()

    [
      observed(
        "Structural Table → finished Table",
        things["table"].source,
        [table.structural_table, table.finished_table],
        chart
      ),
      locality("Working S-E-A-M", things["working-seam"], chart)
    ]
  end

  defp observations(4, chart, _things) do
    section = ProjectioningManifold.reliable()

    [
      observed(
        "Finite HERE Square",
        "ProjectioningManifold.reliable/0 · HERE",
        section["here"]["corners"],
        chart
      ),
      observed(
        "Shared S-E-A-M",
        "ProjectioningManifold.reliable/0 · seam",
        section["seam"],
        chart,
        "180° FOR Regarding, 135° FOR Projectioning. The 45° interchange refuses."
      )
    ]
  end

  defp observations(5, chart, things) do
    structural = things["reciprocal-five"]
    miss = structural.registration.direct_miss

    [
      observed(
        "Structural FIVE → FOUR → THREE",
        structural.source,
        structural.registration.reciprocal_five,
        chart,
        finite_limits(miss)
      ),
      crossing_camera(things["projectioning-crossing"], chart)
    ]
  end

  defp observations(6, chart, _things) do
    key = if chart == "A", do: :a, else: :b

    Enum.map(ClosingFraming.offices(), fn office ->
      face = Map.fetch!(office, key)

      %{
        label: office.label,
        source: office.source,
        points: [face.center],
        limit: "Computed framing · outward normal #{inspect(face.normal)}."
      }
    end)
  end

  defp observations(9, chart, things) do
    perch = things["ninth-perch"].registration.perch
    ray = if chart == "A", do: perch.optics.eye, else: perch.optics.reciprocal_eye

    [
      observed("NINTH Flat", perch.source, perch.readable.corners, chart),
      observed(
        "NINTH / EIGHTH · signed Eye course",
        perch.source,
        [ray.from, ray.toward],
        chart,
        finite_limits(ray)
      ),
      %{
        label: "NINTH and TENTH Regard",
        source: @correction,
        points: [],
        limit: "The finite TENTH corner remains HELD."
      }
    ]
  end

  defp observations(_, _, _), do: []

  defp crossing_camera(crossing, chart) do
    registration =
      ProjectioningManifold.corner_regard(crossing, "lower-left", chart).mounted_registration

    %{mount: mount, target: target, aimed: %{ray: ray}} = registration
    cut = ray.cut
    distance = if cut, do: " at #{Float.round(cut.parameter * 1.0, 9)} EX-TENT", else: ""
    state = ray.state |> Atom.to_string() |> String.replace("_", " ")

    obstruction =
      if ray.obstruction, do: " · first obstruction #{ray.obstruction.source}", else: ""

    %{
      label: "Invariant TABLE Camera · FOUR Crossing",
      source: registration.source,
      points: [mount.origin, target.point, ray.return] |> Enum.reject(&is_nil/1),
      limit:
        "Registered TABLE Camera · #{state}#{distance}#{obstruction}. " <>
          "Return to the same Camera. Physical installation held.",
      camera_registration: registration
    }
  end

  defp locality(label, thing, chart), do: observed(label, thing.source, [thing.origin], chart)

  defp observed(label, source, points, chart), do: observed(label, source, points, chart, nil)

  defp observed(label, source, points, chart, limit) do
    %{
      label: label,
      source: source,
      points: Enum.map(points, &CardRelationings.point(&1, chart)),
      limit: limit
    }
  end

  defp finite_limits(ray) do
    ray.hits
    |> Enum.with_index(1)
    |> Enum.map_join(" · ", fn
      {nil, i} ->
        "Plane #{i} parallel"

      {%{uv: [u, v], parameter: t, inside: inside}, i} ->
        disposition = if inside and t >= 0 and t <= 1, do: "finite hit", else: "finite miss"

        "Plane #{i} #{disposition} at t=#{Float.round(t * 1.0, 9)}, UV #{Float.round(u * 1.0, 9)}, #{Float.round(v * 1.0, 9)}"
    end)
  end

  defp bow(face, chart) do
    %{"paths" => [native], "source" => source} = CardMotor.native_subject(face)
    points = Enum.map(native, &CardRelationings.point(&1, chart))
    points = if chart == "B", do: Enum.reverse(points), else: points

    chord = norm(sub(List.last(points), hd(points)))
    developed = developed(points)

    %{
      source: source["path"] <> "#/composition/closure/bow",
      revision: source["revision"],
      points: points,
      native: if(chart == "B", do: Enum.reverse(native), else: native),
      developed: developed,
      chord: chord,
      remainder: developed - chord
    }
  end

  defp unit(vector) do
    length = norm(vector)
    Enum.map(vector, &(&1 / length))
  end
end
