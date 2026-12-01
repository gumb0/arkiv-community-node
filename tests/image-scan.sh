#!/usr/bin/env bash
# Builds the images this repository builds and scans each one for known
# vulnerabilities, runnable locally: exactly what the image-scan
# workflow runs. Fails on a high or critical vulnerability that has a
# fixed version; one with no fix is left out, since there is nothing to
# move to. A finding accepted on purpose goes in .trivyignore.yaml,
# with its reason.
#
# The images the stack pulls are scanned too, but only reported: their
# fixes come from upstream. Uptime Kuma is pinned in compose.yaml. The
# node's own client images are pinned by the network in its
# images.env; NETWORK_DIR, the network's directory, includes them.
set -euo pipefail
cd "$(dirname "$0")/.."

note(){ printf '== %s\n' "$*"; }

# Pinned like the stack's own base images.
TRIVY=aquasec/trivy:0.67.2@sha256:e2b22eac59c02003d8749f5b8d9bd073b62e30fefaef5b7c8371204e0a4b0c08
cache="${TRIVY_CACHE_DIR:-$HOME/.cache/trivy}"
mkdir -p "$cache"

# Trivy exits 1 on its own errors, so findings get a code of their own.
# npm, corepack and yarn ship inside the Node base image as tools; the
# marketplace commands never load them, so their own dependencies are
# not scanned.
trivy() {
  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v "$cache:/root/.cache/trivy" \
    -v "$PWD:/src:ro" -w /src \
    "$TRIVY" image --quiet --scanners vuln \
    --severity HIGH,CRITICAL --ignore-unfixed \
    --ignorefile .trivyignore.yaml \
    --skip-dirs /usr/local/lib/node_modules/npm \
    --skip-dirs /usr/local/lib/node_modules/corepack \
    --skip-dirs '/opt/yarn-*' \
    "$@"
}

# compose.yaml cannot be read on its own: the client images come from
# the override setup.sh renders. Each built service is `build: ./<dir>`
# with nothing else, so building the directory is the same build.
failed=()
for dockerfile in */Dockerfile; do
  dir=${dockerfile%/Dockerfile}
  image="arkiv-community-node-$dir"
  note "build $image"
  docker build --quiet --tag "$image" "$dir" >/dev/null
  note "scan $image"
  status=0
  trivy --exit-code 2 "$image" || status=$?
  case $status in
    0) ;;
    2) failed+=("$image") ;;
    *) echo "the scan of $image did not run (exit $status)" >&2; exit 1 ;;
  esac
done

pulled=$(sed -n 's/^ *image: *//p' compose.yaml)
if [ -n "${NETWORK_DIR:-}" ]; then
  pulled+=$'\n'$(sed -n 's/^[EC]L_IMAGE=//p' "$NETWORK_DIR/images.env")
fi
for image in $pulled; do
  note "report on $image (pulled, not failed on)"
  report=$(trivy --exit-code 0 --format json "$image") || {
    echo "the scan of $image did not run" >&2; exit 1; }
  jq -r '[.Results[]?.Vulnerabilities[]?.Severity]
    | "fixable: \(map(select(. == "CRITICAL")) | length) critical, \(map(select(. == "HIGH")) | length) high"' \
    <<<"$report"
done

if [ ${#failed[@]} -gt 0 ]; then
  echo "fixable high or critical vulnerabilities in: ${failed[*]}" >&2
  exit 1
fi
note "no fixable high or critical vulnerabilities in the built images"
