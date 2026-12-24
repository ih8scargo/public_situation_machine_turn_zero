alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Architecture.TerminalBearinging
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

"psm_thirtieth_restep_gobbs_bars_yt_cr182_local_two" = Repo.config()[:database]
fixture = System.fetch_env!("EARLINE_CR201_SAVED_PIN")
%{"chain" => name} = fixture |> File.read!() |> Jason.decode!()
{:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
id = CoStewardingProfile.active(token).owner_id
saved = Repo.get!(Standing, id, log: false)
cards = Grounding.diorama_standing(token).cards
transfer = TerminalBearinging.read(cards)
1 = transfer.terminal["turn"]
2 = transfer.head["turn"]
nil = transfer.mounted_terminal
true = transfer.charts["A"].head == transfer.charts["A"].terminal
true = transfer.charts["B"].head == transfer.charts["B"].terminal
^saved = Repo.get!(Standing, id, log: false)

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
output = %{build: String.trim(revision), scope: "previously saved CR-182 Head A fixture",
  exact_row: true, terminal: transfer.terminal, head: transfer.head,
  charts: transfer.charts, mounted_terminal: transfer.mounted_terminal,
  landing_receipt: transfer.landing_receipt, same_occurrence_hailing: nil}
File.write!(System.fetch_env!("EARLINE_CR201_PIN_OUTPUT"), Jason.encode!(output, pretty: true))
