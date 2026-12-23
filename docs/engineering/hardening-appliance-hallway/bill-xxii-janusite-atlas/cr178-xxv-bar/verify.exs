defmodule ReciprocalBarWitness do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    Computatorium,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningManifold,
    SeamContacts,
    TheatreStanding,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.LayeringZero

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9
  @gap 18

  def run do
    {revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    revision = String.trim(revision)
    reference = Computatorium.reference()
    cards = CardMotor.initial()
    scene = AtRestScene.read()
    things = Map.new(scene.things, &{&1.id, &1})
    law = ProjectioningLaw.read(BoundedStageOne.phase_registration(things))
    {:error, requirements} = ProjectioningLaw.require_integrated(law)
    before = custody(cards)
    workshop = LayeringZero.model()
    [n, m] = Enum.slice(InscriptionResolution.letters(), 17, 2)
    n_toward = List.last(n["samples"])
    m_from = List.first(m["samples"])
    ensure!(n_toward == m_from and n_toward["purchase"] == 18, :filed_closed_boundary)
    ensure!(law.opening.registered_boundary == 18 / 25, :filed_ordinal)

    origin = workshop.opening.bowstring.outward
    cards_by_id = Map.new(workshop.pieces, &{&1.id, &1})

    letters =
      for letter <- law.catalogue.letters do
        cage = Map.fetch!(cards_by_id, letter.id)
        vertices = Enum.flat_map(cage.faces, & &1)
        [low, high] = [Enum.min_by(vertices, &hd/1), Enum.max_by(vertices, &hd/1)]
        [first, last] = [hd(low) - hd(origin), hd(high) - hd(origin)]
        slot = letter.index - 1 + if(letter.index > @gap, do: 1, else: 0)
        near!(first, slot, {:first, letter.id})
        near!(last, slot + 1, {:last, letter.id})

        %{
          letter: letter.id,
          glyph: letter.glyph,
          compact: letter.interval,
          workshop: [slot, slot + 1],
          stock_x: [hd(low), hd(high)]
        }
      end

    ensure!(length(letters) == 25, :letters)

    ensure!(
      Enum.flat_map(letters, fn row -> [hd(row.workshop)] end) ==
        Enum.to_list(0..17) ++ Enum.to_list(19..25),
      :one_gap
    )

    readings =
      for chart <- ~w(A B), into: %{} do
        signed = &CardRelationings.point(&1, chart)

        section =
          get_in(
            TransverseRegarding.elected_incidence(reference, -3, -27, reference.seam, chart),
            ["nativeFold", "bar"]
          )

        ensure!(
          section == SeamContacts.read(reference.seam, chart)["bar"],
          :selected_stage_section
        )

        [from, toward] = section
        frame = frame(section)
        named_bar = Enum.map(reference.bar, signed)
        near!(frame.length, 4, :staging_bound)
        near!(norm(sub(List.last(named_bar), hd(named_bar))), 2.4, :registered_short_bar)

        for slot <- [0, 18, 18.5, 19, 26] ++ Enum.to_list(1..25) do
          point = linear(section, slot / 26)
          near!(locate(frame, point), slot / 26, {chart, slot})
          near!(locate(frame(Enum.reverse(section)), point), 1 - slot / 26, {:return, slot})

          close!(
            CardRelationings.native_point(point, chart),
            linear(reference.seam, slot / 26),
            :native_inverse
          )
        end

        projected =
          for row <- letters do
            {range, target} = {row.workshop, row.compact}
            [lo, _] = range
            [l, r] = target
            middle = linear(section, (lo + 0.5) / 26)
            distance = locate(frame, middle) * 26
            restored = l + (distance - lo) * (r - l)
            near!(restored, (l + r) / 2, row.letter)
            Map.put(row, :proposed_section, Enum.map(range, &linear(section, &1 / 26)))
          end

        [low, high] = Enum.map([18, 19], &linear(section, &1 / 26))

        ensure!(
          not Enum.any?(letters, fn row ->
            [lo, hi] = row.workshop
            lo < 18.5 and 18.5 < hi
          end),
          :opening_unowned
        )

        near!(norm(sub(high, low)), 2 / 13, :projected_gap)
        close!(locate_point(frame, from, toward), from, :return_stop)
        ensure!(locate(frame, add(from, [0, 0.125, 0])) == :off_axis, :displaced_reference)
        ensure!(locate(frame, linear(section, 1.01)) == :off_interval, :past_stop)
        other = if chart == "A", do: "B", else: "A"

        ensure!(
          locate(frame, CardRelationings.point(hd(reference.seam), other)) == :off_axis,
          :wrong_chart
        )

        {chart,
         %{
           bar: named_bar,
           staged_section: section,
           bearing: frame.axis,
           extent: frame.length,
           proposed_gap_faces: [low, high],
           u13_center_proposal: linear(section, 12.5 / 26),
           section_midpoint: linear(section, 0.5),
           letters: projected
         }}
      end

    aperture_faces =
      for {id, slot, normal} <- [
            {"inscription-letter-18", 18, [1, 0, 0]},
            {"inscription-letter-19", 19, [-1, 0, 0]}
          ],
          into: %{} do
        face =
          cards_by_id
          |> Map.fetch!(id)
          |> Map.fetch!(:faces)
          |> Enum.find(fn corners ->
            Enum.all?(corners, &(abs(hd(&1) - hd(origin) - slot) < @epsilon))
          end)

        native_start = add(origin, [if(slot == 18, do: 19.5, else: 17.5), 0, 0])
        native_step = scale(normal, -2)

        signed =
          for chart <- ~w(A B), into: %{} do
            sign = &CardRelationings.point(&1, chart)
            corners = Enum.map(face, sign)
            from = sign.(native_start)
            step = sub(sign.(add(native_start, native_step)), from)
            hit = ProjectioningManifold.incidence(corners, from, step)
            ensure!(hit.inside, :workshop_oncoming)
            near!(hit.parameter, 0.75, :workshop_oncoming_parameter)
            near!(hit.signed, -2, :workshop_oncoming_sign)

            close!(
              CardRelationings.native_point(hit.point, chart),
              add(origin, [slot, 0, 0]),
              :workshop_face_inverse
            )

            displaced = sign.(add(native_start, [0, 1, 0]))

            ensure!(
              not ProjectioningManifold.incidence(corners, displaced, step).inside,
              :off_workshop_receiver
            )

            stopped = ProjectioningManifold.incidence(corners, from, scale(step, 0.5))
            near!(stopped.parameter, 1.5, :stopped_before_receiver)
            {chart, %{corners: corners, from: from, direction: step, crossing: hit}}
          end

        {id, %{slot: slot, outward_normal_a: normal, reads: signed}}
      end

    # Exercise the actual signed pose while keeping its held section axis and original points.
    pose_zero = TransverseRegarding.move_section(reference, %{bar_scan: 0}, reference.seam)

    poses =
      for station <- [-5, -3, 0, 3, 5, 0] do
        pose = TransverseRegarding.move_section(reference, %{bar_scan: station}, reference.seam)

        for {returned, filed} <- Enum.zip(pose.inverse, reference.seam),
            do: close!(returned, filed, :pose_return)

        near!(hd(pose.grip) - hd(pose_zero.grip), 0.4 * station, :signed_travel)
        near!(pose.fold, 9 * station, :signed_angle)
        %{ordinal: station, grip: pose.grip, degrees: pose.fold}
      end

    ensure!(List.last(poses) == Enum.at(poses, 2), :same_position_return)
    ensure!(custody(cards) == before, :unchanged_state)

    workshop_projection =
      if function_exported?(ProjectioningLaw, :workshop_projection, 2) do
        Map.new(~w(A B), fn chart ->
          {:ok, proof} = ProjectioningLaw.workshop_projection(law, chart)
          near!(proof.forward.parameter, 0.6, :u13_forward)
          near!(proof.reverse.parameter, 0.4, :u13_reverse)
          {chart, Map.take(proof, [:center, :forward, :reverse, :return_toward_here])}
        end)
      end

    %{
      executable: revision,
      geometry_revision: scene.geometry_revision,
      native_stock_bar: TheatreStanding.bar_reference(),
      workshop_version: workshop.version,
      workshop_origin: origin,
      workshop_axis: [1, 0, 0],
      workshop_domain: [0, 26],
      workshop_gap: [18, 19],
      workshop_oncoming_faces: aperture_faces,
      filed_closed_boundary: n_toward,
      signed_readings: readings,
      existing_bar_poses: poses,
      installed_signed_measure: law.extent_correspondence.ordered_signed_measure,
      installed_refusals: requirements,
      workshop_projection: workshop_projection,
      native_custody_before: before,
      native_custody_after: custody(cards)
    }
  end

  defp custody(cards),
    do: %{
      turn: TheatreStanding.current_turn(cards),
      locative_receipts: AtRestNativeIII.locative_receipts(cards),
      traversaling_purchase: cards["traversaling_purchase"],
      piece: cards["piece"]
    }

  defp frame([from, toward]) do
    step = sub(toward, from)
    length = norm(step)
    %{from: from, axis: scale(step, 1 / length), length: length}
  end

  defp linear([from, toward], t), do: add(from, scale(sub(toward, from), t))

  defp locate(frame, point) do
    offset = sub(point, frame.from)
    along = dot(offset, frame.axis)

    cond do
      norm(sub(offset, scale(frame.axis, along))) > @epsilon -> :off_axis
      along < -@epsilon or along > frame.length + @epsilon -> :off_interval
      true -> along / frame.length
    end
  end

  defp locate_point(frame, from, toward) do
    linear([toward, from], 1 - locate(frame, from))
  end

  defp close!(point, expected, label), do: near!(norm(sub(point, expected)), 0, label)

  defp near!(actual, expected, label),
    do: ensure!(abs(actual - expected) < @epsilon, {label, actual, expected})

  defp ensure!(ok, label), do: if(not ok, do: raise("Bar witness mismatch: #{inspect(label)}"))
end

path = System.fetch_env!("BAR_EVIDENCE")
File.write!(path, Jason.encode!(ReciprocalBarWitness.run(), pretty: true) <> "\n")
IO.puts("Verified native Bar sources, finite prepared correspondence and Law readback.")
