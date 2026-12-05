#!/usr/bin/env bash
# Install Lefthook, then turn on this repo's git hooks.
# Release assets include the version, for example lefthook_2.3.1_Linux_x86_64.
# Do not use an unversioned gzip name. That file is not published.
set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y jq
fi

if ! command -v lefthook >/dev/null 2>&1; then
  arch="$(uname -m)"
  case "$arch" in
    x86_64) cpu="x86_64" ;;
    aarch64 | arm64) cpu="aarch64" ;;
    *)
      echo "install-lefthook: unsupported architecture: $arch" >&2
      exit 1
      ;;
  esac

  tag="$(curl -fsSL https://api.github.com/repos/evilmartians/lefthook/releases/latest | jq -r '.tag_name')"
  if [[ -z "$tag" || "$tag" == "null" ]]; then
    echo "install-lefthook: could not read the latest Lefthook release" >&2
    exit 1
  fi
  ver="${tag#v}"
  url="https://github.com/evilmartians/lefthook/releases/download/${tag}/lefthook_${ver}_Linux_${cpu}"
  echo "install-lefthook: downloading ${url}"
  curl -fsSL -o /tmp/lefthook "$url"
  sudo install -m 755 /tmp/lefthook /usr/local/bin/lefthook
  rm -f /tmp/lefthook
fi

# Some tools set core.hooksPath. Lefthook refuses that path unless --force is set.
if git config --get core.hooksPath >/dev/null 2>&1; then
  lefthook install --force
else
  lefthook install
fi
echo "install-lefthook: hooks installed"
