# Guía de Contribución

Gracias por ayudar a mejorar **GRAPPLING FIGHT — Zstudio**.

## Entorno y estándares

- **Motor:** Godot `4.8-stable`.
- **Lenguaje:** GDScript con tipado estricto (parámetros, retornos y variables).
- **Flujo Git:** trabaja en ramas descriptivas (`feat/...`, `fix/...`, `docs/...`) y usa **Conventional Commits**.
- **Reglas de calidad inviolables:**
  - Prohibido aflojar `MAX_JOINT_ERR_PX = 8.0` o eliminar asserts en `tests/smoke_test.gd`.
  - Mantener **0 errores, 0 warnings y 0 ObjectDB leaks** en ejecuciones headless verbose.
  - Los tests, tutoriales, práctica libre y el sparring de portada no deben escribir ni contaminar `user://records.json`.
  - Todo cambio de interfaz o renderizado 2D requiere verificación visual real con `--rendering-driver opengl3`.

## Validación local antes de abrir un PR

1. Importar recursos:
   `godot --headless --import --path .`
2. Validar scripts (GDScript estricto):
   `for s in scripts/*.gd tests/*.gd; do godot --headless --path . --check-only -s "res://$s"; done`
3. Validar script de manifiesto:
   `sh -n scripts/tools/build_manifest.sh`
4. Ejecutar suite completa de regresión:
   `godot --headless --verbose --path . -s res://tests/smoke_test.gd`
5. Si modificas UI o dibujo procedural, ejecuta una captura real con `--rendering-driver opengl3` e inspecciona las imágenes resultantes.

## Reportes y Pull Requests

- Usa las plantillas en `.github/ISSUE_TEMPLATE/` para bugs y propuestas.
- Completa el checklist de `.github/pull_request_template.md` al abrir tu PR.
- Para vulnerabilidades de seguridad, consulta [SECURITY.md](SECURITY.md).
