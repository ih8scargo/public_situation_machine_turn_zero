# Geometric readback of a published synthetic receipt. No application start,
# login, invitation issue, Harbor mutation or material election.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob,
  AtRestScene,
  CardRelationings,
  ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

[packet_path, output_path] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"83f6d13de4b16155d486600b68b6d30a748a1427" = build = String.trim(head)
contents = File.read!(packet_path)
packet = Jason.decode!(contents)
proof = packet["authorized_hailing_center_return"]
receipt = "d51901bef115afb2b41f867952aafabdea509c4cab38a8cf4bc428182bf1ec4b"
^receipt = proof["exact_hailing"]
^receipt = proof["native_return"]["exact_receipt_registration"]
"returned" = proof["native_return"]["response"]
[1, 0] = proof["before_and_after_turns"]

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
plane = ProjectioningManifold.reliable()["monitor"]["corners"]
epsilon = 1.0e-9

cut = fn chart, from, toward ->
  corners = Enum.map(plane, &CardRelationings.point(&1, chart))

  case ProjectioningManifold.incidence(corners, from, sub(toward, from)) do
    nil ->
      %{plane_parameter: nil, finite_segment: false}

    hit ->
      %{
        plane_parameter: hit.parameter,
        point: hit.point,
        in_face: hit.inside,
        finite_segment: hit.inside and hit.parameter >= 0 and hit.parameter <= 1
      }
  end
end

charts =
  Map.new(~w(B A), fn chart ->
    stage = proof["stages"][chart]
    ^receipt = stage["exact_directed_receipt"]
    0 = stage["turn"]
    nil = stage["acquisition"]
    [_, _, _] = center = stage["center"]["point"]

    params = %{
      "target" => "projectioning-crossing",
      "chart" => chart,
      "side" => "left",
      "pose" => "filed",
      "pivot" => 0
    }

    local = AtRestEmbodiedCob.read(sources, %{}, params)
    nil = AtRestEmbodiedCob.read(sources, %{}, %{params | "target" => "hailing"})
    nil = AtRestEmbodiedCob.read(sources, %{}, %{params | "target" => "center"})
    ^local = AtRestEmbodiedCob.read(sources, %{}, Map.put(params, "registration", receipt))
    :visual_regarding = local.receiving.modality
    via = local.receiving.via
    eye = local.receiving.toward
    true = norm(sub(local.receiving.from, center)) > epsilon

    {chart,
     %{
       center: center,
       center_native: stage["center"]["native"],
       six_computational_cut: stage["six"]["cut"]["hit"],
       actual_visual: local.receiving,
       candidate_only: %{
         scope:
           "Use the staged CENTER as the source of the existing visual path through B's pointer and Eye",
         points: [center, via, eye],
         from_center_to_pointer: cut.(chart, center, via),
         from_pointer_to_eye: cut.(chart, via, eye),
         unchanged_body_vector: sub(eye, via)
       }
     }}
  end)

true =
  norm(sub(charts["A"].center, CardRelationings.native_point(charts["B"].center, "B"))) < epsilon

path_inverse_residual =
  Enum.zip_with(charts["A"].candidate_only.points, charts["B"].candidate_only.points, fn a, b ->
    norm(sub(a, CardRelationings.native_point(b, "B")))
  end)
  |> Enum.max()

true = path_inverse_residual < epsilon

false = charts["B"].candidate_only.from_center_to_pointer.finite_segment
false = charts["B"].candidate_only.from_pointer_to_eye.finite_segment
true = File.read!(packet_path) == contents

result = %{
  source_build: build,
  immutable_prior: %{
    return: "24583fef27b775a9ad92aa4801c33da3ea7bfee5",
    receipt_registration: receipt,
    exact_receipt_returned: true,
    issuing_term: proof["issuing_term"],
    receiving_term_hash: proof["receiving_term_hash"],
    recipient_frame_hash: proof["owner_local_frame_hash"],
    recipient_file_hash: proof["owner_local_file_hash"],
    turns: proof["before_and_after_turns"],
    preserved_input: true
  },
  actual_producer_accepts_center_or_hailing_target: false,
  actual_producer_consumes_registration: false,
  exact_fixture_scope:
    "Prior authenticated receipt carried from immutable public evidence. Geometry replay only.",
  charts: charts,
  candidate_path_inverse_residual: path_inverse_residual,
  mounted: nil,
  material_turn: nil,
  no_application_or_harbor_mutation: true
}

File.write!(output_path, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
