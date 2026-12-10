# 🎩 PikSOn

Un escritorio **Arch Linux + Hyprland + Quickshell** con aire de biblioteca antigua de noche: marrones cálidos, letra color vainilla, dorado como único acento y una sola tipografía. Está pensado para instalarse con **un solo script** sobre un Arch recién instalado.

<a id="estructura"></a>
## 🗂️ Estructura del repositorio

```
PikSOn/
├── README.md                # Este documento
├── install.sh               # Instalador: portada, selector de aplicaciones, paquetes, configuración y ajustes (debe ser ejecutable)
├── ui.sh                    # Portada del instalador y utilidades visuales (la carga install.sh)
├── opcionales.txt           # Aplicaciones opcionales que ofrece el selector del instalador
├── pkglist.txt              # Paquetes de los repositorios oficiales
├── aur-pkglist.txt          # Paquetes del AUR
├── zsh/
│   ├── .zshrc               # Configuración de zsh (se copia a ~/.zshrc)
│   └── .zprofile            # Arranque automático de Hyprland (se copia a ~/.zprofile)
└── .config/                 # Configuraciones (se copian a ~/.config)
    ├── gtk-3.0/
    │   ├── settings.ini     # Aplicaciones GTK: tema oscuro, tipografía y cursor
    │   └── gtk.css          # Aspecto de Thunar y demás apps GTK (Pergamino nocturno)
    ├── hypr/
    │   ├── hyprland.lua     # Hyprland: monitor, atajos, bordes, cursor, terminal y arranque automático
    │   └── hyprlock.conf    # Pantalla de bloqueo: fondo desenfocado, hora, fecha y contraseña
    ├── kitty/
    │   └── kitty.conf       # Terminal: tipografía, colores (Pergamino nocturno) y transparencia
    ├── spotify-launcher.conf # Spotify: arranque con Wayland nativo (nítido)
    └── quickshell/
        ├── shell.qml        # Punto de entrada
        ├── Theme.qml        # Tema: colores, tamaños (con el factor de escala `k`) y fuentes (singleton)
        ├── Scaled.qml       # Dibuja los paneles agrandados por el factor `Theme.k`
        ├── Wallpaper.qml    # Fondo de pantalla: una ventana por monitor
        ├── Wallpapers.qml   # Fondos por monitor: lista de imágenes y elección de cada pantalla (singleton)
        ├── wallpaper.jpg    # Imagen del fondo por defecto
        ├── Bar.qml          # Barra superior y cerebro de los paneles
        ├── Player.qml       # Chip de música (siempre visible; cualquier reproductor MPRIS)
        ├── PlayerPanel.qml  # Panel del reproductor: carátula, progreso, controles y letra
        ├── Lyrics.qml       # Lógica de la letra sincronizada (LRCLIB)
        ├── LyricsFloat.qml  # Columna fija de letra a la derecha de la pantalla
        ├── ThinSlider.qml   # Deslizador fino reutilizable
        ├── SoundPanel.qml   # Panel de sonido: salida, entrada y volúmenes
        ├── NotifPanel.qml   # Historial de avisos (campana)
        ├── NotifToasts.qml  # Avisos emergentes
        ├── Weather.qml      # Datos del tiempo (Open-Meteo)
        ├── WeatherPanel.qml # Panel del tiempo
        ├── NetPanel.qml     # Panel de red y Bluetooth: el medallón
        ├── Calendar.qml     # Calendario con agenda de tareas
        ├── SettingsPanel.qml # Ajustes (la tuerca): pestañas de Pantallas y de Fondos
        ├── Identify.qml     # Cuadro con el número y el nombre de cada monitor («Identificar»)
        ├── Principal.qml    # Monitor principal: dónde van la barra, los paneles y el dock (singleton)
        ├── PowerMenu.qml    # Menú de apagado: bloquear, cerrar sesión, reiniciar y apagar
        ├── Dock.qml         # Dock lateral oculto: tarjeta con ventanas abiertas y bandeja
        └── scripts/
            ├── net.sh       # Resumen de red para el chip (debe ser ejecutable)
            ├── netinfo.sh   # Detalle de red para el panel (debe ser ejecutable)
            ├── trayquit.sh  # Cierra la app de un icono de la bandeja (debe ser ejecutable)
            └── monitor-set.sh # Aplica en caliente la configuración de un monitor (debe ser ejecutable)
```

| Elemento | Descripción |
|---|---|
| `install.sh` | Instala el entorno completo sobre un Arch recién instalado |
| `ui.sh` | Portada del instalador (un planeador hecho de letras y el logo) y utilidades de pantalla: pasos, avisos y barra |
| `opcionales.txt` | Lista de aplicaciones opcionales, una por línea: `id\|paquetes\|descripción` |
| `pkglist.txt` | Paquetes oficiales, generada con `pacman -Qqen` en la VM de pruebas; en un equipo real se añaden a mano solo los paquetes nuevos (el controlador de la GPU, por ejemplo, no debe entrar en la lista) |
| `aur-pkglist.txt` | Paquetes del AUR, generada con `pacman -Qqem` |
| `zsh/` | Shell zsh con plugins y starship, y el arranque automático de Hyprland en el TTY1 |
| `.config/gtk-3.0/` | Aspecto de Thunar y de las aplicaciones GTK |
| `.config/hypr/` | Configuración de Hyprland (monitor, atajos, bordes y cursor) y pantalla de bloqueo |
| `.config/kitty/` | Configuración del terminal |
| `.config/spotify-launcher.conf` | Spotify con Wayland nativo, para que no se vea pixelado |
| `.config/quickshell/` | Tema, barra, paneles, ajustes, dock lateral, fondos y scripts de apoyo |

