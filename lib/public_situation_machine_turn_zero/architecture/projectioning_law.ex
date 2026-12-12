defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningLaw do
  @moduledoc """
  The native acceptance read for CI-085 and CI-086. An authored Letter register
  and prepared geometric comparison furnish Regarding. Installed Projectioning
  requires the signed operands named in the binding Human appointment.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CardRelationings,
    HarborMouthing,
    InscriptionResolution
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @authority "37c049fd798ce9bf1016d5070f3accc5de9d3247"
  @inscription "THE PUBLIC SITUATION MACHINE"
  @glyphs String.graphemes(String.replace(@inscription, " ", ""))
  @mouthing_authority "50413a6d8308522dba4876ce8d1e9ddd88879d1f"

  def read(phase), do: read(phase, InscriptionResolution.letters())

  def read(phase, source_letters) do
    %{
      authority: @authority,
      obligations: ["CI-085", "CI-086"],
      catalogue: catalogue(source_letters),
      opening: %{
        address: [18, 19],
        registered_boundary: 18 / 25,
        signed_open_faces: nil,
        phase: phase.opened_yt_toward_yt,
        clear_forward_line: nil
      },
      extent_correspondence: %{bar_extents: 26, letter_extents: 25, ordered_signed_measure: nil},
      half_turn: %{
        degrees: 180,
        moving_axis: nil,
        intermediate_normal: nil,
        receiving_assent: nil
      },
      gallery: %{transform: "Rail Line only", signed_cage_mount: nil}
    }
  end

  @doc "Require native source identity before evaluating the incomplete installed qualification."
  def require_integrated(%{catalogue: %{refusal: refusal}}), do: {:error, [refusal]}

  def require_integrated(%{catalogue: %{letters: [_ | _]}}) do
    {:error,
     [
       "Exact ordered Bar section bounds and signed 26-to-25 extent correspondence.",
       "Finite opened N18/M19 stock faces, directed line and clear forward sweep through both solids and supports.",
       "Signed moving half-turn trajectory, receiving face and the same identified Letter with ASSENT.",
       "Signed Cage-to-Gallery mount tied to the exact originating custody and same receiver."
     ]}
  end

  @doc "Read the appointed block with the positive Harbor Regard in each existing chart."
  def harbor_mouthing(%{harbor: harbor}, phase, cards) do
    {source, from, mouth} = HarborMouthing.inlet_mark()
    [gauge_from, gauge_toward] = harbor.gauge.section
    [entry, exit] = harbor.gauge.seat_back
    segment = sub(gauge_toward, gauge_from)
    blocked = Enum.map([entry, exit], &add(gauge_from, scale(segment, &1)))
    gauge = AtRestTableGauge.gauge()

    charts =
      Map.new(["A", "B"], fn face ->
        project = &CardRelationings.point(&1, face)
        registered = HarborMouthing.read(cards, face)
        restored = mouth |> project.() |> CardRelationings.native_point(face)

        {face,
         %{
           chart: face,
           regarding: %{
             available: harbor.four.center.inside && harbor.four.center.parameter > 0,
             from: project.(from),
             mouth: registered["inlet"],
             inverse_residual: norm(sub(mouth, restored)),
             finite_four: %{
               source: harbor.four.source_id,
               forward_parameter: harbor.four.center.parameter,
               point: project.(harbor.four.center.point),
               exterior_uv: harbor.four.off_face.uv
             },
             appointment_occasion: registered["occasion"]
           },
           passage: %{
             standing: "REFUSED",
             signed_block: Enum.map(blocked, project),
             gauge_section: Enum.map([gauge_from, gauge_toward], project),
             interval: [entry, exit],
             extent: norm(sub(List.last(blocked), hd(blocked))),
             seat_pan_margin: phase.margin,
             closed_light: phase.closed_light[if(face == "A", do: :a, else: :b)].hit,
             opened_polygon: phase.opened_yt_toward_yt.moving_pan_polygon
           }
         }}
      end)

    %{
      authority: @mouthing_authority,
      source: source,
      gauge: %{title: gauge.title, source: gauge.source},
      regard: "Mouthing TOWARD THIS ONE OBSERVATIONING HARBOR FROM HERE",
      refusal:
        "The Gauge section crosses the native Seat-back block. Physical passage and the closed-phase Light refuse. Any separately appointed passage requires its own finite qualification.",
      charts: charts
    }
  end

  def catalogue(source_letters) when is_list(source_letters) do
    identities =
      source_letters
      |> Enum.with_index(1)
      |> Enum.map(fn {letter, index} ->
        samples = letter["samples"] || []

        interval =
          Enum.map([List.first(samples), List.last(samples)], fn sample ->
            if is_number(sample && sample["purchase"]), do: sample["purchase"] / 25
          end)

        %{id: letter["id"], glyph: letter["letter"], index: index, interval: interval}
      end)

    valid =
      length(identities) == length(@glyphs) &&
        Enum.zip_with(identities, @glyphs, fn letter, glyph ->
          letter.id == "inscription-letter-#{letter.index}" && letter.glyph == glyph &&
            letter.interval == [(letter.index - 1) / 25, letter.index / 25]
        end)
        |> Enum.all?()

    if valid do
      %{
        inscription: @inscription,
        source: "civic-registration.json#/registration/inscription/letters",
        letters: identities
      }
    else
      %{
        refusal:
          "The ordered native 25-letter Cage with inaugural THE and N18/M19 adjacency is required."
      }
    end
  end
end
