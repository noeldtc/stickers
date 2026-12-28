# Prueba emulador: rediseño "pegatinas"

## Objetivo
Comprobar el rediseño visual (fondo punteado oscuro, stickers con borde blanco, botones lima, fuente Manrope) en modo oscuro, claro, idioma español, letra 1.5 y horizontal (solo editor). Resultado esperado: flujos completos sin excepciones de Flutter ni `RenderFlex overflow` en logcat.

## Preparación
- AVD usado: `lanevera_test` (el proyecto no tiene AVD propio; `lanflix_test` y `workout_tmp` existen).
- Arranque (en segundo plano, `emulator start` da timeout):
  `/home/noel/Android/Sdk/emulator/emulator -avd lanevera_test -no-window -no-audio -gpu swiftshader_indirect -no-snapshot`
- Esperar: `adb -s emulator-5554 shell getprop sys.boot_completed` = `1`.
- APK: `build/app/outputs/flutter-apk/app-debug.apk` (ya compilado, no se recompila). applicationId `de.loicezt.stickers`.
  `adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-debug.apk`
- Imágenes de prueba (PIL, fuera del repo): 5 PNG de 512x512 con círculo blanco y transparencia, 1 PNG grande 1200x800, 1 JPG pequeño. Se suben a `/sdcard/Download/pegatinas_test/` y se escanean con `am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE`.
- Tema: `adb shell cmd uimode night yes|no`. Idioma: Ajustes > Idioma (es el desplegable de la derecha, no la fila). Letra: `settings put system font_scale 1.5`. Horizontal: `settings put system accelerometer_rotation 0; settings put system user_rotation 1`.
- Scripts auxiliares (no van al repo): helper de UI que vuelca `uiautomator dump` y toca por `content-desc` o `text`.

## Pasos
1. **Inicio vacío:** abrir la app. Tocar `Create Pack` (content-desc) > campo nombre (primer EditText), borrar con `KEYCODE_DEL` y escribir > campo autor (segundo EditText) `Tester` > `Add` (content-desc). Crear Viajes, Gatos (nombre largo), Memes, Trabajo.
2. **Pegar sticker:** `Paste new sticker` (content-desc) > selector de Android: `Show roots` > `Downloads` > `pegatinas_test` > título `sticker1.png` (el texto; la miniatura abre Fotos) > pantalla `Elige un pack` > `Viajes. Sin stickers...` (content-desc) > recorte `Done` / `Listo` > editor > `Pegar en Viajes` / `Paste into Viajes`. Vuelve a inicio con atrás: la pila es inicio > pack > atrás > inicio.
3. **Mantener pulsado un montón:** `input swipe X Y X Y 1000` sobre el tile. Hoja con Dismiss / Duplicate / Edit / Delete. `Duplicate` crea "Trabajo (copia)" y el inicio se refresca. `Delete` abre diálogo de confirmación (botón `Delete` en x≈767, y≈1301) y luego snackbar con `Deshacer` que restaura el pack (hay que tocar Deshacer en unos segundos).
4. **Pantalla de pack:** cuadrícula de 30 huecos (ocupados, hueco lima "+", vacíos). Tocar sticker abre diálogo (Mover antes/después, Usar como icono, Compartir, Copiar, Borrar). `Show menu` (content-desc) abre Edit / Duplicate / Delete. `Export` abre el selector de compartir (Viajes.zip). Botón `Add to WhatsApp` deshabilitado con menos de 3 stickers (texto `You need at least 3 stickers`).
5. **Editor:** `Draw` / `Dibujar` > `input tap` sobre un color (fila a y≈1891) > `input swipe` sobre el lienzo. `Undo`/`Redo` arriba. `Quality` abre Max / Balanced / Small / Auto / Custom (content-desc).
6. **Idioma español y tema claro:** Ajustes > desplegable de idioma > `Español`. Tema claro con `cmd uimode night no`. Letra 1.5 y horizontal en el editor.

## Cómo comprobarlo
- Inicio: tiles en 2 columnas con etiqueta "nombre + número"; hueco `Create Pack` / `Crear pack`.
- Sticker guardado sin borde blanco añadido por la app: se comparó el primer píxel opaco de la fila central del webp guardado (`app_flutter/packs/...` vía `run-as`) con el PNG fuente: mismo x (60). El borde blanco visible es el del propio PNG de prueba.
- Logcat: `adb -s emulator-5554 logcat -d --pid=$(adb -s emulator-5554 shell pidof de.loicezt.stickers)` y filtrar `E flutter`, `EXCEPTION|CAUGHT|overflowed`.

