# From held 70888449, with the two preceding Atlas fixtures beside this file.
source = File.read!(Path.join(__DIR__, "annex-xxv.exs"))

Code.compile_string(
  hd(String.split(source, "# Run separately on 5958813d")),
  Path.join(__DIR__, "annex-xxv.exs")
)

defmodule RememberXXV do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestSeatBack,
    AtRestTableGauge,
    AtRestStringing,
    ResoundingReadiness,
    TheatreStanding,
    FurnishingSurface,
    SameMaterialSource,
    InauguralComingAboard
  }

  import AnnexXXV, only: [cmd: 3, cmd: 4]

  def draft(c, k, i, word \\ "signed") do
    file = %{"path" => ["garden"], "descriptor" => %{"id" => k, "revision" => k <> "-rev"}}

    c
    |> cmd(k, "ordinary_text", %{
      "draft_source" => file,
      "text" => k <> word <> " lesson " <> to_string(i),
      "turn" => to_string(i)
    })
    |> cmd(k, "ordinary_square", %{"index" => 3})
  end

  def open(c, k) do
    p = FurnishingSurface.ordinary_proposal(c)
    cmd(c, k, "surface_open", %{"token" => FurnishingSurface.token(c, p)})
  end

  def course(c, k, advance) do
    c = c |> cmd(k, "ordinary_aboard") |> draft(k, 0)

    c =
      if advance do
        binding = InauguralComingAboard.successor_candidate(c)

        {:ok, lock} =
          InauguralComingAboard.successor_prospect(
            c,
            Map.merge(binding, %{"placement" => "from-within", "address" => [0, 0]})
          )

        cmd(c, k, "inaugural_successor", %{
          "face" => "A",
          "lock" => lock,
          "expected_sequence" => c["sequence"]
        })
      else
        c
      end

    c =
      cmd(c, k, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(c),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })

    first = c |> draft(k, 0, "second") |> open(k)
    pending = first |> cmd(k, "appoint_needle_from", %{"preceding" => 1}) |> draft(k, 1)
    [first, open(pending, k)]
  end

  def tick(c, k, direction) do
    s = AtRestTableGauge.treadmill_course(c, k, direction)
    nil = AtRestTableGauge.treadmill_course(c, "foreign", direction)

    if s do
      v = s.settings.working * s.tick_seconds * if(s.drive.reverse, do: -1, else: 1)

      params = %{
        "distance" => s.drive.distance + v * s.tick_seconds / 2,
        "velocity" => v,
        "reverse" => s.drive.reverse
      }

      nil = AtRestTableGauge.treadmill_tick(s, Map.put(params, "reverse", !s.drive.reverse))
      nil = AtRestTableGauge.treadmill_tick(s, Map.put(params, "distance", 0))
      x = AtRestTableGauge.treadmill_tick(s, params)
      true = x.road_point.on_segment
      nil = x.station_arrival

      Map.take(x, [
        :source,
        :road_pose,
        :road_segment,
        :gauge_pose,
        :road_point,
        :realized,
        :displacement_components,
        :station_arrival,
        :filed_section_comparison
      ])
    end
  end

  def snapshot(c, k) do
    t = TheatreStanding.current_turn(c)
    r = AtRestStringing.returned_section(c, k)
    read = ResoundingReadiness.read(c)

    %{
      index: t["index"],
      source: t["aperture"],
      address: t["address"],
      phase: r && r.phase,
      opening: r && r.wall_calibration.opened_at,
      receiver: r && r.wall_calibration.receiver,
      centered: read.centered_receiver.gauge,
      plane: Map.take(t["plane"], ~w(center corners basis)),
      cloth: read.cloth.receiving,
      wharf: read.wharf.seated,
      road: FurnishingSurface.acquired_road(t)["path"],
      section: get_in(t, ~w(reciprocalSuccession ribbonSection)),
      ticks: Enum.map(~w(forward reverse), &tick(c, k, &1))
    }
  end

  def run do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    pairs = [{"beta", [-0.25, 0.25]}, {"alpha", [0.25, -0.25]}]

    prepare = fn {k, address} ->
      actor = AnnexXXV.prepare(k, address, sources)
      c = actor.confirmed
      base = AtRestSeatBack.read(c, sources)
      nil = base.reference
      [first, other] = base.receivers

      read = fn c ->
        {:ok, x} = AtRestSeatBack.elect(c, sources, k, first.key)
        x.reference
      end

      ref = read.(c)
      ^address = ref.address

      {:ok, %{reference: %{source: "prepared center"}}} =
        AtRestSeatBack.elect(c, sources, k, other.key)

      ^base = AtRestSeatBack.read(c, sources)
      ^ref = read.(c)
      ^ref = read.(:erlang.binary_to_term(:erlang.term_to_binary(c), [:safe]))
      {:error, _} = AtRestSeatBack.elect(c, sources, "foreign", first.key)

      {:error, _} =
        AtRestSeatBack.elect(
          put_in(c, ~w(inaugural_coming_aboard evidence address), [999, 999]),
          sources,
          k,
          first.key
        )

      {k, {actor, ref}}
    end

    owners = Map.new(pairs, prepare)
    again = Map.new(Enum.reverse(pairs), prepare)

    for {k, {actor, ref}} <- owners do
      {other, ^ref} = again[k]
      true = actor.record == other.record
    end

    result =
      for {k, _} <- pairs do
        {actor, ref} = owners[k]
        original = actor.confirmed
        first = ref.pocket

        counts =
          for _ <- 1..5 do
            :erlang.garbage_collect()
            {:reductions, lo} = Process.info(self(), :reductions)

            for _ <- 1..4 do
              {:ok, %{reference: ^ref}} = AtRestSeatBack.elect(original, sources, k, first)
            end

            {:reductions, hi} = Process.info(self(), :reductions)
            (hi - lo) / 4
          end

        local = course(actor.confirmed, k, false)

        for c <- local do
          nil = SameMaterialSource.read(c)
          nil = AtRestTableGauge.treadmill_course(c, k, "forward")
        end

        ts =
          for c <- course(actor.confirmed, k, true) do
            x = snapshot(c, k)
            true = is_map(x.receiver)
            1 = x.opening
            nil = x.receiver.cup_placement
            nil = x.receiver.material_acceptance
            true = !!x.centered == (x.index == 2)
            ^x = snapshot(:erlang.binary_to_term(:erlang.term_to_binary(c), [:safe]), k)
            x
          end

        %{
          owner: k,
          guarded_election: counts,
          selection: ref,
          lane: actor.record.lane,
          local:
            Enum.map(
              local,
              &Map.take(TheatreStanding.current_turn(&1), ~w(index aperture address))
            ),
          turns: ts
        }
      end

    File.write!(
      Path.rootname(__ENV__.file) <> ".json",
      Jason.encode!(
        %{
          source: "7088844907e2fb33ebd4ebeb0daafe5899865d8a",
          layout: scene.geometry_revision,
          flats: AtRestTableGauge.flats(),
          half: AtRestTableGauge.signed_half(),
          owners: result
        },
        pretty: true
      ) <> "\n"
    )
  end
