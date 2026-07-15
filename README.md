# Schedule I - Guia para Linux (Wine)

Guia para ejecutar **Schedule I v0.4.5f2** en Linux usando Wine.

## Requisitos

- **Wine** >= 8.0 (se recomienda Wine 10+)
- **GPU AMD** con drivers Vulkan (Mesa/RADV) o **GPU NVIDIA** con drivers proprietarios
- **X11** o **XWayland** (el juego no funciona directamente en Wayland)
- **vulkaninfo** instalado para verificar soporte Vulkan

### Instalar dependencias (Arch/Manjaro)
```bash
# Wine
sudo pacman -S wine winetricks

# Vulkan (AMD)
sudo pacman -S vulkan-radeon lib32-vulkan-radeon

# Vulkan (NVIDIA)
sudo pacman -S nvidia-utils lib32-nvidia-utils

# Herramientas utiles
sudo pacman -S vulkan-tools mesa-demos
```

### Instalar dependencias (Ubuntu/Debian)
```bash
sudo apt install wine winetricks vulkan-tools mesa-vulkan-drivers
```

## Instalacion rapida

```bash
# Clonar el repositorio
git clone https://github.com/Santiicrew/schedule-i-linux.git
cd schedule-i-linux

# Ejecutar el script de instalacion
chmod +x setup.sh
./setup.sh
```

## Uso

### Ejecutar el juego
```bash
./run.sh
```

### Ejecutar sin los DLLs del crack (para Steam)
```bash
./run.sh --no-crack
```

### Ejecutar con prefijo Wine limpio
```bash
./run.sh --clean-prefix
```

## Solucion de problemas

### El juego no muestra ventana
El juego necesita X11. Si usas Wayland:
```bash
# Verificar que XWayland este corriendo
echo $DISPLAY  # Debe mostrar :0 o :1

# Forzar X11 session
export DISPLAY=:1
export XDG_SESSION_TYPE=x11
```

### Error "radv is not a conformant Vulkan"
Es un aviso comun con GPUs AMD nuevas. El juego funciona igualmente.

### El juego crashea al iniciar
1. Asegurate de tener Vulkan instalado:
   ```bash
   vulkaninfo | grep "driverName"
   ```
2. Prueba con un prefijo limpio:
   ```bash
   ./run.sh --clean-prefix
   ```

### Error de DLL loader (deadlock)
Los DLLs del crack pueden causar deadlocks en Wine. Usa:
```bash
./run.sh --no-crack
```

### El juego pide login de Steam
Sin los DLLs del crack, necesitas:
1. Tener Steam abierto en Wine o nativo
2. Poseer el juego en tu cuenta de Steam

## Estructura del juego

```
Schedule.I.v0.4.5f2-0xdeadcode/
├── Schedule I.exe          # Ejecutable principal
├── GameAssembly.dll        # Assembly del juego (IL2CPP)
├── UnityPlayer.dll         # Runtime de Unity
├── Schedule I_Data/        # Datos del juego
├── OnlineFix64.dll         # DLL del crack (opcional)
├── Custom.dll              # DLL del crack (opcional)
├── SteamOverlay64.dll      # DLL del crack (opcional)
└── winmm.dll               # DLL del crack (opcional)
```

## Notas

- El juego funciona mejor sin los DLLs del crack en Wine
- El crack (OnlineFix) puede causar problemas con el loader de DLLs de Wine
- Para mejores resultados, usa Steam nativo de Linux con Proton
- El juego usa IL2CPP, no Mono, por lo que no es moddeable facilmente

## Creditos

- Guia original por Santiicrew
- Testeado en: Arch Linux, Wine 11.11, AMD RX 9060 XT

## Licencia

MIT
