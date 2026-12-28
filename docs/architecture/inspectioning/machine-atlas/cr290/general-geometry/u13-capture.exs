# Read-only public U13 evidence. The held Cross is an in-memory disposable comparison.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBilateralPurchasing,
  AtRestCenterRegarding,
  AtRestFiveStations,
  AtRestGoldRing,
  AtRestNativeIII,
  AtRestReadiness,
  AtRestWobblingSquare,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  InscriptionResolution,
  ProjectioningLaw,
  ResponsiveApproach,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[expected] = System.argv()
{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^expected = String.trim(commit)
chart_a = "A"
letters = InscriptionResolution.letters()
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, letters)
u13 = law.u13
true = u13.ordinal == 13 and u13.normalized_center == 0.5
true = is_nil(law.extent_correspondence.ordered_signed_measure)
true = is_nil(u13.maximum_projectioning_height)
{:error, integrated} = ProjectioningLaw.require_integrated(law)
native_coil = HelicalNext.reference()
true = length(native_coil.stations) == 17

true =
  Enum.map(Enum.take_every(native_coil.stations, 8), &{&1.sample, &1.degrees}) == [
    {96, 0},
    {96, 360},
    {96, 720}
  ]

cards = CardMotor.initial()
owner = "disposable-u13-limit"
door = "ROOMING/01"
[pos_pocket | _] = InauguralComingAboard.pockets(door)
{:ok, seated, _, _} = InauguralComingAboard.seat(cards, %{"holding" => owner})
{:ok, inside, _, _} = InauguralComingAboard.within(seated, 1)
{:ok, room, _, _} = InauguralComingAboard.elect_rooming(inside, %{"door" => door})
act = fn state, req -> AtRestNativeIII.operate(owner, room, state, req, door) end
read = fn state -> AtRestNativeIII.read(room, state, owner, door) end

{:ok, preview} =
  act.(AtRestNativeIII.initial(), %{
    "action" => "bar-preview",
    "door" => door,
    "chart" => chart_a,
    "address" => [0.075, 0.025]
  })

ticket = read.(preview).bar.ticket
{:ok, locked} = act.(preview, %{"action" => "bar-lock", "ticket" => ticket})
{:ok, held} = act.(locked, %{"action" => "bar-cross", "ticket" => ticket})
retained = read.(held)
true = is_nil(retained.receipt) and is_nil(TheatreStanding.current_turn(room))

catalogue =
  Enum.map(law.catalogue.letters, fn l ->
    i = l.index

    Map.merge(l, %{
      displayed: i + 1,
      leading_letter_coordinate: i - 1,
      trailing_letter_coordinate: i,
      leading_letter_boundary_label: i,
      trailing_letter_boundary_label: i + 1,
      leading_bar_trial: i - 0.5,
      trailing_bar_trial: i + 0.5
    })
  end)

true = Enum.map(catalogue, & &1.displayed) == Enum.to_list(2..26)
true = Enum.at(catalogue, 12).interval == [0.48, 0.52]

world = Computatorium.native_world()

{table_center, table_top} =
  {Computatorium.registration().optics.structural_table,
   Computatorium.registration().optics.finished_table}

camera = Computatorium.registration().optics.invariant_camera
proposal = FurnishingSurface.ordinary_proposal(cards)
proposal = Map.put(proposal, "authoringFrame", %{"revision" => proposal["draftDigest"]})
available = get_in(FurnishingSurface.road_registration(proposal), ~w(projection seven available))

gallery =
  Enum.map([0, available - 0.000001, available, available + 0.000001], fn amount ->
    case FurnishingSurface.gallery_extent(proposal, amount) do
      {:ok, reading, appointment} ->
        controls = get_in(FurnishingSurface.road_registration(reading), ~w(projection seven))

        %{
          amount: amount,
          result: :prospective,
          range: [0, appointment.available],
          projection: controls["three"]["projected"],
          return: controls["four"]["return"]
        }

      {:error, why} ->
        %{amount: amount, result: :refused, why: why}
    end
  end)

true = Enum.map(gallery, & &1.result) == [:prospective, :prospective, :prospective, :refused]

