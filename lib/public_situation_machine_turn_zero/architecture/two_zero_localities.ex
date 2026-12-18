defmodule PublicSituationMachineTurnZero.Architecture.TwoZeroLocalities do
  @moduledoc "Read-only native origins and the reversible Regarding available through NINTH."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    ConstitutionalAlignment,
    Computatorium,
    EighteenthFiling,
    NinthPerch,
    ProjectioningManifold,
    SeatEqualization,
    StringingStanding,
    TerminalBearinging,
    TraversalingPurchase,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @monitor "Computatorium.native_world/0#/stock/cb:monitor"
  @pocket "priv/grounding/twentieth/twentieth-c-relationings.json#/pockets/0"
  @nozzle "AtRestTableGauge.table/0#finished_table"
  @computers "priv/grounding/eighteenth/configurationings.json#/things/"
  @pointer "THE PUBLIC SITUATION MACHINE’S PINNING STANDS THROUGH THE REAL REAL TERRESTRIAL COMPUTER’S POINTER TO THIS FILE."

  def read("origins", chart, cards) when chart in ["A", "B"] do
    atlas = VolumetricStanding.registration()
    stringing = StringingStanding.read(atlas["axial"], atlas["crossing"], nil)
    landmark = stringing["unVanishing"]["chestLandmark"]
    nozzle = AtRestTableGauge.table().finished_table
    monitor = atlas["crossing"]["localA"]
    cage = cage(chart)

    %{
      chart: chart,
      human: %{
        standing: "held",
        office: stringing["unVanishing"]["origin"],
        landmark: point(landmark["a"], chart, landmark["source"]),
        issue_point: nil,
        issue_basis: nil,
        embodied_to_axial: nil,
        required: "Signed internal issue point, body basis and embodied-to-axial transform."
      },
      machine: %{
        standing: "held",
        office: "Nozzle camera FROM XT TOWARD YT by way of OUT FROM XT TO XT FROM HERE",
        table_reference: point(nozzle, chart, @nozzle),
        aperture: nil,
        pupil: nil,
        basis: nil,
        common_mount: atlas["axial"]["commonMount"],
        required:
          "Installed Nozzle aperture, pupil, signed camera basis and common mounting transform.",
        axial_comparison:
          Map.take(
            atlas["axial"],
            ~w(boreRadius referenceSpan referenceRayThroughBore exteriorControl reverseParameter reverseControl)
          )
      },
      transverse: %{
        monitor: monitor(chart),
        reliable_monitor:
          point(
            ProjectioningManifold.reliable()["monitor"]["center"],
            chart,
            "ProjectioningManifold.reliable/0#/monitor/center"
          ),
        ninth_flat: point(NinthPerch.origin(), chart, "NinthPerch.origin/0"),
        cage: cage,
        pocket: pocket(chart),
        issue_monitor:
          point(monitor, chart, "VolumetricStanding.registration/0#/crossing/localA"),
        chest_to_monitor: segment(landmark["a"], monitor, chart),
        chest_to_cage: segment(landmark["a"], cage.center.native, chart),
        chest_to_table: segment(landmark["a"], nozzle, chart)
      },
      issuing_comparison: issuing_comparison(chart, landmark, atlas),
      seat_taking: seat_taking(cards, chart)
    }
  end

  def read("computering", chart, _cards) when chart in ["A", "B"],
    do: computering(chart, EighteenthFiling.fetch())

  def read("succession", chart, cards) when chart in ["A", "B"] do
    case TerminalBearinging.read(cards) do
      %{charts: charts} = transfer ->
        optics = NinthPerch.read().optics

        transfer
        |> Map.delete(:charts)
        |> Map.merge(%{
          frame: charts[chart],
          chart: chart,
          standing: "computational",
          source: "TerminalBearinging.read/1",
          elected_axis: elected_axis(charts[chart], chart),
          resolutioning: ConstitutionalAlignment.read(cards, chart),
          following_lanterning: %{
            standing: "held",
            source: "AtRestScene.read/0#lanterning-passages",
            required:
              "A signed carried COB emitter independent of the seated Eye and aimed Light.",
            fixed_optics: Map.take(optics, [:eye, :aimed_light])
          }
        })

      nil ->
        %{
          refusal:
            "TerminalBearinging.read/1 requires two consecutive authored receipts on the same signed material and Holding."
        }
    end
  end

  def read(_, _, _), do: %{refusal: "Elect a registered office and signed chart A or B."}

  def filed_glass(%{"A" => %{"eye" => eye, "direction" => direction}, "source" => source}) do
    {center, corners} = glass_reference()

    case ProjectioningManifold.incidence(corners, eye, direction) do
      nil ->
        nil

      incidence ->
        %{
          center: center,
          corners: corners,
          ray: [eye, incidence.point],
          incidence: incidence,
          reciprocal:
            ProjectioningManifold.incidence(
              Enum.map(corners, &CardRelationings.point(&1, "B")),
              CardRelationings.point(eye, "B"),
              signed_vector(direction, "B")
            ),
          source: source,
          glass_source: "Computatorium.native_world/0#/stock/cb:glass/bounds",
          elected_column_cross_five_receiver: nil
        }
    end
  end

  def filed_glass(_), do: nil

  defp glass_reference do
    [lower, upper] = Computatorium.native_world()["stock"]["cb:glass"]["bounds"]
    [left, bottom, _] = lower
    [right, top, _] = upper
    [x, y, _] = scale(add(lower, upper), 0.5)
    z = List.last(upper)
    center = [x, y, z]
    {center, [[left, bottom, z], [right, bottom, z], [right, top, z], [left, top, z]]}
  end

  defp seat_taking(cards, chart) do
    standing = SeatEqualization.read(cards)
    body = TraversalingPurchase.medium()
    axle = AtRestAxleSection.read()
    [x, _, z] = axle.origin
    [[_, floor, _], [_, top, _]] = axle.stock["bounds"]
    [_, horizontal_y, _] = standing["seat"]
    origin = [x, horizontal_y, z]
    hips = body["hips"]
    landmarks = [hips["left"], hips["right"], body["sacral"]]
    horizontal = Enum.map(landmarks, fn [a, _, c] -> [a, horizontal_y, c] end)
    needle = body["needle"]
    end_point = List.last(needle)
    up = ProjectioningManifold.bearing_axis()
    comparison = [end_point, add(end_point, scale(up, 0.5))]

    half_offices =
      Computatorium.registration().inscriptions
      |> Enum.filter(&(&1.id in ["half-here", "half-across"]))
      |> Enum.map(fn join ->
        [from, toward] = join.points

        %{
          office: join.office,
          source: join.source,
          from: point(from, chart, join.source),
          toward: point(toward, chart, join.source),
          direction: segment(from, toward, chart)
        }
      end)

    %{
      office: "Taking the Seat BY-WAY-OF PUFFING · Cushion support FROM DOWN UNDER",
      occupied: standing["taken"],
      current_puff: standing["puffed"],
      first_xt: "Groundward ZERO TO ONE retains its own appointed datum.",
      prospective_needle: "FROM XT TOWARD YT FROM HERE",
      half_extent: 0.5,
      signed_up: signed_vector(up, chart),
      half_offices: half_offices,
      axial_zero:
        point(origin, chart, "AtRestAxleSection.read/0 · axial comparison at Seat plane"),
      hip_and_sacral:
        Enum.map(landmarks, &point(&1, chart, "TraversalingPurchase.medium/0 · hips and sacral")),
      horizontal: Enum.map(horizontal, &point(&1, chart, "Seat plane · horizontal comparison")),
      native_comparison: %{
        axle: [[x, floor, z], [x, top, z], origin],
        body: [hd(landmarks), List.last(landmarks), Enum.at(landmarks, 1)],
        drops: Enum.zip_with(landmarks, horizontal, &[&1, &2]),
        horizontal: Enum.map(horizontal, &[origin, &1]),
        needle: needle,
        detached_half: comparison
      },
      cushion: %{
        source: "SeatEqualization.read/1#/airCourse/cushionTrial",
        trial: standing["airCourse"]["cushionTrial"],
        occupied_displacement: standing["airCourse"]["occupiedDisplacement"]
      },
      needle_source: "twentieth-c-relationings.json#/tongue/needle/shaft",
      required:
        "Bind the appointed HALF to its exact issuing and Human receiving points. The drawn HALF is a signed comparison at the end of the registered Needle. Occupied Cushion displacement, transmission and loaded FROM-File passage remain separate."
    }
  end

  defp issuing_comparison(chart, landmark, atlas) do
    native = ProjectioningManifold.reliable()
    monitor = native["monitor"]
    center = monitor["center"]
    [seam_from, seam_toward] = native["seam"]
    seam_center = scale(add(seam_from, seam_toward), 0.5)
    [mouth | _] = hd(CardThreshold.source()["paths"]["c-voice"])
    chest = landmark["a"]
    body = TraversalingPurchase.medium()

    %{
      human_originating_from:
        "UN-VANISHING · Voicing Boxing Thing · registered chest and Voicing references",
      chest: point(chest, chart, landmark["source"]),
      voicing: point(mouth, chart, "CardThreshold.source/0#/paths/c-voice/0"),
      reliable_aperture_center:
        point(center, chart, "ProjectioningManifold.reliable/0#/monitor/center"),
      aperture_outline_office: "Reliable FOUR projectioning comparison",
      fourth_issuing_seam_reference:
        point(seam_center, chart, "ProjectioningManifold.reliable/0#/seam"),
      represented_eye: point(body["eye"], chart, "TraversalingPurchase.medium/0#/eye/origin"),
      independent_projection:
        point(body["projectioning"], chart, "TraversalingPurchase.medium/0#/light/origin"),
      fourth_office:
        "Fourth §NINE · originating String Line and Snail House Camera Eye at the FOUR-wide transverse S-E-A-M",
      table_camera:
        point(
          Computatorium.registration().optics.invariant_camera,
          chart,
          "twentieth-c-relationings.json#/tongue/cup/centers/camera"
        ),
      native_comparison: %{
        body: [chest, mouth],
        prospect: [mouth, center],
        aperture_outline: monitor["corners"] ++ [hd(monitor["corners"])],
        seam: native["seam"]
      },
      ordered_reference_basis: Enum.map(monitor["basis"], &signed_vector(&1, chart)),
      comparison_direction: signed_vector(unit(sub(center, mouth)), chart),
      axial_source: "VolumetricStanding.registration/0#/axial",
      common_mount: atlas["axial"]["commonMount"],
      actual_issuing_point: nil,
      actual_issuing_basis: nil,
      actual_pupil: nil,
      installed_receiver: nil
    }
  end

  def computering(chart, {:ok, %{"things" => things}}) when chart in ["A", "B"] do
    %{
      chart: chart,
      real_real: %{
        office: "REAL REAL TERRESTRIAL COMPUTER",
        source: "Grounding.ordinary_resources/6",
        point: nil,
        standing: "Elect a current File through the authorized Groundward Folder."
      },
      real_pretend: computer(things["rp-computer"], chart),
      pretend_pretend: computer(things["pp-computer"], chart),
      door_assignment: %{
        standing: "held",
        required: "Signed Door-to-computer face identification."
      }
    }
  end

  def computering(chart, {:error, :filing_unavailable}) when chart in ["A", "B"],
    do: %{refusal: "The signed Eighteenth filing is unavailable."}

  def pointer(%{"id" => _, "revision" => _}),
    do: %{text: @pointer, source: "Grounding.ordinary_resources/6", material_pinning: "held"}

  def pointer(_), do: nil

  defp elected_axis(frame, chart) do
    offset = scale(hd(frame.terminal_basis), 0.25)
    moved = apply_columns(frame.forward_columns, offset)
    restored = apply_columns(frame.inverse_columns, moved)

    %{
      source: "TerminalBearinging.read/1#terminal_basis/0",
      terminal: native_segment(frame.terminal, offset, chart),
      head: native_segment(frame.head, moved, chart),
      extent: norm(offset),
      return_residual: norm(sub(restored, offset))
    }
  end

  defp native_segment(origin, offset, chart) do
    Enum.map([origin, add(origin, offset)], &CardRelationings.native_point(&1, chart))
  end

  defp apply_columns(columns, vector),
    do: Enum.zip_with(columns, vector, &scale/2) |> Enum.reduce([0, 0, 0], &add/2)

  defp monitor(chart) do
    [lower, upper] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]
    center = scale(add(lower, upper), 0.5)
    [x, y, _] = lower
    corner = [x, y, Enum.at(center, 2)]

    %{
      center: point(center, chart, @monitor),
      lower_left: point(corner, chart, @monitor),
      offset: segment(center, corner, chart),
      chart_corner: [-1, -1]
    }
  end

  defp cage(chart) do
    [a, b, _, d] = corners = Enum.take(hd(CardThreshold.source()["paths"]["c-cage"]), 4)
    center = scale(Enum.reduce(corners, [0, 0, 0], &add/2), 0.25)
    u = unit(sub(b, a))
    v = unit(sub(d, a))

    %{
      center: point(center, chart, "CardThreshold.source/0#/paths/c-cage/0"),
      basis: Enum.map([u, v, cross(u, v)], &signed_vector(&1, chart))
    }
  end

  defp pocket(chart) do
    source = CardThreshold.source()
    [pocket | _] = source["pockets"]
    half = source["address"]["addressHalf"]
    center = CardThreshold.pocket_reference(pocket, [0, 0], "A")["point"]
    full = CardThreshold.resolve([-1, -1, 0], center, pocket["basis"])
    finite = CardThreshold.pocket_reference(pocket, [-half, -half], "A")["point"]

    %{
      center: point(center, chart, @pocket),
      full_two_offset: segment(center, full, chart),
      finite_offset: segment(center, finite, chart)
    }
  end

  defp computer(thing, chart) do
    %{
      office: thing["name"],
      point: point(thing["point"], chart, @computers <> thing["id"] <> "/point"),
      standing: thing["office"]
    }
  end

  defp point(native, chart, source) do
    signed = CardRelationings.point(native, chart)

    %{
      source: source,
      native: native,
      signed: signed,
      inverse_residual: norm(sub(native, CardRelationings.native_point(signed, chart)))
    }
  end

  defp segment(from, toward, chart) do
    delta = sub(toward, from)
    %{native: delta, signed: signed_vector(delta, chart), extent: norm(delta)}
  end

  defp signed_vector(vector, chart),
    do: sub(CardRelationings.point(vector, chart), CardRelationings.point([0, 0, 0], chart))
end
