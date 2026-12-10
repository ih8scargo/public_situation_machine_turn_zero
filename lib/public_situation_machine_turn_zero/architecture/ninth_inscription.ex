defmodule PublicSituationMachineTurnZero.Architecture.NinthInscription do
  @moduledoc "The finite presentation footprint on the issued NINTH stock."

  # Fractions of the actual Plate. These determine only the readable in-plane
  # rectangle. The Flat itself and its supporting solid keep Bill's dimensions.
  @width 0.56
  @height 0.48

  def read do
    %{source: "waistband", initial: [0.22, 0.26], extent: [@width, @height]}
  end

  def allowed?([u, v]),
    do: is_number(u) && is_number(v) && u >= 0 && v >= 0 && u <= 1 - @width && v <= 1 - @height

  def allowed?(_), do: false
end
