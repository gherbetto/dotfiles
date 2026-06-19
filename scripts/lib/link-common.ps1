# Shared helpers for deploying dotfiles on Windows.

function Get-DotfilesRoot {
    $scriptsDir = Split-Path -Parent $PSScriptRoot
    return Split-Path -Parent $scriptsDir
}

function Get-SharedConfigEntries {
    return @(
        '.wezterm.lua',
        '.gitconfig',
        '.config/starship.toml'
    )
}

function Get-WindowsConfigEntries {
    return @(
        '.config/powershell/user_profile.ps1',
        '.config/whkdrc',
        '.config/yasb',
        '.config/komorebi-ui',
        '.config/scoop'
    )
}

function Install-DotfileLink {
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [Parameter(Mandatory = $true)][string]$RelativePath
    )

    $source = Join-Path $RepoRoot "configs\$($RelativePath -replace '/', '\')"
    $target = Join-Path $HOME ($RelativePath -replace '/', '\')

    if (-not (Test-Path $source)) {
        Write-Warning "Source not found, skipping: $RelativePath"
        return
    }

    $targetParent = Split-Path -Parent $target
    if ($targetParent -and -not (Test-Path $targetParent)) {
        New-Item -ItemType Directory -Path $targetParent -Force | Out-Null
    }

    if (Test-Path $target) {
        $existing = Get-Item $target -Force
        if ($existing.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            Remove-Item $target -Force -Recurse
        }
        elseif ($existing.PSIsContainer) {
            Remove-Item $target -Force -Recurse
        }
        else {
            Remove-Item $target -Force
        }
    }

    $sourceItem = Get-Item $source -Force

    try {
        if ($sourceItem.PSIsContainer) {
            New-Item -ItemType SymbolicLink -Path $target -Target $sourceItem.FullName | Out-Null
        }
        else {
            New-Item -ItemType SymbolicLink -Path $target -Target $sourceItem.FullName | Out-Null
        }
        Write-Host "Linked: ~/$($RelativePath -replace '\\', '/')"
        return
    }
    catch {
        Write-Warning "Symlink failed for $RelativePath ($($_.Exception.Message))."
    }

    if ($sourceItem.PSIsContainer) {
        cmd /c mklink /J "$target" "$($sourceItem.FullName)" 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Junction: ~/$($RelativePath -replace '\\', '/')"
            return
        }
        Write-Warning "Junction failed for $RelativePath. Falling back to copy."
    }
    else {
        try {
            New-Item -ItemType HardLink -Path $target -Target $sourceItem.FullName | Out-Null
            Write-Host "Hard link: ~/$($RelativePath -replace '\\', '/')"
            return
        }
        catch {
            Write-Warning "Hard link failed for $RelativePath. Falling back to copy."
        }
    }

    if ($sourceItem.PSIsContainer) {
        Copy-Item $source $target -Recurse -Force
    }
    else {
        Copy-Item $source $target -Force
    }
    Write-Host "Copied: ~/$($RelativePath -replace '\\', '/')"
}

function Deploy-PowerShellProfileStub {
    param([Parameter(Mandatory = $true)][string]$RepoRoot)

    $stubSource = Join-Path $RepoRoot 'templates\powershell-profile.stub.ps1'
    $profilePath = $PROFILE.CurrentUserCurrentHost
    $profileDir = Split-Path -Parent $profilePath

    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }

    Copy-Item $stubSource $profilePath -Force
    Write-Host "Deployed PowerShell profile stub: $profilePath"
}

function Deploy-GitConfigLocal {
    param([Parameter(Mandatory = $true)][string]$RepoRoot)

    $example = Join-Path $RepoRoot 'templates\gitconfig.local.example'
    $target = Join-Path $HOME '.gitconfig.local'

    if (-not (Test-Path $target)) {
        Copy-Item $example $target -Force
        Write-Host "Created ~/.gitconfig.local from template (customize your editor path)"
    }
    else {
        Write-Host "Kept existing ~/.gitconfig.local"
    }
}
