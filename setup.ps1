param(
    [switch]$Yes,
    [switch]$AcceptTerms,
    [switch]$NoPhone,
    [string]$Serial,
    [switch]$NoAutostart,
    [switch]$NoStart,
    [string]$Version,
    [switch]$DryRun,
    [switch]$AllowAdministrator
)

$Repo = 'nonameko2342/HanjiDeck-releases'
$ReportsRepo = 'nonameko2342/HanjiDeck-reports'
$Package = 'com.hanjideck.panel'
$SettingsUrl = 'http://127.0.0.1:8775'

function Write-Step([string]$Text) { Write-Host ''; Write-Host "==> $Text" -ForegroundColor Cyan }
function Write-Info([string]$Text) { Write-Host "    $Text" }
function Write-Ok([string]$Text) { Write-Host "    OK  $Text" -ForegroundColor Green }
function Write-Caution([string]$Text) { Write-Host "    !   $Text" -ForegroundColor Yellow }

function Test-Interactive {
    if ($Yes) { return $false }
    try { return [Environment]::UserInteractive -and -not [Console]::IsInputRedirected } catch { return $false }
}

function Read-YesNo([string]$Question, [bool]$Default = $true) {
    $hint = if ($Default) { '[Y/n]' } else { '[y/N]' }
    if (-not (Test-Interactive)) {
        Write-Info "$Question $hint -> $(if ($Default) { 'yes' } else { 'no' }) (default)"
        return $Default
    }
    while ($true) {
        $answer = "$(Read-Host "    $Question $hint")".Trim().ToLowerInvariant()
        if ($answer -eq '') { return $Default }
        if ($answer -eq 'y' -or $answer -eq 'yes') { return $true }
        if ($answer -eq 'n' -or $answer -eq 'no') { return $false }
    }
}

function Get-Korean([string]$Base64) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Base64)) }
function Confirm-Terms {
    $ko = @{
        title = Get-Korean '7IKs7JqpIOyhsOqxtA=='
        l1 = Get-Korean 'SGFuamlEZWNr7J2AIOqwnOyduCDsmqnrj4TroZzrp4wg66y066OM66GcIOyTuCDsiJgg7J6I7Ja07JqULiDsl4XrrLTCt+yYgeyXheyXkCDsk7DqsbDrgpgsIOuzteygnMK367Cw7Y+swrftjJDrp6TtlZjqsbDrgpgs'
        l2 = Get-Korean '7IiY7KCV7ZW07IScIOuLpOuluCDtlITroZzqt7jrnqjsnLzroZwg66eM65Ok6rGw64KYIOyXreyEpOqzhO2VmOugpOuptCDrqLzsoIAg7ZeI65297J2EIOuwm+yVhOyVvCDtlbTsmpQu'
        full = Get-Korean '7KCE66y4'
        ok = Get-Korean '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlag='
        unattended = Get-Korean '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlbTslbwg7ISk7LmY7ZWgIOyImCDsnojslrTsmpQuIOustOyduCDshKTsuZjripQgLUFjY2VwdFRlcm1z66W8IOu2meyXrCDso7zshLjsmpQu'
        ask = Get-Korean '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlZjrgpjsmpQ/'
        declined = Get-Korean '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlZjsp4Ag7JWK7JWEIOyVhOustOqyg+uPhCDrsJvqsbDrgpgg7ISk7LmY7ZWY7KeAIOyViuyVmOyWtOyalC4='
    }
    Write-Step "Terms of use / $($ko.title)"
    Write-Info $ko.l1
    Write-Info $ko.l2
    Write-Info 'HanjiDeck is free for personal use only. Using it for work or business, copying, distributing,'
    Write-Info 'selling, modifying or reverse engineering it needs permission first.'
    Write-Info "Full terms / $($ko.full): https://github.com/$Repo/blob/main/LICENSE"
    if ($AcceptTerms) { Write-Ok "Terms accepted (-AcceptTerms) / $($ko.ok)"; return }
    if (-not (Test-Interactive)) { throw "Setup needs you to accept the terms of use; for an unattended run add -AcceptTerms. / $($ko.unattended)" }
    while ($true) {
        $answer = "$(Read-Host "    Do you accept the terms? / $($ko.ask) [y/N]")".Trim().ToLowerInvariant()
        if ($answer -eq 'y' -or $answer -eq 'yes') { Write-Ok "Terms accepted / $($ko.ok)"; return }
        if ($answer -eq '' -or $answer -eq 'n' -or $answer -eq 'no') { throw "You did not accept the terms of use, so nothing was downloaded or installed. / $($ko.declined)" }
    }
}

