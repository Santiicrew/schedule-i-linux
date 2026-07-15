#!/bin/bash
# Schedule I - Script de instalacion para Linux
# Testeado en: Arch Linux, Wine 11.11, AMD RX 9060 XT

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuracion
GAME_NAME="Schedule.I.v0.4.5f2-0xdeadcode"
INSTALL_DIR="$HOME/Games/ScheduleI"
PREFIX_DIR="$HOME/Games/ScheduleI/prefix2"

echo -e "${GREEN}=== Schedule I - Instalador para Linux ===${NC}"
echo ""

# Verificar dependencias
echo -e "${YELLOW}Verificando dependencias...${NC}"

if ! command -v wine &> /dev/null; then
    echo -e "${RED}Error: Wine no esta instalado${NC}"
    echo "Instala wine con tu gestor de paquetes:"
    echo "  Arch: sudo pacman -S wine winetricks"
    echo "  Ubuntu: sudo apt install wine winetricks"
    exit 1
fi

if ! command -v vulkaninfo &> /dev/null; then
    echo -e "${YELLOW}Advertencia: vulkaninfo no encontrado${NC}"
    echo "Instala vulkan-tools para verificar soporte Vulkan"
fi

echo -e "${GREEN}Wine version: $(wine --version)${NC}"

# Buscar el juego
echo ""
echo -e "${YELLOW}Buscando el juego...${NC}"

# Buscar en ubicaciones comunes
GAME_PATHS=(
    "$HOME/Downloads/$GAME_NAME"
    "$HOME/Games/$GAME_NAME"
    "$HOME/Desktop/$GAME_NAME"
    "$HOME/$GAME_NAME"
)

GAME_DIR=""

for path in "${GAME_PATHS[@]}"; do
    if [ -d "$path" ]; then
        GAME_DIR="$path"
        echo -e "${GREEN}Juego encontrado en: $path${NC}"
        break
    fi
done

if [ -z "$GAME_DIR" ]; then
    echo -e "${YELLOW}No se encontro el juego automaticamente${NC}"
    echo "Ingresa la ruta completa del directorio del juego:"
    read -r GAME_DIR
    
    if [ ! -d "$GAME_DIR" ]; then
        echo -e "${RED}Error: Directorio no encontrado${NC}"
        exit 1
    fi
fi

# Verificar que el ejecutable existe
if [ ! -f "$GAME_DIR/Schedule I.exe" ]; then
    echo -e "${RED}Error: Schedule I.exe no encontrado en $GAME_DIR${NC}"
    exit 1
fi

# Crear directorio de instalacion
echo ""
echo -e "${YELLOW}Creando directorio de instalacion...${NC}"
mkdir -p "$INSTALL_DIR"

# Copiar el juego
echo -e "${YELLOW}Copiando archivos del juego...${NC}"
cp -r "$GAME_DIR" "$INSTALL_DIR/$GAME_NAME"

# Crear prefijo Wine limpio
echo -e "${YELLOW}Creando prefijo Wine...${NC}"
mkdir -p "$PREFIX_DIR"

# Configurar Wine para usar X11
echo -e "${YELLOW}Configurando Wine...${NC}"
export WINEPREFIX="$PREFIX_DIR"
export DISPLAY="${DISPLAY:-:0}"
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-x11}"

# Inicializar prefijo
wineboot --init 2>/dev/null || true

# Forzar driver X11 en registry
cat > /tmp/force_x11.reg << 'EOF'
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Wine\Drivers]
"Graphics"="x11"
"Audio"="pulse"
EOF

wine regedit /tmp/force_x11.reg 2>/dev/null || true
rm /tmp/force_x11.reg

# Mover DLLs problematicas
echo -e "${YELLOW}Configurando DLLs...${NC}"
CRACK_DIR="$INSTALL_DIR/$GAME_NAME/crack_backup"
mkdir -p "$CRACK_DIR"

# Mover DLLs del crack que causan problemas
for dll in OnlineFix64.dll Custom.dll SteamOverlay64.dll winmm.dll; do
    if [ -f "$INSTALL_DIR/$GAME_NAME/$dll" ]; then
        mv "$INSTALL_DIR/$GAME_NAME/$dll" "$CRACK_DIR/"
        echo -e "${GREEN}  Movido: $dll -> crack_backup/${NC}"
    fi
done

# Crear script de ejecucion
echo -e "${YELLOW}Creando script de ejecucion...${NC}"
cat > "$INSTALL_DIR/run.sh" << 'RUNEOF'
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
RUNEOF

chmod +x "$INSTALL_DIR/run.sh"

# Copiar run.sh al directorio actual tambien
cp "$INSTALL_DIR/run.sh" "./run.sh" 2>/dev/null || true

echo ""
echo -e "${GREEN}=== Instalacion completada ===${NC}"
echo ""
echo "Directorio del juego: $INSTALL_DIR/$GAME_NAME"
echo "Script de ejecucion: $INSTALL_DIR/run.sh"
echo ""
echo "Para ejecutar el juego:"
echo "  cd $INSTALL_DIR"
echo "  ./run.sh"
echo ""
echo "Opciones:"
echo "  ./run.sh              # Ejecutar normalmente (sin crack)"
echo "  ./run.sh --no-crack   # Ejecutar sin DLLs del crack"
echo "  ./run.sh --clean-prefix  # Limpiar prefijo Wine"
echo ""
echo "Si el juego pide login de Steam:"
echo "  1. Abre Steam nativo de Linux"
echo "  2. Asegurate de tener el juego en tu cuenta"
echo "  3. Ejecuta el juego con: ./run.sh --no-crack"
echo ""
echo -e "${YELLOW}Nota: Los DLLs del crack han sido movidos a: $CRACK_DIR${NC}"
echo "Para restaurarlos manualmente:"
echo "  cp $CRACK_DIR/*.dll $INSTALL_DIR/$GAME_NAME/"
