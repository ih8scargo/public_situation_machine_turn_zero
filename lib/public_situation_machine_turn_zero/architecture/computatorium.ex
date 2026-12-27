defmodule PublicSituationMachineTurnZero.Architecture.Computatorium do
  @moduledoc "The native AT REST register carried into ordinary reciprocal Regarding."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardThreshold,
    CivicInstrument,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, RoomToyBox}

  @stations ~w(landinging groundward here-square waistband gallery footing table human-consoling
               cob-consoling projectioning-cross stage flat-ninth understage toy-box post)

  @atlas Path.expand(
           "../../../docs/architecture/inspectioning/machine-atlas/source-world.json",
           __DIR__
         )
  @composition Path.expand(
                 "../../../docs/architecture/inspectioning/one-working-machine/composition.json",
                 __DIR__
               )
  @perch Path.expand(
           "../../../docs/architecture/inspectioning/machine-atlas/third/perch-plates/measurements.json",
           __DIR__
         )
  @external_resource @atlas
  @external_resource @composition
  @external_resource @perch
  @world File.read!(@atlas) |> Jason.decode!()
  @composition_record File.read!(@composition) |> Jason.decode!()
  @central Map.fetch!(@composition_record, "center")
  @stringing_sections @composition_record
                      |> Map.fetch!("things")
                      |> Enum.filter(&(&1["id"] in ["table-bore", "cob-table-through"]))
                      |> Map.new(&{&1["id"], &1["paths"]})
  @perch_trial File.read!(@perch) |> Jason.decode!() |> Map.fetch!("perchTrial")
  @ordinals ~w(ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINE)

  def addresses, do: @stations ++ Enum.map(0..9, &rail_address/1)
  def native_world, do: @world
  def stringing_sections, do: @stringing_sections

  def reference do
    approach = ResponsiveApproach.source()
    frame = FurnishingSurface.geometry(0)

    %{
      seam: frame.seam,
      bar: frame.bar,
      upper: frame.upper,
      lower: frame.lower,
      camera: frame.camera,
      here: approach["screens"]["here"],
      perch: approach["screens"]["perch"],
      apron: approach["screens"]["down"],
      cylinder: approach["cylinder"],
      ground: approach["origin"],
      stand: TheatreStanding.referent("understage"),
      reciprocal_computer: approach["screens"]["cabinetCenter"]
    }
  end

  def axes do
    direction = CardThreshold.source()["direction"]

    %{
      up: direction["up"]["bearing"],
      out: direction["out"]["bearing"],
      across: ProjectioningManifold.reliable()["guide"]["axis"]
    }
  end

  def measures do
    %{
      cubical: 6,
      contiguous_square: 4,
      footing: 3,
      footing_here: 1.5,
      footing_there: 1.5,
      cob_up: 1,
      cob_ahead: 0.5,
      re_step: 1,
      re_step_here: 0.5,
      re_step_over_across: 0.5,
      footing_turn: 0.125,
      opening: 0.25,
      working_card: 0.1
    }
  end

  def opening_degrees, do: round(360 * measures().opening)

  def ordinary_road_measures(road) do
    measures = measures()
    axes = axes()
    table = table_datums()["table"]
    cob = add(table, scale(axes.up, measures.cob_up))
    difference = sub(road["receivingFrame"]["center"], table)
    level = sub(difference, scale(axes.up, dot(difference, axes.up)))
    ahead = if norm(level) > 1.0e-9, do: add(cob, scale(unit(level), measures.cob_ahead))
    origin = road["fromFrame"]["center"]
    [opening_axis, direction, _] = road["fromFrame"]["basis"]
    here = add(origin, scale(direction, -measures.re_step_here))
    across = add(origin, scale(direction, measures.re_step_over_across))
    room = RoomToyBox.origin()

    %{
      cubical: %{
        source: "RoomToyBox.origin/0 · SIX native World comparison",
        bounds: [room, add(room, List.duplicate(measures.cubical, 3))]
      },
      cob: %{
        source: "twentieth-c-relationings.json#/tongue/cup/centers/table",
        rise: [table, cob],
        prospective: ahead && [cob, ahead]
      },
      re_step: %{
        source: "Atlas II L13 detached comparison · signed originating frame",
        points: [here, origin, across],
        extent: norm(sub(across, here))
      },
      opening: %{
        origin: origin,
        from: direction,
        toward: RoomRibbon.rotate(direction, opening_axis, 2 * :math.pi() * measures.opening),
        axis: opening_axis,
        degrees: opening_degrees()
      }
    }
  end

  def registration do
    [lower, _, upper | _] = hd(world_paths())
    [_, _, across | _] = Enum.at(world_paths(), 1)
    [x, y, z] = sub(across, lower)

    %{
      world: %{
        source: "card-sources.json#/computatorium/paths",
        lower: lower,
        upper: upper,
        extent: [x, y, z]
      },
      measures: measures(),
      optics: optics(),
      intervening: intervening(),
      ninth_join: ninth_join(),
      vertical_rail: vertical_rail(),
      joins: joining_lines(),
      inscriptions: inscriptions()
    }
  end

  def optics do
    cup = get_in(CardThreshold.source(), ["tongue", "cup", "centers"])

    %{
      source: "twentieth-c-relationings.json#/tongue/cup/centers",
      invariant_camera: cup["camera"],
      structural_table: cup["table"],
      finished_table: cup["tableSurface"],
      displacement: sub(cup["camera"], cup["table"])
    }
  end

  def table_support_marks do
    support = Enum.find(@composition_record["things"], &(&1["id"] == "table-supports"))
    Enum.map(support["paths"], &hd/1)
  end

  def windbag do
    @composition_record["things"]
    |> Enum.find(&(&1["id"] == "wind-bag"))
    |> Map.take(~w(id anchor paths source))
  end

  def world_paths, do: CardMotor.source()["computatorium"]["paths"]

  def body_paths do
    ResponsiveApproach.source()["screens"]["cabinet"]
  end

  def vertical_rail do
    [ground = [x, _, z], roof = [_, roof_y, _]] = @world["fixed"]["post"]
    [_, seat] = Enum.take(@world["fixed"]["zero_one"], -2)
    eye = CivicInstrument.source()["registration"]["eye"]
    [_, [_, upper_y, _]] = @world["eight"]

    points = [
      {ground, "Post foot", "source-world.json#/fixed/post/0"},
      {seat, "Seated locality", "source-world.json#/fixed/zero_one/2"},
      {eye, "Eye reference", "civic-registration.json#/registration/eye"},
      {[x, structural_table_y(), z], "Structural Table level",
       "twentieth-c-relationings.json#/tongue/cup/centers/table"},
      {[x, Enum.at(@central, 1) + (upper_y - roof_y) / 2, z], "World mid-height",
       "source-world.json#/eight"},
      {[x, roof_y - 1, z], "ONE below the roof", "source-world.json#/fixed/post/1"},
      {roof, "Snail House roof · SIX", "source-world.json#/six/1"},
      {[x, roof_y + (upper_y - roof_y) / 3, z], "First division beyond the roof",
       "source-world.json#/six/1 → /eight/1"},
      {[x, roof_y + 2 * (upper_y - roof_y) / 3, z], "Second division beyond the roof",
       "source-world.json#/six/1 → /eight/1"},
      {[x, upper_y, z], "EIGHT roof contact · toward NINTH Perch", "source-world.json#/eight/1"}
    ]

    stations =
      points
      |> Enum.with_index()
      |> Enum.map(fn {{point, office, source}, index} ->
        %{
          id: rail_address(index),
          ordinal: Enum.at(@ordinals, index),
          index: index,
          office: office,
          point: point,
          source: source,
          elevation: Enum.at(point, 1),
          predecessor: if(index > 0, do: rail_address(index - 1))
        }
      end)

    %{
      zeroeth: hd(@world["fixed"]["zero_one"]),
      pinning: ground,
      roof: roof,
      stations: stations,
      direction: [0, 1, 0],
      office: "RE-CLASPING",
      fitted_mount: nil
    }
  end

  def ninth_join do
    [[x0, _, _], [x1, top, front]] = @world["eight"]
    [_, depth, _] = @perch_trial["ray"]["delta"]
    half = abs(depth)
    opening = [(x0 + x1) / 2, top - half, front]
    direction = @perch_trial["ray"]["delta"]
    perch = sub(opening, direction)
    [_, roof] = @world["fixed"]["post"]
    [x, _, z] = roof

    %{
      reference: "perch-plates/measurements.json#/perchTrial",
      world_source: "source-world.json#/eight",
      perch: perch,
      opening: opening,
      joining: [[x, top, z], perch],
      down_for_regarding: [perch, opening],
      reciprocal: [opening, perch],
      signed_direction: unit(direction),
      elevation_degrees: @perch_trial["ray"]["elevation"],
      translation_from_rail: sub(perch, [x, top, z]),
      historical_slate_refusal: @perch_trial["forcedSlateBackAtY8"],
      fitted_mount: nil
    }
  end

  def intervening do
    screens = ResponsiveApproach.source()["screens"]
    [[x0, y0, z0] | _] = screens["cabinet"] |> List.first()
    [_, _, upper | _] = Enum.at(screens["cabinet"], 1)
    minimum = [x0, y0, z0]

    %{
      source: "responsive-registration.json#/screens/cabinet",
      bounds: [minimum, upper],
      center: screens["cabinetCenter"],
      extent: sub(upper, minimum),
      faces: screens["cabinet"],
      fitted_mount: nil
    }
  end

  def joining_lines do
    [base, roof] = @world["fixed"]["post"]
    cube = intervening()
    [cx, cy, cz] = cube.center
    [_, h, _] = cube.extent
    bottom = [cx, cy - h / 2, cz]
    top = [cx, cy + h / 2, cz]
    table = table_datums()
    monitor = CivicInstrument.source()["registration"]["monitor"]["origin"]
    stand = TheatreStanding.referent("understage")
    ninth = ninth_join()

    [
      join("post-roof", "RE-CLASPING", "source-world.json#/fixed/post", [base, roof]),
      join("groundward-cubical", "GROUNDING EN-STANDING-MENTING", cube.source, [base, bottom]),
      join("cubical-table", "UP BY", cube.source, [
        bottom,
        cube.center,
        top,
        table["tableSurface"]
      ]),
      join("central-diorama", "Projectioning toward the monitor", "composition.json#/center", [
        top,
        @central,
        monitor
      ]),
      join("consoling", "FROM DOWN UNDER", "TheatreStanding.referent/1 · understage", [
        base,
        stand,
        bottom
      ]),
      join("ninth-join", "UP UPON the NINTH Perch", ninth.reference, ninth.joining),
      join(
        "regarding-through-roof",
        "DOWN THROUGH the EIGHT opening",
        ninth.reference,
        ninth.down_for_regarding
      )
    ]
  end

  defp inscriptions do
    [zero, foot, seat] = @world["fixed"]["zero_one"]
    [_, roof] = @world["fixed"]["post"]
    table = table_datums()["table"]
    [from, toward] = ProjectioningManifold.reliable()["seam"]
    [xt, yt, _] = ProjectioningManifold.reliable()["here"]["basis"]
    cards = CardMotor.initial()

    collar =
      CollarRegistration.prospective(
        FurnishingSurface.ordinary_proposal(cards),
        ConstitutionalAlignment.read(cards, "A"),
        "A"
      )

    cross = CivicInstrument.source()["cross"]["point"]

    [
      join("xt-to-xt", "XT TO XT", "source-world.json#/fixed/zero_one/0–1", [zero, foot]),
      join(
        "xt-toward-yt",
        "XT TOWARD YT",
        "CollarRegistration.prospective/3 · xtTowardYt",
        collar["xtTowardYt"]
      ),
      join(
        "yt-toward-yt",
        "YT TOWARD YT · COMMON ONWARD",
        "CollarRegistration.prospective/3 · ytTowardYt",
        collar["ytTowardYt"]
      ),
      join("yt-to-xt", "YT TO XT", "CollarRegistration.prospective/3 · ytToXt", collar["ytToXt"]),
      join("up-one", "UP BY ONE", "source-world.json#/fixed/zero_one/1–2", [foot, seat]),
      join(
        "half-here",
        "HALF FOR HERE",
        "ProjectioningManifold.reliable/0 · HERE basis · commissioned partition",
        [seat, add(seat, scale(yt, 0.5))]
      ),
      join(
        "half-across",
        "HALF FOR HERE FROM OVER ACROSS FROM HERE",
        "ProjectioningManifold.reliable/0 · HERE basis · commissioned partition",
        [add(seat, scale(yt, 0.5)), add(add(seat, scale(yt, 0.5)), scale(xt, 0.5))]
      ),
      join("six", "SIX", "source-world.json#/fixed/post", [foot, roof]),
      join("seven", "SEVEN · Transverse SEAM", "ProjectioningManifold.reliable/0 · seam", [
        from,
        toward
      ]),
      join("eight", "EIGHT", "card-sources.json#/computatorium/paths/0", hd(world_paths())),
      join(
        "lanterning",
        "Projectioning Cross · Lanterning Bugs",
        "civic-registration.json#/cross",
        [table, cross]
      )
    ]
  end

  defp join(id, office, source, points),
    do: %{id: id, office: office, source: source, points: points}

  defp rail_address(index), do: "vertical-rail-#{index}"
  defp table_datums, do: get_in(CardThreshold.source(), ["tongue", "cup", "centers"])
  defp structural_table_y, do: Enum.at(table_datums()["table"], 1)

  def stations(reference) do
    approach = ResponsiveApproach.source()
    civic = CivicInstrument.source()
    [door | _] = approach["doors"]
    [gallery | _] = civic["wedgings"]
    [foot_from, foot_to] = get_in(CardThreshold.source(), ["tongue", "footing"])
    table = table_datums()["tableSurface"]
    [bar_from, bar_to] = reference.seam
    seat = civic["registration"]["seat"]
    ground = civic["registration"]["landinging"]
    eye = civic["registration"]["eye"]
    cross = civic["cross"]["point"]
    stand = reference.stand

    entries = [
      {"STANDINGING LANDINGING", "GROUNDING EN-STANDING-MENTING",
       "civic-registration.json#/registration/landinging", ground, seat},
      {"Groundward Regarding", "Steering", "responsive-registration.json#/floor",
       approach["origin"], hd(approach["floor"])},
      {"HERE Square", "Particularizationing", "responsive-registration.json#/screens/here",
       hd(reference.here), Enum.at(reference.here, 2)},
      {"Waistband · FOUR Squares", "RE-CLASPING and STAGING",
       "FurnishingSurface.geometry/1 · seam", bar_from, bar_to},
      {"LONGHOUSE Gallery", "ROUNDABOUT Gallery Regarding", "civic-registration.json#/wedgings/0",
       hd(gallery["floor"]), List.last(door["jamb"])},
      {"Little ROUNDING Footing", "RE-STEPPING", "twentieth-c-relationings.json#/tongue/footing",
       foot_from, foot_to},
      {"RE-Surfacing Table", "Fashioning",
       "twentieth-c-relationings.json#/tongue/cup/centers/tableSurface", table_datums()["table"],
       table},
      {"Human Consoling · FROM DOWN UNDER", "Reciprocal OUT-Reading-Menting",
       "TheatreStanding.referent/1 · understage", stand, seat},
      {"COB Consoling", "Regarding beside the Human", "civic-registration.json#/registration/cob",
       seat, civic["registration"]["cob"]["point"]},
      {"Projectioning Cross", "Election TOWARD FOUR", "civic-registration.json#/cross", eye,
       cross},
      {"Situationing Stage", "Regarding the projection",
       "responsive-registration.json#/screens/apron", hd(approach["screens"]["hinge"]),
       List.last(approach["screens"]["apron"])},
      {"Flat Presentationing · NINTH Perch", "Regarding level material", ninth_join().reference,
       hd(ninth_join().joining), ninth_join().perch},
      {"UNDERSTAGE", "Prospective WEDGING", "responsive-registration.json#/screens/down",
       hd(reference.apron), stand},
      {"Toy Box", "PRETENDING", "civic-registration.json#/registration/monitor", bar_from,
       civic["registration"]["monitor"]["origin"]},
      {"Post · ZERO THROUGH NINE", "Standing through the seated locality",
       "civic-registration.json#/registration/seat", ground, seat}
    ]

    Enum.zip(@stations, entries)
    |> Enum.map(fn {id, {label, office, source, origin, point}} ->
      %{id: id, label: label, office: office, source: source, origin: origin, point: point}
    end)
  end
end
