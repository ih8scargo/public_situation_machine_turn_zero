alias PublicSituationMachineTurnZero.Architecture.{AuthoredMarkAddresses, SameMaterialSource}

"psm_thirtieth_restep_gobbs_cr201_cr206_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
scratch = System.fetch_env!("GOBBS_CONJOINT_SCRATCH")
region = %{"pocket" => "rooming:pretend/01/pocketing/02", "holding" => "synthetic"}
source = %{"descriptor" => %{"id" => "cr206-control", "revision" => "synthetic"}, "path" => []}
prior = AuthoredMarkAddresses.revise("FOR", nil, region, source)
retry = AuthoredMarkAddresses.revise("FOR", prior, region, source)
equal_count = AuthoredMarkAddresses.revise("FAR", prior, region, source)
extended = AuthoredMarkAddresses.revise("FORU", prior, region, source)
%{extent: 3, digest: old_seal} = SameMaterialSource.reserve(prior)
%{extent: 3, digest: ^old_seal} = SameMaterialSource.reserve(retry)
%{extent: 3, digest: changed_seal} = SameMaterialSource.reserve(equal_count)
true = changed_seal != old_seal and equal_count["revision"] != prior["revision"]
nil = SameMaterialSource.reserve(%{equal_count | "revision" => prior["revision"]})
%{extent: 4} = SameMaterialSource.reserve(extended)
true = Enum.take(extended["marks"], 3) == prior["marks"]
old_identity = hd(prior["marks"])["identity"]
duplicate = update_in(prior, ["marks", Access.at(1), "identity"], fn _ -> old_identity end)
nil = SameMaterialSource.reserve(duplicate)

File.write!(
  Path.join(scratch, "mark-controls.json"),
  Jason.encode!(%{
    exact_retry: true,
    equal_count_different_term_and_seal: true,
    stale_term_refused: true,
    duplicate_occurrence_refused: true,
    one_new_mark_reserved: true,
    prior_marks_unchanged: true
  })
)

Code.require_file("../cr201/native.exs", __DIR__)
