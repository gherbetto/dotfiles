# Bootstrap

Run these scripts **once** when setting up a new machine. They install packages and tools, then call `scripts/link` to deploy your configs.

| Platform | Command |
|----------|---------|
| Windows  | `pwsh -File bootstrap/windows.ps1` |
| Linux    | `bash bootstrap/linux.sh` |

## What bootstrap does

- Installs CLI tools (git, starship, wezterm, fnm, fzf, neovim, etc.)
- On Windows: installs Scoop packages and PowerShell modules (Terminal-Icons, PSFzf)
- On Linux: detects your distro (Fedora or Debian/Ubuntu) and uses the right package manager
- Runs `scripts/link` to symlink configs into `$HOME`

## After bootstrap

When you change configs in this repo, re-deploy with:

```bash
# Windows
pwsh -File scripts/link.ps1

# Linux
bash scripts/link.sh
```

You do **not** need to run bootstrap again unless you're on a fresh machine.
