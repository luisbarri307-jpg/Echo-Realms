# Plan de pruebas

Desde la raíz del proyecto, ejecuta `python tools/check_quest.py RUTA_AL_EJECUTABLE_LUAU`. El arnés carga las reglas y el script de servidor con dobles de los servicios de Roblox. La prueba de juego en Studio verifica además la replicación, la presentación del HUD y las entradas del jugador.

| Prueba en Studio | Resultado esperado |
| --- | --- |
| Iniciar con F5 y usar el guante en el punto de aparición | Terreno firme, objetivo visible, aviso de alcance y cero recompensa |
| Llegar al altar y activar Eco | Aparece la pista y el control cambia a Pulso |
| Usar Pulso junto al sello simple | Aparece la pista de una sola voz. El jugador puede volver a intentarlo |
| Usar Pulso junto al sello doble | La proyección revela el cierre del paso. El servidor registra 40 EXP y tres fragmentos |
| Antes de resolver el sello | El puente antiguo permanece invisible y sin colisión |
| Después de resolver el sello | El servidor activa las 7 piezas del puente: visibles, colisionables y con runas visibles |
| Repetir la acción y reaparecer | Se mantiene la recompensa original y el diario sigue disponible |
| Ejecutar dos clientes locales y completar con uno | El segundo jugador conserva su objetivo inicial |
| Usar la acción táctil, E y X en mando | Cada entrada activa la acción contextual. El texto y los botones siguen accesibles |
| Recorrer desde el claro al mirador en un móvil | Registrar modelo, resolución, ritmo de cuadros y puntos donde se pierde el sendero |
| Salir y volver a entrar | La nueva sesión empieza en el claro con la misión disponible |

Las pruebas con jugadores deben recoger dónde miraron al aparecer, cómo interpretaron «dos voces» y qué pudieron entender de la proyección. Medir estos puntos requiere observación humana.

## Resultados del 2 de diciembre de 2026

El arnés ejecutó el script de misión con la CLI de Luau y terminó con código 0. Pasaron los casos de alcance, enfriamiento, descubrimiento con Eco, elección de sellos, recompensa única, aislamiento entre jugadores simulados, personaje vivo y reaparición.

En una sesión real de Studio con cliente y servidor, el equipo utilizó E y F en escritorio y colocó al personaje entre estaciones con las herramientas de prueba. Verificó el rechazo por alcance, la pista de Eco, la respuesta del sello equivocado, el acierto de Pulso, la proyección, 40 EXP y tres fragmentos, el diario y el epílogo. La consola de la sesión quedó sin mensajes de error. Quedan pendientes el recorrido a pie con jugadores, móvil físico, mando físico y la prueba con dos clientes simultáneos.

## Validación reproducible del 3 de diciembre de 2026

- `python tools/build_world.py` reconstruyó `world/Sylvara.rbxmx`.
- La lectura XML confirmó los elementos válidos del modelo generado.
- Rojo 7.7.1 compiló `Sylvara-validation.rbxl` correctamente.
- Luau 0.748 pasó el arnés de misión con alcance, enfriamiento, Eco, sellos, recompensa única y aislamiento entre jugadores.
- StyLua terminó la revisión de formato.
- El puente antiguo quedó definido como siete piezas ocultas y sin colisión antes de completar la misión.
- Prueba real del 3 de diciembre de 2026 en Studio: el servidor asignó 40 EXP y 3 fragmentos, completó `SylvaraAwakened` y activó las 7 piezas con transparencia visible y colisión.
- Validación automatizada con persistencia incluida: alcance, enfriamiento, sellos, recompensa única, reaparición y puente pasan.
- Prueba real del 2 de diciembre de 2026: Studio inició sin errores, completó Eco y el Pulso doble, registró 40 EXP y 3 fragmentos, y activó las 7 piezas visibles y colisionables del puente.
- Validación visual local: el modelo regenerado contiene cascada, gruta, cristal y puente; Studio cargó el HUD, el cristal, la gruta y la cascada en modo Play.
- Validación técnica final: StyLua pasó, Selene pasó con cero errores, Luau pasó el arnés y Rojo compiló ambos lugares.
- Studio Play confirmó HUD, cristal, Kael y RemoteEvent de diálogo.
- Pendiente físico: recorrido con móvil real, mando real y prueba con dos jugadores simultáneos.
- Fase 1 cinematográfica: Runtime Studio confirmó 16 caminos naturales, 12 arcos de ruina, 42 arbustos encantados, Bloom y DepthOfField.
