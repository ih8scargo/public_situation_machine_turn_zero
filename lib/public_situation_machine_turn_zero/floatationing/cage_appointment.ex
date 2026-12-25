defmodule PublicSituationMachineTurnZero.Floatationing.CageAppointment do
  @moduledoc "Read an expressly appointed directed face against the current owner-local issued File."

  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, RoomingFashion}
  alias PublicSituationMachineTurnZero.Grounding

  @interface "EIGHT/face/X/3/3/3"
  @faces ~w(EIGHT/3/3/3/face/X/-1 EIGHT/2/3/3/face/X/1)

  def preview(%{status: :ok, face: face, signed: signed, chart: chart}, action, context, offices)
      when action in ["preview", "open", "return"] do
    if face["id"] in @faces and face["interface"] == @interface do
      candidate = %{
        face: face["id"],
        interface: @interface,
        chart: chart,
        origin: signed.origin,
        basis: signed.basis,
        corners: signed.corners,
        purpose: "Read the appointed own issued descendant through the selected directed face.",
        status: :unappointed
      }

      read_appointment(context, face, action, candidate, offices)
    else
      %{status: :different_face}
    end
  end

  def preview(_, _, _, _), do: %{status: :unavailable}

  defp read_appointment(
         %{owner: owner, holding: holding, expected: expected, cards: cards},
         face,
         action,
         candidate,
         offices
       ) do
    with true <- AtRestRestep.synthetic?(),
         %{
           face: appointed,
           office: office,
           stitch: stitch,
           relation: relation,
           selection: selection,
           authored: authored,
           frame: frame_id,
           receipt: receipt,
           extent: extent,
           assented: true
         } <- elected(owner, face["id"]),
         true <- (appointed == face and office in offices) || :changed_appointment,
         %{turn: 0, holding: ^holding, owner_scope: scope, files: %{comparison: file}} <-
           Grounding.groundward_registration(owner, holding, expected, selection),
         %{status: "registered", revision: ^authored, ancestry: [_ | _] = ancestry} <- file,
         %{receipt: ^receipt, locative: locative} <- List.last(ancestry),
         {:ok, %{"identity" => ^frame_id, "anchor" => anchor}} <-
           RoomingFashion.frame(cards, holding, scope),
         true <- Map.take(anchor, ~w(door pocket address sequence)) == locative do
      candidate
      |> Map.merge(%{
        status: if(action == "open", do: :open, else: :available),
        office: office,
        stitch: stitch,
        relation: relation,
        extent: extent,
        scope: "Explicit isolated synthetic appointment · read and Return",
        rooming: locative["door"],
        term: nil,
        turn: 0,
        issued_depth: length(ancestry)
      })
      |> maybe_file(action, file, ancestry, receipt)
    else
      false -> candidate
      nil -> candidate
      _ -> %{candidate | status: :source_refused}
    end
  end

  defp elected(owner, face) do
    app = :public_situation_machine_turn_zero
    appointments = Application.get_env(app, :cr261_synthetic_face_appointments, %{})

    with %{} = profile <- Grounding.CoStewardingProfile.active(owner) do
      get_in(appointments, [profile.owner_id, face])
    else
      _ -> nil
    end
  end

  defp maybe_file(candidate, "open", file, ancestry, receipt) do
    Map.put(candidate, :file, %{
      revision: file.revision,
      reference: file.file,
      folder: file.folder,
      receipt: receipt,
      ancestry: Enum.map(ancestry, &Map.take(&1, [:folder, :parent, :receipt, :turn]))
    })
  end

  defp maybe_file(candidate, _, _, _, _), do: candidate
end
