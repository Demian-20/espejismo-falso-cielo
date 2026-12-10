extends Control

const IMG_DEPA := preload("res://assets/acto2/depa_hermosillo.jpg")
const IMG_EXPEDIENTE := preload("res://assets/acto2/mateo_leyendo_expediente.jpg")
const IMG_MANANERA := preload("res://assets/acto2/mananera_archivo.jpg")
const ESCENA_CUARTO_ACTO2 := "res://scenes/nivel/cuarto_mateo_acto2.tscn"
const ESCENA_BODEGA := "res://scenes/nivel/bodega.tscn"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_ENOJADO := "res://assets/retratos/mateo_enojado.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_VALERIA_SERIA := "res://assets/retratos/valeria_seria.png"
const RETRATO_VALERIA_ASUSTADA := "res://assets/retratos/valeria_asustada.png"
const RETRATO_SOFIA_NORMAL := "res://assets/retratos/sofia_normal.png"
const RETRATO_SOFIA_SERIA := "res://assets/retratos/sofia_seria.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_VALERIA := 1.32
const VOZ_SOFIA := 1.22

var _imagen: TextureRect
var _titulo: Label
var _telon: ColorRect


func _ready() -> void:
	HUD.mostrar_marcador(false)
	GameState.guardar_punto_control(Vector2.ZERO)
	Audio.musica("plaza_tarde")
	_construir_ui()
	await _reproducir_inicio()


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
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_titulo.grow_vertical = Control.GROW_DIRECTION_BOTH
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 34)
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


func _reproducir_inicio() -> void:
	# Título del Acto 2
	_titulo.text = "ACTO 2\nHilos de Sangre"
	_titulo.modulate.a = 0.0
	_titulo.move_to_front()
	var tw := create_tween()
	tw.tween_property(_titulo, "modulate:a", 1.0, 0.9)
	await tw.finished
	await get_tree().create_timer(1.4).timeout
	var tw2 := create_tween()
	tw2.tween_property(_titulo, "modulate:a", 0.0, 0.6)
	await tw2.finished
	_telon.move_to_front()

	# 1. Fachada del departamento de Mateo en Hermosillo
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_titulo.offset_top = 42
	_titulo.modulate.a = 1.0
	_titulo.text = "Departamentos Centenario, Hermosillo — 8:30 AM"
	_imagen.texture = IMG_DEPA
	await _fundido(0.0, 0.8)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]A la mañana siguiente, Mateo revisa las hojas del expediente 0314 en el escritorio de su cuarto.[/color][/i]", null, VOZ_NARRADOR),
	])

	# 2. POV de Mateo leyendo el expediente 0314
	await _fundido(1.0, 0.45)
	_titulo.visible = false
	_imagen.texture = IMG_EXPEDIENTE
	await _fundido(0.0, 0.6)

	await HUD.dialogo([
		HUD.linea("Mateo", "Todos los nombres de la lista terminan en esa bodega a las orillas de Hermosillo... pero todavía falta ver quién les paga.", RETRATO_MATEO, VOZ_MATEO),
	])

	# Tono y aviso de llamada entrante de Valeria
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.35).timeout
	Audio.reproducir("notificacion")
	await get_tree().create_timer(0.45).timeout
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.35).timeout
	Audio.reproducir("notificacion")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]El celular vibra y suena sobre el escritorio. Llamada entrante: Valeria.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "¡Mateo! Prende la tele ahorita mismo, están pasando la mañanera y mencionaron el Archivo Municipal.", RETRATO_VALERIA_ASUSTADA, VOZ_VALERIA),
		HUD.linea("Mateo", "¿Qué? ¿Ya se dieron cuenta de que falta el expediente?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Valeria", "Escúchala tú mismo... además mi amigo del periódico dejó de contestarme desde anoche.", RETRATO_VALERIA_SERIA, VOZ_VALERIA),
	])

	# 3. Transmisión de Sofía Castellanos tapando lo del Archivo
	await _fundido(1.0, 0.5)
	_imagen.texture = IMG_MANANERA
	await _fundido(0.0, 0.7)

	await HUD.dialogo([
		HUD.linea("Dra. Sofía Castellanos", "Sobre el supuesto incidente en el Archivo Municipal de Hermosillo, queremos aclarar que solo fue un acto menor de vandalismo.", RETRATO_SOFIA_NORMAL, VOZ_SOFIA),
		HUD.linea("Dra. Sofía Castellanos", "No se perdió ningún documento oficial ni existe lista alguna. Todo está respaldado; ya basta de intentar manchar a este gobierno con montajes.", RETRATO_SOFIA_SERIA, VOZ_SOFIA),
		HUD.linea("Mateo", "¡Mentirosa! Tengo el expediente 0314 en mis manos y salen en televisión nacional diciendo que no falta nada.", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
		HUD.linea("Mateo", "Esta noche voy a entrar a esa bodega y voy a sacar la prueba que no puedan tapar.", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
	])

	await _fundido(1.0, 0.8)
	if ResourceLoader.exists(ESCENA_CUARTO_ACTO2):
		get_tree().change_scene_to_file(ESCENA_CUARTO_ACTO2)
	elif ResourceLoader.exists(ESCENA_BODEGA):
		get_tree().change_scene_to_file(ESCENA_BODEGA)
	else:
		await _continuara()


func _continuara() -> void:
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_titulo.text = "Continuará..."
	_titulo.modulate.a = 0.0
	_titulo.visible = true
	_titulo.move_to_front()
	var tw := create_tween()
	tw.tween_property(_titulo, "modulate:a", 1.0, 0.9)
	tw.tween_interval(1.8)
	tw.tween_property(_titulo, "modulate:a", 0.0, 0.6)
	await tw.finished
	HUD.salir()


func _fundido(alpha_destino: float, duracion: float) -> void:
	var tween := create_tween()
	tween.tween_property(_telon, "modulate:a", alpha_destino, duracion)
	await tween.finished
