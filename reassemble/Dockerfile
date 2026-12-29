# Everything is cross-compiled on the build machine, as go-reassemble's own Dockerfile does.
FROM --platform=$BUILDPLATFORM golang:1.27.5-bookworm AS builder
RUN apt-get update && apt-get install -y --no-install-recommends \
        binutils-x86-64-linux-gnu binutils-aarch64-linux-gnu xz-utils cmake ninja-build python3 \
    && rm -rf /var/lib/apt/lists/*
ARG BUILDARCH
ARG ZIG_VERSION=0.17.1
RUN case $BUILDARCH in \
        amd64) arch=x86_64 sum=3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a ;; \
        arm64) arch=aarch64 sum=a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795 ;; \
        *) echo "no zig for $BUILDARCH" >&2; exit 1 ;; \
    esac \
    && curl -sSfL -o /tmp/zig.tar.xz https://ziglang.org/download/$ZIG_VERSION/zig-$arch-linux-$ZIG_VERSION.tar.xz \
    && echo "$sum  /tmp/zig.tar.xz" | sha256sum -c - \
    && mkdir /opt/zig && tar -xJf /tmp/zig.tar.xz -C /opt/zig --strip-components=1 && rm /tmp/zig.tar.xz
RUN curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none
ENV PATH=/root/.cargo/bin:/opt/zig:$PATH
# Pinned, and bumped by hand: the store outlives the image, so upgrades are deliberate.
ARG REASSEMBLE_COMMIT=de868d5faf98d3d82fb9fb6da26cd57b0cc9f40c
WORKDIR /src
RUN git init -q \
    && git fetch -q --depth=1 https://github.com/W-Floyd/go-reassemble.git "$REASSEMBLE_COMMIT" \
    && git checkout -q FETCH_HEAD
ARG TARGETOS TARGETARCH
RUN VERSION=$REASSEMBLE_COMMIT scripts/dist.sh $TARGETOS/$TARGETARCH \
    && mv dist/reassemble-$TARGETOS-$TARGETARCH /reassemble

FROM alpine:3.22
# fusermount3 is setuid root: it mounts for a user who is not.
RUN apk add --no-cache fuse3 su-exec && echo user_allow_other > /etc/fuse.conf
COPY --from=builder /reassemble /usr/local/libexec/reassemble
COPY reassemble.sh /usr/local/bin/reassemble
COPY entrypoint.sh /usr/local/bin/
ENV REASSEMBLE_STORE=/data/store
EXPOSE 8080 8081
HEALTHCHECK --start-period=1m CMD wget -q -O /dev/null http://127.0.0.1:8081/
ENTRYPOINT ["entrypoint.sh"]
