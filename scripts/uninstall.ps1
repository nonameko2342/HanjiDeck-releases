param([switch]$Purge, [switch]$Apk)

Get-Process HanjiDeck -ErrorAction SilentlyContinue | Stop-Process -Force
Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'HanjiDeck.lnk') -ErrorAction SilentlyContinue
Remove-Item (Join-Path ([Environment]::GetFolderPath('Programs')) 'HanjiDeck.lnk') -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500
Remove-Item (Join-Path $env:LOCALAPPDATA 'HanjiDeck') -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'Agent removed.'

if ($Purge) {
    Remove-Item (Join-Path $env:APPDATA 'HanjiDeck') -Recurse -Force -ErrorAction SilentlyContinue
    $keys = Join-Path $env:USERPROFILE '.hanjideck-keys'
    foreach ($k in 'local-key', 'hook-key', 'wifi-key', 'webhook-key', 'webapp-ca.pfx', 'webapp-cert.pfx') { Remove-Item (Join-Path $keys $k) -Force -ErrorAction SilentlyContinue }
    if ((Test-Path $keys) -and -not (Get-ChildItem $keys -Force)) { Remove-Item $keys -Force }
    Write-Host 'Settings and keys removed.'
}
if ($Apk) {
    $adb = (Get-Command adb -ErrorAction SilentlyContinue).Source
    if ($adb) { & $adb uninstall com.hanjideck.panel } else { Write-Warning 'adb not found; remove the HanjiDeck app on the phone manually.' }
}
