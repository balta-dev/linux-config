#!/usr/bin/bash
# ==============================================================================
# arch-clean — Limpieza Real y Dinámica para el Disco SSD ('/')
# ==============================================================================
# Script 100% dinámico:
# - Mide el espacio real con df y du (sin números hardcodeados ni simulaciones).
# - En /opt escanea dinámicamente cada carpeta y detecta todos sus paquetes de Pacman.
# - Muestra la salida real de Pacman y del sistema en vivo para total transparencia.
#
# Protecciones estrictas:
# - Spicetify: ~/.config/spicetify y ~/.spicetify 100% intactos.
# - .NET: /usr/share/dotnet y ~/.dotnet (SDKs y Runtimes de .NET 10) 100% intactos.
# ==============================================================================

# Colores y formatos ANSI
BOLD="\033[1m"
DIM="\033[2m"
CYAN="\033[0;36m"
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
RED="\033[0;31m"
MAGENTA="\033[0;35m"
BLUE="\033[0;34m"
WHITE="\033[1;37m"
NC="\033[0m"

# ------------------------------------------------------------------------------
# Métricas Reales de Disco (SSD '/')
# ------------------------------------------------------------------------------
get_free_kb() {
    df -k / 2>/dev/null | awk 'NR==2 {print $4}'
}

get_used_kb() {
    df -k / 2>/dev/null | awk 'NR==2 {print $3}'
}

get_total_kb() {
    df -k / 2>/dev/null | awk 'NR==2 {print $2}'
}

get_use_percent() {
    df -h / 2>/dev/null | awk 'NR==2 {print $5}'
}

kb_to_human() {
    local kb=${1:-0}
    kb=${kb%%.*}
    if [ -z "$kb" ] || [ "$kb" -le 0 ]; then
        echo "0 MB"
        return
    fi
    if [ "$kb" -ge 1048576 ]; then
        awk -v k="$kb" 'BEGIN { printf "%.2f GB", k/1048576 }'
    elif [ "$kb" -ge 1024 ]; then
        awk -v k="$kb" 'BEGIN { printf "%.1f MB", k/1024 }'
    else
        echo "${kb} KB"
    fi
}

get_path_kb() {
    local target="$1"
    if [ -e "$target" ]; then
        du -sk "$target" 2>/dev/null | awk '{print $1}'
    else
        echo 0
    fi
}

