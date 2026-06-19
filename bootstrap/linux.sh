#!/usr/bin/env bash
# One-time Linux machine setup: distro-aware package install, then link dotfiles.
# Supports Fedora/RHEL (dnf) and Debian/Ubuntu (apt).

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGES_DIR="$REPO_ROOT/bootstrap/packages"

install_fedora_packages() {
    local list="$PACKAGES_DIR/fedora.txt"
    echo "Installing Fedora packages via dnf..."

    sudo dnf install -y $(grep -v '^#' "$list" | grep -v '^$' | tr '\n' ' ')

    if ! command -v starship >/dev/null 2>&1; then
        echo "Installing starship..."
        curl -sS https://starship.rs/install.sh | sh -s -- -y
    fi

    if ! command -v fnm >/dev/null 2>&1; then
        echo "Installing fnm..."
        curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
    fi

    if ! command -v wezterm >/dev/null 2>&1; then
        echo "WezTerm not found. Install from: https://wezfurlong.org/wezterm/install/linux.html"
    fi
}

install_debian_packages() {
    local list="$PACKAGES_DIR/debian.txt"
    echo "Installing Debian/Ubuntu packages via apt..."

    sudo apt update
    sudo apt install -y $(grep -v '^#' "$list" | grep -v '^$' | tr '\n' ' ')

    if ! command -v starship >/dev/null 2>&1; then
        echo "Installing starship..."
        curl -sS https://starship.rs/install.sh | sh -s -- -y
    fi

    if ! command -v fnm >/dev/null 2>&1; then
        echo "Installing fnm..."
        curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
    fi

    if ! command -v wezterm >/dev/null 2>&1; then
        echo "WezTerm not found. Install from: https://wezfurlong.org/wezterm/install/linux.html"
    fi
}

if [[ ! -f /etc/os-release ]]; then
    echo "Cannot detect Linux distribution (/etc/os-release missing)" >&2
    exit 1
fi

# shellcheck disable=SC1091
source /etc/os-release

echo "=== Linux bootstrap ($PRETTY_NAME) ==="
echo ""

case "${ID:-}" in
    fedora|centos|rhel|rocky|almalinux)
        install_fedora_packages
        ;;
    debian|ubuntu|pop|linuxmint|elementary)
        install_debian_packages
        ;;
    *)
        echo "Unsupported distribution: ${ID:-unknown}" >&2
        echo "Supported: fedora, debian, ubuntu" >&2
        exit 1
        ;;
esac

echo ""
echo "=== Linking dotfiles ==="
bash "$REPO_ROOT/scripts/link.sh"

echo ""
echo "Bootstrap complete."
echo "Optional: install Lilex Nerd Font for WezTerm — https://github.com/ryanoasis/nerd-fonts/releases"
