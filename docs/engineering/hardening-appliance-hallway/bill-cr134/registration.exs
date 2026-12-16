defmodule PublicSituationMachineTurnZero.Architecture.SeatRegistration do
  @moduledoc "Read-only Seat comparison. No writer, capture, support or grant."
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    GroundwardUpstanding,
    TraversalingPurchase,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.AuthoredOrigin
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, add: 2, scale: 2, norm: 1, dot: 2, cross: 2]

  defp near(a, b), do: norm(sub(a, b)) < 1.0e-10

  defp id(term),
    do:
      :crypto.hash(:sha256, :erlang.term_to_binary(term, [:deterministic]))
      |> Base.encode16(case: :lower)

  def read(sources, chart, degrees \\ 0) when chart in ~w(A B) and is_number(degrees) do
    m = TraversalingPurchase.medium()
    civic = CivicInstrument.source()
    world = Computatorium.native_world()["stock"]
    seat = world["cb:seat"]
    axle = world["cb:square-axle"]
    [[lo, base, rear], [hi, top, front]] = seat["bounds"]
    pin = m["sacral"]
    [u, v, n] = basis = sources["here"].registration["basis"]
    foot = m["groundward"]
    left = sources["left-xt-hip"].registration
    right = sources["right-yt-hip"].registration
    contact = civic["cup"]
    body = EmbodiedRegarding.read(degrees, "monitorPlane", nil, chart)
    point = &CardRelationings.point(&1, chart)
    axis = m["gimbalizing"]["axis"]
    # The Seat stays fixed. Recover its reservation in the moving bodily frame.
    back = fn delta -> RoomRibbon.rotate(delta, axis, -degrees * :math.pi() / 180) end
    pan = fn row -> add(row.pan_trial, scale(n, top - base)) end
    xt = pan.(left)
    yt = pan.(right)
    local = fn delta -> Enum.map(basis, &dot(delta, &1)) end
    paths = Map.new(GroundwardUpstanding.plate(chart).paths, &{&1.id, &1.points})
    expected = [(lo + hi) / 2, top, front + 0.75 * (rear - front)]
    hip = m["hips"]

    revision =
      id(
        {seat, axle, m["zero"], foot, m["seat"], pin, hip, basis, left, right, contact,
         civic["card"]["reservedOffice"], axis}
      )

    with true <-
           basis ==
             PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.reliable()["here"][
               "basis"
             ],
         true <- near(cross(u, v), n),
         true <- left.basis == basis and right.basis == basis,
         half = sources["here"].registration["extent"] / 2,
         true <- near(left.local, [half, half, 0]) and near(right.local, [-half, half, 0]),
         true <- contact["loaded"] == nil,
         true <- civic["card"]["reservedOffice"] == "Upper-left Reservationing · Regarding only",
         true <- near(pin, expected) and near(contact["point"], pin),
         true <- near(xt, [hi, top, rear]) and near(yt, [lo, top, rear]),
         true <- dot(sub(hip["left"], pin), u) > 0 and dot(sub(hip["right"], pin), u) < 0,
         true <- paths["foot-seat"] == Enum.map([foot, m["seat"]], point),
         true <- paths["sacral-zero"] == Enum.map([pin, foot], point),
         true <- paths["hips"] == Enum.map([hip["left"], pin, hip["right"]], point),
         true <- sources["seat-axle"].registration.bounds == axle["bounds"],
         true <- body["sacral"] == point.(pin) do
      offset = sub(xt, pin)

      {:ok,
       %{
         source: revision,
         chart: chart,
         degrees: degrees,
         from: point.(pin),
         xt: point.(xt),
         yt: point.(yt),
         under: point.(left.pan_trial),
         offset: sub(point.(xt), point.(pin)),
         seat_local: local.(offset),
         body_local: local.(back.(offset)),
         left: body["hips"]["left"],
         right: body["hips"]["right"],
         foot: point.(foot),
         seat: point.(m["seat"]),
         world_zero: point.(m["zero"]),
         axle: Enum.map(axle["bounds"], point),
         office: civic["card"]["reservedOffice"],
         mounted_ray: nil,
         loaded: nil
       }}
    else
      _ -> {:error, :registration}
    end
  end

  def verify(packet, sources, chart, degrees) do
    case read(sources, chart, degrees) do
      {:ok, ^packet} -> :ok
      _ -> {:error, :registration}
    end
  end

  # Caller resolves the current owner, root, exact scoped descriptor and path afresh.
  # Neither a source digest nor an acquired record alone can grant access.
  def filing(
        cards,
        %{
          folder: %{"id" => root},
          acquired_file: %{office: :acquired, path: path, descriptor: descriptor},
          provenance: provenance
        },
        {packet, sources, chart},
        owner_scope,
        true
      )
      when is_binary(owner_scope) and is_binary(root) do
    with :ok <- verify(packet, sources, chart, 0),
         ^provenance <- AuthoredOrigin.read(cards),
         %{
           "standing" => "bound",
           "record" => %{
             "ownerScope" => ^owner_scope,
             "holding" => ^root,
             "folderPath" => ^path,
             "descriptor" => file,
             "material" => material,
             "acquisition" => %{"turn" => turn}
           }
         } <- provenance,
         %{"id" => ^material} <- cards["piece"],
         %{"index" => ^turn} <- TheatreStanding.current_turn(cards),
         true <- Map.take(file, ~w(id label source revision folder)) == descriptor,
         true <- is_binary(file["id"]) and is_binary(file["revision"]) do
      # Separate edges, one source. No additional descriptor or private data disclosed.
      %{groundward: packet.source, toward: packet.source, turn: turn}
    else
      _ -> nil
    end
  end

  def filing(_, _, _, _, _), do: nil
end
