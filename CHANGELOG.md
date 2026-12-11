# Cambios

Todos los cambios importantes de **Espejismo: Falso cielo**, de la más reciente a la más antigua. Los números entre paréntesis son pull requests e issues del repositorio.

## [v1.0.0] - 2026-12-10

Versión final para la Actividad 3 (Liberación y distribución): el juego completo, del prólogo al epílogo, en web y en Windows.

### Juego

**Acto 1: Verdades de papel**
- Mañanera de la Dra. Sofía Castellanos y cuarto de Mateo (#79, #72).
- Nivel 1, El Archivo: guardia que patrulla, barra de alerta, candado y salida (#78, #77).
- Arte del Archivo, fachada nocturna, guion y guardado en la libreta (#83, #82).
- Marcos de puertas, retrato de Valeria y cierre del Acto 1 (#85).

**Acto 2: Hilos de sangre**
- Inicio del Acto 2: depa en Hermosillo, la tele y retratos (#88); expediente, llamada, cuarto y fachada de la bodega (#96).
- Nivel 2, La Bodega: sicarios, hacha y Libro de Pagos (#92, #86), con el mapa definitivo y sus colisiones (#94).
- Cierre con el levantón y la revelación de Antonio (#98).

**Acto 3: El Casino del Diablo**
- Nivel 3: sigilo entre sicarios, fuego que se extiende al tomar el Libro de Pagos y escape con Antonio siguiendo a Mateo (#103, #101).
- Mapa definitivo, diálogos y cinemáticas de salida del casino (#106).
- Orientación de los personajes en la intro del casino y puente narrativo al epílogo (#108, #107).

**Epílogo**
- Arresto de Sofía Castellanos, mega altar de Día de Muertos, piano original y créditos finales (#104, #102).
- Fotos y nombres del equipo en los créditos finales (#109).

**Prólogo: Plaza Zaragoza**
- Retratos de Don Chente y Doña Carmen con diálogo y ficha de búsqueda (#49).
- Objetos del entorno y Oficial Cárdenas (#52); cinemática de Don Chente y transición al callejón (#56); desenlace del callejón (#58).
- La cámara ya no se sale del mapa y Mateo se regresa solo si empuja contra la orilla (#112, #111).
- Del fin del prólogo se pasa directo al Acto 1 (#110).

### Menú, interfaz y arte
- Pantalla de Créditos en el menú principal (#70, #64).
- Descripciones en el inventario de evidencias (#68, #55).
- Tema musical propio para el menú (#69, #54).
- Portada y carátula del juego (#71, #65).
- Sprites y retratos de la presidenta (#76, #75), animaciones de Mateo con el hacha (#91, #86) y sprite de Antonio (#100, #99).
- Ícono propio y pantalla de carga de Espejismo en lugar del logo de Godot (#62).

### Distribución y documentación
- Exportación para Windows: `Espejismo.exe` con el `.pck` incrustado y el ícono del juego, adjunto al release como `Espejismo-Windows.zip` (#61).
- README final con galería por acto, controles, instalación y fotos del equipo (#113, #66).
- Este CHANGELOG y el release `v1.0.0` (#67).

### Correcciones
- Finales, Reintentar y Don Chente en el flujo nuevo del prólogo (#60, #59), y esos arreglos restaurados en el callejón (#74, #73).
- Conexión del fin del prólogo con la mañanera y del cuarto con el Archivo (#81, #80).
- Cierre del Acto 1 completo e inicio del Acto 2 (#90, #89).
- Godot ya no importa las imágenes de `docs/` (#50).
- Audio en la versión web (#46, #47, #45).

### Equipo
- **Demian Leonardo Soto Guerrero:** narrativa, ilustraciones, mapas y cinemáticas de los tres actos y del epílogo.
- **José Luis Germán Labandera:** exportación para Windows, ícono y pantalla de carga.
- **Filiberto Sañudo:** niveles jugables (Archivo, Bodega y Casino), interfaz, arte de personajes, README y release.

## [v0.2.0-beta] - 2026-11-22

Beta del prólogo para la Actividad 2: el prólogo se puede jugar completo, del menú principal a los dos finales. Notas completas en el [release v0.2.0-beta](https://github.com/Demian-20/espejismo-falso-cielo/releases/tag/v0.2.0-beta).

- Menú principal con Nueva partida, Cargar partida, Cómo jugar, Configuración y Salir (#28).
- Plaza Zaragoza con Doña Carmen, el Oficial Cárdenas, civiles y pistas opcionales (#16, #30).
- Don Chente y la decisión de los $20 (#10); persecución del narco en el callejón (#7).
- Desenlace según la decisión, guardado, punto de control y Reintentar (#11, #28, #30).
- Interactuar con E y correr con Shift (#8); HUD, diálogos, inventario, pausa y Game Over (#3, #12).
- Exportación web automática a GitHub Pages (#14); manual de usuario y reporte de pruebas (#13).

[v1.0.0]: https://github.com/Demian-20/espejismo-falso-cielo/compare/v0.2.0-beta...v1.0.0
[v0.2.0-beta]: https://github.com/Demian-20/espejismo-falso-cielo/releases/tag/v0.2.0-beta