> 💡 Las carpetas de `.config/` replican la ruta que tendrían en `~/.config`.

> ⚠️ **`~/.config/hypr/monitors.lua` no está en el repositorio, a propósito:** lo genera el panel de Pantallas y es propio de cada equipo. Tampoco viajan `~/.local/share/pikson/` (agenda, monitor principal y fondos elegidos) ni las imágenes de `~/Pictures/Fondos`. De la carpeta de GTK solo se guardan `settings.ini` y `gtk.css`.

---

## 📑 Índice
1. [Instalación](#instalacion)
2. [Qué es](#que-es)
3. [Qué incluye](#que-incluye)
4. [Atajos de teclado](#atajos)
5. [Pendiente](#pendiente)

---

<a id="instalacion"></a>
## 1. Instalación

El camino es: **instalar Arch con `archinstall`, clonar este repositorio y lanzar `install.sh`**.

### Paso 0. Si es una máquina virtual (VirtualBox)

Con la máquina **apagada**, en *Configuración → Pantalla*:

| Opción | Valor |
|---|---|
| Controlador gráfico | **VMSVGA** |
| Aceleración 3D | **Habilitada** |
| Memoria de vídeo | **128 MB** |

> ⚠️ Sin esto, **Hyprland aborta al arrancar** y vuelve al `login:`. El script no puede cambiarlo desde dentro.

### Paso 1. Instalar Arch

Arranca con la ISO oficial de Arch (grabada con Rufus en modo *Imagen DD*, o con Ventoy) y ejecuta `archinstall`, eligiendo:

| Apartado | Elección |
|---|---|
| Disco y cargador de arranque | A tu medida (GRUB si hay arranque dual) |
| Usuario | Con permisos de **superusuario** (`sudo`) |
| Teclado | **Inglés (US)** |
| Perfil | **Mínimo**, sin escritorio |
| Red | **NetworkManager** |
| **Paquetes adicionales** | **`git nano base-devel`** |

> ⚠️ Los paquetes adicionales se olvidan con facilidad. Sin `git`, no se puede clonar el repositorio.

### Paso 2. Clonar y ejecutar

Reinicia, entra con tu usuario, clona el repositorio y ejecuta el script:

```bash
git clone https://github.com/Joan005/PikSOn
cd PikSOn
bash install.sh --vm        # o --real en un equipo físico
```

Sin indicar el tipo de equipo, el script pregunta si es una máquina virtual. **No lo ejecutes como root.** Estas son todas las opciones:

| Opción | Efecto |
|---|---|
| `--vm` / `--real` | Tipo de equipo: máquina virtual o equipo físico |
| `--dry-run` | Muestra lo que haría, sin cambiar nada |
| `--all` | Instala todas las aplicaciones opcionales |
| `--minimal` | Instala solo la base, sin aplicaciones opcionales |
| `--apps brave,imv` | Instala solo esas aplicaciones opcionales |
| *(ninguna de las tres anteriores)* | Muestra un menú para elegir las aplicaciones |

### Paso 3. Qué hace el script

Tras mostrar la portada y dejarle **elegir las aplicaciones**, hace ocho pasos:

1. Actualiza el sistema e instala `base-devel` y `git`.
2. Instala `yay`, el ayudante del AUR.
3. Instala los paquetes de `pkglist.txt` y `aur-pkglist.txt`, menos las aplicaciones que no haya elegido.
4. Copia la configuración, guardando antes una copia de lo existente en `~/.config-backup-FECHA`.
5. Activa NetworkManager y PipeWire.
6. Fija la zona horaria y zsh como shell.
7. Aplica lo propio de **VM o equipo real**: en una VM, `virtualbox-guest-utils` y el renderizado por software; en un equipo real, los quita, junto con el modo de captura de la pantalla de bloqueo.
8. Ajusta GTK (tipografía, tema oscuro y cursor) con `gsettings`.

Todo queda registrado en `~/pikson-install.log`, con una lista de avisos al final.

### Paso 4. Lo que queda a mano

Reiniciar; los **controladores de la GPU** si es un equipo real (ver más abajo); ajustar los **monitores** y los **fondos** desde la tuerca; y volver a iniciar sesión en Brave y Discord. Los datos personales (agenda, sesiones) no viajan con el repositorio.

#### Controladores de la GPU (equipo real)

Sin ellos, Hyprland puede abortar al arrancar y volver al `login:` en bucle. Se instalan a mano, según la tarjeta (`lspci -k | grep -EA3 'VGA|3D'`):

| Tarjeta | Paquetes |
|---|---|
| **NVIDIA** (RTX y GTX 16 en adelante) | `nvidia-open nvidia-utils` (con el kernel `linux`) |
| **AMD** | `mesa vulkan-radeon libva-mesa-driver` |
| **Intel** | `mesa vulkan-intel intel-media-driver` |

En NVIDIA, tras instalar, reinicia y comprueba `cat /sys/module/nvidia_drm/parameters/modeset`: debe dar `Y`. Si da `N`, hay que añadir `nvidia_drm.modeset=1` a los parámetros de arranque. Con **systemd-boot y una imagen unificada (UKI)** se hace en `/etc/kernel/cmdline` seguido de `sudo mkinitcpio -P`; los pasos de GRUB no sirven ahí. Prueba siempre con tu usuario, nunca con `root` (Hyprland se niega a arrancar como root).

### Cómo arranca el escritorio

Se entra por el **TTY1** con usuario y contraseña; el `~/.zprofile` lanza `start-hyprland` automáticamente. Si Hyprland falla, vuelve al `login:`: pasa al **TTY2** (`Ctrl derecho + F2` en VirtualBox), donde no se lanza, para ver el error con `start-hyprland`.

> 💡 Si tras una actualización del sistema Quickshell se cierra con el aviso *«Quickshell has crashed, likely due to a Qt version mismatch»*, es que Qt se actualizó y Quickshell sigue compilado contra la versión anterior. Se arregla con `sudo pacman -Syu` (si viene del repositorio oficial) o con `yay -S quickshell --rebuild` (si viene del AUR), y se relanza con `hyprctl dispatch exec qs`. Conviene actualizar siempre con `-Syu` antes de instalar nada suelto: una actualización parcial es la causa más habitual.

---

<a id="que-es"></a>
## 2. Qué es

| Pieza | Qué hace |
|---|---|
| **Hyprland** | El compositor (gestor de ventanas en mosaico), configurado en Lua |
| **Quickshell** | Construye la barra, los paneles, el dock y el fondo con QML |
| **hyprlock** | Pantalla de bloqueo con el mismo tema |
| **kitty** + **zsh** + **starship** | Terminal, shell y prompt |
| **Thunar** | Gestor de archivos, vestido como una extensión de la barra |
| **Brave**, **Discord**, **imv** | Navegador, chat y visor de imágenes |
| **Spotify** y **Steam** | Música y juegos (con su atajo propio) |
| **PipeWire** y **NetworkManager** | Sonido y red |

**La estética** se llama *Pergamino nocturno*: fondo `#34261b`, texto `#f6ebcf`, acento dorado `#e2b564`. Todo el escritorio usa **JetBrains Mono Nerd Font**. El tema vive en un solo fichero (`Theme.qml`) y se repite, adaptado, en kitty, en los bordes de Hyprland, en Thunar y en la pantalla de bloqueo.

> Se desarrolló y probó en **VirtualBox**, y ya funciona en un **equipo real** (NVIDIA RTX 3060, cuatro monitores, arranque dual con Windows 11); ver [Pendiente](#pendiente).

---

<a id="que-incluye"></a>
## 3. Qué incluye

### El instalador

Al ejecutar `install.sh` aparece una **portada**: un planeador hecho de letras moradas, el logo de PikSOn con un degradado de vainilla a cobre, y el subtítulo. El dibujo solo se muestra si la terminal tiene unas 32 filas o más. Todo se dibuja con colores de 24 bits, y en la consola TTY pura se reduce solo a 16 colores y símbolos sencillos.

Antes de instalar, un **selector** deja elegir qué aplicaciones opcionales se quieren, y la base del sistema se instala siempre. Las aplicaciones elegibles están en `opcionales.txt` (Brave, Discord, Thunar con sus dependencias, `imv` y Spotify), cada una con los paquetes que le pertenecen. En el menú, se marca o desmarca cada una con su número (se puede escribir varios juntos, como `13`), `a` marca todas, `n` ninguna y `Enter` continúa. El script **quita en memoria** los paquetes de lo no elegido, sin tocar `pkglist.txt` ni `aur-pkglist.txt`, que se siguen regenerando con `pacman -Qqen` y `pacman -Qqem`. Para añadir una aplicación opcional hacen falta **dos cosas**: su paquete en `pkglist.txt` (o `aur-pkglist.txt`) y una línea nueva en `opcionales.txt`; el selector solo **quita** paquetes de las listas, no los añade.

> 💡 Los **atajos de teclado** de las aplicaciones no elegidas se quedan en `hyprland.lua`: sin la aplicación no hacen nada, y no estorban.

### La barra «solo texto»

Sin cajas ni adornos: texto sobre un degradado suave, con un filete fino de latón debajo. De izquierda a derecha: **workspaces en números romanos** (I a V), el **chip de música**, el **reloj** (en el centro), el **tiempo**, el **volumen**, la **red**, la **campana de avisos**, la **tuerca de ajustes** y el **menú de apagado**. Cada uno abre su panel al pulsarlo, y un clic fuera los cierra.

### Música y letra sincronizada

El chip de música funciona con **cualquier reproductor MPRIS** (Spotify, VLC, el propio Brave con YouTube...). Siempre está visible: con miniatura, título y tiempo, o «Nada suena». Su panel muestra la carátula, el progreso y los controles, y la **letra sincronizada**, que se puede sacar a una columna fija a la derecha de la pantalla.

> 🔒 Las letras vienen de [LRCLIB](https://lrclib.net). Solo se envían el **título y el artista**.

### Dock lateral oculto

En reposo no se ve. Al llevar el ratón al **borde derecho** del **monitor principal** aparece una **tarjeta flotante** de esquinas redondeadas, **a la altura del ratón**, con dos secciones:

- **Ventanas:** una fila por aplicación, con un contador `×2` si tiene varias ventanas abiertas. El clic izquierdo pasa de una ventana a la siguiente de esa aplicación, y el clic derecho cierra una. La aplicación activa va marcada con una pastilla dorada.
- **Segundo plano:** la bandeja del sistema (las aplicaciones que siguen abiertas en segundo plano, como Discord), con un botón «Cerrar» para cerrarlas del todo.

Los iconos son **monocromos**, teñidos con los colores del tema, y solo la tarjeta y una fina franja del borde reciben clics: el resto del borde queda libre.

### Calendario y agenda

Se abre al pulsar el reloj: el mes a la izquierda y las tareas del día a la derecha, con etiquetas de color. Las tareas se guardan en `~/.local/share/pikson/agenda.json`, **fuera del repositorio**.

### Sonido, avisos, tiempo y red

- **Sonido:** salida y micrófono con su volumen y silencio, y la lista de dispositivos de salida.
- **Avisos:** Quickshell hace de servidor de notificaciones, con avisos emergentes, historial y «No molestar».
- **Tiempo:** el actual, las próximas 6 horas y 5 días (datos de Open-Meteo; solo se envían las coordenadas fijas de Barcelona).
- **Red:** un **medallón** de latón con los datos de la conexión. La pestaña de cable muestra datos reales; Wi-Fi y Bluetooth son, de momento, de ejemplo.

### Menú de apagado y pantalla de bloqueo

El menú de apagado ofrece **Bloquear pantalla**, **Cerrar sesión**, **Reiniciar** y **Apagar**; las tres últimas piden una segunda pulsación para confirmarse. **Bloquear** (o `Super + L`) lanza `hyprlock`: el fondo de pantalla desenfocado, la hora grande, la fecha, el usuario y un campo de contraseña con marco dorado. Su configuración está en `~/.config/hypr/hyprlock.conf`.

> ⚠️ En VirtualBox, `hyprlock` solo funciona con `screencopy_mode = 1` (captura por CPU). `install.sh --real` lo retira en un equipo físico, donde la captura por GPU es más rápida. Si el bloqueo se queda mal, pasa al **TTY2** y ejecuta `pkill hyprlock`.

### Ajustes: gestión de pantallas

La **tuerca** abre el panel de ajustes, que tiene dos pestañas: **Pantallas** y **Fondos**. La de Pantallas está pensada para **cualquier equipo**, con uno o varios monitores: un esquema a escala de todos ellos, con su **número y su nombre** (`DP-1`, `HDMI-A-1`...), y selectores de **resolución, frecuencia, escala y rotación**.

- **Identificar:** muestra durante unos segundos, en cada monitor, un cuadro grande con su número, su nombre, su resolución y si es el principal. Sirve para saber cuál es cuál.
- **Colocar junto a:** se elige el monitor de referencia y un lado (↑ ↓ ← →), y el seleccionado se pega exactamente a su borde, centrado y sin solapes. Es más fiable que arrastrar a ojo, aunque el arrastre con imán sigue disponible. Con rotación de 90° o 270° (un monitor vertical) las medidas se intercambian solas.
- **Monitor principal:** el botón **★ Hacer principal** decide en qué monitor se dibujan la **barra, sus paneles y el dock lateral**, y dónde empieza el foco. Se recuerda en `~/.local/share/pikson/principal`, que es propio de cada equipo y no viaja con el repositorio. No cambia en qué monitor se abren las ventanas nuevas.
- **Comprobación:** tras aplicar, el panel lee lo que Hyprland puso de verdad y avisa si no coincide con lo pedido, por ejemplo la rotación.

Todo cambio pasa por **Aplicar**, con una **cuenta atrás de 15 segundos** que revierte sola si no se confirma, como en Windows. «Conservar y guardar» escribe `~/.config/hypr/monitors.lua`.

### Ajustes: fondos de pantalla por monitor

La pestaña **Fondos** de la tuerca deja elegir una imagen distinta para **cada monitor**. El fondo se dibuja en todas las pantallas, con una ventana por monitor. Las imágenes se toman de `~/Pictures/Fondos` (formatos jpg, png y webp): se elige el monitor, se pulsa una miniatura y el fondo cambia. «Predeterminado» devuelve el fondo del repositorio (`wallpaper.jpg`) y «Actualizar lista» vuelve a leer la carpeta. La elección se guarda por nombre de monitor en `~/.local/share/pikson/fondos`, propio de cada equipo. Hyprland ya no dibuja su fondo ni su logo por defecto ni el texto gracioso de abajo (`misc` en `hyprland.lua`).

### Escala: monitores al 100 % e interfaz al 125 %

Los monitores se dejan a **escala 100 %** en Hyprland, de modo que las aplicaciones (sobre todo las de XWayland y los juegos) se dibujan nítidas, sin reescalar. Para que el escritorio no se vea diminuto en pantallas de 1920×1080, la **interfaz de Quickshell se agranda por dentro**: `Theme.qml` define el factor `k` (hoy `1.25`) y `Scaled.qml` dibuja la barra y los paneles a ese tamaño, de modo que el texto y los controles tienen el mismo tamaño que con un 125 % de escala. Para cambiarlo, basta con editar `k` en `Theme.qml`. El selector de escala de la pestaña Pantallas sigue existiendo, pero lo normal es dejarlo en 1.

### Juegos y Steam

Steam se abre con `Super + Shift + S`. Con los monitores a escala 100 %, Steam (que usa XWayland) se ve nítido sin ajustes: el atajo lanza simplemente `steam`. La línea `xwayland = { force_zero_scaling = true }` sigue en `hyprland.lua`, sin efecto con escala 100 %, y sirve de red de seguridad si se vuelve a subir la escala de algún monitor. Para que Steam funcione hacen falta el repositorio `multilib` y el controlador de 32 bits de la GPU (`lib32-nvidia-utils` en NVIDIA).

- **Proton:** con juegos como Overwatch 2, la mejor opción es **Proton Experimental**. Con *GE-Proton 11-17* hubo diez minutos de pantalla negra, tirones y más de 11 GB de RAM.
- **Overwatch 2** (Steam → Propiedades → Opciones de lanzamiento), en el monitor central de 165 Hz:

  ```
  MANGOHUD=1 gamescope -W 1920 -H 1080 -r 165 -f --force-grab-cursor -- gamemoderun %command%
  ```

  `gamescope` arregla el ratón (sin él no detectaba los clics) y los bordes negros alrededor del juego; `gamemoderun` y `MANGOHUD` son opcionales. Paquetes: `gamescope gamemode lib32-gamemode mangohud lib32-mangohud`.
- Los juegos se guardan en `~/.local/share/Steam/steamapps/`.

### Thunar

El gestor de archivos (`Super + E`), con el mismo lenguaje visual que la barra: fondo semitransparente, menús de solo texto, selección dorada y la misma tipografía.

---

<a id="atajos"></a>
## 4. Atajos de teclado

| Atajo | Acción |
|---|---|
| `Super + Enter` | Terminal (kitty) |
| `Super + E` | Gestor de archivos (Thunar) |
| `Super + B` | Brave |
| `Super + D` | Discord |
| `Super + S` | Spotify |
| `Super + Shift + S` | Steam |
| `Super + L` | Bloquear la pantalla |
| `Super + F` | Pantalla completa (la ventana activa) |
| `Super + V` | Alternar la ventana entre mosaico y flotante (la flotante se mueve y redimensiona libremente) |
| `Super + Retroceso` | Cerrar la ventana activa |
| `Super + ←` `→` `↑` `↓` | Mover el foco entre ventanas |
| `Super + 1…5` | Ir al escritorio 1…5 |
| `Super + rueda del ratón` (sin clic) | Cambiar de escritorio |
| `Super + Shift + 1…5` | Mover la ventana al escritorio 1…5 |
| `Super + clic izquierdo` y arrastrar | Mover la ventana |
| `Super + clic izquierdo` mantenido + rueda del ratón | Llevar la ventana agarrada a otro escritorio |
| `Super + clic derecho` y arrastrar | Redimensionar la ventana |
| `Super + Shift + E` | Salir de Hyprland |

> 💡 **Para mover una ventana de escritorio hay dos formas:** con el teclado, `Super + Shift` y el número del escritorio; o con el ratón, manteniendo `Super` y el clic izquierdo sobre la ventana y **girando la rueda**: la ventana va agarrada y llega contigo al escritorio que elijas.

> 💡 **`hyprctl dispatch` solo acepta Lua** en este Hyprland. Una orden antigua como `hyprctl dispatch workspace 2` da un error de sintaxis; la forma buena es `hyprctl dispatch 'hl.dsp.focus({ workspace = 2 })'`. Lo mismo vale para cualquier script que llame a `hyprctl dispatch`.

---

<a id="pendiente"></a>
## 5. 📝 Pendiente

**Hecho hasta ahora**

Barra «solo texto» con workspaces en números romanos; chip de música siempre visible; paneles de música (con letra sincronizada y columna lateral), calendario con agenda, sonido, avisos, tiempo, red (medallón) y menú de apagado; cierre al pulsar fuera; tipografía única; **dock lateral en tarjeta flotante** (ventanas agrupadas por aplicación, bandeja del sistema, iconos monocromos y aparición a la altura del ratón); **tuerca de ajustes con el panel de Pantallas** (esquema a escala, resolución, frecuencia, escala, rotación, arrastre con imán, cuenta atrás de 15 s y guardado permanente en `monitors.lua`, identificar monitores, «colocar junto a» y monitor principal, probados con **4 monitores** en un equipo real); **fondos de pantalla por monitor** desde la pestaña Fondos, sin el fondo ni el logo por defecto de Hyprland; **monitores al 100 % con la interfaz agrandada por dentro** (`Theme.k` y `Scaled.qml`); **Thunar** con aspecto de la barra y visor de imágenes `imv`; **pantalla de bloqueo** con `hyprlock` (`Super + L` y botón de la barra); **barra y dock en el monitor principal**; **Spotify** (`Super + S`) con Wayland nativo y nítido; **Steam** (`Super + Shift + S`) nítido con los monitores a escala 100 %, y **Overwatch 2** funcionando con `gamescope` y Proton Experimental; **`Super + F`** para la pantalla completa; **`install.sh`** con portada, pasos con color y **selector de aplicaciones opcionales** (`--all`, `--minimal`, `--apps`), basado en la versión que ya se probó con éxito en una VM limpia; **PikSOn instalado y funcionando en un equipo real** (NVIDIA RTX 3060, systemd-boot, arranque seguro con `sbctl` y Windows 11 en arranque dual).

**Lo más inmediato: pasar a un equipo real**

- [ ] **Probar el nuevo `install.sh` en una VM limpia** (portada, selector y los ocho pasos con `bash install.sh --vm`), que hasta ahora solo se ha probado con `--dry-run`
- [ ] **`install.sh` v3**: detectar la GPU (`lspci`) e instalar su controlador (NVIDIA con `modeset` y UKI/GRUB según el cargador), `multilib` y **Steam** (instalando antes el controlador de 32 bits `lib32-` de la GPU detectada, porque con `--noconfirm` pacman elegiría uno cualquiera), `gamescope`, `gamemode` y `mangohud` con sus `lib32-`, **Stream Deck** y los iconos de Thunar. Norma: toda aplicación nueva (Steam, Spotify y demás) se añade a `pkglist.txt` (o `aur-pkglist.txt`) **y** a `opcionales.txt`, para que el instalador la descargue sola y el selector pueda quitarla
- [ ] Piezas del escritorio que aún no están y conviene añadir **antes de pasar a un equipo real**: capturas de pantalla (`grim` y `slurp`), portapapeles (`wl-clipboard`), agente de autenticación (polkit, por ejemplo `hyprpolkitagent`) y decidir cómo se entra (TTY con `.zprofile` o un gestor gráfico)
- [ ] **Emojis:** revisar qué paquete de fuentes de emojis hay (`fc-list | grep -i emoji`) y, si falta, instalar `noto-fonts-emoji` y añadirlo a `pkglist.txt`. Hoy, por ejemplo, las listas de Spotify con emojis no se ven; si tras instalarlo siguen sin verse, hará falta una regla de `fontconfig`
- [ ] **Documentar en este manual el arranque seguro (Secure Boot) con `sbctl`**, tal como se hizo en el equipo real (MSI con systemd-boot y UKI): crear las claves, firmar los tres ficheros EFI, entrar en modo «Setup» de la BIOS y registrar las claves con `enroll-keys -m` (con las de Microsoft, para que Windows siga arrancando), y la copia de la clave de BitLocker
- [ ] **Preparar Windows para el arranque dual** (hecho en el equipo real; falta documentarlo): copia de seguridad, **clave de recuperación de BitLocker**, desactivar el «Inicio rápido», reducir la partición **desde Windows**, ajustar la hora (`timedatectl set-local-rtc 1`), GRUB con `os-prober` y, si se puede, **instalar en otro disco físico** para no tocar el arranque de Windows
- [ ] En el equipo real: Wi-Fi y Bluetooth, audio completo y comprobar los **165 Hz** del monitor central
- [ ] Probar la **pantalla de bloqueo** en el equipo real (sin `screencopy_mode`) y, si se desea, la **suspensión automática** tras un minuto bloqueada (con `hypridle`; aparcada por ahora)

**Siguiente, por construir (en este orden)**

- [ ] **Barra y dock en todos los monitores, y escritorios propios por pantalla:** la barra y el dock hoy solo salen en el monitor principal. Habría que dibujarlos en cada pantalla y dar a **cada monitor sus propios 5 escritorios** (por ejemplo con el plugin `split-monitor-workspaces` o con reglas de escritorio por monitor; serían 20 en total con cuatro pantallas), de modo que cada escritorio pertenezca a un monitor
- [ ] **Red + camino de la conexión**: conservar el medallón y añadir un esquema *Equipo → Router → Internet* con las IP, la velocidad y la latencia (con `ping`)
- [ ] **Pantallas, siguientes fases**: 1) filtrar las **escalas válidas** para cada resolución (las que dan un tamaño lógico entero) en lugar de la lista fija; 2) **encender y apagar** monitores (los apagados no salen en `hyprctl monitors -j`; habrá que leer también `hyprctl monitors all -j`); 3) **espejo**; 4) **distribuciones guardadas** (perfiles por equipo o por conjunto de monitores); 5) opcionalmente, que las **ventanas nuevas se abran en el monitor principal**
- [ ] **Fondos, lo que falta:** un botón «Añadir imagen…» para copiar una imagen a `~/Pictures/Fondos` sin tocar ficheros, vista previa a escala en el esquema de cada monitor y una opción para aplicar también el fondo a la **pantalla de bloqueo** (hoy `hyprlock` y el fondo por defecto leen `wallpaper.jpg`, y la ruta del bloqueo lleva el nombre de usuario). A decidir: el ajuste de la imagen (rellenar, ajustar o centrar) y el oscurecimiento para el bloqueo
- [ ] **Minimizar ventanas** (aparcado): Hyprland no tiene minimizar de verdad. Se probó esconder la ventana en un escritorio oculto (`special:minimizadas`) con `hl.dsp.window.move({ workspace = "special:minimizadas", follow = false })` y recuperarla con un clic en su fila del dock, pero **la recuperación desde el dock no funcionó** (el clic no llegaba a lanzar el script) y se retiró todo. Para retomarlo: primero comprobar que el clic del dock llega al código, y usar siempre órdenes en Lua con `hyprctl dispatch`
- [ ] **Más secciones en la tuerca**: apariencia (tema), teclado, energía; y un resumen del sistema
- [ ] **Descargador de vídeos** (idea): panel o app para descargar vídeos de internet con `yt-dlp` y `ffmpeg` (formatos, carpeta, cola de descargas), solo con contenido propio, libre o con permiso
- [ ] **Batería** (en hardware real, si es un portátil)
- [ ] **Sistema**: CPU, RAM, disco y temperatura; al pulsarlo abre Pantallas
- [ ] **Lanzador** (diseño «B»): calculadora, categorías y atajo de teclado
- [ ] **Sonido**: medidor del micrófono en el panel
- [ ] **Sonido, más control:** 1) **elegir la entrada de audio** (micrófono) desde el panel, como ya se elige la salida; 2) **editar los nombres** de los dispositivos de entrada y salida (apodos propios; se guardarían como reglas de WirePlumber en `~/.config/wireplumber/wireplumber.conf.d/`, propias de cada equipo)
- [ ] **Sensibilidad del ratón:** apartado en la tuerca con la velocidad del puntero y el perfil de aceleración (plano o adaptativo), que se aplica en caliente con `hyprctl` y se guarda en la sección `input` de la configuración de Hyprland
- [ ] **Stream Deck:** instalar el software para usarlo en Linux (por ejemplo `streamcontroller` o `streamdeck-ui`, del AUR), con la regla `udev` para no pedir permisos de root, y decidir si entra como opcional del instalador
- [ ] **Ratón Logitech G305 y micrófono Blue:** configurar el ratón con `piper` y `libratbag` (servicio `ratbagd`) y el micrófono con EasyEffects; decidir si entran como opcionales del instalador
- [ ] **Comprobar que se puede teclear** en el campo «Añadir una tarea» del calendario; si no, convertirlo en ventana de capa con foco de teclado
- [ ] **Red y Bluetooth, fases 2 y 3 (hardware real)**: conectar las pestañas Wi-Fi y Bluetooth a `nmcli` y `bluetoothctl` en lugar de los datos de ejemplo; «Escanear redes» y «Escanear dispositivos»; la ficha de contraseña para las redes con candado; y que el botón de latón encienda y apague de verdad
- [ ] **Reproductor**: probar el bucle con Spotify real (en Brave se ve atenuado) y la **cola** con la API web de Spotify (MPRIS no la expone)
- [ ] **Animaciones**: 1) una transición común de apertura de los paneles (escala del 92 % al 100 % con aparición suave, aplicada al **contenido**); 2) movimiento discreto en el medallón de red; 3) cierres animados. Las animaciones en bucle solo deben ejecutarse **mientras el panel está abierto**: en la VM, con renderizado por software, pueden ir entrecortadas

