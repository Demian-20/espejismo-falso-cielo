extends Control

const IMG_LISTA := preload("res://assets/acto1/cierre_lista.jpg")
const IMG_ANTONIO := preload("res://assets/acto1/cierre_antonio.jpg")
const ESCENA_ACTO_2 := "res://scenes/nivel/acto_2_inicio.tscn"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_ANTONIO := 0.78

var _imagen: TextureRect
var _telon: ColorRect
var _fin_label: Label


func _ready() -> void:
	HUD.mostrar_marcador(false)
	# "Reintentar" repite esta escena en lugar de regresar al Archivo (#89).
	GameState.guardar_punto_control(Vector2.ZERO)
	Audio.musica("plaza_noche")
	_construir_ui()
	await _reproducir_cierre()


func _construir_ui() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 0
	add_child(capa)

	_imagen = TextureRect.new()
	_imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	capa.add_child(_imagen)

	_telon = ColorRect.new()
	_telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_telon.color = Color.BLACK
	_telon.modulate.a = 1.0
	_telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(_telon)

	_fin_label = Label.new()
	_fin_label.text = "FIN DEL ACTO 1"
	_fin_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_fin_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_fin_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	_fin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fin_label.add_theme_font_size_override("font_size", 42)
	_fin_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	_fin_label.modulate.a = 0.0
	capa.add_child(_fin_label)


func _reproducir_cierre() -> void:
	# 1. Mateo revisa la lista impresa del expediente 0314 frente al Palacio de Hermosillo
	_imagen.texture = IMG_LISTA
	await _fundido(0.0, 0.8)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]A unas cuadras del Archivo, Mateo revisa las hojas del expediente bajo un farol.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "Aquí están todos los números e intermediarios... y casi todos terminan en la misma dirección, una bodega en las orillas.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Mateo", "Con esto y lo que publique el contacto de Valeria, ya tenemos por dónde empezar a jalar el hilo.", RETRATO_MATEO, VOZ_MATEO),
	])

	# 2. Antonio observa a Mateo desde las sombras sin que él se dé cuenta
	await _fundido(1.0, 0.5)
	_imagen.texture = IMG_ANTONIO
	await _fundido(0.0, 0.7)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Unas calles atrás, oculto en la sombra de la esquina, alguien observa cómo Mateo se aleja con la carpeta en la mano.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("????", "...Te dije que no te metieras en esto.", null, VOZ_ANTONIO),
	])

	# 3. Cierre del Acto 1
	await _fundido(1.0, 0.9)
	var tw := create_tween()
	tw.tween_property(_fin_label, "modulate:a", 1.0, 1.0)
	tw.tween_interval(1.8)
	tw.tween_property(_fin_label, "modulate:a", 0.0, 0.8)
	await tw.finished
	get_tree().change_scene_to_file(ESCENA_ACTO_2)


func _fundido(alpha_destino: float, duracion: float) -> void:
	var tween := create_tween()
	tween.tween_property(_telon, "modulate:a", alpha_destino, duracion)
	await tween.finished
