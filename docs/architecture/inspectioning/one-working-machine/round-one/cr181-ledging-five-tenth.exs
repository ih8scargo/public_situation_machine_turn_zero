defmodule CR181LedgingFiveTenth do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHailingMarble,
    AtRestScene,
    AtRestTableGauge,
    CageCensus,
    CardRelationings,
    FurnishingSurface,
    HelicalNext,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  def run(build, cards, preview, receipt, prior) do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    %{marble: marble} = AtRestHailingMarble.present("metadata", preview, cards, sources)
    chart_a = marble.charts["A"]
    chart_b = marble.charts["B"]
    "B" = marble.receiving_chart
    nil = chart_a.installed_join
    nil = chart_b.installed_join
    fifth_inverse = norm(sub(chart_a.fifth, CardRelationings.native_point(chart_b.fifth, "B")))
    true = fifth_inverse < 1.0e-9
    17 = length(chart_a.stations)
    17 = length(chart_b.stations)

    shift =
      Enum.zip_with(chart_a.stations, chart_b.stations, fn a, b ->
        true = a.index == b.index and a.degrees == b.degrees
        norm(sub(a.point, CardRelationings.native_point(b.point, "B")))
      end)
      |> Enum.max()

    true = shift < 1.0e-9
    nil = HelicalNext.reference().gauge_station_binding
    post = %{receipt: receipt, hailingReceived: true}
    ^post = AtRestHailingMarble.present("metadata", post, cards, sources)

    stops = prior["card_course"]["prepared_finite_card_cage_stops"]
    10 = length(stops)
    chosen = Enum.find(stops, &(&1["interface"] == "EIGHT/face/Z/4/3/1"))

    %{
      build: build,
      five: %{
        inverse_residual: fifth_inverse,
        chart_a: Map.take(chart_a, [:fifth, :fifth_source, :installed_join]),
        chart_b: Map.take(chart_b, [:fifth, :fifth_source, :installed_join]),
        construction: Map.take(FurnishingSurface.fifth_projection(), [:axis, :angle, :point])
      },
      stationing: %{
        count: length(chart_a.stations),
        a: chart_a.stations,
        b: chart_b.stations,
        inverse_residual: shift,
        gauge_reference: AtRestTableGauge.toy_station(),
        acquired_binding: nil
      },
      hailing: hailing(receipt),
      card_cage_contacts:
        Enum.map(
          stops,
          &Map.take(&1, ~w(card segment interface oncoming_and_reciprocal a b installed_binding))
        ),
      ledging: ledging(chosen)
    }
  end

  defp hailing(%{optical_approach: optics, finite_receiving: receiving}) do
    nil = optics.finite_following

    %{origin: from, direction: direction, inverse_residual: inverse} =
      optics.furnished_ray_in_approaching_chart

    true = inverse < 1.0e-9
    %{own_screen: screen, ray: eye, light: light, turn: 0} = optics.approaching
    %{turn: 1} = optics.furnishing
    true = eye.origin != light.origin

    # Fixed SEAM of the archived TENTH read, in B. Compare this occurrence
    # with the line at its supporting level, then test the finite segment.
    seam = [[4, 4.02, -2], [8, 4.02, -2]]
    [y0, dy] = [Enum.at(from, 1), Enum.at(direction, 1)]
    t = (4.02 - y0) / dy
    seam_level = add(from, scale(direction, t))
    approach = closest(seam_level, seam)
    true = approach.distance > 0.76

    cut = fn ray -> incidence(screen, ray.origin, ray.direction) end

    retained = %{
      furnished: cut.(%{origin: from, direction: direction}),
      eye: cut.(eye),
      light: cut.(light)
    }

    true = Enum.all?(Map.values(retained), &(&1.forward and !&1.finite_segment))

    reversed = incidence(screen, from, scale(direction, -1))
    false = reversed.forward
    nil = ProjectioningManifold.incidence(screen, from, [0, 0, 0])

    # These are the two native prepared aims. They share the same own TWO
    # purchase point while their independently retained bearings miss.
    positive =
      Map.new([eye: eye, light: light], fn {name, ray} ->
        aimed = sub(ray.toward_purchase.point, ray.origin)
        hit = incidence(screen, ray.origin, aimed)
        true = hit.finite_segment
        {name, %{origin: ray.origin, direction: aimed, hit: hit}}
      end)

    false = receiving.common_forward_light
    false = receiving.through_selected_span
    nil = receiving.mounted_width

    %{
      turns: %{issuing: 1, receiving: 0},
      issued_ray: Map.take(optics.furnishing.ray, [:origin, :direction]),
      offered_screen_a: optics.furnishing.offered_screen,
      own_two_screen_b: screen,
      own_eye_b: Map.take(eye, [:origin, :direction]),
      own_light_b: Map.take(light, [:origin, :direction]),
      transported_ray_b: optics.furnished_ray_in_approaching_chart,
      tenth_fixed_seam_b: seam,
      tenth_seam_from_level: %{t: t, point: seam_level, closest: approach},
      own_two_retained: retained,
      optical_controls: %{reversed: reversed, stopped: nil},
      own_two_prepared_aims: positive,
      finite_receiving:
        Map.take(receiving, [:common_forward_light, :through_selected_span, :mounted_width]),
      finite_following: nil
    }
  end

  defp ledging(stop) do
    [oncoming, reciprocal] = stop["oncoming_and_reciprocal"]
    a = face(oncoming)
    b = face(reciprocal)
    ^reciprocal = a["opposite"]
    ^oncoming = b["opposite"]
    [from, toward] = stop["local_interval"]
    direction = sub(toward, from)
    forward = incidence(a["corners"], from, direction)
    reverse = incidence(b["corners"], toward, scale(direction, -1))
    wrong_way = incidence(a["corners"], from, scale(direction, -1))
    true = forward.finite_segment and reverse.finite_segment and !wrong_way.forward
    true = abs(forward.parameter + reverse.parameter - 1) < 1.0e-9
    true = norm(sub(forward.point, reverse.point)) < 1.0e-9
    nil = ProjectioningManifold.incidence(a["corners"], from, List.first(a["basis"]))
    chart_b = &CardRelationings.point(&1, "B")
    b_from = chart_b.(toward)
    inverse = incidence(Enum.map(b["corners"], chart_b), b_from, sub(chart_b.(from), b_from))
    true = abs(inverse.parameter - reverse.parameter) < 1.0e-9

    reverse_point_residual =
      norm(sub(reverse.point, CardRelationings.native_point(inverse.point, "B")))

    true = reverse_point_residual < 1.0e-9
    true = dot(List.last(a["basis"]), List.last(b["basis"])) == -1

    corners = a["corners"]

    edge =
      Enum.zip(corners, tl(corners) ++ [hd(corners)])
      |> Enum.map(fn {u, v} ->
        Map.put(closest(forward.point, [u, v]), :ordered_endpoints, [u, v])
      end)
      |> Enum.min_by(& &1.distance)

    true = edge.distance > 1.0e-9
    [u, v] = edge.ordered_endpoints
    edge_point = edge.point
    # Translate the archived line to an incidence point on the edge, leaving
    # its direction and interval unchanged. This is only a boundary control.
    boundary_start = add(from, sub(edge_point, forward.point))
    boundary = incidence(corners, boundary_start, direction)
    false = boundary.finite_segment

    %{
      interface: stop["interface"],
      directed_line_a: [from, toward],
      oncoming_a: Map.take(a, ~w(id corners basis)),
      reciprocal_a: Map.take(b, ~w(id corners basis)),
      forward_a: forward,
      reverse_a: reverse,
      reverse_b: inverse,
      reverse_point_residual: reverse_point_residual,
      wrong_way_a: wrong_way,
      parallel: nil,
      edge:
        Map.merge(edge, %{direction: sub(v, u), inverse_b_endpoints: Enum.map([v, u], chart_b)}),
      boundary_control: %{start: boundary_start, hit: boundary},
      appointed_physical_edge: nil
    }
  end

  defp face(id) do
    [cell, _] = String.split(id, "/face/")
    Enum.find(CageCensus.resolve(cell)["faces"], &(&1["id"] == id))
  end

  defp incidence(corners, from, direction) do
    hit = ProjectioningManifold.incidence(corners, from, direction)
    forward = hit.parameter > 1.0e-9

    Map.merge(hit, %{
      forward: forward,
      finite_segment: forward and hit.parameter <= 1 + 1.0e-9 and hit.inside
    })
  end

  defp closest(point, [a, b]) do
    edge = sub(b, a)
    t = dot(sub(point, a), edge) / dot(edge, edge)
    closest = add(a, scale(edge, max(0, min(1, t))))
    %{point: closest, distance: norm(sub(point, closest)), parameter: t}
  end
