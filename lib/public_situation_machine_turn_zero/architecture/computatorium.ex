defmodule PublicSituationMachineTurnZero.Architecture.Computatorium do
  @moduledoc "The native AT REST register carried into ordinary reciprocal Regarding."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardThreshold,
    CivicInstrument,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]

  @stations ~w(landinging groundward here-square waistband gallery footing table human-consoling
               cob-consoling projectioning-cross stage flat-ninth understage toy-box post)

  def addresses, do: @stations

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

  def registration do
    [lower, _, upper | _] = hd(world_paths())
    [_, _, across | _] = Enum.at(world_paths(), 1)
    [x, y, z] = sub(across, lower)
    cup = get_in(CardThreshold.source(), ["tongue", "cup", "centers"])

    %{
      world: %{
        source: "card-sources.json#/computatorium/paths",
        lower: lower,
        upper: upper,
        extent: [x, y, z]
      },
      measures: %{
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
      },
      optics: %{
        source: "twentieth-c-relationings.json#/tongue/cup/centers",
        invariant_camera: cup["camera"],
        structural_table: cup["table"],
        finished_table: cup["tableSurface"],
        displacement: sub(cup["camera"], cup["table"])
      },
      intervening: %{
        source: "responsive-registration.json#/screens/cabinet",
        extent: List.duplicate(ResponsiveApproach.source()["screens"]["side"], 3),
        supporting_attachment: nil
      },
      ninth_join: %{
        reference: "responsive-registration.json#/screens/perch",
        comparison: "FurnishingSurface.geometry/1 · ninth",
        fitted_world_address: nil
      }
    }
  end

  def world_paths, do: CardMotor.source()["computatorium"]["paths"]

  def body_paths do
    ResponsiveApproach.source()["screens"]["cabinet"]
  end

  def stations(reference) do
    approach = ResponsiveApproach.source()
    civic = CivicInstrument.source()
    [door | _] = approach["doors"]
    [gallery | _] = civic["wedgings"]
    [foot_from, foot_to] = get_in(CardThreshold.source(), ["tongue", "footing"])
    table = registration().optics.finished_table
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
       "twentieth-c-relationings.json#/tongue/cup/centers/tableSurface",
       registration().optics.structural_table, table},
      {"Human Consoling · FROM DOWN UNDER", "Reciprocal OUT-Reading-Menting",
       "TheatreStanding.referent/1 · understage", stand, seat},
      {"COB Consoling", "Regarding beside the Human", "civic-registration.json#/registration/cob",
       seat, civic["registration"]["cob"]["point"]},
      {"Projectioning Cross", "Election TOWARD FOUR", "civic-registration.json#/cross", eye,
       cross},
      {"Situationing Stage", "Regarding the projection",
       "responsive-registration.json#/screens/apron", hd(approach["screens"]["hinge"]),
       List.last(approach["screens"]["apron"])},
      {"Flat Presentationing · NINTH Perch", "Regarding level material",
       "responsive-registration.json#/screens/perch", hd(reference.perch),
       Enum.at(reference.perch, 2)},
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
