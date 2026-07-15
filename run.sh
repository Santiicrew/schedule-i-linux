#!/bin/bash
# Schedule I - Launcher para Linux

GAME_DIR="$HOME/Games/ScheduleI/Schedule.I.v0.4.5f2-0xdeadcode"
PREFIX_DIR="$HOME/Games/ScheduleI/prefix2"

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Parsear argumentos
USE_CRACK=true
CLEAN_PREFIX=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --no-crack)
            USE_CRACK=false
            shift
            ;;
        --clean-prefix)
            CLEAN_PREFIX=true
            shift
            ;;
        *)
            echo "Uso: $0 [--no-crack] [--clean-prefix]"
            exit 1
            ;;
    esac
done

echo -e "${GREEN}=== Schedule I Launcher ===${NC}"

# Verificar que el juego existe
if [ ! -f "$GAME_DIR/Schedule I.exe" ]; then
    echo -e "${RED}Error: Schedule I.exe no encontrado${NC}"
    echo "Ejecuta ./setup.sh primero"
    exit 1
fi

# Prefijo limpio
if [ "$CLEAN_PREFIX" = true ]; then
    echo -e "${YELLOW}Limpiando prefijo Wine...${NC}"
    rm -rf "$PREFIX_DIR"
fi

# Configurar entorno
export WINEPREFIX="$PREFIX_DIR"
export DISPLAY="${DISPLAY:-:0}"
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-x11}"

# Configurar prefijo si no existe
if [ ! -d "$PREFIX_DIR" ]; then
    echo -e "${YELLOW}Inicializando prefijo Wine...${NC}"
    wineboot --init 2>/dev/null
    
    # Forzar X11
    cat > /tmp/force_x11.reg << 'EOF'
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Wine\Drivers]
"Graphics"="x11"
"Audio"="pulse"
EOF
    wine regedit /tmp/force_x11.reg 2>/dev/null
    rm /tmp/force_x11.reg
fi

# Manejar DLLs del crack
CRACK_DIR="$HOME/Games/ScheduleI/crack_backup"
if [ "$USE_CRACK" = true ]; then
    if [ -d "$CRACK_DIR" ]; then
        echo -e "${YELLOW}Restaurando DLLs del crack...${NC}"
        cp "$CRACK_DIR"/*.dll "$GAME_DIR/" 2>/dev/null || true
    fi
else
    echo -e "${YELLOW}Ejecutando sin DLLs del crack...${NC}"
    for dll in OnlineFix64.dll Custom.dll SteamOverlay64.dll winmm.dll; do
        if [ -f "$GAME_DIR/$dll" ]; then
            mkdir -p "$CRACK_DIR"
            mv "$GAME_DIR/$dll" "$CRACK_DIR/"
        fi
    done
fi

# Ejecutar el juego
echo -e "${GREEN}Iniciando Schedule I...${NC}"
cd "$GAME_DIR"

# Intentar con X11 primero
if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
    echo -e "${YELLOW}Detectado Wayland, usando XWayland...${NC}"
    export DISPLAY=:1
fi

WINEDEBUG=-all wine "Schedule I.exe" &
GAME_PID=$!

echo -e "${GREEN}Juego iniciado (PID: $GAME_PID)${NC}"
echo "Para cerrar el juego: kill $GAME_PID"
echo ""

# Esperar un momento y verificar
sleep 5
if ps -p $GAME_PID > /dev/null 2>&1; then
    echo -e "${GREEN}El juego esta corriendo correctamente${NC}"
else
    echo -e "${RED}El juego se cerro inesperadamente${NC}"
    echo "Revisa los logs o intenta con --clean-prefix"
fi
