# Builds Luna from source on Windows and runs the NSIS installer.
#
# Usage:  powershell -ExecutionPolicy Bypass -File install.ps1 [-Force]
#   -Force   run the installer even if Luna is already installed
#
# Exit codes:
#   0  installed
#   1  error (message printed)
#   2  Luna already installed; rerun with -Force to reinstall
param([switch]$Force)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

function Fail([string]$Message) {
    Write-Error $Message
    exit 1
}

function Find-LunaInstall {
    $keys = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($k in $keys) {
        $hit = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -like 'Luna*' } |
            Select-Object -First 1
        if ($hit) { return $hit }
    }
    return $null
}

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Fail 'Node.js is required. Install the LTS version from https://nodejs.org and rerun.'
}
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Fail 'npm not found. Reinstall Node.js and rerun.'
}

$existing = Find-LunaInstall
if ($existing -and -not $Force) {
    Write-Host "Luna already installed at: $($existing.InstallLocation)"
    Write-Host 'Rerun with -Force to reinstall.'
    exit 2
}

Set-Location -LiteralPath (Join-Path $PSScriptRoot 'desktop')

Write-Host '==> npm install'
npm install
if ($LASTEXITCODE -ne 0) { Fail "npm install failed (exit $LASTEXITCODE)." }

Write-Host '==> npm run dist'
npm run dist
if ($LASTEXITCODE -ne 0) { Fail "npm run dist failed (exit $LASTEXITCODE)." }

$installer = Get-ChildItem -Path 'dist\*Setup*.exe' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
if (-not $installer) { Fail 'No *Setup*.exe found in desktop\dist after build.' }

Write-Host "==> Running installer: $($installer.Name)"
# Do not use -Wait: the oneClick installer may launch Luna when it finishes,
# and -Wait would hang until Luna quits.
$p = Start-Process -FilePath $installer.FullName -PassThru
$p.WaitForExit()
if ($p.ExitCode -ne 0) { Fail "Installer exited with code $($p.ExitCode)." }

# Verify by registry, not only by exit code.
$installed = Find-LunaInstall
if (-not $installed) { Fail 'Installer finished but no Luna entry was found in the uninstall registry.' }

Write-Host "==> Done. Luna installed at: $($installed.InstallLocation)"
exit 0
