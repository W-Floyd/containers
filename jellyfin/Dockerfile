FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS builder
ARG TARGETARCH
# The commit the base image's server was built from (645b813), plus the attached-picture
# extraction fix (jellyfin/jellyfin#18997). Keeping the base commit keeps the database schema identical.
ARG JELLYFIN_COMMIT=f5e4d36601c51a21d8d1ffd47a20d1bc962c8605
WORKDIR /src
RUN git init -q \
    && git fetch -q --depth=1 https://github.com/W-Floyd/jellyfin.git "$JELLYFIN_COMMIT" \
    && git checkout -q FETCH_HEAD
# Same flags as jellyfin-packaging's debian/rules.
RUN dotnet publish Jellyfin.Server --configuration Release --self-contained \
        --runtime "linux-$([ "$TARGETARCH" = amd64 ] && echo x64 || echo "$TARGETARCH")" \
        --output /out -p:DebugSymbols=false -p:DebugType=none \
    && rm -f /out/libcoreclrtraceptprovider.so

# Pinned, not tracked by Dependabot: the base must match JELLYFIN_COMMIT.
FROM lscr.io/linuxserver/jellyfin:nightly-2026121421ubu2604-ls116@sha256:d6171cd66b3c608c306512fb9307cbaf44d24fca3cf4abf43ee7427a64ce6003
COPY --from=builder /out/ /usr/lib/jellyfin/bin/
