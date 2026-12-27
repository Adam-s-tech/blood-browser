#requires -Version 5.1
# SPDX-License-Identifier: AGPL-3.0-or-later
<#
.SYNOPSIS
  Kit de test Blood Browser (CLI Windows x64 experimentale) pour VM Windows jetable.

.DESCRIPTION
  Telecharge une release officielle epinglee depuis GitHub, verifie les SHA-256,
  installe le CLI natif dans le profil utilisateur, execute des commandes sur une
  page publique neutre (example.com) et produit un rapport lisible + une archive ZIP.

  A n'executer QUE dans une VM Windows x64 jetable, sans comptes ni secrets.
  Le binaire Blood Browser est experimental, non signe, et n'a pas fait l'objet
  d'un audit de securite.

.PARAMETER Version
  Tag de release a tester. Defaut : v0.1.8 (version de reference de l'analyse du 27/12/2026).

.PARAMETER OutputRoot
  Dossier des resultats. Defaut : <dossier du script>\resultats

.PARAMETER NonInteractive
  Ne pose pas la question de confirmation (pour un runner CI/GitHub Actions).

.PARAMETER KeepInstalled
  Ne pas tester la desinstallation en fin de parcours (le binaire reste installe).

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File .\test-blood-browser.ps1 -Version v0.1.8
#>
[CmdletBinding()]
param(
    [string]$Version = "v0.1.8",
    [string]$OutputRoot = "",
    [switch]$NonInteractive,
    [switch]$KeepInstalled
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

$ReleaseBase = "https://github.com/context-dot-dev/blood-browser/releases/download/$Version"
$ExpectedAssets = @("install.ps1", "SHA256SUMS", "NOTICES.txt", "blood-browser-windows-x64.exe")

function Write-Log {
    param([string]$Message)
    $line = "[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $Message
    Write-Host $line
    if ($script:JournalPath) { Add-Content -LiteralPath $script:JournalPath -Value $line -Encoding UTF8 }
}

function Get-CimSafe {
    param([string]$Class)
    try { return Get-CimInstance -ClassName $Class -ErrorAction Stop } catch { return $null }
}

# ---------------------------------------------------------------------------
# 0. Garde-fous
# ---------------------------------------------------------------------------
if ($env:OS -ne "Windows_NT") { throw "Ce kit doit etre execute sous Windows." }
if (-not [Environment]::Is64BitOperatingSystem -or $env:PROCESSOR_ARCHITECTURE -ne "AMD64") {
    throw "Ce kit exige Windows x64 (processus PowerShell 64 bits)."
}
if (-not $OutputRoot) { $OutputRoot = Join-Path $PSScriptRoot "resultats" }
$script:JournalPath = $null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$out = Join-Path $OutputRoot ("run-{0}-{1}" -f $Version, $stamp)
$downloads = Join-Path $out "telechargements"
New-Item -ItemType Directory -Force -Path $out, $downloads | Out-Null
$script:JournalPath = Join-Path $out "journal.txt"

$os = Get-CimSafe "Win32_OperatingSystem"
$cs = Get-CimSafe "Win32_ComputerSystem"
$cpu = Get-CimSafe "Win32_Processor" | Select-Object -First 1
$vmLabel = "inconnu"
if ($cs) { $vmLabel = ("{0} | {1}" -f $cs.Manufacturer, $cs.Model).Trim() }
$osLabel = [Environment]::OSVersion.VersionString
if ($os) { $osLabel = ("{0} {1} (build {2})" -f $os.Caption, $os.Version, $os.BuildNumber).Trim() }
$cpuLabel = $env:PROCESSOR_IDENTIFIER
if ($cpu) { $cpuLabel = "{0} ({1} coeurs logiques)" -f $cpu.Name, $cpu.NumberOfLogicalProcessors }

Write-Host ""
Write-Host "=== Test Blood Browser $Version — environnement jetable uniquement ===" -ForegroundColor Cyan
Write-Host "Machine : $vmLabel"
Write-Host "OS      : $osLabel"
Write-Host "CPU     : $cpuLabel"
Write-Host ""
Write-Host "AVERTISSEMENT : le binaire teste est experimental, non signe et sans audit de securite." -ForegroundColor Yellow
Write-Host "Utiliser uniquement une VM Windows x64 jetable, sans comptes, mots de passe ni donnees sensibles." -ForegroundColor Yellow
Write-Host ""

if (-not $NonInteractive) {
    $answer = Read-Host "Taper OUI pour continuer dans cette VM jetable"
    if ($answer -ne "OUI") { Write-Host "Test annule."; exit 3 }
}

Write-Log "Version cible : $Version"
Write-Log "Machine : $vmLabel"
Write-Log "OS : $osLabel"
Write-Log "CPU : $cpuLabel"
Write-Log "PowerShell : $($PSVersionTable.PSVersion)"
Write-Log "Dossier de resultats : $out"

# ---------------------------------------------------------------------------
# 1. Telechargement des fichiers de la release officielle
# ---------------------------------------------------------------------------
try {
    foreach ($asset in $ExpectedAssets) {
        $url = "$ReleaseBase/$asset"
        $dest = Join-Path $downloads $asset
        Write-Log "Telechargement : $url"
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $dest -Headers @{ "User-Agent" = "blood-browser-test-kit/1.0" }
        $sw.Stop()
        Write-Log ("  OK : {0} ({1:N0} octets en {2:N1} s)" -f $asset, (Get-Item -LiteralPath $dest).Length, $sw.Elapsed.TotalSeconds)
    }
} catch {
    Write-Log ("ECHEC du telechargement : " + $_.Exception.Message)
    exit 1
}

# ---------------------------------------------------------------------------
# 2. Verification SHA-256
# ---------------------------------------------------------------------------
$sums = @()
try { $sums = Get-Content -LiteralPath (Join-Path $downloads "SHA256SUMS") -Encoding UTF8 } catch { }
$hashFailures = 0
foreach ($asset in @("blood-browser-windows-x64.exe", "NOTICES.txt", "install.ps1")) {
    $file = Join-Path $downloads $asset
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    $escaped = [regex]::Escape($asset)
    $entry = $sums | Where-Object { $_ -match ("^\s*([0-9a-fA-F]{64})\s+\*?$escaped\s*$") } | Select-Object -First 1
    if ($entry) {
        $expected = ($entry -split "\s+")[0].Trim().ToLowerInvariant()
        if ($hash -eq $expected) {
            Write-Log "SHA-256 OK pour $asset : $hash"
        } else {
            Write-Log "SHA-256 INVALIDE pour $asset : attendu $expected, obtenu $hash"
            $hashFailures++
        }
    } else {
        Write-Log "SHA-256 : $asset absent de SHA256SUMS ; empreinte calculee : $hash"
        if ($asset -ne "install.ps1") { $hashFailures++ }
    }
}
if ($hashFailures -gt 0) {
    Write-Log "ECHEC : au moins une empreinte SHA-256 ne correspond pas. Arret du test."
    exit 1
}

# ---------------------------------------------------------------------------
# 3. Installation officielle (profil utilisateur, sans administrateur)
# ---------------------------------------------------------------------------
$installer = Join-Path $downloads "install.ps1"
$installDir = Join-Path $env:LOCALAPPDATA "Programs\Blood Browser"
$exe = Join-Path $installDir "blood-browser.exe"
$installLog = Join-Path $out "installation.log"
$winPs = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"

Write-Log "Installation via install.ps1 -FromDirectory ... -AddToPath"
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$oldEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
    $installLines = & $winPs -NoProfile -ExecutionPolicy Bypass -File $installer -FromDirectory $downloads -AddToPath 2>&1 | ForEach-Object { $_.ToString() }
    $installCode = $LASTEXITCODE
} catch {
    $installLines = @("ERREUR : " + $_.Exception.Message)
    $installCode = 1
}
$ErrorActionPreference = $oldEap
$sw.Stop()
$installText = ($installLines -join [Environment]::NewLine)
[System.IO.File]::WriteAllText($installLog, $installText, (New-Object System.Text.UTF8Encoding($false)))
Write-Log ("install.ps1 code {0} en {1:N1} s" -f $installCode, $sw.Elapsed.TotalSeconds)
foreach ($line in $installLines) { Write-Log ("  | " + $line) }

if ($installCode -ne 0 -or -not (Test-Path -LiteralPath $exe)) {
    Write-Log "ECHEC de l'installation : $exe introuvable ou code non nul."
    exit 1
}
$exeInfo = Get-Item -LiteralPath $exe
$exeHash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Log ("Binaire installe : {0} ({1:N0} octets, SHA-256 {2})" -f $exe, $exeInfo.Length, $exeHash)
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathEntryPresent = (($userPath -split ";") -contains $installDir)
Write-Log ("Entree PATH utilisateur presente : {0}" -f $pathEntryPresent)

# ---------------------------------------------------------------------------
# 4. Commandes de test
# ---------------------------------------------------------------------------
$results = New-Object System.Collections.ArrayList

function Invoke-BbCheck {
    param(
        [string]$Name,
        [string[]]$CliArgs,
        [string]$LogFile,
        [string]$ExpectText = "",
        [int]$MinLength = 0,
        [string]$ExpectFile = "",
        [byte[]]$ExpectMagic = $null,
        [bool]$Fatal = $true
    )
    $display = "blood-browser " + ($CliArgs -join " ")
    Write-Log "Commande : $display"
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $old = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = & $exe @CliArgs 2>&1 | ForEach-Object { $_.ToString() }
        $code = $LASTEXITCODE
    } catch {
        $lines = @("ERREUR : " + $_.Exception.Message)
        $code = 1
    }
    $ErrorActionPreference = $old
    $sw.Stop()
    $text = ($lines -join [Environment]::NewLine)
    $logPath = Join-Path $out $LogFile
    [System.IO.File]::WriteAllText($logPath, $text, (New-Object System.Text.UTF8Encoding($false)))

    $ok = ($code -eq 0)
    $details = New-Object System.Collections.ArrayList

    if ($ok -and $MinLength -gt 0) {
        if ($text.Length -lt $MinLength) {
            $ok = $false
            [void]$details.Add("sortie trop courte ($($text.Length) < $MinLength caracteres)")
        } else {
            [void]$details.Add("sortie non vide ($($text.Length) caracteres)")
        }
    }
    if ($ok -and $ExpectText) {
        if ($text -match [regex]::Escape($ExpectText)) {
            [void]$details.Add("texte attendu present")
        } else {
            $ok = $false
            [void]$details.Add("texte attendu absent : '$ExpectText'")
        }
    }
    if ($ExpectFile) {
        if (Test-Path -LiteralPath $ExpectFile) {
            $fi = Get-Item -LiteralPath $ExpectFile
            $size = $fi.Length
            $sigOk = $true
            if ($ExpectMagic -and $size -ge $ExpectMagic.Length) {
                $bytes = [System.IO.File]::ReadAllBytes($ExpectFile)
                for ($i = 0; $i -lt $ExpectMagic.Length; $i++) {
                    if ($bytes[$i] -ne $ExpectMagic[$i]) { $sigOk = $false; break }
                }
            } elseif ($ExpectMagic) {
                $sigOk = $false
            }
            if ($size -gt 0 -and $sigOk) {
                [void]$details.Add(("{0} octets, signature OK" -f $size))
            } else {
                $ok = $false
                [void]$details.Add(("{0} octets, signature invalide ou fichier vide" -f $size))
            }
        } else {
            $ok = $false
            [void]$details.Add("fichier de sortie absent")
        }
    }
    if ($code -ne 0) { [void]$details.Add("code de sortie $code") }

    $status = "PASS"
    if (-not $ok) { $status = "FAIL" }
    Write-Log ("  {0} (code {1}, {2:N0} ms) : {3}" -f $status, $code, $sw.Elapsed.TotalMilliseconds, ($details -join "; "))

    $obj = [PSCustomObject]@{
        test      = $Name
        commande  = $display
        code      = $code
        duree_ms  = [math]::Round($sw.Elapsed.TotalMilliseconds, 0)
        statut    = $status
        details   = ($details -join "; ")
        journal   = $LogFile
        fatal     = $Fatal
    }
    [void]$results.Add($obj)
}