function Invoke-Native([string]$File, [string[]]$Arguments) {
    $old = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & $File @Arguments 2>&1 | ForEach-Object { "$_" }
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $old }
    [pscustomobject]@{ Code = $code; Output = @($output) }
}

function Get-Download([string]$Url, [string]$Path) {
    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $Path -Headers @{ 'User-Agent' = 'hanjideck-setup' }
}

function Get-LatestVersion {
    try {
        $release = Invoke-RestMethod -UseBasicParsing -Uri "https://api.github.com/repos/$Repo/releases/latest" `
            -Headers @{ 'User-Agent' = 'hanjideck-setup'; 'Accept' = 'application/vnd.github+json' } -TimeoutSec 30
        if ($release.tag_name) { return [string]$release.tag_name }
    } catch { }
    $request = [System.Net.HttpWebRequest]::Create("https://github.com/$Repo/releases/latest")
    $request.AllowAutoRedirect = $false
    $request.Method = 'HEAD'
    $request.UserAgent = 'hanjideck-setup'
    $response = $request.GetResponse()
    try { $location = [string]$response.Headers['Location'] } finally { $response.Close() }
    if ($location -match '/tag/([^/?#]+)$') { return $Matches[1] }
    throw 'Could not find the latest release on GitHub. Check the internet connection, or pass -Version (for example -Version 0.9.8).'
}

function Assert-Checksum([string]$File, [string]$SumsFile) {
    $name = Split-Path $File -Leaf
    $pattern = '^[0-9a-fA-F]{64}\s+\*?' + [regex]::Escape($name) + '\s*$'
    $line = Get-Content -LiteralPath $SumsFile | Where-Object { $_ -match $pattern } | Select-Object -First 1
    if (-not $line) { throw "$name is not listed in the release checksums; the download was not used." }
    $expected = [regex]::Match($line, '^[0-9a-fA-F]{64}').Value
    $actual = (Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash
    if ($actual -ne $expected) {
        throw "$name does not match the release checksum (expected $expected, got $actual). The download was damaged or changed on the way; nothing was installed. Run setup again."
    }
    Write-Ok "$name matches the release checksum"
}

$SignKeyX = 'Tj3O/ZyrAq2YfeQXuIY1e2HTaaxfnHKD4e26McBgNXw='
$SignKeyY = '6+ZinYo/BbYhG3rbd5iMyiqgJTd78k/zF11xBldyuVE='
function Assert-Signature([string]$SumsFile, [string]$SigFile) {
    Add-Type -AssemblyName System.Core
    $ok = $false
    try {
        $head = [byte[]](0x45, 0x43, 0x53, 0x31, 0x20, 0, 0, 0)
        $blob = [byte[]]($head + [Convert]::FromBase64String($SignKeyX) + [Convert]::FromBase64String($SignKeyY))
        $key = [System.Security.Cryptography.CngKey]::Import($blob, [System.Security.Cryptography.CngKeyBlobFormat]::EccPublicBlob)
        $ec = New-Object System.Security.Cryptography.ECDsaCng($key)
        $ec.HashAlgorithm = [System.Security.Cryptography.CngAlgorithm]::Sha256
        $sig = [IO.File]::ReadAllBytes($SigFile)
        $ok = ($sig.Length -eq 64) -and $ec.VerifyData([IO.File]::ReadAllBytes($SumsFile), $sig)
    } catch { $ok = $false }
    if (-not $ok) { throw "$(Split-Path $SumsFile -Leaf) is not signed by the HanjiDeck release key; nothing was installed." }
    Write-Ok "$(Split-Path $SumsFile -Leaf) is signed by the HanjiDeck release key"
}

function Find-Adb {
    $candidates = @()
    $command = Get-Command adb.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { $candidates += $command.Source }
    $candidates += Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
    $winget = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
    if (Test-Path $winget) {
        $candidates += Get-ChildItem $winget -Directory -Filter 'Google.PlatformTools*' -ErrorAction SilentlyContinue |
            ForEach-Object { Join-Path $_.FullName 'platform-tools\adb.exe' }
    }
    $candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}

function Install-Adb([string]$Temp) {
    Write-Info 'adb (Android SDK Platform-Tools) is Google software under the Android SDK terms:'
    Write-Info 'https://developer.android.com/studio/releases/platform-tools'
    $winget = Get-Command winget -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($winget) {
        Write-Info 'Installing it with winget (Google.PlatformTools) ...'
        $result = Invoke-Native $winget.Source @('install', '--id', 'Google.PlatformTools', '--exact', '--source', 'winget',
            '--accept-package-agreements', '--accept-source-agreements')
        $adb = Find-Adb
        if ($adb) { return $adb }
        Write-Caution "winget could not install it (exit code $($result.Code)); using Google's download instead."
    }
    $zip = Join-Path $Temp 'platform-tools.zip'
    Get-Download 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' $zip
    $sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
    New-Item -ItemType Directory -Force $sdk | Out-Null
    Expand-Archive -LiteralPath $zip -DestinationPath $sdk -Force
    Find-Adb
}

function Stop-HanjiDeck {
    $running = @(Get-Process HanjiDeck, DeskAgent -ErrorAction SilentlyContinue)
    foreach ($process in $running) {
        try { $process.Kill(); [void]$process.WaitForExit(10000) } catch { }
    }
    if ($running.Count) { Write-Info "Stopped the running agent ($($running.Count) process(es))" }
}

function Copy-Release([string]$From, [string]$To) {
    for ($attempt = 1; ; $attempt++) {
        try { Copy-Item (Join-Path $From '*') $To -Recurse -Force -ErrorAction Stop; return }
        catch {
            if ($attempt -ge 20) { throw }
            Start-Sleep -Milliseconds 500
        }
    }
}

function Get-PortOwner([int]$Port) {
    try {
        $listener = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction Stop | Select-Object -First 1
        if ($listener) { return (Get-Process -Id $listener.OwningProcess -ErrorAction SilentlyContinue).ProcessName }
    } catch { }
    $null
}

function Get-Devices([string]$Adb) {
    foreach ($line in (Invoke-Native $Adb @('devices')).Output) {
        if ($line -match "^(\S+)`t(.+)$") { [pscustomobject]@{ Serial = $Matches[1]; State = $Matches[2].Trim() } }
    }
}