header() {
    clear
    echo -e "${CYAN}${BOLD}╔══════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}${BOLD}║        🧹 arch-clean — Limpieza Real y Dinámica del SSD ('/')        ║${NC}"
    echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_ssd_status() {
    local free_kb=$(get_free_kb)
    local used_kb=$(get_used_kb)
    local total_kb=$(get_total_kb)
    local pct=$(get_use_percent)

    echo -e "${YELLOW}${BOLD}📊 Estado Actual del SSD NVMe (/):${NC}"
    echo -e "   • Capacidad Total: ${WHITE}$(kb_to_human "$total_kb")${NC}"
    echo -e "   • Espacio Usado:   ${RED}${BOLD}$(kb_to_human "$used_kb")${NC} (${pct})"
    echo -e "   • Espacio Libre:   ${GREEN}${BOLD}$(kb_to_human "$free_kb")${NC}"
    echo -e "${DIM}──────────────────────────────────────────────────────────────────────${NC}"
    echo ""
}

# ------------------------------------------------------------------------------
# Ejecutor de Limpieza con Medición Real Antes y Después
# ------------------------------------------------------------------------------
run_cleanup_item() {
    local step_title="$1"
    local path_desc="$2"
    local occupied_kb="$3"
    local desc="$4"
    local safety_note="$5"
    shift 5
    # El resto de argumentos es el comando a ejecutar

    if [ "$occupied_kb" -lt 500 ]; then
        echo -e "${DIM}⊳ ${step_title}: Ya está limpio (0 MB ocupados). Omitiendo.${NC}"
        return 0
    fi

    local human_occupied=$(kb_to_human "$occupied_kb")
    local cur_free_kb=$(get_free_kb)
    local cur_pct=$(get_use_percent)

    echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${MAGENTA}${BOLD}▶ ${step_title}${NC}"
    echo -e "  ${DIM}Ruta / Objetivo:${NC}  ${BLUE}${path_desc}${NC}"
    echo -e "  ${DIM}Espacio ocupado:${NC}  ${YELLOW}${BOLD}${human_occupied}${NC}"
    echo -e "  ${DIM}Descripción:${NC}      ${desc}"
    if [ -n "$safety_note" ]; then
        echo -e "  ${safety_note}"
    fi
    echo ""
    echo -e "  ${CYAN}💾 SSD Libre Actual:${NC} ${WHITE}$(kb_to_human "$cur_free_kb")${NC} ${DIM}(Uso: ${cur_pct})${NC}"
    echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    echo -ne "  ${BOLD}¿Deseas ejecutar esta limpieza? [s/N]: ${NC}"
    read -r resp
    case "$resp" in
        [sS]|[yY]|[sS][iI]|[yY][eE][sS])
            echo -e "  ${YELLOW}⏳ Ejecutando comando...${NC}"
            
            # Ejecutar comando directamente en primer plano
            "$@"

            # Medir espacio real posterior
            local new_free_kb=$(get_free_kb)
            local diff_kb=$(( new_free_kb - cur_free_kb ))
            if [ "$diff_kb" -lt 0 ]; then diff_kb=0; fi

            echo ""
            if [ "$diff_kb" -gt 1024 ]; then
                echo -e "  ${GREEN}✓ Operación completada.${NC}"
                echo -e "  ${GREEN}${BOLD}🎉 SSD Ahora:${NC} ${WHITE}$(kb_to_human "$new_free_kb") libres${NC} ${GREEN}(Recuperados reales: +$(kb_to_human "$diff_kb"))${NC}"
            else
                echo -e "  ${CYAN}✓ Operación finalizada.${NC} ${DIM}Espacio libre: $(kb_to_human "$new_free_kb")${NC}"
            fi
            ;;
        *)
            echo -e "  ${DIM}↳ Omitido. No se realizaron cambios.${NC}"
            ;;
    esac
    echo ""
}

