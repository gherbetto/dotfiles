# Icons
Import-Module -Name Terminal-Icons -ErrorAction SilentlyContinue

# PSReadLine
Set-PSReadLineOption -PredictionSource History -ErrorAction SilentlyContinue

# Fzf
Import-Module PSFzf -ErrorAction SilentlyContinue
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+f' -PSReadlineChordReverseHistory 'Ctrl+r' -ErrorAction SilentlyContinue

# Aliases
Set-Alias vim nvim -ErrorAction SilentlyContinue
Set-Alias ll ls -ErrorAction SilentlyContinue
Set-Alias g git -ErrorAction SilentlyContinue
Set-Alias grep findstr -ErrorAction SilentlyContinue

# Starship prompt (uses ~/.config/starship.toml by default)
Invoke-Expression (&starship init powershell)

# Node version manager
fnm env --use-on-cd | Out-String | Invoke-Expression
