alias PublicSituationMachineTurnZero.Architecture.{CardThreshold, NinthPerch}
alias PublicSituationMachineTurnZero.Workshop.GeometryExploration

coils = Enum.map(1..3, &GeometryExploration.coil/1)
[first, second | _] = coils

views =
  for i <- 1..8 do
    id = "ROOMING/" <> String.pad_leading(Integer.to_string(i), 2, "0")
    source = CardThreshold.gallery_rotation(id)

    Map.take(source, [
      :door,
      :door_source,
      :regarding,
      :threshold,
      :pivot,
      :degrees,
      :inverse_degrees,
      :threshold_residual,
      :outline_residual,
      :mounted
    ])
  end

IO.puts(
  Jason.encode!(%{
    coils:
      Enum.map(coils, fn coil ->
        Map.take(coil, [
          :id,
          :radius,
          :depth,
          :width,
          :thickness,
          :points,
          :entrance,
          :minimum_center_height,
          :material_length,
          :status
        ])
      end),
    contact: GeometryExploration.interference(first, second),
    ninth: Map.take(NinthPerch.read(), [:origin, :groundward, :readable, :aperture, :optics]),
    views: views
  })
)
