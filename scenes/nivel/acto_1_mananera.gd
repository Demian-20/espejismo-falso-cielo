extends Control

const IMG_PALACIO := preload("res://assets/acto1/palacio_nacional.jpg")
const IMG_MANANERA := preload("res://assets/acto1/mananera_sofia.jpg")
const ESCENA_CUARTO := "res://scenes/nivel/cuarto_mateo.tscn"

const RETRATO_REPORTERO := "res://assets/retratos/reportero.png"
const RETRATO_SOFIA_NORMAL := "res://assets/retratos/sofia_normal.png"
const RETRATO_SOFIA_SERIA := "res://assets/retratos/sofia_seria.png"

const VOZ_NARRADOR := 1.15
const VOZ_REPORTERO := 1.0
const VOZ_SOFIA := 1.22

var _imagen: TextureRect
var _titulo: Label
var _telon: ColorRect


func _ready() -> void:
	Audio.musica("plaza_tarde")
	HUD.mostrar_marcador(false)
	_construir_ui()
	await _reproducir_secuencia()


func _construir_ui() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 0
	add_child(capa)

	_imagen = TextureRect.new()
	_imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	capa.add_child(_imagen)

	_titulo = Label.new()
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_titulo.offset_top = 42
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 32)
	_titulo.add_theme_color_override("font_color", Color.WHITE)
	_titulo.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.95))
	_titulo.add_theme_constant_override("outline_size", 8)
	capa.add_child(_titulo)

	_telon = ColorRect.new()
	_telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_telon.color = Color.BLACK
	_telon.modulate.a = 1.0
	_telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(_telon)


func _reproducir_secuencia() -> void:
	# Título del Acto 1
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_titulo.text = "ACTO 1\nVerdades de Papel"
	_titulo.modulate.a = 0.0
	# El título va sobre el telón negro; después regresa abajo para aparecer con la imagen (#89).
	_titulo.move_to_front()
	var tw := create_tween()
	tw.tween_property(_titulo, "modulate:a", 1.0, 0.9)
	await tw.finished
	await get_tree().create_timer(1.4).timeout
	var tw2 := create_tween()
	tw2.tween_property(_titulo, "modulate:a", 0.0, 0.6)
	await tw2.finished
	_telon.move_to_front()

	# Palacio Nacional por la mañana
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_titulo.offset_top = 42
	_titulo.modulate.a = 1.0
	_titulo.text = "Palacio Nacional — 7:00 AM"
	_imagen.texture = IMG_PALACIO
	await _fundido(0.0, 0.9)
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]A la mañana siguiente. Transmisión nacional desde Palacio Nacional.[/color][/i]", null, VOZ_NARRADOR),
	])

	# Conferencia mañanera
	await _fundido(1.0, 0.5)
	_titulo.visible = false
	_imagen.texture = IMG_MANANERA
	await _fundido(0.0, 0.7)

	await HUD.dialogo([
		HUD.linea("Reportero", "Presidenta Castellanos, anoche en Hermosillo un hombre armado se entregó solo ante la policía confesando varios levantones... y aseguró que tenían protección directa de gente de 'El Güero'.", RETRATO_REPORTERO, VOZ_REPORTERO),
		HUD.linea("Dra. Sofía Castellanos", "Mire, ya revisamos ese reporte desde temprano. Se trata de una persona en evidente estado de crisis y bajo sustancias; cualquiera inventa nombres cuando busca atención.", RETRATO_SOFIA_NORMAL, VOZ_SOFIA),
		HUD.linea("Dra. Sofía Castellanos", "En Sonora y en todo el país hay paz y coordinación. No vamos a darle espacio en los medios a rumores ni a montajes que buscan manchar esta administración.", RETRATO_SOFIA_SERIA, VOZ_SOFIA),
		HUD.linea("Reportero", "Pero los familiares de los desaparecidos en Plaza Zaragoza dicen que—", RETRATO_REPORTERO, VOZ_REPORTERO),
		HUD.linea("Dra. Sofía Castellanos", "Ya respondí esa pregunta. Siguiente tema, por favor.", RETRATO_SOFIA_SERIA, VOZ_SOFIA),
	])

	await _fundido(1.0, 0.8)
	get_tree().change_scene_to_file(ESCENA_CUARTO)


func _fundido(alpha_destino: float, duracion: float) -> void:
	var tween := create_tween()
	tween.tween_property(_telon, "modulate:a", alpha_destino, duracion)
	await tween.finished
