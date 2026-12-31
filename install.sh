#!/bin/bash
# Adds Spicetube to the browser you already use on this Mac, and sets up the Phone Sync helper. No app and no password needed. Run it again to update.
#   curl -fsSL https://spicetube-website.vercel.app/install.sh | bash
# In a browser of your choice (chrome, edge, brave, vivaldi, opera, firefox or safari):  … | bash -s safari
# To update, whichever browser it is in:  … | bash -s update   (the command you installed with does the same)
# To remove it:  curl -fsSL https://spicetube-website.vercel.app/install.sh | bash -s uninstall
name() { case "$1" in chrome) echo "Google Chrome" ;; edge) echo "Microsoft Edge" ;; brave) echo "Brave Browser" ;; vivaldi) echo Vivaldi ;; opera) echo Opera ;; firefox) echo Firefox ;; safari) echo Safari ;; esac; }
data() { case "$1" in chrome) echo Google/Chrome ;; edge) echo "Microsoft Edge" ;; brave) echo BraveSoftware/Brave-Browser ;; vivaldi) echo Vivaldi ;; opera) echo com.operasoftware.Opera ;; esac; }
has() { local N; N=$(name "$1"); [ -n "$N" ] && { [ -d "/Applications/$N.app" ] || [ -d "$HOME/Applications/$N.app" ]; }; }
# Gives up on a download that stalls for 15 seconds, and tries again
get() { curl -fL --connect-timeout 10 --speed-limit 1000 --speed-time 15 --retry 2 "$@"; }
go() { [ -n "$SPICETUBE_NO_OPEN" ] || open "$@"; } # fails if the program isn't there
# SPICETUBE_GUI: started by the "Install Spicetube" app (app.applescript), so questions are windows instead of text. Stop ends with 3.
ask() { osascript -e 'on run a' -e 'activate' -e 'display dialog (item 1 of a) with title "Install Spicetube" buttons {"Stop", item 2 of a} default button 2 cancel button 1 with icon note' -e 'end run' "$1" "$2" >/dev/null 2>&1; }
step() { echo; echo "$1"; if [ -n "$SPICETUBE_GUI" ]; then ask "$1" Done || exit 3; return; fi; [ -n "$SPICETUBE_NO_OPEN" ] || { printf "Press Return when that's done. "; read -r _ < /dev/tty; }; }
# Puts Spicetube into the folder where the Userscripts app keeps its scripts. macOS may ask whether Terminal may access data from other apps.
scripts() { echo "$HOME/Library/Containers/com.userscripts.macos.Userscripts-Extension/Data/Documents/scripts"; }
put() {
  local D K; D=$(scripts)
  get -sS "${SPICETUBE_SCRIPT:-https://spicetube-website.vercel.app/spicetube.user.js}" -o "$1/s.js" && grep -q "^// @name  *Spicetube" "$1/s.js" || return 1
  for K in $(seq 20); do if [ -d "${D%/scripts}" ]; then break; fi; sleep 1; done
  [ -d "${D%/scripts}" ] && mkdir -p "$D" 2>/dev/null && cp "$1/s.js" "$D/Spicetube.user.js" 2>/dev/null
}
# Safari and Firefox run Spicetube as a script, inside a free add-on. They only accept that from the person using them, so this opens each place and waits.
script() {
  local N SITE=https://spicetube-website.vercel.app K; N=$(name "$1")
  # Already there: only the newest files, no steps
  if { [ "$1" = firefox ] && [ "$2" = firefox ]; } || { [ "$1" = safari ] && [ -d /Applications/Userscripts.app ] && [ -f "$(scripts)/Spicetube.user.js" ] && put "$3"; }; then
    [ "$1" = firefox ] && echo "Spicetube updates itself in Firefox." || echo "Spicetube is updated. On YouTube Music, click </> next to the address bar once, then reload the page."
    go -a "$N" https://music.youtube.com/; return
  fi
  if [ "$1" = firefox ]; then
    go -a Firefox https://addons.mozilla.org/firefox/addon/violentmonkey/
    step "1 of 2. In Firefox, press \"Add to Firefox\". Violentmonkey is a free add-on that runs scripts on websites."
    go -a Firefox $SITE/spicetube.user.js
    step "2 of 2. Press Install on the page that opened."
  else
    # Its folder is there as soon as the download starts, so only opening it shows that it's ready
    until go -g -a Userscripts 2>/dev/null; do
      open "macappstore://apps.apple.com/app/id1463298887" || true
      step "1 of 3. In the App Store window, press Get and wait until the button says Open. Userscripts is a free app that runs scripts on websites."
      go -g -a Userscripts 2>/dev/null || { echo "Userscripts isn't installed yet."; sleep 2; }
    done
    sleep 1; go -a Safari https://music.youtube.com/
    step "2 of 3. In Safari, open Settings > Extensions and tick Userscripts."
    if put "$3"; then echo "Spicetube is added to Userscripts."
    else
      go -a Safari $SITE/spicetube.user.js
      step "Spicetube couldn't be added by itself. On the page full of code, click </> next to the address bar, allow access if Safari asks, then click the message to install."
    fi
    step "3 of 3. On YouTube Music, click </> next to the address bar, choose Always Allow on This Website, and reload the page."
  fi
  go -a "$N" https://music.youtube.com/
  echo; echo "Done. A flame button in the bottom left of YouTube Music opens Spicetube."
  if [ "$1" = safari ]; then echo "To use your phone as a remote: press the phone button in the player bar, then Connect this Mac. Once is enough."; fi
}
# The version in a Spicetube folder
version() { sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$1/manifest.json" 2>/dev/null | head -1; }
main() {
  set -e
  local S="$HOME/Library/Application Support" H="$HOME/Library/Application Support/Spicetube" AGENT="$HOME/Library/LaunchAgents/app.spicetube.connect.plist" ME="gui/$(id -u)" URL=https://music.youtube.com/ T L B K N HAVE NEW FRESH SHARED
  [ "$(uname)" = Darwin ] || { echo "This installer is for Mac."; exit 1; }
  if [ "$1" = uninstall ]; then
    for K in "$H"/Profile*/SingletonLock; do L=$(readlink "$K" || true); if [ -n "$L" ] && kill "${L##*-}" 2>/dev/null; then sleep 3; fi; done # the app that older versions installed
    launchctl bootout "$ME/app.spicetube.connect" 2>/dev/null || true
    if [ -f /Library/LaunchAgents/app.spicetube.connect.plist ]; then # from SpicetubeConnect.pkg
      echo "The phone helper was installed for everyone on this Mac, so removing it needs your Mac's password."
      sudo rm -rf /Library/LaunchAgents/app.spicetube.connect.plist "/Library/Application Support/Spicetube" || echo "The phone helper is still there."
    fi
    [ -f "$(scripts)/Spicetube.user.js" ] && { rm -f "$(scripts)/Spicetube.user.js" 2>/dev/null || echo "Remove Spicetube under </> in Safari yourself."; } || true
    rm -rf "$AGENT" "$HOME/Applications/Spicetube.app" "$H"
    echo "Spicetube's files were removed. If it's still listed on your browser's extensions page, press Remove there."; exit
  fi
  local LAST BEFORE; LAST=$(cat "$H/browser" 2>/dev/null || true); BEFORE=$LAST
  if [ "$1" = update ]; then shift; FRESH=1; [ -f "$H/browser" ] || { echo "Spicetube isn't installed yet, so this installs it."; }
  else case "$LAST" in firefox|safari) LAST= ;; esac; fi # without a name, the command is the one for Chrome and its relatives
  # The browser asked for, else the one from last time, else the first one there is
  for K in "$1" "$LAST" chrome edge brave vivaldi opera firefox safari; do if has "$K"; then B=$K; break; fi; done
  N=$(name "$B")
  if [ -n "$1" ] && [ "$1" != "$B" ]; then echo "$(name "$1" | grep . || echo "$1") can't be used for Spicetube on this Mac, so it will use $N."; else echo "Spicetube will use $N."; fi
  T=$(mktemp -d); trap "rm -rf '$T'" EXIT
  # All browsers share one folder and one phone helper. If another browser already brought the newest ones, there is nothing to download.
  HAVE=$(version "$H/extension")
  if [ -z "$FRESH" ] && [ -n "$HAVE" ] && launchctl print "$ME/app.spicetube.connect" >/dev/null 2>&1; then
    NEW=$(get -sS -m 20 https://spicetube-website.vercel.app/spicetube.meta.js 2>/dev/null | sed -n 's/.*@version  *//p')
    [ "$(printf '%s\n' "$NEW" "$HAVE" | sort -V | tail -1)" = "$HAVE" ] && SHARED=1
  fi
  if [ -n "$SHARED" ]; then echo "Spicetube $HAVE is already on this Mac, so there's nothing to download."
  else
  echo "Downloading Spicetube…"
  # From the website first: some networks take over a minute to reach GitHub's download servers
  get --progress-bar "${SPICETUBE_ZIP:-https://spicetube-website.vercel.app/Spicetube-Mac.zip}" -o "$T/s.zip" || get --connect-timeout 90 --speed-time 90 --progress-bar https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Mac.zip -o "$T/s.zip"
  ditto -x -k "$T/s.zip" "$T/new"
  [ -f "$T/new/extension/manifest.json" ] || { echo "The download is incomplete. Try again."; exit 1; }
  mkdir -p "$H" "$HOME/Library/LaunchAgents"
  rm -rf "$H/extension"; mv "$T/new/extension" "$H/" # for Safari and Firefox too, so that adding another browser later is only the last steps
  fi
  if [ -f /Library/LaunchAgents/app.spicetube.connect.plist ]; then
    [ "$B" = safari ] && [ "$(plutil -extract CFBundleShortVersionString raw "/Library/Application Support/Spicetube/Spicetube Connect.app/Contents/Info.plist" 2>/dev/null)" = 1.0 ] && echo "Your Phone Sync helper is too old for Safari. Get SpicetubeConnect.pkg from the website again." || echo "Phone Sync's helper is already installed."
  elif [ -z "$SHARED" ]; then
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
  if [ -z "$SHARED" ] && [ "$B" != safari ] && [ -d /Applications/Userscripts.app ] && [ -f "$(scripts)/Spicetube.user.js" ] && put "$T"; then echo "Spicetube in Safari is updated too. There, click </> on YouTube Music once, then reload the page."; fi
  case "$B" in firefox|safari) script "$B" "$BEFORE" "$T"; echo "$B" > "$H/browser"; exit ;; esac
  echo "$B" > "$H/browser"
  # The browser lists the folders of added extensions in its settings
  added() { grep -qsF "\"path\":\"$H/extension\"" "$S/$(data "$B")"/{,*/}{Secure\ ,}Preferences; }
  if added; then echo "Spicetube is $([ -n "$SHARED" ] && echo "already in $N and up to date" || echo updated). Opening YouTube Music…"
  else
    # A browser only accepts an extension from outside its store from the person using it, so these two steps can't be done here
    osascript -e "tell application \"$N\"" -e activate -e "if (count windows) = 0 then make new window" -e 'tell window 1 to make new tab with properties {URL:"chrome://extensions/"}' -e 'end tell' >/dev/null 2>&1 || K="Open $N and type this in its address bar: chrome://extensions"
    case "$K" in Open*) echo "$K" ;; *) K= ;; esac
    sleep 1; open -R "$H/extension"
    echo; echo "Two steps left, in $N:"
    echo "  1. Turn on Developer mode, $([ "$B" = edge ] && echo "in the menu on the left" || echo "in the top right corner") of the Extensions page."
    echo "  2. Drag the folder called \"extension\" from the Finder window onto that page."
    echo; echo "Waiting for Spicetube to be added… (Ctrl+C to stop)"
    if [ -n "$SPICETUBE_GUI" ]; then # the window stays until the folder is added, and closes by itself
      L="${K:+$K

}1. In $N, turn on Developer mode, $([ "$B" = edge ] && echo "in the menu on the left" || echo "in the top right corner") of the Extensions page.

2. Drag the folder called \"extension\" from the Finder window onto that page.

This window closes by itself when that's done."
      until added; do
        ask "$L" "I did both" & K=$!
        while kill -0 $K 2>/dev/null; do if added; then pkill -P $K || true; break; fi; sleep 1; done
        wait $K || added || exit 3
        sleep 2
      done
    fi
    for K in $(seq 600); do if added; then break; fi; sleep 1; done
    added || { echo "Not added yet. Run the same command again to go on."; exit 1; }
    echo "Spicetube is added. Opening YouTube Music…"
  fi
  [ -n "$SPICETUBE_NO_OPEN" ] || open -a "$N" "$URL"
}
main "$@"
