defmodule PublicSituationMachineTurnZeroWeb.AtRestLive do
  use PublicSituationMachineTurnZeroWeb, :live_view

  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, CardMotor, TheatreStanding}
  alias PublicSituationMachineTurnZero.Grounding

  @impl true
  def mount(
        _params,
        %{
          "appliance_presentation" => "thirtieth-at-rest",
          "appliance_build" => build,
          "tenth_machine_owner" => owner
        },
        socket
      ) do
    started = System.monotonic_time()
    scene = AtRestScene.read()
    elapsed = System.convert_time_unit(System.monotonic_time() - started, :native, :microsecond)

    {:ok, standing} = Grounding.read(owner)
    cards = standing["cardMotor"] || CardMotor.initial()
    current = TheatreStanding.current_turn(cards)

    socket =
      assign(socket,
        page_title: "The Public Situation Machine · AT REST",
        build: build,
        scene: scene,
        scene_json: Jason.encode!(scene),
        scene_read_us: elapsed,
        standing: %{
          revision: standing["revision"],
          holding: is_map(standing["folder"]),
          sequence: cards["sequence"],
          turn: (current && current["index"]) || 0,
          material_present: is_map(cards["piece"])
        }
      )

    {:ok, socket}
  end

  def mount(_params, _session, socket), do: {:ok, redirect(socket, to: "/machine")}
end
