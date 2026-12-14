#!/bin/sh
# Keep CrossOver's High Resolution Mode, but set Windows scaling to 100 %.
#   retina-fix.sh [bottle]            apply (default bottle: Steam)
#   retina-fix.sh --status [bottle]   show the current values
#   retina-fix.sh --undo [bottle]     back to CrossOver's 200 %
set -eu

WINE=""
for app in "$HOME/Applications/CrossOver.app" /Applications/CrossOver.app; do
  if [ -x "$app/Contents/SharedSupport/CrossOver/bin/wine" ]; then
    WINE="$app/Contents/SharedSupport/CrossOver/bin/wine"
    break
  fi
done
[ -n "$WINE" ] || { echo "CrossOver.app not found in ~/Applications or /Applications" >&2; exit 1; }

mode=apply
case "${1:-}" in --status|--undo) mode=${1#--}; shift ;; esac
bottle=${1:-Steam}

reg() { "$WINE" --bottle "$bottle" reg "$@" 2>/dev/null; }

show() {
  echo "Bottle: $bottle"
  for key in 'HKCU\Software\Wine\Mac Driver' 'HKCU\Control Panel\Desktop' 'HKCU\Software\Wine\Fonts'; do
    reg query "$key" | grep -E 'RetinaMode|LogPixels' || true
  done
}

case $mode in
  status) show; exit 0 ;;
  apply)  dpi=96 ;;
  undo)   dpi=192 ;;
esac

reg add 'HKCU\Software\Wine\Mac Driver' /v RetinaMode /t REG_SZ /d y /f >/dev/null
reg add 'HKCU\Control Panel\Desktop' /v LogPixels /t REG_DWORD /d "$dpi" /f >/dev/null
reg add 'HKCU\Software\Wine\Fonts' /v LogPixels /t REG_DWORD /d "$dpi" /f >/dev/null
show
echo "Quit Steam fully (Steam > Exit) and start it again for this to apply."
