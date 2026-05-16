#!/usr/bin/env bash
# Bump Formula/gentity.rb to a new CLI release.
#
# Usage:
#   ./scripts/bump-version.sh 0.0.3
#
# Fetches the four .sha256 sidecars from
# https://github.com/gentityapp/cli/releases/download/v<version>/
# and rewrites the `version` + four `sha256` lines in the formula.
# Prints a diff at the end so the operator can sanity-check before
# committing.
#
# Idempotent: safe to re-run for the same version.
#
# Compatibility: avoids `declare -A` so this runs on macOS's stock
# bash 3.2 as well as any recent Linux bash.
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <version>   (e.g. 0.0.3, no leading v)" >&2
  exit 2
fi

VERSION="$1"
REPO="gentityapp/cli"
FORMULA="Formula/gentity.rb"

if [ ! -f "$FORMULA" ]; then
  echo "error: $FORMULA not found — run this from the tap repo root." >&2
  exit 1
fi

fetch_sum() {
  # $1 = target (e.g. darwin-arm64). Echoes the sha256 hex on stdout.
  local target="$1"
  local url="https://github.com/${REPO}/releases/download/v${VERSION}/gentity-${target}.sha256"
  echo ":: fetching $url" >&2
  local sum
  sum="$(curl -fsSL "$url" | awk '{print $1}')"
  if [ -z "$sum" ]; then
    echo "error: empty sha256 for $target. Does v${VERSION} exist on GitHub?" >&2
    exit 1
  fi
  printf '%s' "$sum"
}

SUM_DARWIN_ARM64="$(fetch_sum darwin-arm64)"
SUM_DARWIN_X64="$(fetch_sum darwin-x64)"
SUM_LINUX_X64="$(fetch_sum linux-x64)"
SUM_LINUX_ARM64="$(fetch_sum linux-arm64)"

# Rewrite the formula in-place. We use Python rather than sed because
# multi-line anchored substitution (sha256 line that follows the
# matching gentity-<target> url) is awkward to express portably in
# BSD vs GNU sed.
SUM_DARWIN_ARM64="$SUM_DARWIN_ARM64" \
SUM_DARWIN_X64="$SUM_DARWIN_X64" \
SUM_LINUX_X64="$SUM_LINUX_X64" \
SUM_LINUX_ARM64="$SUM_LINUX_ARM64" \
VERSION="$VERSION" \
FORMULA="$FORMULA" \
python3 - <<'PY'
import os, re, pathlib, sys
p = pathlib.Path(os.environ["FORMULA"])
text = p.read_text()
text = re.sub(r'(^( +)version ")[^"]+(")', rf'\g<1>{os.environ["VERSION"]}\g<3>', text, flags=re.MULTILINE)
sums = {
  "darwin-arm64": os.environ["SUM_DARWIN_ARM64"],
  "darwin-x64":   os.environ["SUM_DARWIN_X64"],
  "linux-arm64":  os.environ["SUM_LINUX_ARM64"],
  "linux-x64":    os.environ["SUM_LINUX_X64"],
}
for target, sha in sums.items():
  pattern = re.compile(
    r'(gentity-' + re.escape(target) + r'"\s*\n\s*sha256 ")[0-9a-f]{64}(")',
    re.MULTILINE,
  )
  new = pattern.sub(rf'\g<1>{sha}\g<2>', text)
  if new == text:
    sys.exit(f"failed to update sha256 for {target} — formula structure changed?")
  text = new
p.write_text(text)
PY

echo
echo ":: diff:"
git --no-pager diff -- "$FORMULA" || true
echo
echo "Next:"
echo "  git add $FORMULA"
echo "  git commit -m \"gentity: bump to ${VERSION}\""
echo "  git push"
