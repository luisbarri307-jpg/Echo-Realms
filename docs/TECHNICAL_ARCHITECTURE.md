# Arquitectura técnica

Rojo monta el modelo en `Workspace.Sylvara`, las reglas compartidas en `ReplicatedStorage.EchoShared`, el script de misión en `ServerScriptService.EchoServer` y el HUD en `StarterPlayerScripts.EchoClient`. El generador de Python usa una semilla fija para reconstruir el bosque. La misión se ejecuta enteramente en Roblox.

En la estación de desarrollo se localizaron Studio, VS Code, Git, Python y copias locales de Rojo 7.7.1 y la CLI de Luau. Wally, StyLua, Selene y Blender no aparecieron en PATH durante la inspección. La compilación actual utiliza el modelo y los scripts del repositorio. Las pruebas usan la CLI de Luau y Python.

**Contrato de interacción.** El cliente envía `ActivateResonance` sin argumentos. Roblox identifica al jugador. El servidor consulta su personaje vivo, la posición de su raíz, el enfriamiento individual y el estado de misión. Al principio mide contra el cristal. Tras descubrir el eco, mide contra el sello más cercano. Los rechazos por alcance o sello incorrecto se envían únicamente al solicitante.

**Estado.** El servidor escribe atributos en el jugador, incluido `EcoDescubierto` y la finalización `SylvaraAwakened`. El HUD observa esos cambios y reproduce los efectos locales. Las solicitudes posteriores a la finalización omiten la entrega. Al reaparecer, el jugador conserva sus atributos. Al salir, termina el estado de la sesión y se libera el registro de enfriamiento.
