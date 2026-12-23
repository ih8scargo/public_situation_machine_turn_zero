alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardRelationings,
  CardThreshold,
  HelicalNext,
  OperativeAtRest,
  PrimitiveRegistration,
  ProjectioningLaw,
  ProjectioningLawU13
}

revision = System.fetch_env!("CR178_NATIVE_REVISION")
installation = OperativeAtRest.prepare(revision)

context = %{
  build: revision,
  geometry_revision: installation.scene.geometry_revision,
  standing: nil
}

query = %{
  "revision" => revision,
  "geometry_revision" => context.geometry_revision,
  "within" => "EIGHT"
}

near = fn a, b -> Enum.zip(a, b) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-12 end) end
negate = fn coordinates -> Enum.map(coordinates, &(-&1)) end
cells = CageCensus.inventory()

true = length(cells) == 512
true = length(Enum.uniq(CageCensus.address_ids())) == 512
true = installation.census["sourceDigest"] == CageCensus.summary(cells)["sourceDigest"]

read = fn id, chart ->
  {:ok, record} =
    PrimitiveRegistration.read(Map.merge(query, %{"id" => id, "chart" => chart}), context)

  true = record.unit_address == id and record.chart == chart and record.family == "G02"
  false = record.consequential.approved_by_this_read
  record
end

face_reads =
  for cell <- cells, face <- cell["faces"], into: %{} do
    id = face["id"]
    a = read.(id, "A")
    b = read.(id, "B")
    true = a.geometry == face and b.geometry == face and a.digest == b.digest

    true =
      near.(CardRelationings.native_point(b.frame.selected.origin, "B"), a.frame.selected.origin)

    true =
      Enum.zip(a.frame.selected.basis, b.frame.va_vb.inverse_axes_to_a)
      |> Enum.all?(fn {u, v} -> near.(u, v) end)

    {id, %{a: a.frame.selected, b: b.frame.selected, geometry: face}}
  end

for cell <- cells do
  a = read.(cell["id"], "A")
  b = read.(cell["id"], "B")
  true = a.geometry == cell and b.geometry == cell
  true = near.(CardRelationings.native_point(b.frame.selected.origin, "B"), cell["center"])
end

samples = [
  [-0.5, -0.5, 0],
  [0.5, -0.5, 0],
  [0.5, 0.5, 0],
  [-0.5, 0.5, 0],
  [0.2, -0.3, 0],
  [0.2, -0.3, 0.25]
]

interfaces = face_reads |> Map.values() |> Enum.group_by(& &1.geometry["interface"])

reciprocal_interfaces =
  interfaces
  |> Enum.filter(fn {_, faces} -> length(faces) == 2 end)
  |> Enum.sort_by(&elem(&1, 0))
  |> Enum.map(fn {interface, faces} ->
    [a, b] = Enum.sort_by(faces, & &1.geometry["id"])

    for {from, to} <- [{a, b}, {b, a}], chart <- [:a, :b] do
      source = Map.fetch!(from, chart)
      target = Map.fetch!(to, chart)
      true = from.geometry["opposite"] == to.geometry["id"]
      true = from.geometry["neighbor"] == to.geometry["id"] |> String.split("/face/") |> hd()
      true = near.(source.origin, target.origin)
      [u, v, n] = source.basis
      [ru, rv, rn] = target.basis
      true = near.(u, ru) and near.(v, negate.(rv)) and near.(n, negate.(rn))

      for p <- samples do
        mapped =
          Enum.map(from.geometry["forward"], fn row ->
            Enum.zip_with(row, p, &Kernel.*/2) |> Enum.sum()
          end)

        restored =
          Enum.map(to.geometry["inverse"], fn row ->
            Enum.zip_with(row, mapped, &Kernel.*/2) |> Enum.sum()
          end)

        true = near.(p, restored)

        true =
          near.(
            CardThreshold.resolve(p, source.origin, source.basis),
            CardThreshold.resolve(mapped, target.origin, target.basis)
          )
      end
    end

    %{
      interface: interface,
      faces:
        Enum.map(
          [a, b],
          &Map.take(
            &1.geometry,
            ~w(id neighbor opposite origin basis originB basisB forward inverse)
          )
        )
    }
  end)

true = length(reciprocal_interfaces) == 1344
boundary = for {_, [face]} <- interfaces, do: face.geometry
true = length(boundary) == 384