function Show-PhoneHelp {
    Write-Info 'On the phone (Android 5.0 or later):'
    Write-Info '  1. Settings > About phone: tap "Build number" seven times to turn on Developer options.'
    Write-Info '  2. Settings > System > Developer options: turn on "USB debugging".'
    Write-Info '     Xiaomi / Redmi / POCO: also turn on "Install via USB" and "USB debugging (Security settings)".'
    Write-Info '  3. Connect it with a data cable (some cables only charge) and unlock the screen.'
    Write-Info '  4. Answer "Allow USB debugging?" with Allow; tick "Always allow from this computer".'
    Write-Info 'If the phone never shows up, Windows may need its USB driver: Google phones use the Google USB Driver,'
    Write-Info 'other brands have one on their support site (Device Manager shows the phone with a warning sign).'
}

function Select-Phone([string]$Adb, [string[]]$Ignored) {
    [void](Invoke-Native $Adb @('start-server'))
    $wanted = $Serial
    while ($true) {
        if ($wanted -and $Ignored -ccontains $wanted) {
            Write-Caution "$wanted is in HanjiDeck's ignored USB device list. Skipping the phone app."
            return $null
        }
        $devices = @(Get-Devices $Adb)
        $available = @($devices | Where-Object { $Ignored -cnotcontains $_.Serial })
        if ($devices.Count -gt 0 -and $available.Count -eq 0) {
            Write-Caution 'All attached devices are ignored. Skipping the phone app.'
            return $null
        }
        $devices = $available
        if ($wanted) { $devices = @($devices | Where-Object { $_.Serial -eq $wanted }) }
        $ready = @($devices | Where-Object { $_.State -eq 'device' -and ($wanted -or ($_.Serial -notmatch '^emulator-|:|\._tcp')) })
        if ($ready.Count -eq 1) { return $ready[0].Serial }
        if ($ready.Count -gt 1) {
            Write-Caution "Several phones are connected: $(($ready | ForEach-Object Serial) -join ', ')"
            if (-not (Test-Interactive)) { Write-Caution 'Run setup again with -Serial <id> to pick one; skipping the phone app.'; return $null }
            $choice = "$(Read-Host '    Type the serial of the phone to use (empty to skip)')".Trim()
            if (-not $choice) { return $null }
            $wanted = $choice
            continue
        }
        foreach ($device in $devices) {
            if ($device.State -eq 'unauthorized') { Write-Caution "$($device.Serial): waiting for you to allow USB debugging on the phone (unlock it and tap Allow)." }
            elseif ($device.State -eq 'offline') { Write-Caution "$($device.Serial): offline. Unplug it and plug it in again." }
            elseif ($device.State -eq 'device') { Write-Caution "$($device.Serial): an emulator or a wireless connection, not used unless you pass -Serial $($device.Serial)." }
            else { Write-Caution "$($device.Serial): $($device.State)" }
        }
        if (-not $devices.Count) {
            if ($wanted) { Write-Caution "No phone with the serial $wanted is connected." } else { Write-Caution 'No phone is connected over USB yet.' }
            Show-PhoneHelp
        }
        if (-not (Test-Interactive)) { Write-Caution 'Skipping the phone app (no phone ready).'; return $null }
        $answer = "$(Read-Host '    Press Enter to check again, or type S to skip the phone')".Trim().ToLowerInvariant()
        if ($answer -eq 's' -or $answer -eq 'skip') { return $null }
        [void](Invoke-Native $Adb @('reconnect', 'offline'))
    }
}

