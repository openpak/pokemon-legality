# Deploy: pokemon-legality

Quadlet `pokemon-legality.container` on the `openpak.network` network (pinned IP via `pin-ips.sh --apply`),
image `ghcr.io/openpak/pokemon-legality:latest`, `AutoUpdate=registry`, volume for `/data` (the RSA key).
Port block 20170 (HTTP). Internal only; callers send `X-Internal-Key` (`PKHAX_INTERNAL_KEY` in the shared env).
Tags `v*.*.*` build the image; no other trigger.

## Rootless container user

The image runs as UID and GID 10001. Before updating an existing deployment,
check that the service account owns the key volume and can access
the required files. For rootless Podman, use these settings in the Quadlet
`[Container]` section to map that account to the image user.

```ini
UserNS=keep-id:uid=10001,gid=10001
User=10001:10001
NoNewPrivileges=true
DropCapability=all
```

Test with disposable data first. Verify startup, access to the mounted files
and restart persistence. Keep the old image and unit together for rollback.
Other runtimes need equivalent access for the image UID.

## Process termination

Send `SIGTERM` or `SIGINT` and allow at least ten seconds before forcing a stop.
Allow active requests up to six seconds to finish. Long-lived connections can close at the deadline.
Check the service logs before retrying interrupted writes.
