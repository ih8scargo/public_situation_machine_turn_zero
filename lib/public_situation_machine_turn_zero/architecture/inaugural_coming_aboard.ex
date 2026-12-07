defmodule PublicSituationMachineTurnZero.Architecture.InauguralComingAboard do
  @moduledoc "Inaugural locative occasions in the existing ordinary Holding and Card Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardThreshold,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    SeatEqualization,
    TheatreStanding
  }

  @prepared "ROOMING/01"
  @working_room "rooming:pretend/01"

  def prepared, do: @prepared

  def phase(cards) do
    cond do
      cards["inaugural_coming_aboard"] -> cards["inaugural_coming_aboard"]["phase"]
      cards["ordinary_aboard"] || cards["piece"] || cards["rooming"] -> "return"
      true -> "rest"
    end
  end

  def pockets(@prepared),
    do: Enum.filter(CardThreshold.source()["pockets"], &(&1["room"] == @working_room))

  def pockets(_), do: []

  def seat(cards) do
    if FurnishingSurface.ordinary?(cards) && phase(cards) == "rest" do
      next =
        cards |> SeatEqualization.command("take_seat") |> SeatEqualization.command("puff_seat")

      record(next, "seated", "Inaugural PUFFING · Traversaling Seat", SeatEqualization.read(next))
    else
      {:error, "The inaugural Seat has already been addressed in this Holding."}
    end
  end

  def within(cards) do
    if phase(cards) == "seated" && SeatEqualization.read(cards)["taken"] do
      record(cards, "within", "Inaugural RE-STEP · FROM WITHIN the Theatre", %{
        "seam" => Computatorium.reference().seam,
        "prepared" => @prepared,
        "qualification" => "Inaugural Regarding locality · material TURN unchanged"
      })
    else
      {:error, "Inaugural RE-STEP requires the appointed PUFFING and occupied Seat."}
    end
  end

  def prospect(door, id, [u, v], approach) when is_number(u) and is_number(v) do
    with %{} = pocket <- Enum.find(pockets(door), &(&1["key"] == id)),
         {:ok, _, _, reference} <-
           CardThreshold.change(%{"pocket" => pocket}, "A", "particularize", %{"u" => u, "v" => v}),
         %{"directedReceiving" => true} = optical <-
           EmbodiedRegarding.receiving(
             pocket,
             reference["sourceAddress"],
             approach.human_pivot,
             "A",
             approach.seated_plane
           ) do
      registration = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == door))

      {:ok,
       %{
         "door" => door,
         "doorSource" => registration["source"],
         "doorBearing" => registration["bearing"],
         "pocket" => id,
         "address" => reference["sourceAddress"],
         "reference" => reference,
         "bearing" => optical["bearing"],
         "pivot" => approach.human_pivot,
         "monitor" => approach.seated_plane,
         "regarding" => approach.yaw,
         "optical" => optical
       }}
    else
      _ ->
        {:error,
         "The inherited signed Pocketing requires a directed receiving inside its finite TWO footprint."}
    end
  end

  def prospect(_, _, _, _), do: {:error, "Recover an address in the elected signed Pocketing."}

  def confirm(cards, %{"door" => door, "pocket" => id, "address" => address} = lock) do
    approach =
      ResponsiveApproach.restore(%{
        yaw: lock["regarding"],
        human_pivot: lock["pivot"],
        seated_plane: lock["monitor"]
      })

    with true <- phase(cards) == "within" && SeatEqualization.read(cards)["taken"],
         nil <- TheatreStanding.current_turn(cards),
         {:ok, ^lock} <- prospect(door, id, address, approach),
         {:ok, roomed, _, _} <-
           CardThreshold.change(cards, "A", "originate_rooming", %{"name" => door, "door" => door}),
         {:ok, elected, _, _} <- CardThreshold.change(roomed, "A", "elect_pocket", %{"id" => id}),
         [u, v] <- address,
         {:ok, addressed, _, _} <-
           CardThreshold.change(elected, "A", "particularize", %{"u" => u, "v" => v}) do
      native = ResponsiveApproach.command(approach, "arrive", %{"id" => door})
      next = addressed |> put_in(["native", "A"], native) |> Map.put("ordinary_aboard", true)
      record(next, "confirmed", "Confirmed inaugural Pocketing · FOR IN-Stringing-Menting", lock)
    else
      _ ->
        {:error,
         "Confirmationing requires the exact current prospective LOCK in this inaugural Holding."}
    end
  end

  def confirm(_, _), do: {:error, "No particular Pocketing has been locked FOR Confirmationing."}

  defp record(cards, phase, office, evidence) do
    {:ok, Map.put(cards, "inaugural_coming_aboard", %{"phase" => phase, "evidence" => evidence}),
     office, evidence}
  end

  def swirl(samples, [x, y]) when is_list(samples) and length(samples) in 2..96 do
    if Enum.all?(samples, &sample?/1) do
      vectors = Enum.map(samples, fn [u, v] -> [u - x, v - y] end)

      if Enum.all?(vectors, fn [u, v] -> u * u + v * v >= 24 * 24 end) do
        radians =
          vectors
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.sum_by(fn [[a, b], [c, d]] -> :math.atan2(a * d - b * c, a * c + b * d) end)

        min(1, abs(radians) / (1.5 * :math.pi()))
      else
        0
      end
    else
      0
    end
  end

  def swirl(_, _), do: 0

  def downward?([x, y] = from, [u, v] = toward),
    do: sample?(from) && sample?(toward) && v - y >= 32 && v - y > abs(u - x)

  def downward?(_, _), do: false

  defp sample?([x, y]),
    do: is_number(x) && is_number(y) && x >= 0 && x <= 600 && y >= 0 && y <= 600

  defp sample?(_), do: false

  def ordinate([[x, y], [bx, by], _, [dx, dy]], [px, py] = point) do
    det = (bx - x) * (dy - y) - (by - y) * (dx - x)
    half = CardThreshold.source()["address"]["addressHalf"]

    if sample?(point) && abs(det) > 1.0e-8 do
      u = ((px - x) * (dy - y) - (py - y) * (dx - x)) / det
      v = ((bx - x) * (py - y) - (by - y) * (px - x)) / det
      {:ok, [(2 * u - 1) * half, (2 * v - 1) * half]}
    else
      :error
    end
  end

  def ordinate(_, _), do: :error

  def geometry(course, view) do
    projection = &Enum.map(&1, view)
    phase = course.phase
    surveyed = ResponsiveApproach.source()

    doors =
      for door <- surveyed["doors"], phase == "within" || door["id"] == course.door do
        %{
          id: door["id"],
          world: door["threshold"],
          bearing: door["bearing"],
          path: projection.(door["points"]),
          at: view.(door["threshold"])
        }
      end

    options =
      for pocket <- pockets(course.door), phase in ["rooming", "locked"] do
        %{id: pocket["key"], ordinal: pocket["ordinal"], at: view.(pocket["center"])}
      end

    candidate = course.prospect

    %{
      doors: doors,
      options: options,
      floor: projection.(surveyed["floor"]),
      cylinder: projection.(surveyed["cylinder"]["points"]),
      ready_fold: projection.(FurnishingSurface.geometry(-course.progress).pivot_upper),
      selection: candidate && selection(candidate, projection, view)
    }
  end

  defp selection(candidate, projection, view) do
    reference = candidate["reference"]
    point = reference["point"]
    basis = reference["pocketBasis"]
    half = CardThreshold.source()["address"]["addressHalf"]
    there = ProjectioningManifold.square(point, basis, Computatorium.measures().contiguous_square)
    footing = ProjectioningManifold.square(point, basis, 2 * half)

    %{
      there: projection.(there["corners"]),
      footing: projection.(footing["corners"]),
      center: view.(point),
      chart:
        projection.(
          Enum.find(pockets(candidate["door"]), &(&1["key"] == candidate["pocket"]))["footprint"]
        ),
      cross:
        [[[-half, 0, 0], [half, 0, 0]], [[0, -half, 0], [0, half, 0]]]
        |> Enum.map(fn line ->
          Enum.map(line, &view.(CardThreshold.resolve(&1, point, basis)))
        end),
      ray: projection.([get_in(candidate, ["optical", "projection", "origin"]), point]),
      there_extent: there["extent"],
      footing_extent: footing["extent"]
    }
  end
end
