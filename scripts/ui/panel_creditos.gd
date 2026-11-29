class_name PanelCreditos
extends PanelContainer
## Créditos (#64): foto, nombre y rol de cada integrante, datos de la materia
## y créditos de los recursos. Se abre desde el menú principal.

signal cerrado

const EQUIPO := [
	["José Luis Germán Labandera", "Motor, escenas e IA del narco", preload("res://assets/creditos/german.png")],
	["Demian Leonardo Soto Guerrero", "Narrativa, mapa y cinemáticas", preload("res://assets/creditos/demian.png")],
	["Filiberto Sañudo", "Interfaz, sistemas de juego y audio", preload("res://assets/creditos/filiberto.png")],
]

const RECURSOS := [
	["Motor", "Godot Engine 4.3 (licencia MIT)"],
	["Personajes", "Sprites derivados del sprite base \"Evelyn\"; diseños y retratos de Demian, pasados a pixel art"],
	["Música y efectos", "Compuestos y generados por el equipo con herramientas/generar_audio.py"],
]

var _volver: Button


func _ready() -> void:
	add_theme_stylebox_override("panel", EstiloUI.panel(3, 18))
	var columna := VBoxContainer.new()
	columna.custom_minimum_size = Vector2(900, 0)
	columna.add_theme_constant_override("separation", 8)
	add_child(columna)
	var titulo := EstiloUI.etiqueta("CRÉDITOS", 28, EstiloUI.NOMBRE)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(titulo)
	var juego := EstiloUI.etiqueta("Espejismo: Falso Cielo  ·  Prólogo", 16, EstiloUI.TENUE)
	juego.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(juego)

	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	columna.add_child(fila)
	for integrante in EQUIPO:
		fila.add_child(_tarjeta(integrante[0], integrante[1], integrante[2]))

	columna.add_child(_separador())
	for r in RECURSOS:
		var linea := HBoxContainer.new()
		linea.add_theme_constant_override("separation", 12)
		var nombre := EstiloUI.etiqueta(str(r[0]), 15, EstiloUI.NOMBRE)
		nombre.custom_minimum_size = Vector2(150, 0)
		linea.add_child(nombre)
		var texto := EstiloUI.etiqueta(str(r[1]), 15, EstiloUI.TEXTO)
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linea.add_child(texto)
		columna.add_child(linea)

	columna.add_child(_separador())
	var escuela := EstiloUI.etiqueta("Universidad Tecnológica de Hermosillo  ·  Ingeniería en Desarrollo y Gestión de Software\nCreación de Videojuegos  ·  Profesor: M.C. Iván Rogelio Chenoweth Chenoweth  ·  Hermosillo, Sonora, 2026", 14, EstiloUI.TENUE)
	escuela.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(escuela)
	var gracias := EstiloUI.etiqueta("Gracias por jugar", 18, EstiloUI.NOMBRE)
	gracias.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(gracias)

	_volver = EstiloUI.boton("Volver")
	_volver.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_volver.pressed.connect(cerrar)
	columna.add_child(_volver)


func abrir() -> void:
	visible = true
	_volver.grab_focus()


func cerrar() -> void:
	visible = false
	cerrado.emit()


func _tarjeta(nombre: String, rol: String, foto: Texture2D) -> VBoxContainer:
	var caja := VBoxContainer.new()
	caja.custom_minimum_size = Vector2(290, 0)
	caja.add_theme_constant_override("separation", 6)
	# Marco dorado alrededor de la foto.
	var marco := PanelContainer.new()
	marco.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var estilo := EstiloUI.panel(3, 3)
	estilo.bg_color = EstiloUI.FONDO_CLARO
	marco.add_theme_stylebox_override("panel", estilo)
	caja.add_child(marco)
	var imagen := TextureRect.new()
	imagen.texture = foto
	imagen.custom_minimum_size = Vector2(110, 165)
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Las fotos no son pixel art: se suavizan en lugar del filtro "nearest" del proyecto.
	imagen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	marco.add_child(imagen)
	var etiqueta_nombre := EstiloUI.etiqueta(nombre, 17, EstiloUI.TEXTO)
	etiqueta_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja.add_child(etiqueta_nombre)
	var etiqueta_rol := EstiloUI.etiqueta(rol, 14, EstiloUI.TENUE)
	etiqueta_rol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_rol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja.add_child(etiqueta_rol)
	return caja


func _separador() -> HSeparator:
	var s := HSeparator.new()
	var linea := StyleBoxLine.new()
	linea.color = Color(EstiloUI.BORDE, 0.45)
	linea.thickness = 1
	s.add_theme_stylebox_override("separator", linea)
	return s
