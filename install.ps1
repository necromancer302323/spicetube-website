# Installs Spicetube and Spicetube Connect (Phone Sync) on Windows, for this user only. No administrator rights needed. Run it again to update.
#   irm https://spicetube-website.vercel.app/install.ps1 | iex
# In a browser of your choice (chrome, edge, brave, vivaldi or opera):  $env:SPICETUBE_BROWSER='edge'; irm … | iex
# To remove everything: Settings > Apps > Spicetube > Uninstall
& {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads very slow
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $app = "$env:LOCALAPPDATA\Spicetube"
  $temp = Join-Path ([IO.Path]::GetTempPath()) ("spicetube-" + [guid]::NewGuid())
  try {
    # The same list is in connect/windows/launch_windows.go
    $browsers = [ordered]@{ chrome = 'Google\Chrome\Application\chrome.exe'; edge = 'Microsoft\Edge\Application\msedge.exe'; brave = 'BraveSoftware\Brave-Browser\Application\brave.exe'; vivaldi = 'Vivaldi\Application\vivaldi.exe'; opera = 'Programs\Opera\opera.exe' }
    $has = { param($b) $b -and $browsers.Contains($b) -and ($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA | Where-Object { $_ -and (Test-Path "$_\$($browsers[$b])") }) }
    # The browser asked for, else the one from last time, else the first one there is
    $last = if (Test-Path "$app\browser") { "$(Get-Content "$app\browser" -TotalCount 1)".Trim() }
    $browser = @($env:SPICETUBE_BROWSER, $last) + @($browsers.Keys) | Where-Object { & $has $_ } | Select-Object -First 1
    if (-not $browser) { throw "Spicetube needs Chrome, Edge, Brave, Vivaldi or Opera. Install one of them and run this again. It can't run in Firefox yet." }
    if ($env:SPICETUBE_BROWSER -and $env:SPICETUBE_BROWSER -ne $browser) { Write-Host "$env:SPICETUBE_BROWSER can't be used for Spicetube on this computer, so it will use $browser." } else { Write-Host "Spicetube will use $browser." }
    New-Item -ItemType Directory $temp | Out-Null
    Write-Host 'Downloading Spicetube...'
    if ($env:SPICETUBE_ZIP) { Copy-Item $env:SPICETUBE_ZIP "$temp\s.zip" }
    else { Invoke-WebRequest -UseBasicParsing 'https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Windows.zip' -OutFile "$temp\s.zip" }
    Expand-Archive "$temp\s.zip" "$temp\new"
    if (-not (Test-Path "$temp\new\extension\manifest.json")) { throw 'The download is incomplete. Try again.' }

    # Closes Spicetube if it's open. It runs apart from the usual browser, so other windows stay as they are.
    if (Get-Process SpicetubeConnect -ErrorAction SilentlyContinue) { Write-Host 'Closing Spicetube...'; Stop-Process -Name SpicetubeConnect -Force; Start-Sleep 3 }
    New-Item -ItemType Directory -Force $app | Out-Null
    # Chrome would go on running the old sw.js from the Service Worker cache. Settings are kept elsewhere.
    foreach ($old in @("$app\extension") + @(Get-ChildItem $app -Directory -Filter Profile* | ForEach-Object { "$($_.FullName)\Default\Service Worker" })) { if (Test-Path $old) { Remove-Item -Recurse -Force $old } }
    Move-Item "$temp\new\extension" "$app\extension"
    Set-Content "$app\browser" $browser -Encoding ascii
    Copy-Item "$temp\new\icon.ico" "$app\icon.ico" -Force

    $env:SPICETUBE_QUIET = '1'
    $setup = Start-Process "$temp\new\SpicetubeConnect.exe" -PassThru
    $null = $setup.Handle; $setup.WaitForExit() # not -Wait, which also waits for the helper it starts. Without Handle there is no ExitCode.
    Remove-Item Env:SPICETUBE_QUIET
    $program = "$env:LOCALAPPDATA\Spicetube Connect\SpicetubeConnect.exe"
    if ($setup.ExitCode -ne 0 -or -not (Test-Path $program)) { throw 'Windows or your antivirus blocked the Spicetube program, so it was not installed.' }

    $link = (New-Object -ComObject WScript.Shell).CreateShortcut("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Spicetube.lnk")
    $link.TargetPath = $program; $link.Arguments = 'open'; $link.IconLocation = "$app\icon.ico"; $link.Description = 'YouTube Music with Spicetube'
    $link.Save()
    Write-Host 'Done. Spicetube is in the Start menu. Opening it now...'
    if (-not $env:SPICETUBE_NO_OPEN) { Start-Process $program open }
  } catch { Write-Host "Spicetube was not installed. $($_.Exception.Message)" -ForegroundColor Red }
  finally { if (Test-Path $temp) { Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue } }
}
