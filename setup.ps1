param(
    [switch]$Yes,
    [switch]$AcceptTerms,
    [string]$Phone,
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
$Site = "https://$($Repo.Split('/')[0]).github.io/$($Repo.Split('/')[1])/"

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

function Stop-Setup([string]$Korean, [string]$English) { throw "$Korean`n$English" }
function Split-Problem([string]$Message) {
    $parts = "$Message" -split "`r?`n", 2
    if ($parts.Count -eq 2) { $parts[0]; $parts[1] } else { $Message; $Message }
}

function Test-Interactive {
    if ($Yes) { return $false }
    try { return [Environment]::UserInteractive -and -not [Console]::IsInputRedirected } catch { return $false }
}

function Read-YesNo([string]$Korean, [string]$English, [bool]$Default = $true) {
    $hint = if ($Default) { '[Y/n]' } else { '[y/N]' }
    if (-not (Test-Interactive)) {
        if ($Default) { Write-Info "$Korean $hint -> $(Ko '7JiIICjquLDrs7jqsJIp')" "$English $hint -> yes (default)" }
        else { Write-Info "$Korean $hint -> $(Ko '7JWE64uI7JikICjquLDrs7jqsJIp')" "$English $hint -> no (default)" }
        return $Default
    }
    Write-Host "    $Korean"
    while ($true) {
        $answer = "$(Read-Host "    $English $hint")".Trim().ToLowerInvariant()
        if ($answer -eq '') { return $Default }
        if ($answer -eq 'y' -or $answer -eq 'yes') { return $true }
        if ($answer -eq 'n' -or $answer -eq 'no') { return $false }
    }
}

$TermsDate = '2026-12-12'
function Confirm-Terms {
    Write-Step (Ko '7IKs7JqpIOyhsOqxtA==') 'Terms of use'
    Write-Info @(
        (Ko 'SGFuamlEZWNr7J2AIOqwnOyduCDsmqnrj4TroZzrp4wg66y066OM66GcIOyTuCDsiJgg7J6I7Ja07JqULiDsl4XrrLTCt+yYgeyXheyXkCDsk7DqsbDrgpgsIOuzteygnMK367Cw7Y+swrftjJDrp6TtlZjqsbDrgpgs')
        (Ko '7IiY7KCV7ZW07IScIOuLpOuluCDtlITroZzqt7jrnqjsnLzroZwg66eM65Ok6rGw64KYIOyXreyEpOqzhO2VmOugpOuptCDrqLzsoIAg7ZeI65297J2EIOuwm+yVhOyVvCDtlbTsmpQu')
    ) @(
        'HanjiDeck is free for personal use only. Using it for work or business, copying, distributing,'
        'selling, modifying or reverse engineering it needs permission first.'
    )
    Write-Info (Ko '7IKs7JqpIOyhsOqxtCDsoITrrLg6IHswfQ==' "https://github.com/$Repo/blob/main/LICENSE") "Full terms: https://github.com/$Repo/blob/main/LICENSE"
    if ($AcceptTerms) { Write-Ok (Ko '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlaggKC1BY2NlcHRUZXJtcyk=') 'Terms accepted (-AcceptTerms)'; return }
    if (-not (Test-Interactive)) {
        Stop-Setup (Ko '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlbTslbwg7ISk7LmY7ZWgIOyImCDsnojslrTsmpQuIOustOyduCDshKTsuZjripQgLUFjY2VwdFRlcm1z66W8IOu2meyXrCDso7zshLjsmpQu') 'Setup needs you to accept the terms of use; for an unattended run add -AcceptTerms.'
    }
    Write-Host "    $(Ko '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlZjrgpjsmpQ/')"
    while ($true) {
        $answer = "$(Read-Host '    Do you accept the terms? [y/N]')".Trim().ToLowerInvariant()
        if ($answer -eq 'y' -or $answer -eq 'yes') { Write-Ok (Ko '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlag=') 'Terms accepted'; return }
        if ($answer -eq '' -or $answer -eq 'n' -or $answer -eq 'no') {
            Stop-Setup (Ko '7IKs7JqpIOyhsOqxtOyXkCDrj5nsnZjtlZjsp4Ag7JWK7JWEIOyVhOustOqyg+uPhCDrsJvqsbDrgpgg7ISk7LmY7ZWY7KeAIOyViuyVmOyWtOyalC4=') 'You did not accept the terms of use, so nothing was downloaded or installed.'
        }
    }
}

function Read-PhoneKind {
    if ($Phone) {
        $kind = $Phone.Trim().ToLowerInvariant()
        if ('android', 'iphone', 'both' -notcontains $kind) { Stop-Setup (Ko 'LVBob25l7JeQ64qUIGFuZHJvaWQsIGlwaG9uZSwgYm90aCDspJEg7ZWY64KY66W8IOyNqCDso7zshLjsmpQgKOyngOq4iDogezB9KS4=' $Phone) "-Phone takes android, iphone or both (not '$Phone')." }
        return $kind
    }
    if ($NoPhone -or $Serial) { return 'android' }
    Write-Step (Ko '7Ja065akIO2PsOydhCDsk7DshLjsmpQ/') 'Which phone will you use?'
    if (-not (Test-Interactive)) {
        Write-Info (Ko '7JWI65Oc66Gc7J2065Oc66GcIOyEpOy5mO2VtOyalCAo6riw67O46rCSKS4g7JWE7J207Y+w7J2066m0IC1QaG9uZSBpcGhvbmXsnYQg67aZ7JesIOyjvOyEuOyalC4=') 'Setting up for Android (default). For an iPhone add -Phone iphone.'
        return 'android'
    }
    Write-Host "    [1] $(Ko '7JWI65Oc66Gc7J2065OcIO2PsMK37YOc67iU66a/ICjqsKTrn63si5wg65OxKQ==')  Android phone or tablet"
    Write-Host "    [2] $(Ko '7JWE7J207Y+wICjslbEg7JeG7J20IOyCrO2MjOumrOuhnCDsjajsmpQp')  iPhone (in Safari, no app)"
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

function Get-SmartAppControl {
    try { return [int](Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -ErrorAction Stop).VerifiedAndReputablePolicyState } catch { return 0 }
}
function Confirm-SmartAppControl([int]$State) {
    if ($State -eq 1) {
        Write-Caution @(
            (Ko '7Iqk66eI7Yq4IOyVsSDsu6jtirjroaTsnbQg7Lyc7KC4IOyeiOyWtOyalC4g7ISc66qF7J20IOyXhuqxsOuCmCBNaWNyb3NvZnTqsIAg66qo66W064qUIO2UhOuhnOq3uOueqOydgCDsi6TtlonsnYQg66eJ7JWE7JqULg==')
            (Ko 'SGFuamlEZWNrIOyXkOydtOyghO2KuOyXkOuKlCDsvZTrk5wg7ISc66qF7J20IOyXhuyWtOyEnCwg7J20IFBD7JeQ7ISc64qUIFdpbmRvd3PqsIAg7Iuk7ZaJ7J2EIOunieyVhOyalC4=')
            (Ko '7JOw66Ck66m0IOyKpOuniO2KuCDslbEg7Luo7Yq466Gk7J2EIOq6vOyVvCDtlbTsmpQuIOuBhOuptCDrqqjrpbTripQg7ZSE66Gc6re4656o7J2EIOunieyVhCDso7zripQg67O07Zi464+EIO2VqOq7mCDqurzsoLjsmpQu')
            (Ko '64GE6riwIOyghOyXkCDqvK0gV2luZG93c+u2gO2EsCDsl4XrjbDsnbTtirjtlbQg7KO87IS47JqULiDsmIjsoIQg7YyQ7JeQ7IScIOuBhOuptCBQQ+ulvCDstIjquLDtmZTtlbTslbzrp4wg64uk7IucIOy8pCDsiJgg7J6I7Ja07JqULg==')
            (Ko 'V2luZG93cyDsobDqsbTqs7wg64GE64qUIOuwqeuylTogezB9' "$($Site)#faq-sac")
        ) @(
            'Smart App Control is on. It blocks programs that are neither signed nor known to Microsoft, and'
            'the HanjiDeck agent is not code-signed, so Windows will refuse to start it on this PC.'
            'To use HanjiDeck, Smart App Control has to be off, which also ends its protection from unknown programs.'
            'Update Windows before you turn it off: on an older version only resetting the PC can turn it back on.'
            "Which Windows you need, and how: $($Site)#faq-sac"
        )
        if (-not (Read-YesNo (Ko '6re4656Y64+EIOyEpOy5mO2VoOq5jOyalD8g7Y+wIOyVseydgCDquZTrpqzsp4Drp4wsIOyXkOydtOyghO2KuOuKlCDsiqTrp4jtirgg7JWxIOy7qO2KuOuhpOydhCDqurzslbwg7Iuk7ZaJ64+87JqULg==') 'Install anyway? The phone app installs, but the agent runs only with Smart App Control off.' $false)) {
            Write-Info (Ko '7JWE66y06rKD64+EIOuwm+yngCDslYrqs6Ag64Gd64OI7Ja07JqULg==') 'Nothing was downloaded or changed.'
            return $false
        }
    } elseif ($State -eq 2) {
        Write-Caution @(
            (Ko '7Iqk66eI7Yq4IOyVsSDsu6jtirjroaTsnbQg7Y+J6rCAIOuqqOuTnOyYiOyalC4g7JWE7KeBIOyVhOustOqyg+uPhCDrp4nsp4Ag7JWK7KeA66eMLCBXaW5kb3dz6rCAIOuCmOykkeyXkCDsvJzrqbQ=')
            (Ko '7L2U65OcIOyEnOuqheydtCDsl4bripQgSGFuamlEZWNrLmV4ZeulvCDrp4nslYTsmpQuIOyekOyEuO2eiDogezB9' "$($Site)#faq-sac")
        ) @(
            'Smart App Control is in evaluation mode: it blocks nothing yet. If Windows turns it on later, it will block'
            "HanjiDeck.exe, because the agent is not code-signed. More: $($Site)#faq-sac"
        )
    }
    $true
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
    Stop-Setup (Ko 'R2l0SHVi7JeQ7IScIOy1nOyLoCDrprTrpqzsiqTrpbwg7LC+7KeAIOuqu+2WiOyWtOyalC4g7J247YSw64S3IOyXsOqysOydhCDtmZXsnbjtlZjqsbDrgpggLVZlcnNpb27snYQg67aZ7JesIOyjvOyEuOyalCAo7JiIOiAtVmVyc2lvbiAxLjAuMCku') 'Could not find the latest release on GitHub. Check the internet connection, or pass -Version (for example -Version 1.0.0).'
}

function Assert-Checksum([string]$File, [string]$SumsFile) {
    $name = Split-Path $File -Leaf
    $pattern = '^[0-9a-fA-F]{64}\s+\*?' + [regex]::Escape($name) + '\s*$'
    $line = Get-Content -LiteralPath $SumsFile | Where-Object { $_ -match $pattern } | Select-Object -First 1
    if (-not $line) { Stop-Setup (Ko '66a066as7IqkIOyytO2BrOyErCDrqqnroZ3sl5Ag7JeG64qUIO2MjOydvOydtOudvCDsk7Dsp4Ag7JWK7JWY7Ja07JqUOiB7MH0=' $name) "$name is not listed in the release checksums; the download was not used." }
    $expected = [regex]::Match($line, '^[0-9a-fA-F]{64}').Value
    $actual = (Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash
    if ($actual -ne $expected) {
        Stop-Setup (Ko 'ezB97J20IOumtOumrOyKpCDssrTtgazshKzqs7wg64us65287JqUICjquLDrjIAgezF9LCDsi6TsoJwgezJ9KS4g67Cb64qUIOykkeyXkCDrp53qsIDsoYzqsbDrgpgg67CU64CM7JeI7Ja07JqULiDslYTrrLTqsoPrj4Qg7ISk7LmY7ZWY7KeAIOyViuyVmOyWtOyalC4g7ISk7LmYIOyKpO2BrOumve2KuOulvCDri6Tsi5wg7Iuk7ZaJ7ZW0IOyjvOyEuOyalC4=' $name $expected $actual) `
            "$name does not match the release checksum (expected $expected, got $actual). The download was damaged or changed on the way; nothing was installed. Run setup again."
    }
    Write-Ok (Ko '66a066as7IqkIOyytO2BrOyErOqzvCDqsJnslYTsmpQ6IHswfQ==' $name) "$name matches the release checksum"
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
    $name = Split-Path $SumsFile -Leaf
    if (-not $ok) { Stop-Setup (Ko 'SGFuamlEZWNrIOuwsO2PrCDtgqQg7ISc66qF7J20IOunnuyngCDslYrslYTsmpQ6IHswfS4g7JWE66y06rKD64+EIOyEpOy5mO2VmOyngCDslYrslZjslrTsmpQu' $name) "$name is not signed by the HanjiDeck release key; nothing was installed." }
    Write-Ok (Ko 'SGFuamlEZWNrIOuwsO2PrCDtgqQg7ISc66qF7J20IOunnuyVhOyalDogezB9' $name) "$name is signed by the HanjiDeck release key"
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
    Write-Info (Ko 'YWRiKEFuZHJvaWQgU0RLIFBsYXRmb3JtLVRvb2xzKeuKlCBBbmRyb2lkIFNESyDslb3qtIDsnYQg65Sw66W064qUIEdvb2dsZSDshoztlITtirjsm6jslrTsmIjsmpQ6') 'adb (Android SDK Platform-Tools) is Google software under the Android SDK terms:'
    Write-Info 'https://developer.android.com/studio/releases/platform-tools'
    $winget = Get-Command winget -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($winget) {
        Write-Info (Ko 'd2luZ2V07Jy866GcIOyEpOy5mO2VmOuKlCDspJEgKEdvb2dsZS5QbGF0Zm9ybVRvb2xzKSAuLi4=') 'Installing it with winget (Google.PlatformTools) ...'
        $result = Invoke-Native $winget.Source @('install', '--id', 'Google.PlatformTools', '--exact', '--source', 'winget',
            '--accept-package-agreements', '--accept-source-agreements')
        $adb = Find-Adb
        if ($adb) { return $adb }
        Write-Caution (Ko 'd2luZ2V07Jy866GcIOyEpOy5mO2VmOyngCDrqrvtlojslrTsmpQgKOyiheujjCDsvZTrk5wgezB9KS4gR29vZ2xl7JeQ7IScIOyngeygkSDrsJvsnYTqsozsmpQu' $result.Code) "winget could not install it (exit code $($result.Code)); using Google's download instead."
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
    if ($running.Count) { Write-Info (Ko '7Iuk7ZaJIOykkeydtOuNmCDsl5DsnbTsoITtirjrpbwg66mI7LeE7Ja07JqUICh7MH3qsJwp' $running.Count) "Stopped the running agent ($($running.Count) process(es))" }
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
    Write-Info @(
        (Ko '7Y+w7JeQ7IScIChBbmRyb2lkIDUuMCDsnbTsg4EpOg==')
        (Ko 'ICAxLiDshKTsoJUg4oC6IO2ctOuMgOyghO2ZlCDsoJXrs7Q6ICLruYzrk5wg67KI7Zi4IuulvCDsnbzqs7Eg67KIIOuIjOufrCDqsJzrsJzsnpAg7Ji17IWY7J2EIOy8nOyalC4=')
        (Ko 'ICAyLiDshKTsoJUg4oC6IOqwnOuwnOyekCDsmLXshZg6ICJVU0Ig65SU67KE6rmFIuydhCDsvJzsmpQu')
        (Ko 'ICAgICDsg6TsmKTrr7jCt+ugiOuTnOuvuMK3UE9DT+uKlCAiVVNC66W8IO2Gte2VtCDshKTsuZgi7JmAICJVU0Ig65SU67KE6rmFKOuztOyViCDshKTsoJUpIuuPhCDsvJzsmpQu')
        (Ko 'ICAzLiDrjbDsnbTthLAg7LyA7J2067iU66GcIOyXsOqysO2VmOqzoCjstqnsoITrp4wg65CY64qUIOy8gOydtOu4lOuPhCDsnojslrTsmpQpIO2ZlOuptCDsnqDquIjsnYQg7ZKA7Ja07JqULg==')
        (Ko 'ICA0LiAiVVNCIOuUlOuyhOq5heydhCDtl4jsmqntlZjsi5zqsqDsirXri4jquYw/IuyXkCDtl4jsmqnsnYQg64iM65+s7JqULiAi7J20IOy7tO2TqO2EsOyXkOyEnCDtla3sg4Eg7ZeI7JqpIuyXkOuPhCDtkZzsi5ztlbTsmpQu')
        (Ko '7Y+w7J20IOqzhOyGjSDslYgg67O07J2066m0IFdpbmRvd3Psl5Ag7Y+w7J2YIFVTQiDrk5zrnbzsnbTrsoTqsIAg7ZWE7JqU7ZWgIOyImCDsnojslrTsmpQuIOq1rOq4gCDtj7DsnYAgR29vZ2xlIFVTQiBEcml2ZXIs')
        (Ko '64uk66W4IO2ajOyCrOuKlCDqt7gg7ZqM7IKsIOyngOybkCDsgqzsnbTtirjsl5Ag7J6I7Ja07JqUICjsnqXsuZgg6rSA66as7J6Q7JeQIOqyveqzoCDtkZzsi5zqsIAg67aZ7J2AIOq4sOq4sOuhnCDrs7Tsl6zsmpQpLg==')
        (Ko '7J6Q7IS47Z6IOiB7MH0=' "$($Site)#faq-phone")
    ) @(
        'On the phone (Android 5.0 or later):'
        '  1. Settings > About phone: tap "Build number" seven times to turn on Developer options.'
        '  2. Settings > System > Developer options: turn on "USB debugging".'
        '     Xiaomi / Redmi / POCO: also turn on "Install via USB" and "USB debugging (Security settings)".'
        '  3. Connect it with a data cable (some cables only charge) and unlock the screen.'
        '  4. Answer "Allow USB debugging?" with Allow; tick "Always allow from this computer".'
        'If the phone never shows up, Windows may need its USB driver: Google phones use the Google USB Driver,'
        'other brands have one on their support site (Device Manager shows the phone with a warning sign).'
        "More: $($Site)#faq-phone"
    )
}

function Select-Phone([string]$Adb, [string[]]$Ignored) {
    [void](Invoke-Native $Adb @('start-server'))
    $wanted = $Serial
    while ($true) {
        if ($wanted -and $Ignored -ccontains $wanted) {
            Write-Caution (Ko '66y07Iuc7ZWgIFVTQiDquLDquLAg66qp66Gd7JeQIOyeiOuKlCDtj7DsnbTrnbwg7Y+wIOyVseydhCDqsbTrhIjrm7DslrTsmpQ6IHswfQ==' $wanted) "$wanted is in HanjiDeck's ignored USB device list. Skipping the phone app."
            return $null
        }
        $devices = @(Get-Devices $Adb)
        $available = @($devices | Where-Object { $Ignored -cnotcontains $_.Serial })
        if ($devices.Count -gt 0 -and $available.Count -eq 0) {
            Write-Caution (Ko '7Jew6rKw65CcIOq4sOq4sOqwgCDrqqjrkZAg66y07Iuc7ZWgIOq4sOq4sCDrqqnroZ3sl5Ag7J6I7Ja07JqULiDtj7Ag7JWx7J2EIOqxtOuEiOubsOyWtOyalC4=') 'All attached devices are ignored. Skipping the phone app.'
            return $null
        }
        $devices = $available
        if ($wanted) { $devices = @($devices | Where-Object { $_.Serial -eq $wanted }) }
        $ready = @($devices | Where-Object { $_.State -eq 'device' -and ($wanted -or ($_.Serial -notmatch '^emulator-|:|\._tcp')) })
        if ($ready.Count -eq 1) { return $ready[0].Serial }
        if ($ready.Count -gt 1) {
            $list = ($ready | ForEach-Object Serial) -join ', '
            Write-Caution (Ko '7Y+w7J20IOyXrOufrCDrjIAg7Jew6rKw64+8IOyeiOyWtOyalDogezB9' $list) "Several phones are connected: $list"
            if (-not (Test-Interactive)) {
                Write-Caution (Ko '7ZWY64KY66W8IOqzoOultOugpOuptCAtU2VyaWFsIDxpZD7rpbwg67aZ7JesIOuLpOyLnCDsi6TtlontlbQg7KO87IS47JqULiDtj7Ag7JWx7J2EIOqxtOuEiOubsOyWtOyalC4=') 'Run setup again with -Serial <id> to pick one; skipping the phone app.'
                return $null
            }
            Write-Host "    $(Ko '7JO4IO2PsOydmCDsi5zrpqzslrzsnYQg7J6F66Cl7ZW0IOyjvOyEuOyalCAo67mE7Jqw66m0IOqxtOuEiOubsOyWtOyalCku')"
            $choice = "$(Read-Host '    Type the serial of the phone to use (empty to skip)')".Trim()
            if (-not $choice) { return $null }
            $wanted = $choice
            continue
        }
        foreach ($device in $devices) {
            $id = $device.Serial
            if ($device.State -eq 'unauthorized') {
                Write-Caution (Ko 'ezB9OiDtj7Dsl5DshJwgVVNCIOuUlOuyhOq5hSDtl4jsmqnsnYQg6riw64uk66as64qUIOykkeydtOyXkOyalCAo7J6g6riI7J2EIO2SgOqzoCDtl4jsmqnsnYQg64iM65+sIOyjvOyEuOyalCku' $id) "$($id): waiting for you to allow USB debugging on the phone (unlock it and tap Allow)."
            } elseif ($device.State -eq 'offline') {
                Write-Caution (Ko 'ezB9OiDsl7DqsrDsnbQg64GK6rK87Ja07JqULiDsvIDsnbTruJTsnYQg67qQ64uk6rCAIOuLpOyLnCDqvYLslYQg7KO87IS47JqULg==' $id) "$($id): offline. Unplug it and plug it in again."
            } elseif ($device.State -eq 'device') {
                Write-Caution (Ko 'ezB9OiDsl5DrrqzroIjsnbTthLDrgpgg66y07ISgIOyXsOqysOydtOudvCAtU2VyaWFsIHswfeydhCDrtpnsl6zslbwg7I2o7JqULg==' $id) "$($id): an emulator or a wireless connection, not used unless you pass -Serial $id."
            } else { Write-Caution "$($id): $($device.State)" }
        }
        if (-not $devices.Count) {
            if ($wanted) { Write-Caution (Ko '7Iuc66as7Ja87J20IHswfeyduCDtj7DsnbQg7Jew6rKw64+8IOyeiOyngCDslYrslYTsmpQu' $wanted) "No phone with the serial $wanted is connected." }
            else { Write-Caution (Ko '7JWE7KeBIFVTQuuhnCDsl7DqsrDrkJwg7Y+w7J20IOyXhuyWtOyalC4=') 'No phone is connected over USB yet.' }
            Show-PhoneHelp
        }
        if (-not (Test-Interactive)) { Write-Caution (Ko '7KSA67mE65CcIO2PsOydtCDsl4bslrQg7Y+wIOyVseydhCDqsbTrhIjrm7DslrTsmpQu') 'Skipping the phone app (no phone ready).'; return $null }
        Write-Host "    $(Ko 'RW50ZXLrpbwg64iE66W066m0IOuLpOyLnCDssL7qs6AsIFPrpbwg7J6F66Cl7ZWY66m0IO2PsOydhCDqsbTrhIjrm7DslrTsmpQu')"
        $answer = "$(Read-Host '    Press Enter to check again, or type S to skip the phone')".Trim().ToLowerInvariant()
        if ($answer -eq 's' -or $answer -eq 'skip') { return $null }
        [void](Invoke-Native $Adb @('reconnect', 'offline'))
    }
}

function Get-UsbInstallPolicy([string]$Agent, [string]$OutputPath) {
    $config = Join-Path $env:APPDATA 'HanjiDeck\config.json'
    try {
        $probe = Invoke-Native $Agent @('--print-install-dir', '--write-ignored-usb', $OutputPath)
    } catch {
        try { if (-not (Test-Path -LiteralPath $config -ErrorAction Stop)) { return [pscustomobject]@{ Ignored = @(); AgentBlocked = $true } } } catch { }
        return $null
    }
    try {
        if ($probe.Code -ne 0) { return $null }
        if (Test-Path -LiteralPath $OutputPath -PathType Leaf) {
            return [pscustomobject]@{ Ignored = @(Get-Content -LiteralPath $OutputPath -Encoding UTF8 -ErrorAction Stop); AgentBlocked = $false }
        }
        if (Test-Path -LiteralPath $config -ErrorAction Stop) { return $null }
    } catch { return $null }
    [pscustomobject]@{ Ignored = @(); AgentBlocked = $false }
}

function Set-AutoUpdateOff([string]$Path) {
    try {
        $text = [IO.File]::ReadAllText($Path)
        $found = [regex]::Match($text, '(?m)^  "updates"\s*:\s*\{[^{}]*\}')
        if ($found.Success) {
            $auto = [regex]'("auto"\s*:\s*)(true|false)\b'
            $off = if ($auto.IsMatch($found.Value)) { $auto.Replace($found.Value, '${1}false', 1) } else { ([regex]'\{').Replace($found.Value, '{ "auto": false,', 1) }
            $new = $text.Remove($found.Index, $found.Length).Insert($found.Index, $off)
        } elseif ($text -notmatch '"updates"\s*:' -and $text -match '\A\s*\{') {
            $new = ([regex]'\{').Replace($text, '{ "updates": { "auto": false },', 1)
        } else { return $false }
        for ($attempt = 1; $new -cne $text; $attempt++) {
            try { [IO.File]::WriteAllText($Path, $new); break } catch { if ($attempt -ge 5) { throw }; Start-Sleep -Milliseconds 200 }
        }
        $true
    } catch { $false }
}

function Install-PhoneApp([string]$Adb, [string]$Apk, [string]$Device, [switch]$Older) {
    $sdkLevel = 0
    [void][int]::TryParse(("$((Invoke-Native $Adb @('-s', $Device, 'shell', 'getprop', 'ro.build.version.sdk')).Output)").Trim(), [ref]$sdkLevel)
    if ($sdkLevel -gt 0 -and $sdkLevel -lt 21) {
        Write-Caution (Ko '7J20IO2PsOydgCBBbmRyb2lkIEFQSSB7MH3snbTsl5DsmpQuIEhhbmppRGVja+ydgCBBbmRyb2lkIDUuMChBUEkgMjEpIOydtOyDgeydtCDtlYTsmpTtlbTshJwg7JWx7J2EIOyEpOy5mO2VmOyngCDslYrslZjslrTsmpQu' $sdkLevel) "This phone runs Android API $sdkLevel; HanjiDeck needs Android 5.0 (API 21) or later. The app was not installed."
        return $false
    }
    $apkName = Split-Path $Apk -Leaf
    Write-Info (Ko 'ezF97JeQIHswfSDshKTsuZjtlZjripQg7KSRIC4uLiAo7Y+w7J20IO2ZleyduOydhCDrrLzsnYQg7IiYIOyeiOyWtOyalCk=' $apkName $Device) "Installing $apkName on $Device (the phone may ask you to confirm) ..."
    $result = Invoke-Native $Adb @('-s', $Device, 'install', '-r', $Apk)
    $text = $result.Output -join ' '
    $removed = $false
    if ($text -match 'INSTALL_FAILED_VERSION_DOWNGRADE') {
        if (-not $Older -or -not (Read-YesNo (Ko '7Y+w7JeQIOuNlCDsg4ggSGFuamlEZWNrIOyVseydtCDsnojslrTsmpQuIOyViOuTnOuhnOydtOuTnOuKlCDrgq7snYAg67KE7KCE7J2EIOuNruyWtCDshKTsuZjtlZjsp4Ag66q77ZWY6rKMIOunieyVhOyalC4g7KeA7Jqw6rOgIOydtCDrsoTsoITsnLzroZwg64uk7IucIOyEpOy5mO2VoOq5jOyalD8g7Y+w7JeQ7IScIOykgCDqtoztlZzqs7wgV2ktRmkg7Y6Y7Ja066eB7J2AIOuLpOyLnCDtlbTslbwg7ZW07JqULg==') 'The phone has a newer HanjiDeck app, and Android does not let a lower version install over it. Remove it and install this version? Permissions given on the phone and Wi-Fi pairing have to be set up again.' $false)) {
            Write-Ok (Ko '7Y+w7JeQIOuNlCDsg4ggSGFuamlEZWNrIOyVseydtCDsnojslrTshJwg6re464yA66GcIOuRkOyXiOyWtOyalC4=') 'The phone already has a newer HanjiDeck app; it was kept.'
            return $true
        }
        $said = (Invoke-Native $Adb @('-s', $Device, 'uninstall', $Package)).Output -join ' '
        if ($said -notmatch 'Success') {
            Write-Caution (Ko '7Y+w7J2YIOyVseydhCDsp4DsmrDsp4Ag66q77ZW07IScIOq3uOuMgOuhnCDrkZDsl4jslrTsmpQ6IHswfQ==' $said) "The app on the phone could not be removed, so it was left as it is: $said"
            return $false
        }
        $removed = $true
        $result = Invoke-Native $Adb @('-s', $Device, 'install', '-r', $Apk)
        $text = $result.Output -join ' '
    }
    if ($removed -and ($result.Code -ne 0 -or $text -notmatch 'Success')) {
        Write-Caution (Ko '7Y+w7J2YIEhhbmppRGVjayDslbHsnYQg7KeA7Jug7KeA66eMIOydtCDrsoTsoITsnYQg7JWE7KeBIOyEpOy5mO2VmOyngCDrqrvtlojslrTsmpQuIOyVhOuemCDslYjrgrTrpbwg67O06rOgIOyEpOy5mCDsiqTtgazrpr3tirjrpbwg64uk7IucIOyLpO2Wie2VtCDso7zshLjsmpQu') 'The app was removed from the phone, but this version is not installed yet. See below, then run setup again.'
    }
    if ($text -match 'INSTALL_FAILED_UPDATE_INCOMPATIBLE') {
        Write-Caution @(
            (Ko '7Y+w7JeQIOuLpOuluCDtgqTroZwg7ISc66qF65CcIEhhbmppRGVjayDslbHsnbQg7J6I7Ja07JqUICjsmIg6IOyngeygkSDruYzrk5ztlZwg7JWxKS4=')
            (Ko '6re4IOyVseqzvCDrjbDsnbTthLDripQg6re464yA66GcIOuRkOyXiOyWtOyalC4g67Cw7Y+sIOyVseycvOuhnCDrsJTqvrjroKTrqbQg7Y+w7JeQ7IScIEhhbmppRGVja+ydhCDsp4DsmrDqs6Ao7ISk7KCV64+EIOyngOybjOyguOyalCk=')
            (Ko '7ISk7LmYIOyKpO2BrOumve2KuOulvCDri6Tsi5wg7Iuk7ZaJ7ZW0IOyjvOyEuOyalC4=')
        ) @(
            'The phone has a HanjiDeck app signed with a different key (for example one you built yourself).'
            'It was left as it is, with its data. To switch to the release app, uninstall HanjiDeck on the phone'
            '(this deletes its settings) and run setup again.'
        )
        return $false
    }
    if ($text -match 'INSTALL_FAILED_USER_RESTRICTED|INSTALL_FAILED_ABORTED') {
        Write-Caution @(
            (Ko '7Y+w7J20IOyEpOy5mOulvCDqsbDrtoDtlojslrTsmpQuIO2PsOyXkOyEnCDtmZXsnbjtlbQg7KO87IS47JqULiDsg6TsmKTrr7jCt+ugiOuTnOuvuMK3UE9DT+uKlCDqsJzrsJzsnpAg7Ji17IWY7J2Y')
            (Ko 'IlVTQuulvCDthrXtlbQg7ISk7LmYIuuPhCDsvJzslbwg7ZW07JqULiDqt7jri6TsnYwg7ISk7LmYIOyKpO2BrOumve2KuOulvCDri6Tsi5wg7Iuk7ZaJ7ZW0IOyjvOyEuOyalC4=')
        ) @(
            'The phone refused the installation. Confirm it on the phone; Xiaomi / Redmi / POCO phones also need'
            '"Install via USB" in Developer options. Then run setup again.'
        )
        return $false
    }
    if ($result.Code -ne 0 -or $text -notmatch 'Success') {
        Write-Caution (Ko '7JWx7J2EIOyEpOy5mO2VmOyngCDrqrvtlojslrTsmpQ6IHswfQ==' $text) "The app could not be installed: $text"
        return $false
    }
    Write-Ok (Ko '7Y+w7JeQIEhhbmppRGVjayDslbHsnYQg7ISk7LmY7ZaI7Ja07JqU') 'HanjiDeck app installed on the phone'
    [void](Invoke-Native $Adb @('-s', $Device, 'shell', 'am', 'start', '-n', "$Package/.MainActivity"))
    $true
}

function Install-HanjiDeck {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    Write-Host ''
    Write-Host "HanjiDeck $(Ko '7ISk7LmY')" -ForegroundColor Cyan
    Write-Host 'HanjiDeck setup' -ForegroundColor DarkCyan
    if ($DryRun) {
        Write-Host (Ko '7Jew7Iq1IOyLpO2WiTog66qo65GQIOuwm+yVhOyEnCDtmZXsnbjrp4wg7ZWY6rOgLCDslYTrrLTqsoPrj4Qg67CU6r647KeAIOyViuyVhOyalC4=') -ForegroundColor Yellow
        Write-Host 'Dry run: downloads and checks everything, changes nothing.' -ForegroundColor DarkYellow
    }

    Confirm-Terms

    Write-Step (Ko '7J20IFBDIO2ZleyduA==') 'Checking this PC'
    $architecture = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    $rid = switch ($architecture) {
        'AMD64' { 'win-x64' }
        'ARM64' { 'win-arm64' }
        default { Stop-Setup (Ko 'SGFuamlEZWNr7J2AIDY067mE7Yq4IFdpbmRvd3PqsIAg7ZWE7JqU7ZW07JqUICjsnbQgUEM6IHswfSku' $architecture) "HanjiDeck needs 64-bit Windows (this PC reports $architecture)." }
    }
    $build = [Environment]::OSVersion.Version.Build
    if ($rid -eq 'win-arm64' -and $build -lt 22000) { Stop-Setup (Ko 'QVJNIFBD7JeQ7ISc64qUIFdpbmRvd3MgMTHsnbQg7ZWE7JqU7ZW07JqULg==') 'HanjiDeck needs Windows 11 on ARM.' }
    if ($build -lt 19041) {
        Write-Caution (Ko 'SGFuamlEZWNr7J2AIFdpbmRvd3MgMTAgMjAwNCjruYzrk5wgMTkwNDEpIOydtOyDgeyXkCDrp57strAg66eM65Ok7JeI7Ja07JqULiDsnbQgUEPripQg67mM65OcIHswfeydtOudvCDsnbzrtoDqsIAg64+Z7J6R7ZWY7KeAIOyViuydhCDsiJgg7J6I7Ja07JqULg==' $build) "HanjiDeck is built for Windows 10 version 2004 (build 19041) or later; this PC has build $build, so some parts may not work."
    }
    $identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if ($identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -and -not $AllowAdministrator) {
        Stop-Setup (Ko '6rSA66as7J6QIOq2jO2VnOydtCDslYTri4wg67O07Ya1IFBvd2VyU2hlbGwg7LC97JeQ7IScIOyLpO2Wie2VtCDso7zshLjsmpQuIEhhbmppRGVja+ydgCDrgrQg6rOE7KCV7Jy866GcIOuPjOyVhOyEnCDqtIDrpqzsnpAg6raM7ZWc7J20IO2VhOyalCDsl4bslrTsmpQuIOq0gOumrOyekOuhnCDsi6TtlontlZjrqbQg66qo65OgIOq2jO2VnOycvOuhnCDsvJzsp4DqsbDrgpgsIOuCtCDqs4TsoJUg64yA7IugIOq0gOumrOyekCDqs4TsoJXsl5Ag7ISk7LmY64+87JqULiDsnpDshLjtnog6IHswfQ==' "$($Site)#faq-admin") `
            "Run setup from a normal PowerShell window, not `"Run as administrator`". HanjiDeck runs as you and needs no administrator rights; as administrator it would start with full rights, or install for the administrator account instead of yours. More: $($Site)#faq-admin"
    }
    $scoop = if ($env:SCOOP) { $env:SCOOP } else { Join-Path $HOME 'scoop' }
    if (Test-Path (Join-Path $scoop 'apps\hanjideck')) {
        Stop-Setup (Ko 'SGFuamlEZWNr7J20IFNjb29w7Jy866GcIOyEpOy5mOuPvCDsnojslrTsmpQuICJzY29vcCB1cGRhdGUgaGFuamlkZWNrIuycvOuhnCDsl4XrjbDsnbTtirjtlbQg7KO87IS47JqULiDsnbQg7ISk7LmYIOyKpO2BrOumve2KuOuhnCDrsJTqvrjroKTrqbQg66i87KCAICJzY29vcCB1bmluc3RhbGwgaGFuamlkZWNrIuydhCDsi6TtlontlZjqs6Ao7ISk7KCV7J2AIOuCqOyVhOyalCkg64uk7IucIOyLpO2Wie2VtCDso7zshLjsmpQuIOuRmOydtCDqsJnsnbQg7J6I7Jy866m0IOqwmeydgCDtj6ztirjrpbwg65GQ6rOgIOuLpO2JiOyalC4=') `
            'HanjiDeck is installed with Scoop. Update it with "scoop update hanjideck". To switch to this setup instead, run "scoop uninstall hanjideck" first (your settings stay) and then setup again; two copies would fight over the same port.'
    }
    $app = Join-Path $env:LOCALAPPDATA 'HanjiDeck\app'
    $exe = Join-Path $app 'HanjiDeck.exe'
    $installed = $null
    if (Test-Path $exe) { $installed = ("$((Get-Item $exe).VersionInfo.ProductVersion)" -split '\+')[0] }
    if ($installed) { Write-Ok (Ko 'V2luZG93cyDruYzrk5wgezB9LCB7MX0sIEhhbmppRGVjayB7Mn0g7ISk7LmY64+8IOyeiOydjA==' $build $rid $installed) "Windows build $build, $rid, HanjiDeck $installed installed" }
    else { Write-Ok (Ko 'V2luZG93cyDruYzrk5wgezB9LCB7MX0=' $build $rid) "Windows build $build, $rid" }
    $smartAppControl = Get-SmartAppControl
    if (-not (Confirm-SmartAppControl $smartAppControl)) { return }
    $kind = Read-PhoneKind
    $android = $kind -ne 'iphone'

    Write-Step (Ko '66a066as7IqkIOywvuq4sA==') 'Finding the release'
    $tag = if ($Version) { $Version } else { Get-LatestVersion }
    $ver = $tag.Trim().TrimStart('v')
    if ($ver -notmatch '^\d+\.\d+\.\d+$') { Stop-Setup (Ko '7JWMIOyImCDsl4bripQg7YyQIOuyiO2YuOyYiOyalDogezB9' $tag) "Unexpected version '$tag'." }
    $base = "https://github.com/$Repo/releases/download/v$ver"
    $latest = if ($Version) { try { (Get-LatestVersion).Trim().TrimStart('v') } catch { '' } } else { $ver }
    $older = $latest -match '^\d+\.\d+\.\d+$' -and [version]$ver -lt [version]$latest
    if ($installed -eq $ver) { Write-Ok (Ko 'SGFuamlEZWNrIHswfSAo7J2066+4IOyEpOy5mOuPvCDsnojslrTsmpQuIOuLpOyLnCDshKTsuZjtlZjqs6AsIOyEpOygleydgCDrgqjslYTsmpQp' $ver) "HanjiDeck $ver (already installed; it will be reinstalled, settings stay)" }
    elseif ($installed -and $older) { Write-Ok (Ko 'SGFuamlEZWNrIHswfSAoezF97JeQ7IScIOqzvOqxsCDrsoTsoITsnLzroZwsIOyEpOygleydgCDrgqjslYTsmpQp' $ver $installed) "HanjiDeck $ver (going back from $installed; settings stay)" }
    elseif ($installed) { Write-Ok (Ko 'SGFuamlEZWNrIHswfSAoezF97JeQ7IScIOyXheuNsOydtO2KuCwg7ISk7KCV7J2AIOuCqOyVhOyalCk=' $ver $installed) "HanjiDeck $ver (updating from $installed; settings stay)" }
    else { Write-Ok "HanjiDeck $ver" }
    if ($older) {
        Write-Caution @(
            (Ko '6rO86rGwIOuyhOyghOydtOyXkOyalCAo7LWc7IugIOuyhOyghOydgCB7MH0pLiDsg4gg67KE7KCE7J20IOqzoOyzkOyniCDrlYzquYzsp4Ag7JOw64qUIOyehOyLnCDsobDsuZjrnbzshJwsIOyYiOyDge2VmOyngCDrqrvtlZwg66y47KCc6rCAIOuCqOyVhCDsnojsnYQg7IiYIOyeiOyWtOyalC4=' $latest)
            (Ko '7J6Q64+ZIOyXheuNsOydtO2KuOulvCDqurzsmpQuIOy8nCDrkZDrqbQg67CU66GcIOy1nOyLoCDrsoTsoITsnLzroZwg64uk7IucIOuwlOuAjOq4sCDrlYzrrLjsnbTsl5DsmpQu')
        ) @(
            "This is an older version (the latest is $latest). It is a stopgap until the new version is fixed, so unexpected problems may remain."
            'Automatic updates are turned off, because they would bring the latest version right back.'
        )
    } elseif ($Version -and -not $latest) {
        Write-Caution (Ko '7LWc7IugIOuyhOyghOydhCDtmZXsnbjtlZjsp4Ag66q77ZaI7Ja07JqULiB7MH3snbQg6rO86rGwIOuyhOyghOydtOuptCDshKTsoJUg7LC9IOKAuiDshLjrtoAg7ISk7KCVIOKAuiDsl4XrjbDsnbTtirgg67CPIOygleuztOyXkOyEnCDigJjsg4gg67KE7KCEIOyekOuPmSDshKTsuZjigJnrpbwg6rq8IOyjvOyEuOyalC4g7LycIOuRkOuptCDstZzsi6Ag67KE7KCE7Jy866GcIOuwlOuAjOyWtOyalC4=' $ver) "Could not find out the latest version. If $ver is an older one, turn off `"Install new releases automatically`" under Settings > Updates and info, or it changes to the latest."
    }

    $temp = Join-Path ([IO.Path]::GetTempPath()) ('hanjideck-setup-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Force $temp | Out-Null
    try {
        Write-Step (Ko 'SGFuamlEZWNrIHswfSDrsJvquLA=' $ver) "Downloading HanjiDeck $ver"
        $zipName = "HanjiDeck-$ver-$rid.zip"
        $sums = Join-Path $temp "SHA256SUMS-$ver.txt"
        $zip = Join-Path $temp $zipName
        try { Get-Download "$base/SHA256SUMS-$ver.txt" $sums } catch {
            $why = $_.Exception.Message
            Stop-Setup (Ko 'ezB9IO2MkCDrprTrpqzsiqTrpbwg7LC+7KeAIOuqu+2WiOyWtOyalCAoezF9KS4gezJ9' $ver $base $why) "Release $ver was not found ($base). $why"
        }
        try { Get-Download "$base/SHA256SUMS-$ver.txt.sig" "$sums.sig" } catch {
            Stop-Setup (Ko 'ezB9IO2MkOyXkCDssrTtgazshKwg7ISc66qF7J20IOyXhuyWtOyalC4g7JWE66y06rKD64+EIOyEpOy5mO2VmOyngCDslYrslZjslrTsmpQu' $ver) "Release $ver has no signature for its checksums; nothing was installed."
        }
        Assert-Signature $sums "$sums.sig"
        if ($rid -eq 'win-arm64' -and -not (Select-String -LiteralPath $sums -SimpleMatch $zipName -Quiet)) {
            $guide = "https://github.com/$Repo/blob/main/manual/02-install.md"
            Stop-Setup (Ko 'SGFuamlEZWNrIHswfeyXkOuKlCBXaW5kb3dzIEFSTTY07JqpIO2MjOydvOydtCDsl4bslrTsmpQuIOuLpOuluCDrsKnrspU6IHsxfQ==' $ver $guide) "HanjiDeck $ver has no native Windows ARM64 package. See $guide for available options."
        }
        Write-Info (Ko 'ezB9ICjslb0gNjVNQikg67Cb64qUIOykkSAuLi4=' $zipName) "$zipName (about 65 MB) ..."
        Get-Download "$base/$zipName" $zip
        Assert-Checksum $zip $sums
        Write-Info @(
            (Ko 'V2luZG93c+yaqSDsl5DsnbTsoITtirjsl5DripQg7L2U65OcIOyEnOuqheydtCDsl4bslrTshJwgU21hcnRTY3JlZW7snbTrgpgg67Cx7Iug7J20IOqyveqzoO2VoCDsiJgg7J6I7Ja07JqULg==')
            (Ko '7JyEIOyytO2BrOyErOydgCBIYW5qaURlY2sg67Cw7Y+sIO2CpOuhnCDshJzrqoXtlZwg66qp66Gd7JeQ7IScIOyYqCDqsoPsnbTrnbwsIOqzteqwnO2VnCDtjIzsnbwg6re464yA66Gc652864qUIOqyg+ydhCDrs7Tsl6wg7KSY7JqULg==')
        ) @(
            'The agent has no Windows code signature, so SmartScreen or an antivirus can warn about it; the'
            'checksum above, from the list signed with the HanjiDeck release key, shows this is the published file.'
        )

        $extract = Join-Path $temp 'agent'
        Expand-Archive -LiteralPath $zip -DestinationPath $extract -Force
        Get-ChildItem $extract -Recurse -File | Unblock-File
        if (-not (Test-Path (Join-Path $extract 'HanjiDeck.exe'))) {
            Stop-Setup (Ko '67Cb7J2AIO2MjOydvOyXkCBIYW5qaURlY2suZXhl6rCAIOyXhuyWtOyalC4g67Cx7Iug7J20IOyngOyboOydhCDsiJgg7J6I7Ja07JqULiDrsLHsi6DsnZgg6rKp66asIOuqqeuhneyXkOyEnCDrkJjsgrTrpqzqsbDrgpgg7JiI7Jm466GcIOuRlCDrkqQg64uk7IucIOyLpO2Wie2VtCDso7zshLjsmpQuIOuPhOybgOunkDogezB9' "$($Site)#faq-antivirus") `
                "HanjiDeck.exe is missing from the download: an antivirus probably removed it. Restore it from quarantine, or add an exclusion, then run setup again. Help: $($Site)#faq-antivirus"
        }

        $adb = $null
        if ($android) {
            Write-Step (Ko 'YWRiIO2ZleyduCAo7Y+w6rO8IFVTQuuhnCDsl7DqsrDtlaAg65WMIO2VhOyalO2VtOyalCk=') 'Checking adb (needed for the USB connection to the phone)'
            $adb = Find-Adb
            if ($adb) { Write-Ok $adb }
            else {
                Write-Caution @(
                    (Ko 'YWRi6rCAIOyEpOy5mOuPvCDsnojsp4Ag7JWK7JWE7JqULiDsl4bslrTrj4QgSGFuamlEZWNr7J2AIFdpLUZp66GcIOuPmeyeke2VmOyngOunjCwgVVNC66GcIO2PsOyXkCDri7/snYQg7IiYIOyXhuyWtOyalA==')
                    (Ko 'KOq9guycvOuptCDquajsmrDquLAsIO2PsCDslbEg7ISk7LmYwrfsl4XrjbDsnbTtirgsIFdpLUZp6rCAIOuBiuq4uCDrlYwgVVNC66GcIOydtOyWtCDqsIDquLApLg==')
                ) @(
                    'adb is not installed. Without it HanjiDeck still works over Wi-Fi, but cannot reach the phone over USB'
                    '(wake it on plug-in, install and update the phone app, fall back to USB when Wi-Fi drops).'
                )
                if ($DryRun) { Write-Info (Ko '7ISk7LmY7ZWg7KeAIOusvOydhCDqsbDsmIjsmpQu') 'Would offer to install it.' }
                elseif (Read-YesNo (Ko 'YWRi66W8IOyngOq4iCDshKTsuZjtlaDquYzsmpQ/') 'Install adb now?') {
                    $adb = Install-Adb $temp
                    if ($adb) { Write-Ok (Ko 'YWRiIOyEpOy5mO2VqDogezB9' $adb) "adb installed: $adb" }
                    else { Write-Caution (Ko 'YWRi66W8IOyEpOy5mO2VmOyngCDrqrvtlojslrTsmpQuIOyEpOy5mOuQoCDrlYzquYzsp4AgSGFuamlEZWNr7J2AIFdpLUZp66Gc66eMIOuPmeyeke2VtOyalC4=') 'adb could not be installed; HanjiDeck will work over Wi-Fi only until it is.' }
                }
            }
        }

        $owner = Get-PortOwner 8775
        if ($owner -and $owner -ne 'HanjiDeck' -and $owner -ne 'DeskAgent') {
            Write-Caution (Ko 'ODc3NSDtj6ztirjrpbwg64uk66W4IO2UhOuhnOq3uOueqOydtCDsk7Dqs6Ag7J6I7Ja07JqUOiB7MH0uIEhhbmppRGVja+yXkCDtlYTsmpTtlZwg7Y+s7Yq46528LCDqt7gg7ZSE66Gc6re4656o7J2EIOuLq+yngCDslYrsnLzrqbQgSGFuamlEZWNr7J20IOy8nOyngOyngCDslYrslYTsmpQu' $owner) "Port 8775 is used by $owner. HanjiDeck needs this port; close $owner or HanjiDeck will not start."
        }

        if ($DryRun) {
            Write-Step (Ko '7Jew7Iq1IOuBnQ==') 'Dry run finished'
            Write-Info (Ko 'SGFuamlEZWNrIHswfTog7Iuk7ZaJIOykkeyduCDsl5DsnbTsoITtirjrpbwg66mI7LaU6rOgIHsxfeyXkCDshKTsuZjtlaAg6rGw7JiI7JqUICjshKTsoJXsnbQg65OgIHsyfeuKlCDqt7jrjIDroZwpLg==' $ver $app "$env:APPDATA\HanjiDeck") "Would stop the running agent and install HanjiDeck $ver to $app (settings in $env:APPDATA\HanjiDeck stay)."
            Write-Info (Ko '7Iuc7J6RIOuplOuJtOyXkCBIYW5qaURlY2sg67CU66GcIOqwgOq4sOulvCDrhKPsnYQg6rGw7JiI7JqULg==') 'Would add a HanjiDeck shortcut to the Start Menu.'
            if (-not $NoAutostart) { Write-Info (Ko 'V2luZG93c+yZgCDtlajqu5gg7Iuc7J6R7ZWg7KeAIOusvOydhCDqsbDsmIjsmpQu') 'Would ask to start HanjiDeck with Windows.' }
            if ($android -and -not $NoPhone) { Write-Info (Ko 'VVNC66GcIOyXsOqysO2VnCDtj7Dsl5Ag7JWx7J2EIOyEpOy5mO2VoOyngCDrrLzsnYQg6rGw7JiI7JqULg==') 'Would offer to install the app on a phone connected over USB.' }
            if ($older) { Write-Info (Ko '7J6Q64+ZIOyXheuNsOydtO2KuOulvCDrgYTqs6AsIOyngOq4iCDshKTsoJXsnYQg7ZWcIOuyjCDrs7TqtIDtlaAg6rGw7JiI7JqULg==') 'Would turn automatic updates off and keep a copy of the settings.' }
            Write-Info (Ko '7JWE66y06rKD64+EIOuwlOq+uOyngCDslYrslZjslrTsmpQu') 'Nothing was changed.'
            return
        }

        Write-Step (Ko 'ezB97JeQIOyEpOy5mA==' $app) "Installing to $app"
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
            $why = $_.Exception.Message
            if (Test-Path $old) { try { Copy-Item (Join-Path $old '*') $app -Recurse -Force } catch { } }
            Stop-Setup (Ko '7ISk7LmY7JeQIOyLpO2MqO2VtOyEnCDsmIjsoIQg7YyQ7J2EIOuQmOuPjOugpCDrhpPslZjslrTsmpQ6IHswfS4gSGFuamlEZWNr7J2EIOuLq+qzoCjslYzrprwg7JiB7JetIOyVhOydtOy9mCDigLog7KKF66OMKSDri6Tsi5wg7Iuk7ZaJ7ZW0IOyjvOyEuOyalC4=' $why) `
                "Installing failed and the previous version was put back: $why. Close HanjiDeck (tray icon > Quit) and run setup again."
        }
        Remove-Item $old -Recurse -Force -ErrorAction SilentlyContinue
        Write-Ok (Ko 'SGFuamlEZWNrIHswfSDshKTsuZjtlaguIOyEpOygleydgCB7MX3sl5Ag7J6I7Ja07JqU' $ver "$env:APPDATA\HanjiDeck") "HanjiDeck $ver installed; settings are in $env:APPDATA\HanjiDeck"
        try {
            $null = New-Item -ItemType Directory -Force (Join-Path $env:APPDATA 'HanjiDeck')
            Set-Content -LiteralPath (Join-Path $env:APPDATA 'HanjiDeck\terms-accepted') -Value $TermsDate -Encoding ASCII
        } catch { }

        $config = Join-Path $env:APPDATA 'HanjiDeck\config.json'
        $autoOff = $false
        if ($older -and (Test-Path -LiteralPath $config)) {
            $copy = Join-Path (Split-Path $config) "config-before-$ver-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
            try { Copy-Item -LiteralPath $config -Destination $copy -ErrorAction Stop; Write-Ok (Ko '7KeA6riIIOyEpOygleydhCDtlZwg67KMIOuztOq0gO2WiOyWtOyalDogezB9' $copy) "A copy of your settings: $copy" }
            catch { $why = $_.Exception.Message; Write-Caution (Ko '7KeA6riIIOyEpOygleydhCDrs7TqtIDtlZjsp4Ag66q77ZaI7Ja07JqUOiB7MH0=' $why) "Your settings could not be copied: $why" }
            $autoOff = Set-AutoUpdateOff $config
        }

        $programs = [Environment]::GetFolderPath('Programs')
        if ($programs -and (Test-Path $programs)) {
            try {
                $shell = New-Object -ComObject WScript.Shell
                $startLink = $shell.CreateShortcut((Join-Path $programs 'HanjiDeck.lnk'))
                $startLink.TargetPath = $exe
                $startLink.WorkingDirectory = $app
                $startLink.Description = 'HanjiDeck agent'
                $startLink.Save()
                Write-Ok (Ko '7Iuc7J6RIOuplOuJtOyXkCDrhKPsl4jslrTsmpQgKOyWuOygnOuToCAiSGFuamlEZWNrIuydhCDqsoDsg4ntlbQg7LykIOyImCDsnojslrTsmpQp') 'Added to the Start Menu (search "HanjiDeck" to start it anytime)'
            } catch {
                $why = $_.Exception.Message
                Write-Caution (Ko '7Iuc7J6RIOuplOuJtCDrsJTroZwg6rCA6riw66W8IOunjOuTpOyngCDrqrvtlojslrTsmpQ6IHswfQ==' $why) "Could not create Start Menu shortcut: $why"
            }
        }

        $startup = [Environment]::GetFolderPath('Startup')
        Remove-Item (Join-Path $startup 'DeskAgent.lnk') -ErrorAction SilentlyContinue
        $shortcut = Join-Path $startup 'HanjiDeck.lnk'
        if ($NoAutostart) {
            if (Test-Path $shortcut) {
                Remove-Item $shortcut -Force
                Write-Info (Ko '7Iuc7J6RIO2UhOuhnOq3uOueqCDrsJTroZwg6rCA6riw66W8IOyngOyboOyWtOyalCAoLU5vQXV0b3N0YXJ0KS4=') 'Removed the Start-with-Windows shortcut (-NoAutostart).'
            }
        } else {
            Write-Step (Ko 'V2luZG93c+yZgCDtlajqu5gg7Iuc7J6R') 'Start with Windows'
            if (Read-YesNo (Ko 'V2luZG93c+yXkCDroZzqt7jsnbjtlaAg65WMIEhhbmppRGVja+ydhCDqsJnsnbQg7Lyk6rmM7JqUPw==') 'Start HanjiDeck when you sign in to Windows?') {
                $shell = New-Object -ComObject WScript.Shell
                $link = $shell.CreateShortcut($shortcut)
                $link.TargetPath = $exe
                $link.WorkingDirectory = $app
                $link.Description = 'HanjiDeck agent'
                $link.Save()
                Write-Ok (Ko '7Iuc7J6RIO2UhOuhnOq3uOueqOyXkCDrhKPsl4jslrTsmpQgKOyekeyXhSDqtIDrpqzsnpAg4oC6IOyLnOyekSDslbHsl5DshJwg64GMIOyImCDsnojslrTsmpQp') 'Added to the Startup folder (turn it off in Task Manager > Startup apps)'
            } elseif (Test-Path $shortcut) {
                Remove-Item $shortcut -Force
                Write-Info (Ko '7J6I642YIOyLnOyekSDtlITroZzqt7jrnqgg67CU66GcIOqwgOq4sOulvCDsp4Dsm6DslrTsmpQu') 'Removed the existing Start-with-Windows shortcut.'
            }
        }

        $phoneDone = $false
        if ($android -and -not $NoPhone) {
            Write-Step (Ko '7Y+wIOyVsQ==') 'Phone app'
            if (-not $adb) {
                Write-Caution (Ko 'YWRi6rCAIOyXhuyWtOyEnCDqsbTrhIjrm7DslrTsmpQu') 'Skipped: adb is not installed.'
            } elseif (Read-YesNo (Ko 'VVNC66GcIOyXsOqysO2VnCDtj7Dsl5AgSGFuamlEZWNrIOyVseydhCDsp4DquIgg7ISk7LmY7ZWg6rmM7JqUPw==') 'Install the HanjiDeck app on a phone connected over USB now?') {
                Write-Info @(
                    (Ko 'VVNCIOuUlOuyhOq5heydhCDtl4jsmqntlZwg7Lu07ZOo7YSw64qUIO2PsOydhCDsobDsooXtlaAg7IiYIOyeiOyWtOyalC4g64K0IOy7tO2TqO2EsOunjCDtl4jsmqntlZjqs6AsIOqwnOuwnOyekCDsmLXshZgg4oC6')
                    (Ko 'IlVTQiDrlJTrsoTquYUg6raM7ZWcIOyKueyduCDst6jshowi66GcIOyWuOygnOuToCDqsbDrkZgg7IiYIOyeiOyWtOyalC4=')
                ) @(
                    'USB debugging lets an allowed computer control the phone. Allow only your own computers; you can'
                    'revoke them under Developer options > "Revoke USB debugging authorisations".'
                )
                $policy = Get-UsbInstallPolicy $exe (Join-Path $temp 'ignored-usb-devices')
                if ($policy -and $policy.AgentBlocked) {
                    Write-Info (Ko '7JeQ7J207KCE7Yq46rCAIOydtCBQQ+yXkOyEnCDsi6TtlonrkJjsp4Ag7JWK7KeA66eMLCDslYTsp4Eg7ISk7KCV7J20IOyXhuyWtOyEnCDrrLTsi5ztlaAg6riw6riwIOyXhuydtCDtj7Ag7JWx7J2EIOyEpOy5mO2VtOyalC4=') 'The agent cannot run on this PC, but there are no settings yet, so no phone is ignored.'
                }
                $device = if ($policy) { Select-Phone $adb $policy.Ignored }
                else {
                    Write-Caution (Ko '7Y+wIOyVseydhCDqsbTrhIjrm7Dsl4jslrTsmpQ6IOydtCDsl5DsnbTsoITtirjqsIAg66y07Iuc7ZWgIFVTQiDquLDquLAg7ISk7KCV7J2EIOydveyngCDrqrvtlojslrTsmpQuIOyekOyEuO2eiDogezB9' "$($Site)#faq-phone") "Phone app skipped: this agent could not read the USB ignore settings. More: $($Site)#faq-phone"
                }
                if ($device) {
                    try {
                        $apk = Join-Path $temp "HanjiDeck-$ver.apk"
                        Get-Download "$base/HanjiDeck-$ver.apk" $apk
                        Assert-Checksum $apk $sums
                        $phoneDone = Install-PhoneApp $adb $apk $device -Older:$older
                    } catch {
                        $ko, $en = Split-Problem $_.Exception.Message
                        Write-Caution (Ko '7Y+wIOyVseydhCDqsbTrhIjrm7Dsl4jslrTsmpQ6IHswfQ==' $ko) "Phone app skipped: $en"
                    }
                }
            }
        }

        $blocked = $false
        if ($NoStart) {
            Write-Step (Ko '64GdICjsi6TtlontlZjsp4Ag7JWK7J2MKQ==') 'Done (not started)'
            Write-Info (Ko '7Iuk7ZaJOiB7MH0=' $exe) "Start it with $exe"
        } else {
            Write-Step (Ko 'SGFuamlEZWNrIOyLnOyekQ==') 'Starting HanjiDeck'
            try {
                Start-Process -FilePath $exe -WorkingDirectory $app -ErrorAction Stop
            } catch {
                $why = "$($_.Exception.Message)"
                $says = { param($code) $text = ([ComponentModel.Win32Exception]::new($code).Message).Trim().TrimEnd('.'); $text -and $why.Contains($text) }
                $appControl = & $says 4551
                $groupPolicy = & $says 1260
                if (-not ($appControl -or $groupPolicy)) { throw }
                $blocked = $true
                Write-Caution (Ko 'V2luZG93c+qwgCBIYW5qaURlY2suZXhlIOyLpO2WieydhCDrp4nslZjslrTsmpQ6IHswfQ==' $why) "Windows did not let HanjiDeck.exe start: $why"
                if ($appControl -and $smartAppControl -eq 1) {
                    Write-Caution @(
                        (Ko 'SGFuamlEZWNr7J2AIOyEpOy5mO2WiOyngOunjCwg7L2U65OcIOyEnOuqheydtCDsl4bslrTshJwg7Iqk66eI7Yq4IOyVsSDsu6jtirjroaTsnbQg7Iuk7ZaJ7J2EIOunieyVhOyalC4=')
                        (Ko '7JOw66Ck66m0IOyKpOuniO2KuCDslbEg7Luo7Yq466Gk7J2EIOq6vOyVvCDtlbTsmpQuIFdpbmRvd3Mg7KGw6rG06rO8IOuBhOuKlCDrsKnrspU6IHswfQ==' "$($Site)#faq-sac")
                        (Ko '64GE6riwIOyghOyXkCDqvK0gV2luZG93c+u2gO2EsCDsl4XrjbDsnbTtirjtlbQg7KO87IS47JqULiDsmIjsoIQg7YyQ7JeQ7IScIOuBhOuptCBQQ+ulvCDstIjquLDtmZTtlbTslbzrp4wg64uk7IucIOy8pCDsiJgg7J6I7Ja07JqULg==')
                    ) @(
                        'HanjiDeck is installed, but Smart App Control will not run it because the agent is not code-signed.'
                        "To use it, Smart App Control has to be off. Which Windows you need, and how: $($Site)#faq-sac"
                        'Update Windows before you turn it off: on an older version only resetting the PC can turn it back on.'
                    )
                } else {
                    Write-Caution @(
                        (Ko 'SGFuamlEZWNr7J2AIOyEpOy5mO2WiOyngOunjCwg7J20IFBD7J2YIOygleyxheydtCDsi6TtlonsnYQg7ZeI65297ZWY7KeAIOyViuyVhOyalC4g7ZqM7IKswrftlZnqtZAgUEPrnbzrqbQ=')
                        (Ko '6rSA66as7J6Q7JeQ6rKMIEhhbmppRGVjay5leGXrpbwg7ZeI7Jqp7ZW0IOuLrOudvOqzoCDtlbQg7KO87IS47JqULiDsnpDshLjtnog6IHswfQ==' "$($Site)#faq-sac")
                    ) @(
                        'HanjiDeck is installed, but a policy on this computer does not allow it to run. On a work or school'
                        "computer, ask its administrator to allow HanjiDeck.exe. More: $($Site)#faq-sac"
                    )
                }
            }
            $up = $false
            for ($i = 0; $i -lt 30 -and -not $up -and -not $blocked; $i++) {
                Start-Sleep -Milliseconds 700
                try { Invoke-RestMethod -UseBasicParsing "$SettingsUrl/api/alive" -TimeoutSec 2 | Out-Null; $up = $true } catch { }
            }
            if ($up -and $older -and -not $autoOff) { $autoOff = Set-AutoUpdateOff $config }
            if ($up) {
                Write-Ok (Ko 'SGFuamlEZWNr7J20IOy8nOyhjOyWtOyalC4g7ISk7KCV7J2AIOyVjOumvCDsmIHsl60g7JWE7J207L2Y7JeQ7IScIOyXtOyWtOyalA==') 'HanjiDeck is running: open its settings from the tray icon'
                try { Start-Process $exe -WorkingDirectory $app } catch { }
            } elseif ($blocked) {
            } elseif (-not (Test-Path $exe)) {
                Write-Caution (Ko '67Cx7Iug7J20IEhhbmppRGVjay5leGXrpbwg7KeA7Jq0IOqygyDqsJnslYTsmpQuIOuPhOybgOunkDogezB9' "$($Site)#faq-antivirus") "HanjiDeck.exe was removed, probably by an antivirus. Help: $($Site)#faq-antivirus"
            } else {
                $log = "$env:LOCALAPPDATA\HanjiDeck\agent.log"
                Write-Caution @(
                    (Ko '7JeQ7J207KCE7Yq46rCAIOydkeuLte2VmOyngCDslYrslYTsmpQuIOuhnOq3uDogezB9' $log)
                    (Ko '64+E7JuA66eQOiB7MH0=' "$($Site)#faq-start")
                ) @(
                    "The agent did not answer. Its log: $log"
                    "Help: $($Site)#faq-start"
                )
                if ($smartAppControl -eq 1) {
                    Write-Caution (Ko '7Iqk66eI7Yq4IOyVsSDsu6jtirjroaTsnbQg66eJ7JWY7J2EIOyImCDsnojslrTsmpQuIFdpbmRvd3Mg67O07JWIIOKAuiDslbEg67CPIOu4jOudvOyasOyggCDsu6jtirjroaTqs7wg7JyEIOqyveqzoOulvCDrtJAg7KO87IS47JqULg==') 'Smart App Control may have blocked it: see Windows Security > App & browser control, and the warning above.'
                }
            }
        }

        if ($older) {
            if ($autoOff) {
                Write-Ok @(
                    (Ko '7J6Q64+ZIOyXheuNsOydtO2KuOulvCDqu5DslrTsmpQu')
                    (Ko '7IOIIOuyhOyghOycvOuhnCDsmKwg65WM64qUIOyEpOyglSDssL0g66eoIOychOydmCDsl4XrjbDsnbTtirgg67KE7Yq87J2EIOuIhOultOqzoCwg7IS467aAIOyEpOyglSDigLog7JeF642w7J207Yq4IOuwjyDsoJXrs7Tsl5DshJwg4oCY7IOIIOuyhOyghCDsnpDrj5kg7ISk7LmY4oCZ64+EIOuLpOyLnCDsvJwg7KO87IS47JqULg==')
                ) @(
                    'Automatic updates are off.'
                    'To return to the new version, press Update at the top of the settings window, then turn "Install new releases automatically" back on under Settings > Updates and info.'
                )
            } else {
                Write-Caution @(
                    (Ko '7J6Q64+ZIOyXheuNsOydtO2KuOulvCDrgYTsp4Ag66q77ZaI7Ja07JqULiBIYW5qaURlY2vsnYQg7Lyc66m0IOqzpyDstZzsi6Ag67KE7KCE7Jy866GcIOuwlOuAlCDsiJgg7J6I7Ja07JqULg==')
                    (Ko '7J20IOuyhOyghOydhCDqs4Tsho0g7JOw66Ck66m0IOyEpOyglSDssL0g4oC6IOyEuOu2gCDshKTsoJUg4oC6IOyXheuNsOydtO2KuCDrsI8g7KCV67O07JeQ7IScIOKAmOyDiCDrsoTsoIQg7J6Q64+ZIOyEpOy5mOKAmeulvCDqurwg7KO87IS47JqULg==')
                ) @(
                    'Automatic updates could not be turned off: HanjiDeck may change to the latest version soon after it starts.'
                    'To stay on this version, turn off "Install new releases automatically" under Settings > Updates and info.'
                )
            }
        }

        Write-Step (Ko '7JWM7JWEIOuRkOuptCDsoovsnYAg6rKD') 'Good to know'
        if ($phoneDone -and $blocked) { Write-Info (Ko '7Y+wIOyVseydgCDshKTsuZjtlbQg65GQ7JeI7Ja07JqULiDsl5DsnbTsoITtirjqsIAg7J20IFBD7JeQ7IScIOyLpO2WieuQmOuptCDtjKjrhJDsnbQg65ag7JqULg==') 'The phone app is installed; the panel appears once the agent can run on this PC.' }
        elseif ($phoneDone) { Write-Info (Ko '7Y+w7J2EIOq9guyVhCDrkZDrqbQgSGFuamlEZWNr7J20IO2PsOydhCDquajsmrDqs6Ag7Yyo64SQ7J2EIOudhOybjOyalC4=') 'Keep the phone plugged in: HanjiDeck wakes it and opens the panel.' }
        elseif ($android -and -not $NoPhone) {
            Write-Info (Ko '7Y+wIOyVseydgCDrgpjspJHsl5A6IO2PsOydhCDqvYLqs6Ag7ISk7KCVIOKAuiDshLjrtoAg7ISk7KCVIOKAuiDquLDquLAg7Jew6rKwIOKAuiDquLDquLDsl5Ag7JWxIOyEpOy5mOulvCDriITrpbTqsbDrgpgsIOyEpOy5mCDsiqTtgazrpr3tirjrpbwg64uk7IucIOyLpO2Wie2VtOyalC4=') 'Phone app later: plug the phone in and use Settings > Phone connection > Install the phone app, or run setup again.'
        }
        if ($android) {
            Write-Info @(
                (Ko 'V2ktRmnroZzrp4wg7JO4IO2PsDog7Y+w7JeQ7IScIOumtOumrOyKpCDtjpjsnbTsp4DsnZgg7JWx7J2EIOyEpOy5mO2VnCDrkqQsIFBD7JeQ7ISc')
                (Ko '7ISk7KCVIOKAuiDquLDquLAg7Jew6rKwIOKAuiDsvIDsnbTruJQg7JeG7J20IOyXsOqysCDigLogV2ktRmnroZwg6riw6riwIO2OmOyWtOungeydhCDsl7Tqs6AgUVIg7L2U65Oc66W8IOywjeyWtOyalC4=')
            ) @(
                'Wi-Fi only: install the app from the release page on the phone, then on the computer open'
                'Settings > Phone connection > Connect without a cable > Pair a phone over Wi-Fi and scan the QR code.'
            )
        }
        if ($kind -ne 'android') {
            Write-Info @(
                (Ko '7JWE7J207Y+wOiDshKTsoJUg7LC9IOKAuiDshLjrtoAg7ISk7KCVIOKAuiDquLDquLAg4oC6IOyVhOydtO2PsCDsm7kg7JWx7JeQ7IScICfslYTsnbTtj7Ag7Jew6rKwJ+ydhCDriIzrn6zsmpQu')
                (Ko 'SGFuamlEZWNr7J20IOyeoOq5kCDri6Tsi5wg7Iuc7J6R7ZWcIOuSpCBRUiDsvZTrk5zqsIAg64KY7Jik66m0IOyVhOydtO2PsCDsubTrqZTrnbzroZwg7LCN7Ja07JqULiBQQ+yZgCDslYTsnbTtj7DsnYAg6rCZ7J2AIOqzteycoOq4sOyXkCDsl7DqsrDrj7wg7J6I7Ja07JW8IO2VtOyalC4=')
                (Ko '7JWE7J207Y+wIOyXsOqysCDsiJzshJw6IHswfQ==' "https://github.com/$Repo/blob/main/manual/04-connections.md")
            ) @(
                'iPhone: in the settings window open Settings > Device > iPhone web app and click "Connect an iPhone".'
                'HanjiDeck restarts for a moment, then shows a QR code: scan it with the iPhone camera. The PC and the iPhone must be on the same router.'
                "Connecting an iPhone, step by step (Korean): https://github.com/$Repo/blob/main/manual/04-connections.md"
            )
        }
        Write-Info @(
            (Ko 'V2ktRmkg7Jew6rKw7J2064KYIOyVhOydtO2PsCDsm7kg7JWx7J2EIOy8nOuptCBXaW5kb3dz6rCAIOuwqe2ZlOuyvSDtl4jsmqnsnYQg66y87Ja07JqULiDqsJzsnbgg64Sk7Yq47JuM7YGs66eMIO2XiOyaqe2VtCDso7zshLjsmpQu')
            (Ko '6re4IOyghOyXkOuKlCBIYW5qaURlY2vsnbQg7J20IFBDIOyViOyXkOyEnOunjCDsl7DqsrDsnYQg67Cb7JWE7JqULiDrsJTquaXqs7wg7KO86rOg67Cb64qUIOuqqOuToCDsl7DqsrA6IHswfQ==' "https://github.com/$Repo/blob/main/manual/11-privacy.md")
            $(if ($older) { (Ko '7ISk7LmY66W8IOqzoOy5mOugpOuptCDqsJnsnYAg67KE7KCE7J2EIOu2meyXrCDshKTsuZgg7Iqk7YGs66a97Yq466W8IOuLpOyLnCDsi6TtlontlbTsmpQuIOuyhOyghOydhCDrtpnsnbTsp4Ag7JWK7Jy866m0IOy1nOyLoCDrsoTsoITsnbQg7ISk7LmY64+87JqULg==') } else { (Ko '7JeF642w7J207Yq4OiBIYW5qaURlY2vsnYAg7ISk7KCV7JeQ7IScIOyKpOyKpOuhnCDsl4XrjbDsnbTtirjtlbTsmpQuIOyEpOy5mOulvCDqs6DsuZjroKTrqbQg7Ja47KCc65OgIOyEpOy5mCDsiqTtgazrpr3tirjrpbwg64uk7IucIOyLpO2Wie2VtOyalC4=') })
            (Ko '66y47KCc6rCAIOyDneq4sOuptDogezB9' "$($Site)#faq")
        ) @(
            'When you turn Wi-Fi or the iPhone web app on, Windows asks to let HanjiDeck through the firewall: allow Private networks only.'
            "Until then HanjiDeck only listens on this computer. Every connection it makes: https://github.com/$Repo/blob/main/manual/11-privacy.md"
            $(if ($older) { 'To repair it, run setup again with the same version. Without a version it installs the latest.' } else { 'Updates: HanjiDeck updates itself from Settings. Run setup again any time to repair it.' })
            "If something goes wrong: $($Site)#faq"
        )
        $uninstall = "irm https://raw.githubusercontent.com/$Repo/main/scripts/uninstall.ps1 | iex"
        Write-Info (Ko '7KeA7Jqw6riwOiB7MH0=' $uninstall) "Uninstall: $uninstall"
    } finally {
        Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

try {
    Install-HanjiDeck
    $global:LASTEXITCODE = 0
} catch {
    $ko, $en = Split-Problem $_.Exception.Message
    $issues = "https://github.com/$ReportsRepo/issues"
    Write-Host ''
    Write-Host (Ko '7ISk7LmY66W8IOupiOy3hOyWtOyalDogezB9' $ko) -ForegroundColor Red
    Write-Host "Setup stopped: $en" -ForegroundColor Red
    Write-Host (Ko '64+E7JuA66eQOiB7MH0gIMK3ICDsoJzrs7Q6IHsxfQ==' "$($Site)#faq" $issues) -ForegroundColor Red
    Write-Host "Help: $($Site)#faq  -  issues: $issues" -ForegroundColor Red
    if (-not (Test-Interactive)) { throw }
}