**Thunar**

- [ ] **Iconos Papirus** con `papirus-folders` (carpetas marrones): `sudo pacman -S papirus-icon-theme`, `yay -S papirus-folders`, `sudo papirus-folders -C brown --theme Papirus-Dark` y `gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'`; aparcado por ahora
- [ ] La **franja gris de la papelera**: localizar el nodo con `GTK_DEBUG=interactive thunar`
- [ ] Opcional: regla de ventana para que `imv` se abra flotando; `mpv` (vídeo) y `zathura` (PDF) con `xdg-mime`

**Dock**

- [ ] Comprobar el dock con la **columna de letra abierta** y con varias ventanas en distintos workspaces (¿mostrar solo las del workspace actual?)
- [ ] Vigilar si la tarjeta asoma sin querer al cruzar el ratón al monitor vecino (el borde derecho del principal toca otro monitor); si molesta, añadir un pequeño retardo o pasar el dock al borde izquierdo

**Limpieza del código**

- [ ] Quitar `Theme.spines` y `Theme.wood` (ya sin uso) y renombrar o eliminar `fontSerif`
- [ ] Quitar los bloques `HyprlandFocusGrab` que ya no hacen nada
- [ ] Sacar `ttf-cormorant` de las listas de paquetes y regenerar `pkglist.txt` y `aur-pkglist.txt`
- [ ] Corregir `tempColor` del panel del tiempo (opcional)
- [ ] Pasar al tema los colores propios de los paneles (el latón del medallón, el papel de la carátula, los del panel de Pantallas)
- [ ] Las órdenes `Hyprland.dispatch("workspace N")` de la barra y `hyprctl dispatch focusmonitor` del selector de monitor principal usan el formato antiguo; comprobar que responden y, si no, pasarlas a Lua

