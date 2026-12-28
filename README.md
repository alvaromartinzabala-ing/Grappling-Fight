<div align="center">
  <img src="assets/icon.png" width="128" height="128" alt="GRAPPLING FIGHT — Zstudio" />
  <h1>GRAPPLING FIGHT — Zstudio</h1>
  <p><strong>Combate táctico 2D de grappling con Active Ragdolls y suelo continuo en Godot 4.8</strong></p>
  <p>
    <a href="https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v0.2.0-Beta">
      <img src="https://img.shields.io/github/v/release/alvaromartinzabala-ing/Grappling-Fight?include_prereleases&label=release&color=D9A94E" alt="Release v0.2.0-Beta" />
    </a>
    <a href="https://github.com/alvaromartinzabala-ing/Grappling-Fight/actions/workflows/ci.yml">
      <img src="https://github.com/alvaromartinzabala-ing/Grappling-Fight/actions/workflows/ci.yml/badge.svg" alt="CI Quality" />
    </a>
    <img src="https://img.shields.io/badge/Godot-4.8-478CBF?logo=godotengine&logoColor=white" alt="Godot 4.8" />
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/license-MIT-A83228" alt="MIT License" />
    </a>
  </p>
</div>

> **Beta pública en desarrollo activo (`v0.2.0-Beta`, Build 2).** Los controles, la física continua 2D y el balance de reglas pueden evolucionar entre parches.

## Descargas (`v0.2.0-Beta`)

| Plataforma | Archivo | Notas |
| :--- | :--- | :--- |
| **Linux (`x86_64`)** | [`Grappling-Fight-0.2.0-Beta-linux-x86_64.tar.gz`](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.2.0-Beta/Grappling-Fight-0.2.0-Beta-linux-x86_64.tar.gz) | Extraer y ejecutar `./Grappling-Fight.x86_64`. En Wayland/KWin o si falla Vulkan, añadir `--rendering-driver opengl3`. Incluye `icon.png`. |
| **Windows (`x86_64`)** | [`Grappling-Fight-0.2.0-Beta-win64.zip`](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.2.0-Beta/Grappling-Fight-0.2.0-Beta-win64.zip) | Extraer y ejecutar `Grappling-Fight.exe`. |
| **Checksums** | [`SHA256SUMS.txt`](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.2.0-Beta/SHA256SUMS.txt) | Sumas SHA-256 oficiales de los artefactos del release. |

Todos los lanzamientos están disponibles en [GitHub Releases](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases).

## Actualizaciones automáticas (`patch.pck`)

- **Compatible desde `v0.1.0-Beta` (`MIN_BASE_BUILD = 1`):** si ya tienes `v0.1.0-Beta`, abre el juego, pulsa **Actualizaciones** en el pie de portada para descargar `patch.pck` (~1.34 MiB) y selecciona **Reiniciar para aplicar**.
- El bootloader (`scenes/boot.tscn`) valida `user://updates/state.json` y aplica `patch.pck` antes de cargar la escena principal.
- Compara versiones mediante entero incremental `build`, acepta únicamente descargas `https://` desde hosts oficiales de GitHub y verifica obligatoriamente el hash `SHA-256` antes de aplicar cualquier parche. Consulta [SECURITY.md](SECURITY.md) para el detalle completo.

## Características

- **Active Ragdolls 2D:** cuerpo articulado de `6 RigidBody2D` + `5 PinJoint2D` con control PD de postura, límites articulares estrictos (`MAX_JOINT_ERR_PX = 8.0`), agarre corto realista y *Two-Bone IK* procedural.
- **Suelo continuo 100 % 2D (`Ne-waza`):** sin poses congeladas ni pantallas separadas; estados `SCRAMBLE`, `GUARDIA`, `MONTADA`, `ESPALDA` y `PIN` en Wrestling.
- **6 sumisiones diegéticas:** `Guillotina`, `Mataleón`, `Triángulo de Brazo` (*Katagatame*), `Llave de Tobillo` (*Straight Ankle Lock*), `Armbar` y `Solapa` (exclusiva de `GI`).
- **Foco (cámara lenta):** `Shift Izq / Q` ralentiza el tiempo para leer agarres, palancas e impactos (`Tab` toggle en Práctica Libre).
- **IA progresiva de 4 cinturones:** `Blanco → Azul → Violeta → Negro`.

