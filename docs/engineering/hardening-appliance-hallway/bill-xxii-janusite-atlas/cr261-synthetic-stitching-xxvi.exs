# Detached, test-only appointment. Run from the exact executable in an isolated
# migrated database with the matching private Cabinet. No ordinary route imports this file.
defmodule CR261SyntheticStitching do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    RoomingFashion,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Floatationing.{CageRegarding, Diorama}
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  @database "psm_thirtieth_restep_cr261_xxvi"
  @holding "personal"
  @interface "EIGHT/face/X/3/3/3"
  @office "HOLDING THE LINE"
  @purpose "Trace one exact issued File and return through the selected face"

  def run do
    @database = System.fetch_env!("PSM_DEV_DATABASE")
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", @database)
    app = :public_situation_machine_turn_zero
    Application.put_env(app, :dev_routes, true)
    Logger.configure(level: :warning)
    endpoint = PublicSituationMachineTurnZeroWeb.Endpoint

    Application.put_env(
      app,
      endpoint,
      Keyword.merge(Application.fetch_env!(app, endpoint), server: false, watchers: [])
    )

    {:ok, _} = Application.ensure_all_started(app)
    @database = Repo.config()[:database]

    a = owner()
    b = owner()
    a_file = issue(a, "Forward lesson. Read the first eight authored marks.")
    b_file = issue(b, "Reciprocal lesson. Retain the other authored marks.")
    owners = [a, b]
    snapshot = snapshots(owners)

    reference = CageRegarding.reference(Diorama.build())
    true = Enum.any?(reference.summary["officeAppointments"], &(&1["office"] == @office))

    elections = [
      {a, a_file, b, "EIGHT/3/3/3", "X/-1", ["A", "B"], "A furnishes / B receives"},
      {b, b_file, a, "EIGHT/2/3/3", "X/1", ["B", "A"], "B furnishes / A receives"}
    ]

    for {own, selection, counterpart, address, facing, charts, office} <- elections do
      before = snapshots(owners)
      root = registration(own, selection)

      %{
        turn: 0,
        term: nil,
        files: %{comparison: %{status: "registered", ancestry: [parent, child]}}
      } = root

      true = child.parent == parent.folder and child.antecedent == parent.file
      true = is_binary(child.receipt) and child.turn == 0

      %{files: %{comparison: %{status: "registered", ancestry: []}}} =
        registration(own, base_selection(own))

      %{files: %{comparison: %{status: "held"}}} = registration(counterpart, selection)

      %{files: %{comparison: %{status: "held"}}} =
        registration(own, put_in(selection["descriptor"]["revision"], "stale-fixture-revision"))

      {:ok, frame} = RoomingFashion.frame(cards(own), root.holding, root.owner_scope)
      true = Map.take(frame["anchor"], ~w(door pocket address sequence)) == child.locative

      true =
        Map.take(frame["anchor"], ~w(door pocket address sequence)) ==
          Map.new(root.locative, fn {key, value} -> {Atom.to_string(key), value} end)

      for chart <- charts do
        params = %{
          "census" => reference.summary["sourceDigest"],
          "address" => address,
          "face" => address <> "/face/" <> facing,
          "chart" => chart,
          "direction" => "selected"
        }

        %{status: :ok} = face = CageRegarding.read(params, reference)
        @interface = face.face["interface"]
        [nil, nil, nil] = Enum.map(~w(office seam stitch), &face.face[&1])
        :held = regarded(nil, own, selection, face)

        # Explicit appointment in this isolated process only, after native issuance.
        # HOLDING THE LINE retains a view reference during the read and Return.
        appointment = %{
          owner: root.owner_scope,
          holding: root.holding,
          occurrence: root.occurrence,
          frame: frame["identity"],
          issued: child.receipt,
          file: root.files.comparison.file,
          revision: root.files.comparison.revision,
          term: child.term,
          face: face.face["id"],
          interface: @interface,
          chart: chart,
          basis: face.signed.basis,
          corners: face.signed.corners,
          office: @office,
          stitch: "CR-261 isolated fixture appointment",
          purpose: @purpose,
          authored_extent: [1, 8],
          assent: :fixture_only
        }

        ^before = snapshots(owners)

        :ok = regarded(appointment, own, selection, face)
        :held = regarded(%{appointment | assent: :declined}, own, selection, face)
        :held = regarded(appointment, counterpart, selection, face)
        :held = regarded(%{appointment | issued: parent.receipt}, own, selection, face)
        :held = regarded(%{appointment | frame: "different-fixture-frame"}, own, selection, face)
        :held = regarded(appointment, own, %{selection | "path" => ["garden", "plans"]}, face)

        %{status: :ok} =
          opposite = CageRegarding.read(%{params | "direction" => "reciprocal"}, reference)

        :held = regarded(appointment, own, selection, opposite)
        ^face = CageRegarding.read(params, reference)
        ^root = registration(own, selection)
        ^before = snapshots(owners)
        nil = TheatreStanding.current_turn(cards(own))
        IO.puts("Synthetic exact File and face Return passed · #{office} · chart #{chart}")
      end
    end

    ^snapshot = snapshots(owners)
  end

  # This guard demonstrates the test election only. Grounding is still the sole
  # File read authority and no raw descriptor is sent to the other owner.
  defp regarded(
         %{assent: :fixture_only, office: @office, purpose: @purpose, authored_extent: [1, 8]} =
           a,
         own,
         selection,
         face
       ) do
    with %{files: %{comparison: %{status: "registered", ancestry: [_parent, child]} = f}} = root <-
           registration(own, selection),
         true <-
           a.owner == root.owner_scope and a.holding == root.holding and
             a.occurrence == root.occurrence,
         true <- a.issued == child.receipt and a.term == child.term,
         true <- a.file == f.file and a.revision == f.revision,
         {:ok, frame} <- RoomingFashion.frame(cards(own), root.holding, root.owner_scope),
         true <- a.frame == frame["identity"],
         true <-
           a.face == face.face["id"] and a.interface == face.face["interface"] and
             a.chart == face.chart,
         true <- a.basis == face.signed.basis and a.corners == face.signed.corners do
      :ok
    else
      _ -> :held
    end
  end

  defp regarded(_election, _own, _selection, _face), do: :held

  defp owner do
    id = Ecto.UUID.generate()
    {:ok, %{"id" => @holding}} = Grounding.open_personal(id, :ft)
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    event(id, "inaugural_seat", %{})
    event(id, "inaugural_within", %{"direction" => 1})
    event(id, "inaugural_rooming", %{"door" => door})
    event(id, "inaugural_confirm", %{"lock" => prospect})

    {:ok, token} =
      CoStewardingProfile.claim(
        id,
        "cr261-" <> String.slice(id, 0, 8),
        "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{id: id, token: token}
  end

  defp issue(owner, text) do
    select = base_selection(owner)
    first = issue_child(owner, select, text)
    issue_child(owner, first, text <> " Second descendant.")
  end

  defp issue_child(
         %{token: token} = owner,
         %{"path" => path, "descriptor" => file} = select,
         text
       ) do
    event(token, "ordinary_text", %{"text" => text, "turn" => "0", "draft_source" => select})

    event(token, "ordinary_station", %{
      "count" => 2,
      "predicate" => "seated",
      "effect" => "unbutton",
      "revision" => FurnishingSurface.digest(text)
    })

    {:ok, offer} = Grounding.pocketing_offer(token, @holding, path, file, expected(owner))
    {:ok, pair} = Grounding.furnish_pocketing(token, :ft, offer)
    selected(owner, path ++ [pair["folder"]["id"]], pair["file"]["id"])
  end

  defp base_selection(owner), do: selected(owner, ["garden", "plans"], "garden-log")

  defp selected(%{token: token}, path, id) do
    {:ok, _, file} = Grounding.ordinary_resources(token, @holding, path, id, 0)
    %{"path" => path, "descriptor" => file}
  end

  defp registration(%{token: token} = owner, selected),
    do: Grounding.groundward_registration(token, @holding, expected(owner), selected)

  defp event(owner, operation, data) do
    {:ok, _} = Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
  end

  defp cards(%{token: token}) do
    {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp expected(%{token: token}) do
    {:ok, s} = Grounding.read(token)
    [s["scope"], s["revision"], s["cardMotor"]["sequence"]]
  end

  defp snapshots(owners), do: Enum.map(owners, &Repo.get!(Standing, &1.id))
end

CR261SyntheticStitching.run()
