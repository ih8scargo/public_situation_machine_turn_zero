# Public sources and two separate, isolated ownership fixtures only.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestNativeIII,
  AtRestGoldRing,
  AtRestBilateralPurchasing,
  AtRestCenterThrough,
  CardMotor,
  InauguralComingAboard,
  ResponsiveApproach,
  CardThreshold,
  Computatorium,
  GalleryInspection,
  AtRestScene,
  BoundedStageOne,
  ProjectioningLaw,
  HelicalNext,
  AtRestReadiness,
  AtRestFiveStations,
  AtRestCenterRegarding,
  AtRestInscriptioning,
  InscriptionResolution,
  CubicalFaceRegistration,
  TraversalingPurchase
}

[dest] = System.argv()
door = "ROOMING/01"
{:ok, c, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
{:ok, c, _, _} = InauguralComingAboard.within(c, 1)
{:ok, c, _, _} = InauguralComingAboard.elect_rooming(c, %{"door" => door})

act = fn state, fields ->
  {:ok, next} = AtRestNativeIII.operate("owner", c, state, fields, door)
  next
end

read = &AtRestNativeIII.read(c, &1, "owner", door)

preview = fn state, chart, addr ->
  act.(state, %{"action" => "bar-preview", "door" => door, "chart" => chart, "address" => addr})
end

a = preview.(AtRestNativeIII.initial(), "B", [0.125, -0.10])
ticket = read.(a).bar.ticket

back =
  Enum.reduce(~w(bar-lock bar-cross bar-return), a, fn action, s ->
    act.(s, %{"action" => action, "ticket" => ticket})
  end)

s = preview.(back, "A", [0.25, -0.125])
%{bar: bar, bar_cross: cross, receipt: nil} = r = read.(s)
true = cross.occasion == bar.occasion and bar.pocket == cross.pocket
test_owner = AtRestNativeIII.read(c, s, "not-the-owner", door)
true = is_nil(test_owner[:bar_cross])

first_trial = fn ->
  door = InauguralComingAboard.prepared()
  [first | _] = InauguralComingAboard.pockets(door)

  {:ok, prospect} =
    InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

  for {operation, params} <- [
        {"inaugural_seat", %{}},
        {"inaugural_within", %{"direction" => 1}},
        {"inaugural_rooming", %{"door" => door}},
        {"inaugural_confirm", %{"lock" => prospect}}
      ],
      reduce: CardMotor.initial() do
    cards ->
      {:ok, next} =
        CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))

      next
  end
end

first = first_trial.()

{:ok, authored} =
  CardMotor.command(first, :ft, "ordinary_text", %{
    "text" => "One signed draft",
    "turn" => "0"
  })

candidate = InauguralComingAboard.successor_candidate(authored)

{:ok, lock} =
  InauguralComingAboard.successor_prospect(
    authored,
    Map.merge(candidate, %{
      "address" => [0, 0],
      "placement" => "from-within"
    })
  )

request = %{
  "holding" => "personal",
  "face" => "A",
  "lock" => lock,
  "expected_sequence" => authored["sequence"]
}

for bad <- [
      %{request | "face" => "B"},
      %{request | "expected_sequence" => authored["sequence"] - 1},
      %{request | "holding" => "work"}
    ] do
  {:error, _} = CardMotor.command(authored, :ft, "inaugural_successor", bad)
end

{:ok, next} = CardMotor.command(authored, :ft, "inaugural_successor", request)
rec = AtRestNativeIII.locative_receipts(next)
true = rec.first != nil and rec.successor != nil and rec.successor["materialReceipt"] == nil
^rec = next |> Jason.encode!() |> Jason.decode!() |> AtRestNativeIII.locative_receipts()
trial_keys = Enum.map(InauguralComingAboard.pockets(door), & &1["key"])

refusals =
  for i <- 2..8, key <- trial_keys do
    {:error, _} =
      InauguralComingAboard.prospect(
        "ROOMING/0" <> Integer.to_string(i),
        key,
        [0, 0],
        ResponsiveApproach.initial()
      )

    i
  end

14 = length(refusals)

purchase =
  for chart <- ~w(A B), into: %{} do
    card = AtRestGoldRing.card_purchase(r, chart)
    target = AtRestCenterThrough.five_targets(%{center: card.reference, corners: card.face.four})

    both =
      AtRestBilateralPurchasing.centered(
        card.reference,
        target,
        %{source: "local comparison"},
        chart
      )

    {chart,
     %{
       held:
         Map.take(card, [
           :reference,
           :point,
           :face,
           :line,
           :first_missing,
           :head_tail,
           :door,
           :pocket,
           :original_chart,
           :address
         ]),
       approaches: Enum.map(both.sides, &Map.take(&1, [:id, :from]))
     }}
  end

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
law = ProjectioningLaw.read(BoundedStageOne.phase_registration(sources))
{:error, [_, _, _, _, _]} = ProjectioningLaw.require_integrated(law)
helix = HelicalNext.reference()
path = Enum.map(helix.roundabout.spatial, & &1.a)
dev = AtRestCenterRegarding.caging_return(helix, "A").developed

