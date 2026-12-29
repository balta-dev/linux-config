#!/bin/bash
# -----------------------------------
# linux-config/install.sh
# -----------------------------------
# Deja un Arch recién instalado como el mío:
#   1. instala los programas (pacman, AUR y Flatpak)
#   2. enlaza las configuraciones (zsh, kitty, mpv, wofi)
#   3. instala Oh My Zsh y sus plugins
#   4. copia los atajos de teclado de KDE
#
# Uso:  git clone https://github.com/balta-dev/linux-config.git ~/linux-config
#       ~/linux-config/install.sh            (todo)
#       ~/linux-config/install.sh --sin-paquetes   (solo configuraciones)
# -----------------------------------

set -e
DOTFILES_DIR="$HOME/linux-config"
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
PKG="$DOTFILES_DIR/packages"

echo "🚀 Instalando desde $DOTFILES_DIR..."

# -------------------------------
# 1. Programas
# -------------------------------
if [ "$1" != "--sin-paquetes" ]; then
    echo "📦 Programas oficiales (pacman)..."
    sudo pacman -Syu --needed - < "$PKG/pacman.txt"

    if ! command -v yay >/dev/null; then
        echo "📦 Instalando yay..."
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
    fi
    echo "📦 Programas del AUR (yay)..."
    yay -S --needed - < "$PKG/aur.txt" || echo "⚠️  Algunos del AUR fallaron, revisá arriba"

    if command -v flatpak >/dev/null && [ -s "$PKG/flatpak.txt" ]; then
        echo "📦 Flatpak..."
        flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
        xargs -a "$PKG/flatpak.txt" flatpak install -y flathub || true
    fi
fi

# -------------------------------
# 2. Configuraciones (symlinks)
# -------------------------------
enlazar() {  # enlazar <origen en el repo> <destino>
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        mv "$2" "$2.antes-de-linux-config"
        echo "   (guardé el $2 que había como $2.antes-de-linux-config)"
    fi
    mkdir -p "$(dirname "$2")"
    ln -sfn "$1" "$2"
    echo "✅ $2 → $1"
}

enlazar "$DOTFILES_DIR/.zshrc"        "$HOME/.zshrc"
enlazar "$DOTFILES_DIR/config/kitty"  "$HOME/.config/kitty"
enlazar "$DOTFILES_DIR/config/mpv"    "$HOME/.config/mpv"
enlazar "$DOTFILES_DIR/config/wofi"   "$HOME/.config/wofi"
enlazar "$DOTFILES_DIR/scripts/clean-arch.sh" "$HOME/.local/bin/arch-clean"

# -------------------------------
# 3. Oh My Zsh y plugins
# -------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "📦 Instalando Oh My Zsh..."
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
mkdir -p "$ZSH_CUSTOM/plugins"
[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] || git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
[ "$(basename "$SHELL")" = "zsh" ] || chsh -s "$(command -v zsh)"

# -------------------------------
# 4. Atajos de KDE (kitty, wofi, etc.)
# -------------------------------
mkdir -p "$HOME/.local/share/applications"
cp -n "$DOTFILES_DIR"/kde/applications/*.desktop "$HOME/.local/share/applications/"
if [ -f "$HOME/.config/kglobalshortcutsrc" ]; then
    cp "$HOME/.config/kglobalshortcutsrc" "$HOME/.config/kglobalshortcutsrc.antes-de-linux-config"
fi
cp "$DOTFILES_DIR/kde/kglobalshortcutsrc" "$HOME/.config/kglobalshortcutsrc"
echo "✅ Atajos de KDE copiados (se aplican al reiniciar la sesión)"

echo "🎉 ¡Listo! Cerrá sesión y volvé a entrar para que tome todo."
