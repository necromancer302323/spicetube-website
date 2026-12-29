# Installs Spicetube and Spicetube Connect (Phone Sync) on Windows, for this user only. No administrator rights needed. Run it again to update.
#   irm https://spicetube-website.vercel.app/install.ps1 | iex
# To remove everything: Settings > Apps > Spicetube > Uninstall
& {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads very slow
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $app = "$env:LOCALAPPDATA\Spicetube"
  $temp = Join-Path ([IO.Path]::GetTempPath()) ("spicetube-" + [guid]::NewGuid())
  try {
    $chrome = $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA | Where-Object { $_ -and (Test-Path "$_\Google\Chrome\Application\chrome.exe") }
    if (-not $chrome) { throw 'Spicetube needs Google Chrome. Install it from https://www.google.com/chrome/ and run this again.' }
    New-Item -ItemType Directory $temp | Out-Null
    Write-Host 'Downloading Spicetube...'
    if ($env:SPICETUBE_ZIP) { Copy-Item $env:SPICETUBE_ZIP "$temp\s.zip" }
    else { Invoke-WebRequest -UseBasicParsing 'https://github.com/necromancer302323/spicetube/releases/latest/download/Spicetube-Windows.zip' -OutFile "$temp\s.zip" }
    Expand-Archive "$temp\s.zip" "$temp\new"
    if (-not (Test-Path "$temp\new\extension\manifest.json")) { throw 'The download is incomplete. Try again.' }

    # Closes the Spicetube window if it's open. Its Chrome is a separate one, so other Chrome windows stay as they are.
    if (Get-Process SpicetubeConnect -ErrorAction SilentlyContinue) { Write-Host 'Closing Spicetube...'; Stop-Process -Name SpicetubeConnect -Force; Start-Sleep 3 }
    New-Item -ItemType Directory -Force $app | Out-Null
    # Chrome would go on running the old sw.js from the Service Worker cache. Settings are kept elsewhere.
    foreach ($old in "$app\extension", "$app\Profile\Default\Service Worker") { if (Test-Path $old) { Remove-Item -Recurse -Force $old } }
    Move-Item "$temp\new\extension" "$app\extension"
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
