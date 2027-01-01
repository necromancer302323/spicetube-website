#!/bin/bash
# Adds Spicetube to the browser you already use on this Mac, and sets up the Phone Sync helper. No app and no password needed. Run it again to update.
#   curl -fsSL https://spicetube.in/install.sh | bash
# In a browser of your choice (chrome, edge, brave, vivaldi, opera, firefox or safari):  … | bash -s safari
# To update, whichever browser it is in:  … | bash -s update   (the command you installed with does the same)
# To remove it:  curl -fsSL https://spicetube.in/install.sh | bash -s uninstall
name() { case "$1" in chrome) echo "Google Chrome" ;; edge) echo "Microsoft Edge" ;; brave) echo "Brave Browser" ;; vivaldi) echo Vivaldi ;; opera) echo Opera ;; firefox) echo Firefox ;; safari) echo Safari ;; esac; }
data() { case "$1" in chrome) echo Google/Chrome ;; edge) echo "Microsoft Edge" ;; brave) echo BraveSoftware/Brave-Browser ;; vivaldi) echo Vivaldi ;; opera) echo com.operasoftware.Opera ;; esac; }
has() { local N; N=$(name "$1"); [ -n "$N" ] && { [ -d "/Applications/$N.app" ] || [ -d "$HOME/Applications/$N.app" ]; }; }
# Gives up on a download that stalls for 15 seconds, and tries again
get() { curl -fL --connect-timeout 10 --speed-limit 1000 --speed-time 15 --retry 2 "$@"; }
go() { [ -n "$SPICETUBE_NO_OPEN" ] || open "$@"; } # fails if the program isn't there
# With windows instead of text, for the "Install Spicetube" app (app.applescript):  bash install.sh gui
# One small window that stays on top of the browser. ui pick|step|busy "heading" "text" "button" "other button" ["code|name|what to do|1 if ticked"…]. The other button ends with 3; pick prints the ticked codes.
UI='ObjC.import("Cocoa"); ObjC.import("stdlib");
function run([kind, head, text, ok, no, ...items]) {
  const app = $.NSApplication.sharedApplication; app.setActivationPolicy(1);
  const stack = $.NSStackView.alloc.init; stack.setOrientation(1); stack.setAlignment(5); stack.setSpacing(10); stack.setEdgeInsets({ top: 20, left: 22, bottom: 18, right: 22 });
  const add = (v, gap) => { stack.addArrangedSubview(v); if (gap !== undefined) stack.setCustomSpacingAfterView(gap, v); return v; };
  const label = (s, size, bold, grey) => { const l = $.NSTextField.wrappingLabelWithString(s); l.setSelectable(false); l.setFont(bold ? $.NSFont.boldSystemFontOfSize(size) : $.NSFont.systemFontOfSize(size)); if (grey) l.setTextColor($.NSColor.secondaryLabelColor); l.setPreferredMaxLayoutWidth(380); l.widthAnchor.constraintEqualToConstant(380).setActive(true); return l; };
  add(label(head, 17, true)); if (text) add(label(text, 14), 16);
  ObjC.registerSubclass({ name: "SpicetubeButtons", methods: { "tick:": { types: ["void", ["id"]], implementation: () => {} }, "ok:": { types: ["void", ["id"]], implementation: () => app.stopModalWithCode(1) }, "no:": { types: ["void", ["id"]], implementation: () => app.stopModalWithCode(3) } } }); // a box without an action crashes the window when clicked
  const target = $.SpicetubeButtons.alloc.init;
  const boxes = items.map((x) => { const [code, name, note, on] = x.split("|"), b = $.NSButton.checkboxWithTitleTargetAction(name, target, "tick:"); b.setFont($.NSFont.systemFontOfSize(14)); b.setState(on ? 1 : 0); add(b, 1); add(label("      " + note, 12, false, true), 10); return [code, b]; });
  if (kind === "busy") { const p = $.NSProgressIndicator.alloc.init; p.setStyle(0); p.setIndeterminate(true); p.widthAnchor.constraintEqualToConstant(380).setActive(true); p.startAnimation(null); add(p); }
  const button = (t, act, key) => { const b = $.NSButton.buttonWithTitleTargetAction(t, target, act); b.setControlSize(3); b.setKeyEquivalent(key); return b; };
  const row = $.NSStackView.alloc.init; row.setSpacing(10); if (no) row.addArrangedSubview(button(no, "no:", "\u001b")); if (ok) row.addArrangedSubview(button(ok, "ok:", "\r")); if (ok || no) add(row);
  const win = $.NSWindow.alloc.initWithContentRectStyleMaskBackingDefer($.NSMakeRect(0, 0, 424, 100), 1, 2, false); win.setTitle("Install Spicetube"); win.setContentView(stack); win.setContentSize(stack.fittingSize);
  win.setLevel(3); win.setCollectionBehavior(257); // on top, also of a full-screen browser
  win.center; if (kind === "step") { const f = $.NSScreen.mainScreen.visibleFrame; win.setFrameOrigin($.NSMakePoint(f.origin.x + 24, f.origin.y + 24)); } // bottom left: the switch is at the top right
  app.activateIgnoringOtherApps(true); win.makeKeyAndOrderFront(null);
  if (Number(app.runModalForWindow(win)) !== 1) $.exit(3);
  return boxes.filter(([, b]) => Number(b.state) === 1).map(([c]) => c).join(" ");
}'
ui() { osascript -l JavaScript -e "$UI" "$@" 2>/dev/null; }
# A step the person does. With a third argument, the window closes by itself once that command succeeds.
ask() {
  local P; ui step "${HEAD:-$N}" "$1" "$2" Skip >/dev/null & P=$!
  while kill -0 $P 2>/dev/null; do if [ -n "$3" ] && $3; then pkill -P $P || true; wait $P 2>/dev/null || true; return 0; fi; sleep 1; done
  wait $P
}
step() { echo; echo "$1"; if [ -n "$SPICETUBE_GUI" ]; then ask "$1" Next || exit 3; return; fi; [ -n "$SPICETUBE_NO_OPEN" ] || { printf "Press Return when that's done. "; read -r _ < /dev/tty; }; }
# The browser lists the folders of added extensions in its settings
added() { grep -qsF "\"path\":\"$HOME/Library/Application Support/Spicetube/extension\"" "$HOME/Library/Application Support/$(data "${1:-$B}")"/{,*/}{Secure\ ,}Preferences; }
corner() { [ "$B" = edge ] && echo "in the menu on the left" || echo "in the top right corner"; }
# The checklist, then each ticked browser in turn
gui() {
  local K N NOTE ON=1 PICK DONE= LEFT= L R ITEMS=(); L=$(mktemp)
  for K in chrome brave edge opera vivaldi firefox safari; do
    has $K || continue
    case $K in safari) NOTE="You get the free Userscripts app and turn it on in Safari." ;; firefox) NOTE="You add the free Violentmonkey add-on and press Install." ;; *) NOTE="You turn on Developer mode and drag in one folder." ;; esac
    [ $K != safari ] && [ $K != firefox ] && added $K && NOTE="Already added. This updates it."
    ITEMS+=("$K|$(name $K)|$NOTE|$ON"); ON=
  done
  while [ -z "$PICK" ]; do PICK=$(ui pick "Where do you want Spicetube?" "Tick every browser you use for YouTube Music. Browsers want you to do the last steps yourself. A small window shows you each one." Install Cancel "${ITEMS[@]}") || exit 0; done
  set -- $PICK; ON=0
  for K in "$@"; do
    ON=$((ON+1)); N=$(name $K); R=0
    SPICETUBE_GUI=1 HEAD="$N$([ $# -gt 1 ] && echo ", browser $ON of $#")" bash "$0" $K >"$L" 2>&1 || R=$?
    case $R in 0) DONE="$DONE${DONE:+, }$N" ;; 3) LEFT="$LEFT${LEFT:+, }$N" ;; *) ui say "Spicetube couldn't be added to $N" "Check your internet connection and open this app again.

