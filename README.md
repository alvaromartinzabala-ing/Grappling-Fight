# GRAPPLING FIGHT — Zstudio (`v0.2.0-Beta`)

> **Beta pública en desarrollo activo.** Los controles, la física continua 2D y el balance de modos pueden cambiar entre parches.

Juego 2D táctico y físico de grappling desarrollado en **Godot 4.8** con *Active Ragdolls* (6 `RigidBody2D` + 5 `PinJoint2D`), suelo continuo sin poses congeladas y audio procedural.

## Descargas (Releases)
- **Linux (`x86_64`):** `Grappling-Fight-0.2.0-Beta-linux-x86_64.tar.gz` — extraer y ejecutar `./Grappling-Fight.x86_64`.
- **Windows (`x86_64`):** `Grappling-Fight-0.2.0-Beta-win64.zip` — extraer y ejecutar `Grappling-Fight.exe`.
- Últimas versiones y pre-releases: `https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases`

## Modos Oficiales (`GI` / `NO-GI`)
- **Judo:** reglas clásicas (`Ippon` o `2 Waza-ari`), reloj `02:00` con *Golden Score*, sin derribos a pierna ni sumisiones.
- **Submission Only:** victoria únicamente por sumisión (*tap-out*), reloj `03:00`.
- **Grappling Libre:** puntos (`+2` derribo/sweep, `+3` pase de guardia, `+4` montada o espalda) y sumisiones.
- **Wrestling:** malla/singlet en `NO-GI`, derribos a pierna, *Pin* (`2.2 s`), *Near Fall* (`+2`), *Escape* (`+1`), *Tech Fall* (`+10`), sin sumisiones.

### Suelo 100 % 2D y Sumisiones
- Posiciones: `SCRAMBLE`, `GUARDIA`, `MONTADA`, `ESPALDA` (y `PIN` en Wrestling).
- Sumisiones: `GUILLOTINA`, `MATALEÓN`, `TRI. BRAZO` (Katagatame), `TOBILLO` (Straight Ankle Lock), `ARMBAR` y `SOLAPA` (exclusiva de `GI`).
- **IA (4 cinturones):** `Blanco → Azul → Violeta → Negro`.

## Controles principales
- **P1:** `A/D` mover/peso/palanca · `S` defensa universal (*Bogyo / Sprawl / Framing*) · `Clic Izq / J` agarrar/presión/apretar · `Clic Der / K` proyectar/*Kaeshi*/paso pesado/puente *Upa* · `Espacio / H` derribo a pierna/pararse/sumisión · `L` atajo *Osoto* / sumisión.
- **P2 (2P Local):** `←/→` · `↓` · `U/I/O` · `P / Shift Der`.
- **Utilidades:** `Shift Izq / Q` **Foco** (cámara lenta *Half Sword*; `Tab` toggle en Práctica Libre) · `Esc` pausa · `M` silencio · `R` reiniciar asalto.

## Novedades `v0.2.0-Beta`
- Intro breve de **Zstudio** saltable (`boot.tscn`) e ícono oficial de dojo (`assets/icon.png` / `icon.ico`).
- Portada viva con sparring **IA vs. IA** silencioso en tiempo real (desactivable desde Opciones).
- **Vestuario del Dojo:** cinturón evolutivo de P1 (`Blanco → Azul → Violeta → Negro`), 4 estilos cosméticos y 3 temas de dojo (`Tradicional`, `Torneo`, `Nocturno`).
- **Guía del Dojo** emergente con 4 pestañas, vistas previas 2D animadas en tiempo real y controles dinámicos.
- **Música procedural** adaptativa, ajustes completos de video/audio/rebinds P1, `F3` FPS, `F11` pantalla completa, logros y sala de **Récords del Dojo** con historial reciente.

## Actualizaciones automáticas (`patch.pck`)
- El bootloader (`scenes/boot.tscn`) verifica `user://updates/state.json` antes de abrir `scenes/main.tscn`.
- El botón de actualizaciones en la portada consulta los releases publicados en GitHub (incluidos `prerelease` como `-Beta`), compara por entero incremental `build`, valida hosts oficiales `https://` de GitHub y comprueba el SHA-256 de `patch.pck` antes de aplicarlo.
- Si una versión futura requiere un binario base nuevo (`min_base_build > BUILD_NUMBER`), ofrece abrir la página oficial del release en el navegador.

## Desarrollo y tests
- Ejecutar suite de regresión: `godot --headless --path . -s res://tests/smoke_test.gd`
- Resolución base: `1280×720` (`canvas_items`), física `60 Hz`.
