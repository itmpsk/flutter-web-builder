# Flutter Web Builder

[Container image](https://github.com/itmpsk/flutter-web-builder/pkgs/container/flutter-web-builder) · [GitHub Actions](https://github.com/itmpsk/flutter-web-builder/actions/workflows/build.yml)

Build Flutter web apps in Docker on **Linux AMD64 and ARM64**. The image
includes the stable Flutter SDK, Dart, Git and preloaded web artifacts on
Debian trixie-slim. It omits the Android SDK.

## Quick start

Run this command to pull the public image and print the Flutter and Dart
versions. No registry login is required.

```sh
docker run --rm ghcr.io/itmpsk/flutter-web-builder:stable
```

## Build and serve a Flutter web app

Save this Dockerfile in the root of a Flutter project with a committed
`pubspec.lock`. Docker caches the dependencies separately from the app code.
Only the compiled web files are copied into the Nginx image.

```dockerfile
FROM ghcr.io/itmpsk/flutter-web-builder:3.50.4 AS build
WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile

COPY lib/ lib/
COPY web/ web/
# Copy any asset directories declared in pubspec.yaml here.
RUN flutter build web --release --no-pub --no-wasm-dry-run

FROM nginx:alpine
COPY --from=build /app/build/web/ /usr/share/nginx/html/
```

```sh
docker build -t my-flutter-app .
docker run --rm -p 127.0.0.1:8080:80 my-flutter-app
```

Open [localhost:8080](http://localhost:8080). To deploy elsewhere, use the
contents of `/app/build/web/` from the build stage.

## Choosing a tag

| Tag | What it selects |
| --- | --- |
| `3.50.4` | A specific Flutter SDK release. Recommended for CI. |
| `3.50` | The latest published patch in the 3.50 series. |
| `stable`, `latest` | The most recent stable release published by this project. |
| `3.50.4-amd64`, `3.50.4-arm64` | A single architecture for that release. |

Docker selects the matching architecture for all tags without an architecture
suffix. Pin the image by digest if you need an exact build. When upgrading
Flutter, run `flutter pub get` with the new SDK and commit any lockfile changes.

## How releases are tested

GitHub Actions checks for a new stable Flutter release daily at 04:17 UTC.
Native AMD64 and ARM64 runners each compile a sample web app and verify
`index.html` and `main.dart.js`. The workflow publishes the multi-platform
tags only after both tests pass.

To build and test the builder itself, run these commands from this repository.

```sh
docker build --build-arg FLUTTER_VERSION=3.50.4 -t flutter-web-builder:local .
docker run --rm -i flutter-web-builder:local sh -s -- 3.50.4 < ci/smoke-test.sh
```
