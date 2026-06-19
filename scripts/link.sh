#!/usr/bin/env bash
# Deploy dotfiles on Linux: symlinks configs into $HOME and hooks ~/.bashrc.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/link-common.sh
source "$SCRIPT_DIR/lib/link-common.sh"

repo_root="$(get_dotfiles_root)"
echo "Dotfiles root: $repo_root"
echo ""

while IFS= read -r entry; do
    [[ -z "$entry" ]] && continue
    install_dotfile_link "$repo_root" "$entry"
done < <(get_shared_config_entries)

while IFS= read -r entry; do
    [[ -z "$entry" ]] && continue
    install_dotfile_link "$repo_root" "$entry"
done < <(get_linux_config_entries)

setup_bashrc_hook
deploy_gitconfig_local "$repo_root"

echo ""
echo "Done. Open a new terminal or run: source ~/.bashrc"
