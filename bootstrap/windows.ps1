#Requires -Version 5.1
# One-time Windows machine setup: package manager, tools, PS modules, then link dotfiles.

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$packagesFile = Join-Path $repoRoot 'bootstrap\packages\windows-scoop.txt'

function Ensure-Scoop {
    if (Get-Command scoop -ErrorAction SilentlyContinue) {
        Write-Host "Scoop already installed"
        return
    }

    Write-Host "Installing Scoop..."
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Invoke-RestMethod -Uri 'https://get.scoop.sh' | Invoke-Expression
}

function Install-ScoopPackages {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        Write-Warning "Package list not found: $Path"
        return
    }

    $packages = Get-Content $Path | Where-Object {
        $_ -and -not $_.StartsWith('#')
    }

    foreach ($pkg in $packages) {
        if ($pkg -eq 'scoop') { continue }

        Write-Host "Installing $pkg..."
        scoop install $pkg 2>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Failed to install $pkg (may already be installed or need a bucket)"
        }
    }
}

function Install-PowerShellModules {
    $modules = @('Terminal-Icons', 'PSFzf')
    foreach ($module in $modules) {
        if (Get-Module -ListAvailable -Name $module) {
            Write-Host "PS module already installed: $module"
            continue
        }

        Write-Host "Installing PS module: $module"
        Install-Module -Name $module -Scope CurrentUser -Force -AllowClobber -ErrorAction SilentlyContinue
    }
}

Write-Host "=== Windows bootstrap ==="
Write-Host ""

Ensure-Scoop
Install-ScoopPackages -Path $packagesFile
Install-PowerShellModules

Write-Host ""
Write-Host "=== Linking dotfiles ==="
& (Join-Path $repoRoot 'scripts\link.ps1')

Write-Host ""
Write-Host "Bootstrap complete."
Write-Host "Optional: install Lilex Nerd Font for WezTerm — https://github.com/ryanoasis/nerd-fonts/releases"
