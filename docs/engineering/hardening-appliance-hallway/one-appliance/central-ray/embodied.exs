alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  EmbodiedRegarding,
  NinthPerch,
  StringingStanding,
  TwoZeroLocalities,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

build = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
[evidence_root] = System.argv()
{actual_build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(actual_build)
body_path = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
{body_bytes, 0} = System.cmd("git", ["show", "#{build}:#{body_path}"])
body = Jason.decode!(body_bytes)
ray_packet = Jason.decode!(File.read!(Path.join(evidence_root, "results.json")))
true = ray_packet["build"] == build
read = fn chart -> TwoZeroLocalities.read("origins", chart, nil) end
[a, b] = Enum.map(["A", "B"], read)
pose = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
atlas = VolumetricStanding.registration()
stringing = StringingStanding.read(atlas["axial"], atlas["crossing"], nil)
perch = NinthPerch.read()
{:ok, open_optics} = Map.fetch(perch.optics, :eye)

signed = fn point ->
  reciprocal = CardRelationings.point(point, "B")
  %{a: point, b: reciprocal, residual: norm(sub(point, CardRelationings.native_point(reciprocal, "B")))}
end

segment = fn from, toward ->
  delta = sub(toward, from)
  %{a: delta, b: sub(CardRelationings.point(toward,"B"), CardRelationings.point(from,"B")),
    length: norm(delta)}
end

landmarks = body["landmarks"]
eye = pose["eye"]["origin"]
screen = a.transverse.issue_monitor.native
mouth = landmarks["mouth"]
neck = landmarks["neck"]
chest = landmarks["chest"]
seat = pose["seat"]
sacral = pose["sacral"]
flat = a.transverse.ninth_flat.native
glass = ray_packet["common_center"]["glass_A"]
lower_left = a.transverse.monitor.lower_left.native
cage = a.transverse.cage.center.native
nozzle_reference = a.machine.table_reference.native
full_offset = a.transverse.pocket.full_two_offset
ninth_center_read = NinthPerch.reciprocal_regard()
historical = ray_packet["optics"]["Sixteenth seated issuance"]
ordinary = ray_packet["optics"]["ordinary fixed Eye"]

packet = %{
  build: build,
  body_source: %{path: body_path, sha256: Base.encode16(:crypto.hash(:sha256, body_bytes), case: :lower)},
  offices: %{human: stringing["unVanishing"]["origin"], machine: a.machine.office,
             letter: "Originating lower-left Letter at ZERO,ZERO in its ordered screen Presentationing",
             central: "Seated issuance to the stock screen center, XT TO XT from XT TOWARD YT",
             ninth: perch.source},
  landmarks: Map.new(%{seat: seat, sacral: sacral, chest: chest, mouth: mouth, neck: neck, eye: eye,
                       glass: glass, screen: screen, stock_lower_left: lower_left, cage: cage,
                       nozzle_reference: nozzle_reference, ninth_flat: flat},
                    fn {key, point} -> {key, signed.(point)} end),
  body: %{hip: signed.(landmarks["hip"]), left_hip: signed.(landmarks["Lhip"]),
          right_hip: signed.(landmarks["Rhip"]), pivot_axis: stringing["unVanishing"]["pivotAxis"],
          screen_from_seat: segment.(seat, screen), screen_from_sacral: segment.(sacral, screen),
          screen_from_chest: segment.(chest, screen), screen_from_mouth: segment.(mouth, screen),
          screen_from_eye: segment.(eye, screen), mouth_from_chest: segment.(chest, mouth),
          nozzle_from_chest: segment.(chest, nozzle_reference), nozzle_from_mouth: segment.(mouth, nozzle_reference),
          cage_from_chest: segment.(chest, cage), ninth_from_screen: segment.(screen, flat)},
  letter: %{local: [-1,-1,0], readdressed: [0,0], local_length: :math.sqrt(2),
            stock_lower_left_extent: a.transverse.monitor.offset,
            full_two: full_offset, finite_pocket: a.transverse.pocket.finite_offset},
  regarding: %{historical: historical, ordinary: ordinary, ninth_readable: perch.readable,
               ninth_optics: %{eye: open_optics, reverse: perch.optics.reciprocal_eye,
                               light: perch.optics.aimed_light},
               ninth_chart: ninth_center_read},
  consumers: %{a: a, b: b, embodied: Map.take(pose, ~w(degrees axis eye cross reReferencedPlane flatMonitor camera)),
               independent_stringing: Map.take(stringing["axialPresentation"], ~w(embodiedToAxialTransform fittedAssembly))},
  current_phase: "Existing read-only register; ordinary reversible Regarding and historical native incidence",
  return_scope: "Source-address round trips in A/B; exact connected SHAKING OFF and reconnect inherited from Gobbs and EARLINE",
  custody: "Read-only native modules and Git blobs. No Holding writes. The in-process data is discarded."
}

verify = fn candidate ->
  checks = [
    {candidate.offices == packet.offices, :source_office_substitution},
    {candidate.letter == packet.letter, :letter_offset_or_metric_substitution},
    {candidate.regarding.historical == historical and candidate.regarding.ordinary == ordinary,
     :regarding_frame_substitution},
    {candidate.regarding.ninth_chart == ninth_center_read, :ninth_locality_substitution},
    {candidate.landmarks == packet.landmarks, :moved_landmark_or_center},
    {candidate.consumers.a.human.issue_point == nil and candidate.consumers.a.human.issue_basis == nil
       and candidate.consumers.a.human.embodied_to_axial == nil, :unsupported_human_issue_binding},
    {candidate.consumers.a.machine.aperture == nil and candidate.consumers.a.machine.pupil == nil
       and candidate.consumers.a.machine.basis == nil and candidate.consumers.a.machine.common_mount == nil,
     :unsupported_nozzle_binding},
    {candidate.current_phase == packet.current_phase, :phase_substitution}
  ]
  case Enum.find(checks, fn {valid, _} -> !valid end) do
    nil -> :passed
    {false, reason} -> reason
  end
end

true = abs(full_offset.extent - :math.sqrt(2)) < 1.0e-12
true = abs(a.transverse.monitor.offset.extent - 1.5) < 1.0e-12
true = a.human.landmark.native == chest
true = norm(sub(b.human.landmark.signed, signed.(chest).b)) < 1.0e-12
true = norm(sub(landmarks["eye"], eye)) < 1.0e-12
true = Enum.all?(packet.landmarks, fn {_, point} -> point.residual < 1.0e-12 end)
:passed = verify.(packet)

mutations = [
  {"promote stock extent to authored diagonal", put_in(packet.letter.local_length, 1.5)},
  {"use ordinary +Z for the historical Ray", put_in(packet.regarding.historical, ordinary)},
  {"relocate Glass center to issued screen", put_in(packet.landmarks.glass, signed.(screen))},
  {"substitute seated Eye for NINTH Regarding origin", put_in(packet.regarding.ninth_chart.from, eye)},
  {"promote exterior Mouth landmark to internal issue point", put_in(packet.consumers.a.human.issue_point, mouth)},
  {"promote Table reference to installed Nozzle pupil", put_in(packet.consumers.a.machine.pupil, nozzle_reference)},
  {"treat read-only result as mounted acquisition", Map.put(packet, :current_phase, "mounted acquisition")},
  {"omit the Human origin", put_in(packet.offices.human, nil)}
]

adverse = Enum.map(mutations, fn {name, mutated} ->
  reason = verify.(mutated)
  false = reason == :passed
  %{case: name, refusal: reason}
end)

IO.puts(Jason.encode!(Map.put(packet, :candidate_controls, adverse), pretty: true))
