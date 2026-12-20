# Run from fe2348ca with MIX_ENV=test mix run --no-start /absolute/path/wall-xxv.exs
defmodule WallXXV do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestOnOn,
    CardMotor,
    CardRelationings,
    Computatorium,
    EncompassingCards,
    TransverseRegarding,
    ResponsiveApproach,
    InauguralComingAboard,
    FurnishingSurface,
    TheatreStanding,
    AtRestHarbor,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZeroWeb.CardMotorView
  alias Phoenix.LiveView.Diff
  @rev "fe2348ca2ee281e7fb3397cbdad27a81ad27d1a9"
  # Same synthetic Card Motor course as Toes XXV.
  def cmd(c, op, args \\ %{}) do
    {:ok, next} = CardMotor.command(c, :ft, op, Map.put(args, "holding", "personal"))
    next
  end

  def draft(c, name, text, i) do
    file = %{"path" => ["garden"], "descriptor" => %{"id" => name, "revision" => name <> "-rev"}}

    c
    |> cmd("ordinary_text", %{"draft_source" => file, "text" => text, "turn" => to_string(i)})
    |> cmd("ordinary_square", %{"index" => 3})
  end

  def point(c, along, pivot) do
    cmd(c, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(c),
      "action" => "point",
      "along" => along,
      "pivot" => pivot
    })
  end

  def ready(name) do
    d = InauguralComingAboard.prepared()
    [p | _] = InauguralComingAboard.pockets(d)

    {:ok, lock} =
      InauguralComingAboard.prospect(d, p["key"], [0, 0], ResponsiveApproach.initial())

    CardMotor.initial()
    |> cmd("inaugural_seat")
    |> cmd("inaugural_within", %{"direction" => 1})
    |> cmd("inaugural_rooming", %{"door" => d})
    |> cmd("inaugural_confirm", %{"lock" => lock})
    |> cmd("ordinary_aboard")
    |> draft(name, name <> " synthetic lesson", 0)
    |> choose(name)
    |> draft(name, name <> " selected lesson", 0)
  end

  def choose(c, "alpha"), do: point(c, 1, 0)

  def choose(c, "beta") do
    binding = InauguralComingAboard.successor_candidate(c)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        c,
        Map.merge(binding, %{"placement" => "from-within", "address" => [0, 0]})
      )

    cmd(c, "inaugural_successor", %{
      "face" => "A",
      "lock" => lock,
      "expected_sequence" => c["sequence"]
    })
    |> point(0, 0)
  end

  def open(c) do
    p = FurnishingSurface.ordinary_proposal(c)
    cmd(c, "surface_open", %{"token" => FurnishingSurface.token(c, p)})
  end

  def bytes(value), do: byte_size(Jason.encode!(value))

  def diff(c, side, changes, prints, components) do
    socket = %Phoenix.LiveView.Socket{assigns: %{__changed__: %{}}}
    view = CardMotorView.geometry(%{state: c, side: side, __changed__: changes})
    Diff.render(socket, view, prints, components)
  end

  def render(c, next, side) do
    {first, prints, comps} = diff(c, side, nil, Diff.new_fingerprints(), Diff.new_components())
    {idle, _, _} = diff(c, side, %{}, prints, comps)
    {change, _, _} = diff(next, side, %{state: c}, prints, comps)
    {full, _, _} = diff(next, side, nil, Diff.new_fingerprints(), Diff.new_components())
    %{initial: bytes(first), reinvoked: bytes(idle), changed: bytes(change), fresh: bytes(full)}
  end

  def bench(f, g, n) do
    true = f.() === g.()

    sample = fn fun ->
      :erlang.garbage_collect()
      {:reductions, x} = Process.info(self(), :reductions)

      for _ <- 1..n, reduce: nil do
        _ -> fun.()
      end

      {:reductions, y} = Process.info(self(), :reductions)
      (y - x) / n
    end

    for i <- 1..5 do
      if rem(i, 2) == 1 do
        [sample.(f), sample.(g)]
      else
        y = sample.(g)
        [sample.(f), y]
      end
    end
  end

  def read(c, sources, side, num) do
    t = TheatreStanding.current_turn(c)
    r = t["reciprocalSuccession"]

    ctx = %{
      revision: @rev,
      geometry_revision: 1,
      scope: "fixture",
      owner_scope: "alpha",
      turn: t["index"],
      draft_digest: r["revision"],
      generation: c["sequence"],
      receiver_revision: [1, t["index"]]
    }

    card = CardMotor.face(num, side)

    args =
      Map.merge(Map.new(ctx, fn {k, v} -> {to_string(k), v} end), %{
        "ordinal" => num,
        "mode" => "thing",
        "chart" => side,
        "elected" => true,
        "source" => card["id"],
        "line" => %{"from" => card["id"], "return" => card["returnTo"]}
      })

    short = Map.put(args, "comparison_chart", side)
    get = fn a -> EncompassingCards.read(a, ctx, sources) end
    {:ok, full} = get.(args)
    {:ok, compact} = get.(short)

    for {k, v} <- [
          {"owner_scope", "foreign"},
          {"receiver_revision", []},
          {"turn", 0},
          {"draft_digest", "other"},
          {"elected", false},
          {"source", "other"},
          {"geometry_revision", 2},
          {"line", %{"from" => "wrong"}}
        ] do
      {:error, why} = get.(Map.put(args, k, v))
      {:error, ^why} = get.(Map.put(short, k, v))
    end

    cached = full.measuring.comparison

    restore = fn ->
      {:ok, x} = get.(short)
      ^side = x.measuring.comparison_ref
      %{x | measuring: Map.put(Map.delete(x.measuring, :comparison_ref), :comparison, cached)}
    end

    true = restore.() === full

    stats =
      if num == 6,
        do:
          bench(
            fn ->
              {:ok, x} = get.(args)
              x
            end,
            restore,
            3
          )

    %{
      turn: t["index"],
      side: side,
      card: num,
      source: card["id"],
      return: card["returnTo"],
      full: bytes(full),
      ref: bytes(compact),
      reductions: stats,
      comparison: cached
    }
  end

  def motor(c, side) do
    role = if side == "A", do: :ft, else: :tf
    {:ok, base} = CardMotor.command(c, role, "card", %{"ordinal" => 6})
    {:ok, next} = CardMotor.command(base, role, "regard", %{"delta" => 15})
    {:ok, back} = CardMotor.command(next, role, "regard", %{"delta" => -15})
    other = if side == "A", do: "B", else: "A"
    true = base["views"][other] == next["views"][other]
    true = base["traversaling_purchase"] == back["traversaling_purchase"]
    paths = CardMotor.geometry(CardMotor.view(base, side))

    project = fn s, prepared ->
      r = CardMotor.view(s, side)

      for {id, lines} <- prepared || CardMotor.geometry(r),
          do: {id, Enum.map(lines, &CardMotor.project(&1, side, r))}
    end

    true = project.(base, nil) === project.(back, nil)
    true = paths === CardMotor.geometry(CardMotor.view(next, side))
    stats = bench(fn -> project.(next, nil) end, fn -> project.(next, paths) end, 5)

    rows =
      for s <- [base, next, back] do
        r = CardMotor.view(s, side)
        {_, [wall]} = List.keyfind(project.(s, nil), "wall", 0)
        %{yaw: r.regarding.bearing, wall: wall, sequence: s["sequence"], id: r.card["id"]}
      end

    %{
      side: side,
      turn: TheatreStanding.current_turn(c)["index"],
      rows: rows,
      render: render(base, next, side),
      reductions: stats
    }
  end

  def edges(pending, sources) do
    {:ok, state} = AtRestOnOn.begin(pending, sources, "personal", 7)
    [left, right] = state.instrument.bar.endpoints
    ref = Computatorium.reference()

    for side <- ~w(A B), {l, r} <- [{0, 0}, {1, 1}, {1, -1}, {0, 1}, {-1, 1}] do
      contacts = [
        %{"id" => 11, "point" => left, "delta" => l},
        %{"id" => 22, "point" => right, "delta" => r}
      ]

      args = %{
        "token" => state.token,
        "side" => side,
        "source" => state.instrument.bar.source,
        "contacts" => contacts
      }

      call = fn rev, c, h, a -> AtRestOnOn.preview_pair(state, rev, c, h, a) end
      {:ok, ^state, %{pair: pair}} = call.(7, pending, "personal", args)
      {:error, _} = call.(8, pending, "personal", args)
      {:error, _} = call.(7, pending, "foreign", args)
      {:error, _} = call.(7, pending, "personal", Map.put(args, "token", "stale"))

      {:error, _} =
        call.(7, pending, "personal", Map.put(args, "contacts", Enum.reverse(contacts)))

      true = pair.common - pair.differential == l and pair.common + pair.differential == r
      [a, b, c, d] = face = state.subject.receiver["corners"]

      pose = fn reference, delta, pts ->
        TransverseRegarding.move_section(
          reference,
          %{state.approach | bar_scan: pair.station + delta},
          pts
        )
      end

      compute = fn reference ->
        x = pose.(reference, l, [a, d])
        y = pose.(reference, r, [b, c])
        [p, t] = x.points
        [q, s] = y.points
        {[p, q, s, t], pose.(reference, 0, face).points, x, y}
      end

      {corners, prior, x, y} = compute.(ref)
      true = corners == pair.corners and prior == pair.prior

      error =
        Enum.zip_with(x.inverse ++ y.inverse, [a, d, b, c], fn u, v ->
          :math.sqrt(Enum.sum(Enum.zip_with(u, v, fn i, j -> (i - j) * (i - j) end)))
        end)
        |> Enum.max()

      true = error < 1.0e-10

      stats =
        if {l, r} == {1, -1},
          do: bench(fn -> compute.(Computatorium.reference()) end, fn -> compute.(ref) end, 10)

      %{
        side: side,
        station: pair.station,
        l: l,
        r: r,
        fold: [x.fold, y.fold],
        grips: [x.grip, y.grip],
        residual: error,
        points: Enum.map(corners, &CardRelationings.point(&1, side)),
        reductions: stats
      }
    end
  end

  def run do
    first = ready("alpha") |> open()

    pending =
      first
      |> cmd("appoint_needle_from", %{"preceding" => 1})
      |> draft("alpha", "Later File · retained opening", 1)

    held = open(pending)
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    ref = EncompassingCards.reference(sources)
    edges = edges(pending, sources)
    motors = for c <- [first, held], s <- ~w(A B), do: motor(c, s)
    reads = for c <- [first, held], s <- ~w(A B), n <- 0..9, do: read(c, sources, s, n)

    for side <- ~w(A B) do
      [_] = reads |> Enum.filter(&(&1.side == side)) |> Enum.map(& &1.comparison) |> Enum.uniq()
    end

    reads = Enum.map(reads, &Map.delete(&1, :comparison))

    turns =
      for c <- [first, held] do
        t = TheatreStanding.current_turn(c)
        r = t["reciprocalSuccession"]

        %{
          anchored: Map.drop(t["anchored"], ~w(curvature reciprocalCurvature wordStanding)),
          material: r["material"],
          section: r["ribbonSection"],
          toes: r["headTail"]["carrier"]["nativeToes"],
          tail: r["headTail"]["tail"]["point"],
          pin: t["succession"]["pin"]
        }
      end

    result = %{
      rev: @rev,
      wall: CardMotor.source()["wall"],
      source: AtRestHarbor.wall_source(),
      turns: turns,
      reads: reads,
      motors: motors,
      edges: edges,
      seam: Computatorium.reference().seam,
      lower: Computatorium.reference().cylinder,
      stock: VolumetricStanding.registration()["landinging"],
      charts:
        Map.new(ref.charts, fn {k, v} ->
          {k,
           %{tenth: v.tenth, wall: v.fifth.wall, eye: v.furnishing.eye, light: v.furnishing.light}}
        end),
      inverse: ref.wall_inverse_residual
    }

    File.write!(
      Path.rootname(__ENV__.file) <> ".json",
      Jason.encode!(result, pretty: true) <> "\n"
    )
  end
end

WallXXV.run()
