#!/bin/sh
# Runs reassemble as whoever owns /data, so that nothing in the store is another's.
[ "$(id -u)" != 0 ] || exec su-exec "$(stat -c %u:%g /data)" /usr/local/libexec/reassemble "$@"
exec /usr/local/libexec/reassemble "$@"