charts =
  Map.new(~w(A B), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    vec = &ClaspedSections.vector(&1, chart)
    {:ok, workshop} = ProjectioningLaw.workshop_projection(law, chart)
    true = abs(workshop.forward.parameter + workshop.reverse.parameter - 1) < 1.0e-12
    fc = AtRestGoldRing.card_purchase(retained, chart)
    center = fc.reference
    [a, b, _, d] = corners = fc.face.four
    [u, v, _] = basis = fc.face.basis
    [x, y, _] = CardThreshold.chart(fc.point, center, basis)
    rule = AtRestBilateralPurchasing.door_limit(corners, center, fc.point, [x, y, 0])
    width = norm(sub(b, a))
    height = norm(sub(d, a))
    straight = unit(sub(fc.point, center))
    true = norm(sub(rule.boundary, add(center, scale(straight, rule.maximum)))) < 1.0e-10
    true = is_nil(rule.authorized_wall_maximum)
    scale_factor = rule.maximum / rule.appointed

    authority =
      Jason.decode!(
        File.read!(
          "docs/architecture/inspectioning/one-working-machine/seventeenth-purchase-authority.json"
        )
      )["pocketing"]

    [stock_u, _] = authority["stockHalf"]
    address_half = authority["addressHalf"]
    permitted = address_half - stock_u
    # The elected direction [.075,.025] has a 3:1 slope in source-address space.
    test_addresses = [
      {"protected-inside", permitted - 0.000001},
      {"protected-edge", permitted},
      {"protected-beyond", permitted + 0.000001},
      {"geometric-edge", address_half},
      {"geometric-beyond", address_half + 0.000001}
    ]

    samples =
      Enum.map(test_addresses, fn {label, lu} ->
        addr = [lu, lu / 3]
        geometric = add(center, add(scale(u, lu * width), scale(v, lu / 3 * height)))
        [uu, vv, _] = CardThreshold.chart(geometric, a, basis)

        read =
          case InauguralComingAboard.prospect(
                 door,
                 pos_pocket["key"],
                 addr,
                 ResponsiveApproach.initial()
               ) do
            {:ok, p} ->
              %{
                result: :prepared,
                source_address: p["reference"]["sourceAddress"],
                point: sign.(p["reference"]["point"]),
                acquired: nil
              }

            {:error, why} ->
              %{result: :refused, why: why}
          end

        %{
          label: label,
          address: addr,
          point: geometric,
          uv: [uu / width, vv / height],
          signed_distance: norm(sub(geometric, center)),
          native: read
        }
      end)

    true =
      Enum.map(samples, & &1.native.result) == [
        :prepared,
        :prepared,
        :refused,
        :refused,
        :refused
      ]

    {:error, reverse_appointment} =
      CardThreshold.change(%{"pocket" => pos_pocket}, "B", "particularize", %{
        "u" => permitted,
        "v" => 0
      })

    absolute = fn [f, t] -> AtRestBilateralPurchasing.bounded_cut(workshop.aperture, f, t) end
    [f, _t] = workshop.approach
    midpoint = workshop.forward.point
    boundary = absolute.([f, midpoint])
    true = boundary.status == :at_target
    past = absolute.([f, add(f, scale(sub(midpoint, f), 0.999999))])
    true = past.status == :outside_segment

    outside =
      add(midpoint, scale(unit(sub(Enum.at(workshop.aperture, 1), hd(workshop.aperture))), 100.0))

    off_face = absolute.([f, add(f, scale(sub(outside, f), 2))])
    true = off_face.status == :outside_face
    framing = AtRestFiveStations.prospective_framing(chart)
    frame = AtRestReadiness.framing(chart)
    caging = AtRestCenterRegarding.caging_return(native_coil, chart)
    gauge = AtRestFiveStations.gauge(chart, frame, native_coil, caging)
    true = Enum.all?(gauge.comparisons, &(norm(sub(&1.inverse, &1.aligned_reference)) < 1.0e-10))

    winding =
      Enum.map(0..16, fn i -> HelicalNext.regarding_station(native_coil, chart, i).station end)

    true = HelicalNext.regarding_station(native_coil, chart, 17) == nil

    true =
      Enum.all?(Enum.zip(winding, native_coil.stations), fn {a, b} ->
        norm(sub(native.(a.point.regarded), b.point)) < 1.0e-12
      end)

    tines = Enum.map(u13.tines, &Map.update!(&1, :endpoints, fn ends -> Enum.map(ends, sign) end))

    controls = %{
      origin: sign.(camera),
      datum_structural: sign.(table_center),
      datum_finished: sign.(table_top),
      direction_straight_down: vec.([0, -1, 0]),
      target_straight: sign.(table_center),
      aimed:
        Enum.map(gauge.comparisons, fn row ->
          %{
            target: row.raised_traversal,
            direction: unit(sub(row.raised_traversal, sign.(camera)))
          }
        end),
      aimed_tines:
        Enum.map(tines, fn tine ->
          p = scale(Enum.reduce(tine.endpoints, &add/2), 0.5)
          %{target: p, direction: unit(sub(p, sign.(camera)))}
        end),
      aimed_center: %{
        target: sign.(u13.center),
        direction: unit(sub(sign.(u13.center), sign.(camera)))
      }
    }

    {chart,
     %{
       scalar: %{
         orientation: vec.([1, 0, 0]),
         up: vec.([0, 1, 0]),
         across: vec.([0, 0, 1]),
         mount: nil
       },
       workshop: workshop,
       zeroeth:
         u13.zeroeth |> Map.update!(:line, &Enum.map(&1, sign)) |> Map.update!(:direction, vec),
       tines: tines,
       enclosure: Enum.map(u13.enclosure, sign),
       centers: %{
         workshop: sign.(u13.center),
         cage: sign.(u13.cage_center),
         coil: caging.u13.point,
         coil_prepared_next: caging.u13.prepared_next
       },
       boundary_rules: %{
         source: fc.face.source,
         center: center,
         held: fc.point,
         sides: [width, height],
         basis: basis,
         corners: corners,
         signed_unit: straight,
         local: [x, y],
         final_scale: scale_factor,
         authority: authority,
         reverse_direct_appointment: reverse_appointment,
         limit: rule,
         samples: samples
       },
       incidence_controls: %{edge: boundary, short: past, off_face: off_face},
       framing: framing,
       native_framing: frame,
       gauge:
         Map.take(gauge, [
           :center,
           :axis,
           :pivot_degrees,
           :reciprocal_degrees,
           :comparisons,
           :sample_42,
           :u13,
           :tines,
           :zeroeth,
           :first_missing
         ]),
       gauge_sector: Map.take(gauge.sector, [:phase_0_8_16, :rows, :winding_up, :source]),
       winding: winding,
       camera: controls,
       fold:
         Enum.map(
           [-1, 0, 1],
           &Map.take(AtRestWobblingSquare.fold_image([0, 0, 0], chart, &1), [
             :center,
             :sense,
             :after,
             :inverse,
             :diagonal_b,
             :pinch
           ])
         )
     }}
  end)

IO.puts(
  Jason.encode!(%{
    executable: expected,
    letters: catalogue,
    law_fields: law.extent_correspondence,
    native_status: ProjectioningLaw.requirement_status(law, "A"),
    integrated_refusals: integrated,
    chart_anchors: Map.take(world["fixed"], ~w(post zero_one)),
    stock: Map.new(world["stock"], fn {id, record} -> {id, record["bounds"]} end),
    tables: %{
      structural: table_center,
      finished: table_top,
      camera: camera,
      radial_bore: 0.32,
      radial_rim: 1.5
    },
    normalized: %{
      letter_center: 12.5 / 25,
      bar_center: 13 / 26,
      letter_original: [0, 25],
      letter_placed: [0.5, 25.5],
      bar: [0, 26],
      u_original: [12, 13],
      u_placed: [12.5, 13.5]
    },
    original: %{
      u_id: u13.id,
      ordinal: u13.ordinal,
      maximum_projectioning_height: u13.maximum_projectioning_height,
      nesting_mount: u13.nesting_mount,
      actual_return: u13.actual_return
    },
    charts: charts,
    gallery_comparison: gallery,
    seated: %{eye: native_coil.eye, seat: native_coil.seat, light: native_coil.light}
  })
)
