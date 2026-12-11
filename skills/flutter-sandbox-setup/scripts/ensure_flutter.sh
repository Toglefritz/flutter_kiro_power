#!/usr/bin/env bash
# Ensures the Flutter SDK, Dart SDK, and splendid_cli are available in a
# cloud sandbox, installing whatever is missing. Safe to run repeatedly.
#
# Usage:
#   ensure_flutter.sh              Check, install what is missing, run pub get.
#   ensure_flutter.sh --check-only Report status without installing anything.
#
# Environment:
#   FLUTTER_HOME     Install location. Default: $HOME/flutter-sdk
#   FLUTTER_VERSION  Flutter tag to install. Overrides the `flutter-version`
#                    file in the skill directory, one level above this script.
#                    Must be a tag in the flutter/flutter repo.
#
# Project dependencies: run this script from inside the project repository. It runs `flutter pub get` in every Flutter or Dart package
# (a directory with a pubspec.yaml) found within three levels of the repository
# root (found with `git rev-parse` from the current directory), skipping hidden directories and build output.
#
# Exit codes: 0 = everything ready, 1 = something is missing or failed.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION_FILE="$SCRIPT_DIR/../flutter-version"
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo "")"
FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter-sdk}"
CHECK_ONLY=0
[ "${1:-}" = "--check-only" ] && CHECK_ONLY=1

FLUTTER_VERSION="${FLUTTER_VERSION:-$(tr -d '[:space:]' < "$VERSION_FILE")}"
FAILED=0
EXPORT_LINE="export PATH=\"$FLUTTER_HOME/bin:\$HOME/.pub-cache/bin:\$PATH\""

log() { printf '[flutter-setup] %s\n' "$*"; }
fail() { log "FAILED: $*"; FAILED=1; }

# Put the SDK and pub-cache executables on PATH for this process.
export PATH="$FLUTTER_HOME/bin:$HOME/.pub-cache/bin:$PATH"

# 1. Base tools Flutter itself needs.
for tool in git curl unzip xz; do
  command -v "$tool" >/dev/null 2>&1 || fail "missing system tool: $tool (install with the OS package manager)"
done

# 2. Network reachability. Only probed when something must be downloaded.
probe() {
  curl -sS -o /dev/null --max-time 15 -I "$1" 2>/dev/null && log "reachable: $1" || { fail "cannot reach $1"; return 1; }
}

NEED_FLUTTER=0
command -v flutter >/dev/null 2>&1 || NEED_FLUTTER=1
NEED_SPLENDID=0
command -v splendid_cli >/dev/null 2>&1 || NEED_SPLENDID=1

if [ "$CHECK_ONLY" = 1 ]; then
  [ "$NEED_FLUTTER" = 1 ] && fail "flutter not found on PATH (expected at $FLUTTER_HOME)"
  [ "$NEED_SPLENDID" = 1 ] && fail "splendid_cli not found on PATH"
else
  if [ "$NEED_FLUTTER" = 1 ] || [ "$NEED_SPLENDID" = 1 ]; then
    probe https://github.com
    probe https://storage.googleapis.com
    probe https://pub.dev
  fi
  if [ "$FAILED" = 1 ]; then
    log "Network access is blocked or system tools are missing. Cannot install."
    exit 1
  fi

  # 3. Flutter SDK, shallow-cloned at the pinned tag.
  if [ "$NEED_FLUTTER" = 1 ]; then
    log "Installing Flutter $FLUTTER_VERSION into $FLUTTER_HOME"
    rm -rf "$FLUTTER_HOME"
    git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME" \
      || fail "git clone of Flutter $FLUTTER_VERSION failed"
  fi

  if command -v flutter >/dev/null 2>&1; then
    flutter config --no-analytics >/dev/null 2>&1
    # Downloads the Dart SDK and the artifacts analyze and test need. No mobile or web tooling.
    flutter precache --universal >/dev/null 2>&1 || fail "flutter precache failed"
  fi

  # 4. splendid_cli.
  if [ "$NEED_SPLENDID" = 1 ] && command -v dart >/dev/null 2>&1; then
    log "Installing splendid_cli"
    dart pub global activate splendid_cli >/dev/null 2>&1 || fail "dart pub global activate splendid_cli failed"
  fi

  # 5. Persist PATH for later shells in the same sandbox.
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [ -f "$rc" ] || [ "$rc" = "$HOME/.bashrc" ]; then
      grep -qF "$FLUTTER_HOME/bin" "$rc" 2>/dev/null || echo "$EXPORT_LINE" >> "$rc"
    fi
  done

  # 6. Project dependencies for every package in the repository.
  if [ -n "$REPO_ROOT" ] && command -v flutter >/dev/null 2>&1; then
    while IFS= read -r pubspec; do
      pkg_dir="$REPO_ROOT/$(dirname "$pubspec")"
      log "pub get in $pkg_dir"
      (cd "$pkg_dir" && flutter pub get >/dev/null 2>&1) || fail "pub get failed in $pkg_dir"
    done < <(cd "$REPO_ROOT" && find . -maxdepth 4 -name pubspec.yaml \
      -not -path '*/.*' -not -path '*/build/*' -not -path '*/node_modules/*')
  fi
fi

# 7. Final status report.
command -v flutter >/dev/null 2>&1 && log "flutter: $(flutter --version 2>/dev/null | head -1)" || log "flutter: MISSING"
command -v dart >/dev/null 2>&1 && log "dart: $(dart --version 2>&1)" || log "dart: MISSING"
command -v splendid_cli >/dev/null 2>&1 && log "splendid_cli: found" || log "splendid_cli: MISSING"

if [ "$FAILED" = 0 ]; then
  log "READY. In new shells run: $EXPORT_LINE"
  exit 0
fi
log "NOT READY. Report the failures above in chat and fall back to the unverified handoff."
exit 1
