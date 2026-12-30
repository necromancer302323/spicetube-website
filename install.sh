#!/bin/bash
# Adds Spicetube to the browser you already use on this Mac, and sets up the Phone Sync helper. No app and no password needed. Run it again to update.
#   curl -fsSL https://spicetube-website.vercel.app/install.sh | bash
# In a browser of your choice (chrome, edge, brave, vivaldi or opera):  … | bash -s edge
# To remove it:  curl -fsSL https://spicetube-website.vercel.app/install.sh | bash -s uninstall
name() { case "$1" in chrome) echo "Google Chrome" ;; edge) echo "Microsoft Edge" ;; brave) echo "Brave Browser" ;; vivaldi) echo Vivaldi ;; opera) echo Opera ;; esac; }
data() { case "$1" in chrome) echo Google/Chrome ;; edge) echo "Microsoft Edge" ;; brave) echo BraveSoftware/Brave-Browser ;; vivaldi) echo Vivaldi ;; opera) echo com.operasoftware.Opera ;; esac; }
has() { local N; N=$(name "$1"); [ -n "$N" ] && { [ -d "/Applications/$N.app" ] || [ -d "$HOME/Applications/$N.app" ]; }; }
main() {
  set -e
  local S="$HOME/Library/Application Support" H="$HOME/Library/Application Support/Spicetube" AGENT="$HOME/Library/LaunchAgents/app.spicetube.connect.plist" ME="gui/$(id -u)" URL=https://music.youtube.com/ T L B K N
  [ "$(uname)" = Darwin ] || { echo "This installer is for Mac."; exit 1; }
  if [ "$1" = uninstall ]; then
    for K in "$H"/Profile*/SingletonLock; do L=$(readlink "$K" || true); if [ -n "$L" ] && kill "${L##*-}" 2>/dev/null; then sleep 3; fi; done # the app that older versions installed
    [ -f "$AGENT" ] && launchctl bootout "$ME/app.spicetube.connect" 2>/dev/null || true
    rm -rf "$AGENT" "$HOME/Applications/Spicetube.app" "$H"
    echo "Spicetube's files were removed. If it's still listed on your browser's extensions page, press Remove there."; exit
  fi
  # The browser asked for, else the one from last time, else the first one there is
  for K in "$1" "$(cat "$H/browser" 2>/dev/null || true)" chrome edge brave vivaldi opera; do if has "$K"; then B=$K; break; fi; done
  [ -n "$B" ] || { echo "Spicetube needs Chrome, Edge, Brave, Vivaldi or Opera. Install one of them and run this again. It can't run in Safari or Firefox yet."; exit 1; }
  N=$(name "$B")
  if [ -n "$1" ] && [ "$1" != "$B" ]; then echo "$(name "$1" | grep . || echo "$1") can't be used for Spicetube on this Mac, so it will use $N."; else echo "Spicetube will use $N."; fi
  T=$(mktemp -d); trap "rm -rf '$T'" EXIT
  echo "Downloading Spicetube…"
  curl -fL --progress-bar "${SPICETUBE_ZIP:-https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Mac.zip}" -o "$T/s.zip"
  ditto -x -k "$T/s.zip" "$T/new"
  [ -f "$T/new/extension/manifest.json" ] || { echo "The download is incomplete. Try again."; exit 1; }
  mkdir -p "$H" "$HOME/Library/LaunchAgents"
  rm -rf "$H/extension"; mv "$T/new/extension" "$H/"; echo "$B" > "$H/browser"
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
    launchctl bootstrap "$ME" "$AGENT" && echo "Phone Sync is ready." || echo "Phone Sync will be ready after your next login."
  fi
  [ -d "$HOME/Applications/Spicetube.app" ] && echo "You no longer need the Spicetube app in the Applications folder inside your home folder. You can move it to the Trash."
  # The browser lists the folders of added extensions in its settings
  added() { grep -qsF "\"path\":\"$H/extension\"" "$S/$(data "$B")"/{,*/}{Secure\ ,}Preferences; }
  if added; then echo "Spicetube is updated. Opening YouTube Music…"
  else
    # A browser only accepts an extension from outside its store from the person using it, so these two steps can't be done here
    osascript -e "tell application \"$N\"" -e activate -e "if (count windows) = 0 then make new window" -e 'tell window 1 to make new tab with properties {URL:"chrome://extensions/"}' -e 'end tell' >/dev/null 2>&1 || echo "Open $N and type this in its address bar: chrome://extensions"
    sleep 1; open -R "$H/extension"
    echo; echo "Two steps left, in $N:"
    echo "  1. Turn on Developer mode, $([ "$B" = edge ] && echo "in the menu on the left" || echo "in the top right corner") of the Extensions page."
    echo "  2. Drag the folder called \"extension\" from the Finder window onto that page."
    echo; echo "Waiting for Spicetube to be added… (Ctrl+C to stop)"
    for K in $(seq 600); do if added; then break; fi; sleep 1; done
    added || { echo "Not added yet. Run the same command again to go on."; exit 1; }
    echo "Spicetube is added. Opening YouTube Music…"
  fi
  [ -n "$SPICETUBE_NO_OPEN" ] || open -a "$N" "$URL"
}
main "$@"
