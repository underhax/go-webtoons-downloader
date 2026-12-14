FROM golang:1.27.5-alpine3.25@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS go-builder

WORKDIR /build

ARG VERSION=dev

COPY go.mod ./
COPY cmd/ ./cmd/
COPY internal/ ./internal/

RUN mkdir -p /out/data/webtoons /out/etc/ssl/certs /out/usr/local/bin && \
    chmod 0755 /out/etc /out/etc/ssl /out/etc/ssl/certs /out/data && \
    chmod 0700 /out/data/webtoons && \
    cp /etc/ssl/certs/ca-certificates.crt /out/etc/ssl/certs/ca-certificates.crt && \
    chmod 0444 /out/etc/ssl/certs/ca-certificates.crt && \
    CGO_ENABLED=0 go build -ldflags="-s -w -X 'main.AppVersion=${VERSION}'" -trimpath -o /out/usr/local/bin/wtd ./cmd/wtd

FROM scratch AS app

COPY --from=go-builder /out/etc /etc
COPY --from=go-builder /out/data /data
COPY --from=go-builder --chmod=0555 /out/usr/local/bin/wtd /usr/local/bin/wtd

ENTRYPOINT ["/usr/local/bin/wtd"]
