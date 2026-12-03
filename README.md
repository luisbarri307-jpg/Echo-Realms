# ECHO REALMS · El Despertar de Sylvara

Un cristal vuelve a emitir después de siglos de silencio. Sigue los faroles desde el claro, escucha la memoria del altar y decide cuál de los dos sellos responde a la señal.

## Jugar en Studio

Abre [El Despertar de Sylvara](El-Despertar-de-Sylvara.rbxl) con Roblox Studio y pulsa **F5**. Camina hasta el altar. Usa **E**, **X** en mando o el botón en pantalla para activar el guante. El objetivo del HUD cambia al descubrir una pista. Al resolver el acertijo podrás consultar tu primera entrada del Diario del Explorador. El avance dura la sesión y se conserva al reaparecer.

## Editar y construir

Al llegar al mirador, lee la inscripción con **F**, **Y** en mando o tocando la indicación. El botón de efectos en el HUD permite reducir el movimiento durante el recorrido.

## Código y modelo

Abre esta carpeta en VS Code. El modelo editable está en `world/Sylvara.rbxmx`. Los cambios hechos directamente en ese archivo se sustituyen al ejecutar el generador. Para cambiar el bosque de forma reproducible, edita `tools/build_world.py`.

Con Python y Rojo 7.7.1 disponibles en la terminal, ejecuta estos comandos desde esta carpeta.

```powershell
python tools/build_world.py
rojo build default.project.json -o Sylvara-local.rbxl
```

Para sincronizar en vivo, abre la copia local en Studio, ejecuta `rojo serve default.project.json` y conecta el complemento Rojo al puerto que indique la terminal. La compilación funciona también sin el complemento. La versión de Rojo está en `rokit.toml`.

Las reglas del guante viven en `src/shared`, la misión en `src/server` y el HUD en `src/client`. Los resultados y controles de aceptación se registran en el [plan de pruebas](docs/TEST_PLAN.md).
