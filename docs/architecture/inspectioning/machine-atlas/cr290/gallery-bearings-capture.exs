# Public, exact native readback. This script never elects or establishes a receipt.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStanchion,
  AtRestWobblingSquare,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

world = Computatorium.native_world()
eye = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
corner = AtRestScene.projectioning_crossing()
perch = NinthPerch.read()

arcs =
  for {shape, index} <- Enum.with_index(ResponsiveApproach.source()["doors"]) do
    entry = CardThreshold.gallery_rotation(shape["id"])
    optical = entry.own_aperture

    pockets =
      for p <- entry.pockets do
        reading =
          for c <- ~w(A B), into: %{} do
            table = p.table_camera[c].aimed
            sight = p.optics[c]

            {c,
             %{
               camera: Map.take(table.ray, [:state, :cut, :obstruction, :inverse_residual]),
               render: table.render,
               eye: sight["eye"],
               light: sight["projection"],
               directed: sight["directedReceiving"],
               monitor: sight["monitorThrough"]
             }}
          end

        %{
          ordinal: p.ordinal,
          center: p.center,
          ordered: p.footprint,
          basis: p.basis,
          extent: p.extent,
          shell: p.shell_margin,
          native_inverse: p.inverse_residual,
          prepared: p.pretend,
          optics: reading,
          transported_two: p.transported_two
        }
      end

    %{
      index: index + 1,
      id: entry.door,
      source: entry.door_source,
      bearing: entry.bearing,
      rotation_degrees: entry.degrees,
      axis: entry.signed_axis,
      pivot: entry.pivot,
      returned_seat: entry.rotated_seat,
      chart: optical.charts,
      door_cut: optical.incidence,
      door_inverse: optical.inverse_residual,
      first_missing: optical.first_missing,
      table_aim:
        Map.new(~w(A B), fn side ->
          reading = optical.table_camera[side]
          {side, %{aimed: reading.aimed, fixed: reading.vertical}}
        end),
      shell: entry.finite_shell_limit,
      ordered: shape["points"],
      center: List.first(shape["points"]) |> V.add(Enum.at(shape["points"], 2)) |> V.scale(0.5),
      receipts: length(InauguralComingAboard.pockets(shape["id"])),
      pockets: pockets
    }
  end

corner_readings =
  for chart <- ~w(A B), into: %{} do
    native = ProjectioningManifold.corner_regard(corner, "lower-left", chart)

    {chart,
     %{
       data:
         Map.take(native, [:source, :chart, :selected, :regard, :entrances, :diagonals, :zeroeth]),
       table: native.mounted_registration.aimed.render,
       installation: native.mounted_registration.installation.receipt
     }}
  end

head_tail =
  for chart <- ~w(A B), into: %{} do
    tail = AtRestWobblingSquare.fold_image([0.0375, -0.020, 0], chart, 0)

    {chart,
     %{
       tail: tail.local.folded_point,
       chart_tail: tail.particular,
       steps:
         for phase <- [0.0, 0.5, 1.0] do
           point = [0.075, -0.025 + phase * (0.025 - 0.075 * 7 / 23), 0]
           head = AtRestWobblingSquare.fold_image(point, chart, 0)

           %{
             phase: phase,
             head: head.local.folded_point,
             native_space: V.norm(V.sub(head.particular, tail.particular)),
             residual: V.norm(V.sub(head.inverse, head.particular))
           }
         end
     }}
  end

fixed = %{
  post: world["fixed"]["post"],
  groundward: hd(world["fixed"]["post"]),
  horse: AtRestStanchion.reference_line("A"),
  seat: eye["seat"],
  eye: eye["eye"],
  light: eye["light"],
  table_camera: Computatorium.optics(),
  bar_y_t: TheatreStanding.bar_reference(),
  ninth: %{origin: perch.origin, eye: perch.optics.eye, reciprocal: perch.optics.reciprocal_eye},
  chart_b_post: Enum.map(world["fixed"]["post"], &CardRelationings.point(&1, "B"))
}

IO.puts(
  Jason.encode!(%{
    executable: "67a515ca07e916f91408048c296957ffb94f21d9",
    source_revision: CardThreshold.source_revision(),
    six: world["six"],
    eight: world["eight"],
    fixed: fixed,
    corners: corner_readings,
    head_tail: head_tail,
    arcs: arcs
  })
)
