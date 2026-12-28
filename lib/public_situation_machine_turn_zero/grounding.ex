defmodule PublicSituationMachineTurnZero.Grounding do
  @moduledoc """
  Signed private session authority for Groundward appointments and the LOCKINGS.

  This context owns only Grounding Standing. Harbor arrivals cannot write the
  material row, appoint an aperture, or qualify physical passage.
  """

  import Ecto.Query

  alias PublicSituationMachineTurnZero.{PubSub, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    Undertaking,
    AtRestStorybooking,
    AtRestExtent,
    AtRestNativeIII,
    AtRestNettingSweep,
    AtRestScene,
    AtRestObservationaryNetting,
    AtRestPreparedCrossing,
    AtRestRestep,
    AtRestOpening,
    AtRestReceivingCourse,
    AuthoredPlacement,
    AtRestStationRegistration,
    AtRestPlaneRegister,
    AtRestPurchasingReferences,
    AtRestHairpin,
    AtRestHandleTrial,
    AtRestStagedAdvance,
    AtRestReceptingSquare,
    ConditionalCorrespondencing,
    DirectedHarbor,
    ReceivedHailing,
    ReSeatingThroughSix,
    CardMotor,
    FurnishingSurface,
    InauguralComingAboard,
    NinthConjoint,
    RoomingFashion,
    RoomingLinePlacement,
    TheatreStanding,
    ZeroethIssuing
  }

  alias __MODULE__.{
    AuthoredOrigin,
    Cabinet,
    Continuity,
    DevelopedCourse,
    FourAReturn,
    HarborLesson,
    Operation,
    Pocketing,
    Resources,
    SeventeenthReference,
    SixteenthApproach,
    Standing,
    CoStewardingProfile
  }

  def enabled?, do: NinthConjoint.enabled?()

  def read(owner) do
    with {:ok, id} <- owner_id(owner) do
      case Repo.get(Standing, id, log: false) do
        nil -> {:ok, Operation.readback(Operation.initial(), 0)}
        row -> {:ok, Operation.readback(row.standing, row.revision)}
      end
    end
  end

  @doc false
  def locative_owner_scope(owner) do
    with {:ok, id} <- owner_id(owner),
         %Standing{standing: %{"scope" => scope}} when is_binary(scope) <-
           Repo.get(Standing, id, log: false) do
      {:ok, FurnishingSurface.digest(id <> ":" <> scope)}
    else
      _ -> {:error, "Recover the current signed Groundward Holding first."}
    end
  end

  def diorama_standing(owner) do
    case read(owner) do
      {:ok, standing} ->
        %{folder: standing["folder"], cards: standing["cardMotor"] || CardMotor.initial()}

      _ ->
        %{folder: nil, cards: CardMotor.initial()}
    end
  end

  def open_personal(owner, role) do
    case read(owner) do
      {:ok, %{"folder" => %{} = folder}} ->
        {:ok, folder}

      {:ok, %{"revision" => revision}} when role == :ft ->
        result =
          command(owner, role, %{
            "expected" => revision,
            "action" => "ground",
            "scope" => "personal"
          })

        with true <- match?({:ok, _}, result) || result == {:error, :stale},
             %{folder: %{} = folder} <- diorama_standing(owner) do
          {:ok, folder}
        else
          _ -> {:error, :arrival}
        end

      _ ->
        {:error, :arrival}
    end
  end

  def cabinet(owner, role) when role in [:ft, :tf] do
    with true <- Cabinet.enabled?(),
         {:ok, id} <- owner_id(owner),
         %Standing{standing: %{"scope" => scope, "lanes" => lanes}} <-
           Repo.get(Standing, id, log: false),
         %{"folder" => %{}} <- lanes[scope] do
      {:ok, Cabinet.reading(id, scope, lanes)}
    else
      _ -> {:error, :cabinet_unavailable}
    end
  end

  def ordinary_resources(owner, root, path, selected, turn, opts \\ []) do
    with {:ok, id} <- owner_id(owner),
         %Standing{} = row <- Repo.get(Standing, id, log: false),
         {:ok, scope, lane} <- filing_lane(row, root),
         true <-
           resource_standing?(Operation.readback(row.standing, row.revision), opts[:standing]),
         {:ok, %{} = folder} <- resource_path(scope, lane, root, path),
         {:ok, descriptor} <- resource_selection(id, scope, lane, folder, selected, turn, opts) do
      {:ok, folder, descriptor}
    else
      _ -> {:error, :resource}
    end
  end

  @doc "Register the current authenticated Groundward Folder and its exact File occurrences."
  def groundward_registration(entrance, holding, expected, regarded \\ nil)

  def groundward_registration(entrance, holding, [_, _, _] = expected, regarded) do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, scope, lane} <- filing_lane(row, holding) do
      cards = lane["cardMotor"] || CardMotor.initial()
      root = registration_root(owner, scope, lane, cards, row.revision)
      draft = FurnishingSurface.read(cards)
      authored = AuthoredOrigin.read(cards)["record"]

      Map.put(root, :files, %{
        comparison: registered_file(root, lane, regarded, "regarded", owner),
        prepared: registered_file(root, lane, draft["draftSource"], "authored PRETEND", owner),
        acquired: registered_acquired_file(root, lane, authored, owner)
      })
    else
      _ -> nil
    end
  end

  def groundward_registration(_, _, _, _), do: nil

  @doc "Read the appointed PRETEND Netting for the current exact owner, File and TERM/TURN."
  def netting_receipt(entrance, holding, expected, reference) do
    with %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         {:ok, _, lane, _, identity} <- netting_context(row, owner, holding, expected, reference),
         %{"identity" => ^identity} = receipt <-
           get_in(lane, ["observationaryNetting", to_string(identity["turn"])]) do
      receipt
    else
      _ -> nil
    end
  end

  @doc "Revalidate a live same-election affine interval and file its once-only locative receipt."
  def meet_netting(entrance, holding, expected, lock, %{id: "crossing"} = held, prior, current)
      when is_number(prior) and is_number(current) and prior >= 0 and current <= 1 and
             prior < current do
    with %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %{netting_owner: ^owner} <- lock do
      Repo.transaction(fn ->
        with %Standing{} = row <- locked(owner),
             %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
             {:ok, scope, lane, root, identity} <-
               netting_context(row, owner, holding, expected, held.reference),
             cards <- lane["cardMotor"],
             restep <- AtRestRestep.read(cards, holding, lock, expected),
             %{token: token} when is_binary(token) <- restep,
             crossing <-
               Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing")),
             ^held <- AtRestObservationaryNetting.reference(crossing, "crossing"),
             preview <-
               AtRestObservationaryNetting.preview(cards, restep, held, "A", "center", 0),
             %{sweep: %{travel: travel} = sweep} = registration <-
               AtRestObservationaryNetting.registration(preview, root, restep),
             %{meeting: true} <-
               AtRestNettingSweep.sample(sweep, prior * travel, current * travel) do
          store_netting(row, scope, lane, root, identity, registration, current * travel)
        else
          _ -> Repo.rollback(:unqualified_netting)
        end
      end)
    else
      _ -> {:error, :unqualified_netting}
    end
  end

  def meet_netting(_, _, _, _, _, _, _), do: {:error, :unqualified_netting}

  defp netting_context(row, owner, holding, [_, _, _] = expected, reference) do
    with true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, scope, %{"cardMotor" => cards} = lane} <- filing_lane(row, holding),
         %{"draftSource" => draft, "text" => text} = surface <- FurnishingSurface.read(cards),
         root <- registration_root(owner, scope, lane, cards, row.revision),
         %{status: "registered", file: file} = prepared <-
           registered_file(root, lane, draft, "authored PRETEND", owner) do
      identity = %{
        "crossing" => reference,
        "folder" => root.folder,
        "file" => file,
        "term" => FurnishingSurface.digest(text),
        "turn" => root.turn
      }

      root = Map.merge(root, %{files: %{prepared: prepared}, authored_e: exact_draft_e(surface)})
      {:ok, scope, lane, root, identity}
    end
  end

  defp exact_draft_e(%{
         "text" => "E",
         "draftSource" => source,
         "authoredMarks" => %{"source" => source, "marks" => [%{"mark" => "E"} = mark]}
       }) do
    Map.take(mark, ~w(identity address mark))
  end

  defp exact_draft_e(_), do: nil

  defp store_netting(row, scope, lane, root, identity, registration, displacement) do
    %{elected_cross: elected, sweep: sweep, crossing: crossing} = registration
    pointing = registration.pointing
    native = AtRestNettingSweep.receipt_geometry(sweep, displacement, "A")
    prepared_four = AtRestPreparedCrossing.registration(elected.corners)

    selection =
      json_map(%{
        source: crossing.source,
        reference: crossing.reference,
        pocket: elected.pocket,
        address: elected.address,
        road: elected.road,
        pointing: pointing,
        # The directed face comparison is recomputable readback. Preserve the
        # persisted selection identity across versions and ordinary replay.
        centered: Map.replace(registration.centered, :opposite_face_correspondence, nil)
      })

    receipts = lane["observationaryNetting"] || %{}
    key = to_string(identity["turn"])

    case receipts[key] do
      %{"identity" => ^identity, "selection" => ^selection} = receipt ->
        if is_map(prepared_four) and is_nil(receipt["prepared_four"]) do
          augmented = Map.put(receipt, "prepared_four", json_map(prepared_four))
          save_netting_receipt(row, scope, receipts, key, augmented)
          {augmented, false}
        else
          {receipt, false}
        end

      nil ->
        receipt =
          %{
            identity: identity,
            reference: DirectedHarbor.seal({:appointed_netting, identity}),
            phase: "locative PRETEND",
            lock: elected.reference,
            originating_occurrence: root.occurrence,
            standing_landinging: root.locative,
            selection: selection,
            prepared_four: prepared_four,
            authored_e: root.authored_e,
            file: elected.file,
            pocket: elected.pocket,
            address: elected.address,
            native: native,
            moved_pointing:
              AtRestNettingSweep.pointing(native.framing, pointing.from, pointing.toward)
          }
          |> json_map()

        save_netting_receipt(row, scope, receipts, key, receipt)
        {receipt, true}

      _ ->
        Repo.rollback(:different_netting_already_registered)
    end
  end

  defp json_map(map), do: map |> Jason.encode!() |> Jason.decode!()

  defp save_netting_receipt(row, scope, receipts, key, receipt) do
    standing =
      put_in(
        row.standing,
        ["lanes", scope, "observationaryNetting"],
        Map.put(receipts, key, receipt)
      )

    save(row, row.id, standing, row.revision, DateTime.utc_now())
  end

  defp registration_root(owner, scope, lane, cards, revision) do
    holding = lane["folder"]["id"]
    owner_scope = FurnishingSurface.digest(owner <> ":" <> scope)
    turn = TheatreStanding.current_turn(cards)
    receipt = turn && turn["reciprocalSuccession"]

    %{
      owner_scope: owner_scope,
      scope: scope,
      holding: holding,
      folder: DirectedHarbor.seal({:grounding_folder, owner_scope, holding}),
      occurrence:
        DirectedHarbor.seal(
          {:groundward, owner_scope, holding, revision, cards["sequence"], turn}
        ),
      phase: if(turn, do: "acquired", else: InauguralComingAboard.phase(cards)),
      locative: AtRestNativeIII.locative_receipts(cards).first |> registration_receipt(),
      turn: (turn && turn["index"]) || 0,
      term: receipt && receipt["revision"],
      predecessor: receipt && Map.take(receipt["predecessor"] || %{}, ~w(turn revision)),
      material: receipt && DirectedHarbor.seal({owner_scope, receipt["material"]})
    }
  end

  defp registration_receipt(nil), do: nil
  defp registration_receipt(receipt), do: Map.take(receipt, [:door, :pocket, :address, :sequence])

  defp registered_acquired_file(
         %{owner_scope: owner_scope, holding: holding, term: term, turn: turn} = root,
         lane,
         %{
           "kind" => "groundward-file",
           "ownerScope" => owner_scope,
           "holding" => holding,
           "descriptor" => descriptor,
           "folderPath" => path,
           "authoredRevision" => term,
           "acquisition" => %{"turn" => turn}
         },
         owner
       )
       when turn > 0 do
    registered_file(root, lane, %{"descriptor" => descriptor, "path" => path}, "acquired", owner)
  end

  defp registered_acquired_file(_, _, %{"kind" => "groundward-file"}, _) do
    %{
      status: "held",
      phase: "acquired",
      reason: "Recover the acquired File from the same Groundward Holding and TERM/TURN."
    }
  end

  defp registered_acquired_file(_, _, _, _), do: nil

  defp registered_file(
         root,
         lane,
         %{"descriptor" => %{"id" => id} = descriptor, "path" => path},
         phase,
         owner
       ) do
    with {:ok, parent} <- resource_path(root.scope, lane, root.holding, path, :descend),
         {:ok, ^descriptor} <-
           resource_selection(
             owner,
             root.scope,
             lane,
             parent,
             id,
             file_turn(root.turn, phase),
             []
           ),
         {:ok, ancestry} <- Pocketing.registered_ancestry(lane, root, path) do
      %{
        status: "registered",
        phase: phase,
        folder: DirectedHarbor.seal({:folder_file, root.folder, path}),
        file: DirectedHarbor.seal({:file_file, root.folder, path, descriptor}),
        revision: descriptor["revision"],
        ancestry: ancestry
      }
    else
      _ ->
        %{
          status: "held",
          phase: phase,
          reason: "Recover the exact authorized File revision and parent ancestry."
        }
    end
  end

  defp registered_file(_, _, _, _, _), do: nil

  defp file_turn(turn, "acquired"), do: turn - 1
  defp file_turn(turn, _), do: turn

  @doc "Read the ordinary issuing occurrence under the current authenticated Profile."
  def zeroeth_issuing(owner, holding, cards, expected) do
    with %CoStewardingProfile{owner_id: id} <- CoStewardingProfile.active(owner),
         %Standing{} = row <- Repo.get(Standing, id, log: false),
         {:ok, scope, %{"cardMotor" => ^cards} = lane} <- filing_lane(row, holding),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected) do
      owner_scope = FurnishingSurface.digest(id <> ":" <> scope)

      ZeroethIssuing.read(cards, holding, owner_scope, fn path, file, turn ->
        with {:ok, folder} <- resource_path(scope, lane, holding, path, :descend),
             do: resource_selection(id, scope, lane, folder, file["id"], turn, [])
      end)
    else
      _ -> %{}
    end
  end

  @doc "Read the current Profile's stock-independent NINTH opening and saved TWO."
  def here_engaging(entrance, holding, [_, _, _] = expected, chart) do
    with %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, _, _, frame, saved, cards} = room <- rooming_state(row, owner, holding),
         true <- is_nil(saved["election"]) and is_nil(cards["piece"]),
         %{kind: "saved"} = source <- harbor_source(owner, room, %{"kind" => "saved"}) do
      receiving_opening(source, frame, saved, cards, chart)
    else
      _ -> nil
    end
  end

  def here_engaging(_, _, _, _), do: nil

  defp receiving_opening(source, frame, saved, cards, chart) do
    file = get_in(saved, ~w(two authored descriptor))
    source = %{source | file: Map.take(file, ~w(id source revision))}
    AtRestOpening.read(source, frame, cards, saved["revision"], chart)
  end

  def rooming_fashion(owner, holding, appearance, expected) do
    with {:ok, id} <- owner_id(owner),
         %Standing{} = row <- Repo.get(Standing, id, log: false),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, _, _, frame, saved, cards} <- rooming_state(row, id, holding) do
      rooming_read(appearance, frame, saved, cards)
    else
      {:error, reason} when is_binary(reason) -> {:error, reason}
      _ -> {:error, "Recover the signed ROOMING Framing and its exact Holding."}
    end
  end

  def rooming_operation(owner, :ft, holding, expected, params) when is_map(params) do
    with {:ok, id} <- owner_id(owner) do
      result =
        Repo.transaction(fn ->
          with %Standing{} = row <- locked(id),
               {:ok, scope, lane, frame, saved, cards} <- rooming_state(row, id, holding) do
            record_rooming(row, id, scope, lane, frame, saved, cards, expected, params)
          else
            {:error, reason} when is_binary(reason) -> Repo.rollback(reason)
            _ -> Repo.rollback("Recover the authorized ROOMING Framing and Holding.")
          end
        end)

      case result do
        {:ok, {:updated, readback}} ->
          notify(id)
          {:ok, readback}

        {:ok, {:unchanged, readback}} ->
          {:ok, readback}

        error ->
          error
      end
    end
  end

  def rooming_operation(_, _, _, _, _), do: {:error, :unauthorized}

  @doc "Read or elect an own Line placement under the existing RoomingFashion row lock."
  def rooming_line_placement(entrance, holding, [_, _, _] = expected, params)
      when is_map(params) do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: id} <- CoStewardingProfile.active(entrance) do
      Repo.transaction(fn ->
        row =
          if params["election"] in ~w(durable-read durable-inquire grocery-own-read grocery-preview),
            do: Repo.get(Standing, id, log: false),
            else: locked(id)

        with %Standing{} <- row,
             %CoStewardingProfile{owner_id: ^id} <- CoStewardingProfile.active(entrance),
             true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
             {:ok, scope, lane, frame, saved, cards} <- rooming_state(row, id, holding),
             root <-
               id
               |> registration_root(scope, lane, cards, row.revision)
               |> Map.put(:file_selection_revision, lane["lineFileRevision"] || 0),
             file <- rooming_line_file(root, lane, cards, id),
             {:ok, source} <- RoomingLinePlacement.source(frame, cards, root, file, params),
             {:ok, next, readback} <- RoomingLinePlacement.apply(source, saved, params) do
          if next != saved do
            roomings = Map.put(lane["roomingFashion"] || %{}, frame["identity"], next)
            standing = put_in(row.standing, ["lanes", scope, "roomingFashion"], roomings)
            _ = save(row, id, standing, row.revision, DateTime.utc_now())
          end

          readback
        else
          {:error, reason} when is_atom(reason) -> Repo.rollback(reason)
          _ -> Repo.rollback(:line_source_held)
        end
      end)
    else
      _ -> {:error, :line_source_held}
    end
  end

  def rooming_line_placement(_, _, _, _), do: {:error, :line_source_held}

  defp rooming_line_file(root, lane, cards, id) do
    if root.turn == 0 do
      draft = FurnishingSurface.read(cards)

      case registered_file(root, lane, draft["draftSource"], "authored PRETEND", id) do
        %{status: "registered"} = file -> Map.put(file, :own_authored_text, draft["text"])
        held -> held
      end
    else
      registered_acquired_file(root, lane, AuthoredOrigin.read(cards)["record"], id)
    end
  end

  @doc "The authenticated custodian appoints an existing profile for draft-only work in this exact ROOMING."
  def appoint_rooming_agent(entrance, holding, frame_id, agent_name)
      when is_binary(agent_name) and byte_size(agent_name) <= 64 do
    with %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %CoStewardingProfile{owner_id: agent} when agent != owner <-
           Repo.get_by(CoStewardingProfile, [name: String.downcase(String.trim(agent_name))],
             log: false
           ) do
      rooming_agent_change(owner, holding, frame_id, fn saved ->
        with %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance) do
          grant = %{
            "receipt" => Base.url_encode64(:crypto.strong_rand_bytes(24), padding: false),
            "custodian" => owner,
            "author" => agent,
            "rooming" => frame_id,
            "draftOnly" => true
          }

          grants = Map.put(saved["agentGrants"] || %{}, agent, grant)
          {:ok, Map.put(saved, "agentGrants", grants), grant}
        else
          _ -> {:error, :unauthorized}
        end
      end)
    else
      _ -> {:error, :unauthorized}
    end
  end

  def appoint_rooming_agent(_, _, _, _), do: {:error, :unauthorized}

  @doc "Save exact agent-authored Framing under the Human's current, explicitly appointed ROOMING."
  def rooming_agent_draft(entrance, custodian, holding, frame_id, %{
        "grant" => receipt,
        "expected" => revision,
        "text" => text
      })
      when is_binary(receipt) and is_integer(revision) and is_binary(text) and
             byte_size(text) <= 4096 do
    with %CoStewardingProfile{owner_id: agent} <- CoStewardingProfile.active(entrance) do
      rooming_agent_change(custodian, holding, frame_id, fn saved ->
        with %CoStewardingProfile{owner_id: ^agent} <- CoStewardingProfile.active(entrance),
             %{"receipt" => ^receipt, "draftOnly" => true} = grant <-
               get_in(saved, ["agentGrants", agent]) do
          draft = get_in(saved, ["agentDrafts", agent])

          cond do
            draft && draft["grant"] == receipt && draft["revision"] == revision + 1 &&
                draft["text"] == text ->
              {:ok, saved, draft}

            revision == ((draft && draft["revision"]) || 0) && String.trim(text) != "" ->
              authored = %{
                "author" => grant["author"],
                "custodian" => grant["custodian"],
                "rooming" => grant["rooming"],
                "grant" => receipt,
                "revision" => revision + 1,
                "text" => text,
                "digest" => FurnishingSurface.digest(text)
              }

              drafts = Map.put(saved["agentDrafts"] || %{}, agent, authored)
              {:ok, Map.put(saved, "agentDrafts", drafts), authored}

            true ->
              {:error, :stale_agent_draft}
          end
        else
          _ -> {:error, :unauthorized}
        end
      end)
    else
      _ -> {:error, :unauthorized}
    end
  end

  def rooming_agent_draft(_, _, _, _, _), do: {:error, :unauthorized}

  @doc "Read an authorized local observation without changing the current signed Standing."
  def harbor_observation(
        entrance,
        holding,
        [_scope, _revision, _sequence] = expected,
        reference,
        face
      )
      when face in ["A", "B"] and
             (is_nil(reference) or (is_binary(reference) and byte_size(reference) <= 64)) do
    with true <- enabled?() and Cabinet.enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, _, lane, frame, _, _} <- rooming_state(row, owner, holding) do
      Cabinet.harbor_observation(owner, lane, frame, reference, face)
    else
      _ -> {:error, "Recover the current signed ROOMING and its authorized Harbor File."}
    end
  end

  def harbor_observation(_, _, _, _, _),
    do: {:error, "Elect the current signed ROOMING and a registered Harbor chart."}

  @doc "Read the current saved File-backed undertaking and its authorized source addresses."
  def continuing_undertaking(entrance, holding, expected, command \\ nil) do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance) do
      if is_nil(command) do
        read_undertaking(
          Repo.get(Standing, owner, log: false),
          owner,
          entrance,
          holding,
          expected,
          nil
        )
      else
        Repo.transaction(fn ->
          case read_undertaking(locked(owner), owner, entrance, holding, expected, command) do
            {:ok, course} -> course
            {:error, reason} -> Repo.rollback(reason)
          end
        end)
      end
    else
      _ ->
        {:error,
         "Recover the authenticated ROOMING and save its exact File-backed String at locality TWO."}
    end
  end

  defp read_undertaking(row, owner, entrance, holding, expected, command) do
    with %Standing{} <- row,
         %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, scope, lane, frame, saved, cards} <- rooming_state(row, owner, holding),
         {:ok, draft, descriptor, folder} <-
           pathway_source(owner, scope, lane, frame, saved, cards, false),
         {:ok, folders, stopping} <- undertaking_folders(scope, lane, folder, holding) do
      source =
        DirectedHarbor.seal(
          {owner, scope, holding, frame["identity"], frame["antecedent"], saved["twoOccurrence"],
           draft["id"], draft["digest"], descriptor, folder}
        )

      with {:ok, next} <- Undertaking.elect(draft["text"], source, saved, command) do
        if next != saved, do: store_pathway_room(row, scope, lane, frame, next)

        steps = [
          %{
            operation: "Recovering",
            id: draft["id"],
            revision: draft["digest"],
            result: "Saved locality TWO String",
            text: draft["text"],
            file: Map.take(descriptor, ~w(id revision)),
            next: Undertaking.read(draft["text"], source, next["undertakingNext"]),
            guard: Undertaking.guard(source, next)
          },
          %{
            operation: "Correspondencing",
            id: descriptor["id"],
            revision: descriptor["revision"],
            result: descriptor["label"],
            source: descriptor["source"]
          }
          | folders
        ]

        {:ok,
         %{
           frame: frame["identity"],
           scope: scope,
           turn: frame["antecedent"]["turn"],
           holding: holding,
           standing: expected,
           stopping: stopping,
           steps: steps
         }}
      end
    else
      _ ->
        {:error,
         "Recover the authenticated ROOMING and save its exact File-backed String at locality TWO."}
    end
  end

  defp undertaking_folders(scope, lane, folder, holding) do
    walk_undertaking_folders(scope, lane, folder, holding, MapSet.new(), [])
  end

  defp walk_undertaking_folders(scope, lane, %{"id" => id} = folder, holding, visited, steps) do
    source = Map.take(folder, ~w(id label parent scope kind))
    revision = FurnishingSurface.digest(Jason.encode!(source))
    address = {id, revision}

    cond do
      MapSet.member?(visited, address) ->
        {:ok, Enum.reverse(steps), "A Folder address and revision were already visited."}

      length(steps) == 4 ->
        {:ok, Enum.reverse(steps), "The authorized Folder address bound was reached."}

      true ->
        next = [
          %{
            operation: "Recursioning",
            id: id,
            revision: revision,
            result: folder["label"],
            source: folder["parent"]
          }
          | steps
        ]

        if id == holding do
          {:ok, Enum.reverse(next), "Reached the current Groundward Holding."}
        else
          walk_undertaking_folders(
            scope,
            lane,
            Pocketing.folder(scope, lane, folder["parent"]),
            holding,
            MapSet.put(visited, address),
            next
          )
        end
    end
  end

  defp walk_undertaking_folders(_, _, _, _, _, steps),
    do: {:ok, Enum.reverse(steps), "The next Folder address is unavailable in this Holding."}

  @pathway_age 3600
  @harbor_salt "TWO particular for private Observationing Harbor Regard"

  # A separate purpose within the existing ROOMING exchange. Only these
  # references and the selected range persist beside the original records.
  def harbor_exchange(
        entrance,
        holding,
        [_scope, _revision, _sequence] = expected,
        action,
        %{"purpose" => "harbor-regard"} = request
      ) do
    with true <- enabled?() and Cabinet.enabled?(),
         %CoStewardingProfile{owner_id: caller} <- CoStewardingProfile.active(entrance) do
      case action do
        key when key in ~w(own inquire fashion end) ->
          Repo.transaction(fn ->
            with %Standing{} = row <- locked(caller),
                 %CoStewardingProfile{owner_id: ^caller} <- CoStewardingProfile.active(entrance),
                 {:ok, scope, lane, frame, saved, cards} = room <-
                   rooming_state(row, caller, holding),
                 true <-
                   resource_standing?(Operation.readback(row.standing, row.revision), expected),
                 face when face in ~w(A B) <- request["chart"],
                 %{} = source <- harbor_source(caller, room, request),
                 {:ok, result} <- harbor_selection(key, source, saved, request) do
              case result do
                {:inquire, selection} ->
                  %{proposed: DirectedHarbor.metadata(source, selection), guard: selection}

                next ->
                  if next != saved, do: store_pathway_room(row, scope, lane, frame, next)

                  %{
                    harbor: DirectedHarbor.read(source, frame, cards, next, face),
                    withdrawn_selection: key == "end"
                  }
              end
            else
              _ -> Repo.rollback(:unauthorized_pathway)
            end
          end)

        key when key in ~w(prepare hail) ->
          prepare_harbor(entrance, caller, holding, expected, key, request)

        key when key in ~w(metadata respond withdraw outcome stage-center) ->
          consult_harbor(entrance, caller, holding, expected, key, request)

        _ ->
          {:error, :unauthorized_pathway}
      end
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def harbor_exchange(_, _, _, _, _), do: {:error, :unauthorized_pathway}

  @doc "Revalidate an already staged CENTER without recording the study again."
  def harbor_center_read(entrance, holding, expected, request, action \\ "read-center")

  def harbor_center_read(
        entrance,
        holding,
        [_, _, _] = expected,
        %{"purpose" => "harbor-regard"} = request,
        action
      )
      when action in ~w(read-center elect-five read-five save-handle-choice lesson-read lesson-act) do
    with true <- enabled?() and Cabinet.enabled?(),
         %CoStewardingProfile{owner_id: caller} <- CoStewardingProfile.active(entrance) do
      consult_harbor(entrance, caller, holding, expected, action, request)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def harbor_center_read(_, _, _, _, _), do: {:error, :unauthorized_pathway}

  defp harbor_source(owner, {:ok, scope, lane, frame, saved, cards}, %{"kind" => kind})
       when kind in ["saved", "acquired"] do
    acquired = kind == "acquired"

    with {:ok, draft, _, _} <- pathway_source(owner, scope, lane, frame, saved, cards, acquired),
         true <- acquired or is_map(saved["one"]) do
      source =
        DirectedHarbor.source(
          frame,
          kind,
          draft,
          if(acquired, do: TheatreStanding.current_turn(cards))
        )

      # Do not revive an old selection or Hailing if a replaced saved TWO
      # later has identical content. Existing unsuperseded grants keep their IDs.
      case {kind, source, saved["twoOccurrence"]} do
        {"saved", %{id: id}, occurrence} when is_integer(occurrence) ->
          %{source | id: DirectedHarbor.seal({id, occurrence})}

        _ ->
          source
      end
    end
  end

  defp harbor_source(owner, {:ok, _, lane, frame, _, cards}, %{
         "kind" => "filed",
         "reference" => ref
       })
       when is_binary(ref) and byte_size(ref) in 1..64 do
    with {:ok, %{reading: r}} <- Cabinet.harbor_observation(owner, lane, frame, ref, "A"),
         %{} = turn <-
           Enum.find(cards["traversaling_purchase"]["turns"], &(&1["index"] == r["observedTurn"])),
         %{"marks" => marks, "source" => file, "revision" => revision} <-
           turn["reciprocalSuccession"]["authoredMarks"],
         true <- revision == r["term"] and is_list(marks) do
      draft = %{
        "id" => ref,
        "text" => Enum.map_join(marks, & &1["mark"]),
        "digest" => revision,
        "authored" => file
      }

      DirectedHarbor.source(
        frame,
        "filed",
        draft,
        turn,
        {ref, r["occasion"], r["file"]["digest"]}
      )
    end
  end

  defp harbor_source(_, _, _), do: nil

  defp harbor_selection("own", _, saved, _), do: {:ok, saved}

  defp harbor_selection(action, source, saved, request) do
    # Compare and replace only the exact private particular shown to this Human.
    if request["binding"] == source.id and Map.has_key?(request, "occasion") and
         request["occasion"] == get_in(saved, ["harborLooking", source.id, "occasion"]) do
      case action do
        "inquire" ->
          with %{} = selection <- DirectedHarbor.fashion(source, request) do
            {:ok, {:inquire, selection}}
          end

        "fashion" ->
          with %{} = selection <- DirectedHarbor.fashion(source, request),
               true <- request["guard"] == selection do
            {:ok,
             Map.put(
               saved,
               "harborLooking",
               Map.put(
                 saved["harborLooking"] || %{},
                 source.id,
                 Map.put(selection, "occasion", Ecto.UUID.generate())
               )
             )}
          end

        "end" ->
          if DirectedHarbor.current(source, saved),
            do: {:ok, update_in(saved, ["harborLooking"], &Map.delete(&1, source.id))}
      end
    end
  end

  # Preview the caller's disclosure even when the typed destination is
  # unavailable. Only the server holds the resolved scope until confirmation.
  defp prepare_harbor(entrance, owner, holding, expected, action, %{"pupil" => name} = request)
       when is_binary(name) and byte_size(name) in 1..40 do
    profile = pathway_recipient(name, owner)
    recipient = profile && profile.owner_id

    harbor_rows(action, owner, recipient, fn origin, receiver ->
      with %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
           true <-
             resource_standing?(Operation.readback(origin.standing, origin.revision), expected),
           {:ok, scope, lane, frame, saved, cards} = room <-
             rooming_state(origin, owner, holding),
           %{} = source <- harbor_source(owner, room, request),
           %{"occasion" => occasion} = selection <- DirectedHarbor.current(source, saved),
           {:ok, section} <-
             ReceivedHailing.offer(
               Map.get(request, "includeSection", false),
               source,
               selection,
               frame,
               cards
             ),
           true <- source.id == request["binding"] and occasion == request["occasion"],
           meta <- DirectedHarbor.metadata(source, selection),
           {:ok, lesson} <- HarborLesson.offer(source, meta, section, request["lessonComparison"]) do
        prepared =
          with %Standing{} <- receiver,
               {:ok, _, _, toward, _, _} <- current_pathway_room(receiver, recipient) do
            grant = %{
              "owner" => owner,
              "recipient" => recipient,
              "from" => frame["identity"],
              "toward" => toward["identity"],
              "binding" => meta.reference,
              "section" => ReceivedHailing.binding(section),
              "kind" => source.kind,
              "reference" => if(source.kind == "filed", do: request["reference"])
            }

            grant =
              if section do
                case AuthoredPlacement.selected(source, selection, cards) do
                  %{} = original ->
                    Map.put(
                      grant,
                      "authoredPlacement",
                      AuthoredPlacement.original_reference(original)
                    )

                  nil ->
                    grant
                end
              else
                grant
              end

            grant =
              if lesson, do: Map.put(grant, "lesson", Map.take(lesson, ["revision"])), else: grant

            {grant, origin.updated_at, receiver.updated_at}
          else
            _ -> :unavailable
          end

        case {action, prepared} do
          {"prepare", _} ->
            {:ok,
             %{
               preview: meta,
               audience: name,
               guard: prepared,
               lifetime: @pathway_age,
               includesSection: not is_nil(section)
             }}

          {"hail", {grant, _, _}} ->
            if request["guard"] == prepared do
              issued =
                Map.merge(grant, %{
                  "nonce" => Ecto.UUID.generate(),
                  "issuedAt" => System.system_time(:second)
                })

              next = put_hail(saved, recipient, issued)
              store_pathway_room(origin, scope, lane, frame, next)

              {:ok,
               %{
                 invitation:
                   Phoenix.Token.encrypt(pathway_endpoint(), @harbor_salt, issued,
                     signed_at: issued["issuedAt"]
                   )
               }}
            end

          _ ->
            {:error, :unauthorized_pathway}
        end
      end
    end)
  end

  defp prepare_harbor(_, _, _, _, _, _), do: {:error, :unauthorized_pathway}

  defp harbor_rows("prepare", owner, recipient, read) do
    with %Standing{} = origin <- Repo.get(Standing, owner, log: false),
         receiver <- if(recipient, do: Repo.get(Standing, recipient, log: false)),
         {:ok, reply} <- read.(origin, receiver) do
      {:ok, reply}
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  defp harbor_rows("hail", owner, recipient, change) when is_binary(recipient),
    do: with_pathway_rows(owner, recipient, change)

  defp harbor_rows(_, _, _, _), do: {:error, :unauthorized_pathway}

  defp put_hail(saved, recipient, grant) do
    key = "harbor:" <> recipient
    offers = saved["pathwayOffers"] || %{}

    Map.put(
      saved,
      "pathwayOffers",
      if(grant, do: Map.put(offers, key, grant), else: Map.delete(offers, key))
    )
  end

  # A reference points into this sender's existing slot. It is never a
  # decrypted invitation, cannot be used by a visitor and carries no rights.
  defp consult_harbor(entrance, caller, holding, expected, action, %{"outgoing" => ref} = request)
       when action in ~w(outcome withdraw) and is_binary(ref) and map_size(request) == 2 do
    with %Standing{} = row <- Repo.get(Standing, caller, log: false),
         {:ok, _, _, frame, saved, _} <- current_pathway_room(row, caller),
         true <- holding == frame["holding"],
         %{"owner" => ^caller, "from" => from} = stored <- DirectedHarbor.outgoing(saved, ref),
         true <- from == frame["identity"],
         true <- DirectedHarbor.live?(stored, System.system_time(:millisecond), @pathway_age) do
      consult_grant(
        entrance,
        caller,
        holding,
        expected,
        action,
        request,
        Map.drop(stored, ~w(response acceptance))
      )
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  defp consult_harbor(
         entrance,
         caller,
         holding,
         expected,
         action,
         %{"invitation" => token} = request
       )
       when is_binary(token) and byte_size(token) <= 2048 and not is_map_key(request, "outgoing") do
    sender = action in ["withdraw", "outcome"]

    with {:ok, %{"owner" => owner, "recipient" => recipient} = grant} <-
           Phoenix.Token.decrypt(pathway_endpoint(), @harbor_salt, token, max_age: @pathway_age),
         true <- caller == if(sender, do: owner, else: recipient) do
      consult_grant(entrance, caller, holding, expected, action, request, grant)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  defp consult_harbor(_, _, _, _, _, _), do: {:error, :unauthorized_pathway}

  defp consult_grant(
         entrance,
         caller,
         holding,
         expected,
         action,
         request,
         %{"owner" => owner, "recipient" => recipient} = grant
       ) do
    sender = action in ["withdraw", "outcome"]

    with_pathway_rows(owner, recipient, fn origin, receiver ->
      row = if sender, do: origin, else: receiver

      with %CoStewardingProfile{owner_id: ^caller} <- CoStewardingProfile.active(entrance),
           true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
           {:ok, scope, lane, frame, saved, cards} = room <-
             current_pathway_room(origin, owner),
           true <- frame["identity"] == grant["from"],
           %{} = stored <- get_in(saved, ["pathwayOffers", "harbor:" <> recipient]),
           true <- grant == Map.drop(stored, ~w(response acceptance)),
           true <-
             not Map.has_key?(request, "outgoing") or
               DirectedHarbor.live?(stored, System.system_time(:millisecond), @pathway_age),
           {:ok, toward_scope, toward_lane, toward, toward_saved, visitor} = receiving <-
             current_pathway_room(receiver, recipient),
           true <- toward["identity"] == grant["toward"],
           true <- holding == if(sender, do: frame["holding"], else: toward["holding"]),
           %{} = source <- harbor_source(owner, room, grant),
           %{} = selection <- DirectedHarbor.current(source, saved),
           meta <- DirectedHarbor.metadata(source, selection),
           true <- meta.reference == grant["binding"] do
        case action do
          "withdraw" ->
            store_pathway_room(origin, scope, lane, frame, put_hail(saved, recipient, nil))
            {:ok, %{withdrawn: true}}

          "outcome" ->
            study = outgoing_study(stored, selection, meta, source, {frame, cards}, receiving)
            five = if study, do: outgoing_five(stored, source, meta, receiving)

            {:ok,
             %{
               outcome: stored["response"] || "unreturned",
               outgoing: DirectedHarbor.record(stored),
               metadata: meta,
               term: source.term,
               occasion: selection["occasion"],
               current: true,
               observation:
                 if(is_binary(stored["acceptance"]) and source.kind == "acquired",
                   do: %{
                     chart: "A",
                     turn: source.index,
                     flat: PublicSituationMachineTurnZero.Architecture.NinthPerch.origin()
                   }
                 ),
               shared_study: study,
               ordinary_five: five,
               hailingReceived: is_binary(stored["acceptance"]),
               elected_lesson_result:
                 if(five, do: HarborLesson.public_result(grant, toward_saved, visitor))
             }}

          incoming
          when incoming in ~w(metadata respond stage-center read-center elect-five read-five save-handle-choice lesson-read lesson-act) ->
            with true <-
                   is_nil(stored["response"]) or
                     (incoming in ["metadata", "stage-center"] and is_binary(stored["acceptance"])),
                 {:ok, section} <-
                   ReceivedHailing.offer(
                     is_binary(grant["section"]),
                     source,
                     selection,
                     frame,
                     cards
                   ),
                 true <- ReceivedHailing.binding(section) == grant["section"] do
              accepted = stored["acceptance"]
              compare? = incoming == "metadata" and is_nil(accepted)

              {registration, comparison} =
                prepare_receiving(section, receiving, grant, source, meta, compare?)

              guard = {grant["nonce"], registration && registration.id, accepted}
              reseating = get_in(registration, [:reseating, :reference])
              guard = if reseating, do: {guard, reseating}, else: guard
              receipt = verified_hailing(registration, receiving, grant, accepted)
              receipt = hailing_seam_disposition(receipt, stored["response"])

              cond do
                incoming in ~w(stage-center read-center elect-five read-five save-handle-choice lesson-read lesson-act) ->
                  with {:ok, stage} <-
                         ReSeatingThroughSix.stage(
                           receipt,
                           source,
                           frame,
                           {toward, toward_saved, visitor},
                           request
                         ),
                       binding <-
                         study_binding(
                           receipt,
                           stored,
                           source,
                           toward,
                           visitor,
                           stage.path.receipt
                         ),
                       true <-
                         incoming == "stage-center" or
                           (is_nil(stored["response"]) and toward_saved["harborStudy"] == binding) do
                    supplying = registration_root(owner, scope, lane, cards, origin.revision)

                    receiving_root =
                      registration_root(
                        recipient,
                        toward_scope,
                        toward_lane,
                        visitor,
                        receiver.revision
                      )

                    files = %{
                      acquired:
                        registered_acquired_file(
                          supplying,
                          lane,
                          AuthoredOrigin.read(cards)["record"],
                          owner
                        )
                    }

                    prepared = %{
                      prepared:
                        registered_file(
                          receiving_root,
                          toward_lane,
                          get_in(toward_saved, ["two", "authored"]),
                          "authored PRETEND",
                          recipient
                        )
                    }

                    relation =
                      AtRestPlaneRegister.directed_groundward(
                        stage,
                        Map.put(supplying, :files, files),
                        Map.put(receiving_root, :files, prepared)
                      )

                    hairpin = AtRestHairpin.read(stage, relation, toward, toward_saved, visitor)
                    interim = get_in(hairpin, [:traversaling, :interim_strings])

                    four = harbor_local_four(stage, interim, receiving, recipient)

                    stage =
                      case receiving do
                        {:ok, _, _, _, _, cards} ->
                          Map.put(
                            stage,
                            :zero_i,
                            AtRestReceivingCourse.zero_i(cards, four, stage)
                          )

                        _ ->
                          stage
                      end

                    election =
                      AtRestReceivingCourse.incoming_selection(stage, four, meta, binding)

                    advances =
                      AtRestStagedAdvance.harbor(
                        stage,
                        relation,
                        receipt,
                        get_in(toward_saved, ["two", "digest"])
                      )

                    stage = Map.put(stage, :hairpin, hairpin)

                    stage =
                      Map.put(
                        stage,
                        :station_registration,
                        AtRestStationRegistration.read(stage, relation, advances, visitor)
                      )

                    cond do
                      incoming in ~w(lesson-read lesson-act) ->
                        original =
                          source
                          |> AuthoredPlacement.selected(selection, cards)
                          |> AuthoredPlacement.reference(grant["authoredPlacement"], stage.chart)

                        stage = Map.put(stage, :authorized_original_placement, original)

                        finish_harbor_lesson(
                          incoming,
                          grant,
                          binding,
                          stage,
                          election,
                          receiving,
                          receiver,
                          request,
                          meta,
                          HarborLesson.offer(source, meta, section, is_map(grant["lesson"]))
                        )

                      incoming == "save-handle-choice" ->
                        with %{} = choice <-
                               AtRestHandleTrial.appointed_choice(
                                 visitor,
                                 stage,
                                 request["handle_choice"]
                               ) do
                          record = %{"binding" => binding, "choice" => choice}

                          if toward_saved["harborHandleChoice"] != record do
                            store_pathway_room(
                              receiver,
                              toward_scope,
                              toward_lane,
                              toward,
                              Map.put(toward_saved, "harborHandleChoice", record)
                            )
                          end

                          {:ok, %{saved: true}}
                        else
                          _ -> {:error, :unauthorized_pathway}
                        end

                      incoming in ~w(elect-five read-five) ->
                        original =
                          source
                          |> AuthoredPlacement.selected(selection, cards)
                          |> AuthoredPlacement.reference(grant["authoredPlacement"], stage.chart)

                        # This derivative enters only the elected FIVE reply. The stage,
                        # Cartridge, observation target and public source remain independent.
                        stage = Map.put(stage, :authorized_original_placement, original)

                        finish_incoming_selection(
                          incoming,
                          election,
                          stage,
                          meta,
                          receiver,
                          receiving
                        )

                      true ->
                        saved_choice =
                          case {incoming, toward_saved["harborHandleChoice"]} do
                            {"read-center", %{"binding" => ^binding, "choice" => choice}} ->
                              AtRestHandleTrial.appointed_choice(visitor, stage, choice)

                            _ ->
                              nil
                          end

                        current_study =
                          if is_nil(stored["response"]) do
                            if incoming == "stage-center" and
                                 toward_saved["harborStudy"] != binding do
                              store_pathway_room(
                                receiver,
                                toward_scope,
                                toward_lane,
                                toward,
                                Map.put(toward_saved, "harborStudy", binding)
                              )
                            end

                            DirectedHarbor.shared_study(source, meta, receipt)
                          end

                        {:ok,
                         %{
                           stage:
                             stage
                             |> Map.put(:groundward_registration, relation)
                             |> Map.put(:interim_standing, %{
                               prospective: interim,
                               four: four,
                               zero_i: stage[:zero_i],
                               ordinary_five: nil,
                               selection:
                                 AtRestReceivingCourse.incoming_status(
                                   election,
                                   get_in(toward_saved, ["harborSelections", binding["nonce"]])
                                 )
                             })
                             |> Map.put(:staged_advance, advances)
                             |> Map.put(
                               :prepared_purchasing,
                               AtRestPurchasingReferences.staged(visitor, stage)
                             ),
                           shared_study: current_study,
                           saved_choice: saved_choice
                         }}
                    end
                  else
                    _ -> {:error, :unauthorized_pathway}
                  end

                incoming == "metadata" and is_binary(accepted) and is_nil(receipt) ->
                  {:error, :unauthorized_pathway}

                incoming == "metadata" and is_binary(stored["response"]) ->
                  {:ok, %{receipt: receipt, hailingReceived: true, outcome: stored["response"]}}

                incoming == "metadata" ->
                  {:ok,
                   %{
                     metadata: meta,
                     comparison: comparison,
                     visitor: DirectedHarbor.visitor(visitor, toward),
                     order: ~w(light eye),
                     guard: guard,
                     includesSection: not is_nil(section),
                     review:
                       if(registration && !accepted, do: ReceivedHailing.preview(registration)),
                     hailingReceived: is_binary(accepted),
                     shared_study: staged_study(receipt, stored, meta, source, frame, receiving),
                     receipt: receipt
                   }}

                request["guard"] != guard ->
                  {:error, :unauthorized_pathway}

                request["answer"] == "receive-hailing" and is_map(registration) and
                    is_nil(accepted) ->
                  accept_hailing(
                    registration,
                    grant,
                    {origin, scope, lane, frame, saved},
                    receiver,
                    receiving
                  )

                request["answer"] == "returned" or
                    (request["answer"] == "declined" and is_nil(accepted)) ->
                  answer = request["answer"]
                  next = put_hail(saved, recipient, Map.put(stored, "response", answer))
                  store_pathway_room(origin, scope, lane, frame, next)
                  {:ok, %{response: answer}}

                true ->
                  {:error, :unauthorized_pathway}
              end
            end
        end
      end
    end)
    |> notify_harbor_withdrawal(recipient)
  end

  defp notify_harbor_withdrawal({:ok, %{withdrawn: true}} = result, recipient) do
    Phoenix.PubSub.broadcast(PubSub, topic(recipient), :harbor_authority_changed)
    result
  end

  defp notify_harbor_withdrawal(result, _recipient), do: result

  defp harbor_local_four(stage, interim, {:ok, _, _, frame, saved, cards} = local, recipient) do
    with true <- FurnishingSurface.read(cards)["square"] == 3,
         %{} <- interim,
         %{} = source <- harbor_source(recipient, local, %{"kind" => "saved"}),
         %{} = opening <- receiving_opening(source, frame, saved, cards, stage.chart) do
      AtRestReceivingCourse.staged_four(stage, opening, interim)
    else
      _ -> nil
    end
  end

  defp finish_incoming_selection(
         operation,
         %{"nonce" => nonce} = election,
         stage,
         meta,
         receiver,
         {:ok, scope, lane, frame, saved, cards}
       ) do
    records = saved["harborSelections"] || %{}

    case {operation, records[nonce]} do
      {"elect-five", nil} ->
        next = Map.put(saved, "harborSelections", Map.put(records, nonce, election))
        store_pathway_room(receiver, scope, lane, frame, next)
        {:ok, %{ordinary_five: AtRestReceivingCourse.incoming_read(election, stage, meta, cards)}}

      {"read-five", ^election} ->
        {:ok, %{ordinary_five: AtRestReceivingCourse.incoming_read(election, stage, meta, cards)}}

      _ ->
        {:error, :unauthorized_pathway}
    end
  end

  defp finish_incoming_selection(_, _, _, _, _, _), do: {:error, :unauthorized_pathway}

  # The supplier sees only its own current grant plus the elected receiving reference.
  defp outgoing_five(
         %{"nonce" => nonce, "acceptance" => accepted} = stored,
         source,
         meta,
         {:ok, _, _, frame, saved, cards}
       ) do
    current = saved["harborStudy"]

    with true <- is_nil(stored["response"]) and is_binary(accepted),
         %{} = current <- current,
         %{"binding" => ^current} = election <- get_in(saved, ["harborSelections", nonce]),
         true <- FurnishingSurface.read(cards)["square"] == 3,
         true <- current["sequence"] == cards["sequence"],
         true <- current["nonce"] == nonce and current["toward"] == frame["identity"],
         true <- current["accepted"] == accepted and current["source"] == source.id,
         true <- election["grant"] == meta.reference do
      %{
        receipt: election["id"],
        office: "FT · Furnishing Traversaling",
        turn: source.index,
        extent: meta.extent,
        term: source.term
      }
    else
      _ -> nil
    end
  end

  defp outgoing_five(_, _, _, _), do: nil

  # The two reads release the same elected source range after the recipient's
  # explicit stage. A read never recreates or advances that staged relation.
  defp outgoing_study(
         %{"acceptance" => accepted, "nonce" => nonce} = stored,
         selection,
         meta,
         source,
         {frame, cards},
         {:ok, _, _, _, saved, _} = receiving
       )
       when is_binary(accepted) do
    with true <- is_nil(stored["response"]),
         %{"nonce" => ^nonce} <- saved["harborStudy"],
         grant <- Map.drop(stored, ~w(response acceptance)),
         {:ok, section} <- ReceivedHailing.offer(true, source, selection, frame, cards),
         true <- ReceivedHailing.binding(section) == grant["section"],
         {registration, _} <- prepare_receiving(section, receiving, grant, source, meta, false),
         %{} = receipt <- verified_hailing(registration, receiving, grant, accepted) do
      staged_study(receipt, stored, meta, source, frame, receiving)
    else
      _ -> nil
    end
  end

  defp outgoing_study(_, _, _, _, _, _), do: nil

  defp staged_study(
         %{} = receipt,
         stored,
         meta,
         source,
         frame,
         {:ok, _, _, toward, saved, visitor}
       ) do
    with true <- is_nil(stored["response"]),
         %{"pathway" => pathway} = binding <- saved["harborStudy"],
         true <- binding == study_binding(receipt, stored, source, toward, visitor, pathway),
         %{own_two: center} <- receipt.projected_hailing.charts["A"],
         {:ok, _} <-
           ReSeatingThroughSix.stage(receipt, source, frame, {toward, saved, visitor}, %{
             "chart" => "A",
             "registration" => receipt.registration,
             "center" => center,
             "pathway_receipt" => pathway
           }) do
      DirectedHarbor.shared_study(source, meta, receipt)
    else
      _ -> nil
    end
  end

  defp staged_study(_, _, _, _, _, _), do: nil

  defp finish_harbor_lesson(
         action,
         grant,
         binding,
         stage,
         election,
         room,
         receiver,
         request,
         meta,
         lesson_read
       ) do
    {:ok, scope, lane, frame, saved, cards} = room
    selected = get_in(saved, ["harborSelections", binding["nonce"]])

    cond do
      not is_map(grant["lesson"]) ->
        {:ok,
         %{lesson_refusal: "This current offering does not include an elected lesson comparison."}}

      not match?({:ok, %{"revision" => _}}, lesson_read) or
          get_in(elem(lesson_read, 1), ["revision"]) != grant["lesson"]["revision"] ->
        {:ok,
         %{lesson_refusal: "Recover the original lesson revision and both authorized marks."}}

      not is_binary(stage.path.receipt) ->
        {:ok, %{lesson_refusal: "Recover the retained matching pathway for this staged lesson."}}

      not is_map(election) or election != selected ->
        {:ok,
         %{
           lesson_refusal:
             "Elect this offering at the current ordinary FIVE before entering the lesson."
         }}

      true ->
        {:ok, lesson} = lesson_read
        key = HarborLesson.key(grant)
        path = ["harborLessons", key]
        record = get_in(saved, path) || HarborLesson.initial(lesson, binding)

        five = AtRestReceivingCourse.incoming_read(selected, stage, meta, cards)

        if record["study"] != binding do
          {:ok,
           %{lesson_refusal: "This lesson record belongs to an earlier receiving reference."}}
        else
          if action == "lesson-read" do
            {:ok, %{lesson: HarborLesson.read(record, lesson, stage, five)}}
          else
            case HarborLesson.advance(record, lesson, request["lesson"] || %{}) do
              {:ok, next} ->
                updated =
                  Map.update(saved, "harborLessons", %{key => next}, &Map.put(&1, key, next))

                store_pathway_room(receiver, scope, lane, frame, updated)
                {:ok, %{lesson: HarborLesson.read(next, lesson, stage, five)}}

              {:error, reason} ->
                {:ok,
                 %{lesson: HarborLesson.read(record, lesson, stage, five), lesson_refusal: reason}}
            end
          end
        end
    end
  end

  defp study_binding(receipt, stored, source, toward, visitor, pathway) do
    %{
      "nonce" => stored["nonce"],
      "accepted" => receipt.registration,
      "source" => source.id,
      "term" => source.term,
      "toward" => toward["identity"],
      "sequence" => visitor["sequence"],
      "pathway" => pathway
    }
  end

  defp prepare_receiving(
         section,
         {:ok, _, _, frame, saved, cards} = room,
         grant,
         author,
         meta,
         compare?
       ) do
    compare? = compare? and map_size(saved["harborLooking"] || %{}) > 0

    if section || compare? do
      source = harbor_source(grant["recipient"], room, %{"kind" => "saved"})
      comparison = if compare?, do: DirectedHarbor.literal_comparison(meta, source, saved)

      registration =
        with %{} <- section,
             %{} <- source,
             %{} = registration <-
               ReceivedHailing.prepare(section, source, frame, cards, grant, author) do
          opening =
            if is_nil(saved["election"]) do
              receiving_opening(source, frame, saved, cards, "B")
            end

          registration
          |> ReceivedHailing.bind_reseating(opening, author, meta)
          |> Map.put(
            :recepting_square,
            AtRestReceptingSquare.read(opening, cards, source.term)
          )
        else
          _ -> nil
        end

      {registration, comparison}
    else
      {nil, nil}
    end
  end

  defp verified_hailing(%{id: id} = registration, {:ok, _, _, _, saved, _}, grant, id) do
    if get_in(saved, ["hailingReceipts", grant["nonce"]]) == id,
      do: ReceivedHailing.read(registration, grant)
  end

  defp verified_hailing(_, _, _, _), do: nil

  defp hailing_seam_disposition(%{seam_accounts: %{} = accounts} = receipt, "returned") do
    %{
      receipt
      | seam_accounts: %{accounts | disposition: "Hailing returned · prepared seam comparison"}
    }
  end

  defp hailing_seam_disposition(receipt, _), do: receipt

  # Under the same ordered two-row lock. Persist the agreed reference only.
  # A String receipt and an outward response have their own separate writers.
  defp accept_hailing(
         r,
         grant,
         {origin, scope, lane, frame, saved},
         receiver,
         {:ok, scope_b, lane_b, frame_b, saved_b, _}
       ) do
    with nil <- get_in(saved_b, ["hailingReceipts", grant["nonce"]]),
         %{} = receipt <- ReceivedHailing.read(r, grant) do
      next_b =
        Map.put(
          saved_b,
          "hailingReceipts",
          Map.put(saved_b["hailingReceipts"] || %{}, grant["nonce"], r.id)
        )

      next = put_hail(saved, grant["recipient"], Map.put(grant, "acceptance", r.id))
      store_pathway_room(receiver, scope_b, lane_b, frame_b, next_b)
      store_pathway_room(origin, scope, lane, frame, next)
      {:ok, %{receipt: receipt, hailingReceived: true}}
    end
  end

  @pathway_salt "current ROOMING Situation Cartridge"

  @doc "Regard or elect a content-only Pathway in the two exact authenticated ROOMINGs."
  def situation_pathway(
        entrance,
        holding,
        expected,
        "preview",
        %{
          "pupil" => name,
          "purpose" => "situation-pathway"
        } = request
      )
      when is_binary(name) and byte_size(name) <= 40 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %CoStewardingProfile{owner_id: recipient, name: recipient_name} <-
           pathway_recipient(name, owner),
         {%Standing{} = origin, %Standing{} = receiver} <- pathway_rows(owner, recipient),
         true <-
           resource_standing?(Operation.readback(origin.standing, origin.revision), expected),
         {:ok, scope, lane, frame, saved, cards} <- rooming_state(origin, owner, holding),
         {:ok, draft, _, _} <-
           pathway_source(
             owner,
             scope,
             lane,
             frame,
             saved,
             cards,
             request["acquired"] == true
           ),
         {:ok, _, _, pupil_frame, _, _} <- current_pathway_room(receiver, recipient),
         %{} = draft <-
           ConditionalCorrespondencing.pair(
             draft,
             cards,
             frame,
             pupil_frame,
             Map.get(request, "paired", false)
           ),
         true <- AtRestStorybooking.addressed?(draft, pupil_frame),
         {:ok, condition} <- FourAReturn.condition(request["condition"], draft),
         true <- is_nil(condition) or not is_nil(expected) do
      gallery = gallery_what_for(request["gallery"])

      {:ok,
       %{
         prepared:
           prepared_pathway(origin, receiver, frame, pupil_frame, draft, gallery, condition),
         conditioning:
           pathway_conditioning(draft, frame, pupil_frame)
           |> Map.merge(%{
             state: "Prepared locally",
             audience: recipient_name,
             derivative: pathway_receipt(draft, frame, pupil_frame),
             gallery: gallery
           })
           |> with_pathway_condition(condition)
       }}
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(entrance, holding, expected, "offer", %{
        "pupil" => name,
        "purpose" => "situation-pathway",
        "prepared" => prepared
      })
      when is_binary(name) and byte_size(name) <= 40 and is_map(prepared) do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %CoStewardingProfile{owner_id: recipient} <- pathway_recipient(name, owner) do
      with_pathway_rows(owner, recipient, fn teacher, pupil ->
        with %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
             {:ok, scope, lane, frame, saved, cards} <- rooming_state(teacher, owner, holding),
             true <-
               resource_standing?(
                 Operation.readback(teacher.standing, teacher.revision),
                 expected
               ),
             {:ok, draft, _, _} <-
               pathway_source(
                 owner,
                 scope,
                 lane,
                 frame,
                 saved,
                 cards,
                 is_map(prepared[:derivative]["course"])
               ),
             {:ok, _, _, pupil_frame, _, _} <- current_pathway_room(pupil, recipient),
             %{} = draft <-
               ConditionalCorrespondencing.pair(
                 draft,
                 cards,
                 frame,
                 pupil_frame,
                 prepared[:derivative]["paired"] == true
               ),
             {:ok, condition} <- FourAReturn.condition(prepared[:condition], draft),
             true <- is_nil(condition) or not is_nil(expected),
             gallery = prepared[:gallery],
             true <-
               prepared ==
                 prepared_pathway(teacher, pupil, frame, pupil_frame, draft, gallery, condition) do
          grant = %{
            "teacher" => owner,
            "recipient" => recipient,
            "frame" => frame["identity"],
            "recipientFrame" => pupil_frame["identity"],
            "draft" => draft["id"],
            "acquired" => is_map(draft["course"]),
            "paired" => draft["paired"] == true,
            "nonce" => Base.url_encode64(:crypto.strong_rand_bytes(24), padding: false)
          }

          grant = if gallery, do: Map.put(grant, "gallery", gallery), else: grant
          grant = if condition, do: Map.put(grant, "condition", condition), else: grant

          next =
            Map.update(
              saved,
              "pathwayOffers",
              %{recipient => grant},
              &Map.put(&1, recipient, grant)
            )

          store_pathway_room(teacher, scope, lane, frame, next)
          {:ok, %{invitation: Phoenix.Token.encrypt(pathway_endpoint(), @pathway_salt, grant)}}
        end
      end)
      |> case do
        {:error, :unauthorized_pathway} -> {:error, :fresh_pathway_preview}
        result -> result
      end
    else
      _ -> {:error, :fresh_pathway_preview}
    end
  end

  def situation_pathway(_, _, _, "offer", _), do: {:error, :fresh_pathway_preview}

  def situation_pathway(entrance, holding, expected, action, %{"invitation" => token})
      when action in ~w(regard gallery-regard) and is_binary(token) and byte_size(token) <= 2048 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: pupil} <- CoStewardingProfile.active(entrance),
         {:ok, %{"teacher" => teacher, "recipient" => ^pupil} = grant} <- pathway_grant(token),
         {%Standing{} = origin, %Standing{} = receiver} <- pathway_rows(teacher, pupil),
         {:ok, _, _, frame, saved, _} = source_room <- current_pathway_room(origin, teacher),
         true <- frame["identity"] == grant["frame"],
         ^grant <- get_in(saved, ["pathwayOffers", pupil]),
         {:ok, draft, receiver_frame, _, _} <-
           pathway_receiving(grant, holding, expected, source_room, receiver) do
      regard_pathway(action, grant, draft, frame, receiver_frame)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(entrance, holding, expected, action, %{"invitation" => token})
      when action in ["receive", "revoke"] and is_binary(token) and byte_size(token) <= 2048 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: caller} <- CoStewardingProfile.active(entrance),
         {:ok, %{"teacher" => teacher, "recipient" => pupil} = grant} <-
           pathway_grant(token),
         true <- caller == grant[if(action == "receive", do: "recipient", else: "teacher")] do
      with_pathway_rows(teacher, pupil, fn origin, receiver ->
        with %CoStewardingProfile{owner_id: ^caller} <- CoStewardingProfile.active(entrance),
             {:ok, scope, lane, frame, saved, cards} <- current_pathway_room(origin, teacher),
             true <- frame["identity"] == grant["frame"],
             ^grant <- get_in(saved, ["pathwayOffers", pupil]) do
          act_on_pathway(
            action,
            grant,
            holding,
            expected,
            {origin, scope, lane, frame, saved, cards},
            receiver
          )
        end
      end)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  # Read both records in one snapshot. A missing direction, a changed
  # source and an unelected comparison give the same private refusal.
  def situation_pathway(
        entrance,
        holding,
        expected,
        "region",
        %{
          "pupil" => name,
          "purpose" => "paired-eighth"
        } = request
      )
      when is_binary(name) and byte_size(name) <= 40 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %CoStewardingProfile{owner_id: recipient} <- pathway_recipient(name, owner),
         {%Standing{} = origin, %Standing{} = receiver} <- pathway_rows(owner, recipient),
         true <-
           resource_standing?(Operation.readback(origin.standing, origin.revision), expected),
         {:ok, scope, lane, a, saved, acards} <- rooming_state(origin, owner, holding),
         {:ok, other_scope, other_lane, b, received, bcards} <-
           current_pathway_room(receiver, recipient),
         {:ok, first, _, _} <- pathway_source(owner, scope, lane, a, saved, acards, true),
         {:ok, second, _, _} <-
           pathway_source(recipient, other_scope, other_lane, b, received, bcards, true),
         ab <- pathway_receipt(ConditionalCorrespondencing.pair(first, acards, a, b, true), a, b),
         ba <-
           pathway_receipt(ConditionalCorrespondencing.pair(second, bcards, b, a, true), b, a),
         {:ok, reading} <-
           ConditionalCorrespondencing.mutual({a, acards, saved, ab}, {b, bcards, received, ba}) do
      case Map.fetch(request, "motor") do
        :error ->
          {:ok, reading}

        {:ok, motor} when is_list(expected) ->
          {:ok,
           Map.put(
             reading,
             :motor,
             ConditionalCorrespondencing.motor_view(acards, reading, holding, motor)
           )}

        _ ->
          {:error, :unauthorized_pathway}
      end
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  # A reference can only select a derivative already received in THIS ROOMING.
  def situation_pathway(entrance, holding, expected, "visit", %{"id" => id})
      when is_binary(id) and byte_size(id) == 64 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         {:ok, _, _, frame, saved, cards} <- rooming_state(row, owner, holding),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         %{"id" => ^id} = receipt <- get_in(saved, ["pathwayReceipts", id]),
         %{} = course <- AtRestStorybooking.visit(cards, frame, receipt) do
      {:ok, course}
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(entrance, holding, expected, "read", request) do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         {:ok, _, lane, frame, saved, _} <- rooming_state(row, owner, holding),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected) do
      results =
        saved
        |> Map.get("fourAResults", %{})
        |> Map.drop(Map.keys(Map.get(saved, "withdrawnFourAResults", %{})))
        |> Map.values()
        |> Enum.sort_by(& &1["id"])

      receipts =
        saved |> Map.get("pathwayReceipts", %{}) |> Map.values() |> Enum.sort_by(& &1["id"])

      readback = %{receipts: receipts}

      readback =
        if results == [] or not is_list(expected),
          do: readback,
          else: Map.put(readback, :four_a_results, results)

      if is_list(expected) and match?(%{"four_a_controls" => true}, request) do
        {:ok, Map.put(readback, :four_a_controls, four_a_controls(lane, frame, saved, receipts))}
      else
        {:ok, readback}
      end
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(
        entrance,
        holding,
        expected,
        "four-a-elect",
        %{"occurrence" => occurrence, "steps" => steps} = request
      )
      when is_list(expected) and is_binary(occurrence) and byte_size(occurrence) == 64 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance) do
      Repo.transaction(fn ->
        with %Standing{} = row <- locked(owner),
             %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
             true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
             {:ok, scope, lane, frame, saved, _} <- rooming_state(row, owner, holding),
             %{} = receipt <- get_in(saved, ["pathwayReceipts", occurrence]),
             nil <- get_in(saved, ["fourAElections", occurrence]),
             {:ok, binding} <- FourAReturn.election(receipt, frame, lane, row.revision + 1),
             true <- Map.get(request, "condition", binding["condition"]) == binding["condition"],
             now = DateTime.utc_now(),
             {:ok, next} <- Operation.elect_four_a(row.standing, binding, steps, now) do
          saved =
            Map.update(
              saved,
              "fourAElections",
              %{occurrence => true},
              &Map.put(&1, occurrence, true)
            )

          next = put_in(next, ["lanes", scope, "roomingFashion", frame["identity"]], saved)
          save(row, owner, next, row.revision + 1, now)
          %{occurrence: occurrence}
        else
          _ -> Repo.rollback(:unauthorized_pathway)
        end
      end)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(
        entrance,
        holding,
        expected,
        "four-a-furnish",
        %{"pupil" => name, "occurrence" => occurrence, "result" => result_id}
      )
      when is_list(expected) and is_binary(name) and byte_size(name) <= 40 and
             is_binary(occurrence) and byte_size(occurrence) == 64 and is_binary(result_id) do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %CoStewardingProfile{owner_id: author} <- pathway_recipient(name, owner) do
      with_pathway_rows(owner, author, fn visitor, origin ->
        with %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
             true <-
               resource_standing?(
                 Operation.readback(visitor.standing, visitor.revision),
                 expected
               ),
             {:ok, scope, lane, frame, saved, _} <- rooming_state(visitor, owner, holding),
             nil <- get_in(saved, ["fourAReturns", occurrence]),
             {:ok, origin_scope, origin_lane, origin_frame, origin_saved, _} <-
               current_pathway_room(origin, author),
             %{"id" => ^result_id, "fourA" => %{"occurrence" => ^occurrence} = binding} = record <-
               Enum.find(lane["harbor"], &(&1["id"] == result_id)),
             true <-
               binding["pupil"] == frame["identity"] and
                 binding["author"] == origin_frame["identity"],
             true <- FourAReturn.current?(binding, lane) do
          returned = FourAReturn.public_result(record, binding)
          id = returned["id"]

          outgoing =
            Map.update(saved, "fourAReturns", %{occurrence => id}, &Map.put(&1, occurrence, id))

          incoming =
            Map.update(
              origin_saved,
              "fourAResults",
              %{id => returned},
              &Map.put(&1, id, returned)
            )

          store_pathway_room(visitor, scope, lane, frame, outgoing)
          store_pathway_room(origin, origin_scope, origin_lane, origin_frame, incoming)
          {:ok, %{result: id}}
        end
      end)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(
        entrance,
        holding,
        expected,
        "four-a-withdraw",
        %{"pupil" => name, "occurrence" => occurrence, "id" => id}
      )
      when is_list(expected) and is_binary(name) and byte_size(name) <= 40 and
             is_binary(occurrence) and byte_size(occurrence) == 64 and
             is_binary(id) and byte_size(id) == 64 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %CoStewardingProfile{owner_id: author} <- pathway_recipient(name, owner) do
      with_pathway_rows(owner, author, fn visitor, origin ->
        with %CoStewardingProfile{owner_id: ^owner} <- CoStewardingProfile.active(entrance),
             true <-
               resource_standing?(
                 Operation.readback(visitor.standing, visitor.revision),
                 expected
               ),
             {:ok, _, _, frame, saved, _} <- rooming_state(visitor, owner, holding),
             ^id <- get_in(saved, ["fourAReturns", occurrence]),
             {:ok, origin_scope, origin_lane, origin_frame, origin_saved, _} <-
               current_pathway_room(origin, author),
             %{"from" => from, "toward" => toward, "occurrence" => ^occurrence} <-
               get_in(origin_saved, ["fourAResults", id]),
             true <- from == frame["identity"] and toward == origin_frame["identity"] do
          withdrawn = Map.get(origin_saved, "withdrawnFourAResults", %{})

          unless Map.has_key?(withdrawn, id) do
            next = Map.put(origin_saved, "withdrawnFourAResults", Map.put(withdrawn, id, true))
            store_pathway_room(origin, origin_scope, origin_lane, origin_frame, next)
          end

          {:ok, %{withdrawn: id}}
        end
      end)
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(entrance, holding, expected, "four-a-read", %{"id" => id})
      when is_list(expected) and is_binary(id) and byte_size(id) == 64 do
    with true <- enabled?(),
         %CoStewardingProfile{owner_id: owner} <- CoStewardingProfile.active(entrance),
         %Standing{} = row <- Repo.get(Standing, owner, log: false),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected),
         {:ok, _, _, frame, saved, _} <- rooming_state(row, owner, holding),
         nil <- get_in(saved, ["withdrawnFourAResults", id]),
         %{"id" => ^id, "toward" => toward} = returned <- get_in(saved, ["fourAResults", id]),
         true <- toward == frame["identity"] do
      {:ok, %{four_a: returned}}
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  def situation_pathway(_, _, _, _, _), do: {:error, :unauthorized_pathway}

  defp four_a_controls(lane, frame, saved, receipts) do
    elected = Map.get(saved, "fourAElections", %{})
    furnished = Map.get(saved, "fourAReturns", %{})
    local_frame = frame["identity"]

    exercises =
      for %{"id" => id, "condition" => %{} = condition} = receipt <- receipts,
          not Map.has_key?(elected, id) do
        %{id: id, condition: condition, term: receipt["digest"], file: receipt["file"]["id"]}
      end

    results =
      for %{
            "id" => id,
            "fourA" => %{"pupil" => ^local_frame, "occurrence" => occurrence} = binding
          } =
            result <- lane["harbor"],
          not Map.has_key?(furnished, occurrence),
          FourAReturn.current?(binding, lane) do
        %{id: id, occurrence: occurrence, result: Map.take(result["output"], ~w(value unit turn))}
      end

    grants =
      furnished
      |> Enum.sort()
      |> Enum.map(fn {occurrence, id} -> %{occurrence: occurrence, id: id} end)

    %{exercises: exercises, results: results, grants: grants}
  end

  defp act_on_pathway(
         "revoke",
         grant,
         holding,
         expected,
         {origin, scope, lane, frame, saved, _},
         _
       ) do
    if holding == frame["holding"] and
         resource_standing?(Operation.readback(origin.standing, origin.revision), expected) do
      store_pathway_room(origin, scope, lane, frame, delete_pathway_offer(saved, grant))
      {:ok, %{revoked: true}}
    end
  end

  defp act_on_pathway(
         "receive",
         grant,
         holding,
         expected,
         {origin, scope, lane, frame, saved, cards},
         receiver
       ) do
    with {:ok, draft, receiving_frame, receiver_scope, {receiver_lane, receiver_saved}} <-
           pathway_receiving(
             grant,
             holding,
             expected,
             {:ok, scope, lane, frame, saved, cards},
             receiver
           ) do
      receipt = draft |> pathway_receipt(frame, receiving_frame) |> FourAReturn.received(grant)

      next =
        Map.update(
          receiver_saved,
          "pathwayReceipts",
          %{receipt["id"] => receipt},
          &Map.put(&1, receipt["id"], receipt)
        )

      store_pathway_room(receiver, receiver_scope, receiver_lane, receiving_frame, next)
      store_pathway_room(origin, scope, lane, frame, delete_pathway_offer(saved, grant))
      {:ok, %{received: receipt}}
    end
  end

  defp pathway_receiving(
         grant,
         holding,
         expected,
         {:ok, scope, lane, frame, saved, cards},
         receiver
       ) do
    with {:ok, draft, _, _} <-
           pathway_source(
             grant["teacher"],
             scope,
             lane,
             frame,
             saved,
             cards,
             grant["acquired"] == true
           ),
         {:ok, receiver_scope, receiver_lane, receiver_frame, receiver_saved, _} <-
           rooming_state(receiver, grant["recipient"], holding),
         true <- receiver_frame["identity"] == grant["recipientFrame"],
         %{} = draft <-
           ConditionalCorrespondencing.pair(
             draft,
             cards,
             frame,
             receiver_frame,
             grant["paired"] == true
           ),
         true <- draft["id"] == grant["draft"],
         true <- is_nil(grant["condition"]) or not is_nil(expected),
         true <- AtRestStorybooking.addressed?(draft, receiver_frame),
         true <-
           resource_standing?(Operation.readback(receiver.standing, receiver.revision), expected) do
      {:ok, draft, receiver_frame, receiver_scope, {receiver_lane, receiver_saved}}
    end
  end

  defp with_pathway_condition(reading, nil), do: reading
  defp with_pathway_condition(reading, condition), do: Map.put(reading, :condition, condition)

  defp prepared_pathway(origin, receiver, origin_frame, receiver_frame, draft, gallery, condition) do
    prepared = %{
      purpose: "situation-pathway",
      origin: {origin.id, origin.revision, origin.updated_at, origin_frame},
      receiver: {receiver.id, receiver.revision, receiver.updated_at, receiver_frame},
      authored: draft["authored"],
      derivative: pathway_receipt(draft, origin_frame, receiver_frame)
    }

    prepared = if gallery, do: Map.put(prepared, :gallery, gallery), else: prepared
    if condition, do: Map.put(prepared, :condition, condition), else: prepared
  end

  defp gallery_what_for(value) when is_binary(value) and byte_size(value) <= 480 do
    case String.trim(value) do
      "" -> nil
      text -> String.slice(text, 0, 120)
    end
  end

  defp gallery_what_for(_), do: nil

  defp regard_pathway("gallery-regard", %{"gallery" => what_for}, draft, _origin, receiver)
       when is_binary(what_for) do
    if get_in(receiver, ~w(antecedent turn)) == 0 do
      {:ok,
       %{
         gallery: %{
           office: "STANDING UP FROM WITHIN",
           direction: "FROM OVER ACROSS THERE TOWARD HERE",
           turn: 0,
           label: get_in(draft, ~w(authored descriptor label)) || "Offered String",
           what_for: what_for,
           extent: %{count: String.length(draft["text"]), unit: "authored marks"},
           standing: "Available for private Regard",
           material_receipt: nil,
           new_occupancy: 0
         }
       }}
    else
      {:error, :unauthorized_pathway}
    end
  end

  defp regard_pathway("regard", grant, draft, origin, receiver) do
    {:ok,
     %{
       hailing:
         pathway_conditioning(draft, origin, receiver)
         |> Map.merge(%{
           state: "Available private Hailing",
           source: Map.take(draft["authored"]["descriptor"], ~w(id source revision)),
           originating: %{rooming: origin["identity"]},
           response: "Optional through the existing Situation Cartridge",
           disclosure: "The authored String remains in its originating ROOMING until Receive."
         })
         |> with_pathway_condition(grant["condition"])
     }}
  end

  defp regard_pathway(_, _, _, _, _), do: {:error, :unauthorized_pathway}

  defp pathway_conditioning(draft, origin, receiving) do
    %{
      purpose:
        if(draft["course"],
          do:
            "Authored String, ordered reservation digest, acquired TURN and Screen and SEVENTH geometry for private Regarding",
          else: "Authored Situation Cartridge for the elected receiving ROOMING"
        ),
      source: Map.take(draft["authored"]["descriptor"], ~w(id label source revision)),
      term: draft["digest"],
      originating: pathway_locus(origin),
      receiving: pathway_locus(receiving),
      scope:
        if(draft["paired"],
          do:
            "Two addressed ROOMINGs. Share the common EIGHTH region only while both acquired offers are elected, received and current. No pose is furnished.",
          else: "The two addressed ROOMINGs"
        ),
      permission:
        "A prepared read gives no outward authority. An elected invitation is one use and expires after one hour.",
      withdrawal: "The originating Human can withdraw an issued invitation until receipt.",
      excluded: [
        "File bytes",
        "search queries and results",
        "history",
        "private metadata and locality",
        "lexical curvature"
      ]
    }
  end

  defp pathway_locus(frame) do
    %{
      rooming: frame["identity"],
      holding: frame["holding"],
      turn: frame["antecedent"]["turn"],
      pocketing: get_in(frame, ["anchor", "pocket"])
    }
  end

  defp pathway_receipt(draft, origin, receiver) do
    draft
    |> Map.take(~w(id text digest source course paired))
    |> Map.put("file", Map.take(draft["authored"]["descriptor"], ~w(id source revision)))
    |> Map.put("from", origin["identity"])
    |> Map.put("toward", receiver["identity"])
  end

  defp pathway_source(owner, scope, lane, frame, saved, cards, acquired) do
    source =
      if acquired,
        do: AtRestStorybooking.acquired_draft(cards, lane, frame),
        else: pathway_draft(saved, cards)

    turn = frame["antecedent"]["turn"]

    with {:ok, draft} <- source,
         %{"path" => path, "descriptor" => %{"id" => id} = descriptor} <- draft["authored"],
         {:ok, folder} <- resource_path(scope, lane, frame["holding"], path, :descend),
         {:ok, ^descriptor} <-
           resource_selection(
             owner,
             scope,
             lane,
             folder,
             id,
             if(acquired, do: turn - 1, else: turn),
             []
           ) do
      {:ok, draft, descriptor, folder}
    else
      _ -> {:error, :resource}
    end
  end

  defp pathway_recipient(name, owner) do
    case Repo.get_by(CoStewardingProfile, [name: String.downcase(String.trim(name))], log: false) do
      %CoStewardingProfile{owner_id: recipient} = profile when recipient != owner -> profile
      _ -> nil
    end
  end

  defp pathway_rows(origin, receiver) do
    rows = Repo.all(from(row in Standing, where: row.id in ^[origin, receiver]), log: false)
    by_id = Map.new(rows, &{&1.id, &1})
    {by_id[origin], by_id[receiver]}
  end

  defp pathway_grant(token),
    do: Phoenix.Token.decrypt(pathway_endpoint(), @pathway_salt, token, max_age: @pathway_age)

  defp pathway_draft(saved, cards) do
    case saved["two"] do
      %{"authored" => %{"kind" => "groundward-file", "descriptor" => %{}}, "binding" => binding} =
          draft ->
        if binding == RoomingFashion.draft_binding(cards),
          do: {:ok, draft},
          else: {:error, :stale}

      _ ->
        {:error, :resource}
    end
  end

  defp current_pathway_room(row, owner) do
    holding = get_in(row.standing, ["lanes", row.standing["scope"], "folder", "id"])
    rooming_state(row, owner, holding)
  end

  defp store_pathway_room(row, scope, lane, frame, saved) do
    roomings = Map.put(lane["roomingFashion"] || %{}, frame["identity"], saved)
    standing = put_in(row.standing, ["lanes", scope, "roomingFashion"], roomings)
    save(row, row.id, standing, row.revision, DateTime.utc_now())
  end

  defp delete_pathway_offer(saved, grant),
    do: update_in(saved, ["pathwayOffers"], &Map.delete(&1, grant["recipient"]))

  defp with_pathway_rows(teacher, pupil, change) do
    Repo.transaction(fn ->
      rows = [teacher, pupil] |> Enum.sort() |> Map.new(&{&1, locked(&1)})

      with %Standing{} = origin <- rows[teacher],
           %Standing{} = receiver <- rows[pupil],
           {:ok, result} <- change.(origin, receiver) do
        result
      else
        _ -> Repo.rollback(:unauthorized_pathway)
      end
    end)
  end

  defp pathway_endpoint, do: PublicSituationMachineTurnZeroWeb.Endpoint

  defp rooming_agent_change(custodian, holding, frame_id, change) do
    with {:ok, owner} <- Ecto.UUID.cast(custodian) do
      result =
        Repo.transaction(fn ->
          with %Standing{} = row <- locked(owner),
               {:ok, scope, lane, %{"identity" => ^frame_id}, saved, _cards} <-
                 rooming_state(row, owner, holding),
               {:ok, next, readback} <- change.(saved) do
            if next != saved do
              roomings = Map.put(lane["roomingFashion"] || %{}, frame_id, next)
              standing = put_in(row.standing, ["lanes", scope, "roomingFashion"], roomings)
              _ = save(row, owner, standing, row.revision, DateTime.utc_now())
            end

            readback
          else
            {:error, reason} -> Repo.rollback(reason)
            _ -> Repo.rollback(:unappointed_rooming)
          end
        end)

      if match?({:ok, _}, result), do: notify(owner)
      result
    else
      _ -> {:error, :unauthorized}
    end
  end

  defp rooming_state(row, id, holding) do
    with {:ok, scope, lane} <- filing_lane(row, holding),
         %{} = cards <- lane["cardMotor"],
         {:ok, frame} <-
           RoomingFashion.frame(cards, holding, FurnishingSurface.digest(id <> ":" <> scope)) do
      saved = get_in(lane, ["roomingFashion", frame["identity"]]) || %{}
      {:ok, scope, lane, frame, saved, cards}
    else
      {:error, reason} -> {:error, reason}
      _ -> {:error, :resource}
    end
  end

  defp rooming_read({:interpolation_read, request}, frame, _saved, cards),
    do: RoomingFashion.interpolation_read(frame, cards, request)

  defp rooming_read("rooming", frame, saved, _cards),
    do: {:ok, RoomingFashion.view("rooming", frame, saved)}

  defp rooming_read("pocketing", frame, saved, _cards),
    do: {:ok, RoomingFashion.view("pocketing", frame, saved)}

  defp rooming_read("poof", frame, %{"one" => %{}} = saved, cards),
    do: {:ok, RoomingFashion.read(frame, saved, cards)}

  defp rooming_read("poof", _frame, _saved, _cards),
    do: {:error, "Save Fashioning at locality ONE before POOFING toward locality TWO."}

  defp rooming_read("read", frame, saved, cards),
    do: {:ok, RoomingFashion.read(frame, saved, cards)}

  defp rooming_read(_, _frame, _saved, _cards), do: {:error, :resource}

  defp record_rooming(row, id, scope, lane, frame, saved, cards, expected, params) do
    digest = FurnishingSurface.digest(:erlang.term_to_binary(params, [:deterministic]))
    receipts = saved["operations"] || []

    cond do
      digest in receipts ->
        {:unchanged, Map.put(RoomingFashion.read(frame, saved, cards), "replayed", true)}

      resource_standing?(Operation.readback(row.standing, row.revision), expected) ->
        resolve = fn path, descriptor ->
          with %{"id" => resource_id} <- descriptor,
               {:ok, %{} = folder} <-
                 resource_path(scope, lane, frame["holding"], path, :canonical) do
            resource_selection(
              id,
              scope,
              lane,
              folder,
              resource_id,
              frame["antecedent"]["turn"],
              []
            )
          else
            _ -> {:error, :resource}
          end
        end

        case RoomingFashion.change(frame, saved, cards, params, resolve) do
          {:ok, ^saved} ->
            {:unchanged, RoomingFashion.read(frame, saved, cards)}

          {:ok, changed} ->
            changed = Map.put(changed, "operations", [digest | receipts])
            roomings = Map.put(lane["roomingFashion"] || %{}, frame["identity"], changed)
            standing = put_in(row.standing, ["lanes", scope, "roomingFashion"], roomings)
            _ = save(row, id, standing, row.revision, DateTime.utc_now())
            {:updated, RoomingFashion.read(frame, changed, cards)}

          {:error, reason} ->
            Repo.rollback(reason)
        end

      true ->
        Repo.rollback("The signed ROOMING and authored source have changed.")
    end
  end

  def pocketing_offer(owner, holding, path, descriptor, expected) do
    with {:ok, id} <- owner_id(owner),
         %Standing{} = row <- Repo.get(Standing, id, log: false),
         true <- resource_standing?(Operation.readback(row.standing, row.revision), expected) do
      filing_offer(row, id, holding, path, descriptor)
    else
      _ -> {:error, "Recover the current authorized Groundward Holding and File File."}
    end
  end

  def furnish_pocketing(owner, :ft, %{"lineage" => lineage} = offer) do
    with {:ok, id} <- owner_id(owner) do
      result =
        Repo.transaction(fn ->
          with %Standing{} = row <- locked(id),
               {:ok, scope, lane} <- filing_lane(row, lineage["holding"]),
               true <- FurnishingSurface.digest(id <> ":" <> scope) == lineage["ownerScope"] do
            case Pocketing.replay(lane, offer) do
              %{} = pair -> {:replay, pair}
              nil -> commit_pocketing(row, id, scope, lane, offer)
            end
          else
            _ -> Repo.rollback("This pending occasion belongs to another Groundward Holding.")
          end
        end)

      case result do
        {:ok, {:replay, pair}} ->
          {:ok, pair}

        {:ok, pair} ->
          notify(id)
          {:ok, pair}

        error ->
          error
      end
    end
  end

  def furnish_pocketing(_, _, _), do: {:error, :unauthorized}

  defp commit_pocketing(row, id, scope, lane, %{"lineage" => lineage} = offer) do
    with {:ok, ^offer} <-
           filing_offer(row, id, lineage["holding"], lineage["parentPath"], lineage["antecedent"]),
         {:ok, pair, published} <- Pocketing.publish(id, lane, offer) do
      updated = put_in(row.standing, ["lanes", scope], published)
      _ = save(row, id, updated, row.revision, DateTime.utc_now())
      pair
    else
      {:error, reason} ->
        Repo.rollback(reason)

      _ ->
        Repo.rollback(
          "The parent, signed LOCK or authored revision changed. Re-elect the exact pending occasion."
        )
    end
  end

  defp filing_offer(row, id, holding, path, %{"id" => resource_id} = descriptor) do
    with {:ok, scope, lane} <- filing_lane(row, holding),
         {:ok, parent} <- resource_path(scope, lane, holding, path, :canonical),
         {:ok, ^descriptor} <- resource_selection(id, scope, lane, parent, resource_id, 0, []) do
      Pocketing.prepare(
        FurnishingSurface.digest(id <> ":" <> scope),
        scope,
        lane,
        path,
        parent,
        descriptor
      )
    else
      _ -> {:error, "Recover the exact authorized parent path and antecedent File File revision."}
    end
  end

  defp filing_offer(_, _, _, _, _),
    do: {:error, "Elect the exact authorized Groundward File File."}

  defp filing_lane(row, holding) do
    with %{"scope" => scope, "lanes" => lanes} <- row.standing,
         %{"folder" => %{"id" => ^holding}} = lane <- lanes[scope] do
      {:ok, scope, lane}
    else
      _ -> {:error, :resource}
    end
  end

  defp resource_standing?(_, nil), do: true

  defp resource_standing?(standing, [scope, revision, sequence]) do
    standing["scope"] == scope and standing["revision"] == revision and
      (get_in(standing, ["cardMotor", "sequence"]) || CardMotor.initial()["sequence"]) == sequence
  end

  defp resource_standing?(_, _), do: false

  defp resource_path(scope, lane, root, path, mode \\ :navigate) when is_list(path) do
    Enum.reduce_while(path, {:ok, Pocketing.folder(scope, lane, root)}, fn id, {:ok, current} ->
      downward =
        Enum.any?(current["children"] || [], &(&1["id"] == id and &1["kind"] == "folder"))

      admitted = downward or (mode == :navigate and id in [current["id"], current["parent"]])

      case admitted && is_binary(id) && Pocketing.folder(scope, lane, id) do
        %{} = folder -> {:cont, {:ok, folder}}
        _ -> {:halt, {:error, :resource}}
      end
    end)
  end

  defp resource_selection(_, _, _, _, nil, _, _), do: {:ok, nil}

  defp resource_selection(owner, scope, lane, folder, selected, turn, opts) do
    result =
      case Pocketing.file(lane, folder["id"], selected) do
        %{"file" => file} = pair ->
          with {:ok, text} <- Cabinet.read_pocketing(owner, pair), do: {:ok, file, text}

        nil ->
          with {:ok, descriptor} <- Resources.select(scope, folder["id"], selected),
               false <- descriptor["kind"] in ["callable", "folder"],
               {:ok, %{"output" => output}} <- Resources.read(descriptor, turn) do
            {:ok, Map.put(descriptor, "folder", folder["id"]), output}
          end
      end

    with {:ok, descriptor, output} <- result,
         true <- is_nil(opts[:revision]) || descriptor["revision"] == opts[:revision] do
      {:ok, if(opts[:preview], do: Map.put(descriptor, "preview", output), else: descriptor)}
    else
      _ -> {:error, :resource}
    end
  end

  def steering_identity(owner, folder) do
    with {:ok, identity, _cards} <- steering_snapshot(owner, folder), do: {:ok, identity}
  end

  def steering_snapshot(owner, folder) do
    with {:ok, id} <- owner_id(owner),
         %Standing{standing: %{"scope" => scope, "lanes" => lanes}} <-
           Repo.get(Standing, id, log: false),
         %{"folder" => %{"id" => ^folder}, "cardMotor" => %{} = cards} = lane <- lanes[scope] do
      alias PublicSituationMachineTurnZero.Architecture.{
        InauguralComingAboard,
        TheatreStanding
      }

      active = TheatreStanding.current_turn(cards)
      piece = cards["piece"]
      elected = InauguralComingAboard.elected_rooming(cards)

      door =
        get_in(piece, ["ordinaryTable", "door"]) || get_in(cards, ["rooming", "door"]) ||
          get_in(elected, ["id"])

      if door do
        receipt = active && active["reciprocalSuccession"]
        material = piece && piece["id"]

        file =
          (lane["cabinet_files"] || %{})
          |> Map.values()
          |> Enum.find(&(&1["material"] == material && &1["turn"] == (active && active["index"])))

        {:ok,
         %{
           "audience" => FurnishingSurface.digest(id <> ":" <> scope),
           "holding" => folder,
           "door" => door,
           "pocket" => get_in(cards, ["pocket", "key"]),
           "address" => get_in(cards, ["pocket_reference", "address"]),
           "material" => material,
           "turn" => if(active, do: active["index"], else: 0),
           "revision" => receipt && receipt["revision"],
           "receipt" =>
             receipt &&
               FurnishingSurface.digest(:erlang.term_to_binary(receipt, [:deterministic])),
           "cabinet" => file && Map.take(file, ~w(reference digest))
         }, cards}
      else
        {:error, "Elect a surveyed ROOMING toward the Steering specimen."}
      end
    else
      _ -> {:error, "The exact private Holding is unavailable for Groundward furnishing."}
    end
  end

  def outing_projection(owner, expected_folder, reference, face, yaw) when is_binary(reference) do
    with true <- Cabinet.enabled?(),
         {:ok, id} <- owner_id(owner),
         %Standing{standing: %{"scope" => scope, "lanes" => lanes}} <-
           Repo.get(Standing, id, log: false),
         %{"folder" => %{"id" => ^expected_folder}} <- lanes[scope] do
      Cabinet.outing(id, scope, lanes, reference, face, yaw)
    else
      _ -> {:error, "The private receiving Holding is unavailable."}
    end
  end

  def outing_projection(_, _, _, _, _), do: {:error, "Elect an exact scoped Cabinet reference."}

  def cabinet(owner, :ft, action, selected, expected_folder) do
    with true <- Cabinet.enabled?(), {:ok, id} <- owner_id(owner) do
      Repo.transaction(fn ->
        with %Standing{standing: %{"scope" => scope, "lanes" => lanes}} = row <- locked(id),
             %{"folder" => %{"id" => ^expected_folder}} <- lanes[scope],
             {:ok, next} <- Cabinet.change(id, scope, lanes, action, selected) do
          now = DateTime.utc_now()

          next =
            Map.put(next, scope, Continuity.cabinet(lanes, next, scope, action, selected, now))

          save(row, id, %{row.standing | "lanes" => next}, row.revision, now)
          Cabinet.reading(id, scope, next)
        else
          {:error, reason} -> Repo.rollback(reason)
          _ -> Repo.rollback(:cabinet_unavailable)
        end
      end)
    else
      _ -> {:error, :cabinet_unavailable}
    end
  end

  def cabinet(_, _, _, _, _), do: {:error, :unauthorized}

  def developed(owner, :ft) do
    with true <- DevelopedCourse.enabled?(), {:ok, id} <- owner_id(owner) do
      Repo.transaction(fn ->
        now = DateTime.utc_now()

        case locked(id) do
          nil ->
            {:ok, work} =
              Operation.advance(
                Operation.initial(),
                %{"action" => "ground", "scope" => "work"},
                now
              )

            {:ok, initial} =
              Operation.advance(work, %{"action" => "ground", "scope" => "personal"}, now)

            case DevelopedCourse.furnish(id, "personal", initial["lanes"], now) do
              {:ok, lanes} ->
                row = save(nil, id, %{initial | "lanes" => lanes}, 1, now)
                {:ok, Operation.readback(row.standing, row.revision)}

              {:error, reason} ->
                Repo.rollback(reason)
            end

          _ ->
            Repo.rollback("The developed PRETEND course requires a fresh isolated Holding.")
        end
      end)
      |> case do
        {:ok, reply} -> reply
        error -> error
      end
    else
      _ -> {:error, "Developed PRETEND is available only in its isolated Groundward fixture."}
    end
  end

  def developed(_, _),
    do: {:error, "The reciprocal Face affords Regarding of an existing Holding."}

  def subscribe(owner) do
    with {:ok, id} <- owner_id(owner), do: Phoenix.PubSub.subscribe(PubSub, topic(id))
  end

  def subscribe_cards(owner) do
    with {:ok, id} <- owner_id(owner), do: Phoenix.PubSub.subscribe(PubSub, "card-motor:" <> id)
  end

  def ordinary_sweep(owner, data, cards, notification \\ :legacy) do
    if PublicSituationMachineTurnZero.Architecture.AtRestRestep.synthetic?() do
      card_event(owner, :ft, "surface_open", data, cards, :ordinary_sweep, notification)
    else
      {:error, "Consequential RE-STEPPING is HELD."}
    end
  end

  def card_event(owner, role, operation, data, inherited) when role in [:ft, :tf],
    do: card_event(owner, role, operation, data, inherited, :ordinary)

  defp card_event(owner, role, operation, data, inherited, channel, notification \\ :legacy) do
    with {:ok, id} <- owner_id(owner) do
      result =
        Repo.transaction(fn ->
          with %Standing{} = row <- locked(id),
               scope when is_binary(scope) <- row.standing["scope"],
               %{"folder" => %{"id" => holding}} = lane <- get_in(row.standing, ["lanes", scope]),
               true <-
                 resource_standing?(
                   Operation.readback(row.standing, row.revision),
                   data["expected_standing"]
                 ),
               true <- is_nil(data["expected_holding"]) or data["expected_holding"] == holding do
            cards = lane["cardMotor"] || inherited

            owner_scope = FurnishingSurface.digest(id <> ":" <> scope)

            identity =
              if role == :ft and operation == "surface_open",
                do: AuthoredOrigin.request_identity(data, owner_scope)

            if AuthoredOrigin.replay?(cards, identity, data["ordinary_source"]) do
              {:replayed, cards}
            else
              change_cards(
                row,
                id,
                scope,
                holding,
                lane,
                cards,
                role,
                operation,
                data,
                {identity, owner_scope, channel}
              )
            end
          else
            _ -> Repo.rollback("Stand FROM WITHIN this Groundward Holding first.")
          end
        end)

      case result do
        {:ok, {:replayed, cards}} ->
          {:ok, cards}

        {:ok, {:committed, next, row}} ->
          case notification do
            :track_origin ->
              scope = row.standing["scope"]
              holding = get_in(row.standing, ["lanes", scope, "folder", "id"])
              receipt = sweep_commit_identity(scope, holding, row.revision, next)
              echo = if receipt, do: {self(), make_ref(), receipt}
              publish_cards(id, echo)
              {:ok, next, echo}

            :legacy ->
              publish_cards(id, nil)
              {:ok, next}
          end

        error ->
          error
      end
    end
  end

  defp change_cards(
         row,
         id,
         scope,
         holding,
         lane,
         cards,
         role,
         operation,
         data,
         {identity, owner_scope, channel}
       ) do
    with :ok <- expected_motor_sequence(cards, data),
         {:ok, pending} <-
           rooming_release(lane, cards, holding, owner_scope, operation, data, channel),
         {:ok, origin} <-
           acquisition_origin(cards, lane, scope, holding, identity, owner_scope, data, id),
         {:ok, evidence} <-
           card_evidence(id, scope, row.standing["lanes"], role, operation, data),
         {:ok, next} <-
           CardMotor.command(cards, role, operation, Map.put(evidence, "holding", holding)),
         false <-
           operation == "sounding_profile" and is_map_key(data, :bar_session) and next === cards,
         {:ok, next} <- AuthoredOrigin.bind(next, origin, identity),
         next = bind_rooming_receipt(next, pending),
         {:ok, lane, next} <- AtRestExtent.bind(channel, lane, next, data),
         now = DateTime.utc_now(),
         lane = RoomingFashion.consume_sweep(lane, pending, TheatreStanding.current_turn(next)),
         recorded = Continuity.motor(lane, role, operation, next, now),
         recorded =
           if(operation == "ordinary_text",
             do: RoomingLinePlacement.track_file_selection(recorded, cards, next),
             else: recorded
           ),
         {:ok, lanes} <-
           preserve_ordinary(
             id,
             scope,
             put_in(row.standing["lanes"], [scope], recorded),
             operation,
             next,
             now
           ) do
      saved = %{row.standing | "lanes" => lanes}
      {:committed, next, save(row, id, saved, row.revision, now)}
    else
      true -> {:replayed, cards}
      {:error, reason} -> Repo.rollback(reason)
    end
  end

  defp publish_cards(id, nil),
    do: Phoenix.PubSub.broadcast(PubSub, "card-motor:" <> id, :card_motor_changed)

  defp publish_cards(id, echo),
    do: Phoenix.PubSub.broadcast(PubSub, "card-motor:" <> id, {:card_motor_changed, echo})

  @doc false
  def applied_sweep?(standing, {_pid, _reference, receipt}) do
    # read/1 already authenticated the owner whose authored origin is in this row.
    sweep_commit_identity(
      standing["scope"],
      get_in(standing, ["folder", "id"]),
      standing["revision"],
      standing["cardMotor"]
    ) == receipt
  end

  defp sweep_commit_identity(scope, holding, revision, %{"sequence" => sequence} = cards) do
    case AuthoredOrigin.read(cards)["record"] do
      %{
        "acquisition" => %{"identity" => identity},
        "ownerScope" => owner_scope,
        "scope" => ^scope,
        "holding" => ^holding
      } = source
      when is_binary(identity) and is_binary(owner_scope) ->
        {revision, sequence, source}

      _ ->
        nil
    end
  end

  defp sweep_commit_identity(_, _, _, _), do: nil

  defp acquisition_origin(
         %{"ordinary_aboard" => true} = cards,
         lane,
         scope,
         holding,
         identity,
         owner_scope,
         data,
         owner
       )
       when is_binary(identity) do
    turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

    AuthoredOrigin.prepare(cards, owner_scope, scope, holding, data["ordinary_source"], fn path,
                                                                                           descriptor ->
      with %{"id" => id} <- descriptor,
           {:ok, folder} <- resource_path(scope, lane, lane["folder"]["id"], path) do
        resource_selection(owner, scope, lane, folder, id, turn, [])
      else
        _ -> {:error, :resource}
      end
    end)
  end

  defp acquisition_origin(_, _, _, _, _, _, _, _), do: {:ok, nil}

  defp rooming_release(lane, cards, holding, owner_scope, operation, data, channel)
       when operation in ["ordinary_unbutton", "ordinary_release", "surface_open"] do
    with {:ok, frame} <- RoomingFashion.frame(cards, holding, owner_scope),
         %{} = saved <- get_in(lane, ["roomingFashion", frame["identity"]]),
         true <-
           (operation == "surface_open" and
              get_in(saved, ["pending", "binding"]) == RoomingFashion.draft_binding(cards)) or
             RoomingFashion.pending_release?(saved, data) do
      case {operation, channel} do
        {"surface_open", :ordinary_sweep} ->
          RoomingFashion.admit_sweep(
            frame,
            saved,
            cards,
            FurnishingSurface.ordinary_proposal(cards),
            data["pending_rooming"]
          )

        {"surface_open", _} ->
          {:error,
           "The elected ROOMING material remains held for same-Pocketing Confirmationing."}

        _ ->
          {:error, "UN-BUTTONING is premature before the particular Pocketing Confirmationing."}
      end
    else
      _ ->
        if channel == :ordinary_sweep && is_map(data["pending_rooming"]),
          do: {:error, "The saved ROOMING election has changed."},
          else: {:ok, nil}
    end
  end

  defp rooming_release(_, _, _, _, _, _, _), do: {:ok, nil}

  defp bind_rooming_receipt(cards, nil), do: cards

  defp bind_rooming_receipt(cards, pending) do
    update_in(cards, ["traversaling_purchase", "turns"], fn turns ->
      List.update_at(turns, -1, &put_in(&1, ["reciprocalSuccession", "savedRooming"], pending))
    end)
  end

  defp expected_motor_sequence(cards, %{"expected_sequence" => sequence}) do
    if cards["sequence"] == sequence,
      do: :ok,
      else: {:error, "The signed native Standing has changed. Recover the current occasion."}
  end

  defp expected_motor_sequence(_, _), do: :ok

  defp card_evidence(id, scope, lanes, :ft, "appoint_harbor_mouthing", data) do
    with {:ok, entry} <- Cabinet.mouthing_source(id, lanes[scope], data["material"]) do
      {:ok, Map.put(data, "cabinet_entry", entry)}
    end
  end

  defp card_evidence(id, scope, lanes, :ft, "elect_horn_tunneling", data) do
    with {:ok, source} <- Cabinet.incoming_horn(id, scope, lanes, data["reference"]) do
      {:ok, Map.put(data, "horn", source)}
    end
  end

  defp card_evidence(
         owner,
         scope,
         lanes,
         :ft,
         "ordinary_text",
         %{"draft_source" => selected} = data
       ) do
    lane = lanes[scope]
    existing = get_in(lane, ["cardMotor", "furnishing_surface", "draftSource"])
    source = selected || existing

    case source do
      nil ->
        {:ok, data}

      %{"descriptor" => %{"id" => id} = descriptor, "path" => path}
      when is_list(path) and length(path) <= 4 ->
        turn = get_in(TheatreStanding.current_turn(lane["cardMotor"]), ["index"]) || 0

        with {:ok, %{} = folder} <- resource_path(scope, lane, lane["folder"]["id"], path),
             {:ok, ^descriptor} <- resource_selection(owner, scope, lane, folder, id, turn, []) do
          {:ok, Map.put(data, "draft_source", source)}
        else
          _ -> {:error, "The selected File or its originating revision no longer agrees."}
        end

      _ ->
        {:error, "Elect an exact originating File for this Stringing."}
    end
  end

  defp card_evidence(id, scope, lanes, :ft, operation, data)
       when operation in ["stage_seventh", "surface_open"] do
    case get_in(lanes, [scope, "cardMotor", "horn_source"]) do
      nil ->
        {:ok, data}

      %{"file" => %{"reference" => reference}} = chosen ->
        with {:ok, ^chosen} <- Cabinet.incoming_horn(id, scope, lanes, reference) do
          {:ok, data}
        else
          _ ->
            {:error, "The elected Horn source or its Groundward permission no longer agrees."}
        end
    end
  end

  defp card_evidence(id, scope, _, :ft, "inaugural_confirm", data) do
    {:ok, Map.put(data, "locative_owner_scope", FurnishingSurface.digest(id <> ":" <> scope))}
  end

  defp card_evidence(id, scope, _, :ft, "inaugural_successor", data) do
    owner_scope = FurnishingSurface.digest(id <> ":" <> scope)

    if get_in(data, ["lock", "ownerScope"]) == owner_scope do
      {:ok, Map.put(data, "locative_owner_scope", owner_scope)}
    else
      {:error, "Recover the same owner’s opening receipt and signed successor."}
    end
  end

  defp card_evidence(_, _, _, _, _, data),
    do: {:ok, Map.drop(data, ~w(ordinary_source draft_source))}

  defp preserve_ordinary(
         id,
         scope,
         lanes,
         "surface_open",
         %{"piece" => %{"ordinaryTable" => %{}, "id" => material}},
         now
       ) do
    if Cabinet.enabled?() do
      with {:ok, saved} <- Cabinet.change(id, scope, lanes, "preserve", material),
           do:
             {:ok,
              Map.put(
                saved,
                scope,
                Continuity.cabinet(lanes, saved, scope, "preserve", material, now)
              )}
    else
      {:ok, lanes}
    end
  end

  defp preserve_ordinary(_, _, lanes, _, _, _), do: {:ok, lanes}

  def command(owner, :ft, %{"expected" => expected} = command) do
    with {:ok, id} <- owner_id(owner),
         {:ok, expected} <- revision(expected) do
      now = DateTime.utc_now()

      result = Repo.transaction(fn -> authorize(id, expected, command, now) end)

      case result do
        {:ok, %Standing{} = row} ->
          notify(id)
          {:ok, Operation.readback(row.standing, row.revision)}

        {:error, _} = error ->
          error
      end
    end
  end

  def command(_owner, _role, _command), do: {:error, :unauthorized}

  @doc false
  def capture_pittoning(owner, expected) do
    with {:ok, _, _, data} <- lock_revision(owner, expected) do
      {:ok, SixteenthApproach.active(data)}
    end
  end

  @doc false
  def capture_seventeenth(owner, expected) do
    with {:ok, _, _, data} <- lock_revision(owner, expected) do
      snapshot = seventeenth_snapshot(data)

      if is_nil(snapshot.reference) or
           SeventeenthReference.current?(snapshot.reference, snapshot.origin),
         do: {:ok, snapshot},
         else: {:error, :reference_origin}
    end
  end

  @doc false
  def close_from_restep(owner, expected, witness, origin \\ :fifteenth) do
    with {:ok, row, id, data} <- lock_revision(owner, expected),
         :ok <- exact_origin(data, origin),
         {:ok, next, contact} <- Operation.close_from_restep(data, witness) do
      saved = save(row, id, next, expected + 1, DateTime.utc_now())
      {:ok, Map.put(contact, "revision", saved.revision)}
    end
  end

  @doc false
  def announce_restep(owner) do
    with {:ok, id} <- owner_id(owner), do: notify(id)
  end

  @doc false
  def run_due(%DateTime{} = now) do
    if enabled?() do
      due =
        from(s in Standing, where: s.due_at <= ^now, order_by: s.due_at, limit: 48, select: s.id)

      Repo.all(due, log: false)
      |> Enum.each(fn id ->
        case Repo.transaction(fn -> turn_due(locked(id), now) end) do
          {:ok, :changed} -> notify(id)
          _ -> :ok
        end
      end)
    end

    :ok
  end

  defp authorize(id, expected, command, now) do
    row = locked(id)
    revision = if row, do: row.revision, else: 0

    if revision == expected do
      data = if row, do: row.standing, else: Operation.initial()

      case Operation.advance(data, Map.put(command, "expected", expected), now) do
        {:ok, next} -> save(row, id, next, revision + 1, now)
        {:error, reason} -> Repo.rollback(reason)
      end
    else
      Repo.rollback(:stale)
    end
  end

  defp lock_revision(owner, expected) when is_integer(expected) do
    with true <- Repo.in_transaction?(),
         {:ok, id} <- owner_id(owner) do
      row = locked(id)
      revision = if row, do: row.revision, else: 0

      if revision == expected do
        {:ok, row, id, if(row, do: row.standing, else: Operation.initial())}
      else
        {:error, :grounding_stale}
      end
    else
      false -> {:error, :pedal_contact}
      {:error, _} = error -> error
    end
  end

  defp lock_revision(_owner, _expected), do: {:error, :grounding_stale}

  defp exact_origin(_data, :fifteenth), do: :ok

  defp exact_origin(data, {:sixteenth, origin}) do
    if SixteenthApproach.active(data) == origin, do: :ok, else: {:error, :pittoning_changed}
  end

  defp exact_origin(data, {:seventeenth, origin, nil, nil}) do
    with :ok <- exact_origin(data, {:sixteenth, origin}) do
      if is_nil(SeventeenthReference.active(data)), do: :ok, else: {:error, :reference_changed}
    end
  end

  defp exact_origin(data, {:seventeenth, origin, reference, source}) do
    case seventeenth_snapshot(data) do
      %{origin: ^origin, reference: ^reference, source: ^source} -> :ok
      %{origin: other} when other != origin -> {:error, :pittoning_changed}
      %{reference: other} when other != reference -> {:error, :reference_changed}
      _ -> {:error, :holding_source_changed}
    end
  end

  defp seventeenth_snapshot(%{"scope" => scope, "lanes" => lanes} = data) do
    %{
      origin: SixteenthApproach.active(data),
      reference: SeventeenthReference.active(data),
      source: get_in(lanes, [scope, "fountain"])
    }
  end

  defp turn_due(nil, _now), do: :unchanged
  defp turn_due(%Standing{due_at: nil}, _now), do: :unchanged

  defp turn_due(%Standing{} = row, now) do
    if DateTime.compare(row.due_at, now) in [:lt, :eq] do
      next = Operation.tick(row.standing, now)
      save(row, row.id, next, row.revision + 1, now)
      :changed
    else
      :unchanged
    end
  end

  defp save(nil, id, data, revision, now) do
    state = %{
      id: id,
      standing: data,
      revision: revision,
      due_at: Operation.next_due(data),
      inserted_at: now,
      updated_at: now
    }

    case Repo.insert_all(Standing, [state], on_conflict: :nothing, returning: true, log: false) do
      {1, [row]} -> row
      {0, _} -> Repo.rollback(:stale)
    end
  end

  defp save(row, _id, data, revision, now) do
    row
    |> Ecto.Changeset.change(
      standing: data,
      revision: revision,
      due_at: Operation.next_due(data),
      updated_at: now
    )
    |> Repo.update!(log: false)
  end

  defp locked(id) do
    Repo.one(from(s in Standing, where: s.id == ^id, lock: "FOR UPDATE"), log: false)
  end

  defp owner_id(owner) do
    if enabled?() do
      CoStewardingProfile.owner(owner)
    else
      {:error, :unavailable}
    end
  end

  defp revision(value) when is_integer(value) and value >= 0, do: {:ok, value}

  defp revision(value) when is_binary(value) and byte_size(value) <= 10 do
    case Integer.parse(value) do
      {number, ""} -> revision(number)
      _ -> {:error, :revision}
    end
  end

  defp revision(_), do: {:error, :revision}

  defp notify(id), do: Phoenix.PubSub.broadcast(PubSub, topic(id), :grounding_changed)
  defp topic(owner), do: "grounding:" <> owner
end