Invoke-BbCheck -Name "version" -CliArgs @("version") -LogFile "version.txt" -ExpectText "blood-browser"
Invoke-BbCheck -Name "doctor" -CliArgs @("doctor") -LogFile "doctor.txt" -Fatal $false
Invoke-BbCheck -Name "html example.com" -CliArgs @("html", "https://example.com") -LogFile "html-example.txt" -ExpectText "Example Domain" -MinLength 200
Invoke-BbCheck -Name "text example.com" -CliArgs @("text", "https://example.com") -LogFile "text-example.txt" -ExpectText "documentation" -MinLength 100
Invoke-BbCheck -Name "markdown example.com" -CliArgs @("markdown", "https://example.com") -LogFile "markdown-example.md" -ExpectText "documentation" -MinLength 100

$pngPath = Join-Path $out "capture-example.png"
Invoke-BbCheck -Name "screenshot example.com" -CliArgs @("screenshot", "https://example.com", "-o", $pngPath) -LogFile "screenshot.txt" -ExpectFile $pngPath -ExpectMagic ([byte[]](0x89, 0x50, 0x4E, 0x47))

$pdfPath = Join-Path $out "exemple.pdf"
Invoke-BbCheck -Name "pdf example.com" -CliArgs @("pdf", "https://example.com", "-o", $pdfPath) -LogFile "pdf.txt" -ExpectFile $pdfPath -ExpectMagic ([byte[]](0x25, 0x50, 0x44, 0x46))

