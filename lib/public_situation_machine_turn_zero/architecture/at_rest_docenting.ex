defmodule PublicSituationMachineTurnZero.Architecture.AtRestDocenting do
  @moduledoc "Read-only native Regarding Stands and separately sourced staged and acquired views."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHarbor,
    CardRelationings,
    HelicalNext
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]

  @stands [
    {9, "ninth-perch", "Encompassing NINE"},
    {6, "six", "RE-STEPPING Framing"},
    {3, "working-seam", "UPSTANDING ZERO TOWARD THREE"},
    {1, "seat", "Seated locality"},
    {0, "groundward-cylinder", "Groundward ZERO"}
  ]

  def read(sources, restep, helical, address, view, station) when view in ["A", "B"] do
    %{stations: stations, source: course, fixed_eye: eye} =
      HelicalNext.regarding(helical, view)

    with {number, ^address, office} <- Enum.find(@stands, fn {_, id, _} -> id == address end),
         %{index: ^station} = registered <- Enum.find(stations, &(&1.index == station)),
         {:ok, bearing} <- bearing(sources, restep, view) do
      native = sources[address]

      {:ok,
       %{
         stand: %{number: number, id: address, office: office, source: native.source},
         station: registered,
         stations: Enum.map(stations, & &1.index),
         course: course,
         inscription: "THERE–HERE ENGAGEMENTING",
         inscription_source: "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md#observationing-harbor",
         fixed_eye: eye,
         view: view,
         bearing: bearing,
         prepared_receiving: get_in(restep, [:prepared, :groundward, "receiving"]),
         holds: %{mounted_transfer: nil, internal_resounding: nil}
       }}
    else
      {:error, _} = refusal -> refusal
      _ -> {:error, "Elect a registered Regarding Stand and a native helical station."}
    end
  end

  defp bearing(sources, %{prepared: prepared}, "A") do
    %{harbor: %{four: wall}} = AtRestHarbor.read(sources)

    {:ok,
     %{
       role: "THIS ONE FURNISHING TRAVERSALING COB",
       office: "RE-STEPPING Wall",
       source: wall.source_id,
       wall: wall.source_face,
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

  defp bearing(_sources, %{acquired: nil}, "B"),
    do: {:error, "Reciprocal View B awaits an actual acquired receipt."}

  defp bearing(
         _sources,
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
       signed_incidence: get_in(acquired, [:prior_eye_to_tail, "B"])
     }}
  end

  defp bearing(_sources, _restep, "B"),
    do: {:error, "Recover the signed acquired receiving frame."}

  defp file(nil), do: nil
  defp file(descriptor), do: Map.take(descriptor, ~w(id label source revision))
end
