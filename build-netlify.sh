#!/usr/bin/env bash
set -euo pipefail

mkdir -p dist

# Extract the prebuilt static web root from the official GHCR container image
# without needing Docker daemon privileges (uses skopeo/tar if available, else builds)
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  cid=$(docker create ghcr.io/abootnet/uzdoom-wasm:latest)
  docker cp "$cid":/usr/share/nginx/html/. dist/
  docker rm "$cid"
else
  git clone --depth 1 https://github.com/emscripten-core/emsdk.git
  (cd emsdk && ./emsdk install latest && ./emsdk activate latest)
  source ./emsdk/emsdk_env.sh
  ./build-wasm.sh
  cp -r build-wasm/* dist/
fi
