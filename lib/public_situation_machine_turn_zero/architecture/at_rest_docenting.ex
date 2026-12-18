defmodule PublicSituationMachineTurnZero.Architecture.AtRestDocenting do
  @moduledoc "Read-only native Regarding Stands and separately sourced staged and acquired views."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestConjoint,
    AtRestHarbor,
    AtRestRegarding,
    CardRelationings,
    GroundwardUpstanding,
    HelicalNext,
    ProjectioningManifold,
    ResoundingReadiness,
    TheatreMotor
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @stands [
    {9, "ninth-perch", "FROM UP UPON NINTH · SIX RE-STEPPING Framing"},
    {3, "working-seam", "UPSTANDING ZERO TOWARD THREE"},
    {1, "seat", "Seated locality"},
    {0, "groundward-cylinder", "Groundward ZERO"}
  ]

  def read(sources, restep, helical, address, view, station, cards \\ %{})
      when view in ["A", "B"] do
    with {number, ^address, office} <- Enum.find(@stands, fn {_, id, _} -> id == address end),
         %{station: registered, stations: stations, source: course, fixed_eye: eye} <-
           HelicalNext.regarding_station(helical, view, station),
         {:ok, bearing} <- bearing(restep, view) do
      native = sources[address]

      {:ok,
       %{
         stand: %{number: number, id: address, office: office, source: native.source},
         reliable_six: if(number == 9, do: reliable_six(sources["six"])),
         station: registered,
         stations: stations,
         course: course,
         inscription: "THERE–HERE ENGAGING-MENTING",
         inscription_source:
           "docs/correspondencing/three-six-nine-at-rest-cupping-appointmenting-2026-12-14.md",
         earlier_inscription: %{
           wording: "THERE–HERE ENGAGEMENTING",
           source:
             "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md#december-1-2026--observationing-harbor"
         },
         authored: authored(view, restep, cards),
         fixed_eye: eye,
         view: view,
         bearing: bearing,
         receiver:
           AtRestRegarding.receiver(
             if(view == "A", do: restep.prepared, else: restep.acquired),
             view
           ),
         prepared_receiving: get_in(restep, [:prepared, :groundward, "receiving"]),
         framing: %{
           source: course,
           chart: view,
           eye: eye,
           light: CardRelationings.point(helical.light, view),
           succeeding: get_in(restep, [:prepared, :groundward, "receiving"])
         },
         string_offices: string_offices(restep, view),
         seat_back: seat_back(sources["seat-back"], view),
         retained_continuity: get_in(restep, [:acquired, :transport]),
         holds: %{mounted_transfer: nil, internal_resounding: nil}
       }}
    else
      {:error, _} = refusal -> refusal
      _ -> {:error, "Elect a registered Regarding Stand and a native helical station."}
    end
  end

  defp reliable_six(native) do
    framing = AtRestConjoint.reliable_six(AtRestBodilySection.read().seat)
    [from | _] = path = framing["path"]
    endpoints = [from, List.last(path)]

    registered =
      Map.new(~w(A B), fn chart ->
        signed = Enum.map(endpoints, &CardRelationings.point(&1, chart))

        residual =
          Enum.zip_with(endpoints, signed, fn original, regarded ->
            norm(sub(original, CardRelationings.native_point(regarded, chart)))
          end)
          |> Enum.max()

        {chart, %{endpoints: signed, inverse_residual: residual}}
      end)

    %{
      source: native.source,
      regard: "FROM UP UPON NINTH",
      chart: "A",
      framing: framing,
      return_endpoints: %{
        source: "AnchoredProjectioning.tongue/2 · S-E-A-M toward the registered Seat",
        charts: registered
      }
    }
  end

  defp authored("A", %{prepared: %{draft_revision: revision}}, cards) do
    case GroundwardUpstanding.authored_file(cards) do
      %{"authoredRevision" => ^revision} = reading -> reading
      _ -> nil
    end
  end

  defp authored("B", restep, _cards),
    do: get_in(restep, [:acquired, :groundward, "weaving", "file"])

  defp authored(_, _, _), do: nil

  defp string_offices(restep, view) do
    reference = ProjectioningManifold.prospective_tail(nil)

    %{
      interim_interim_tail: %{
        source: reference["source"],
        point: CardRelationings.point(reference["center"], view),
        edge: Enum.map(reference["edge"], &CardRelationings.point(&1, view))
      },
      interim_head_reappointment: nil,
      material: string_material(restep, view)
    }
  end

  defp string_material(%{prepared: %{head: head, tail: tail} = prepared}, "A") do
    %{
      phase: "STAGING FOR STANDING",
      source: "HeadTailRegistration.read/3",
      revision: prepared.draft_revision,
      head: head,
      interim_tail: tail && tail["charts"]["A"],
      pointer: get_in(prepared, [:groundward, "pointer"])
    }
  end

  defp string_material(%{acquired: %{pointingable: terminal} = acquired}, "B") do
    %{
      phase: "ACQUIRED",
      source: "AtRestRestep.read/3#/acquired/pointingable",
      revision: acquired.draft_revision,
      terminal: terminal,
      received_head: get_in(acquired, [:transport, :charts, "B", :head]),
      pointer: get_in(acquired, [:groundward, "pointer"])
    }
  end

  defp string_material(_, _), do: nil

  def sounding(cards, source, locality \\ nil) do
    rule = TheatreMotor.stationary_rule(cards)

    %{
      source: source,
      prepared_locality: locality,
      lanterning:
        rule && Map.take(rule, ~w(source count if then antecedent revision status result)),
      bell: %{
        title: "THE OBSERVATIONING CLASS BELL IS IN SESSIONING",
        source: "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md#observationing-harbor",
        cause:
          "Signed Hailing, then the appointed Slumbering Lanterning Bugs, then the eligible Bell occasion.",
        qualified_session: nil,
        refusal:
          "A signed Hailing and eligible Bell occasion with the appointed receiver are required."
      },
      incoming: Map.take(cards["horn_source"] || %{}, ~w(file course toward)),
      readiness: ResoundingReadiness.read(cards),
      internal_resounding: "HELD"
    }
  end

  defp seat_back(%{source: source, registration: %{corners: corners}}, view) do
    %{source: source, corners: Enum.map(corners, &CardRelationings.point(&1, view))}
  end

  defp bearing(%{prepared: prepared}, "A") do
    wall = AtRestHarbor.wall_source()

    {:ok,
     %{
       role: "THIS ONE FURNISHING TRAVERSALING COB",
       office: "RE-STEPPING Wall",
       source: wall.id,
       wall: wall.face,
       phase: if(prepared, do: "STAGING FOR STANDING", else: "AT REST"),
       material:
         if prepared do
           %{
             pocket: prepared.pocket,
             address: prepared.address,
             predecessor: prepared.preceding,
             revision: prepared.draft_revision,
             file: get_in(prepared, [:documented_source, "descriptor"]) |> file(),
             plane: prepared.plane
           }
         end
     }}
  end

  defp bearing(%{acquired: nil}, "B"),
    do: {:error, "Reciprocal View B awaits an actual acquired receipt."}

  defp bearing(
         %{
           acquired:
             %{plane: %{"corners" => corners, "center" => center, "basis" => basis}} = acquired
         },
         "B"
       ) do
    reciprocal = &CardRelationings.point(&1, "B")
    zero = reciprocal.([0, 0, 0])

    {:ok,
     %{
       role: "THIS ONE TRAVERSALING FURNISHING COB",
       office: "Purchasing Surfacing · reciprocal Regard",
       source: "AtRestRestep.read/3#/acquired/plane",
       phase: "ACQUIRED",
       material: %{
         pocket: acquired.pocket,
         address: acquired.address,
         turn: acquired.turn,
         id: acquired.material,
         revision: acquired.draft_revision,
         file: get_in(acquired, [:authored_origin, "descriptor"]) |> file(),
         plane: %{
           center: reciprocal.(center),
           corners: Enum.map(corners, reciprocal),
           basis: Enum.map(basis, &sub(reciprocal.(&1), zero))
         }
       },
       filed_reciprocal_incidence: get_in(acquired, [:prior_eye_to_tail, "B"])
     }}
  end

  defp bearing(_restep, "B"),
    do: {:error, "Recover the signed acquired receiving frame."}

  defp file(nil), do: nil
  defp file(descriptor), do: Map.take(descriptor, ~w(id label source revision))
end
