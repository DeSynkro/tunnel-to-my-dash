#!/usr/bin/env bash
# Publish verified tag-build artifacts to a GitHub Release.
#
# Expected artifacts:
#   linux-appimage        -> Tunnel-to-My-Dash-<version>-x86_64.AppImage + SHA256SUMS
#   windows-portable      -> Tunnel-to-My-Dash-<version>-portable-x64.exe + SHA256SUMS
#   android-release-apk   -> tunnel-to-my-dash-<version>.apk + SHA256SUMS + release-certs.txt
set -euo pipefail

: "${GITHUB_REF_NAME:?}"
: "${GITHUB_REPOSITORY:?}"
: "${GH_TOKEN:?}"

tag="$GITHUB_REF_NAME"
version="${tag#v}"
if [[ "$tag" != v* ]] || [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([-.][0-9A-Za-z.-]+)?$ ]]; then
  echo "error: release tags must look like vMAJOR.MINOR.PATCH (got $tag)" >&2
  exit 1
fi

notes="docs/RELEASE_NOTES_${version}.md"
if [[ ! -f "$notes" ]]; then
  echo "error: missing release notes: $notes" >&2
  exit 1
fi

linux_dir="artifacts/linux-appimage"
windows_dir="artifacts/windows-portable"
android_dir="artifacts/android-release-apk"
appimage="Tunnel-to-My-Dash-${version}-x86_64.AppImage"
exe="Tunnel-to-My-Dash-${version}-portable-x64.exe"
apk="tunnel-to-my-dash-${version}.apk"

for path in \
  "$linux_dir/$appimage" "$linux_dir/SHA256SUMS" \
  "$windows_dir/$exe" "$windows_dir/SHA256SUMS" \
  "$android_dir/$apk" "$android_dir/SHA256SUMS" "$android_dir/release-certs.txt"
do
  if [[ ! -f "$path" ]]; then
    echo "error: missing artifact file: $path" >&2
    exit 1
  fi
done

(cd "$linux_dir" && sha256sum --check SHA256SUMS)
(cd "$windows_dir" && sha256sum --check SHA256SUMS)
(cd "$android_dir" && sha256sum --check SHA256SUMS)

stage="$(mktemp -d "${RUNNER_TEMP:-/tmp}/ttmd-release-assets.XXXXXX")"
trap 'rm -rf "$stage"' EXIT

cp "$linux_dir/$appimage" "$stage/$appimage"
cp "$windows_dir/$exe" "$stage/$exe"
cp "$android_dir/$apk" "$stage/$apk"
cp "$linux_dir/SHA256SUMS" "$stage/SHA256SUMS-linux"
cp "$windows_dir/SHA256SUMS" "$stage/SHA256SUMS-windows"
cp "$android_dir/SHA256SUMS" "$stage/SHA256SUMS-android"
cp "$android_dir/release-certs.txt" "$stage/release-certs.txt"

(cd "$stage" && sha256sum --check SHA256SUMS-linux SHA256SUMS-windows SHA256SUMS-android)

title="Tunnel to My Dash ${version}"

if gh release view "$tag" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  gh release edit "$tag" --repo "$GITHUB_REPOSITORY" --title "$title" --notes-file "$notes"
  gh release upload "$tag" "$stage"/* --repo "$GITHUB_REPOSITORY" --clobber
else
  gh release create "$tag" "$stage"/* \
    --repo "$GITHUB_REPOSITORY" \
    --verify-tag \
    --title "$title" \
    --notes-file "$notes"
fi

gh release view "$tag" --repo "$GITHUB_REPOSITORY" --json url,assets \
  --jq '{url: .url, assets: [.assets[].name]}'
