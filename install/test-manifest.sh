#!/bin/sh
# Network-free checks for manifests/tools.sh.
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
MANIFEST="$SCRIPT_DIR/manifests/tools.sh"

# shellcheck disable=SC1090
. "$MANIFEST"

printf '%s\n' "$TOOLS" | awk -F '|' '
  NF == 0 || (NF == 1 && $1 == "") { next }
  NF != 8 {
    printf "manifest row %d has %d fields, expected 8: %s\n", NR, NF, $0 > "/dev/stderr"
    bad = 1
    next
  }
  $1 == "" {
    printf "manifest row %d has an empty command key\n", NR > "/dev/stderr"
    bad = 1
  }
  seen[$1]++ {
    printf "duplicate manifest command key: %s\n", $1 > "/dev/stderr"
    bad = 1
  }
  $3 != "" && $4 !~ /^(musl|static|gnu)$/ {
    printf "manifest row %s: gh_libc must be musl, static or gnu\n", $1 > "/dev/stderr"
    bad = 1
  }
  END { exit bad }
'

for required in zsh nvim lvim atuin zellij yazi lazygit clang clangd java tree-sitter; do
  printf '%s\n' "$TOOLS" | awk -F '|' -v key="$required" '$1 == key { found = 1 } END { exit !found }' \
    || { printf 'required manifest command is missing: %s\n' "$required" >&2; exit 1; }
done

# Every tool named by an install.sh component must exist in the manifest.
for t in $(sed -n '/^REGISTRY="/,/^"/p' "$SCRIPT_DIR/install.sh" | grep '|' | cut -d'|' -f5 | tr ' ' '\n' | sort -u); do
  printf '%s\n' "$TOOLS" | awk -F '|' -v key="$t" '$1 == key { found = 1 } END { exit !found }' \
    || { printf 'component tool missing from the manifest: %s\n' "$t" >&2; exit 1; }
done

case "$NVIM_DEFAULT" in
  v[0-9]*.[0-9]*.[0-9]*) ;;
  *) printf 'NVIM_DEFAULT is not an exact vX.Y.Z release: %s\n' "$NVIM_DEFAULT" >&2; exit 1 ;;
esac
case "$JAVA_SDKMAN_VERSION" in
  21.*-*) ;;
  *) printf 'JAVA_SDKMAN_VERSION must pin a Java 21 SDKMAN candidate: %s\n' "$JAVA_SDKMAN_VERSION" >&2; exit 1 ;;
esac
case "$SDKMAN_INSTALL_URL" in
  'https://get.sdkman.io?ci=true&rcupdate=false') ;;
  *) printf 'SDKMAN install URL must keep CI mode and profile mutation disabled\n' >&2; exit 1 ;;
esac

printf 'Tool manifest contract passed.\n'
