# Espejismo: Falso Cielo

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

| Integrante | Rol |
|---|---|
| Demian Leonardo Soto Guerrero (`@Demian-20`) | Narrativa, guion, diálogos, Actos 1–3, Epílogo y arte |
| José Luis Germán Labandera (`@DiabloDelRpg`) | Programación base: escenas, jugador, IA de sigilo, guardado y empaque |
| Filiberto Sañudo (`@filibertosanudo`) | UI/UX (diálogos, HUD, inventario), `GameState`, audio web, créditos y QA |

## Escenas relevantes

### Persecución y sistema de alerta
[docs/img/persecucion.jpg]

### Acto 2 — Hilos de Sangre (Nivel 2: La Bodega)
[docs/img/mateo_hacha.gif]

### Epílogo Final — Revelación de Don Chente y cierre en Hermosillo
[assets/epilogo/epilogo_encuentro_chente.jpeg]

[assets/epilogo/epilogo_altar.jpg]

[assets/epilogo/epilogo_mateo_valeria.jpg]

## Cómo jugar o instalar

### 1. Jugar directo en el navegador (GitHub Pages)
1. Abrir [https://demian-20.github.io/espejismo-falso-cielo/](https://demian-20.github.io/espejismo-falso-cielo/) en Chrome, Edge o Firefox.
2. Esperar a que cargue el paquete WebAssembly y hacer clic dentro del juego para habilitar el audio.

### 2. Descargar ejecutable para Windows
1. Ir a la sección de [Releases (`v1.0.0`)](https://github.com/Demian-20/espejismo-falso-cielo/releases).
2. Descargar el archivo `.zip`, descomprimir todo en una misma carpeta y ejecutar `EspejismoFalsoCielo.exe`.

### 3. Ejecutar desde código fuente (Godot 4.3)
1. Instalar [Godot 4.3 o superior](https://godotengine.org/download) (versión estándar, no la de .NET).
2. Clonar el repositorio:
   ```bash
   git clone [https://github.com/Demian-20/espejismo-falso-cielo.git](https://github.com/Demian-20/espejismo-falso-cielo.git)
