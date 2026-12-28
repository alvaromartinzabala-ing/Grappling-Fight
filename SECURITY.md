# Política de Seguridad

## Versiones soportadas

| Versión | Estado | Notas |
| :--- | :---: | :--- |
| `0.3.x-Beta` | Soportada | Rama activa de desarrollo y correcciones. |
| `0.2.x-Beta` | Actualizable | Recibe parches vía `patch.pck` (`MIN_BASE_BUILD = 1`) hacia `0.3.0-Beta`. |
| `0.1.x-Beta` | Actualizable | Recibe parches vía `patch.pck` (`MIN_BASE_BUILD = 1`) hacia `0.3.0-Beta`. |

## Modelo de seguridad del auto-updater (`patch.pck`)

El sistema de actualización (`scripts/boot.gd` y `scripts/update_manager.gd`) aplica las siguientes barreras de integridad:

- **Transporte obligatorio:** solo se aceptan URLs `https://`.
- **Lista blanca estricta de hosts:** `github.com`, `objects.githubusercontent.com` y `release-assets.githubusercontent.com`.
- **Protección contra suplantación de autoridad:** rechazo explícito de URLs que contengan `@` (*userinfo spoofing*) o hosts no autorizados.
- **Verificación criptográfica obligatoria:** todo `patch.pck` descargado y cargado se comprueba contra un hash hexadecimal de 64 caracteres usando `FileAccess.get_sha256()` antes de reemplazar o montar el paquete.
- **Guardia de versión monotónica:** el bootloader solo aplica un parche si `saved_build > AppVersion.BUILD_NUMBER`; si el binario base es igual o más nuevo, o si el archivo está corrupto/incompleto, elimina automáticamente los archivos temporales (`state.json`, `patch.pck`, `patch.pck.tmp`).
- **Aislamiento de desarrollo:** la consulta automática y la carga de parches se desactivan en `--headless` y dentro del editor de Godot (`OS.has_feature("editor")`).

## Cómo reportar una vulnerabilidad

Si detectas un problema de seguridad (en el updater, el manifiesto o la ejecución de paquetes), **no abras un issue público**. Envíalo de forma privada mediante GitHub Security Advisories:

- https://github.com/alvaromartinzabala-ing/Grappling-Fight/security/advisories/new

Incluye la versión/build afectada, sistema operativo, pasos para reproducir el problema y evidencia técnica mínima.
