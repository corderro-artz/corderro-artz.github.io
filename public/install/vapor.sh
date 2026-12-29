#!/bin/sh
# Installs vapor, or brings it up to date. It downloads one file from vapor's release, checks it
# against the SHA-256 below, and runs `vapor setup`. The README says how to start it.
set -eu

fail() {
  echo "vapor was not installed: $1" >&2
  exit 1
}

# Everything is in a function, so that a script that arrives only in part does nothing.
main() {
  version='0.4.0-alpha'
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) platform=linux-x64 sha256='a09773e4d078101e5fc6e701f98c3d2085c958eae83c05aa3373f3c383c0822e' ;;
    Linux-aarch64 | Linux-arm64) platform=linux-arm64 sha256='76b34028ed259be81e056dc3162fcbfe2d058654721b3c883eac3fcc8a315656' ;;
    Darwin-x86_64) platform=osx-x64 sha256='6de083822476f0161ac578b3926f81e5ece1af9076c9d93fe9c5e0bc3dd40ba4' ;;
    Darwin-arm64) platform=osx-arm64 sha256='5c5f61578d6da8273b354c05f26c05ed420c7cd8f1879415c3580fc8f1302e62' ;;
    *) fail "there is no build for $(uname -s) on $(uname -m)." ;;
  esac
  name="vapor-$version-$platform"
  from="${VAPOR_DOWNLOADS:-https://github.com/corderro-artz/vapor/releases/download/v$version}"
  temp=$(mktemp -d)
  trap 'rm -rf "$temp"' EXIT
  curl -fsSL -o "$temp/$name.tar.gz" "$from/$name.tar.gz" || fail "the download did not work."
  if command -v sha256sum >/dev/null; then
    got=$(sha256sum "$temp/$name.tar.gz")
  else
    got=$(shasum -a 256 "$temp/$name.tar.gz")
  fi
  [ "${got%% *}" = "$sha256" ] || fail "the download is not the file of this release."
  tar -xzf "$temp/$name.tar.gz" -C "$temp"
  "$temp/$name/vapor" setup --sha256 "$sha256"
}

main
