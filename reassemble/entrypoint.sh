#!/bin/sh
# Serves the store at /data/store: as a folder at /data/drop, an admin page on 8080, and a
# read-only page on 8081. Arguments are mount's own, such as --settle 30s.
set -eu
drop=/data/drop
owner=$(stat -c %u:%g /data)
# fusermount3 refuses a user without a name.
getent passwd "${owner%:*}" >/dev/null || echo "archive:x:$owner::/:/sbin/nologin" >> /etc/passwd
# What a container that was killed left mounted, which nothing answers for.
while grep -q " $drop fuse" /proc/self/mounts; do umount -l "$drop"; done
su-exec "$owner" mkdir -p "$drop"
[ -e "$REASSEMBLE_STORE/store.db" ] || reassemble init
exec reassemble mount --allow-other --http 0.0.0.0:8080 --http-readonly 0.0.0.0:8081 "$@" "$drop"