**Tema y estética**

- [ ] Fondo de pantalla de tonos cálidos, o tintar el actual hacia sepia
- [ ] Comprobar en `hyprland.lua` las esquinas redondeadas de las ventanas (`rounding`, unos 14 para casar con `Theme.radius`) y la sombra
- [ ] Una única fuente de colores para Quickshell, kitty, Hyprland, GTK y `hyprlock` (hoy están copiados en cinco sitios)
- [ ] Desenfoque de las ventanas (es pesado en la VM)
- [ ] **Escala de la interfaz:** `hyprlock.conf` y kitty no usan `Theme.k`, así que con los monitores al 100 % el texto del bloqueo y del terminal puede verse más pequeño que el de la barra; revisar sus tamaños. Comprobar también que cada panel (calendario, tiempo, red, sonido, avisos, reproductor y letra) se ve bien con `k = 1.25`, y que los selectores de escala del panel de Pantallas no se mezclan con ese factor

**Escritorio**

- [ ] Máscara de entrada en la barra superior (que los huecos no bloqueen clics ni reserven espacio)
- [ ] Distribución de las ventanas: Discord necesita ≈ 940 px de ancho
- [ ] Fusionar `net.sh` y `netinfo.sh` en un único script
- [ ] Quitar el registro de depuración de la línea de arranque de Quickshell