$(grep "^curl:" "$L" | tail -n 1)" OK || true; exit 0 ;; esac
  done
  [ -n "$DONE" ] && ui say "Spicetube is ready" "Added to: $DONE.${LEFT:+
Skipped: $LEFT. Open this app again to add it.}

Click the flame button in the bottom left of YouTube Music to open it." OK || { [ -n "$DONE" ] || ui say "Nothing was added" "Open this app again when you want to go on." OK; } || true
}
# Puts Spicetube into the folder where the Userscripts app keeps its scripts. macOS may ask whether Terminal may access data from other apps.
scripts() { echo "$HOME/Library/Containers/com.userscripts.macos.Userscripts-Extension/Data/Documents/scripts"; }
put() {
  local D K; D=$(scripts)
  get -sS "${SPICETUBE_SCRIPT:-https://spicetube.in/spicetube.user.js}" -o "$1/s.js" && grep -q "^// @name  *Spicetube" "$1/s.js" || return 1
  for K in $(seq 20); do if [ -d "${D%/scripts}" ]; then break; fi; sleep 1; done
  [ -d "${D%/scripts}" ] && mkdir -p "$D" 2>/dev/null && cp "$1/s.js" "$D/Spicetube.user.js" 2>/dev/null
}
# Safari and Firefox run Spicetube as a script, inside a free add-on. They only accept that from the person using them, so this opens each place and waits.
script() {
  local N SITE=https://spicetube.in K; N=$(name "$1")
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
    step "2 of 3. In the menu at the top of the screen, choose Safari > Settings, then Extensions, and tick Userscripts."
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
  if [ "$1" = gui ]; then gui; exit 0; fi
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
  local LAST BEFORE; LAST=$(cat "$H/browser" 2>/dev/null || true); BEFORE=$LAST; if [ -f "$H/firefox" ]; then BEFORE=firefox; fi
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
    NEW=$(get -sS -m 20 https://spicetube.in/spicetube.meta.js 2>/dev/null | sed -n 's/.*@version  *//p')
    [ "$(printf '%s\n' "$NEW" "$HAVE" | sort -V | tail -1)" = "$HAVE" ] && SHARED=1
  fi
  if [ -n "$SHARED" ]; then echo "Spicetube $HAVE is already on this Mac, so there's nothing to download."
  else
  echo "Downloading Spicetube…"
  if [ -n "$SPICETUBE_GUI" ]; then ui busy "${HEAD:-$N}" "Downloading Spicetube…" >/dev/null & L=$!; trap "pkill -P $L; rm -rf '$T'" EXIT; fi
  # From the website first: some networks take over a minute to reach GitHub's download servers
  get --progress-bar "${SPICETUBE_ZIP:-https://spicetube.in/Spicetube-Mac.zip}" -o "$T/s.zip" || get --connect-timeout 90 --speed-time 90 --progress-bar https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Mac.zip -o "$T/s.zip"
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
  if [ -n "$L" ]; then pkill -P $L || true; trap "rm -rf '$T'" EXIT; fi
  [ -d "$HOME/Applications/Spicetube.app" ] && echo "You no longer need the Spicetube app in the Applications folder inside your home folder. You can move it to the Trash."
  if [ -z "$SHARED" ] && [ "$B" != safari ] && [ -d /Applications/Userscripts.app ] && [ -f "$(scripts)/Spicetube.user.js" ] && put "$T"; then echo "Spicetube in Safari is updated too. There, click </> on YouTube Music once, then reload the page."; fi
  case "$B" in firefox|safari) script "$B" "$BEFORE" "$T"; echo "$B" > "$H/browser"; if [ "$B" = firefox ]; then touch "$H/firefox"; fi; exit ;; esac
  echo "$B" > "$H/browser"
  if added; then echo "Spicetube is $([ -n "$SHARED" ] && echo "already in $N and up to date" || echo updated). Opening YouTube Music…"
  else
    # A browser only accepts an extension from outside its store from the person using it, so these two steps can't be done here
    osascript -e "tell application \"$N\"" -e activate -e "if (count windows) = 0 then make new window" -e 'tell window 1 to make new tab with properties {URL:"chrome://extensions/"}' -e 'end tell' >/dev/null 2>&1 || K="Open $N and type this in its address bar: chrome://extensions"
    case "$K" in Open*) echo "$K" ;; *) K= ;; esac
    if [ -n "$SPICETUBE_GUI" ]; then # one thing at a time, so the Finder window doesn't cover the switch
      ask "${K:+$K

}Step 1 of 2: turn on Developer mode. It's a switch $(corner) of the Extensions page." Next added || exit 3
      L="Step 2 of 2: drag the folder called \"extension\" from the Finder window onto the Extensions page, and let go.

This window closes by itself a few seconds later."
      until added; do
        open -R "$H/extension"; ask "$L" "I did that" added || exit 3
        for K in $(seq 12); do if added; then break; fi; sleep 1; done
        L="$N doesn't have it yet. Check that Developer mode is on, $(corner). Then drag the folder called \"extension\" onto the Extensions page again."
      done
    else
      sleep 1; open -R "$H/extension"
      echo; echo "Two steps left, in $N:"
      echo "  1. Turn on Developer mode, $(corner) of the Extensions page."
      echo "  2. Drag the folder called \"extension\" from the Finder window onto that page."
      echo; echo "Waiting for Spicetube to be added… (Ctrl+C to stop)"
    fi
    for K in $(seq 600); do if added; then break; fi; sleep 1; done
    added || { echo "Not added yet. Run the same command again to go on."; exit 1; }
    echo "Spicetube is added. Opening YouTube Music…"
  fi
  [ -n "$SPICETUBE_NO_OPEN" ] || open -a "$N" "$URL"
}
main "$@"
