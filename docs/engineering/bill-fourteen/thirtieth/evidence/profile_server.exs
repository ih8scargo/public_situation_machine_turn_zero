# Run instead of the native launcher, from its clean exact checkout.
# This appends measurements only to a disposable local file.
alias PublicSituationMachineTurnZero.Architecture.{
  FurnishingSurface,
  OrdinaryContext,
  OrdinarySurfacing,
  OriginatingStanding,
  RibbonSection,
  SeatedSection
}

native = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
^native = System.fetch_env!("EIGHTEENTH_EXPECT_BUILD")
target = System.fetch_env!("BILL14_SERVER_JSONL")

owners = [
  {OrdinaryContext, :prepare, 3},
  {FurnishingSurface, :ordinary_proposal, 2},
  {OrdinarySurfacing, :read, 6},
  {OriginatingStanding, :read, 0},
  {OriginatingStanding, :table, 2},
  {SeatedSection, :read, 5},
  {RibbonSection, :read, 8}
]

Code.require_file("scripts/eighteenth-responsive-private.exs")

owners =
  for {m, f, a} = mfa <- owners, Code.ensure_loaded?(m), function_exported?(m, f, a) do
    1 = :erlang.trace_pattern(mfa, true, [:local, :call_count])
    {mfa, Enum.join([m, f, a], "/")}
  end

events =
  for phase <- [:start, :stop],
      kind <- [:handle_event, :render],
      do: [:phoenix, :live_view, kind, phase]

:ok =
  :telemetry.attach_many(
    "bill14-disposable-measurement",
    events,
    fn
      [_, _, kind, phase], measure, meta, _ ->
        if meta.socket.view == PublicSituationMachineTurnZeroWeb.HumanApplianceLive do
          counts =
            for {mfa, name} <- owners, into: %{} do
              {:call_count, count} = :erlang.trace_info(mfa, :call_count)
              {name, count}
            end

          elapsed =
            if measure[:duration],
              do: System.convert_time_unit(measure.duration, :native, :microsecond) / 1000

          File.write!(
            target,
            [
              Jason.encode!(%{
                time: System.system_time(:microsecond) / 1000,
                phase: phase,
                kind: kind,
                event: meta[:event],
                pid: inspect(self()),
                server_ms: elapsed,
                counts: counts
              }),
              "\n"
            ],
            [:append]
          )
        end
    end,
    nil
  )