# ---------------------------------------------------------------------------
# 5. Desinstallation (sauf -KeepInstalled)
# ---------------------------------------------------------------------------
$uninstallStatus = "non testee (binaire conserve)"
$uninstallDetail = ""
if (-not $KeepInstalled) {
    Write-Log "Test de desinstallation (suppression du dossier et de l'entree PATH utilisateur)..."
    $uErrors = New-Object System.Collections.ArrayList
    try {
        if (Test-Path -LiteralPath $installDir) {
            Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction Stop
        }
    } catch {
        [void]$uErrors.Add("suppression du dossier impossible : " + $_.Exception.Message)
    }
    if (Test-Path -LiteralPath $installDir) { [void]$uErrors.Add("dossier d'installation toujours present") }
    try {
        $curUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($curUserPath) {
            $rawEntries = @($curUserPath -split ";" | Where-Object { $_ })
            $filtered = @($rawEntries | Where-Object { $_.TrimEnd("\") -ne $installDir.TrimEnd("\") })
            if ($filtered.Count -ne $rawEntries.Count) {
                [Environment]::SetEnvironmentVariable("Path", ($filtered -join ";"), "User")
            }
        }
    } catch {
        [void]$uErrors.Add("nettoyage du PATH impossible : " + $_.Exception.Message)
    }
    $afterPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (($afterPath -split ";") -contains $installDir) { [void]$uErrors.Add("entree PATH toujours presente") }
    if ($uErrors.Count -eq 0) {
        $uninstallStatus = "OK"
        $uninstallDetail = "dossier supprime, entree PATH retiree"
    } else {
        $uninstallStatus = "FAIL"
        $uninstallDetail = ($uErrors -join " ; ")
    }
    Write-Log ("Desinstallation : {0} ({1})" -f $uninstallStatus, $uninstallDetail)
}

# ---------------------------------------------------------------------------
# 6. Rapport
# ---------------------------------------------------------------------------
$fatalFails = @($results | Where-Object { $_.fatal -and $_.statut -ne "PASS" })
$overall = "PASS"
if ($fatalFails.Count -gt 0 -or $uninstallStatus -eq "FAIL") { $overall = "FAIL" }

$summary = [PSCustomObject]@{
    version_tested   = $Version
    date             = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    machine          = $vmLabel
    os               = $osLabel
    cpu              = $cpuLabel
    powershell       = $PSVersionTable.PSVersion.ToString()
    install_dir      = $installDir
    exe_size_bytes   = $exeInfo.Length
    exe_sha256       = $exeHash
    path_entry_added = $pathEntryPresent
    uninstall_status = $uninstallStatus
    uninstall_details = $uninstallDetail
    overall          = $overall
    tests            = @($results)
}
[System.IO.File]::WriteAllText((Join-Path $out "rapport.json"), ($summary | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))

$md = New-Object System.Collections.ArrayList
[void]$md.Add("# Rapport de test Blood Browser $Version")
[void]$md.Add("")
[void]$md.Add("- **Date :** " + (Get-Date).ToString("dd/MM/yyyy HH:mm:ss"))
[void]$md.Add("- **Machine :** " + $vmLabel)
[void]$md.Add("- **OS :** " + $osLabel)
[void]$md.Add("- **CPU :** " + $cpuLabel)
[void]$md.Add("- **PowerShell :** " + $PSVersionTable.PSVersion)
[void]$md.Add("- **Binaire :** ``" + $exe + "`` (" + $exeInfo.Length + " octets, SHA-256 ``" + $exeHash + "``)")
[void]$md.Add("- **Desinstallation :** " + $uninstallStatus + $(if ($uninstallDetail) { " — " + $uninstallDetail } else { "" }))
[void]$md.Add("- **Verdict : " + $overall + "**")
[void]$md.Add("")
[void]$md.Add("| Test | Commande | Code | Duree (ms) | Statut | Details |")
[void]$md.Add("|---|---|---:|---:|---|---|")
foreach ($r in $results) {
    [void]$md.Add(("| {0} | `{1}` | {2} | {3} | {4} | {5} |" -f $r.test, $r.commande, $r.code, $r.duree_ms, $r.statut, $r.details))
}
[void]$md.Add("")
[void]$md.Add("Les durees incluent le reseau et ne constituent pas un benchmark.")
[void]$md.Add("")
[void]$md.Add("Fichiers de sortie : ``html-example.txt``, ``text-example.txt``, ``markdown-example.md``, ``capture-example.png``, ``exemple.pdf``, ``doctor.txt``, ``installation.log``, ``journal.txt``.")
$mdText = ($md -join [Environment]::NewLine) + [Environment]::NewLine
[System.IO.File]::WriteAllText((Join-Path $out "rapport.md"), $mdText, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ""
Write-Host ("=== Verdict : {0} ===" -f $overall) -ForegroundColor $(if ($overall -eq "PASS") { "Green" } else { "Red" })
Write-Host ("Rapport : " + (Join-Path $out "rapport.md"))
Write-Host ("Journal : " + $script:JournalPath)
if ($KeepInstalled) {
    Write-Host "Le binaire reste installe dans : $installDir (VM jetable)."
    Write-Host "Desinstallation manuelle : supprimer ce dossier puis retirer l'entree PATH utilisateur."
} else {
    Write-Host "Le binaire a ete desinstalle a la fin du test."
}

try {
    $zip = Join-Path $OutputRoot ("resultats-test-{0}-{1}.zip" -f $Version, $stamp)
    # On n'archive pas le sous-dossier telechargements (binaire ~39 Mo inutile pour le rapport).
    $toZip = @(Get-ChildItem -LiteralPath $out -File | Select-Object -ExpandProperty FullName)
    Compress-Archive -Path $toZip -DestinationPath $zip -Force
    Write-Host ("Archive a renvoyer : " + $zip) -ForegroundColor Cyan
} catch {
    Write-Host ("Impossible de creer l'archive ZIP : " + $_.Exception.Message) -ForegroundColor Yellow
}

if ($overall -ne "PASS") { exit 2 }
exit 0
