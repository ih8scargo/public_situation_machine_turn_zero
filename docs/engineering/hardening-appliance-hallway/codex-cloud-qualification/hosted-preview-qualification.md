# Owner-only HTTP Preview Qualificationing Return

This follow-up continues the original Qualificationing Return at `d62591f5a3a54c1a7286264844e34defc2d49223). The ordinary executable remains `fb64afe4789287271ce34316d3e68a94aafea95a`. [Original Qualificationing Return](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d62591f5a3a54c1a7286264844e34defc2d49223/docs/engineering/hardening-appliance-hallway/codex-cloud-qualification/README.md)

| Check | Observed outcome |
| --- | --- |
| Runtime renewal | The resumed runtime reported the latest published configuration and an HTTP Preview on 14554. The qualification workspace persisted. Its local PostgreSQL and Phoenix processes needed to be restarted. This runtime needed no further renewal. |
| Initial owner access | The owner reported being prompted to sign in, completing authentication and receiving HTTP 503. Cloud's own shell received an outbound proxy CONNECT 403 for the Preview host, and Chromium reported a tunnel failure. The outbound refusal is distinct from the owner's authenticated 503. |
| Ordinary loopback | The restarted fixture returned the expected SHA at `/machine/status`. Desktop and portrait touch Chromium joined LiveView and each rendered one Three.js canvas. Directly passing the hosted Host and Origin to the ordinary listener produced HTTP 404 and WebSocket HTTP 403 respectively. |
| Hosted HTTP and LiveView | On the owner's authenticated reload, the Machine rendered. The Cloud adapter recorded HTTP 200 on `/machine/at-rest`, WebSocket upgrade 101, the forwarded LiveView join and successful Phoenix replies. |
| Ingress boundary | The adapter listens on the configured port 14554 and relays to the ordinary launcher on loopback 14555. It serves the read-only Machine routes and static files and checks the exact hosted authority and HTTPS WebSocket Origin before translation to the loopback authority. The relay allows LiveView join, leave, heartbeat and the two read-only context events. Local negative checks returned 404 for an unexpected Host, 405 for HTTP POST and 403 for an unappointed WebSocket Origin. |
| Material and published custody | The Cabinet remained empty. Grounding, steward profiles, arrangements and Storybooking staging each had zero rows after the hosted check. The ordinary executable checkout and the prior publication remained intact. The adapter and its logs reside in the isolated Cloud workspace. |

The owner opens the current authenticated Preview at `/machine/at-rest`. The exact URL comes from the running environment's HTTP Preview for port 14554. After a future runtime renewal, verify the matching published configuration and restore the isolated PostgreSQL, ordinary fixture and runtime adapter processes before repeating the authenticated reload and checking the 101 and join readback.

[Documentation entry](../../../architecture/constitutional-invariants/rounds/hosted-preview-qualification/entry.json) · [Invariants Return](../../../architecture/constitutional-invariants/rounds/hosted-preview-qualification/return.json)

COMMON ONWARD.
