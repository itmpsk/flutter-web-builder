#!/bin/sh
set -eu

version=${1:?Expected Flutter version}
# Inspect the image before Flutter updates any files in its caches.
unexpected_owner=$(find "$FLUTTER_ROOT" /root/.pub-cache \( ! -uid 0 -o ! -gid 0 \) -printf '%U:%G %p' -quit)
if [ -n "$unexpected_owner" ]; then
    echo "Unexpected SDK or pub cache owner: $unexpected_owner" >&2
    exit 1
fi

flutter --version --machine | grep -F "\"frameworkVersion\": \"$version\""
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
flutter create --empty --platforms=web --no-pub smoke_app
cd smoke_app
flutter pub get
flutter build web --release --no-pub --no-wasm-dry-run
test -s build/web/index.html
test -s build/web/main.dart.js
echo "Flutter $version compiled a web app on $(uname -m)"
