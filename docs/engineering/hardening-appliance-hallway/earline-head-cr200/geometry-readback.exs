alias PublicSituationMachineTurnZero.Architecture.{AtRestBodilySection, AtRestScene, ResponsiveApproach}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

survey = ResponsiveApproach.source()
pointer = survey["pointer"]
true = abs(norm(sub(pointer["point"], pointer["from"])) - 0.5) < 1.0e-12

doors = Enum.map(survey["doors"], fn door ->
  [x, _, z] = door["threshold"]
  radius = norm([x-3, 0, z+3])
  run = norm(sub(door["threshold"], door["first"]))
  true = abs(radius-3) < 1.0e-9 and abs(run-1.5) < 1.0e-9
  %{id: door["id"], radius: radius, first_to_threshold: run}
end)
8 = length(doors)

relation = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
limbs = Map.new(~w(A B), fn chart ->
  result = AtRestBodilySection.bilateral(relation.origin, relation.registration["corners"], chart)
  nil = result.installed_seat_to_wrist
  nil = result.contact
  for side <- [result.left, result.right] do
    nil = side.index_origin
    nil = side.digit_articulation
    true = side.poses.filed.origin == side.poses.forearm.origin
    true = side.poses.filed.direction != side.poses.forearm.direction
    true = side.inverse_residual < 1.0e-9
    true = side.poses.filed.cut.parameter < 0
  end
  {chart, result}
end)

angles = [0,45,90,135,180]
chords = Map.new(angles, fn degrees -> {Integer.to_string(degrees), :math.sqrt(1.25+:math.cos(degrees*:math.pi()/180))} end)
output = %{responsive_pointer: pointer, doors: doors, archival_limbs: limbs,
  finger_pointer: %{scope: "hypothetical comparator", developed: 1.5, chords: chords},
  regular_radius_3: %{arc: 3*:math.pi()/4, chord: 6*:math.sin(:math.pi()/8)}}
out = System.fetch_env!("EARLINE_CR200_GEOMETRY")
File.write!(out, Jason.encode!(output, pretty: true))
