#!/usr/bin/env bash
# Builds the Windows app and its installer into dist/.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' pubspec.yaml)
notes=$(awk -v v="$version" '$0 ~ "^## \\[" v "\\]" {on=1; next} /^## \[/ {on=0} on' CHANGELOG.md | head -c 1500 | base64 -w0)
flutter build windows --release --no-pub --dart-define=RELEASE_NOTES="$notes"
# The VC++ runtime next to the exe: starts on a PC that never installed it.
for f in msvcp140.dll vcruntime140.dll vcruntime140_1.dll; do
  cp "/c/Windows/System32/$f" build/windows/x64/runner/Release/
done
iscc="$LOCALAPPDATA/Programs/Inno Setup 6/ISCC.exe"
[ -f "$iscc" ] || iscc="/c/Program Files (x86)/Inno Setup 6/ISCC.exe"
# Git Bash would read /Q as a path.
MSYS_NO_PATHCONV=1 "$iscc" /Q "/DAppVersion=$version" installer/app.iss
ls -l "dist/tadar-setup-$version.exe"
