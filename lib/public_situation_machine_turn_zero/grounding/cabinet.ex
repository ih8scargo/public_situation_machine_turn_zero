defmodule PublicSituationMachineTurnZero.Grounding.Cabinet do
  @moduledoc "Owner-scoped inspection of immutable Groundward material files."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    FurnishingSurface,
    HarborGauge,
    HarborMouthing,
    HornTunneling,
    OutingProjection,
    ProjectioningManifold,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2]
  alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, Continuity}
  import Bitwise, only: [band: 2]

  @maximum_bytes 65_536

  def enabled? do
    root = System.get_env("PSM_GROUNDWARD_CABINET_ROOT")

    with true <- is_binary(root) && Path.type(root) == :absolute,
         :ok <- private_directory(root) do
      true
    else
      _ -> false
    end
  end

  def reading(owner, scope, lanes) do
    lane = lanes[scope]
    folder = lane["folder"]

    received =
      (lane["cabinet_received"] || %{})
      |> Map.values()
      |> Enum.filter(&(&1["receivedAt"] == folder["id"]))

    entries = local_entries(lane) ++ received
    files = Enum.map(entries, &inspect_file(owner, &1))

    %{
      folder: folder["label"],
      register: folder["id"],
      files: files,
      mouthing: mouthing_reading(owner, scope, lanes),
      desk: Continuity.desk(lane, files),
      receiver: other(scope),
      consent: lane["cabinet_consent"] == folder["id"],
      ready: lanes[other(scope)]["cabinet_consent"] != nil
    }
  end

  @doc "List or read local signed Mouthing appointments in the elected ROOMING."
  def harbor_observation(owner, lane, frame, reference, face) do
    cards = lane["cardMotor"]

    filed =
      for entry <- local_entries(lane),
          is_nil(reference) or entry["reference"] == reference,
          %{} = event <- [HarborMouthing.filed_event(cards, entry)],
          %{status: :verified, material: material} <- [inspect_file(owner, entry)],
          material["id"] == entry["material"],
          material["turn"] == entry["turn"],
          get_in(material, ["ordinaryTable", "door"]) == frame["anchor"]["door"],
          is_binary(material["text"]),
          FurnishingSurface.digest(material["text"]) == event["reading"]["digest"] do
        {entry, event}
      end

    case {reference, filed} do
      {nil, entries} ->
        current = TheatreStanding.current_turn(cards)
        present = (current && current["index"]) || 0

        observations =
          for {entry, event} <- entries, entry["turn"] <= present do
            Map.take(entry, ~w(reference material turn))
            |> Map.put("occasion", event["occasion"])
          end

        {:ok, %{observations: observations, currentTurn: present, rooming: frame["identity"]}}

      {_, [{entry, event}]} ->
        with {:ok, reading} <- HarborMouthing.observation(cards, entry, event, face) do
          {:ok, %{reading: Map.put(reading, "rooming", frame["identity"])}}
        end

      _ ->
        {:error, "The exact filed observation is unavailable in this authenticated ROOMING."}
    end
  end

  def mouthing_source(owner, lane, material) when is_binary(material) do
    with %{} = entry <- Enum.find(local_entries(lane), &(&1["material"] == material)),
         %{status: :verified, material: %{"id" => ^material, "text" => text}} <-
           inspect_file(owner, entry),
         true <- is_binary(text) do
      {:ok,
       entry
       |> Map.take(~w(reference material holding digest turn))
       |> Map.merge(%{
         "textDigest" => FurnishingSurface.digest(text),
         "towardHolding" => other(entry["scope"])
       })}
    else
      _ -> {:error, "The appointed Groundward File could not be verified for Correspondencing."}
    end
  end

  def mouthing_source(_, _, _),
    do: {:error, "Point out a particular Groundward File for Correspondencing."}

  def outing(owner, scope, lanes, reference, face, yaw) do
    receiver = lanes[scope]
    origin = lanes[other(scope)]
    toward = receiver["folder"]["id"]

    with true <- is_binary(toward) && receiver["cabinet_consent"] == toward,
         [offer] <- offered(owner, origin, toward, "TOWARD HERE", reference),
         %{} = turn <- TheatreStanding.current_turn(origin["cardMotor"]),
         %{} = receipt <- turn["reciprocalSuccession"] do
      grant =
        Map.merge(
          %{
            "audience" => toward,
            "origin" => offer.file["holding"],
            "reference" => reference,
            "revision" => offer.appointment["digest"]
          },
          Map.take(get_in(receiver, ["outing_frames", offer.file["holding"]]) || %{}, [
            "comparison"
          ])
        )

      OutingProjection.read(
        Map.put(offer.file, "head", String.first(offer.text)),
        receipt,
        grant,
        toward,
        face,
        yaw
      )
    else
      _ -> {:error, "No current verified File is appointed FOR this receiving Holding."}
    end
  end

  def incoming_horn(owner, scope, lanes, reference) when is_binary(reference) do
    receiver = lanes[scope]
    partner = lanes[other(scope)]
    toward = receiver["folder"]["id"]

    with true <- receiver["cabinet_consent"] == toward && is_map(partner["folder"]),
         [offer] <- offered(owner, partner, toward, "TOWARD HERE", reference),
         %{"horn" => %{"path" => [_first, _second | _] = trace}} <- offer.gauge["A"],
         course <- TraversalingPurchase.course(partner["cardMotor"]),
         %{"plane" => plane, "precedingPlane" => departure} = turn <-
           Enum.find(course["turns"], &(&1["index"] == offer.file["turn"])),
         %{"ytTowardYt" => sender_tail} <- CollarRegistration.acquired(course["turns"], turn, "A") do
      shaped = ProjectioningManifold.wedging(departure, plane["center"])
      sections = List.replace_at(shaped, -1, plane)

      {:ok,
       %{
         "file" => Map.take(offer.file, ~w(reference material holding digest turn)),
         "course" => offer.appointment["courseAddress"],
         "toward" => toward,
         "filing" => %{"origin" => offer.origin, "file" => offer.filing},
         "trace" => trace,
         "sections" => Enum.map(sections, & &1["corners"]),
         "basis" => plane["basis"],
         "senderTail" => sender_tail,
         "mouth" => offer.gauge["A"]["mouth"]
       }}
    else
      _ -> {:error, "A verified, consented incoming Horn pathway is required for TUNNELING."}
    end
  end

  def incoming_horn(_, _, _, _),
    do: {:error, "Elect an exact incoming file appointed FOR Correspondencing."}

  defp mouthing_reading(owner, scope, lanes) do
    origin = lanes[scope]
    partner = lanes[other(scope)]
    receiver = origin["folder"]["id"]

    local = offered(owner, origin, other(scope), "FROM HERE")

    local =
      if partner["cabinet_consent"] == other(scope) do
        history = HornTunneling.history(partner["cardMotor"] || %{})

        Enum.map(local, fn offer ->
          trace =
            for record <- history,
                record["source"]["file"] ==
                  Map.take(offer.file, ~w(reference material holding digest turn)),
                do: Map.take(record, ~w(turn senderRegarding))

          %{offer | traversaling: trace}
        end)
      else
        local
      end

    incoming =
      if origin["cabinet_consent"] == receiver && is_map(partner["folder"]),
        do: offered(owner, partner, receiver, "TOWARD HERE"),
        else: []

    local ++ incoming
  end

  defp offered(owner, lane, toward, direction, reference \\ nil) do
    cards = lane["cardMotor"] || %{}

    for entry <- local_entries(lane),
        is_nil(reference) || entry["reference"] == reference,
        %{"towardHolding" => ^toward} = appointment <- [
          HarborMouthing.filed_appointment(cards, entry)
        ],
        %{status: :verified, material: material, entry: file} <- [inspect_file(owner, entry)],
        FurnishingSurface.digest(material["text"]) == appointment["digest"] do
      %{
        direction: direction,
        file: file,
        text: material["text"],
        origin: material["dirt"]["from"],
        filing: material["dirt"]["toward"],
        toward: toward,
        appointment: appointment,
        gauge: HarborGauge.read(cards, appointment),
        orientation: mouthing_orientation(entry["origin"]),
        traversaling: []
      }
    end
  end

  defp mouthing_orientation(origin) do
    reciprocal = outward_chart(origin)

    %{
      "A" => %{
        reciprocal
        | "face" => "A",
          "basis" => reciprocal["nativeBasis"],
          "return" => origin
      },
      "B" => reciprocal
    }
  end

  def change(owner, scope, lanes, "preserve", reference) do
    lane = lanes[scope]

    with %{} = cards <- lane["cardMotor"],
         %{"id" => ^reference, "furnishing" => %{"via" => "constitutional:HERE"}} = piece <-
           Enum.find(cards["versions"], &(&1["id"] == reference)),
         %{} = dirt <- CardMotor.groundward_track(cards, lane["folder"], piece),
         {:ok, entry} <- preserve(owner, scope, lane, piece, dirt) do
      files = Map.put(lane["cabinet_files"] || %{}, entry["reference"], entry)
      {:ok, put_in(lanes, [scope, "cabinet_files"], files)}
    else
      _ -> {:error, "Recover the exact authored material and its signed HERE passage first."}
    end
  end

  def change(_owner, scope, lanes, "consent", _) do
    lane = lanes[scope]
    {:ok, put_in(lanes, [scope, "cabinet_consent"], lane["folder"]["id"])}
  end

  def change(owner, scope, lanes, "horn", reference) do
    receiving = other(scope)
    receiver = lanes[receiving]
    folder = receiver["folder"]
    entry = get_in(lanes, [scope, "cabinet_files", reference])

    with %{"turn" => turn, "origin" => origin} when turn > 0 <- entry,
         true <- entry["holding"] == lanes[scope]["folder"]["id"],
         true <- is_map(folder) && receiver["cabinet_consent"] == folder["id"],
         %{status: :verified} <- inspect_file(owner, entry) do
      outward =
        Map.merge(entry, %{
          "receivedAt" => folder["id"],
          "seam" => "EIGHT · OUTING AMONG WITH · private consensual Regarding",
          "receivingPoint" => CardRelationings.point(origin, "B"),
          "orientation" => outward_chart(origin),
          "return" => origin
        })

      received = Map.put(receiver["cabinet_received"] || %{}, reference, outward)

      {:ok, put_in(lanes, [receiving, "cabinet_received"], received)}
    else
      _ ->
        {:error,
         "The Horn requires the exact verified material, HERE passage and consent in the receiving Holding."}
    end
  end

  def change(_, _, _, _, _),
    do: {:error, "This cabinet affords registered material Inspectioning."}

  defp outward_chart(origin) do
    native = ProjectioningManifold.reliable()["here"]["basis"]
    receiving = CardRelationings.point(origin, "B")

    basis =
      Enum.map(native, fn axis ->
        sub(CardRelationings.point(add(origin, axis), "B"), receiving)
      end)

    %{
      "basis" => basis,
      "nativeBasis" => native,
      "face" => "B",
      "eighthPhase" => CardThreshold.source()["seam"]["eighth"],
      "return" => CardRelationings.native_point(receiving, "B")
    }
  end

  defp local_entries(lane) do
    lane
    |> Map.get("cabinet_files", %{})
    |> Map.values()
    |> Enum.filter(&(&1["holding"] == lane["folder"]["id"]))
    |> Enum.sort_by(& &1["occasion"])
  end

  defp preserve(owner, scope, lane, piece, dirt) do
    furnishing = piece["furnishing"]
    here = furnishing["reference"]

    snapshot =
      Map.merge(Map.take(piece, ~w(id text source head occasion)), %{
        "via" => furnishing["via"],
        "turn" => furnishing["turn"],
        "anchor" => get_in(furnishing, ["extension", "anchor"]),
        "origin" => here,
        "rooming" => piece["rooming"],
        "dirt" => dirt,
        "tail" => furnishing["tail"]
      })

    snapshot = if piece["sheet"], do: Map.put(snapshot, "sheet", piece["sheet"]), else: snapshot

    snapshot =
      Map.merge(
        snapshot,
        Map.take(piece, ~w(ordinaryTable ordinaryPlane writingReference appointedImage))
      )

    authored = AuthoredOrigin.for_material(lane["cardMotor"], piece["id"])
    snapshot = if authored, do: Map.put(snapshot, "authoredOrigin", authored), else: snapshot
    contents = Jason.encode!(snapshot)
    digest = digest(contents)
    folder = digest(Enum.join([owner, scope, lane["folder"]["id"]], "/"))

    existing = Enum.find(local_entries(lane), &(&1["digest"] == digest))

    with {:ok, path} <- address(folder, digest),
         :ok <- store(path, contents) do
      entry = %{
        "reference" => Ecto.UUID.generate(),
        "material" => piece["id"],
        "holding" => lane["folder"]["id"],
        "scope" => scope,
        "folder" => folder,
        "digest" => digest,
        "occasion" => piece["occasion"],
        "turn" => furnishing["turn"],
        "origin" => here
      }

      {:ok, existing || if(authored, do: Map.put(entry, "authoredOrigin", authored), else: entry)}
    end
  end

  def store_pocketing(owner, scope, holding, text, receipt) do
    bytes = Jason.encode!(%{"receipt" => receipt, "text" => text})
    file_digest = digest(bytes)
    directory = digest(Enum.join([owner, scope, holding], "/"))

    with {:ok, path} <- address(directory, file_digest),
         :ok <- store(path, bytes) do
      {:ok, file_digest}
    else
      _ -> {:error, "The verified Cabinet could not preserve this inaugural File File."}
    end
  end

  def read_pocketing(owner, %{"receipt" => receipt, "digest" => file_digest, "lineage" => lineage}) do
    directory = digest(Enum.join([owner, lineage["scope"], lineage["holding"]], "/"))

    with true <- enabled?(),
         {:ok, path} <- path(directory, file_digest),
         :ok <- private_directory(Path.dirname(path)),
         {:ok, bytes} <- checked_bytes(path),
         true <- digest(bytes) == file_digest,
         {:ok, %{"receipt" => ^receipt, "text" => text}} when is_binary(text) <-
           Jason.decode(bytes) do
      {:ok, text}
    else
      _ -> {:error, :resource}
    end
  end

  defp inspect_file(owner, entry) do
    folder = digest(Enum.join([owner, entry["scope"], entry["holding"]], "/"))

    public =
      Map.take(
        entry,
        ~w(reference material holding digest occasion turn receivedAt seam receivingPoint orientation return authoredOrigin)
      )

    public = Map.merge(public, %{"file" => entry["digest"] <> ".json", "directory" => folder})

    with true <- folder == entry["folder"],
         true <- enabled?(),
         {:ok, path} <- path(folder, entry["digest"]),
         :ok <- private_directory(Path.dirname(path)),
         {:ok, contents} <- checked_bytes(path),
         true <- digest(contents) == entry["digest"],
         {:ok, data} <- Jason.decode(contents),
         true <- data["authoredOrigin"] == entry["authoredOrigin"] do
      %{entry: public, status: :verified, material: data}
    else
      _ -> %{entry: public, status: :unavailable, material: nil}
    end
  end

  defp address(folder, digest) do
    with true <- enabled?(),
         {:ok, path} <- path(folder, digest),
         :ok <- ensure_directory(Path.dirname(path)) do
      {:ok, path}
    else
      _ -> {:error, :storage}
    end
  end

  defp path(folder, digest) do
    if Enum.all?([folder, digest], &Regex.match?(~r/\A[0-9a-f]{64}\z/, &1)) do
      root = System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT")
      {:ok, Path.join([root, folder, digest <> ".json"])}
    else
      {:error, :storage}
    end
  end

  defp ensure_directory(path) do
    case File.mkdir(path) do
      :ok -> File.chmod(path, 0o700)
      {:error, :eexist} -> private_directory(path)
      error -> error
    end
  end

  defp private_directory(path) do
    with {:ok, %{type: :directory, mode: mode}} <- File.lstat(path),
         true <- band(mode, 0o077) == 0 do
      :ok
    else
      _ -> {:error, :storage}
    end
  end

  defp checked_bytes(path) do
    with {:ok, %{type: :regular, size: size, mode: mode}} <- File.lstat(path),
         true <- size <= @maximum_bytes && band(mode, 0o077) == 0 do
      File.read(path)
    else
      {:error, :enoent} -> {:error, :enoent}
      _ -> {:error, :storage}
    end
  end

  defp store(path, contents) do
    case checked_bytes(path) do
      {:ok, ^contents} -> :ok
      {:error, :enoent} -> write_new(path, contents)
      _ -> {:error, :integrity}
    end
  end

  defp write_new(path, contents) when byte_size(contents) <= @maximum_bytes do
    temporary = path <> "." <> Ecto.UUID.generate()

    with :ok <- File.write(temporary, contents, [:exclusive, :binary, :sync]) do
      try do
        with :ok <- File.chmod(temporary, 0o600) do
          case File.ln(temporary, path) do
            {:error, :eexist} ->
              if checked_bytes(path) == {:ok, contents}, do: :ok, else: {:error, :integrity}

            result ->
              result
          end
        end
      after
        File.rm(temporary)
      end
    end
  end

  defp write_new(_, _), do: {:error, :size}
  defp digest(bytes), do: :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)
  defp other("personal"), do: "work"
  defp other("work"), do: "personal"
end