## Problemas encontrados
- **Texto del editor rompe la app (FALLO):** al tocar `Add Text`/`Texto` aparece la pantalla roja de error "Fonts registry not initalized yet!". Causa en el log: `FontsRegistry.init` falla con `PlatformException(java.io.EOFException: Reached EOF, file size=0)` (`image_editor` registra fuentes de 0 bytes). Los ficheros `app_flutter/bundled_fonts<Familia>.ttf` (sin separador, están en `app_flutter/` y no en `bundled_fonts/`) quedan con 0 bytes en la primera instalación y persisten entre arranques. `_registerBundledFont` crea el fichero antes de escribirlo, y `loadFonts` se ejecuta dos veces ("Registering fonts..." aparece dos veces). Revisar `lib/src/fonts_api/fonts_registry.dart` (líneas 14-27 y 46-62). Además, `sans-serif` no tiene asset.
- **Recorte en horizontal (FALLO):** en horizontal, `Listo` en el recorte muestra "No se pudo cargar el archivo" con `Unsupported operation: Infinity or NaN toInt` (log `[Crop] No se pudo recortar`, `lib/src/pages/crop_page.dart:304`). En vertical funciona.
- **Textos hardcodeados en español** con el idioma en inglés: `crop_page.dart` (Rectángulo, Redondeado), `sticker_sheet.dart` (`Sticker N de M. Toca para editar`, `Añadir sticker, N de 30`), `edit_sticker_dialog.dart` (`Mover antes`, `¿Borrar este sticker?`).
- **Trazo en horizontal (no concluyente):** un trazo de (400,500) a (700,500) apareció en torno a (314..566, 400), desplazado. Dos trazos posteriores en y=600-800 no se vieron. Vertical: el trazo cae donde se toca (verificado).
- Tras el fallo de fuentes, el editor deja de funcionar hasta reiniciar la app.
- Observación menor: con 6 packs el tile `Create Pack` queda debajo del pliegue y hay que hacer scroll para verlo.
- Sin `RenderFlex overflow` en logcat tras los flujos de vertical oscuro, vertical claro con letra 1.5 y horizontal del editor (no se revisó cada captura en detalle).

## Último resultado
- Fecha: 2026-12-28. Commit: `bf97448` (HEAD de la worktree) con cambios sin commit en `feat/pegatinas`.
- Resultado: FALLO (Texto del editor y recorte en horizontal). Resto de flujos OK.

## Verificación 2 (2026-12-28, tras el arreglo de fuentes)
Coordinador: comprobar (1) Texto y guardado sin error, y (2) trazo en horizontal en coordenadas reales del dispositivo.

- **Emulador:** `lanevera_test` ya estaba en uso por otro chat (emulator-5556), así que se usó `lanflix_test` (emulator-5558). No se tocaron `workout_tmp` (5554) ni `lanevera_test` (5556). Se apagó el 5558 al terminar.
- **Instalación:** `adb -s emulator-5558 install -r build/app/outputs/flutter-apk/app-debug.apk` (APK de las 10:16, sin borrar datos). Para simular los .ttf vacíos de la instalación anterior, se vaciaron con `run-as de.loicezt.stickers sh -c ': > app_flutter/bundled_fonts*.ttf'`, se reinició la app y los ficheros se recuperaron (73992, 610992, 396740 bytes…). Sin `EOFException` ni "Fonts registry" en logcat.
- **(1) Texto: OK.** Editor > `Add Text` abre el diálogo con fuentes (Classic, Stencil, Lobster…). Se escribe "Hola", `Done` (content-desc, 540,184) y `Paste into Viajes`. Sin error. El webp guardado contiene el texto "Hola" (comprobado componiéndolo sobre fondo oscuro). Logcat sin excepciones.
- **(2) Trazo en horizontal: FALLO.** Con coordenadas reales (2400x1080, lienzo de la imagen aprox. x 306..1098, y 200..992):
  - Vertical (referencia, 1080x2400): trazo horizontal en y=1250 (mitad inferior del lienzo 530..1514) dibujado en y=1249, x 238..862 (con casquillos). Correcto.
  - Horizontal: trazo `input swipe 600 300 600 900` dibujado en x 658..684 (centro 671, deberían ser 600), y 316..990 (se corta en el borde inferior). Trazo `400,600 -> 1000,600` dibujado en y 684..710 (deberían ser 600). Un toque en (900,350) dibujó en (1043,386).
  - Patrón: el trazo sale escalado ~1,25 y desplazado respecto al toque, el desfase crece hacia la derecha y hacia abajo. Por debajo de y≈830 (coordenadas de toque) el trazo queda fuera del lienzo y no se ve (`swipe 400,850 -> 1000,850` no dejó píxeles). Causa probable: mapeo táctil del lienzo en horizontal (no revisado en el código; ojo a la transformación de coordenadas del editor al rotar).
  - Medición: script de color sobre captura a resolución completa (`screencap` sin reducir), filtrando el color del trazo.

Capturas (fuera del repo): `.../scratchpad/emu/vert_trazo.png` (vertical), `hz_vert600.png`, `hz_h600.png`, `hz_p900.png` (horizontal).

Observaciones pendientes del arreglo de fuentes: `_registerBundledFont` sigue construyendo la ruta como `"${fontsDir.path}$family.ttf"` (sin separador), así que los ficheros quedan en `app_flutter/` y no en `bundled_fonts/`. No afecta al fallo, pero conviene corregirlo.

## Último resultado (verificación 2)
- Fecha: 2026-12-28, APK de las 10:16 (worktree con cambios sin commit en `feat/pegatinas`, HEAD `bf97448`).
- Resultado: **FALLO parcial**. Texto OK (guardado sin error). Trazo en horizontal FALLO (desplazado, escalado y cortado por debajo de y≈830). Vertical OK.
