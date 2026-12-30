param([switch]$Purge, [switch]$Apk, [string]$Phone, [switch]$Yes)

$Repo = 'nonameko2342/HanjiDeck-releases'
$Package = 'com.hanjideck.panel'

function Get-Korean([string]$Base64) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Base64)) }
function Ko([string]$Base64) { $text = Get-Korean $Base64; if ($args.Count) { $text -f $args } else { $text } }
function Write-Both([string[]]$Korean, [string[]]$English, [string]$Mark, $Color, $Dim) {
    foreach ($line in $Korean) { if ($Color) { Write-Host "    $Mark$line" -ForegroundColor $Color } else { Write-Host "    $Mark$line" } }
    foreach ($line in $English) { if ($line) { Write-Host "    $(' ' * $Mark.Length)$line" -ForegroundColor $Dim } }
}
function Write-Step([string]$Korean, [string]$English) {
    Write-Host ''
    Write-Host "==> $Korean" -ForegroundColor Cyan
    if ($English) { Write-Host "    $English" -ForegroundColor DarkCyan }
}
function Write-Info([string[]]$Korean, [string[]]$English) { Write-Both $Korean $English '' $null DarkGray }
function Write-Ok([string[]]$Korean, [string[]]$English) { Write-Both $Korean $English 'OK  ' Green DarkGreen }
function Write-Caution([string[]]$Korean, [string[]]$English) { Write-Both $Korean $English '!   ' Yellow DarkYellow }

function Test-Asking {
    if ($Yes -or $Purge -or $Apk -or $Phone) { return $false }
    try { return [Environment]::UserInteractive -and -not [Console]::IsInputRedirected } catch { return $false }
}
function Read-YesNo([string]$Korean, [string]$English, [bool]$Default) {
    $hint = if ($Default) { '[Y/n]' } else { '[y/N]' }
    Write-Host "    $Korean"
    while ($true) {
        $answer = "$(Read-Host "    $English $hint")".Trim().ToLowerInvariant()
        if ($answer -eq '') { return $Default }
        if ($answer -eq 'y' -or $answer -eq 'yes') { return $true }
        if ($answer -eq 'n' -or $answer -eq 'no') { return $false }
    }
}
function Read-PhoneKind {
    Write-Step (Ko '7Ja065akIO2PsOydhCDsk7DshajslrTsmpQ/') 'Which phone did you use?'
    Write-Host "    [1] $(Ko '7JWI65Oc66Gc7J2065OcIO2PsMK37YOc67iU66a/ICjqsKTrn63si5wg65OxKQ==')  Android phone or tablet"
    Write-Host "    [2] $(Ko '7JWE7J207Y+w')  iPhone"
    Write-Host "    [3] $(Ko '65GYIOuLpA==')  Both"
    Write-Host "    $(Ko '67KI7Zi466W8IOyeheugpe2VtCDso7zshLjsmpQuIOq3uOuDpSBFbnRlcuulvCDriITrpbTrqbQgMeydtOyXkOyalC4=')"
    while ($true) {
        switch ("$(Read-Host '    Type the number (Enter alone is 1)')".Trim().ToLowerInvariant()) {
            { $_ -in '', '1', 'android' } { return 'android' }
            { $_ -in '2', 'iphone' } { return 'iphone' }
            { $_ -in '3', 'both' } { return 'both' }
        }
    }
}

function Get-Places {
    [pscustomobject]@{
        Links = @((Join-Path ([Environment]::GetFolderPath('Startup')) 'HanjiDeck.lnk'), (Join-Path ([Environment]::GetFolderPath('Programs')) 'HanjiDeck.lnk'))
        Program = Join-Path $env:LOCALAPPDATA 'HanjiDeck'
        Settings = Join-Path $env:APPDATA 'HanjiDeck'
        Keys = Join-Path $env:USERPROFILE '.hanjideck-keys'
    }
}
function Stop-Agent {
    $running = @(Get-Process HanjiDeck -ErrorAction SilentlyContinue)
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    foreach ($process in $running) { try { [void]$process.WaitForExit(5000) } catch { } }
}