true =
  Enum.all?(
    boundary,
    &(is_nil(&1["opposite"]) and is_nil(&1["neighbor"]) and is_nil(&1["forward"]))
  )

true =
  Enum.all?(face_reads, fn {_, face} ->
    Enum.all?(~w(office seam stitch), &is_nil(face.geometry[&1]))
  end)

for {changes, error} <- [
      {%{"id" => "EIGHT/8/0/0"}, :unregistered_cell_or_face},
      {%{"id" => "EIGHT/0/0/0/face/X/0"}, :unregistered_cell_or_face},
      {%{"chart" => "C"}, :unregistered_chart},
      {%{"revision" => "stale"}, :stale_revision},
      {%{"geometry_revision" => "stale"}, :stale_geometry_revision}
    ] do
  request = query |> Map.merge(%{"id" => "EIGHT/0/0/0", "chart" => "A"}) |> Map.merge(changes)
  {:error, ^error} = PrimitiveRegistration.read(request, context)
end

different_interface = face_reads["EIGHT/0/0/0/face/Z/1"]
oncoming = face_reads[different_interface.geometry["opposite"]]
wrong = face_reads["EIGHT/0/0/2/face/Z/-1"]
true = near.(different_interface.a.origin, oncoming.a.origin)
false = near.(different_interface.a.origin, wrong.a.origin)

partitions =
  for {axis, index} <- [{"X", 0}, {"Z", 2}] do
    lower = Enum.filter(cells, &(Enum.at(&1["indices"], index) < 4))
    upper = Enum.filter(cells, &(Enum.at(&1["indices"], index) >= 4))

    joins =
      Enum.filter(
        reciprocal_interfaces,
        &String.starts_with?(&1.interface, "EIGHT/face/#{axis}/4/")
      )

    true = length(lower) == 256 and length(upper) == 256 and length(joins) == 64
    first = hd(joins)

    %{
      axis: axis,
      coordinate: Enum.at(hd(first.faces)["origin"], index),
      lower: length(lower),
      upper: length(upper),
      crossing_interfaces: Enum.map(joins, & &1.interface),
      sample: first
    }
  end

law = ProjectioningLaw.read(%{opened_yt_toward_yt: false})
true = ProjectioningLawU13.registered?(law.u13)
{:error, refusal} = ProjectioningLaw.require_integrated(law)

workshop_projection =
  Map.new(["A", "B"], fn chart ->
    {:ok, passage} = ProjectioningLaw.workshop_projection(law, chart)
    true = abs(passage.forward.parameter - 0.6) < 1.0e-12
    true = abs(passage.reverse.parameter - 0.4) < 1.0e-12
    {chart, passage}
  end)

{:error, [_]} = ProjectioningLaw.workshop_projection(law, "foreign")

{:error, [_]} =
  ProjectioningLaw.workshop_projection(put_in(law.u13.id, "inscription-letter-5"), "A")

helical = HelicalNext.reference()
true = length(helical.stations) == 17 and helical.station_step.degrees == 45

evidence = %{
  native_revision: revision,
  geometry_revision: context.geometry_revision,
  census: installation.census,
  verified_read_count: (512 + 3072) * 2,
  reciprocal_point_checks: 1344 * 2 * 2 * length(samples),
  controls: %{
    wrong_oncoming: wrong.geometry["id"],
    valid_oncoming: oncoming.geometry["id"],
    unavailable: [
      "unknown cell",
      "unknown face",
      "foreign chart",
      "stale build",
      "stale geometry revision"
    ]
  },
  partitions: partitions,
  sample_upward: Enum.find(reciprocal_interfaces, &(&1.interface == "EIGHT/face/Y/1/0/0")),
  projectioning: %{
    u13:
      Map.take(law.u13, [
        :id,
        :ordinal,
        :normalized_center,
        :center,
        :zeroeth,
        :tines,
        :historical_return,
        :locking,
        :actual_return
      ]),
    opening: law.opening,
    workshop_projection: workshop_projection,
    expected_integration_refusal: refusal,
    unit_square_diagonal: :math.sqrt(2),
    helix:
      Map.take(helical, [:source, :station_step, :next_pitch, :seat, :eye, :gauge_station_binding]),
    helical_indices: Enum.map(helical.stations, & &1.index)
  }
}

IO.puts(Jason.encode!(evidence, pretty: true))
