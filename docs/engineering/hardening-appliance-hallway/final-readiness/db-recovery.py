"""Exercise the pinned Postgrex client against a controlled loopback relay."""
import asyncio
import json
import os
from pathlib import Path
import socket
from time import monotonic

ROOT = Path(__file__).resolve().parent


async def main():
    upstream_port = int(os.environ.get("READINESS_UPSTREAM_PORT", "5432"))
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        port = probe.getsockname()[1]
    env = os.environ | {"READINESS_TEST_PORT": str(port)}
    assert env["READINESS_TEST_DATABASE"].startswith("psm_thirtieth_")
    ep = env["READINESS_BEAMS"]
    proc = await asyncio.create_subprocess_exec(
        "elixir", "-pa", ep, ROOT / "db-client.exs",
        env=env, stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.DEVNULL
    )
    streams = set()
    connections = []

    async def transfer(reader, writer):
        while block := await reader.read(65536):
            writer.write(block)
            await writer.drain()

    async def relay(client_reader, client_writer):
        connections.append(round((monotonic() - started) * 1000))
        server_reader, server_writer = await asyncio.open_connection("127.0.0.1", upstream_port)
        pair = (client_writer, server_writer)
        streams.add(pair)
        tasks = [asyncio.create_task(transfer(client_reader, server_writer)),
                 asyncio.create_task(transfer(server_reader, client_writer))]
        try:
            await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        finally:
            for task in tasks:
                task.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
            for writer in pair:
                writer.close()
            streams.discard(pair)

    assert (await asyncio.wait_for(proc.stdout.readline(), 10)).strip() == b"PROBE_BEGIN"
    started = monotonic()
    rows = []

    async def collect():
        async for line in proc.stdout:
            fields = line.decode().strip().split("\t")
            if len(fields) == 2 and fields[0].isdigit() and fields[1] in {"ready", "unavailable"}:
                rows.append({"ms": int(fields[0]), "status": fields[1]})

    capture = asyncio.create_task(collect())
    await asyncio.sleep(1.4)
    server = await asyncio.start_server(relay, "127.0.0.1", port)
    initial_open = round((monotonic() - started) * 1000)
    await asyncio.sleep(5)
    server.close()
    outage_start = round((monotonic() - started) * 1000)
    active_at_outage = len(streams)
    for pair in list(streams):
        for writer in pair:
            writer.transport.abort()
    await server.wait_closed()
    await asyncio.sleep(1.8)
    server = await asyncio.start_server(relay, "127.0.0.1", port)
    reopened = round((monotonic() - started) * 1000)
    await capture
    assert await proc.wait() == 0
    server.close()
    await server.wait_closed()

    def first(start, end, result):
        return next((row["ms"] for row in rows if start <= row["ms"] < end and row["status"] == result), None)

    first_ready = first(initial_open, outage_start, "ready")
    transient_unavailable = first(outage_start, reopened, "unavailable")
    recovered = first(reopened, 30000, "ready")
    print(json.dumps({
        "scope": "One pinned Postgrex client, read-only SELECT 1, artificial loopback relay",
        "initialRelayOpenedMs": initial_open, "firstReadyMs": first_ready,
        "outageStartedMs": outage_start, "activeAtOutage": active_at_outage, "firstUnavailableAfterOutageMs": transient_unavailable,
        "relayReopenedMs": reopened, "firstReadyAfterOutageMs": recovered,
        "relayedConnectionsMs": connections, "samples": rows
    }, indent=2))
    assert all(value is not None for value in (first(0, initial_open, "unavailable"), first_ready,
                                              transient_unavailable, recovered))


if __name__ == "__main__":
    asyncio.run(main())