function Get-UsbInstallPolicy([string]$Agent, [string]$OutputPath) {
    try {
        $probe = Invoke-Native $Agent @('--print-install-dir', '--write-ignored-usb', $OutputPath)
        if ($probe.Code -ne 0) { return $null }
        if (Test-Path -LiteralPath $OutputPath -PathType Leaf) {
            return [pscustomobject]@{ Ignored = @(Get-Content -LiteralPath $OutputPath -Encoding UTF8 -ErrorAction Stop) }
        }
        $config = Join-Path $env:APPDATA 'HanjiDeck\config.json'
        if (Test-Path -LiteralPath $config -ErrorAction Stop) { return $null }
    } catch { return $null }
    [pscustomobject]@{ Ignored = @() }
}

function Install-PhoneApp([string]$Adb, [string]$Apk, [string]$Device) {
    $sdkLevel = 0
    [void][int]::TryParse(("$((Invoke-Native $Adb @('-s', $Device, 'shell', 'getprop', 'ro.build.version.sdk')).Output)").Trim(), [ref]$sdkLevel)
    if ($sdkLevel -gt 0 -and $sdkLevel -lt 21) {
        Write-Caution "This phone runs Android API $sdkLevel; HanjiDeck needs Android 5.0 (API 21) or later. The app was not installed."
        return $false
    }
    Write-Info "Installing $(Split-Path $Apk -Leaf) on $Device (the phone may ask you to confirm) ..."
    $result = Invoke-Native $Adb @('-s', $Device, 'install', '-r', $Apk)
    $text = $result.Output -join ' '
    if ($text -match 'INSTALL_FAILED_UPDATE_INCOMPATIBLE') {
        Write-Caution 'The phone has a HanjiDeck app signed with a different key (for example one you built yourself).'
        Write-Caution 'It was left as it is, with its data. To switch to the release app, uninstall HanjiDeck on the phone'
        Write-Caution '(this deletes its settings) and run setup again.'
        return $false
    }
    if ($text -match 'INSTALL_FAILED_VERSION_DOWNGRADE') { Write-Ok 'The phone already has a newer HanjiDeck app; it was kept.'; return $true }
    if ($text -match 'INSTALL_FAILED_USER_RESTRICTED|INSTALL_FAILED_ABORTED') {
        Write-Caution 'The phone refused the installation. Confirm it on the phone; Xiaomi / Redmi / POCO phones also need'
        Write-Caution '"Install via USB" in Developer options. Then run setup again.'
        return $false
    }
    if ($result.Code -ne 0 -or $text -notmatch 'Success') {
        Write-Caution "The app could not be installed: $text"
        return $false
    }
    Write-Ok 'HanjiDeck app installed on the phone'
    [void](Invoke-Native $Adb @('-s', $Device, 'shell', 'am', 'start', '-n', "$Package/.MainActivity"))
    $true
}

