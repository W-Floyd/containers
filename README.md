# containers

Custom image builds, published to `ghcr.io/<owner>/<name>:latest`.

| Image | Plugins |
| --- | --- |
| `caddy-umami` | [caddy-umami](https://github.com/jonaharagon/caddy-umami) |
| `caddy-cloudflare-umami` | [caddy-dns/cloudflare](https://github.com/caddy-dns/cloudflare), caddy-umami |
| `jellyfin` | linuxserver/jellyfin nightly, server rebuilt with a fix for [jellyfin#18997](https://github.com/jellyfin/jellyfin/issues/18997) |
| [`reassemble`](reassemble/README.md) | [go-reassemble](https://github.com/W-Floyd/go-reassemble), serving a drop folder as a browsable archive |

Base tags are pinned in each Dockerfile; Dependabot opens PRs to bump the Caddy ones.
The jellyfin base is pinned by hand: it must match the server commit built on top of it.
So is the reassemble commit: its store outlives the image.
Plugins build at their latest commit, picked up by the weekly rebuild.
