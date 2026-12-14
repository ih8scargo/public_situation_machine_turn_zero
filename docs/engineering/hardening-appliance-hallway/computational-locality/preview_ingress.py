"""Cloud-only read-only entrance for the synthetic Machine fixture."""
import asyncio
import json
import os
from urllib.parse import urlsplit

from aiohttp import ClientSession, ClientTimeout, WSMsgType, web
from yarl import URL

HOST = os.environ["PSM_PREVIEW_HOST"]
ORIGIN = "https://" + HOST
UPSTREAM = "http://127.0.0.1:" + os.environ.get("PSM_WORKSHOP_BACKEND_PORT", "14555")
COOKIE = "_psm_thirtieth_at_rest"
ROUTES = {"/machine/at-rest", "/machine/status", "/phoenix/live_reload/frame"}
ASSETS = {"assets", "fonts", "images"}
CLIENT_KEY = web.AppKey("client", ClientSession)


def allowed_frame(data):
    try:
        frame = json.loads(data)
        if not isinstance(frame, list) or len(frame) != 5:
            return False
        _, _, topic, event, body = frame
        if event == "heartbeat":
            return topic == "phoenix"
        if not isinstance(topic, str) or not topic.startswith("lv:") or not isinstance(body, dict):
            return False
        if event == "phx_join":
            url = urlsplit(body.get("url", ""))
            return url.scheme == "https" and url.netloc == HOST and url.path == "/machine/at-rest"
        if event == "phx_leave":
            return True
        return event == "event" and body.get("event") in {
            "at-rest-context", "at-rest-encompassing-read"
        }
    except (ValueError, TypeError):
        return False


async def forward_socket(request, client, upstream, headers):
    if request.headers.get("Origin") != ORIGIN:
        raise web.HTTPForbidden()
    async with client.ws_connect(upstream, origin=UPSTREAM, headers=headers) as backend:
        browser = web.WebSocketResponse(max_msg_size=1024 * 1024)
        await browser.prepare(request)
        print("Preview LiveView upgrade 101", flush=True)

        async def inbound():
            async for msg in browser:
                if msg.type != WSMsgType.TEXT or not allowed_frame(msg.data):
                    await browser.close(code=1008, message=b"Read-only qualification")
                    return
                if json.loads(msg.data)[3] == "phx_join":
                    print("Preview LiveView join forwarded", flush=True)
                await backend.send_str(msg.data)

        async def outbound():
            async for msg in backend:
                if msg.type == WSMsgType.TEXT:
                    frame = json.loads(msg.data)
                    if frame[3] == "phx_reply" and frame[4].get("status") == "ok":
                        print("Preview LiveView reply ok", flush=True)
                    await browser.send_str(msg.data)
                elif msg.type == WSMsgType.BINARY:
                    await browser.send_bytes(msg.data)

        tasks = [asyncio.create_task(inbound()), asyncio.create_task(outbound())]
        try:
            await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        finally:
            for task in tasks:
                task.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
        return browser


async def forward(request):
    authority = request.headers.get("X-Forwarded-Host") or request.host
    if authority not in {HOST, HOST + ":443"}:
        print("Preview request refused for mismatched Host", flush=True)
        raise web.HTTPNotFound()
    if request.method not in {"GET", "HEAD"}:
        raise web.HTTPMethodNotAllowed(request.method, ["GET", "HEAD"])
    path = request.path
    if any(segment in {".", ".."} for segment in path.split("/")):
        raise web.HTTPNotFound()
    headers = {}
    if COOKIE in request.cookies:
        headers["Cookie"] = COOKIE + "=" + request.cookies[COOKIE]
    upstream = URL(UPSTREAM + request.raw_path, encoded=True)
    client = request.app[CLIENT_KEY]
    if path == "/live/websocket" and request.headers.get("Upgrade", "").lower() == "websocket":
        return await forward_socket(request, client, upstream, headers)
    if path not in ROUTES and path.strip("/").split("/")[0] not in ASSETS:
        raise web.HTTPNotFound()
    async with client.request(request.method, upstream, headers=headers, allow_redirects=False) as result:
        response = web.Response(status=result.status, body=await result.read())
        for key in ("Content-Type", "Cache-Control", "ETag", "Last-Modified"):
            if key in result.headers:
                response.headers[key] = result.headers[key]
        for field in result.headers.getall("Set-Cookie", []):
            if field.startswith(COOKIE + "="):
                response.headers.add("Set-Cookie", field + "; Secure")
        if path.startswith("/machine/"):
            print(f"Preview {request.method} {path} {result.status}", flush=True)
        return response


async def clients(app):
    async with ClientSession(timeout=ClientTimeout(total=30)) as client:
        app[CLIENT_KEY] = client
        yield


app = web.Application(client_max_size=1024 * 1024)
app.cleanup_ctx.append(clients)
app.router.add_route("*", "/{path:.*}", forward)
web.run_app(
    app, host=os.environ.get("PSM_WORKSHOP_INGRESS_BIND", "127.0.0.1"),
    port=int(os.environ.get("PSM_WORKSHOP_INGRESS_PORT", "14554")), access_log=None,
)