function Install-HanjiDeck {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    Write-Host ''
    Write-Host 'HanjiDeck setup' -ForegroundColor Cyan
    if ($DryRun) { Write-Host 'Dry run: downloads and checks everything, changes nothing.' -ForegroundColor Yellow }

    Confirm-Terms

    Write-Step 'Checking this PC'
    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $rid = switch ($architecture) {
        'AMD64' { 'win-x64' }
        'ARM64' { 'win-arm64' }
        default { throw "HanjiDeck needs 64-bit Windows (this PC reports $architecture)." }
    }
    $build = [Environment]::OSVersion.Version.Build
    if ($rid -eq 'win-arm64' -and $build -lt 22000) { throw 'HanjiDeck needs Windows 11 on ARM.' }
    if ($build -lt 19041) { Write-Caution "HanjiDeck is built for Windows 10 version 2004 (build 19041) or later; this PC has build $build, so some parts may not work." }
    $identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if ($identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -and -not $AllowAdministrator) {
        throw 'Run setup from a normal PowerShell window, not "Run as administrator". HanjiDeck runs as you and needs no administrator rights; as administrator it would start with full rights, or install for the administrator account instead of yours.'
    }
    $scoop = if ($env:SCOOP) { $env:SCOOP } else { Join-Path $HOME 'scoop' }
    if (Test-Path (Join-Path $scoop 'apps\hanjideck')) {
        throw 'HanjiDeck is installed with Scoop. Update it with "scoop update hanjideck". To switch to this setup instead, run "scoop uninstall hanjideck" first (your settings stay) and then setup again; two copies would fight over the same port.'
    }
    $app = Join-Path $env:LOCALAPPDATA 'HanjiDeck\app'
    $exe = Join-Path $app 'HanjiDeck.exe'
    $installed = $null
    if (Test-Path $exe) { $installed = ("$((Get-Item $exe).VersionInfo.ProductVersion)" -split '\+')[0] }
    Write-Ok "Windows build $build, $rid$(if ($installed) { ", HanjiDeck $installed installed" })"
    $smartAppControl = 0
    try { $smartAppControl = [int](Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -ErrorAction Stop).VerifiedAndReputablePolicyState } catch { }
    if ($smartAppControl -eq 1) {
        Write-Caution 'Smart App Control is on. It blocks programs that are neither signed nor known to Microsoft, and'
        Write-Caution 'HanjiDeck.exe is not code-signed yet, so Windows will probably refuse to start it. Setup still installs it.'
        Write-Caution 'Please keep Smart App Control on: on older Windows builds it cannot be turned back on without resetting Windows.'
    } elseif ($smartAppControl -eq 2) {
        Write-Caution 'Smart App Control is in evaluation mode: it blocks nothing yet. If Windows turns it on later, it will block'
        Write-Caution 'HanjiDeck.exe, because the agent is not code-signed yet.'
    }

    Write-Step 'Finding the release'
    $tag = if ($Version) { $Version } else { Get-LatestVersion }
    $ver = $tag.Trim().TrimStart('v')
    if ($ver -notmatch '^\d+\.\d+\.\d+$') { throw "Unexpected version '$tag'." }
    $base = "https://github.com/$Repo/releases/download/v$ver"
    if ($installed -eq $ver) { Write-Ok "HanjiDeck $ver (already installed; it will be reinstalled, settings stay)" }
    elseif ($installed) { Write-Ok "HanjiDeck $ver (updating from $installed; settings stay)" }
    else { Write-Ok "HanjiDeck $ver" }

    $temp = Join-Path ([IO.Path]::GetTempPath()) ('hanjideck-setup-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Force $temp | Out-Null
    try {
        Write-Step "Downloading HanjiDeck $ver"
        $zipName = "HanjiDeck-$ver-$rid.zip"
        $sums = Join-Path $temp "SHA256SUMS-$ver.txt"
        $zip = Join-Path $temp $zipName
        try { Get-Download "$base/SHA256SUMS-$ver.txt" $sums } catch { throw "Release $ver was not found ($base). $($_.Exception.Message)" }
        try { Get-Download "$base/SHA256SUMS-$ver.txt.sig" "$sums.sig" } catch { throw "Release $ver has no signature for its checksums; nothing was installed." }
        Assert-Signature $sums "$sums.sig"
        if ($rid -eq 'win-arm64' -and -not (Select-String -LiteralPath $sums -SimpleMatch $zipName -Quiet)) {
            throw "HanjiDeck $ver has no native Windows ARM64 package. See https://github.com/$Repo/blob/main/manual/02-install.md for available options."
        }
        Write-Info "$zipName (about 65 MB) ..."
        Get-Download "$base/$zipName" $zip
        Assert-Checksum $zip $sums
        Write-Info 'The agent has no Windows code signature yet, so SmartScreen or an antivirus can warn about it; the'
        Write-Info 'checksum above, from the list signed with the HanjiDeck release key, shows this is the published file.'

        $extract = Join-Path $temp 'agent'
        Expand-Archive -LiteralPath $zip -DestinationPath $extract -Force
        Get-ChildItem $extract -Recurse -File | Unblock-File
        if (-not (Test-Path (Join-Path $extract 'HanjiDeck.exe'))) {
            throw "HanjiDeck.exe is missing from the download: an antivirus probably removed it. See https://github.com/$Repo/blob/main/manual/09-troubleshooting.md and restore it from quarantine, or add an exclusion, then run setup again."
        }

        Write-Step 'Checking adb (needed for the USB connection to the phone)'
        $adb = Find-Adb
        if ($adb) { Write-Ok $adb }
        else {
            Write-Caution 'adb is not installed. Without it HanjiDeck still works over Wi-Fi, but cannot reach the phone over USB'
            Write-Caution '(wake it on plug-in, install and update the phone app, fall back to USB when Wi-Fi drops).'
            if ($DryRun) { Write-Info 'Would offer to install it.' }
            elseif (Read-YesNo 'Install adb now?') {
                $adb = Install-Adb $temp
                if ($adb) { Write-Ok "adb installed: $adb" } else { Write-Caution 'adb could not be installed; HanjiDeck will work over Wi-Fi only until it is.' }
            }
        }

        $owner = Get-PortOwner 8775
        if ($owner -and $owner -ne 'HanjiDeck' -and $owner -ne 'DeskAgent') {
            Write-Caution "Port 8775 is used by $owner. HanjiDeck needs this port; close $owner or HanjiDeck will not start."
        }

        if ($DryRun) {
            Write-Step 'Dry run finished'
            Write-Info "Would stop the running agent and install HanjiDeck $ver to $app (settings in $env:APPDATA\HanjiDeck stay)."
            Write-Info 'Would add a HanjiDeck shortcut to the Start Menu.'
            if (-not $NoAutostart) { Write-Info 'Would ask to start HanjiDeck with Windows.' }
            if (-not $NoPhone) { Write-Info 'Would offer to install the app on a phone connected over USB.' }
            Write-Info 'Nothing was changed.'
            return
        }

        Write-Step "Installing to $app"
        Stop-HanjiDeck
        $old = "$app.old"
        Remove-Item $old -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path $app) { Copy-Item $app $old -Recurse -Force }
        try {
            New-Item -ItemType Directory -Force $app | Out-Null
            Copy-Release $extract $app
            $keep = @{}
            Get-ChildItem $extract -Recurse -File | ForEach-Object { $keep[$_.FullName.Substring($extract.Length)] = $true }
            Get-ChildItem $app -Recurse -File | Where-Object { -not $keep[$_.FullName.Substring($app.Length)] } |
                Remove-Item -Force -ErrorAction SilentlyContinue
        } catch {
            if (Test-Path $old) { try { Copy-Item (Join-Path $old '*') $app -Recurse -Force } catch { } }
            throw "Installing failed and the previous version was put back: $($_.Exception.Message). Close HanjiDeck (tray icon > Exit) and run setup again."
        }
        Remove-Item $old -Recurse -Force -ErrorAction SilentlyContinue
        Write-Ok "HanjiDeck $ver installed; settings are in $env:APPDATA\HanjiDeck"

        $programs = [Environment]::GetFolderPath('Programs')
        if ($programs -and (Test-Path $programs)) {
            try {
                $shell = New-Object -ComObject WScript.Shell
                $startLink = $shell.CreateShortcut((Join-Path $programs 'HanjiDeck.lnk'))
                $startLink.TargetPath = $exe
                $startLink.WorkingDirectory = $app
                $startLink.Description = 'HanjiDeck agent'
                $startLink.Save()
                Write-Ok 'Added to the Start Menu (search "HanjiDeck" to start it anytime)'
            } catch {
                Write-Caution "Could not create Start Menu shortcut: $($_.Exception.Message)"
            }
        }

        $startup = [Environment]::GetFolderPath('Startup')
        Remove-Item (Join-Path $startup 'DeskAgent.lnk') -ErrorAction SilentlyContinue
        $shortcut = Join-Path $startup 'HanjiDeck.lnk'
        if ($NoAutostart) {
            if (Test-Path $shortcut) {
                Remove-Item $shortcut -Force
                Write-Info 'Removed the Start-with-Windows shortcut (-NoAutostart).'
            }
        } else {
            Write-Step 'Start with Windows'
            if (Read-YesNo 'Start HanjiDeck when you sign in to Windows?') {
                $shell = New-Object -ComObject WScript.Shell
                $link = $shell.CreateShortcut($shortcut)
                $link.TargetPath = $exe
                $link.WorkingDirectory = $app
                $link.Description = 'HanjiDeck agent'
                $link.Save()
                Write-Ok 'Added to the Startup folder (turn it off in Task Manager > Startup apps)'
            } elseif (Test-Path $shortcut) {
                Remove-Item $shortcut -Force
                Write-Info 'Removed the existing Start-with-Windows shortcut.'
            }
        }

        $phoneDone = $false
        if (-not $NoPhone) {
            Write-Step 'Phone app'
            if (-not $adb) {
                Write-Caution 'Skipped: adb is not installed.'
            } elseif (Read-YesNo 'Install the HanjiDeck app on a phone connected over USB now?') {
                Write-Info 'USB debugging lets an allowed computer control the phone. Allow only your own computers; you can'
                Write-Info 'revoke them under Developer options > "Revoke USB debugging authorisations".'
                $policy = Get-UsbInstallPolicy $exe (Join-Path $temp 'ignored-usb-devices')
                $device = if ($policy) { Select-Phone $adb $policy.Ignored }
                else { Write-Caution 'Phone app skipped: this agent could not read the USB ignore settings.' }
                if ($device) {
                    try {
                        $apk = Join-Path $temp "HanjiDeck-$ver.apk"
                        Get-Download "$base/HanjiDeck-$ver.apk" $apk
                        Assert-Checksum $apk $sums
                        $phoneDone = Install-PhoneApp $adb $apk $device
                    } catch {
                        Write-Caution "Phone app skipped: $($_.Exception.Message)"
                    }
                }
            }
        }

        if ($NoStart) {
            Write-Step 'Done (not started)'
            Write-Info "Start it with $exe"
        } else {
            Write-Step 'Starting HanjiDeck'
            $blocked = $false
            try {
                Start-Process -FilePath $exe -WorkingDirectory $app -ErrorAction Stop
            } catch {
                $why = "$($_.Exception.Message)"
                $says = { param($code) $text = ([ComponentModel.Win32Exception]::new($code).Message).Trim().TrimEnd('.'); $text -and $why.Contains($text) }
                $appControl = & $says 4551
                $groupPolicy = & $says 1260
                if (-not ($appControl -or $groupPolicy)) { throw }
                $blocked = $true
                Write-Caution "Windows did not let HanjiDeck.exe start: $why"
                if ($appControl -and $smartAppControl -eq 1) {
                    Write-Caution 'HanjiDeck is installed, but Smart App Control will not run it until the agent is code-signed.'
                    Write-Caution 'Please keep Smart App Control on.'
                } else {
                    Write-Caution 'HanjiDeck is installed, but a policy on this computer does not allow it to run. On a work or school'
                    Write-Caution 'computer, ask its administrator to allow HanjiDeck.exe.'
                }
            }
            $up = $false
            for ($i = 0; $i -lt 30 -and -not $up -and -not $blocked; $i++) {
                Start-Sleep -Milliseconds 700
                try { Invoke-RestMethod -UseBasicParsing "$SettingsUrl/api/alive" -TimeoutSec 2 | Out-Null; $up = $true } catch { }
            }
            if ($up) {
                Write-Ok 'HanjiDeck is running: open its settings from the tray icon'
                try { Start-Process $exe -WorkingDirectory $app } catch { }
            } elseif ($blocked) {
            } elseif (-not (Test-Path $exe)) {
                Write-Caution "HanjiDeck.exe was removed, probably by an antivirus. See https://github.com/$Repo/blob/main/manual/09-troubleshooting.md"
            } else {
                Write-Caution "The agent did not answer. Its log: $env:LOCALAPPDATA\HanjiDeck\agent.log"
                if ($smartAppControl -eq 1) {
                    Write-Caution 'Smart App Control may have blocked it: see Windows Security > App & browser control, and the warning above.'
                }
            }
        }

        Write-Step 'Good to know'
        if ($phoneDone) { Write-Info 'Keep the phone plugged in: HanjiDeck wakes it and opens the panel.' }
        elseif (-not $NoPhone) {
            Write-Info "Phone app later: plug the phone in and use Settings > Phone connection > Install the phone app, or run setup again."
        }
        Write-Info 'Wi-Fi only: install the app from the release page on the phone, then on the computer open'
        Write-Info 'Settings > Phone connection > Connect without a cable > Pair a phone over Wi-Fi and scan the QR code.'
        Write-Info 'When you turn Wi-Fi on, Windows asks to let HanjiDeck through the firewall: allow Private networks only.'
        Write-Info "Until then HanjiDeck only listens on this computer. Every connection it makes: https://github.com/$Repo/blob/main/manual/11-privacy.md"
        Write-Info 'Updates: HanjiDeck updates itself from Settings. Run setup again any time to repair it.'
        Write-Info "Uninstall: & ([scriptblock]::Create((irm https://raw.githubusercontent.com/$Repo/main/scripts/uninstall.ps1))) [-Purge] [-Apk]"
    } finally {
        Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

try {
    Install-HanjiDeck
    $global:LASTEXITCODE = 0
} catch {
    Write-Host ''
    Write-Host "Setup stopped: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Help: https://github.com/$Repo/blob/main/manual/09-troubleshooting.md  -  issues: https://github.com/$ReportsRepo/issues" -ForegroundColor Red
    if (-not (Test-Interactive)) { throw }
}