bychart =
  for ch <- ~w(A B), into: %{} do
    frame = AtRestReadiness.framing(ch)
    walk = AtRestCenterRegarding.caging_return(helix, ch)
    gauge = AtRestFiveStations.gauge(ch, frame, helix, walk)
    {:ok, aperture} = ProjectioningLaw.workshop_projection(law, ch)

    {ch,
     %{
       gauge: gauge,
       frame: frame.points,
       aperture: aperture,
       u13: law.u13.charts[ch].mounting,
       walk: Map.take(walk, [:u13, :n18_m19])
     }}
  end

bands =
  for divs <- [4, 8], into: %{} do
    t = InscriptionResolution.transport(path, dev, divs)
    cages = InscriptionResolution.cages(t, nil)
    25 = length(cages)

    rows =
      for {c, l} <- Enum.zip(cages, t) do
        id = c["id"]

        signed =
          for ch <- ~w(A B), into: %{} do
            q = CubicalFaceRegistration.read(c, ch)

            if id == "inscription-letter-18" do
              true =
                q.toes ==
                  AtRestInscriptioning.transported_cage(helix.roundabout, ch, id, divs).face_registration.toes
            end

            {ch, q.toes}
          end

        %{
          id: id,
          letter: c["letter"],
          interval: l["interval"],
          source: c["source"],
          samples: Enum.map(l["samples"], & &1["point"]),
          signed: signed
        }
      end

    {divs, rows}
  end

world = Computatorium.native_world()
eye = helix.eye

gallery =
  for i <- 1..8 do
    g = CardThreshold.gallery_rotation("ROOMING/0" <> to_string(i))
    [x, _, z] = g.selected_plan.opening.own.direction
    yaw = :math.atan2(x, z) * 180 / :math.pi()

    probes =
      for j <- [1, 2],
          {dy, reaim} <- [{0, false}, {0.10, false}, {0.13, false}, {0.13, true}, {0.20, true}] do
        target = Enum.at(g.pockets, j - 1).center
        depth = :math.sqrt(Enum.sum(Enum.zip_with(target, eye, fn a, b -> (a - b) * (a - b) end)))
        pitch = if reaim, do: -:math.atan2(dy, depth) * 180 / :math.pi(), else: 0

        obs =
          GalleryInspection.pretend(g, %{
            "yaw" => yaw,
            "pitch" => pitch,
            "target" => j,
            "offset" => [0, dy, 0]
          })

        true = is_nil(obs.receiver) and is_nil(obs.physical_support)

        for ch <- ~w(A B),
            do:
              true =
                Enum.zip_with(obs.charts[ch].constitutional_return, eye, fn a, b -> abs(a - b) end)
                |> Enum.all?(&(&1 < 1.0e-9))

        Map.take(obs, [:pitch, :offset, :first_limit, :target, :render, :obstruction])
      end

    %{
      door: g.door,
      four: g.own_aperture.charts["A"].four,
      q: g.selected_plan.cut.point,
      d: g.selected_plan.opening.own.direction,
      probes: probes,
      pockets:
        Enum.map(
          g.pockets,
          &Map.take(&1, [:center, :footprint, :eye_monitor, :shell_margin, :light_camera_contrary])
        )
    }
  end

reg =
  Jason.decode!(
    File.read!(
      "docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json"
    )
  )

medium = TraversalingPurchase.medium()

data = %{
  back: sources["seat-back"].registration,
  cup: medium["soundCup"],
  collar: medium["machinePiece"]["fittings"]["collar"],
  executable: "7eb2a580983dc0df7077f9f7fe8946b1c00381ec",
  gallery: gallery,
  eye: eye,
  light: helix.light,
  camera: Computatorium.registration().optics.invariant_camera,
  here: world["fixed"]["zero_one"],
  seat: helix.seat,
  stock: Map.new(world["stock"], fn {k, v} -> {k, v["bounds"]} end),
  shell: world["eight"],
  charts: bychart,
  placed: path,
  developed: dev,
  helix: Map.take(helix, [:stations, :next_pitch, :radius, :gauge_station_binding]),
  bands: bands,
  trial:
    Enum.map(
      bar.wobbling.five_stations.rows,
      &Map.take(&1, [:station, :magnitude, :point, :rise])
    ),
  table: reg["table"],
  overlay: Enum.find(reg["gauge"]["references"], &(&1["bearing"] == 6))["overlay"],
  law:
    Map.take(law.u13, [
      :center,
      :zeroeth,
      :tines,
      :native_tines,
      :historical_return,
      :actual_return,
      :nesting_mount,
      :locking
    ]),
  missing: ProjectioningLaw.requirement_status(law, "A").obligations,
  locative: [rec.first.pocket, rec.successor["source"]],
  refusals: refusals,
  purchase: purchase
}

File.write!(dest, Jason.encode!(data) <> "\n")
