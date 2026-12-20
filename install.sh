#!/usr/bin/env bash
# Instala y enlaza (symlink) las configs de zsh, oh-my-zsh, fzf, yazi e iTerm2 en macOS
# (Apple Silicon o Intel). Se puede ejecutar varias veces sin problema.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ITERM_GUID="422596F7-D9E2-4F22-AAEF-6576493438CC" # Guid de iterm2/Tools-Configuration.json

[ "$(uname -s)" = "Darwin" ] || { echo "Este script es solo para macOS." >&2; exit 1; }

backup_link() { # origen destino
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak.$(date +%s)"; fi
  ln -sfn "$1" "$2"; echo "link: $2 -> $1"
}

# 1. Homebrew (y lo carga en esta sesión: el instalador no lo agrega al PATH)
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [ -x "$b" ] && { eval "$("$b" shellenv)"; break; }
done
command -v brew >/dev/null || { echo "No se encontró brew tras instalarlo." >&2; exit 1; }

# 2. Paquetes y fuentes (Brewfile). iTerm2 solo si no existe (evita conflicto con una instalación manual)
brew bundle --file="$REPO/Brewfile"
[ -d /Applications/iTerm.app ] || brew install --cask iterm2

# La fuente del perfil de iTerm2 (D2KodingLigatureNFM) debe existir; si no, los íconos de yazi se ven como cuadritos
if ! ls "$HOME/Library/Fonts"/D2KodingLigatureNerdFontMono-Regular.ttf /Library/Fonts/D2KodingLigatureNerdFontMono-Regular.ttf >/dev/null 2>&1; then
  echo "AVISO: no se encontró la fuente 'D2KodingLigature Nerd Font Mono'. En iTerm2 elige otra fuente" >&2
  echo "       terminada en 'Nerd Font Mono' en Settings > Profiles > Tools-Configuration > Text > Font." >&2
fi

# 3. oh-my-zsh y plugins
[ -d "$HOME/.oh-my-zsh" ] || RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
for p in zsh-autosuggestions zsh-completions; do
  [ -d "$ZSH_CUSTOM/plugins/$p" ] || git clone "https://github.com/zsh-users/$p" "$ZSH_CUSTOM/plugins/$p"
done

# 4. Enlaces de configuración
backup_link "$REPO/zsh/zshrc"    "$HOME/.zshrc"
backup_link "$REPO/zsh/zprofile" "$HOME/.zprofile"
backup_link "$REPO/yazi"         "$HOME/.config/yazi"

# 5. Perfil de iTerm2 (fuente Nerd Font para los íconos de yazi, colores, tamaño) y perfil por defecto
DYN="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
mkdir -p "$DYN"
cp "$REPO/iterm2/Tools-Configuration.json" "$DYN/Tools-Configuration.json"
echo "iTerm2: perfil 'Tools-Configuration' copiado a $DYN"
if pgrep -xq iTerm2; then
  echo "iTerm2 está abierto: elige el perfil 'Tools-Configuration' en Settings > Profiles > Other Actions > Set as Default."
else
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$ITERM_GUID"
  echo "iTerm2: 'Tools-Configuration' quedó como perfil por defecto."
fi

# 6. zsh como shell por defecto
if [ "$(dscl . -read "/Users/$USER" UserShell | awk '{print $2}')" != "/bin/zsh" ]; then
  chsh -s /bin/zsh
fi

echo "Listo. Abre una nueva ventana de iTerm2 (o: source ~/.zshrc)."