### 4 Modos Oficiales (`GI` / `NO-GI`)

| Modo | Reglas y victoria | Reloj | Piernas / Sumisiones |
| :--- | :--- | :---: | :--- |
| **Judo** | `Ippon` o `2 Waza-ari` | `02:00` + *Golden Score* | Sin piernas · Sin sumisiones |
| **Submission Only** | Únicamente sumisión (*tap-out*) | `03:00` | Piernas sí · 6 sumisiones |
| **Grappling Libre** | Puntos (`+2` derribo/sweep, `+3` pase, `+4` montada/espalda) o sumisión | `03:00` | Piernas sí · 6 sumisiones |
| **Wrestling** | *Pin* (`2.2 s`), *Near Fall* (`+2`), *Escape* (`+1`), *Tech Fall* (`+10`) o puntos | `02:00` + *Golden Score* | Piernas sí (singlet en `NO-GI`) · Sin sumisiones |

### Novedades de `v0.2.0-Beta`

- **Intro de Zstudio** saltable (`boot.tscn`) e ícono oficial de dojo (`assets/icon.png` / `assets/icon.ico`).
- **Portada viva IA vs. IA:** sparring continuo y silencioso en segundo plano (desactivable desde Opciones).
- **Vestuario del Dojo:** cinturón evolutivo de P1 (`Blanco → Azul → Violeta → Negro`), 4 estilos cosméticos (`Marfil`, `Carbón`, `Carmesí`, `Dorado`) y 3 temas de Dojo (`Tradicional`, `Torneo`, `Nocturno`).
- **Guía del Dojo animada:** popup con 4 pestañas, 16 técnicas reales en vistas previas 2D animadas en tiempo real, badges de legalidad y teclas dinámicas.
- **Sala de Récords y 8 logros:** estadísticas por disciplina (`%`), finalización favorita, sumisión más efectiva, duración promedio e historial de últimos 5 combates.
- **Música procedural adaptativa**, Opciones en 3 pestañas (`VIDEO`/`AUDIO`/`CONTROLES`), reasignación de teclas P1 y accesos compactos a `GitHub` y `Reportar problema`.

## Controles

| Acción | P1 (Ratón + Teclado / Teclado) | P2 (2P Local) |
| :--- | :--- | :--- |
| **Mover / peso / palanca** | `A` / `D` | `←` / `→` |
| **Defensa universal (*Bogyo / Sprawl / Framing*)** | `S` | `↓` |
| **Agarrar / presión / apretar** | `Clic Izq` / `J` | `U` |
| **Proyectar / *Kaeshi* / paso pesado / puente *Upa*** | `Clic Der` / `K` | `I` |
| **Derribo a pierna / pararse / sumisión** | `Espacio` / `H` | `P` / `Shift Der` |
| **Atajo *Osoto-gari* / sumisión** | `L` | `O` |

- **Atajos globales:** `Shift Izq / Q` Foco (cámara lenta) · `F1` dock contextual · `F3` contador de FPS · `F11` pantalla completa · `M` silencio · `R` reiniciar asalto · `Esc` pausa / volver.

## Desarrollo local

- **Requisitos:** Godot `4.8-stable` (viewport base `1280×720`, `canvas_items`, física `60 Hz`).
- Ejecutar el proyecto: `godot --path .`
- Importar recursos: `godot --headless --import --path .`
- Suite de regresión: `godot --headless --verbose --path . -s res://tests/smoke_test.gd`

## Documentación

- [ROADMAP.md](ROADMAP.md) — hitos completados y próximos pilares (`0.3.0-Beta` → Modo Carrera).
- [CHANGELOG.md](CHANGELOG.md) — historial de cambios por release.
- [CONTRIBUTING.md](CONTRIBUTING.md) — estándares de código, validación y PRs.
- [SECURITY.md](SECURITY.md) — versiones soportadas, modelo de seguridad del updater y reporte privado.
- [LICENSE](LICENSE) — licencia MIT.
