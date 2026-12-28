<div align="center">
  <img src="assets/icon.png" width="128" height="128" alt="GRAPPLING FIGHT — Zstudio" />
  <h1>GRAPPLING FIGHT — Zstudio</h1>
  <p><strong>Combate táctico 2D de grappling con Active Ragdolls y suelo continuo en Godot 4.8</strong></p>
  <p>
    <a href="https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/tag/v0.3.0-Beta">
      <img src="https://img.shields.io/github/v/release/alvaromartinzabala-ing/Grappling-Fight?include_prereleases&label=release&color=D9A94E" alt="Release v0.3.0-Beta" />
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

> **Beta pública en desarrollo activo (`v0.3.0-Beta`, Build 3).** Los controles, la física continua 2D y el balance de reglas pueden evolucionar entre parches.

## Descargas (`v0.3.0-Beta`)

| Plataforma | Archivo | Notas |
| :--- | :--- | :--- |
| **Linux (`x86_64`)** | [`Grappling-Fight-0.3.0-Beta-linux-x86_64.tar.gz`](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.3.0-Beta/Grappling-Fight-0.3.0-Beta-linux-x86_64.tar.gz) | Extraer y ejecutar `./Grappling-Fight.x86_64`. En Wayland/KWin o si falla Vulkan, añadir `--rendering-driver opengl3`. Incluye `icon.png`. |
| **Windows (`x86_64`)** | [`Grappling-Fight-0.3.0-Beta-win64.zip`](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.3.0-Beta/Grappling-Fight-0.3.0-Beta-win64.zip) | Extraer y ejecutar `Grappling-Fight.exe`. |
| **Checksums** | [`SHA256SUMS.txt`](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases/download/v0.3.0-Beta/SHA256SUMS.txt) | Sumas SHA-256 oficiales de los artefactos del release. |

Todos los lanzamientos están disponibles en [GitHub Releases](https://github.com/alvaromartinzabala-ing/Grappling-Fight/releases).

## Actualizaciones automáticas (`patch.pck`)

- **Compatible desde `v0.1.0-Beta` y `v0.2.0-Beta` (`MIN_BASE_BUILD = 1`):** si ya tienes una build anterior, abre el juego, pulsa **Actualizaciones** en el pie de portada para descargar `patch.pck` y selecciona **Reiniciar para aplicar**.
- El bootloader (`scenes/boot.tscn`) valida `user://updates/state.json` y aplica `patch.pck` antes de cargar la escena principal.
- Compara versiones mediante entero incremental `build`, acepta únicamente descargas `https://` desde hosts oficiales de GitHub y verifica obligatoriamente el hash `SHA-256` antes de aplicar cualquier parche. Consulta [SECURITY.md](SECURITY.md) para el detalle completo.

## Características

- **Active Ragdolls 2D:** cuerpo articulado de `6 RigidBody2D` + `5 PinJoint2D` con control PD de postura, límites articulares estrictos (`MAX_JOINT_ERR_PX = 8.0`), agarre corto realista y *Two-Bone IK* procedural.
- **Suelo continuo 100 % 2D (`Ne-waza`):** sin poses congeladas ni pantallas separadas; estados `SCRAMBLE`, `GUARDIA`, `MONTADA`, `ESPALDA` y `PIN` en Wrestling.
- **6 sumisiones diegéticas:** `Guillotina`, `Mataleón`, `Triángulo de Brazo` (*Katagatame*), `Llave de Tobillo` (*Straight Ankle Lock*), `Armbar` y `Solapa` (exclusiva de `GI`).
- **Foco (cámara lenta):** `Shift Izq / Q` ralentiza el tiempo para leer agarres, palancas e impactos (`Tab` toggle en Práctica Libre).
- **IA progresiva de 4 cinturones:** `Blanco → Azul → Violeta → Negro`.

### 3 Disciplinas en UI (4 reglas internas)

| Disciplina | Reglas y victoria | Reloj | Indumentaria / Piernas / Sumisiones |
| :--- | :--- | :---: | :--- |
| **Judo** | `Ippon` o `2 Waza-ari` | `02:00` + *Golden Score* | `GI` / `NO-GI` · Sin piernas · Sin sumisiones |
| **Full Grappling — Clásico** | Puntos (`+2` derribo/sweep, `+3` pase, `+4` montada/espalda) o sumisión | `03:00` | `GI` / `NO-GI` · Piernas sí · 6 sumisiones |
| **Full Grappling — Sub Only** | Únicamente sumisión (*tap-out*) | `03:00` | `GI` / `NO-GI` · Piernas sí · 6 sumisiones |
| **Wrestling** | *Pin* (`2.2 s`), *Near Fall* (`+2`), *Escape* (`+1`), *Tech Fall* (`+10`) o puntos | `02:00` + *Golden Score* | **Solo `NO-GI` (Singlet)** · Piernas sí · Sin sumisiones |

### Novedades de `v0.3.0-Beta` (Pilar 5)

- **Peso real y tono muscular:** masas recalibradas, fricción realista sin rebote (`bounce = 0.0`), límites anatómicos amortiguados en cuello/articulaciones y *Double Leg* más sólido (`DL = 4.273 px`).
- **Caídas con consecuencia y *Ukemi* activo:** impactar de cabeza/rostro sin protegerse dispara `head_slam`/`heavy_fall` (aturdimiento y gasto de stamina); pulsar `S` en la ventana previa ejecuta *Ukemi* activo con sonido dedicado (escalado por cinturón en la IA).
- **Animaciones 2D fluidas** en transiciones de pie, derribos y suelo continuo.
- **Menú deportivo diagonal** con `MenuFxOverlay` (hover deslizante, destello, ráfaga de clic, ribbon contextual y stagger de entrada).
- **Disciplinas simplificadas y portada viva:** **Full Grappling** agrupa *Clásico* y *Sub Only*; **Wrestling** opera estrictamente en *NO-GI (Singlet)*; sparring de portada rotativo en 6 combinaciones multi-disciplina con watchdog anti-stall.
- **Correcciones de estabilidad y auditoría:** esquina sin fricción en Wrestling, limpieza de estado al terminar/empatar, VFX a velocidad 1× real, separación Waza-ari vs. Ippon en récords, sincronización de `_free_attire` y etiquetas dinámicas de rebinds en `ActionDock` y Tutorial.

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

- [ROADMAP.md](ROADMAP.md) — hitos completados y próximos pilares (`Pilar 6` → Modo Carrera).
- [CHANGELOG.md](CHANGELOG.md) — historial de cambios por release.
- [CONTRIBUTING.md](CONTRIBUTING.md) — estándares de código, validación y PRs.
- [SECURITY.md](SECURITY.md) — versiones soportadas, modelo de seguridad del updater y reporte privado.
- [LICENSE](LICENSE) — licencia MIT.
