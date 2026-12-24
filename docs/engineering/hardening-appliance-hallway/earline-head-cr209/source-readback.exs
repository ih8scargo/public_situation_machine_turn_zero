# Recompute independently on the signed material and accepted Harbor records.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCornering,
  CardRelationings,
  ProjectioningLaw
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"53aab6d4c81319f8a71832d7160f92e9923c928f" = String.trim(revision)
epsilon = 1.0e-9
read = fn key -> System.fetch_env!(key) |> File.read!() |> Jason.decode!() end
owned = read.("EARLINE_ACQUIRED_READBACK")
connected = read.("EARLINE_CONNECTED_READBACK")
law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
{:error, requirements} = ProjectioningLaw.require_integrated(law)
5 = length(requirements)
nil = law.extent_correspondence.ordered_signed_measure

# Plane distance is affine along each exact native linear Road segment.
# Endpoint maxima bound every intermediate point on that segment.
support_test = fn path, table ->
  cuts =
    for {[from, toward], index} <- Enum.with_index(Enum.chunk_every(path, 2, 1, :discard), 1),
        {side, face} <- [lower: table.lower, upper: table.upper] do
      signed_distance = &dot(sub(&1, face.plane), table.normal)
      start = signed_distance.(from)
      stop = signed_distance.(toward)
      middle = signed_distance.(scale(add(from, toward), 0.5))
      true = abs(middle - (start + stop) / 2) < epsilon
      true = max(start, stop) < 0

      %{
        segment: index,
        face: side,
        endpoints: [from, toward],
        signed_start: start,
        signed_midpoint: middle,
        signed_end: stop,
        greatest_signed_distance: max(start, stop),
        plane_cut: nil
      }
    end

  maxima =
    Map.new([:lower, :upper], fn face ->
      {face,
       cuts
       |> Enum.filter(&(&1.face == face))
       |> Enum.map(& &1.greatest_signed_distance)
       |> Enum.max()}
    end)

  %{segments: cuts, closest_plane_approach: maxima}
end

workshop =
  for chart <- ~w(A B), into: %{} do
    {:ok, u13} = ProjectioningLaw.workshop_projection(law, chart)
    true = u13.forward.inside and u13.reverse.inside
    true = u13.forward.signed > 0 and u13.reverse.signed < 0
    {chart, Map.take(u13, [:id, :source, :center, :forward, :reverse, :return_toward_here])}
  end

