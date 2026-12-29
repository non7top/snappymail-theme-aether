#!/usr/bin/env bash
# Usage: package.sh <version>. Writes dist/snappymail-theme-aether-<version>.tgz and dist/SHA256SUMS.
set -euo pipefail
version=${1:?version}
name=aether
cd "$(dirname "$0")/.."

rm -rf dist
mkdir -p "dist/$name"
cp -R "$name/." LICENSE NOTICE "dist/$name/"
# the plugin manager compares this with the release tag
echo "$version" > "dist/$name/VERSION"
# fixed order, owner and time, so the same commit gives the same bytes
tar -C dist --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$(git log -1 --format=%ct)" \
    -cf - "$name" | gzip -n > "dist/snappymail-theme-aether-$version.tgz"
rm -rf "dist/${name:?}"
(cd dist && sha256sum ./*.tgz > SHA256SUMS)
