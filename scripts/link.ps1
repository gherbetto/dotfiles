#Requires -Version 5.1
# Deploy dotfiles on Windows: symlinks configs into $HOME and writes the PowerShell profile stub.

$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\lib\link-common.ps1"

$repoRoot = Get-DotfilesRoot
Write-Host "Dotfiles root: $repoRoot"
Write-Host ""

foreach ($entry in (Get-SharedConfigEntries)) {
    Install-DotfileLink -RepoRoot $repoRoot -RelativePath $entry
}

foreach ($entry in (Get-WindowsConfigEntries)) {
    Install-DotfileLink -RepoRoot $repoRoot -RelativePath $entry
}

Deploy-PowerShellProfileStub -RepoRoot $repoRoot
Deploy-GitConfigLocal -RepoRoot $repoRoot

Write-Host ""
Write-Host "Done. Open a new terminal to load your configs."