ledger =
  for %{"side" => owner, "records" => records} <- Enum.take(connected, 2),
      {chart, record} <- records,
      into: %{} do
    held = owned[owner]
    source = held["lines"][chart]
    turn = held["phase"]
    through = record["centerThrough"]
    acquired = through["retained"]
    prospective = through["prospective"]
    actual = held["authored_ends"][chart]
    "qualified" <> _ = String.replace_prefix(acquired["phase"], "recorded · ", "")
    1 = acquired["turn"]
    2 = prospective["turn"]
    1 = turn["prepared"]["preceding"]
    true = turn["prepared"]["draft_revision"] != source["term"]
    unindexed = turn["unindexed_read"]
    true = unindexed["term"] == turn["prepared"]["draft_revision"]
    true = unindexed["turn"] + 1 == prospective["turn"]
    true = unindexed["road"]["interval"] == prospective["interval"]
    true = abs(unindexed["road"]["developed"] - prospective["developed"]) < epsilon
    nil = unindexed["resolutioning"]["supported_accommodation"]
    true = actual["term"] == source["term"] and actual["turn"] == 1
    true = actual["inverse_error"] < epsilon
    nil = actual["mounted_thickness"]

    [%{"office" => "HEAD OF STRING"} = head, %{"office" => "TAIL OF STRING"} = tail] =
      source["head_tail"]

    true = norm(sub(List.last(acquired["path"]), tail["reference"])) < epsilon
    true = acquired["interval"] == source["prefix"]
    nil = source["held_lexical_e"]["binding"]
    nil = source["e_lines"]
    nil = record["conjointOag"]["terminal"]["pinning"]["support"]
    nil = through["cob"]["parameter"]
    nil = through["cob"]["cushioning"]
    signed = Enum.map(source["native_path"], &CardRelationings.point(&1, chart))
    true = Enum.zip_with(signed, acquired["path"], &norm(sub(&1, &2))) |> Enum.max() < epsilon
    true = Enum.reverse(acquired["path"]) == acquired["reciprocal_path"]

    [first, held_end] = source["prefix"]
    acquired_extent = held_end - first
    half_shortfall = 0.5 - acquired_extent
    true = half_shortfall > 0
    [same_owner_pin | _] = through["acquiredPinning"]["endpoints"]
    true = norm(sub(same_owner_pin, held["phase"]["tail_course"][chart]["pin"])) < epsilon

    true = first == 0
    start_of_prefix = hd(signed)
    edges = Enum.chunk_every(signed, 2, 1, :discard)

    {prefix_tail, _} =
      Enum.reduce_while(edges, {[start_of_prefix], held_end}, fn [a, b], {points, distance} ->
        extent = norm(sub(b, a))

        if distance <= extent do
          endpoint = add(a, scale(sub(b, a), distance / extent))
          {:halt, {[endpoint | points], 0}}
        else
          {:cont, {[b | points], distance - extent}}
        end
      end)

    signed_prefix = Enum.reverse(prefix_tail)
    water = AtRestCornering.water_table(chart)
    forward = support_test.(signed, water)
    reverse = support_test.(Enum.reverse(signed), water)
    true = forward.closest_plane_approach == reverse.closest_plane_approach
    acquired_prefix = support_test.(signed_prefix, water)
    section_points = Enum.flat_map(actual["faces_and_toes"], & &1)

    section_lower_signed =
      section_points |> Enum.map(&dot(sub(&1, water.lower.plane), water.normal)) |> Enum.max()

    head_to_prepared_post =
      sub(record["letterClosure"]["trial"]["post_center"], head["reference"])

    physical = turn["stringing"]["stringing"]
    nil = physical["physicalIssue"]
    nil = physical["physicalGather"]

    %{"center" => actual_center, "phase" => "recorded"} = through["cob"]["comparison"]["actual"]

    %{"center" => prepared_center, "phase" => "prepared"} =
      through["cob"]["comparison"]["pretend"]

    true = norm(sub(actual_center, prepared_center)) < epsilon

    ray_counts =
      for family <- ["five", "screen"], into: %{} do
        rays =
          Enum.flat_map(through["galleryMatrix"], fn row ->
            Enum.map(row["rows"], & &1[family])
          end)

        40 = length(rays)

        cuts =
          Enum.count(rays, fn ray ->
            near = ray["near"]["forward"]

            is_number(near["parameter"]) and near["parameter"] > 0 and
              near["parameter"] <= 1 + epsilon and
              String.starts_with?(near["status"], "interior")
          end)

        {family, cuts}
      end

    {"#{owner}/#{chart}",
     %{
       signed_source: %{
         term: source["term"],
         file: source["file"],
         material: held["accepted_line"]["material"],
         pocket: source["pocket"],
         address: source["address"],
         acquired_road: source["registration"],
         prepared_term: turn["prepared"]["draft_revision"],
         preceding_turn: turn["prepared"]["preceding"]
       },
       head: head,
       tail: tail,
       body: Map.take(actual, ~w(seat sacral basis center normal inverse_error)),
       own_retained_course: acquired,
       prepared_trial_course: prospective,
       prepared_source_read: unindexed,
       prepared_reuses_acquired_road_registration:
         unindexed["road"]["registration"] == source["registration"],
       elevation: through["cob"],
       gallery_near_cuts: ray_counts,
       law: %{
         e_allocation: %{full: 1.0, here: 0.5, over_across: 0.5},
         material_e14: nil,
         conditional_half_shortfall: half_shortfall,
         qualified_e14_interval: nil,
         actual_head_to_prepared_post_delta: head_to_prepared_post,
         actual_head_to_prepared_post_extent: norm(head_to_prepared_post),
         prepared_post_to_e25: record["letterClosure"]["trial"]["separation"]
       },
       first_measured_boundary: %{
         table: water,
         forward: forward,
         reverse: reverse,
         acquired_prefix: acquired_prefix,
         signed_prefix: signed_prefix,
         registered_section_closest_lower: section_lower_signed,
         filed_material_section:
           Map.take(actual, ~w(registration faces_and_toes mounted_thickness)),
         model:
           "Exact acquired Road centerline, plus registered section identity. Mounted section sweep is unavailable.",
         mounted_contact: nil
       },
       account: %{
         unit: "EX-TENT",
         phase: "filed acquired /02 computational occurrence",
         acquired_interval: source["prefix"],
         developed: acquired["developed"],
         chord: acquired["chord"],
         developed_minus_chord: acquired["developed"] - acquired["chord"],
         unheld_filed_suffix: acquired["developed"] - held_end,
         appointment: physical["extent"],
         material_issue: nil,
         paid_out: nil,
         gathered: nil,
         returned: nil,
         secured: nil,
         remaining: nil,
         spatial_mark_shortfall: source["mark_airplane"]["shortfall"]
       }
     }}
  end

4 = map_size(ledger)

for side <- ~w(a b) do
  a = ledger["#{side}/A"]
  b = ledger["#{side}/B"]
  true = abs(a.account.developed - b.account.developed) < epsilon
  true = a.gallery_near_cuts == %{"five" => 5, "screen" => 11}
  true = b.gallery_near_cuts == a.gallery_near_cuts

  for face <- [:upper, :lower] do
    left = a.first_measured_boundary.forward.closest_plane_approach[face]
    right = b.first_measured_boundary.forward.closest_plane_approach[face]
    true = abs(left - right) < epsilon
  end
end

File.write!(
  System.fetch_env!("EARLINE_SOURCE_READBACK"),
  Jason.encode!(
    %{
      owned_occurrence: ledger,
      native_law_refusals: requirements,
      signed_u13_workshop: workshop,
      signed_metric_measure: nil
    },
    pretty: true
  ) <> "
"
)
