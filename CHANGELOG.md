# Changelog

Todos los cambios relevantes de **GRAPPLING FIGHT — Zstudio** se documentan siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [0.2.0-Beta] — 2026-12-28 (Build 2)

### Añadido
- Intro breve de **Zstudio · GRAPPLING FIGHT** en `scenes/boot.tscn` (saltable con tecla/clic, omitida en `--headless`, capturas y opción `skip_intro`).
- Portada viva con sparring continuo **IA vs. IA** silencioso y aislado de récords/logros, con toggle `Fondo animado en portada` en Opciones.
- **Vestuario del Dojo:** cinturón evolutivo de P1 (`Blanco → Azul → Violeta → Negro` con modo `AUTO`), 4 estilos cosméticos (`Marfil`, `Carbón`, `Carmesí`, `Dorado`) sincronizados con `Preparar Combate`, y 3 temas de Dojo (`Tradicional`, `Torneo`, `Nocturno`).
- **Guía del Dojo animada:** popup emergente con 4 pestañas (`CONTROLES`, `PROYECCIONES Y DERRIBOS`, `SUELO`, `SUMISIONES`), vistas previas 2D animadas en tiempo real para 16 técnicas reales (`TechniquePreview2D`), badges de legalidad y teclas dinámicas.
- **Sala de Récords del Dojo:** tarjeta interactiva `RÉCORDS LOCALES` con rango de cinturón, modal detallado con `%` de victoria por disciplina, desglose por finalización, sumisión favorita, duración promedio, historial de últimos 5 combates y reinicio en 2 pasos.
- **8 logros** desbloqueables con toast discreto y persistencia migrable en `user://records.json`.
- **Música procedural adaptativa** (`scripts/dojo_music.gd`) con canales independientes para Maestro, Música, SFX e Interfaz (`ui`).
- **Opciones completas en 3 pestañas (`VIDEO`/`AUDIO`/`CONTROLES`):** resolución de ventana, límite de FPS, contador `F3`, brillo de escena (`CanvasModulate`), intensidad de partículas, silencio (`M`), pantalla completa (`F11`) y reasignación de 7 teclas de P1 con bloqueo de teclas reservadas (`Esc`, `F3`, `F11`) e intercambio automático de duplicados.
- Botón `🔒 MODO CARRERA` (bloqueado, `PRÓXIMAMENTE`), botón compacto `? Guía` fuera del stack principal y pie mini con `Actualizaciones`, `GitHub` y `Reportar problema` (URL prellenada con versión, build, SO, arch y GPU).
- Ícono oficial del dojo en `assets/icon.png` (`512×512`) y `assets/icon.ico` (multi-tamaño), aplicado en ventana vía `DisplayServer.set_icon()` e incluido en el paquete Linux.

### Corregido
- `UpdateManager.evaluate_manifest()` ahora muestra la versión efectiva del parche cuando está actualizado.
- `release.yml` lee `MIN_BASE_BUILD` dinámicamente desde `scripts/app_version.gd`.
- Aislamiento de `tests/smoke_test.gd` mediante `persistence_enabled = false` para no contaminar `user://records.json`.
- Pivote centrado en `_pulse_button()` para evitar desbordamiento visual en botones de ancho completo.
- Condición de carrera en `_fade_in_screen()` al interrumpir un fade previo (fija `modulate.a = 1.0`).
- Contorno oscuro en la banda del cinturón en `FighterRenderer2D` para que el cinturón blanco contraste sobre el GI marfil.

## [0.1.0-Beta] — 2026-12-28 (Build 1)

### Añadido
- Base pública inicial de **GRAPPLING FIGHT — Zstudio** en Godot `4.8-stable` con Active Ragdolls 2D (`6 RigidBody2D` + `5 PinJoint2D`, `MAX_JOINT_ERR_PX = 8.0`).
- Suelo continuo 100 % 2D (`SCRAMBLE`, `GUARDIA`, `MONTADA`, `ESPALDA` y `PIN`), 6 sumisiones diegéticas (`Guillotina`, `Mataleón`, `Triángulo de Brazo`, `Llave de Tobillo`, `Armbar`, `Solapa` exclusiva `GI`), modo **Foco** (`Shift Izq / Q`) e IA de 4 cinturones (`Blanco → Azul → Violeta → Negro`).
- 4 modos oficiales (`Judo`, `Submission Only`, `Grappling Libre`, `Wrestling`) en `GI` y `NO-GI`, Tutorial de 6 pasos, Práctica Libre y `ActionDock` contextual.
- Bootloader `scenes/boot.tscn`, auto-updater `patch.pck` con verificación SHA-256 y lista blanca de hosts HTTPS de GitHub, presets de exportación Linux/Windows y workflow `release.yml`.
- Suite `tests/smoke_test.gd` con 0 errores, 0 warnings y 0 ObjectDB leaks.
