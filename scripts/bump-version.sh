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

# Fetch sha256 sums (each file is "<hex>  <filename>\n")
declare -A SUMS
for target in darwin-arm64 darwin-x64 linux-x64 linux-arm64; do
  url="https://github.com/${REPO}/releases/download/v${VERSION}/gentity-${target}.sha256"
  echo ":: fetching $url"
  SUMS[$target]=$(curl -fsSL "$url" | awk '{print $1}')
  if [ -z "${SUMS[$target]}" ]; then
    echo "error: empty sha256 for $target. Does v${VERSION} exist on GitHub?" >&2
    exit 1
  fi
done

# Rewrite version
sed -i.bak -E "s/^( +)version \"[^\"]+\"/\1version \"${VERSION}\"/" "$FORMULA"

# Rewrite each sha256 line. Each appears exactly once per OS/arch block;
# we use the preceding `gentity-<target>` URL line as an anchor so the
# substitution can't accidentally hit the wrong sha (perl multi-line).
python3 - <<PY
import re, pathlib
p = pathlib.Path("${FORMULA}")
text = p.read_text()
sums = {
  "darwin-arm64": "${SUMS[darwin-arm64]}",
  "darwin-x64":   "${SUMS[darwin-x64]}",
  "linux-arm64":  "${SUMS[linux-arm64]}",
  "linux-x64":    "${SUMS[linux-x64]}",
}
for target, sha in sums.items():
  pattern = re.compile(
    r'(gentity-' + re.escape(target) + r'"\s*\n\s*sha256 ")[0-9a-f]{64}(")',
    re.MULTILINE,
  )
  new = pattern.sub(rf'\g<1>{sha}\g<2>', text)
  if new == text:
    raise SystemExit(f"failed to update sha256 for {target} — formula structure changed?")
  text = new
p.write_text(text)
PY

rm -f "${FORMULA}.bak"

echo
echo ":: diff:"
git --no-pager diff -- "$FORMULA" || true
echo
echo "Next:"
echo "  git add $FORMULA"
echo "  git commit -m \"gentity: bump to ${VERSION}\""
echo "  git push"
