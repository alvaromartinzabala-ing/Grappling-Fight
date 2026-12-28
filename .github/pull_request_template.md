## Resumen
Describe brevemente el cambio y el motivo.

## Checklist de calidad
- [ ] `--check-only` limpio en todos los scripts modificados/nuevos (`scripts/*.gd`, `tests/*.gd`).
- [ ] `godot --headless --verbose --path . -s res://tests/smoke_test.gd` pasa con `SMOKE_TEST_OK`, **0 errores, 0 warnings y 0 ObjectDB leaks**.
- [ ] `MAX_JOINT_ERR_PX = 8.0` se mantiene intacto y no se eliminaron ni debilitaron asserts.
- [ ] Los tests y vistas previas no contaminan `user://records.json`.
- [ ] Si hay cambios de UI o dibujo 2D, se verificaron capturas reales con `--rendering-driver opengl3`.