**Repositorio y hardware real**

- [ ] Probar el Wi-Fi y el Bluetooth (`bluez`, `bluez-utils`) con el panel medallón, y revisar el volumen y el silencio con el rango completo
- [ ] GNU Stow para enlazar configuraciones (incluidos `zsh/.zshrc` y `zsh/.zprofile`)
- [ ] Login gráfico (SDDM, greetd con un greeter o uno propio con Quickshell), quitando el bloque de `~/.zprofile`

**Futuro: PikSOn-Sec, un GRUB propio y un USB con menú**

La idea es tener **dos sistemas** en el mismo equipo: **PikSOn**, para el trabajo diario, y **PikSOn-Sec**, para ciberseguridad, sin mezclar las herramientas ofensivas con el sistema de todos los días. Todo es para **aprendizaje y laboratorios**: máquinas vulnerables a propósito, retos CTF, y equipos propios o con autorización por escrito.

- [ ] **PikSOn-Sec** sería **el mismo repositorio con otro perfil** del instalador (`install.sh --perfil cyber`): la misma base y el mismo escritorio, más una lista de herramientas de seguridad (por ejemplo, desde el repositorio BlackArch) y un acento de color distinto para reconocerlo de un vistazo. Se probaría primero en una máquina virtual
- [ ] **Aislamiento entre los dos sistemas.** Con un doble arranque sin cifrar, un PikSOn-Sec comprometido podría leer y manipular PikSOn. Se reduce con: cifrado **LUKS en cada sistema con contraseñas distintas**; no montar nunca las particiones del otro; **una partición de arranque (EFI) propia por sistema**; no compartir `/home`, ni claves, ni contraseñas; contraseña en la BIOS y en GRUB. Lo más fuerte es un **disco físico aparte** para PikSOn-Sec (idealmente un SSD externo) y elegirlo con el menú de arranque de la UEFI
- [ ] **GRUB personalizado**: tema propio en `/boot/grub/themes` (fondo, tipografía con `grub-mkfont`, colores de *Pergamino nocturno*), con las entradas «PikSOn», «PikSOn-Sec», «Windows» (con `os-prober`) y una de rescate. Se hace antes una maqueta visual y se prueba siempre en una VM, conservando una entrada de rescate. El tema viviría en una carpeta `grub/` del repositorio y `install.sh` lo instalaría solo en un equipo real
- [ ] **USB instalador con menú**: arrancar el USB y elegir entre «Instalar PikSOn», «Instalar PikSOn-Sec», «Instalar ambos», probar sin instalar (live) y rescate. Cada entrada pasa una etiqueta al arranque (`pikson=desktop|sec|both`) y un script de la imagen lanza el instalador. Siempre pide confirmar el disco antes de borrar nada. Se hace en tres fases: 1) `archinstall` con la configuración guardada y un único comando; 2) la ISO propia con el menú; 3) la instalación doble y el GRUB con tema. Para «ambos», se abre una raíz tras otra en `/mnt` (`cryptsetup open`, `pacstrap`, `arch-chroot`, `install.sh`, `umount`), de modo que nunca están abiertas a la vez; y los ajustes de usuario (servicios de usuario, `gsettings` y la shell) irían mejor en el primer arranque de cada sistema que dentro del chroot
- [ ] Una **animación** del proceso completo, de unos 100 segundos, hecha como guía de diseño para este instalador

