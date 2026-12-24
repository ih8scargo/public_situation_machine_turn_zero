alias PublicSituationMachineTurnZero.Architecture.{AtRestMaterialRegard, ProjectioningLaw}

"psm_thirtieth_restep_gobbs_cr201_cr209_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")

law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

for chart <- ["A", "B"] do
  %{catalogue: :registered, obligations: rows} = ProjectioningLaw.requirement_status(law, chart)
  true = Enum.all?(rows, &(&1.installed == :unbound))

  [%{id: :u13_return, bounded: %{standing: :qualified_in_scope}}] =
    Enum.filter(rows, & &1.bounded)

  altered = put_in(law.catalogue.geometry.refused, ["inscription-letter-18"])

  %{catalogue: :refused, obligations: refused} =
    ProjectioningLaw.requirement_status(altered, chart)

  true = Enum.all?(refused, &(&1.installed == :refused and is_nil(&1.bounded)))
  {:error, [_]} = ProjectioningLaw.require_integrated(altered)
end

%{recorded: nil, prepared: nil} =
  AtRestMaterialRegard.read(
    %{},
    %{holding: "personal"},
    %{chart: "A", turn: 1, registration: "held"},
    %{
      chart: "B",
      turn: 1,
      registration: "held"
    }
  )

Code.require_file("../cr201/native.exs", __DIR__)
