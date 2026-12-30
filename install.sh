#!/bin/bash
# Installs Spicetube and Spicetube Connect (Phone Sync) on a Mac, for this user only. No password needed. Run it again to update.
#   curl -fsSL https://spicetube-website.vercel.app/install.sh | bash
# In a browser of your choice (chrome, edge, brave, vivaldi or opera):  … | bash -s edge
# To remove everything:  curl -fsSL https://spicetube-website.vercel.app/install.sh | bash -s uninstall
# The same list is in launcher.sh
name() { case "$1" in chrome) echo "Google Chrome" ;; edge) echo "Microsoft Edge" ;; brave) echo "Brave Browser" ;; vivaldi) echo Vivaldi ;; opera) echo Opera ;; esac; }
has() { local N; N=$(name "$1"); [ -n "$N" ] && { [ -d "${SPICETUBE_APPS:-/Applications}/$N.app" ] || [ -d "$HOME/Applications/$N.app" ]; }; }
main() {
  set -e
  local H="$HOME/Library/Application Support/Spicetube" APP="$HOME/Applications/Spicetube.app" AGENT="$HOME/Library/LaunchAgents/app.spicetube.connect.plist" ME="gui/$(id -u)" T L B K
  [ "$(uname)" = Darwin ] || { echo "This installer is for Mac."; exit 1; }
  # Close Spicetube if it's open. It runs apart from the usual browser, so other windows stay as they are.
  for K in "$H"/Profile*/SingletonLock; do
    L=$(readlink "$K" || true)
    if [ -n "$L" ] && kill -0 "${L##*-}" 2>/dev/null; then echo "Closing Spicetube…"; kill "${L##*-}"; sleep 3; fi
  done
  if [ "$1" = uninstall ]; then
    [ -f "$AGENT" ] && launchctl bootout "$ME/app.spicetube.connect" 2>/dev/null || true
    rm -rf "$AGENT" "$APP" "$H"
    echo "Spicetube was removed, with its settings and its Google sign-in. Your usual browser wasn't changed."; exit
  fi
  # The browser asked for, else the one from last time, else the first one there is
  for K in "$1" "$(cat "$H/browser" 2>/dev/null || true)" chrome edge brave vivaldi opera; do if has "$K"; then B=$K; break; fi; done
  [ -n "$B" ] || { echo "Spicetube needs Chrome, Edge, Brave, Vivaldi or Opera. Install one of them and run this again. It can't run in Safari or Firefox yet."; exit 1; }
  if [ -n "$1" ] && [ "$1" != "$B" ]; then echo "$(name "$1" | grep . || echo "$1") can't be used for Spicetube on this Mac, so it will use $(name "$B")."; else echo "Spicetube will use $(name "$B")."; fi
  T=$(mktemp -d)
  echo "Downloading Spicetube…"
  curl -fL --progress-bar "${SPICETUBE_ZIP:-https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Mac.zip}" -o "$T/s.zip"
  ditto -x -k "$T/s.zip" "$T/new"
  [ -f "$T/new/extension/manifest.json" ] || { echo "The download is incomplete. Try again."; exit 1; }
  mkdir -p "$H" "$HOME/Applications" "$HOME/Library/LaunchAgents"
  rm -rf "$H/extension" "$APP" "$H"/Profile*/Default/"Service Worker" # The browser would go on running the old sw.js from that cache. Settings are kept elsewhere.
  mv "$T/new/extension" "$H/"; mv "$T/new/Spicetube.app" "$APP"; echo "$B" > "$H/browser"
  if [ -f /Library/LaunchAgents/app.spicetube.connect.plist ]; then echo "Phone Sync's helper is already installed."
  else
    launchctl bootout "$ME/app.spicetube.connect" 2>/dev/null && sleep 2 || true
    rm -rf "$H/Spicetube Connect.app"; mv "$T/new/Spicetube Connect.app" "$H/"
    cat > "$AGENT" <<P
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>Label</key><string>app.spicetube.connect</string><key>AssociatedBundleIdentifiers</key><string>app.spicetube.connect</string>
<key>ProgramArguments</key><array><string>$H/Spicetube Connect.app/Contents/MacOS/SpicetubeConnect</string></array>
<key>RunAtLoad</key><true/><key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>30</integer><key>ProcessType</key><string>Background</string>
</dict></plist>
P
    launchctl bootstrap "$ME" "$AGENT" || echo "The Phone Sync helper will start at your next login."
  fi
  rm -rf "$T"
  echo "Done. Spicetube is in the Applications folder inside your home folder, and in Spotlight. Opening it now…"
  [ -n "$SPICETUBE_NO_OPEN" ] || open "$APP"
}
main "$@"
