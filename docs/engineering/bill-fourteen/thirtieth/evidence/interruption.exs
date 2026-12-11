# Run with MIX_ENV=test mix run --no-start against a separately migrated database.
alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Architecture.{CardMotor, FurnishingSurface, TheatreStanding}
alias PublicSituationMachineTurnZero.Grounding.Standing

revision = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^revision = String.trim(head)
database = System.fetch_env!("PSM_TEST_DATABASE")
true = Mix.env() == :test and String.starts_with?(database, "psm_test_bill14_fault_")
^database = Repo.config()[:database]
^database = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")
root = System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT")
{:ok, []} = File.ls(root)
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

Application.put_env(
  :public_situation_machine_turn_zero,
  Repo,
  Keyword.delete(Repo.config(), :pool)
)

Application.put_env(
  :public_situation_machine_turn_zero,
  Repo,
  Keyword.put(Application.fetch_env!(:public_situation_machine_turn_zero, Repo), :log, false)
)

{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)

owner = Ecto.UUID.generate()
cards = fn -> Grounding.diorama_standing(owner).cards end

command = fn operation, params ->
  Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
end

listing = fn ->
  {:ok, %{files: files}} = Grounding.cabinet(owner, :ft)
  files
end

disk = fn -> Path.wildcard(Path.join([root, "*", "*.json"])) |> Map.new(&{&1, File.read!(&1)}) end

stage = fn turn ->
  {:ok, _} = command.("ordinary_text", %{"text" => "Synthetic same words", "turn" => turn})
  {:ok, _} = command.("ordinary_square", %{"index" => 3})
  {:ok, _} = command.("puff_seat", %{})
  current = cards.()
  %{"token" => FurnishingSurface.token(current, FurnishingSurface.ordinary_proposal(current))}
end

{:ok, _} =
  Grounding.command(owner, :ft, %{"action" => "ground", "expected" => 0, "scope" => "personal"})

{:ok, _} = command.("ordinary_aboard", %{})
{:ok, first} = command.("surface_open", stage.("0"))
%{"index" => 1} = TheatreStanding.current_turn(first)
[%{status: :verified, entry: first_entry, material: first_material}] = first_listing = listing.()
first_disk = disk.()
next = stage.("1")
first_row = Repo.get!(Standing, owner)
prior_turn = TheatreStanding.current_turn(cards.())

sql = fn text -> Ecto.Adapters.SQL.query!(Repo, text, []) end

sql.("""
CREATE FUNCTION bill14_abort_filing() RETURNS trigger LANGUAGE plpgsql AS $body$
BEGIN
  RAISE EXCEPTION 'BILL14_DISPOSABLE_FILING_INTERRUPTION';
END
$body$;
""")

sql.("""
CREATE CONSTRAINT TRIGGER bill14_abort_filing AFTER UPDATE ON grounding_stands
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION bill14_abort_filing();
""")

try do
  outcome =
    try do
      command.("surface_open", next)
    rescue
      exception in Postgrex.Error -> {:injected, Exception.message(exception)}
    end

  true = String.contains?(inspect(outcome), "BILL14_DISPOSABLE_FILING_INTERRUPTION")
after
  sql.("DROP TRIGGER bill14_abort_filing ON grounding_stands")
  sql.("DROP FUNCTION bill14_abort_filing()")
end

^first_row = Repo.get!(Standing, owner)
true = prior_turn == TheatreStanding.current_turn(cards.())
^first_listing = listing.()
after_abort = disk.()

[{unregistered_path, unregistered_bytes}] =
  Map.to_list(Map.drop(after_abort, Map.keys(first_disk)))

%{"turn" => 2, "text" => words} = orphan = Jason.decode!(unregistered_bytes)
%{"text" => ^words} = first_material
digest = fn bytes -> :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower) end
true = Path.basename(unregistered_path) == digest.(unregistered_bytes) <> ".json"

{:ok, second} = command.("surface_open", next)
%{"index" => 2} = TheatreStanding.current_turn(second)
[second_entry] = Enum.filter(listing.(), &(&1.entry["turn"] == 2))

%{status: :verified, material: %{"text" => ^words}, entry: %{"digest" => committed_digest}} =
  second_entry

true = second_entry.entry["reference"] != first_entry["reference"]
true = second_entry.entry["material"] != first_entry["material"]
true = Map.take(disk.(), Map.keys(first_disk)) == first_disk
true = Enum.any?(listing.(), &(&1.entry == first_entry))
committed_row = Repo.get!(Standing, owner)
{:error, _} = command.("surface_open", next)
true = committed_row == Repo.get!(Standing, owner)
%{"index" => 2} = TheatreStanding.current_turn(cards.())
last_disk = disk.()

IO.puts(
  Jason.encode!(
    %{
      revision: revision,
      rollback: %{
        prior_row_receipt_and_listing_exact: true,
        unregistered_objects: 1,
        unregistered_turn: orphan["turn"],
        unregistered_bytes: byte_size(unregistered_bytes),
        unregistered_name_matches_digest: true,
        owner_listing_hides_unregistered_object: true
      },
      retry: %{
        committed_count_for_turn_two: 1,
        exact_staged_token_reused: true,
        identical_words_distinct_addresses: true,
        preceding_bytes_and_entry_exact: true,
        committed_bytes_match_aborted_bytes: committed_digest == digest.(unregistered_bytes),
        unregistered_bytes_still_on_disk: last_disk[unregistered_path] == unregistered_bytes,
        total_disk_objects: map_size(last_disk),
        material_replay_refused: true
      }
    },
    pretty: true
  )
)
