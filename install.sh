#!/bin/bash
# Installs Spicetube and Spicetube Connect (Phone Sync) on a Mac, for this user only. No password needed. Run it again to update.
#   curl -fsSL https://spicetube-website.vercel.app/install.sh | bash
# To remove everything:  curl -fsSL https://spicetube-website.vercel.app/install.sh | bash -s uninstall
main() {
  set -e
  local H="$HOME/Library/Application Support/Spicetube" APP="$HOME/Applications/Spicetube.app" AGENT="$HOME/Library/LaunchAgents/app.spicetube.connect.plist" ME="gui/$(id -u)" T L
  [ "$(uname)" = Darwin ] || { echo "This installer is for Mac."; exit 1; }
  # Close the Spicetube window if it's open. Its Chrome is a separate one, so other Chrome windows stay as they are.
  L=$(readlink "$H/Profile/SingletonLock" || true)
  if [ -n "$L" ] && kill -0 "${L##*-}" 2>/dev/null; then echo "Closing Spicetube…"; kill "${L##*-}"; sleep 3; fi
  if [ "$1" = uninstall ]; then
    [ -f "$AGENT" ] && launchctl bootout "$ME/app.spicetube.connect" 2>/dev/null || true
    rm -rf "$AGENT" "$APP" "$H"
    echo "Spicetube was removed, with its settings and its Google sign-in. Your usual Chrome wasn't changed."; exit
  fi
  [ -d "/Applications/Google Chrome.app" ] || [ -d "$HOME/Applications/Google Chrome.app" ] || { echo "Spicetube needs Google Chrome. Install it from https://www.google.com/chrome/ and run this again."; exit 1; }
  T=$(mktemp -d)
  echo "Downloading Spicetube…"
  curl -fL --progress-bar "${SPICETUBE_ZIP:-https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Mac.zip}" -o "$T/s.zip"
  ditto -x -k "$T/s.zip" "$T/new"
  [ -f "$T/new/extension/manifest.json" ] || { echo "The download is incomplete. Try again."; exit 1; }
  mkdir -p "$H" "$HOME/Applications" "$HOME/Library/LaunchAgents"
  rm -rf "$H/extension" "$APP" "$H/Profile/Default/Service Worker" # Chrome would go on running the old sw.js from that cache. Settings are kept elsewhere.
  mv "$T/new/extension" "$H/"; mv "$T/new/Spicetube.app" "$APP"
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
