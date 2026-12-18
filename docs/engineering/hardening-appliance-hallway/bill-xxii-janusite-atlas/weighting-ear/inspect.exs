# Run from Gobbs's exact executable with MIX_ENV=test mix run --no-start
# INSPECT_EXS PATH_TO_EXISTING_ATLAS_OPERANDS_JSON
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestScene,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  ResoundingReadiness,
  SensoryRegarding,
  TraversalingPurchase
}

[prior_path] = System.argv()
prior = prior_path |> File.read!() |> Jason.decode!()

check = fn condition, label ->
  unless condition, do: raise("Unexpected native result: " <> label)
end

reference = TraversalingPurchase.medium()

round_trips =
  for key <- ~w(seat sacral soundCup groundward), into: %{} do
    a = Map.fetch!(reference, key)
    b = CardRelationings.point(a, "B")
    recovered = CardRelationings.native_point(b, "B")
    residual = Enum.zip_with(a, recovered, &abs(&1 - &2)) |> Enum.max()
    check.(residual < 1.0e-9, key <> " reciprocal inverse")
    {key, %{a: a, b: b, residual: residual}}
  end

source_map = Map.new(AtRestScene.read().things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(source_map)
readiness = ResoundingReadiness.read(CardMotor.initial())
check.(is_nil(instrument.piton.mount), "Bar/PITON mount")
check.(is_nil(readiness.bar.mounting), "WHAT-FOR Bar mounting")
check.(is_nil(readiness.cloth.fitted_support), "fitted Cupping support")
check.(is_nil(readiness.twist.supported_cup), "supported Cup")

offices = ClosingFraming.offices() |> Map.new(&{&1.key, &1})
ceiling = offices["acquiredCeiling"]
floor = offices["approachingFloor"]

for chart <- [:a, :b] do
  c = Map.fetch!(ceiling, chart)
  f = Map.fetch!(floor, chart)
  check.(c.center == f.center, "closure/approach center")
  check.(Enum.sort(c.corners) == Enum.sort(f.corners), "common six-square corners")
  check.(Enum.zip_with(c.normal, f.normal, &+/2) == [0, 0, 0], "opposed normals")
end

sound = prior |> Map.fetch!("bounded_ON_ON_sounding") |> Map.fetch!("reference_440_hz")
d = Map.fetch!(sound, "chord")
l = Map.fetch!(sound, "developed")
q = (l - d) / 2
zero = SensoryRegarding.ratio(d, l, 0)
mid = SensoryRegarding.ratio(d, l, q)
max_extent = SensoryRegarding.ratio(d, l, l - d)
outside = SensoryRegarding.ratio(d, l, l - d + 0.01)
{:ok, preview} = AtRestOnOn.comparison(mid, %{hz: 440, level: 0.10})
{:ok, silent_level} = AtRestOnOn.comparison(mid, %{hz: 440, level: 0})
{:error, boundary_refusal} = AtRestOnOn.comparison(mid, %{hz: 80, level: 0.10})
{:error, zero_refusal} = AtRestOnOn.comparison(zero, %{hz: 440, level: 0.10})
check.(is_nil(outside) and is_nil(preview["secure"]), "bounded comparison and absent secure purchase")

result = %{
  reference: %{
    reciprocal_points: round_trips,
    medium: reference["standing"],
    hips: reference["hips"],
    mounted_load: nil
  },
  signed_framing: offices,
  prepared_bar: %{
    endpoints: instrument.bar.endpoints,
    center: instrument.bar.center,
    middle: instrument.bar.what_for.middle,
    piton_mount: instrument.piton.mount,
    what_for_mount: readiness.bar.mounting
  },
  cupping: %{
    fitted_support: readiness.cloth.fitted_support,
    supported_cup: readiness.twist.supported_cup,
    scope: readiness.cloth.disposition
  },
  harmonic: %{
    zero: zero,
    midpoint: preview,
    maximum: max_extent,
    outside: outside,
    zero_refusal: zero_refusal,
    lower_frequency_refusal: boundary_refusal,
    silent_level_endpoint: silent_level["endpoint"],
    operative_tone: nil
  }
}

IO.puts(Jason.encode!(result, pretty: true))
