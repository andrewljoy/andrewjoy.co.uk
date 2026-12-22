FROM alpine:3.25 AS builder

ARG HUGO_VERSION=0.135.0
ARG HUGO_BASEURL=https://dev.andrewjoy.co.uk/

RUN apk add --no-cache \
      curl \
      tar \
      libc6-compat \
      libstdc++ \
    && curl -fsSL \
      "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz" \
      -o /tmp/hugo.tar.gz \
    && tar -xzf /tmp/hugo.tar.gz -C /usr/local/bin hugo \
    && rm /tmp/hugo.tar.gz \
    && hugo version

WORKDIR /src
COPY . .

RUN hugo \
      --minify \
      --baseURL "${HUGO_BASEURL}" \
      --destination /build/public
FROM docker.io/nginx/nginx-unprivileged:1.30.9-alpine3.24

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=builder --chown=101:101 /build/public /usr/share/nginx/html

USER 101:101

EXPOSE 8080

