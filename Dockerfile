FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash ca-certificates curl git libstdc++6 unzip xz-utils zip \
    && rm -rf /var/lib/apt/lists/*

ENV FLUTTER_ROOT=/opt/flutter \
    PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:${PATH}" \
    CI=true \
    FLUTTER_SUPPRESS_ANALYTICS=true \
    DART_SUPPRESS_ANALYTICS=true

ARG FLUTTER_VERSION=3.50.4
ARG FLUTTER_REVISION
# Flutter uses the Git checkout to identify the SDK and its engine revision.
# Normalize archive owners before this layer is saved. Rootless builders must
# be able to unpack every layer, including the Gradle wrapper in the web cache.
RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" --single-branch \
        https://github.com/flutter/flutter.git "$FLUTTER_ROOT" \
    && cd "$FLUTTER_ROOT" \
    && test "$(git rev-parse HEAD)" = "${FLUTTER_REVISION:-$(git rev-parse HEAD)}" \
    && git switch -c stable \
    && flutter precache --web \
    && flutter --version --machine | grep -F "\"frameworkVersion\": \"${FLUTTER_VERSION}\"" \
    && chown -hR 0:0 "$FLUTTER_ROOT" /root/.pub-cache

LABEL org.opencontainers.image.title="Flutter Web Builder" \
      org.opencontainers.image.description="Flutter SDK with web artifacts for Linux AMD64 and ARM64" \
      org.opencontainers.image.version="${FLUTTER_VERSION}" \
      org.opencontainers.image.source="https://github.com/itmpsk/flutter-web-builder"

WORKDIR /app
CMD ["flutter", "--version"]
