# Adds Spicetube to the browser you already use on Windows, and sets up the Phone Sync helper. No administrator rights needed. Run it again to update.
#   irm https://spicetube-website.vercel.app/install.ps1 | iex
# In a browser of your choice (chrome, edge, brave, vivaldi, opera or firefox):  $env:SPICETUBE_BROWSER='edge'; irm … | iex
# To remove it: Settings > Apps > Spicetube > Uninstall
& {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads very slow
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $app = "$env:LOCALAPPDATA\Spicetube"; $folder = "$app\extension"; $music = 'https://music.youtube.com/'
  $temp = Join-Path ([IO.Path]::GetTempPath()) ("spicetube-" + [guid]::NewGuid())
  try {
    # name, program, and the folder with its settings
    $browsers = [ordered]@{
      chrome = 'Chrome', 'Google\Chrome\Application\chrome.exe', "$env:LOCALAPPDATA\Google\Chrome\User Data"; edge = 'Edge', 'Microsoft\Edge\Application\msedge.exe', "$env:LOCALAPPDATA\Microsoft\Edge\User Data"
      brave = 'Brave', 'BraveSoftware\Brave-Browser\Application\brave.exe', "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data"; vivaldi = 'Vivaldi', 'Vivaldi\Application\vivaldi.exe', "$env:LOCALAPPDATA\Vivaldi\User Data"
      opera = 'Opera', 'Programs\Opera\opera.exe', "$env:APPDATA\Opera Software\Opera Stable"
      firefox = 'Firefox', 'Mozilla Firefox\firefox.exe', '' }
    $find = { param($b) if ($b -and $browsers.Contains($b)) { $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA | Where-Object { $_ } | ForEach-Object { "$_\$($browsers[$b][1])" } | Where-Object { Test-Path $_ } | Select-Object -First 1 } }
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
      $step = { param($url, $text) Write-Host "`n$text"; if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $url; $null = Read-Host "Press Enter when that's done" } }
      if ($last -eq 'firefox') { Write-Host 'Spicetube updates itself in Firefox.' }
      else {
        & $step 'https://addons.mozilla.org/firefox/addon/violentmonkey/' '1 of 2. In Firefox, press "Add to Firefox". Violentmonkey is a free add-on that runs scripts on websites.'
        & $step 'https://spicetube-website.vercel.app/spicetube.user.js' '2 of 2. Press Install on the page that opens.'
        Write-Host "`nDone. A flame button in the bottom left of YouTube Music opens Spicetube."
      }
      if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $music }
      return
    }
    # The browser lists the folders of added extensions in its settings
    $path = '"path":"' + $folder.Replace('\', '\\') + '"'
    $added = { [bool](Get-ChildItem $data -Depth 1 -File -Filter '*Preferences' -ErrorAction SilentlyContinue | Where-Object { Select-String -LiteralPath $_.FullName -SimpleMatch $path -Quiet -ErrorAction SilentlyContinue }) }
    if (& $added) { Write-Host "Spicetube is $(if ($shared) { "already in $name and up to date" } else { 'updated' }). Opening YouTube Music..." }
    else {
      $extensions = if ($browser -eq 'edge') { 'edge://extensions' } else { 'chrome://extensions' }
      try {
        if ($browser -eq 'edge') { throw 'its switch is in a menu that a script can not find for sure' }
        Write-Host "`nNow it turns on Developer mode in $name and adds the Spicetube folder, as you would by hand. Please don't touch the mouse or keyboard for a few seconds."
        Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms
        $win = Add-Type -PassThru -Namespace Spicetube -Name Win -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr window, int message, IntPtr w, string l);'
        $root = [Windows.Automation.AutomationElement]::RootElement
        $get = { param($in, $property, $value, $seconds = 10)
          for ($i = 0; $i -lt $seconds * 4; $i++) {
            $e = $in.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::$property), $value)); if ($e) { return $e }; Start-Sleep -Milliseconds 250 }
          throw "$value not found" }
        Start-Process $exe '--no-first-run --new-window about:blank'
        $process = [IO.Path]::GetFileNameWithoutExtension($exe)
        $front = { try { [Windows.Automation.AutomationElement]::FocusedElement.Current.ProcessId } catch { 0 } }
        $ready = { (Get-Process -Id (& $front) -ErrorAction SilentlyContinue).ProcessName -eq $process }
        for ($i = 0; $i -lt 40 -and -not (& $ready); $i++) { Start-Sleep -Milliseconds 500 }
        Start-Sleep 2; if (-not (& $ready)) { throw "$name isn't in front" }
        [Windows.Forms.SendKeys]::SendWait('^l'); [Windows.Forms.SendKeys]::SendWait("$extensions{ENTER}"); Start-Sleep 2
        $id = & $front
        $window = $root.FindAll('Children', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ProcessIdProperty), $id)) | Select-Object -First 1
        $switch = & $get $window AutomationIdProperty devMode 15
        $toggle = $switch.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
        if ($toggle.Current.ToggleState -ne 'On') { $toggle.Toggle(); Start-Sleep 1 }
        (& $get $window AutomationIdProperty loadUnpacked).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
        $dialog = & $get $window ClassNameProperty '#32770'
        $null = $win::SendMessage((& $get $dialog AutomationIdProperty '1152').Current.NativeWindowHandle, 0xC, 0, $folder) # WM_SETTEXT
        $null = $win::SendMessage((& $get $dialog AutomationIdProperty '1').Current.NativeWindowHandle, 0xF5, 0, $null) # BM_CLICK
        for ($i = 0; $i -lt 30 -and -not (& $added); $i++) { Start-Sleep 1 }
        if (-not (& $added)) { throw 'no answer' }
      } catch {
        if ($env:SPICETUBE_TEST) { Write-Host "Not automatic: $($_.Exception.Message)" }
        explorer.exe "/select,$folder"
        Write-Host "`nTwo steps left:`n  1. In $name, type $extensions in the address bar and turn on Developer mode, $(if ($browser -eq 'edge') { 'in the menu on the left' } else { 'in the top right corner' }).`n  2. Drag the folder called `"extension`" from the window that just opened onto that page.`n`nWaiting for Spicetube to be added... (Ctrl+C to stop)"
        for ($i = 0; $i -lt $(if ($env:SPICETUBE_TEST) { 5 } else { 600 }) -and -not (& $added); $i++) { Start-Sleep 1 }
        if (-not (& $added)) { throw 'Run the same command again to go on.' }
      }
      Write-Host 'Spicetube is added. Opening YouTube Music...'
    }
    if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $exe $music }
  } catch { Write-Host "Spicetube isn't installed yet. $($_.Exception.Message)" -ForegroundColor Red }
  finally { if (Test-Path $temp) { Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue } }
}
