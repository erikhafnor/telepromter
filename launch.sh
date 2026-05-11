#!/bin/bash
# Launch the teleprompter in Chrome's app mode, fullscreen.
#
# Uses a dedicated user-data-dir so this works whether or not Chrome is
# already running. The dedicated profile also means mic permission persists
# across runs without touching your main Chrome profile.

set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
HTML="$DIR/teleprompter.html"
URL="file://$HTML"
PROFILE="$HOME/.teleprompter-chrome-profile"

if [ ! -f "$HTML" ]; then
  echo "Error: teleprompter.html not found at $HTML"
  exit 1
fi

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
EDGE="/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"

if [ -x "$CHROME" ]; then
  BIN="$CHROME"
  BROWSER="Chrome"
elif [ -x "$EDGE" ]; then
  BIN="$EDGE"
  BROWSER="Edge"
else
  echo "Google Chrome (or Edge) not found in /Applications."
  echo ""
  echo "Open this file manually in Chrome or Edge:"
  echo "  $HTML"
  echo ""
  echo "Note: Web Speech API only works in Chrome / Edge on macOS — not Safari."
  exit 1
fi

"$BIN" \
  --app="$URL" \
  --start-fullscreen \
  --user-data-dir="$PROFILE" \
  >/dev/null 2>&1 &
disown

echo "Launched teleprompter in $BROWSER (dedicated profile)."
echo "If a mic prompt appears, allow it. It will be remembered for next time."
echo ""
echo "You can close the blank tab in your regular Chrome window — the"
echo "teleprompter runs in its own separate window."
