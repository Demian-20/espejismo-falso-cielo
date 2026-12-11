# Espejismo: Falso Cielo

![Espejismo: Falso Cielo](docs/img/portada.jpg)

Thriller narrativo top-down 2D ambientado en una versión contemporánea de Hermosillo, Sonora. Mateo Tánori, un joven común sin entrenamiento especial, investiga los expedientes que el gobierno oculta tras el discurso del "Falso Cielo". Para avanzar, recolecta evidencias, corrobora testimonios y evade patrullas mientras sus decisiones morales definen el desenlace.

Proyecto de equipo de la materia **Creación de Videojuegos**, Universidad Tecnológica de Hermosillo (UTH).
Profesor: M.C. Iván Rogelio Chenoweth Chenoweth.

## Ficha

| | |
|---|---|
| **Género** | Thriller narrativo de misterio, sigilo e investigación, top-down 2D (pixel art) |
| **Público objetivo** | Jóvenes y adultos (15+) |
| **Motor** | Godot Engine 4.3 o superior (GDScript, OpenGL 3.3 / Compatibility) |
| **Plataforma** | Web (HTML5 en [GitHub Pages](https://demian-20.github.io/espejismo-falso-cielo/)) y Windows 64 bits (`.exe` / `.zip`) |
| **Estado** | Versión Final — Actividad 3 (`v1.0.0`) |

## Equipo

<table>
  <tr>
    <td align="center" width="33%"><img src="assets/creditos/demian.png" width="120" alt="Demian Leonardo Soto Guerrero"><br><b>Demian Leonardo Soto Guerrero</b><br><code>@Demian-20</code><br>Narrativa, guion, diálogos, Actos 1–3, Epílogo y arte</td>
    <td align="center" width="33%"><img src="assets/creditos/german.png" width="120" alt="José Luis Germán Labandera"><br><b>José Luis Germán Labandera</b><br><code>@DiabloDelRpg</code><br>Programación base: escenas, jugador, IA de sigilo, guardado y empaque</td>
    <td align="center" width="33%"><img src="assets/creditos/filiberto.png" width="120" alt="Filiberto Sañudo"><br><b>Filiberto Sañudo</b><br><code>@filibertosanudo</code><br>UI/UX (diálogos, HUD, inventario), <code>GameState</code>, audio web, créditos y QA</td>
  </tr>
</table>

## Escenas relevantes

### Prólogo — Plaza Zaragoza y persecución
![Persecución en el callejón](docs/img/persecucion.jpg)

### Acto 1 — El Archivo Municipal
![Archivo Municipal](docs/img/archivo.jpg)

### Acto 2 — Hilos de Sangre (Nivel 2: La Bodega)
![La Bodega](docs/img/bodega.jpg)

![Mateo con el hacha](docs/img/mateo_hacha.gif)

### Acto 3 — El Casino del Diablo
![Casino del Diablo](docs/img/casino.jpg)

### Epílogo Final — Revelación de Don Chente y cierre en Hermosillo
![Encuentro con Don Chente](assets/epilogo/epilogo_encuentro_chente.jpeg)

![Altar de Día de Muertos](assets/epilogo/epilogo_altar.jpg)

![Mateo y Valeria](assets/epilogo/epilogo_mateo_valeria.jpg)

## Cómo jugar o instalar

### 1. Jugar directo en el navegador (GitHub Pages)
1. Abrir [https://demian-20.github.io/espejismo-falso-cielo/](https://demian-20.github.io/espejismo-falso-cielo/) en Chrome, Edge o Firefox de escritorio.
2. Esperar a que cargue el paquete WebAssembly y hacer clic dentro del juego para habilitar el audio.

### 2. Descargar ejecutable para Windows
1. Ir a la sección de [Releases (`v1.0.0`)](https://github.com/Demian-20/espejismo-falso-cielo/releases).
2. Descargar `Espejismo-Windows.zip`, descomprimirlo y abrir `Espejismo.exe` dentro de la carpeta `Espejismo` (Windows 10/11, 64 bits).
3. Si Windows SmartScreen avisa que la aplicación no es reconocida, elegir **Más información** y luego **Ejecutar de todas formas**.

### 3. Ejecutar desde código fuente (Godot 4.3)
1. Instalar [Godot 4.3 o superior](https://godotengine.org/download) (versión estándar, no la de .NET).
2. Clonar el repositorio:
   ```bash
   git clone https://github.com/Demian-20/espejismo-falso-cielo.git
   ```
3. En Godot, elegir **Importar**, seleccionar el archivo `project.godot` y presionar **F5** para jugar.

## Controles

| Tecla | Acción |
|---|---|
| WASD / Flechas | Caminar |
| E | Hablar, revisar y avanzar el diálogo |
| Shift / Espacio | Correr (en la persecución) |
| Tab / I | Inventario de evidencias |
| Esc / P | Pausa |

**Objetivo:** reunir evidencias sin que te atrapen. Tienes 3 vidas en cada nivel; si te atrapan o te alcanza el fuego pierdes una y regresas al último avance. Lo que decides con Don Chente en el prólogo cambia lo que pasa en el callejón.

## Documentación

- **[Manual de usuario](docs/manual-usuario.md):** controles, objetivo, puntaje, vidas, guardado y problemas comunes.
- **[Reporte de pruebas de la beta](docs/reporte-pruebas-beta.md):** casos de prueba, resultados y bugs encontrados.
- **[CHANGELOG](CHANGELOG.md):** cambios de la `v0.2.0-beta` a la `v1.0.0`.
- **Tablero del proyecto:** las tareas se organizan como tarjetas en [GitHub Projects](https://github.com/users/Demian-20/projects/1/views/1), a partir de los [issues del repositorio](https://github.com/Demian-20/espejismo-falso-cielo/issues).

## Publicación

La versión web se exporta y publica sola con GitHub Actions (`.github/workflows/web.yml`):

- En cada PR hacia `dev` o `main` se exporta el juego para comprobar que la build no se rompe.
- En cada push a `main` (las entregas) se exporta y se publica en la rama `gh-pages`.
- La exportación usa la plantilla web **sin hilos** (`thread_support=false`), porque GitHub Pages no manda los encabezados que necesita la versión con hilos.

## Flujo de trabajo

- **Ramas:** `main` guarda solo versiones entregables, `dev` es la rama de integración y cada tarea va en su propia rama creada desde `dev` (`tipo/número-descripción`, por ejemplo `feat/086-bodega`).
- **Commits:** siguen [Conventional Commits](https://www.conventionalcommits.org/es/) y mencionan el issue, por ejemplo: `feat(ui): caja de diálogo con opciones (#3)`.
- **Pull Requests:** cada rama se integra a `dev` con un PR que incluye descripción, captura o GIF y la línea `Closes #n`.
- **Entregas:** al cierre de cada entrega, `dev` se fusiona en `main`, se marca una versión (`v0.2.0-beta`, `v1.0.0`) y se publica en GitHub Pages.

## Créditos de recursos

- **Sprites de personajes (64×64):** derivados del sprite base "Evelyn" que está en `assets/evelyn/`.
- **Diseños de personajes, retratos e ilustraciones:** diseños de referencia de Demian Leonardo Soto, creados con herramientas de IA y pasados a pixel art.
- **Efectos de sonido y ambiente:** generados por el equipo con `herramientas/generar_audio.py`.
