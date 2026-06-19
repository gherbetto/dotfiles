# Shared helpers for deploying dotfiles on Linux.

get_dotfiles_root() {
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    dirname "$(dirname "$script_dir")"
}

get_shared_config_entries() {
    cat <<'EOF'
.wezterm.lua
.gitconfig
.config/starship.toml
EOF
}

get_linux_config_entries() {
    cat <<'EOF'
shell/bashrc
EOF
}

install_dotfile_link() {
    local repo_root="$1"
    local relative_path="$2"
    local source target target_parent target_name

    if [[ "$relative_path" == "shell/bashrc" ]]; then
        source="$repo_root/configs/shell/bashrc"
        target="$HOME/.bashrc.dotfiles"
    else
        source="$repo_root/configs/$relative_path"
        target="$HOME/$relative_path"
    fi

    if [[ ! -e "$source" ]]; then
        echo "Warning: source not found, skipping: $relative_path" >&2
        return 0
    fi

    target_parent="$(dirname "$target")"
    mkdir -p "$target_parent"

    if [[ -e "$target" || -L "$target" ]]; then
        rm -rf "$target"
    fi

    ln -sf "$source" "$target"
    if [[ "$relative_path" == "shell/bashrc" ]]; then
        echo "Linked: ~/.bashrc.dotfiles"
    else
        echo "Linked: ~/$relative_path"
    fi
}

setup_bashrc_hook() {
    local marker="# dotfiles"
    local hook='[ -f ~/.bashrc.dotfiles ] && source ~/.bashrc.dotfiles'
    local bashrc="$HOME/.bashrc"

    touch "$bashrc"

    if grep -Fq "$marker" "$bashrc"; then
        echo "bashrc hook already present"
        return 0
    fi

    {
        echo ""
        echo "$marker"
        echo "$hook"
    } >> "$bashrc"

    echo "Added dotfiles hook to ~/.bashrc"
}

deploy_gitconfig_local() {
    local repo_root="$1"
    local example="$repo_root/templates/gitconfig.local.example"
    local target="$HOME/.gitconfig.local"

    if [[ ! -f "$target" ]]; then
        cp "$example" "$target"
        echo "Created ~/.gitconfig.local from template (customize your editor path)"
    else
        echo "Kept existing ~/.gitconfig.local"
    fi
}
