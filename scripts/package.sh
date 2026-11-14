#!/usr/bin/env bash
# Build dist/qa-session-v<VERSION>.zip for distribution to buyers.
# Contents (at the zip root): qa-session/, LICENSE, INSTALL.md, CHANGELOG.md, README.md
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

die() { echo "package.sh: error: $*" >&2; exit 1; }

command -v zip >/dev/null 2>&1 || die "'zip' is not installed"
[[ -f VERSION ]] || die "VERSION file is missing"
VERSION="$(tr -d '[:space:]' < VERSION)"
[[ -n "$VERSION" ]] || die "VERSION file is empty"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$ ]] || die "VERSION '$VERSION' is not a semantic version"

for f in qa-session/SKILL.md LICENSE INSTALL.md CHANGELOG.md README.md; do
  [[ -e "$f" ]] || die "required file missing: $f"
done

OUT="dist/qa-session-v${VERSION}.zip"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

# Stage a clean copy so only intended files end up in the zip.
cp -R qa-session "$STAGE/qa-session"
cp LICENSE INSTALL.md CHANGELOG.md README.md "$STAGE/"

# Strip dev and OS junk from the staged copy.
find "$STAGE" \( \
    -name '.git' -o -name '.gitignore' -o -name '.gitattributes' \
    -o -name '.DS_Store' -o -name '._*' -o -name 'Thumbs.db' -o -name 'desktop.ini' \
    -o -name '__MACOSX' -o -name '.idea' -o -name '.vscode' \
    -o -name '*.swp' -o -name '*.swo' -o -name '*~' -o -name '*.bak' -o -name '*.tmp' -o -name '*.log' \
    -o -name '__pycache__' -o -name '*.pyc' -o -name 'node_modules' \
    -o -name '.env' -o -name '.env.*' -o -name '*.secret*' -o -name 'secrets' \
  \) -prune -exec rm -rf {} +

mkdir -p dist
rm -f "$OUT"
(cd "$STAGE" && zip -rqX "$ROOT/$OUT" qa-session LICENSE INSTALL.md CHANGELOG.md README.md)

echo "Built $OUT"
