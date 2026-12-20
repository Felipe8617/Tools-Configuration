# Tools-Configuration

Configuración de terminal para macOS (Apple Silicon o Intel):

| Herramienta | Qué aporta |
|---|---|
| **zsh + oh-my-zsh** | Tema `robbyrussell`; plugins `git`, `zsh-autosuggestions` y `zsh-completions`; alias `k_*` para kubectl |
| **fzf** | Búsqueda difusa: `Ctrl+R` (historial), `Ctrl+T` (archivos), `Alt+C` (directorios) |
| **yazi** | Explorador de archivos en la terminal, tema `catppuccin-macchiato`; se abre con `y` |
| **iTerm2** | Perfil `Tools-Configuration`: fuente D2KodingLigature Nerd Font Mono 18, colores y ventana de 128×32 |
| **Nerd Fonts** | Fuentes con íconos; sin ellas, yazi muestra cuadritos en vez de íconos |

Hay dos formas de instalarla:

- **[Opción A](#opción-a-instalación-automática):** un script lo hace todo. Toma entre 10 y 20 minutos, casi todo en descargas.
- **[Opción B](#opción-b-instalación-manual-paso-a-paso):** los mismos pasos, ejecutados a mano uno por uno.

Las dos dejan el mismo resultado. Al final, revisa la [verificación](#verificación).

---

## Requisitos

- macOS con conexión a internet y una cuenta de usuario con permisos de administrador (Homebrew pide la contraseña).
- Ejecuta los comandos en la app **Terminal** (Aplicaciones > Utilidades > Terminal), no en iTerm2. Así el paso del perfil de iTerm2 funciona sin tener que cerrarlo.

---

## Opción A: instalación automática

### A1. Instalar las herramientas de línea de comandos de Apple (incluyen `git`)

```bash
xcode-select --install
```

Se abre una ventana: pulsa **Instalar** y **espera a que termine** (puede tardar varios minutos) antes de seguir. Si responde `Command line tools are already installed`, ya las tienes; sigue al paso A2.

### A2. Clonar el repositorio

```bash
git clone https://github.com/Felipe8617/Tools-Configuration.git ~/Tools-Configuration
cd ~/Tools-Configuration
```

> Los symlinks apuntan a esta carpeta. No la borres ni la muevas después de instalar.

### A3. Ejecutar el instalador

```bash
./install.sh
```

El script pide tu contraseña de macOS una o dos veces: para Homebrew y, si tu shell no es zsh, para cambiarlo. Se puede ejecutar de nuevo sin problema. Hace exactamente lo que se describe en la [Opción B](#opción-b-instalación-manual-paso-a-paso), pasos B3 a B9.

Al final debe mostrar `Listo. Abre una nueva ventana de iTerm2`. Si aparece una línea que empieza con `AVISO:` o un error, busca el mensaje en [Solución de problemas](#solución-de-problemas).

### A4. Abrir iTerm2

Cierra la Terminal, abre **iTerm2** y continúa en la [verificación](#verificación).

---

## Opción B: instalación manual, paso a paso

### B1. Instalar las herramientas de línea de comandos de Apple (incluyen `git`)

```bash
xcode-select --install
```

Pulsa **Instalar** en la ventana que aparece y **espera a que termine** antes de seguir. Si responde `Command line tools are already installed`, ya las tienes.

### B2. Clonar el repositorio

```bash
git clone https://github.com/Felipe8617/Tools-Configuration.git ~/Tools-Configuration
cd ~/Tools-Configuration
```

> Ejecuta el resto de los pasos **en esta misma ventana y dentro de `~/Tools-Configuration`**. Los symlinks apuntan a esta carpeta: no la borres ni la muevas después de instalar.

### B3. Instalar Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

> Si ya tienes Homebrew (`brew --version` responde), salta este paso.

Después, carga Homebrew en la sesión actual, porque el instalador no lo hace solo. Ejecuta **solo la línea que corresponde a tu Mac**. Si no sabes cuál tienes, `uname -m` responde `arm64` en Apple Silicon y `x86_64` en Intel.

```bash
# Mac con Apple Silicon (M1, M2, M3, M4...)
eval "$(/opt/homebrew/bin/brew shellenv)"
```

```bash
# Mac con Intel
eval "$(/usr/local/bin/brew shellenv)"
```

Comprueba que funciona:

```bash
brew --version
```

### B4. Instalar paquetes y fuentes

```bash
brew bundle --file=Brewfile
```

Puede tardar entre 5 y 15 minutos. Instala lo que está en el [`Brewfile`](Brewfile):

- `fzf`, `yazi`, `jq`, `kubernetes-cli` (kubectl)
- Dependencias de yazi: `ffmpeg`, `sevenzip`, `poppler`, `fd`, `ripgrep`, `zoxide`, `resvg`, `imagemagick`
- Fuentes: `font-d2coding-nerd-font`, `font-hack-nerd-font`

Instala iTerm2 solo si todavía no lo tienes:

```bash
[ -d /Applications/iTerm.app ] || brew install --cask iterm2
```

### B5. Instalar oh-my-zsh y sus plugins

```bash
RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-completions     ~/.oh-my-zsh/custom/plugins/zsh-completions
```

> Si `~/.oh-my-zsh` ya existe, salta el primer comando. Si un plugin ya existe, `git clone` avisa que la carpeta existe; puedes ignorarlo.

### B6. Respaldar la configuración actual

Este paso renombra tus archivos actuales a `*.bak.<timestamp>`. Si un archivo no existe, no pasa nada.

```bash
TS=$(date +%s)
for f in ~/.zshrc ~/.zprofile ~/.config/yazi; do
  if [ -e "$f" ] && [ ! -L "$f" ]; then mv "$f" "$f.bak.$TS" && echo "respaldo: $f.bak.$TS"; fi
done
```

### B7. Enlazar la configuración del repositorio

```bash
mkdir -p ~/.config
ln -sfn "$PWD/zsh/zshrc"    ~/.zshrc
ln -sfn "$PWD/zsh/zprofile" ~/.zprofile
ln -sfn "$PWD/yazi"         ~/.config/yazi
```

### B8. Instalar el perfil de iTerm2 y dejarlo por defecto

El perfil usa la fuente **D2KodingLigature Nerd Font Mono 18**, que se instaló en el paso B4. Copia el perfil a la carpeta donde iTerm2 carga los perfiles dinámicos:

```bash
mkdir -p ~/Library/Application\ Support/iTerm2/DynamicProfiles
cp iterm2/Tools-Configuration.json ~/Library/Application\ Support/iTerm2/DynamicProfiles/
```

Para dejarlo como perfil por defecto, elige **una** de estas dos formas:

- **Por comando**, con iTerm2 cerrado. Si está abierto, ciérralo con `Cmd+Q` antes:

  ```bash
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "422596F7-D9E2-4F22-AAEF-6576493438CC"
  ```

- **Desde iTerm2:** abre iTerm2 > **Settings** (`Cmd+,`) > **Profiles**, selecciona `Tools-Configuration` y pulsa **Other Actions… > Set as Default**.

> Si después de usar el comando abres iTerm2 y el perfil por defecto no es `Tools-Configuration`, usa la forma desde iTerm2. Funciona siempre.

### B9. Usar zsh como shell por defecto

```bash
[ "$(dscl . -read /Users/$USER UserShell | awk '{print $2}')" = "/bin/zsh" ] || chsh -s /bin/zsh
```

### B10. Abrir iTerm2

Cierra la Terminal y abre **iTerm2**.

---

## Verificación

En una ventana **nueva** de iTerm2, ejecuta:

```bash
# 1. El shell es zsh
echo $SHELL                                   # → /bin/zsh

# 2. La configuración es un symlink al repositorio
ls -l ~/.zshrc ~/.zprofile ~/.config/yazi     # → ... -> ~/Tools-Configuration/...

# 3. Todos los paquetes del Brewfile están instalados
brew bundle check --file="$HOME/Tools-Configuration/Brewfile"   # → The Brewfile's dependencies are satisfied.

# 4. Las herramientas responden
fzf --version && yazi --version && kubectl version --client
```

Revisa también esto a mano:

| Prueba | Resultado esperado |
|---|---|
| Mirar el prompt | `➜  carpeta` en verde y, dentro de un repo git, `git:(rama)` |
| Escribir el comienzo de un comando ya usado | Aparece una sugerencia en gris; `→` la acepta |
| Pulsar `Ctrl+R` | Se abre fzf para buscar en el historial |
| Escribir `y` y pulsar Enter | Se abre yazi con colores catppuccin y **un ícono junto a cada archivo**; `q` sale |
| iTerm2 > Settings > Profiles | `Tools-Configuration` marcado como perfil por defecto (★) |

---

## Configuración adicional (opcional)

### Íconos en la terminal de VS Code

La terminal integrada de VS Code no usa el perfil de iTerm2. Para ver los íconos de yazi ahí:

1. En VS Code, pulsa `Cmd+Shift+P` y ejecuta **Preferences: Open User Settings (JSON)**.
2. Agrega esta línea dentro de las llaves `{ }` y guarda:

   ```json
   "terminal.integrated.fontFamily": "'Hack Nerd Font Mono', 'Hack Nerd Font'",
   ```

3. Abre una terminal nueva en VS Code.

### Prompt alternativo con fecha y contexto de kubectl

El prompt activo es el del tema `robbyrussell`. Para cambiarlo por `[19/12/26  3:45:10] (☸️ contexto) carpeta %`:

1. Abre `~/Tools-Configuration/zsh/zshrc`.
2. Busca y descomenta, quitando el `# ` inicial, estas dos líneas:

   ```bash
   # setopt PROMPT_SUBST
   # PROMPT='%F{yellow}[%D{%f/%m/%y} %D{%L:%M:%S}]%f ...'
   ```

3. Recarga la configuración: `source ~/.zshrc`

### Personalizar yazi

El repositorio solo define el tema de yazi. Las opciones y los atajos son los de fábrica de la versión instalada, así que se actualizan con yazi. Para cambiar algo, crea `~/Tools-Configuration/yazi/yazi.toml` o `keymap.toml` **solo con las claves que cambies**. Las opciones y atajos disponibles están en la [documentación de yazi](https://yazi-rs.github.io/docs/configuration/overview).

### Herramientas opcionales que el zshrc detecta

Si están instaladas, el zshrc las agrega al `PATH` solo. Si no lo están, se ignoran:

```bash
brew install awscli@1                     # AWS CLI v1
brew install --cask rancher               # Rancher Desktop (~/.rd/bin)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash   # nvm (Node.js)
```

> Rancher Desktop y el instalador de nvm escriben líneas en `~/.zshrc`. Como ese archivo es un symlink, esos cambios quedan en el repositorio. Revisa `git diff` antes de hacer commit.

---

## Actualizar

```bash
cd ~/Tools-Configuration
git pull                          # trae la configuración nueva (los symlinks la aplican al instante)
brew bundle --file=Brewfile       # instala paquetes nuevos del Brewfile, si los hay
source ~/.zshrc                   # recarga zsh en la ventana actual
```

Si cambió `iterm2/Tools-Configuration.json`, vuelve a copiarlo (paso B8) y reinicia iTerm2.

## Desinstalar (volver a la configuración anterior)

```bash
rm ~/.zshrc ~/.zprofile ~/.config/yazi
rm ~/Library/Application\ Support/iTerm2/DynamicProfiles/Tools-Configuration.json
ls -d ~/.zshrc.bak.* ~/.zprofile.bak.* ~/.config/yazi.bak.* 2>/dev/null   # lista los respaldos
# Restaura el que quieras, por ejemplo:
# mv ~/.zshrc.bak.1734567890 ~/.zshrc
```

Esto solo revierte la configuración. Los paquetes de Homebrew, iTerm2 y oh-my-zsh siguen instalados. Para quitar oh-my-zsh, ejecuta `uninstall_oh_my_zsh`; para quitar un paquete, `brew uninstall <nombre>`.

---

## Solución de problemas

| Problema | Solución |
|---|---|
| `zsh: command not found: brew` | Ejecuta el `eval "$(... brew shellenv)"` del paso B3 y abre una ventana nueva |
| Cuadritos o `?` en vez de íconos en yazi | La terminal no usa una Nerd Font. En iTerm2, revisa que uses el perfil `Tools-Configuration` (paso B8) y que en **Settings > Profiles > Tools-Configuration > Text > Font** esté `D2KodingLigature Nerd Font Mono`. Si no aparece, elige cualquier fuente terminada en `Nerd Font Mono`. En VS Code, ver [Íconos en la terminal de VS Code](#íconos-en-la-terminal-de-vs-code) |
| `install.sh` muestra `AVISO: no se encontró la fuente...` | La fuente no se instaló o cambió de nombre en una versión nueva. Elige en iTerm2 cualquier fuente terminada en `Nerd Font Mono` (Settings > Profiles > Tools-Configuration > Text > Font) |
| El perfil `Tools-Configuration` no aparece en iTerm2 | Revisa que el archivo exista con `ls ~/Library/Application\ Support/iTerm2/DynamicProfiles/` y reinicia iTerm2 (`Cmd+Q` y volver a abrir) |
| El perfil por defecto no cambió | iTerm2 estaba abierto al ejecutar `defaults write`. Usa la forma desde iTerm2 del paso B8 |
| `brew bundle` falla con `It seems there is already an App at '/Applications/...'` | Esa app ya estaba instalada a mano. Bórrala de Aplicaciones o elimina su línea del `Brewfile`, y vuelve a ejecutar el paso |
| `brew bundle` falla con `It seems there is already a Font at '~/Library/Fonts/...'` | Esa fuente ya estaba instalada a mano. Borra el archivo que indica el mensaje (`rm ~/Library/Fonts/<archivo>.ttf`) y vuelve a ejecutar el paso |
| Las sugerencias en gris no aparecen | Revisa que exista `~/.oh-my-zsh/custom/plugins/zsh-autosuggestions` (paso B5) |

## Estructura del repositorio

```
Brewfile                       paquetes y fuentes de Homebrew
install.sh                     instalador automático (Opción A)
zsh/zshrc  → ~/.zshrc          oh-my-zsh, plugins, alias, fzf, función y()
zsh/zprofile → ~/.zprofile     carga Homebrew (Apple Silicon o Intel)
yazi/      → ~/.config/yazi    tema (flavor catppuccin-macchiato incluido) y plugin smart-enter;
                               atajos y opciones: los de fábrica de yazi
iterm2/Tools-Configuration.json  perfil de iTerm2 (se copia a DynamicProfiles)
fzf/README.md                  fzf no tiene archivo propio: se activa desde el zshrc
```
