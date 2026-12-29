# reassemble

An archive people can browse and download from, and only you can add to. Files put in a folder are
decomposed in the background by [go-reassemble](https://github.com/W-Floyd/go-reassemble), so that
what they have in common is stored once.

Needs a Linux host with FUSE. Docker Desktop cannot show the drop folder on the host.

```sh
mkdir data   # its owner is who the archive runs as
echo "ARCHIVE_HOST=archive.example.com" > .env   # the name people will use
docker compose up -d
cp -r some-release data/drop/
```

| | |
| --- | --- |
| `data/drop` | the archive as a folder: add, rename and delete here |
| port 8081 | read-only page: everything in the archive, to anyone who can reach it |
| port 8080 | admin page, which has no password: anyone who can reach it can change the archive |
| `data/store` | what to back up, with the container stopped |

- Both ports are published. Before the machine is reachable by the public, remove 8080 from
  `ports:` or put it behind your own reverse proxy: Docker's published ports bypass ufw.
- A page opened by any name but `ARCHIVE_HOST`, `localhost` or an IP address answers 403. A reverse
  proxy, for HTTPS or a password, must pass the `Host` header on, or send `ARCHIVE_HOST`.
- Deleting from `data/drop` frees no space by itself. `docker compose exec archive reassemble gc`
  moves what was deleted over 30 days ago to trash, and `reassemble purge`, run likewise, destroys
  what has been there for 30 days.
- Arguments after the image name (`command:` in compose) are those of
  [`reassemble mount`](https://github.com/W-Floyd/go-reassemble/blob/main/docs/mount.md).
