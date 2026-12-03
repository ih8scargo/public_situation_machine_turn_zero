defmodule PublicSituationMachineTurnZero.Architecture.NinthConjoint do
  @moduledoc """
  Private, disposable FT/TF witness in the existing architecture Repo.

  A signed browser session identifies one experimental record. FT may carry and
  qualify one exact ordinary Fieldside prospect. TF reads the same record. A
  browser retry cannot create a second qualified operation.
  """

  alias PublicSituationMachineTurnZero.{PubSub, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{Composition, Record}

  @version "ninth-conjoint-pretend/1"
  @geometry_path Path.expand(
                   "../../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json",
                   __DIR__
                 )
  @fieldside_source "composition.json#/things/id=chair"
  @origin_path Path.expand(
                 "../../../docs/architecture/constitutional-invariants/expectations.json",
                 __DIR__
               )
  @external_resource @origin_path
  @origin File.read!(@origin_path) |> Jason.decode!()
  @eighth_path Path.join(Path.dirname(@origin_path), "seventh-ordinary-expectations.json")
  @external_resource @eighth_path
  @eighth File.read!(@eighth_path) |> Jason.decode!()
  @room "rooming:pretend/01"
  @pocket @room <> "/pocketing/01"
  @term @pocket <> "/term/1"
  @cob "THIS ONE NEVER-ENDING BOBBINING STRINGING THING"
  @seat_pan %{"station" => 24, "margin" => -0.15, "obstacle" => "cb:seat"}
  @empty %{"version" => @version, "phase" => "available", "draft" => nil, "standing" => nil}
  @commands %{"confirm" => "staging", "cancel" => nil, "qualify" => "confirmed"}

  def enabled? do
    db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")

    Application.get_env(:public_situation_machine_turn_zero, :dev_routes, false) and
      is_binary(db) and db == Repo.config()[:database]
  end

  def fetch(owner) do
    with true <- enabled?(),
         {:ok, id} <- Ecto.UUID.cast(owner) do
      case Repo.get(Record, id, log: false) do
        nil -> {:ok, %Record{id: id, lock_version: 0, standing: @empty}}
        %Record{standing: %{"version" => @version}} = record -> {:ok, record}
        _ -> {:error, :unauthorized}
      end
    else
      _ -> {:error, :unauthorized}
    end
  end

  def subscribe(owner), do: Phoenix.PubSub.subscribe(PubSub, topic(owner))

  def readback(%Record{standing: data, lock_version: revision}) do
    Map.put(data, "revision", revision)
  end

  def geometry do
    with {:ok, body} <- File.read(@geometry_path),
         {:ok, data} <- Jason.decode(body),
         %{"handoff" => _, "road" => _, "measures" => _} <- data do
      data
    else
      _ -> nil
    end
  end

  def command(owner, :ft, %{"action" => action, "expected" => expected} = command)
      when is_binary(expected) or is_integer(expected) do
    with {revision, ""} <- Integer.parse(to_string(expected)),
         {:ok, %Record{lock_version: ^revision} = previous} <- fetch(owner),
         {:ok, next} <- advance(previous.standing, action, command),
         :ok <- save(previous, next) do
      Phoenix.PubSub.broadcast(PubSub, topic(owner), :ninth_conjoint_changed)
      fetch(owner)
    else
      {:ok, %Record{}} -> {:error, :stale}
      {:error, _} = error -> error
      _ -> {:error, :unrelated}
    end
  end

  def command(_owner, _role, _command), do: {:error, :unauthorized}

  defp advance(%{"phase" => phase} = previous, "carry", %{"payload" => payload})
       when phase in ["available", "cancelled"] and is_binary(payload) and
              byte_size(payload) <= 180_000 do
    with {:ok, document} <- Jason.decode(payload),
         true <- admitted?(document) do
      {:ok, %{previous | "phase" => "staging", "draft" => document}}
    else
      _ -> {:error, :source}
    end
  end

  defp advance(
         %{"phase" => phase, "draft" => %{"term" => term, "material" => material} = draft} =
           previous,
         action,
         %{"term" => term, "material" => material}
       ) do
    case {action, phase} do
      {"confirm", "staging"} ->
        {:ok, %{previous | "phase" => "confirmed"}}

      {"cancel", phase} when phase in ["staging", "confirmed"] ->
        {:ok, %{previous | "phase" => "cancelled", "draft" => nil}}

      {"qualify", "confirmed"} ->
        if admitted?(draft) do
          standing =
            draft
            |> put_in(
              ["accounts", "chaining", "disposition"],
              "resolved for the same qualified TERM"
            )
            |> put_in(["accounts", "road", "disposition"], "qualified developed Road comparison")
            |> Map.merge(%{
              "disposition" => "qualified computational PRETEND",
              "cob" => "AI:cob",
              "rezippered" => true,
              "sourceRotation" => 0,
              "receipt" => nil,
              "actualAcquisitionDelta" => 0,
              "physicalPassage" => @seat_pan
            })

          {:ok, %{previous | "phase" => "qualified", "draft" => nil, "standing" => standing}}
        else
          {:error, :source}
        end

      _ ->
        {:error, :phase}
    end
  end

  defp advance(
         %{"standing" => %{"term" => term, "material" => material}},
         "qualify",
         %{"term" => term, "material" => material}
       ),
       do: {:error, :phase}

  defp advance(_previous, action, _command) when is_map_key(@commands, action),
    do: {:error, :unrelated}

  defp advance(_previous, _action, _command), do: {:error, :phase}

  defp admitted?(%{
         "term" => @term = term,
         "material" => "room-string/1" = material,
         "turn" => turn,
         "room" => @room,
         "pocket" => @pocket,
         "revision" => revision,
         "source" => source,
         "text" => text,
         "road" => %{"turn" => turn} = road,
         "placement" => placement,
         "fieldside" =>
           %{
             "room" => @room,
             "pocket" => @pocket,
             "receivingPocketing" => @pocket,
             "words" => text,
             "receipt" => nil,
             "actualAcquisitionDelta" => 0
           } = fieldside,
         "accounts" => accounts,
         "zeroeth" =>
           %{
             "id" => "zeroeth:xt-toward-yt",
             "term" => term,
             "turn" => turn,
             "cob" => @cob,
             "regardingRequiresOriginalOccasion" => false,
             "currentLocalMoment" => "FROM WITHIN THIS OUR CURRENT LOCAL MOMENT"
           } = zeroeth,
         "sixth" => sixth,
         "seventh" =>
           %{"revision" => revision, "material" => material, "source" => source} = seventh,
         "earlier" => [],
         "receipt" => nil,
         "actualAcquisitionDelta" => 0
       }) do
    source == term <> "/authored-string" and turn == @room <> "/TURN/pocket/2" and
      is_integer(revision) and revision > 0 and
      is_binary(text) and byte_size(text) <= 512 and String.trim(text) != "" and
      String.length(text) <= 64 and fieldside_source?(fieldside) and registered_road?(road) and
      projection?(placement, seventh, text) and
      reliable_sixth?(sixth) and exact_zeroeth?(zeroeth) and
      measured_reservation?(accounts, road, placement, text)
  end

  defp admitted?(_document), do: false

  defp reliable_sixth?(%{
         "id" => id,
         "center" => center,
         "basis" => basis,
         "revision" => revision
       }) do
    origin = @origin["circle"]

    id == origin["id"] and same_point?(center, origin["groundwardComparison"]) and
      basis == origin["basis"] and revision == @origin["revision"]
  end

  defp reliable_sixth?(_), do: false

  defp exact_zeroeth?(%{"from" => from, "toward" => toward, "direction" => direction}) do
    anchor = @origin["squares"]
    signed = scale([0, 1, 1], 1 / :math.sqrt(2))

    same_point?(from, anchor["comparisonHere"]) and same_point?(toward, anchor["comparisonNext"]) and
      same_point?(direction, signed)
  end

  defp exact_zeroeth?(_), do: false

  defp fieldside_source?(%{
         "observation" => "chair",
         "sourceRevision" => revision,
         "sourcePaths" => paths,
         "sourceOrientation" => [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
         "name" => name,
         "hereHere" => here,
         "region" => %{"source" => @fieldside_source, "revision" => revision}
       }) do
    with {:ok, %{"revision" => ^revision, "things" => things}} <- Composition.fetch(),
         %{"paths" => ^paths} <- Enum.find(things, &(&1["id"] == "chair")),
         true <- is_binary(name) and String.trim(name) != "" and String.length(name) <= 40,
         true <- is_binary(here) and String.trim(here) != "" and String.length(here) <= 80 do
      true
    else
      _ -> false
    end
  end

  defp fieldside_source?(_), do: false

  defp registered_road?(%{
         "id" => id,
         "turn" => turn,
         "from" => from,
         "toward" => toward,
         "length" => length,
         "unit" => "extent",
         "interval" => [0, interval_end],
         "frame" => "constitutional:HERE",
         "bearing" => "XT TOWARD YT FROM HERE",
         "index" => [0, 1],
         "continuation" => nil
       }) do
    case geometry() do
      %{"road" => %{"from" => native_from, "toward" => native_toward, "length" => native_length}} ->
        id == turn <> "/diagonal-B" and same_point?(from, native_from) and
          same_point?(toward, native_toward) and near?(length, native_length) and
          near?(length, interval_end) and near?(length, 4 * :math.sqrt(2))

      _ ->
        false
    end
  end

  defp registered_road?(_), do: false

  defp projection?(
         %{
           "head" => head,
           "tail" => tail,
           "chord" => chord,
           "projected" => projected,
           "developed" => developed,
           "map" => "CI-139 · directed quarter-circle/1",
           "path" => path
         },
         %{
           "chart" => %{
             "law" => "CI-139 · directed quarter-circle/1",
             "head" => head,
             "tail" => tail,
             "length" => chord,
             "developed" => developed,
             "axis" => axis,
             "across" => [0, 1, 0],
             "binormal" => binormal
           },
           "signed" => %{"axis" => axis, "across" => [0, 1, 0], "binormal" => binormal},
           "reservationMeasure" => developed
         },
         text
       ) do
    graphemes = String.length(text)
    ordinary_chord = :math.sqrt(:math.pow(0.045 * graphemes, 2) + :math.pow(0.14, 2))
    table = @eighth["eighth"]["table"]
    reference = table["doorToward"]
    [x, _, z] = bearing = table["doorForward"]
    end_point = Enum.zip_with(reference, scale(bearing, ordinary_chord), &Kernel.+/2)

    same_point?(head, reference) and same_point?(tail, end_point) and same_point?(axis, bearing) and
      same_point?(binormal, [-z, 0, x]) and near?(chord, ordinary_chord) and
      near?(projected, ordinary_chord) and
      near?(developed, ordinary_chord / :math.sqrt(2) * :math.pi() / 2) and
      near?(distance(head, tail), ordinary_chord) and is_list(path) and length(path) == 9 and
      exact_course?(head, tail, ordinary_chord, path)
  end

  defp projection?(_, _, _), do: false

  defp measured_reservation?(
         %{
           "road" => %{
             "chart" => road,
             "occupied" => amount,
             "residual" => residual,
             "unit" => "extent",
             "union" => [[0, end_address]]
           },
           "chaining" => %{
             "disposition" => "prospective",
             "acquisition" => false,
             "reservations" => reservations
           },
           "stringing" => %{
             "cob" => @cob,
             "issued" => nil,
             "outstanding" => nil,
             "gathered" => nil
           },
           "navigation" => %{"materialCharge" => nil}
         },
         %{"id" => road, "length" => available},
         %{"developed" => developed},
         text
       ) do
    marks = String.graphemes(text)

    is_list(reservations) and length(reservations) == length(marks) and
      near?(amount, developed) and near?(end_address, developed) and
      near?(residual, available - developed) and residual >= 0 and
      reservations
      |> Enum.with_index()
      |> Enum.zip(marks)
      |> Enum.all?(fn {{reservation, index}, mark} ->
        exact_reservation?(reservation, index, mark, road, developed, length(marks))
      end)
  end

  defp measured_reservation?(_, _, _, _), do: false

  defp exact_reservation?(
         %{
           "roadId" => road,
           "unit" => "extent",
           "ordinal" => index,
           "character" => mark,
           "addresses" => [a, b],
           "interval" => [first, last],
           "physicalStitching" => nil
         },
         index,
         mark,
         road,
         developed,
         count
       ) do
    lo = index / count
    hi = (index + 1) / count
    near?(a, lo) and near?(b, hi) and near?(first, developed * lo) and near?(last, developed * hi)
  end

  defp exact_reservation?(_, _, _, _, _, _), do: false

  defp exact_course?(head, tail, chord, path) do
    axis = head |> Enum.zip_with(tail, fn a, b -> b - a end) |> scale(1 / chord)
    up = [0, 1, 0]
    [_, vertical, _] = axis
    across = Enum.zip_with(up, scale(axis, vertical), &Kernel.-/2)
    transverse = distance(across, [0, 0, 0])

    if transverse > 1.0e-8 do
      across = scale(across, 1 / transverse)
      radius = chord / :math.sqrt(2)
      quarter = :math.pi() / 4

      path
      |> Enum.with_index()
      |> Enum.all?(fn {point, index} ->
        angle = quarter * (1 - 2 * index / 8)
        along = scale(axis, radius * (:math.sin(quarter) - :math.sin(angle)))
        rise = scale(across, radius * (:math.cos(angle) - :math.cos(quarter)))
        expected = head |> Enum.zip_with(along, &Kernel.+/2) |> Enum.zip_with(rise, &Kernel.+/2)
        same_point?(point, expected)
      end)
    else
      false
    end
  end

  defp scale(vector, factor), do: Enum.map(vector, &(&1 * factor))

  defp same_point?(a, b), do: near?(distance(a, b), 0)
  defp near?(a, b), do: is_number(a) and is_number(b) and abs(a - b) < 1.0e-8

  defp distance([x1, y1, z1], [x2, y2, z2])
       when is_number(x1) and is_number(y1) and is_number(z1) and
              is_number(x2) and is_number(y2) and is_number(z2) do
    :math.sqrt(:math.pow(x1 - x2, 2) + :math.pow(y1 - y2, 2) + :math.pow(z1 - z2, 2))
  end

  defp distance(_, _), do: nil

  defp save(%Record{id: id, lock_version: 0}, standing) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    row = %{id: id, standing: standing, lock_version: 1, inserted_at: now, updated_at: now}

    case Repo.insert_all(Record, [row], on_conflict: :nothing, log: false) do
      {1, _} -> :ok
      {0, _} -> {:error, :stale}
    end
  end

  defp save(%Record{} = previous, standing) do
    previous
    |> Ecto.Changeset.change(standing: standing)
    |> Ecto.Changeset.optimistic_lock(:lock_version)
    |> Repo.update(stale_error_field: :lock_version, log: false)
    |> case do
      {:ok, _record} -> :ok
      {:error, _changeset} -> {:error, :stale}
    end
  end

  defp topic(owner), do: "ninth-conjoint:" <> owner
end