end

# Drive the exact native isolated CR-130 writer and stop before its later
# TURN 2 scenario. The connected browser elects and rereads the existing receipt.
if System.get_env("XXVI_CR181_REPLAY") == "1" do
  alias PublicSituationMachineTurnZero.Repo

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    OperativeAtRest
  }

  alias PublicSituationMachineTurnZeroWeb.Endpoint

  app = :public_situation_machine_turn_zero
  database = System.fetch_env!("PSM_DEV_DATABASE")
  "psm_thirtieth_restep_xxvi_cr181_" <> _ = database
  true = Mix.env() == :dev
  port = String.to_integer(System.fetch_env!("GOBBS_TUPLES_PORT"))
  scratch = System.fetch_env!("GOBBS_TUPLES_SCRATCH")
  true = Path.type(scratch) == :absolute and File.dir?(scratch)
  {build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
  build = String.trim(build)
  System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
  System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
  File.mkdir_p!(System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT"))
  System.delete_env("PSM_CR058_FIXTURE_FILE")

  {:ok, _} = Application.ensure_all_started(:crypto)

  Application.put_env(app, :private_machine,
    database: database,
    port: port,
    build: build,
    presentation: "thirtieth-at-rest",
    constitutional_shell: true,
    constitutional_succession: true,
    two_zero_localities: true,
    encompassing_cards: true,
    synthetic_restep: true,
    fixture_extents: 2,
    operative_stock: OperativeAtRest.prepare(build)
  )

  Application.put_env(
    app,
    Endpoint,
    Keyword.merge(Application.get_env(app, Endpoint),
      server: true,
      watchers: [],
      code_reloader: false,
      http: [ip: {127, 0, 0, 1}, port: port],
      url: [host: "127.0.0.1", port: port],
      check_origin: ["http://127.0.0.1:#{port}"]
    )
  )

  {:ok, _} = Application.ensure_all_started(app)
  ^database = Repo.config()[:database]
  true = AtRestRestep.synthetic?()

  fixture_path = "test/browser/cr130_fixture.exs"

  [scenario, _later] =
    fixture_path
    |> File.read!()
    |> String.split("# Optional inspection of this exact pair", parts: 2)

  [preparation, response] = String.split(scenario, "{:ok, %{receipt: receipt}} =", parts: 2)
  [_, checks] = String.split(response, "%{readiness: readiness,", parts: 2)

  connected_preview = ~S"""
  row = fn profile ->
    Repo.get!(PublicSituationMachineTurnZero.Grounding.Standing, profile.owner, log: false)
  end

  before = {row.(issuer), row.(p)}
  a_before_cards = cards.(issuer)
  File.write!(Path.join(scratch, "browser-fixture.json.tmp"),
    Jason.encode!(%{b: p.name, invitation: invitation, build: build}))
  File.chmod!(Path.join(scratch, "browser-fixture.json.tmp"), 0o600)
  File.rename!(Path.join(scratch, "browser-fixture.json.tmp"), Path.join(scratch, "browser-fixture.json"))

  wait = fn filename ->
    true = Enum.reduce_while(1..260, false, fn _, _ ->
      if File.exists?(Path.join(scratch, filename)) do
        {:halt, true}
      else
        Process.sleep(100)
        {:cont, false}
      end
    end)
  end

  wait.("pre-done")
  true = before == {row.(issuer), row.(p)}
  File.write!(Path.join(scratch, "may-respond"), "ok")
  wait.("respond-done")
  after_receive = {row.(issuer), row.(p)}
  true = after_receive != before
  account = fn {a, b} ->
    Enum.map([a, b], fn row ->
      lane = get_in(row.standing, ["lanes", "personal"])
      {get_in(lane, ["cardMotor", "traversaling_purchase"]), lane["isolatedExtent"]}
    end)
  end
  true = account.(before) == account.(after_receive)
  File.write!(Path.join(scratch, "post-ready"), "ok")
  wait.("browser-result.json")
  true = after_receive == {row.(issuer), row.(p)}

  {:ok, token} =
    PublicSituationMachineTurnZero.Grounding.CoStewardingProfile.authenticate(
      p.name,
      "synthetic-private-passphrase",
      preserve_standing: true
    )

  p = %{p | token: token}
  {:ok, %{receipt: receipt}} = exchange.(p, "metadata", %{"invitation" => invitation})
  %{readiness: readiness,

  """

  connected_reload = ~S"""
  ^a_before_cards = cards.(issuer)
  true = after_receive == {row.(issuer), row.(p)}

  foreign = Fixture.profile()
  {:error, _} = exchange.(foreign, "metadata", %{"invitation" => invitation})
  true = after_receive == {row.(issuer), row.(p)}

  office = System.fetch_env!("XXVI_CR181_OFFICE")
  prior = File.read!(Path.join(office, "cr180-forward-junctions.json")) |> Jason.decode!()
  evidence = CR181LedgingFiveTenth.run(build, b_ready, reply, receipt, prior)
  browser = File.read!(Path.join(scratch, "browser-result.json")) |> Jason.decode!()

  File.write!(Path.join(scratch, "report.json"), Jason.encode!(Map.merge(evidence, %{
    browser: browser,
    native: %{
      independent_owners: true,
      exact_both_rows_across_pre_and_post_reads: true,
      exact_both_card_states_across_receipt: true,
      no_new_turn_or_debit: true,
      receiver_unready_refused: true,
      receiver_replay_refused: true,
      foreign_refused: true,
      same_receipt_reread: true,
      offered_endpoint_inverse_count: length(receipt.correspondence.offered_endpoints),
      max_endpoint_inverse_residual: Enum.max(
        Enum.flat_map(receipt.correspondence.offered_endpoints,
          &[&1.forward_residual, &1.reverse_residual]))
    }
  }), pretty: true) <> "\n")
  """

  Code.eval_string(
    preparation <> connected_preview <> checks <> connected_reload,
    [scratch: scratch, build: build],
    file: fixture_path
  )
end

