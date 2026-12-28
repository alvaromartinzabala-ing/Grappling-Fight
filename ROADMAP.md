# Roadmap — GRAPPLING FIGHT (Zstudio)

## Completados

- [x] **v0.1.0-Beta (Build 1):** vertical slice sólido en Godot 4.8 con Active Ragdolls 2D (`6 RigidBody2D` + `5 PinJoint2D`), suelo continuo 100 % 2D, 4 modos oficiales (`Judo`, `Sub Only`, `Grappling`, `Wrestling`), `GI`/`NO-GI`, 6 sumisiones diegéticas, IA de 4 cinturones, Foco (cámara lenta), Tutorial/Práctica Libre, bootloader `patch.pck` con SHA-256 y CI de releases Linux/Windows.
- [x] **v0.2.0-Beta (Build 2):** identidad Zstudio e ícono oficial, intro saltable, portada viva con sparring IA vs. IA, Vestuario del Dojo (cinturón evolutivo, 4 estilos, 3 temas de Dojo), Guía animada de 16 técnicas, Sala de Récords e historial, 8 logros, música procedural adaptativa, Opciones completas con rebinds P1 y botones compactos de comunidad.
- [x] **Pilar 5 — v0.3.0-Beta (Build 3):** peso real y límites anatómicos (`DL = 4.273 px`), consecuencias de impacto (`head_slam`/`heavy_fall`) vs. *Ukemi* activo (`S`), animaciones 2D fluidas, menú deportivo diagonal (`MenuFxOverlay`), unificación de **Full Grappling** (*Clásico* / *Sub Only*) + **Wrestling** solo *NO-GI (Singlet)*, sparring de portada multi-disciplina anti-stall y fixes de estabilidad/auditoría.

## Próximos hitos

### Pilar 6 — Profundidad de modos y estabilización masiva *(próximo hito inmediato)*
- Nuevas mecánicas específicas sobre los 4 modos existentes (`Judo`, `Sub Only`, `Grappling`, `Wrestling`).
- Auditoría y corrección masiva de bugs de física, suelo, IA y experiencia de usuario.

### Pilares 7 y 8 — Modo Carrera (`Judo` y `Wrestling`)
- Desbloqueo del botón **MODO CARRERA** con dos disciplinas jugables: **Judo** y **Wrestling**.
- Dificultad única y progresiva (sin selector manual de dificultad).
- Récord amateur → profesional y escalera de torneos: **Local → Regional → Nacional → Internacional → Juegos Olímpicos**.
- Personalización y nombre del luchador, categorías de peso y sesiones de entrenamiento entre torneos.