# ------------------------------------------------------------------------------
# ESCANEO Y GESTIÓN 100% DINÁMICA DE /opt
# ------------------------------------------------------------------------------
manage_opt_directory() {
    echo -e "\n${CYAN}${BOLD}═══ Escaneo Dinámico de /opt ═══${NC}"
    echo -e "${DIM}Analizando carpetas físicas en /opt y consultando a Pacman en vivo...${NC}\n"

    local opt_dirs=()
    local opt_sizes_kb=()
    local opt_pkgs=()

    for d in /opt/*; do
        [ -d "$d" ] || continue
        local size_kb=$(get_path_kb "$d")
        # Filtrar si está prácticamente vacío (< 5 MB)
        if [ "$size_kb" -gt 5120 ]; then
            # Obtener TODOS los paquetes que reclaman archivos en este directorio
            local pkgs=$(pacman -Qoq "$d" 2>/dev/null | sort -u | tr '\n' ' ')
            opt_dirs+=("$d")
            opt_sizes_kb+=("$size_kb")
            opt_pkgs+=("$pkgs")
        fi
    done

    if [ ${#opt_dirs[@]} -eq 0 ]; then
        echo -e "  ${DIM}No hay aplicaciones pesadas en /opt.${NC}\n"
        return
    fi

    while true; do
        echo -e "${YELLOW}${BOLD}Carpetas detectadas actualmente en /opt:${NC}"
        for i in "${!opt_dirs[@]}"; do
            local num=$(( i + 1 ))
            local dir_path="${opt_dirs[$i]}"
            local dir_name=$(basename "$dir_path")
            local size_str=$(kb_to_human "${opt_sizes_kb[$i]}")
            local pkgs_str="${opt_pkgs[$i]}"

            if [ -n "$pkgs_str" ]; then
                printf "  ${CYAN}[%2d]${NC} %-20s ${YELLOW}%10s${NC}  ${DIM}Paquetes: %s${NC}\n" \
                    "$num" "$dir_name" "$size_str" "$pkgs_str"
            else
                printf "  ${CYAN}[%2d]${NC} %-20s ${YELLOW}%10s${NC}  ${RED}(Instalación manual / sin paquete)${NC}\n" \
                    "$num" "$dir_name" "$size_str"
            fi
        done

        echo ""
        echo -ne "  ${BOLD}Ingresa el número de la app que deseas borrar (o presiona Enter para continuar sin tocar nada): ${NC}"
        read -r choice

        if [ -z "$choice" ]; then
            echo -e "  ${DIM}↳ Continuando. Las aplicaciones de /opt se mantienen intactas.${NC}\n"
            break
        fi

        if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le ${#opt_dirs[@]} ]; then
            local sel_idx=$(( choice - 1 ))
            local target_dir="${opt_dirs[$sel_idx]}"
            local target_size=$(kb_to_human "${opt_sizes_kb[$sel_idx]}")
            local target_pkgs="${opt_pkgs[$sel_idx]}"
            local dir_name=$(basename "$target_dir")

            echo -e "\n  ${RED}${BOLD}Objetivo seleccionado:${NC} ${WHITE}${dir_name} (${target_size})${NC}"
            if [ -n "$target_pkgs" ]; then
                echo -e "  ${DIM}Se desinstalarán vía Pacman:${NC} ${YELLOW}${target_pkgs}${NC}"
                echo -ne "  ${BOLD}¿Confirmas desinstalar estos paquetes y borrar '${dir_name}'? [s/N]: ${NC}"
                read -r confirm
                if [[ "$confirm" =~ ^[sSyY] ]]; then
                    local pre_free=$(get_free_kb)
                    # Ejecutar pacman con TODOS los paquetes que pertenecen a esa carpeta
                    # shellcheck disable=SC2086
                    sudo pacman -Rns $target_pkgs
                    local post_free=$(get_free_kb)
                    local freed=$(( post_free - pre_free ))
                    if [ "$freed" -lt 0 ]; then freed=0; fi

                    if [ ! -d "$target_dir" ] || [ "$(get_path_kb "$target_dir")" -lt 1024 ]; then
                        echo -e "\n  ${GREEN}✓ '${dir_name}' desinstalado y eliminado exitosamente.${NC}"
                        echo -e "  ${GREEN}🎉 Espacio recuperado en SSD: +$(kb_to_human "$freed")${NC}\n"
                    else
                        echo -e "\n  ${YELLOW}Nota: Algunos archivos o configuraciones residuales permanecen en $target_dir.${NC}"
                    fi
                else
                    echo -e "  ${DIM}↳ Cancelado.${NC}\n"
                fi
            else
                # Carpeta no administrada por pacman (manual)
                echo -e "  ${DIM}Esta carpeta no pertenece a pacman. Se eliminará con: sudo rm -rf '${target_dir}'${NC}"
                echo -ne "  ${BOLD}¿Confirmas eliminar permanentemente esta carpeta y liberar ${target_size}? [s/N]: ${NC}"
                read -r confirm
                if [[ "$confirm" =~ ^[sSyY] ]]; then
                    local pre_free=$(get_free_kb)
                    sudo rm -rf "$target_dir"
                    local post_free=$(get_free_kb)
                    local freed=$(( post_free - pre_free ))
                    if [ "$freed" -lt 0 ]; then freed=0; fi
                    echo -e "\n  ${GREEN}✓ '${dir_name}' eliminado. Recuperados: +$(kb_to_human "$freed")${NC}\n"
                else
                    echo -e "  ${DIM}↳ Cancelado.${NC}\n"
                fi
            fi

            # Volver a escanear /opt para actualizar la lista en la siguiente iteración
            opt_dirs=()
            opt_sizes_kb=()
            opt_pkgs=()
            for d in /opt/*; do
                [ -d "$d" ] || continue
                local s_kb=$(get_path_kb "$d")
                if [ "$s_kb" -gt 5120 ]; then
                    local p_str=$(pacman -Qoq "$d" 2>/dev/null | sort -u | tr '\n' ' ')
                    opt_dirs+=("$d")
                    opt_sizes_kb+=("$s_kb")
                    opt_pkgs+=("$p_str")
                fi
            done

            if [ ${#opt_dirs[@]} -eq 0 ]; then
                echo -e "  ${DIM}No quedan más aplicaciones pesadas en /opt.${NC}\n"
                break
            fi
        else
            echo -e "  ${RED}Opción inválida. Ingresa un número del 1 al ${#opt_dirs[@]} o Enter para salir.${NC}\n"
        fi
    done
}

# ------------------------------------------------------------------------------
# FLUJO PRINCIPAL
# ------------------------------------------------------------------------------
main() {
    header
    print_ssd_status

    local start_free_kb=$(get_free_kb)

    # 1. Caché de Paquetes Pacman (Limpieza de versiones antiguas)
    local pacman_cache_kb=$(get_path_kb "/var/cache/pacman/pkg")
    if [ "$pacman_cache_kb" -gt 10240 ]; then
        echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${MAGENTA}${BOLD}▶ Caché de Paquetes Pacman (/var/cache/pacman/pkg)${NC}"
        echo -e "  ${DIM}Espacio ocupado en disco:${NC} ${YELLOW}${BOLD}$(kb_to_human "$pacman_cache_kb")${NC}"
        echo -e "  ${DIM}Opciones de limpieza real:${NC}"
        echo -e "    ${CYAN}[1]${NC} Purgar versiones antiguas y paquetes desinstalados (paccache -rk1 y -ruk0)"
        echo -e "    ${CYAN}[2]${NC} Vaciar por completo la caché de paquetes descargados (sudo pacman -Sc)"
        echo -e "    ${CYAN}[3]${NC} No tocar la caché de pacman (Omitir)"
        echo -ne "  ${BOLD}Selecciona una opción [1/2/3]: ${NC}"
        read -r pac_opt
        case "$pac_opt" in
            1)
                echo -e "  ${YELLOW}Ejecutando paccache...${NC}"
                sudo paccache -rk1
                sudo paccache -ruk0
                local new_pac_kb=$(get_path_kb "/var/cache/pacman/pkg")
                echo -e "  ${GREEN}✓ Caché optimizada. Tamaño actual: $(kb_to_human "$new_pac_kb")${NC}\n"
                ;;
            2)
                echo -e "  ${YELLOW}Vaciando caché completa con pacman -Sc...${NC}"
                sudo pacman -Sc
                local new_pac_kb=$(get_path_kb "/var/cache/pacman/pkg")
                echo -e "  ${GREEN}✓ Caché vaciada. Tamaño actual: $(kb_to_human "$new_pac_kb")${NC}\n"
                ;;
            *)
                echo -e "  ${DIM}↳ Omitido.${NC}\n"
                ;;
        esac
    fi

    # 2. Logs de Systemd Journal
    local journal_kb=$(get_path_kb "/var/log/journal")
    run_cleanup_item \
        "Registros de Systemd Journal" \
        "/var/log/journal" \
        "$journal_kb" \
        "Historial acumulado de eventos del sistema." \
        "${GREEN}🔒 Seguro: Reduce el espacio a 100 MB reteniendo registros recientes.${NC}" \
        sudo journalctl --vacuum-size=100M

    # 3. Coredumps
    local coredump_kb=$(get_path_kb "/var/lib/systemd/coredump")
    run_cleanup_item \
        "Volcados de Memoria por Caídas (Coredumps)" \
        "/var/lib/systemd/coredump" \
        "$coredump_kb" \
        "Registros de caídas pasadas de aplicaciones." \
        "${GREEN}🔒 Seguro: Archivos temporales de depuración.${NC}" \
        sudo rm -rf /var/lib/systemd/coredump/*

    # 4. Paquetes Huérfanos de Pacman
    local orphans=$(pacman -Qtdq 2>/dev/null)
    if [ -n "$orphans" ]; then
        local orphan_count=$(echo "$orphans" | wc -w)
        echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${MAGENTA}${BOLD}▶ Paquetes Huérfanos del Sistema ($orphan_count paquetes sin uso)${NC}"
        echo -e "  ${DIM}Librerías huérfanas:${NC} ${BLUE}$orphans${NC}"
        echo -e "  ${GREEN}🔒 Seguro: Son dependencias que ya ninguna aplicación necesita.${NC}"
        echo -ne "  ${BOLD}¿Deseas desinstalar estos paquetes huérfanos con pacman -Rns? [s/N]: ${NC}"
        read -r orph_resp
        case "$orph_resp" in
            [sS]|[yY]|[sS][iI]|[yY][eE][sS])
                # shellcheck disable=SC2086
                sudo pacman -Rns $orphans
                echo -e "  ${GREEN}✓ Paquetes huérfanos eliminados.${NC}\n"
                ;;
            *)
                echo -e "  ${DIM}↳ Omitido.${NC}\n"
                ;;
        esac
    fi

    # 5. Runtimes huérfanos de Flatpak
    if command -v flatpak >/dev/null 2>&1; then
        echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${MAGENTA}${BOLD}▶ Runtimes de Flatpak sin uso (/var/lib/flatpak)${NC}"
        echo -e "  ${DIM}Descripción:${NC} Desinstala runtimes antiguos que ya no usan tus apps."
        echo -ne "  ${BOLD}¿Deseas buscar y desinstalar runtimes huérfanos de Flatpak? [s/N]: ${NC}"
        read -r fp_resp
        case "$fp_resp" in
            [sS]|[yY]|[sS][iI]|[yY][eE][sS])
                flatpak uninstall --unused
                echo -e "  ${GREEN}✓ Flatpak optimizado.${NC}\n"
                ;;
            *)
                echo -e "  ${DIM}↳ Omitido.${NC}\n"
                ;;
        esac
    fi

    # 6. Temporales en /var/tmp (ej. velopack)
    local vartmp_target="/var/tmp/velopack"
    if [ -d "$vartmp_target" ]; then
        local vartmp_kb=$(get_path_kb "$vartmp_target")
        run_cleanup_item \
            "Temporales de Velopack en /var/tmp" \
            "$vartmp_target" \
            "$vartmp_kb" \
            "Descargas intermedias de actualización de software." \
            "${GREEN}🔒 Seguro: Temporales descargados que ya no se usan.${NC}" \
            rm -rf "$vartmp_target"
    fi

    # 7. Logs de Crafty Controller en /var/opt
    local crafty_logs="/var/opt/minecraft/crafty/crafty-4/logs"
    if [ -d "$crafty_logs" ]; then
        local crafty_kb=$(get_path_kb "$crafty_logs")
        run_cleanup_item \
            "Logs acumulados de Crafty Controller (Minecraft)" \
            "$crafty_logs" \
            "$crafty_kb" \
            "Archivos .log y .gz rotados del servidor Crafty." \
            "${GREEN}🔒 Seguro: Tus mundos y servidores de Minecraft quedan intactos.${NC}" \
            bash -c "sudo find '$crafty_logs' -type f \( -name '*.log' -o -name '*.gz' \) -delete"
    fi

    # 8. GESTOR DINÁMICO DE /opt
    manage_opt_directory

    # 9. Papelera de Reciclaje
    local trash_kb=$(get_path_kb "$HOME/.local/share/Trash")
    run_cleanup_item \
        "Papelera de Reciclaje de Usuario" \
        "$HOME/.local/share/Trash" \
        "$trash_kb" \
        "Archivos borrados pendientes de vaciado." \
        "${YELLOW}⚠️ Revisa si no tienes nada pendiente de restaurar.${NC}" \
        bash -c "rm -rf '$HOME/.local/share/Trash/files/'* '$HOME/.local/share/Trash/info/'*"

    # 10. Spotify Cache (SPICETIFY 100% BLINDADO)
    local spot_cache_kb=$(get_path_kb "$HOME/.cache/spotify/Data")
    if [ "$spot_cache_kb" -gt 10240 ]; then
        echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${MAGENTA}${BOLD}▶ Caché de Música y Datos de Spotify${NC}"
        echo -e "  ${DIM}Ubicación:${NC}        ${BLUE}$HOME/.cache/spotify/Data${NC}"
        echo -e "  ${DIM}Espacio ocupado:${NC}  ${YELLOW}${BOLD}$(kb_to_human "$spot_cache_kb")${NC}"
        echo -e "  ${GREEN}🛡️ SPICETIFY TOTALMENTE PROTEGIDO:${NC}"
        echo -e "     • ~/.config/spicetify (temas, extensiones y config) ${WHITE}NO se toca${NC}."
        echo -e "     • ~/.spicetify (binarios y assets) ${WHITE}NO se toca${NC}."
        echo -e "     • ~/.config/spotify (login y sesión) ${WHITE}NO se toca${NC}."
        echo -e "     • Solo se limpian las canciones descargadas en caché local."
        echo -ne "  ${BOLD}¿Deseas vaciar la caché de música de Spotify? [s/N]: ${NC}"
        read -r sp_resp
        case "$sp_resp" in
            [sS]|[yY]|[sS][iI]|[yY][eE][sS])
                rm -rf "$HOME/.cache/spotify/Data"/* "$HOME/.cache/spotify/Default/Cache"* 2>/dev/null
                if [ -d "$HOME/.config/spicetify" ] && [ -d "$HOME/.spicetify" ]; then
                    echo -e "  ${GREEN}✓ Caché liberada. Spicetify y tus temas verificados e intactos.${NC}\n"
                fi
                ;;
            *)
                echo -e "  ${DIM}↳ Omitido.${NC}\n"
                ;;
        esac
    fi

    # 11. Caché del Navegador Vivaldi
    local viv_kb=$(get_path_kb "$HOME/.cache/vivaldi")
    run_cleanup_item \
        "Caché Web de Navegador Vivaldi" \
        "$HOME/.cache/vivaldi" \
        "$viv_kb" \
        "Archivos web temporales e imágenes descargadas." \
        "${GREEN}🔒 Seguro: Contraseñas, historial y pestañas están en ~/.config/vivaldi y no se tocan.${NC}" \
        bash -c "rm -rf '$HOME/.cache/vivaldi/'*"

    # 12. Log de Steam
    local steam_log="$HOME/.local/share/Steam/config/htmlcache/chrome_debug.log"
    if [ -f "$steam_log" ]; then
        local steam_log_kb=$(get_path_kb "$steam_log")
        run_cleanup_item \
            "Log Gigante de Steam (chrome_debug.log)" \
            "$steam_log" \
            "$steam_log_kb" \
            "Archivo de texto redundante del navegador interno de Steam." \
            "${GREEN}🔒 Seguro: Archivo de texto puramente informativo.${NC}" \
            rm -f "$steam_log"
    fi

    # 13. Shader cache de Steam (Ultrakill)
    local shader_dir="$HOME/.local/share/Steam/steamapps/shadercache/1229490"
    if [ -d "$shader_dir" ]; then
        local shader_kb=$(get_path_kb "$shader_dir")
        run_cleanup_item \
            "Shader Cache de Ultrakill (Steam)" \
            "$shader_dir" \
            "$shader_kb" \
            "Shaders precompilados del juego." \
            "${YELLOW}⚠️ Opcional: Se regeneran al volver a abrir el juego.${NC}" \
            rm -rf "$shader_dir"
    fi

    # 14. Compilaciones intermedias viejas de MangoHud Viewer (vopti3 protegida)
    local mango_base="$HOME/Descargas/mangohud live viewer"
    local mango_old_dirs=(
        "$mango_base/build"
        "$mango_base/dist"
        "$mango_base/VOPTI/build"
        "$mango_base/VOPTI/dist"
        "$mango_base/VOPTI/vopti2/build"
        "$mango_base/VOPTI/vopti2/dist"
    )
    local mango_kb=0
    for md in "${mango_old_dirs[@]}"; do
        if [ -d "$md" ]; then
            mango_kb=$(( mango_kb + $(get_path_kb "$md") ))
        fi
    done
    if [ "$mango_kb" -gt 1024 ]; then
        run_cleanup_item \
            "Compilaciones intermedias obsoletas de MangoHud Live Viewer" \
            "$mango_base (builds y dist viejas)" \
            "$mango_kb" \
            "Carpetas temporales generadas en versiones de desarrollo previas." \
            "${GREEN}🛡️ PROTECCIÓN ACTIVA: La versión activa en vopti2/vopti3/ queda 100% INTACTA junto a tu código.${NC}" \
            bash -c "rm -rf '$mango_base/build' '$mango_base/dist' '$mango_base/VOPTI/build' '$mango_base/VOPTI/dist' '$mango_base/VOPTI/vopti2/build' '$mango_base/VOPTI/vopti2/dist'"
    fi

    # 15. Builds de Rife-Vulkan en Escritorio (Windows y macOS)
    local rife_mac="$HOME/Escritorio/Archivitos/rife-ncnn-vulkan-20221029-macos"
    local rife_win="$HOME/Escritorio/Archivitos/rife-ncnn-vulkan-20221029-windows"
    local rife_kb=0
    [ -d "$rife_mac" ] && rife_kb=$(( rife_kb + $(get_path_kb "$rife_mac") ))
    [ -d "$rife_win" ] && rife_kb=$(( rife_kb + $(get_path_kb "$rife_win") ))
    if [ "$rife_kb" -gt 1024 ]; then
        run_cleanup_item \
            "Builds de Rife-Vulkan para macOS y Windows en Escritorio" \
            "$HOME/Escritorio/Archivitos/" \
            "$rife_kb" \
            "Binarios para otros sistemas operativos." \
            "${GREEN}🛡️ PROTECCIÓN ACTIVA: La versión Linux ('rife-...-ubuntu') y tus archivos C# quedan intactos.${NC}" \
            rm -rf "$rife_mac" "$rife_win"
    fi

    # 16. Caché de paquetes NuGet (.NET 10 PROTEGIDO)
    local nuget_dir="$HOME/.nuget/packages"
    local nuget_kb=$(get_path_kb "$nuget_dir")
    if [ "$nuget_kb" -gt 10240 ]; then
        echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${MAGENTA}${BOLD}▶ Caché de Paquetes NuGet (.NET / C#)${NC}"
        echo -e "  ${DIM}Ubicación:${NC}        ${BLUE}$nuget_dir${NC}"
        echo -e "  ${DIM}Espacio ocupado:${NC}  ${YELLOW}${BOLD}$(kb_to_human "$nuget_kb")${NC}"
        echo -e "  ${GREEN}🛡️ .NET 10 TOTALMENTE PROTEGIDO:${NC}"
        echo -e "     • Tus SDKs y runtimes de .NET 10 (/usr/share/dotnet y ~/.dotnet) ${WHITE}NUNCA se tocan${NC}."
        echo -e "     • Si un proyecto requiere paquetes, 'dotnet restore' los bajará de nuevo."
        echo -ne "  ${BOLD}¿Deseas limpiar la caché de librerías NuGet? [s/N]: ${NC}"
        read -r nuget_resp
        case "$nuget_resp" in
            [sS]|[yY]|[sS][iI]|[yY][eE][sS])
                dotnet nuget locals all --clear 2>/dev/null || rm -rf "$nuget_dir"/*
                echo -e "  ${GREEN}✓ Caché de NuGet limpiada. Entorno .NET 10 intacto.${NC}\n"
                ;;
            *)
                echo -e "  ${DIM}↳ Omitido.${NC}\n"
                ;;
        esac
    fi

    # 17. Miniaturas de Imágenes
    local thumb_dir="$HOME/.cache/thumbnails"
    local thumb_kb=$(get_path_kb "$thumb_dir")
    run_cleanup_item \
        "Caché de Miniaturas de Archivos e Imágenes" \
        "$thumb_dir" \
        "$thumb_kb" \
        "Miniaturas de previsualización en el gestor de archivos." \
        "${GREEN}🔒 Seguro: Se regeneran al vuelo según mires carpetas con imágenes.${NC}" \
        bash -c "rm -rf '$thumb_dir/'*"

    # --------------------------------------------------------------------------
    # RESUMEN FINAL
    # --------------------------------------------------------------------------
    local end_free_kb=$(get_free_kb)
    local end_pct=$(get_use_percent)
    local total_freed_kb=$(( end_free_kb - start_free_kb ))
    if [ "$total_freed_kb" -lt 0 ]; then total_freed_kb=0; fi

    echo -e "\n${CYAN}${BOLD}╔══════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}${BOLD}║                     🏁 RESUMEN FINAL DE LIMPIEZA                     ║${NC}"
    echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════════════════════════════════╝${NC}"
    echo -e "   • Espacio Libre Inicial:   ${WHITE}$(kb_to_human "$start_free_kb")${NC}"
    echo -e "   • Espacio Libre Final:     ${GREEN}${BOLD}$(kb_to_human "$end_free_kb")${NC}"
    echo -e "   • Espacio Total Liberado:  ${YELLOW}${BOLD}+$(kb_to_human "$total_freed_kb")${NC}"
    echo -e "   • Nuevo Porcentaje de Uso: ${WHITE}${end_pct}${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════════════════${NC}"
    echo -e "🎉 Limpieza completada.\n"
}

main "$@"
