defmodule PublicSituationMachineTurnZero.Architecture.HistoricalGallery do
  @moduledoc """
  Owns the optional Eighth Gallery witness. The only executable historic source is the
  separately audited, fixed Python transport. Phoenix retains the Human encounter and
  all material authority.
  """
  use GenServer

  @root Path.expand("../../..", __DIR__)
  @manifest Path.join(@root, "priv/gallery/eleventh-historical-workshop.json")
  @external_resource @manifest
  @historical Jason.decode!(File.read!(@manifest))
  @revision "4d0738317bdd3875db2c9468a7b8a1238442677a"
  @files @historical["files"]
  @script Path.join(@root, "scripts/serve-eleventh-historical.py")
  @empty %{port: nil, number: nil, workspace: nil}

  def start_link(_options), do: GenServer.start_link(__MODULE__, @empty, name: __MODULE__)

  def open do
    if Process.whereis(__MODULE__),
      do: GenServer.call(__MODULE__, :open, 10_000),
      else: {:error, :local_service_unavailable}
  end

  @impl true
  def init(state), do: {:ok, state}

  @impl true
  def handle_call(:open, _from, %{number: number} = state) when is_integer(number) do
    {:reply, {:ok, address(number)}, state}
  end

  def handle_call(:open, _from, state) do
    case run() do
      {:ok, %{number: number} = next} -> {:reply, {:ok, address(number)}, next}
      {:error, reason} -> {:reply, {:error, reason}, state}
    end
  end

  @impl true
  def handle_info({port, {:exit_status, _status}}, %{port: port} = state) do
    File.rm_rf(state.workspace)
    {:noreply, @empty}
  end

  def handle_info(_message, state), do: {:noreply, state}

  @impl true
  def terminate(_reason, %{port: port, workspace: workspace}) when is_port(port) do
    if Port.info(port), do: Port.close(port)
    File.rm_rf(workspace)
    :ok
  end

  def terminate(_reason, _state), do: :ok

  defp address(number), do: "http://localhost:#{number}/?at-rest"

  defp run do
    with python when is_binary(python) <- System.find_executable("python3"),
         {:ok, archive} <- read_verified_archive(),
         {:ok, workspace} <- staging_directory() do
      result =
        with :ok <- stage_verified_archive(workspace, archive) do
          launch(python, workspace)
        end

      if match?({:error, _}, result), do: File.rm_rf(workspace)
      result
    else
      nil -> {:error, :python_unavailable}
      {:error, reason} -> {:error, reason}
    end
  end

  defp read_verified_archive do
    with true <- @historical["revision"] == @revision,
         git when is_binary(git) <- System.find_executable("git"),
         {bytes, 0} <-
           System.cmd(git, ["archive", "--format=tar", @revision | Map.keys(@files)], cd: @root),
         {:ok, contents} <- :erl_tar.extract({:binary, bytes}, [:memory]),
         verified <- Map.new(contents, fn {path, body} -> {List.to_string(path), body} end),
         true <- Enum.sort(Map.keys(verified)) == Enum.sort(Map.keys(@files)),
         true <-
           Enum.all?(verified, fn {path, body} -> digest(body) == Map.fetch!(@files, path) end) do
      {:ok, verified}
    else
      _ -> {:error, :archival_source_unavailable}
    end
  end

  defp digest(bytes), do: Base.encode16(:crypto.hash(:sha256, bytes), case: :lower)

  defp staging_directory do
    basename =
      "psm-eighth-gallery-" <> Base.url_encode64(:crypto.strong_rand_bytes(12), padding: false)

    workspace = Path.join(System.tmp_dir!(), basename)

    case File.mkdir(workspace) do
      :ok ->
        case File.chmod(workspace, 0o700) do
          :ok ->
            {:ok, workspace}

          _ ->
            File.rm_rf(workspace)
            {:error, :staging_unavailable}
        end

      _ ->
        {:error, :staging_unavailable}
    end
  end

  defp stage_verified_archive(workspace, archive) do
    Enum.reduce_while(archive, :ok, fn {relative, bytes}, _ ->
      path = Path.join(workspace, relative)

      with :ok <- File.mkdir_p(Path.dirname(path)), :ok <- File.write(path, bytes) do
        {:cont, :ok}
      else
        _ -> {:halt, {:error, :staging_unavailable}}
      end
    end)
  end

  defp launch(python, workspace) do
    env = System.find_executable("env")

    if env do
      parent_port =
        :public_situation_machine_turn_zero
        |> Application.get_env(:private_machine, [])
        |> Keyword.get(:port, 4310)

      port =
        Port.open({:spawn_executable, env}, [
          :binary,
          :exit_status,
          :stderr_to_stdout,
          {:line, 512},
          {:args, ["-i", python, "-I", "-S", "-B", @script, workspace, to_string(parent_port)]}
        ])

      receive do
        {^port, {:data, {:eol, "READY " <> raw}}} ->
          case Integer.parse(raw) do
            {number, ""} when number in 1024..65_535 ->
              {:ok, %{port: port, number: number, workspace: workspace}}

            _ ->
              Port.close(port)
              {:error, :transport_unavailable}
          end

        {^port, _} ->
          if Port.info(port), do: Port.close(port)
          {:error, :transport_unavailable}
      after
        4_000 ->
          Port.close(port)
          {:error, :transport_unavailable}
      end
    else
      {:error, :transport_unavailable}
    end
  end
end
