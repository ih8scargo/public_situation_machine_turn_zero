{:ok, _} = Application.ensure_all_started(:postgrex)
port = String.to_integer(System.fetch_env!("READINESS_TEST_PORT"))
IO.puts("PROBE_BEGIN")
started = System.monotonic_time(:millisecond)

{:ok, conn} =
  Postgrex.start_link(
    hostname: "127.0.0.1",
    port: port,
    username: System.get_env("PSM_DB_USER", "postgres"),
    password: System.fetch_env!("PSM_DB_PASSWORD"),
    database: System.fetch_env!("READINESS_TEST_DATABASE")
  )

for _ <- 0..60 do
  result =
    case Postgrex.query(conn, "SELECT 1", [], queue: false, timeout: 400) do
      {:ok, %{rows: [[1]]}} -> "ready"
      {:error, _} -> "unavailable"
    end

  IO.puts("#{System.monotonic_time(:millisecond) - started}\t#{result}")
  Process.sleep(250)
end