**A largo plazo: una ISO propia con mi Arch**

El flujo de hoy es **sencillo**: ISO oficial de Arch con Rufus, `archinstall`, clonar el repositorio y `bash install.sh`. La idea de **una ISO propia**, que ya lleve dentro el instalador y los dotfiles, se construiría con **archiso** en una VM de Arch y se grabaría después con Rufus en modo DD. **No** consiste en clonar la VM, que no es portable (arrastra los controladores de VirtualBox y los identificadores de disco). No se empieza hasta tener el escritorio terminado e `install.sh` probado en equipo real.

- [ ] 1. Terminar el escritorio, probar `install.sh` en un equipo real y mantener las listas de paquetes al día
- [ ] 2. Perfil de **archiso** (copia del perfil `releng`) con los paquetes necesarios, los dotfiles y el `install.sh` dentro de `airootfs/`, y un `instalar.sh` que arranque solo y lance `archinstall`
- [ ] 3. Compilar los paquetes del **AUR** con `makepkg` y guardarlos en un repositorio local dentro de la ISO (`repo-add`); decidir entre instalación **online** (ISO pequeña; los paquetes oficiales se descargan al instalar) y **offline** (ISO grande con todo)
- [ ] 4. Construir la ISO con `mkarchiso`, probarla en una VM limpia (con y sin UEFI) y, solo entonces, grabarla con Rufus (modo DD) y probar en hardware real. Opcional: un **tema de GRUB propio**
- [ ] Cuidados: **nada secreto dentro** (ni el token de `gh`, ni `agenda.json`, ni `monitors.lua`), la ISO **caduca** (Arch es rolling) y el *Secure Boot* no funciona con estas ISO
