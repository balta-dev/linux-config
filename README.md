# linux-config

Mi configuración de Arch Linux + KDE Plasma.

## Reinstalar desde cero

```bash
sudo pacman -S --needed git base-devel
git clone https://github.com/balta-dev/linux-config.git ~/linux-config
~/linux-config/install.sh
```

`install.sh --sin-paquetes` solo pone las configuraciones, sin instalar programas.

## Qué hay

| Carpeta | Qué tiene |
|---|---|
| `.zshrc`, `zsh/` | Terminal: Oh My Zsh, alias, funciones, PATH y variables |
| `config/kitty` | Terminal kitty (tema, transparencia, atajos) |
| `config/mpv` | mpv + script que ajusta el tamaño de la ventana |
| `config/wofi` | Estilo del lanzador wofi |
| `kde/` | Atajos de teclado globales de KDE y sus lanzadores |
| `shortcuts/` | Esquema de atajos de KDE exportado (importar desde Preferencias → Atajos) |
| `packages/` | Lista de programas: `pacman.txt`, `aur.txt`, `flatpak.txt` |
| `scripts/` | `clean-arch.sh` (limpieza), `kitty.sh`, `kitty-close.sh`, `wofi.sh`, `rebind.py`, `run_pengvin.sh` |

## Actualizar la lista de programas

```bash
pacman -Qqen > ~/linux-config/packages/pacman.txt
pacman -Qqem > ~/linux-config/packages/aur.txt
flatpak list --app --columns=application > ~/linux-config/packages/flatpak.txt
```
