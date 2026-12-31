# Adds Spicetube to the browser you already use on Windows, and sets up the Phone Sync helper. No administrator rights needed. Run it again to update.
#   irm https://spicetube-website.vercel.app/install.ps1 | iex
# In a browser of your choice (chrome, edge, brave, vivaldi, opera or firefox):  $env:SPICETUBE_BROWSER='edge'; irm … | iex
# With windows instead of text and a checklist of browsers, for the Download button (Install-Spicetube.cmd): $env:SPICETUBE_GUI=1
# To remove it: Settings > Apps > Spicetube > Uninstall
& {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads very slow
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $app = "$env:LOCALAPPDATA\Spicetube"; $folder = "$app\extension"; $music = 'https://music.youtube.com/'
  # name, program, and the folder with its settings
  $browsers = [ordered]@{
    chrome = 'Chrome', 'Google\Chrome\Application\chrome.exe', "$env:LOCALAPPDATA\Google\Chrome\User Data"; edge = 'Edge', 'Microsoft\Edge\Application\msedge.exe', "$env:LOCALAPPDATA\Microsoft\Edge\User Data"
    brave = 'Brave', 'BraveSoftware\Brave-Browser\Application\brave.exe', "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data"; vivaldi = 'Vivaldi', 'Vivaldi\Application\vivaldi.exe', "$env:LOCALAPPDATA\Vivaldi\User Data"
    opera = 'Opera', ('Programs\Opera\opera.exe', 'Opera\opera.exe'), "$env:APPDATA\Opera Software\Opera Stable"
    firefox = 'Firefox', 'Mozilla Firefox\firefox.exe', '' }
  $find = { param($b) if ($b -and $browsers.Contains($b)) { $(foreach ($d in $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA) { if ($d) { foreach ($p in $browsers[$b][1]) { "$d\$p" } } }) | Where-Object { Test-Path $_ } | Select-Object -First 1 } }
  # The browser lists the folders of added extensions in its settings
  $path = '"path":"' + $folder.Replace('\', '\\') + '"'
  $has = { param($data) [bool](Get-ChildItem $data -Depth 1 -File -Filter '*Preferences' -ErrorAction SilentlyContinue | Where-Object { Select-String -LiteralPath $_.FullName -SimpleMatch $path -Quiet -ErrorAction SilentlyContinue }) }
  $gui = [bool]$env:SPICETUBE_GUI; $at = ''; $result = @{ done = @(); left = @(); error = '' }
  # One small window that stays on top of the browser. Gives the ticked names of $items (name, what to do, ticked). The other button, or closing it, is 'skipped'. With $until, it closes by itself once that is true.
  $show = { param($title, $text, $ok, $no, $items, $until, [switch]$corner)
    $f = New-Object Windows.Forms.Form -Property @{ Text = 'Install Spicetube'; TopMost = $true; FormBorderStyle = 'FixedDialog'; MaximizeBox = $false; MinimizeBox = $false; AutoSize = $true; AutoSizeMode = 'GrowAndShrink'; StartPosition = 'CenterScreen'; BackColor = 'White'; ForeColor = 'Black'; Font = New-Object Drawing.Font 'Segoe UI', ([single]10) }
    $flow = New-Object Windows.Forms.FlowLayoutPanel -Property @{ FlowDirection = 'TopDown'; WrapContents = $false; AutoSize = $true; AutoSizeMode = 'GrowAndShrink'; Padding = '16,14,16,12' }; $f.Controls.Add($flow)
    $label = { param($t, $size, $style, $color, $margin) $flow.Controls.Add((New-Object Windows.Forms.Label -Property @{ Text = $t; AutoSize = $true; MaximumSize = '400,0'; Font = (New-Object Drawing.Font 'Segoe UI', ([single]$size), ([Drawing.FontStyle]$style)); ForeColor = $color; Margin = $margin; UseMnemonic = $false })) }
    & $label $title 14 'Bold' 'Black' '0,0,0,8'; & $label $text 10 'Regular' 'Black' '0,0,0,12'
    $boxes = @(foreach ($i in $items) { $b = New-Object Windows.Forms.CheckBox -Property @{ Text = $i[0]; Checked = $i[2]; AutoSize = $true; Margin = '3,0,0,0' }; $flow.Controls.Add($b); & $label $i[1] 9 'Regular' 'DimGray' '20,0,0,10'; $b })
    $row = New-Object Windows.Forms.FlowLayoutPanel -Property @{ AutoSize = $true; AutoSizeMode = 'GrowAndShrink'; Margin = '0,4,0,0' }; $flow.Controls.Add($row)
    foreach ($b in @($ok, 'OK'), @($no, 'Cancel')) { if ($b[0]) { $n = New-Object Windows.Forms.Button -Property @{ Text = $b[0]; DialogResult = $b[1]; AutoSize = $true; MinimumSize = '90,30'; Margin = '0,0,8,0' }; $row.Controls.Add($n); if ($b[1] -eq 'OK') { $f.AcceptButton = $n } else { $f.CancelButton = $n } } }
    if ($corner) { $f.Add_Load({ $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $f.Location = New-Object Drawing.Point ($a.Left + 24), ($a.Bottom - $f.Height - 24) }) } # bottom left: the switch is at the top right
    $f.Add_Shown({ $f.Activate() })
    $timer = New-Object Windows.Forms.Timer -Property @{ Interval = 1500 }; if ($until) { $timer.Add_Tick({ if (& $until) { $timer.Stop(); $f.DialogResult = 'OK' } }); $timer.Start() }
    $answer = $f.ShowDialog(); $timer.Dispose(); $names = @($boxes | Where-Object { $_.Checked } | ForEach-Object { $_.Text }); $f.Dispose()
    if ($answer -ne 'OK') { throw 'skipped' }
    $names }
  $install = {
  $temp = Join-Path ([IO.Path]::GetTempPath()) ("spicetube-" + [guid]::NewGuid())
  try {
    # The browser asked for, else the one from last time (Firefox has its own command), else the first one there is
    $last = if (Test-Path "$app\browser") { "$(Get-Content "$app\browser" -TotalCount 1)".Trim() }
    $browser = @($env:SPICETUBE_BROWSER, $(if ($last -ne 'firefox') { $last })) + @($browsers.Keys) | Where-Object { & $find $_ } | Select-Object -First 1
    if (-not $browser) { throw "Spicetube needs Chrome, Edge, Brave, Vivaldi, Opera or Firefox. Install one of them and run this again." }
    $exe = & $find $browser; $name, $null, $data = $browsers[$browser]
    if ($env:SPICETUBE_BROWSER -and $env:SPICETUBE_BROWSER -ne $browser) { Write-Host "$env:SPICETUBE_BROWSER can't be used for Spicetube on this computer, so it will use $name." } else { Write-Host "Spicetube will use $name." }
    New-Item -ItemType Directory $temp | Out-Null
    # All browsers share one folder and one phone helper. If another browser already brought the newest ones, there is nothing to download.
    $version = { if (Test-Path "$folder\manifest.json") { (Get-Content -Raw "$folder\manifest.json" | ConvertFrom-Json).version } }
    $have = & $version; $shared = $false
    if ($have -and (Get-Process SpicetubeConnect -ErrorAction SilentlyContinue)) {
      $new = try { if ("$((Invoke-WebRequest -UseBasicParsing -TimeoutSec 20 'https://spicetube-website.vercel.app/spicetube.meta.js').Content)" -match '@version\s+([\d.]+)') { $Matches[1] } } catch { }
      $shared = -not $new -or [version]$have -ge [version]$new
    }
    if ($shared) { Write-Host "Spicetube $have is already on this computer, so there's nothing to download." }
    else {
      Write-Host 'Downloading Spicetube...'
      if ($env:SPICETUBE_ZIP) { Copy-Item $env:SPICETUBE_ZIP "$temp\s.zip" }
      else { Invoke-WebRequest -UseBasicParsing 'https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Windows.zip' -OutFile "$temp\s.zip" }
      Expand-Archive "$temp\s.zip" "$temp\new"
      if (-not (Test-Path "$temp\new\extension\manifest.json")) { throw 'The download is incomplete. Try again.' }
      if (Get-Process SpicetubeConnect -ErrorAction SilentlyContinue) { Stop-Process -Name SpicetubeConnect -Force; Start-Sleep 3 }
      New-Item -ItemType Directory -Force $app | Out-Null
      if (Test-Path $folder) { Remove-Item -Recurse -Force $folder }
      Move-Item "$temp\new\extension" $folder # for Firefox too, so that adding another browser later is only the last steps
      $env:SPICETUBE_QUIET = '1'
      $setup = Start-Process "$temp\new\SpicetubeConnect.exe" -PassThru
      $null = $setup.Handle; $setup.WaitForExit() # not -Wait, which also waits for the helper it starts. Without Handle there is no ExitCode.
      Remove-Item Env:SPICETUBE_QUIET
      if ($setup.ExitCode) { Write-Host "Windows or your antivirus blocked the Phone Sync helper. Everything else works without it." -ForegroundColor Yellow } else { Write-Host 'Phone Sync is ready.' }
    }
    Set-Content "$app\browser" $browser -Encoding ascii
    # Older versions opened as a program of their own
    Remove-Item "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Spicetube.lnk" -ErrorAction SilentlyContinue

    # Firefox runs Spicetube as a script, inside a free add-on. It only accepts both from the person using it.
    if ($browser -eq 'firefox') {
      $step = { param($url, $text) Write-Host "`n$text"; if ($gui) { if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $url }; $null = & $show "$name$at" $text 'Next' 'Skip' -corner } elseif (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $url; $null = Read-Host "Press Enter when that's done" } }
      if ($last -eq 'firefox' -or (Test-Path "$app\firefox")) { Write-Host 'Spicetube updates itself in Firefox.' }
      else {
        & $step 'https://addons.mozilla.org/firefox/addon/violentmonkey/' '1 of 2. In Firefox, press "Add to Firefox". Violentmonkey is a free add-on that runs scripts on websites.'
        & $step 'https://spicetube-website.vercel.app/spicetube.user.js' '2 of 2. Press Install on the page that opens.'
        Write-Host "`nDone. A flame button in the bottom left of YouTube Music opens Spicetube."
      }
      Set-Content "$app\firefox" 1 -Encoding ascii
      if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $music }
      $result.done += $name; return
    }
    $added = { & $has $data }
    if (& $added) { Write-Host "Spicetube is $(if ($shared) { "already in $name and up to date" } else { 'updated' }). Opening YouTube Music..." }
    else {
      $extensions = if ($browser -eq 'edge') { 'edge://extensions' } else { 'chrome://extensions' }
      try {
        if ($browser -eq 'edge') { throw 'its switch is in a menu that a script can not find for sure' }
        if ($gui) { $null = & $show "$name$at" "Spicetube now turns on Developer mode and adds its folder for you.`n`nPlease don't touch the mouse or keyboard until YouTube Music opens. It takes about 20 seconds." 'Start' 'Skip' }
        Write-Host "`nNow it turns on Developer mode in $name and adds the Spicetube folder, as you would by hand. Please don't touch the mouse or keyboard for a few seconds."
        Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms
        $win = Add-Type -PassThru -Namespace Spicetube -Name Win -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr window, int message, IntPtr w, string l);'
        $root = [Windows.Automation.AutomationElement]::RootElement
        $get = { param($in, $property, $value, $seconds = 10)
          for ($i = 0; $i -lt $seconds * 4; $i++) {
            $e = $in.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::$property), $value)); if ($e) { return $e }; Start-Sleep -Milliseconds 250 }
          throw "$value not found" }
        # Brave wraps its switch and buttons, so the part that can be pressed may be inside the one with the name
        $inside = { param($e, $property) $x = $e.FindFirst('Subtree', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::$property), $true)); if (-not $x) { throw "$($e.Current.AutomationId) can't be pressed" }; $x }
        Start-Process $exe '--no-first-run --new-window about:blank'
        $process = [IO.Path]::GetFileNameWithoutExtension($exe)
        $front = { try { [Windows.Automation.AutomationElement]::FocusedElement.Current.ProcessId } catch { 0 } }
        $ready = { (Get-Process -Id (& $front) -ErrorAction SilentlyContinue).ProcessName -eq $process }
        for ($i = 0; $i -lt 40 -and -not (& $ready); $i++) { Start-Sleep -Milliseconds 500 }
        Start-Sleep 2; if (-not (& $ready)) { throw "$name isn't in front" }
        [Windows.Forms.SendKeys]::SendWait('^l'); [Windows.Forms.SendKeys]::SendWait("$extensions{ENTER}"); Start-Sleep 2
        $id = & $front
        $window = $root.FindAll('Children', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ProcessIdProperty), $id)) | Select-Object -First 1
        $switch = & $inside (& $get $window AutomationIdProperty devMode 15) IsTogglePatternAvailableProperty
        $toggle = $switch.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
        if ($toggle.Current.ToggleState -ne 'On') { $toggle.Toggle(); Start-Sleep 1 }
        (& $inside (& $get $window AutomationIdProperty loadUnpacked) IsInvokePatternAvailableProperty).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
        $dialog = & $get $window ClassNameProperty '#32770'
        $null = $win::SendMessage((& $get $dialog AutomationIdProperty '1152').Current.NativeWindowHandle, 0xC, 0, $folder) # WM_SETTEXT
        $null = $win::SendMessage((& $get $dialog AutomationIdProperty '1').Current.NativeWindowHandle, 0xF5, 0, $null) # BM_CLICK
        for ($i = 0; $i -lt 30 -and -not (& $added); $i++) { Start-Sleep 1 }
        if (-not (& $added)) { throw 'no answer' }
      } catch {
        if ($_.Exception.Message -eq 'skipped') { throw }
        if ($env:SPICETUBE_TEST) { Write-Host "Not automatic: $($_.Exception.Message)"; Add-Content "$env:TEMP\spicetube-test.txt" "$name not automatic: $($_.Exception.Message)" }
        $corner = if ($browser -eq 'edge') { 'in the menu on the left' } else { 'in the top right corner' }
        if ($gui) { # one thing at a time, so the folder doesn't cover the switch
          Start-Process $exe
          $null = & $show "$name$at" "Step 1 of 2: in $name, type $extensions in the address bar and press Enter. Then turn on Developer mode, $corner." 'Next' 'Skip' $null $added -corner
          $text = "Step 2 of 2: drag the folder called `"extension`" from the window that just opened onto the Extensions page, and let go.`n`nThis window closes by itself a few seconds later."
          while (-not (& $added)) {
            explorer.exe "/select,$folder"; $null = & $show "$name$at" $text 'I did that' 'Skip' $null $added -corner
            for ($i = 0; $i -lt 12 -and -not (& $added); $i++) { Start-Sleep 1 }
            $text = "$name doesn't have it yet. Check that Developer mode is on, $corner. Then drag the folder called `"extension`" onto the Extensions page again."
          }
        } else {
        explorer.exe "/select,$folder"
        Write-Host "`nTwo steps left:`n  1. In $name, type $extensions in the address bar and turn on Developer mode, $corner.`n  2. Drag the folder called `"extension`" from the window that just opened onto that page.`n`nWaiting for Spicetube to be added... (Ctrl+C to stop)"
        for ($i = 0; $i -lt $(if ($env:SPICETUBE_TEST) { 5 } else { 600 }) -and -not (& $added); $i++) { Start-Sleep 1 }
        if (-not (& $added)) { throw 'Run the same command again to go on.' }
        }
      }
      Write-Host 'Spicetube is added. Opening YouTube Music...'
    }
    if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $music }
    $result.done += $name
  } catch { if ($_.Exception.Message -eq 'skipped') { $result.left += $name; return }; $result.error = $_.Exception.Message; Write-Host "Spicetube isn't installed yet. $($_.Exception.Message)" -ForegroundColor Red }
  finally { if (Test-Path $temp) { Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue } }
  }
  if (-not $gui) { & $install; return }
  # The checklist, then each ticked browser in turn
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing; [Windows.Forms.Application]::EnableVisualStyles()
  try {
    $on = $true
    $items = @(foreach ($b in 'chrome', 'brave', 'opera', 'vivaldi', 'firefox', 'edge') { if (& $find $b) {
      $note = if ($b -eq 'firefox') { 'You add the free Violentmonkey add-on and press Install.' } elseif (& $has $browsers[$b][2]) { 'Already added. This updates it.' } elseif ($b -eq 'edge') { 'You turn on Developer mode and drag in one folder.' } else { 'Adds itself. If it can''t, you turn on Developer mode and drag in one folder.' }
      , @($browsers[$b][0], $note, $on); $on = $false } })
    if (-not $items) { $null = & $show 'No browser found' 'Spicetube needs Chrome, Edge, Brave, Vivaldi, Opera or Firefox. Install one of them and open this file again.' 'OK'; return }
    do { $picked = @(& $show 'Where do you want Spicetube?' 'Tick every browser you use for YouTube Music. If there is something for you to do, a small window shows you each step.' 'Install' 'Cancel' $items) } until ($picked)
    $number = 0
    foreach ($p in $picked) {
      $number++; $at = if ($picked.Count -gt 1) { ", browser $number of $($picked.Count)" }
      $env:SPICETUBE_BROWSER = "$($browsers.Keys | Where-Object { $browsers[$_][0] -eq $p })"
      & $install
      if ($result.error) { $null = & $show "Spicetube couldn't be added to $p" "Check your internet connection and open this file again.`n`n$($result.error)" 'OK'; return }
    }
    if ($result.done) { $null = & $show 'Spicetube is ready' "Added to: $($result.done -join ', ').$(if ($result.left) { "`nSkipped: $($result.left -join ', '). Open this file again to add it." })`n`nClick the flame button in the bottom left of YouTube Music to open it." 'OK' }
    else { $null = & $show 'Nothing was added' 'Open this file again when you want to go on.' 'OK' }
  } catch { if ($_.Exception.Message -ne 'skipped') { throw } }
}