function Invoke-Undo([string]$Exe, [bool]$RemoveApp) {
    if (-not (Test-Path -LiteralPath $Exe)) { return }
    $result = Join-Path ([IO.Path]::GetTempPath()) "hanjideck-undo-$([guid]::NewGuid().ToString('N')).txt"
    try {
        $options = '--print-install-dir --undo-install "{0}"' -f $result
        if ($RemoveApp) { $options += ' --remove-app' }
        $process = Start-Process -FilePath $Exe -ArgumentList $options -WindowStyle Hidden -PassThru
        if (-not $process.WaitForExit(130000)) { try { $process.Kill() } catch { } }
        if (Test-Path -LiteralPath $result) { Get-Content -LiteralPath $result -Encoding UTF8 }
    } catch { } finally { Remove-Item -LiteralPath $result -Force -ErrorAction SilentlyContinue }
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
function Remove-PhoneApp {
    $adb = Find-Adb
    if (-not $adb) { return }
    foreach ($line in @(& $adb devices)) {
        if ("$line" -match '^(\S+)\tdevice$') {
            $serial = $Matches[1]
            if ("$(& $adb -s $serial uninstall $Package)" -match 'Success') { "app`t$serial`tremoved" }
        }
    }
}

function Show-TimeoutStep {
    Write-Info (Ko '7Y+w7JeQ7IScOiDshKTsoJUg4oC6IOuUlOyKpO2UjOugiOydtCDigLog7ZmU66m0IOyekOuPmSDqurzsp5Ag7Iuc6rCE7J2EIOuLpOyLnCDsoJXtlbQg7KO87IS47JqUIChIYW5qaURlY2vsnbQgNey0iOuhnCDrsJTqv5Qg65KA7J2EIOyImCDsnojslrTsmpQpLg==') 'On the phone: Settings > Display > Screen timeout, and choose it again (HanjiDeck may have left it at 5 seconds).'
}

function Show-Undo([string[]]$Lines, [bool]$RemoveApp) {
    $again = $false; $removed = $false; $tell = $false
    foreach ($line in $Lines) {
        $what, $id, $state = "$line" -split "`t", 3
        switch ("$what $(if ($what -in 'phone', 'app') { $state } else { $id })") {
            'claude ok' { Write-Ok (Ko 'Q2xhdWRlIENvZGXsl5Ag64Ko7J2AIOyXsOqysOydtCDsl4bslrTsmpQ=') 'No HanjiDeck connection is left in Claude Code' }
            'claude failed' {
                Write-Caution @(
                    (Ko 'Q2xhdWRlIENvZGUg7Jew6rKw7J2EIOyngOyasOyngCDrqrvtlojslrTsmpQ6IHswfQ==' $state)
                    (Ko '7IKs7Jqp7J6QIO2PtOuNlOydmCAuY2xhdWRlXHNldHRpbmdzLmpzb27sl5DshJwgMTI3LjAuMC4xOjg3NzXrgpggMTI3LjAuMC4xOjg3NzjsnbQg65Ok7Ja0IOyeiOuKlCDtla3rqqnsnYQg7KeA7JuMIOyjvOyEuOyalC4=')
                ) @("The Claude Code connection was not removed: $state", 'In .claude\settings.json of your user folder, delete the entries with 127.0.0.1:8775 or 127.0.0.1:8778.')
            }
            'phone restored' { Write-Ok (Ko '7Y+w7J2YIO2ZlOuptCDshKTsoJXsnYQg7JuQ656Y64yA66GcIOuQmOuPjOuguOyWtOyalCAoezB9KQ==' $id) "The phone's screen settings are as they were ($id)" }
            'phone failed' { $again = $tell = $true; Write-Caution (Ko '7Y+w7J2YIO2ZlOuptCDshKTsoJXsnYQg65CY64+M66as7KeAIOuqu+2WiOyWtOyalCAoezB9KQ==' $id) "The phone's screen settings could not be put back ($id)" }
            'app removed' { $removed = $true; Write-Ok (Ko '7Y+w7J2YIEhhbmppRGVjayDslbHsnYQg7KeA7Jug7Ja07JqUICh7MH0p' $id) "The HanjiDeck app was removed from the phone ($id)" }
            'app failed' { $again = $true; Write-Caution (Ko '7Y+w7J2YIEhhbmppRGVjayDslbHsnYQg7KeA7Jqw7KeAIOuqu+2WiOyWtOyalCAoezB9KS4g7Y+w7JeQ7IScIOyngeygkSDsp4Dsm4wg7KO87IS47JqULg==' $id) "The HanjiDeck app could not be removed ($id). Remove it on the phone." }
            'adb missing' { Write-Caution (Ko 'YWRi66W8IOywvuyngCDrqrvtlbQg7Y+w7JeQ64qUIOyVhOustOqyg+uPhCDtlZjsp4Ag66q77ZaI7Ja07JqU') 'adb was not found, so nothing was done on the phone' }
            default { if ($what -eq 'waiting') { $again = $tell = $true; Write-Caution (Ko '7Jew6rKw65CY7KeAIOyViuydgCDtj7AgezB964yA7J2YIO2ZlOuptCDshKTsoJXsnYAg7JWE7KeBIOq3uOuMgOuhnOyYiOyalA==' $id) "Phones not connected, with screen settings still to put back: $id" } }
        }
    }
    if ($RemoveApp -and -not $removed -and -not ($Lines -match '^app\t')) { $again = $true; Write-Caution (Ko '7Jew6rKw65CcIO2PsOyXkOyEnCBIYW5qaURlY2sg7JWx7J2EIOywvuyngCDrqrvtlojslrTsmpQuIOuCqOyVhCDsnojsnLzrqbQg7Y+w7JeQ7IScIOyngeygkSDsp4Dsm4wg7KO87IS47JqULg==') 'No connected phone has the HanjiDeck app. If it is still there, remove it on the phone.' }
    if ($tell) { Show-TimeoutStep }
    $again
}

function Remove-Place([string]$Path) {
    for ($i = 0; $i -lt 12; $i++) {
        if (-not (Test-Path -LiteralPath $Path)) { return $true }
        try { Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop } catch { Start-Sleep -Milliseconds 300 }
    }
    -not (Test-Path -LiteralPath $Path)
}

function Invoke-Uninstall {
    $kind = "$Phone".Trim().ToLowerInvariant()
    if ($kind -and 'android', 'iphone', 'both' -notcontains $kind) {
        Write-Caution (Ko 'LVBob25l7JeQ64qUIGFuZHJvaWQsIGlwaG9uZSwgYm90aCDspJEg7ZWY64KY66W8IOyNqCDso7zshLjsmpQuIOyVhOustOqyg+uPhCDsp4DsmrDsp4Ag7JWK7JWY7Ja07JqULg==') '-Phone takes android, iphone or both. Nothing was removed.'
        return
    }
    $places = Get-Places
    $asking = Test-Asking
    $removeApp = [bool]$Apk; $removeSettings = [bool]$Purge
    Write-Step (Ko 'SGFuamlEZWNrIOyngOyasOq4sA==') 'Removing HanjiDeck'
    if (-not (Test-Path -LiteralPath $places.Program)) { Write-Info (Ko '7J20IFBD7JeQ7IScIOyEpOy5mOuQnCBIYW5qaURlY2vsnYQg7LC+7KeAIOuqu+2WiOyWtOyalC4g64Ko7J2AIOqyg+ydtCDsnojsnLzrqbQg7KeA7Jq46rKM7JqULg==') 'HanjiDeck is not installed on this PC. Whatever is left of it is removed.' }
    if ($asking) {
        $kind = Read-PhoneKind
        if ($kind -ne 'iphone') {
            Write-Info (Ko '7Y+w7J2EIFVTQuuhnCDsl7DqsrDtlZjqs6Ag7ZmU66m0IOyeoOq4iOydhCDtkoDslrQg7KO87IS47JqULiBIYW5qaURlY2vsnbQg67CU6r68IO2ZlOuptCDshKTsoJXsnYQg65CY64+M66Ck7JqULg==') 'Connect the phone over USB and unlock it: the screen settings HanjiDeck changed are put back.'
            $removeApp = Read-YesNo (Ko '7Y+w7J2YIEhhbmppRGVjayDslbHrj4Qg7KeA7Jq46rmM7JqUPw==') 'Remove the HanjiDeck app from the phone too?' $true
        }
        $removeSettings = Read-YesNo (Ko '7ISk7KCV6rO8IO2CpOuPhCDsp4DsmrjquYzsmpQ/IOuCqOqyqCDrkZDrqbQg64uk7IucIOyEpOy5mO2WiOydhCDrlYwg6re464yA66GcIOydtOyWtOyEnCDsjajsmpQu') 'Delete the settings and keys too? Kept, they are used again by a new install.' $false
    }

    Stop-Agent
    Write-Step (Ko '67CU6r+UIOuRlCDqsoMg65CY64+M66as6riw') 'Putting back what was changed'
    $exe = Join-Path $places.Program 'app\HanjiDeck.exe'
    while ($true) {
        $lines = @(Invoke-Undo $exe $removeApp)
        if (-not $lines.Count) {
            if (Test-Path -LiteralPath $exe) {
                Write-Caution (Ko '7ISk7LmY65CcIOuyhOyghOydgCDtj7Ag7ISk7KCV6rO8IENsYXVkZSBDb2RlIOyXsOqysOydhCDsiqTsiqTroZwg65CY64+M66as7KeAIOuqu+2VtOyalC4=') 'The installed version cannot put back the phone settings and the Claude Code connection by itself.'
                Write-Info (Ko 'Q2xhdWRlIENvZGXsmYAg7Jew6rKw7ZaI64uk66m0IOyCrOyaqeyekCDtj7TrjZTsnZggLmNsYXVkZVxzZXR0aW5ncy5qc29u7JeQ7IScIDEyNy4wLjAuMTo4Nzc164KYIDEyNy4wLjAuMTo4Nzc47J20IOuTpOyWtCDsnojripQg7ZWt66qp7J2EIOyngOybjCDso7zshLjsmpQu') 'If you connected Claude Code: in .claude\settings.json of your user folder, delete the entries with 127.0.0.1:8775 or 127.0.0.1:8778.'
                if ($kind -ne 'iphone') { Show-TimeoutStep }
            }
            if ($removeApp) { [void](Show-Undo @(Remove-PhoneApp) $true) }
            break
        }
        $again = Show-Undo $lines $removeApp
        if (-not ($again -and $asking -and $kind -ne 'iphone')) { break }
        if (-not (Read-YesNo (Ko '7Y+w7J2EIOyXsOqysO2VmOqzoCDri6Tsi5wg7ZW0IOuzvOq5jOyalD8g7ZSE66Gc6re4656o7J2EIOyngOyatCDrkqTsl5DripQg65CY64+M66a0IOyImCDsl4bslrTsmpQu') 'Connect the phone and try again? It cannot be done once the program is gone.' $true)) { break }
    }

    Write-Step (Ko '7J20IFBD7JeQ7IScIOyngOyasOq4sA==') 'Removing it from this PC'
    $left = @(@($places.Links) + $places.Program | Where-Object { -not (Remove-Place $_) })
    if ($removeSettings) {
        if (-not (Remove-Place $places.Settings)) { $left += $places.Settings }
        foreach ($name in 'settings-key', 'local-key', 'hook-key', 'wifi-key', 'webhook-key', 'webapp-ca.pfx', 'webapp-cert.pfx', 'webapp-name.pfx') {
            $key = Join-Path $places.Keys $name
            if (-not (Remove-Place $key)) { $left += $key }
        }
        if ((Test-Path -LiteralPath $places.Keys) -and -not (Get-ChildItem -LiteralPath $places.Keys -Force)) { Remove-Item -LiteralPath $places.Keys -Force }
    }
    if ($left.Count) {
        Write-Caution (Ko '7KeA7Jqw7KeAIOuqu+2VnCDqsoPsnbQg7J6I7Ja07JqULiBQQ+ulvCDri6Tsi5wg7Iuc7J6R7ZWcIOuSpCDsp4HsoJEg7KeA7JuMIOyjvOyEuOyalDo=') 'Some of it could not be deleted. Restart the PC and delete it yourself:'
        foreach ($path in $left) { Write-Info $path }
    } else { Write-Ok (Ko 'SGFuamlEZWNr7J2EIOyngOyboOyWtOyalA==') 'HanjiDeck is removed' }
    if ($removeSettings) { Write-Ok (Ko '7ISk7KCV6rO8IO2CpOuPhCDsp4Dsm6DslrTsmpQ=') 'The settings and keys are deleted too' }
    elseif (Test-Path -LiteralPath $places.Settings) { Write-Info (Ko '7ISk7KCV7J2AIOuCqOqyqCDrkoDslrTsmpQ6IHswfQ==' $places.Settings) "The settings are kept: $($places.Settings)" }
    Write-Info (Ko 'V2luZG93cyDrsKntmZTrsr3snZgg7ZeI7JqpIOuqqeuhneyXkOuKlCDsnbTrpoTsnbQg64Ko7J2EIOyImCDsnojslrTsmpQuIOyngOyasOuKlCDrsKnrspU6IHswfQ==' "https://github.com/$Repo/blob/main/manual/10-uninstall.md") "The name may stay in Windows Firewall's list. How to remove it: https://github.com/$Repo/blob/main/manual/10-uninstall.md"

    if ($kind -in 'iphone', 'both') {
        Write-Step (Ko '7JWE7J207Y+w7JeQ7IScIOyngeygkSDtlaAg6rKDIOuRkCDqsIDsp4A=') 'Two things to do on the iPhone'
        Write-Info (Ko 'MS4g7ZmIIO2ZlOuptOydmCBIYW5qaURlY2vsnYQg6ri46rKMIOuIhOultOqzoCAn7JWxIOyCreygnCfrpbwg64iM65+s7JqULg==') '1. Hold HanjiDeck on the Home Screen and tap Delete App.'
        Write-Info (Ko 'Mi4g7ISk7KCVIOKAuiDsnbzrsJgg4oC6IFZQTiDrsI8g6riw6riwIOq0gOumrCDigLogSGFuamlEZWNrIENBIOKAuiAn7ZSE66Gc7ZWEIOygnOqxsCfrpbwg64iM65+s7JqULg==') '2. Settings > General > VPN & Device Management > HanjiDeck CA > Remove Profile.'
    }
    Write-Host ''
}

Invoke-Uninstall
