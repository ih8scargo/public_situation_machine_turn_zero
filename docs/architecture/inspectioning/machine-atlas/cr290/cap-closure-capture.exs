# At the exact Gobbs executable, MIX_ENV=test mix run --no-start this_file output.json.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleRegarding, AtRestBendingableOne, AtRestBodilySection, AtRestReceivingCourse,
  AtRestScene, CardMotor, CardThreshold, CollarRegistration, Computatorium, FurnishingSurface,
  GalleryInspection, NinthPerch, ResponsiveApproach, SeatBackCap
}

[output] = System.argv()
world = Computatorium.native_world()
scene = AtRestScene.read()
back = Enum.find(scene.things, &(&1.id == "seat-back"))
turn = NinthPerch.read()
closure = AtRestReceivingCourse.turn_zero_closure(nil, nil, nil)
nine = ResponsiveApproach.source()["screens"]["perch"]
pin = AtRestBodilySection.pinning()
height = Enum.max(Enum.map(pin.face, &Enum.at(&1, 1)))
ray = fn from, to ->
  [x, y, z] = Enum.zip_with(to, from, &Kernel.-/2)
  %{yaw: :math.atan2(x, z) * 180 / :math.pi(),
    pitch: :math.atan2(y, :math.sqrt(x * x + z * z)) * 180 / :math.pi()}
end
cases = for door <- 1..8, pocket <- [1, 2] do
  native = CardThreshold.gallery_rotation("ROOMING/0#{door}")
  eye = native.regarding.eye
  target = Enum.at(native.pockets, pocket - 1)
  point = target.center
  raised = fn [x, y, z], dy -> [x, y + dy, z] end
  specs = [
    {"seated", eye, point},
    {"upper", raised.(eye, 0.10), raised.(point, 0.10)},
    {"clear", raised.(eye, 0.13), raised.(point, 0.13)},
    {"center", raised.(eye, 0.13), point},
    {"inset", raised.(eye, 0.13), raised.(point, 0.09975)}
  ]
  views = Map.new(specs, fn {name, from, to} ->
    %{yaw: yaw, pitch: pitch} = ray.(from, to)
    offset = Enum.zip_with(from, eye, &Kernel.-/2)
    read = GalleryInspection.pretend(native, %{"yaw" => yaw, "pitch" => pitch, "offset" => offset, "target" => pocket})
    {name, %{from: from, to: to, angles: [yaw, pitch],
      cap: SeatBackCap.read(from, to), reverse: SeatBackCap.read(to, from),
      ordinary: Map.take(read, [:first_limit, :obstruction, :reading, :receiver, :physical_support])}}
  end)
  %{door: door, pocket: pocket, stock: target.footprint, views: views}
end

cards = CardMotor.initial()
trial = FurnishingSurface.ordinary_proposal(cards)
pairs = for chart <- ["A", "B"], into: %{} do
  [from|_] = Map.fetch!(AtRestBendingableOne.filed_square("constitutional:HERE"), "boundary")
  collar = CollarRegistration.prospective(trial, %{"nativePin" => from}, chart)
  cloth = CollarRegistration.sail_cloth(chart)
  one = AtRestBendingableOne.references(chart)
  fold = AtRestBendingableOne.fold(chart, 30)
  {chart, %{collar: Map.take(collar, ~w(cupToCollar valve xtToXt xtTowardYt ytTowardYt ytToXt)),
    cloth: cloth, valve_order: one.valve_order,
    sections: Map.take(one.sections, [:pretend, :tip, :monitor, :glass]),
    fold: Map.take(fold, [:source, :basis, :before, :after, :vertices, :diagonals, :mounted_hinge, :inverse_residual])}}
end
result = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  cases: cases, back: back.registration, bounds: world["stock"]["cb:seat-back"]["bounds"],
  fixed: world["fixed"], camera: Computatorium.registration().optics, closure: closure,
  edge: Map.new(["A", "B"], fn chart ->
    d = AtRestAxleRegarding.foot_restinging(chart)
    {chart, Map.take(d, [:fore_edge, :occupied_axis, :bounds_a, :revision, :source])}
  end),
  ninth: %{parent: nine, readable: turn.readable, aperture: turn.aperture, seat: turn.groundward.seat, eye: turn.groundward.eye, here: turn.groundward.here},
  stage: %{offsets: pin.stations, height: height, tail: pin.there, inverse_residual: pin.inverse_residual},
  five: FurnishingSurface.fifth_projection("A"), pairs: pairs
}
File.write!(output, Jason.encode!(result))