end

if "--eye" in System.argv() do
  alias PublicSituationMachineTurnZero.Architecture.{AtRestSeatBack, AtRestScene}
  sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

  results =
    for {k, addr, u, six} <- [
          {"alpha", [0.25, -0.25], "ft", "6"},
          {"beta", [-0.25, 0.25], "m", "3"}
        ] do
      actor = AnnexXXV.prepare(k, addr, sources)

      {:ok, %{reference: ref}} =
        AtRestSeatBack.elect(actor.confirmed, sources, k, actor.record.seat_back)

      args = %{"unit" => u, "six" => six, "range" => ""}
      read = fn x -> apply(AtRestSeatBack, :measure, [ref, x]) end
      {:ok, full} = read.(args)
      {:ok, half} = read.(Map.put(args, "range", to_string(full.range / 2)))

      for bad <- [
            Map.delete(args, "unit"),
            Map.put(args, "six", "0"),
            Map.put(args, "range", "0"),
            Map.put(args, "range", to_string(full.range + 0.01))
          ] do
        {:error, _} = read.(bad)
      end

      cups =
        Map.new(ref.charts, fn {side, c} ->
          nil = c.cup_reference.placement
          true = c.cup_reference.hit.parameter < 0
          {side, c.cup_reference}
        end)

      %{owner: k, full: full, half: half, cups: cups}
    end

  file = Path.rootname(__ENV__.file) <> ".json"
  d = Jason.decode!(File.read!(file))

  File.write!(
    file,
    Jason.encode!(Map.put(d, "5dd2cd54c30616da41a5d4913e6c3ff107a1c407", results), pretty: true) <>
      "\n"
  )
else
  RememberXXV.run()
end
