defmodule Bill139.Camera do
  @moduledoc "Offline signed read on the CR-137 checkpoint. No owner, writer or election."
  alias PublicSituationMachineTurnZero.TupleProjectioning

  alias PublicSituationMachineTurnZero.Architecture.{
    ResponsiveApproach,
    ProjectioningManifold,
    Computatorium,
    SituatedCamera,
    TransverseRegarding,
    AtRestScene,
    HelicalNext,
    ConjointZero,
    TraversalingPurchase,
    NinthPerch,
    ReciprocalBearings,
    AtRestTableGauge
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1, unit: 1, cross: 2]

  @commit "41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f"
  defp command(s, k, p), do: ResponsiveApproach.command(s, k, p)
  defp close(p, q), do: norm(sub(p, q)) < 1.0e-9

  defp view(s),
    do:
      Map.merge(Map.take(s, [:yaw, :phase, :distance, :locality, :lock, :return_to]), %{
        basis: ResponsiveApproach.tamping(s),
        origin: ResponsiveApproach.origin(s)
      })

  def room(d, eye) do
    id = d["id"]
    [x, _, z] = direction = d["bearing"]
    angle = :math.atan2(x, z) * 180 / :math.pi()
    initial = ResponsiveApproach.initial()
    # Two legal increments, including the bearings beyond the single sweep limit.
    aimed =
      Enum.reduce(1..2, initial, fn _, s -> command(s, "roundabout", %{"delta" => angle / 2}) end)

    lock = aimed |> command("elect", %{"id" => id}) |> command("lock", %{"id" => id})
    arrived = command(aimed, "arrive", %{"id" => id})
    auto = command(initial, "arrive", %{"id" => id})
    back = command(arrived, "return", %{})
    face = d["points"]
    [a, b, _, c] = face
    true = close(unit(cross(sub(b, a), sub(c, a))), direction)
    true = close(ResponsiveApproach.tamping(aimed).reading, direction)
    true = lock.lock == arrived.lock and arrived.lock == auto.lock and arrived.yaw == 0
    true = aimed.yaw == back.yaw and aimed.distance == back.distance
    hit = ProjectioningManifold.incidence(face, eye, direction)
    true = hit.inside and abs(hit.parameter - 4.6) < 1.0e-9
    room = ResponsiveApproach.rooming_section(arrived)

    %{
      id: id,
      degrees: angle,
      first: d["first"],
      threshold: d["threshold"],
      face: face,
      aligned: view(lock),
      arrival: view(arrived),
      unturned: view(auto),
      return: view(back),
      conditional: hit,
      retained_eye: ProjectioningManifold.incidence(face, eye, [0, 0, 1]),
      plan: room.floor,
      walls: room.sides,
      table_center: room.table_point,
      pixels: ResponsiveApproach.project(face, aimed),
      installed: d["installed"]
    }
  end

  def read do
    {sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    true = String.trim(sha) == @commit
    h = HelicalNext.reference()
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    fixed = Computatorium.reference()
    limit = TransverseRegarding.limit()

    selection = %{
      "line" => "actual",
      "from" => "computatorium/0/0",
      "table" => "table",
      "via" => "projectioning-crossing",
      "toward" => "RE-STEP-Wall-FOUR"
    }

    charts =
      for side <- ~w(A B), into: %{} do
        bearing = ReciprocalBearings.attach(%{chart: side}, selection, things, h, %{}).bearings

        zero =
          ConjointZero.regard(TraversalingPurchase.medium(), h, NinthPerch.read(), %{}, nil, side)

        scans =
          for i <- -limit..limit do
            s =
              command(ResponsiveApproach.initial(), "bar-regarding", %{"station" => to_string(i)})

            SituatedCamera.read(fixed, s, side)
          end

        {side,
         %{
           scans: scans,
           zero: Map.take(zero, [:lower, :upper, :paired_extent, :signed_resolution]),
           bearings:
             Map.take(bearing, [
               :actual,
               :pretend,
               :table,
               :structural,
               :finished,
               :seat_xt,
               :pan,
               :hips,
               :sacral,
               :rays,
               :four,
               :gauge_station_binding,
               :receiving_rail
             ]),
           stations: HelicalNext.regarding(h, side).stations
         }}
      end

    %{
      checkpoint: @commit,
      tuple:
        for(
          row <- TupleProjectioning.table().rows,
          do: row |> Enum.take(4) |> Enum.map(& &1.text)
        ),
      rooms: Enum.map(ResponsiveApproach.source()["doors"], &room(&1, h.eye)),
      charts: charts,
      eye: h.eye,
      light: h.light,
      pitch: h.next_pitch,
      step: h.station_step,
      gauge: AtRestTableGauge.gauge().section,
      gallery: Enum.map(h.roundabout.spatial, & &1.a)
    }
  end
end
