alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  ContinuityProduction,
  CardMotor,
  CardRelationings,
  InscriptionResolution,
  ProjectioningLaw,
  TerminalBearinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

# Use the saved, disposable CR-190 occurrence. This reader performs no purchase,
# staging, Motor event or consequential action. Login names stay in scratch.
database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = database
^database = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

Application.put_env(:public_situation_machine_turn_zero, :private_machine,
  database: database,
  synthetic_restep: true,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true
)

fixture = System.fetch_env!("EARLINE_CR190_FIXTURE") |> File.read!() |> Jason.decode!()
archive = System.fetch_env!("EARLINE_CR130_FIXTURE") |> File.read!() |> Jason.decode!()

lookup = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  profile = CoStewardingProfile.active(token)
  %{token: token, owner: profile.owner_id}
end

a = lookup.(fixture["a"])
b = lookup.(fixture["b"])
prior_a = lookup.(archive["teacher"])
visitor = lookup.(archive["visitor"])
owners = [b, a, prior_a, visitor]
true = length(Enum.uniq_by(owners, & &1.owner)) == 4
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
saved = Enum.map(owners, row)
holding = "personal"
u = ProjectioningLaw.u13(InscriptionResolution.letters())

%{
  center: [15, 3, 0],
  normalized_center: 0.5,
  nesting_mount: nil,
  actual_return: %{finite_line: nil}
} = u

true = abs(u.historical_return.forward_cut.parameter - 0.6) < 1.0e-9
true = abs(u.historical_return.reverse_cut.parameter - 0.4) < 1.0e-9

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])

readings =
  for {first, owner, other} <- [{"B", b, a}, {"A", a, b}] do
    snapshot = cards.(owner)
    %{"index" => 1, "reciprocalSuccession" => receipt} = TheatreStanding.current_turn(snapshot)
    counter = if first == "B", do: "A", else: "B"

    read = fn chart ->
      ContinuityProduction.source_line(snapshot, holding, chart, owner.token, nil)
    end

    local = read.(first)
    across = read.(counter)
    ^local = read.(first)

    true = local.exact_return == across.exact_return
    true = local.inverse_residual < 1.0e-9

    {:ok, folder, file} =
      Grounding.ordinary_resources(owner.token, holding, ["garden"], "garden-notes", 0)

    true = local.file.id == file["id"] and local.file.revision == file["revision"]
    true = local.file.source == file["source"] and local.file.path == ["garden"]
    "garden" = folder["id"]
    true = local.authored_revision == receipt["revision"]
    true = local.material == receipt["material"]
    origin = CardMotor.originating_bar(snapshot, first, nil)
    true = origin.turn == 1 and origin.term == local.authored_revision

    true =
      norm(sub(CardRelationings.native_point(origin.zero.ground, first), [3, 0, -3])) < 1.0e-9

    nil = ContinuityProduction.source_line(snapshot, holding, first, other.token, nil)
    nil = ContinuityProduction.source_line(snapshot, "other", first, owner.token, nil)

    {:error, :resource} =
      Grounding.ordinary_resources(owner.token, holding, ["garden"], "garden-notes", 0,
        revision: "stale"
      )

    %{
      filed: %{intervals: [_, _, _, _, _], developed: full},
      interval: [0, prefix],
      intervals: [span],
      mark_distance_binding: nil
    } = local.course

    true = abs(prefix - span.extent) < 1.0e-9

    true =
      norm(
        sub(
          CardRelationings.native_point(span.point, first),
          CardRelationings.native_point(hd(across.course.intervals).point, counter)
        )
      ) < 1.0e-9

    %{"contacts" => [], "nearest" => %{residual: gap}} = local.regarding.bar
    %{lexical_address: 14, binding: nil} = e = local.regarding.e14
    true = Map.get(e, :segment_addresses) == nil

    baseline = String.trim(build)

    case baseline do
      "1c14a0d00bdc383b69f250a23ddd0e4634d78df7" ->
        %{lexical_address: 17, bar_binding: nil} = local.regarding.additional_u

        [
          %{glyph: "0", office: "HEAD OF STRING", reference: head},
          %{glyph: "I", office: "TAIL OF STRING", reference: tail}
        ] = local.interim

        [peer_head, peer_tail] = across.interim

        for {endpoint, reciprocal, native} <- [
              {head, peer_head.reference, get_in(receipt, ~w(headTail head projected point))},
              {tail, peer_tail.reference, get_in(receipt, ~w(headTail tail point))}
            ] do
          true = norm(sub(CardRelationings.native_point(endpoint, first), native)) < 1.0e-9
          true = norm(sub(CardRelationings.native_point(reciprocal, counter), native)) < 1.0e-9
        end

        true =
          get_in(receipt, ~w(stringingCustody chaining terminal)) ==
            get_in(receipt, ~w(headTail tail point))

        %{
          phase: %{carried: 0, prepared: nil},
          seventh: nil,
          authored_mark_point: nil,
          receiver_27: nil
        } = local.succession

      "897b04f660e37d99ee05ad5ded0bf4c4739d99ea" ->
        false = Map.has_key?(local, :interim)
        false = Map.has_key?(local, :succession)
    end

    %{
      first: first,
      authored_marks: length(local.marks),
      # Saved identifiers are from the disposable synthetic fixture.
      identity: local.exact_return,
      groundward: origin.zero.ground,
      bar_endpoints: origin.bar.working.endpoints,
      receiver_reference: local.course.receiver_reference,
      archived_receipt: Map.take(receipt, ~w(aperture bearing)),
      prefix: prefix,
      full: full,
      bar_miss: gap,
      inverse: local.inverse_residual,
      temporary_references: Map.get(local, :interim)
    }
  end

true = hd(readings).authored_marks == 56 and List.last(readings).authored_marks == 33
true = Enum.all?(readings, &(abs(&1.bar_miss - 2.209895336159) < 1.0e-9))
nil = TheatreStanding.current_turn(cards.(visitor))
nil = ContinuityProduction.source_line(cards.(visitor), holding, "B", visitor.token, nil)
%{previous: %{tail: pin}, pin: pin, purchase_from: pin} = AcquiredTail.read(cards.(prior_a), "A")

%{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil, landing_receipt: nil} =
  TerminalBearinging.read(cards.(prior_a))

^saved = Enum.map(owners, row)

evidence = %{
  build: String.trim(build),
  owners: readings,
  prior_tail_to_pin: pin,
  exact_grounding_rows: length(saved)
}

if output = System.get_env("EARLINE_CR191_OUTPUT"),
  do: File.write!(output, Jason.encode!(evidence))

IO.inspect(
  %{
    build: String.trim(build),
    owners: readings,
    prior_tail_to_pin: pin,
    exact_grounding_rows: length(saved)
  },
  label: "CR-191 Tail B"
)
