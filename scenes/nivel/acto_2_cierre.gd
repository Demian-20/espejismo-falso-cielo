extends Control

const IMG_SALIDA := preload("res://assets/acto2/cierre_salida_bodega.jpg")
const IMG_GOLPE := preload("res://assets/acto2/cierre_golpe_levanton.jpg")
const IMG_ANTONIO := preload("res://assets/acto2/cierre_antonio_casino.jpg")

## Cuando exista el siguiente nivel (Casino del Diablo), se conecta solo aquí.
const ESCENA_SIGUIENTE := "res://scenes/nivel/casino_diablo.tscn"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_MATEO_ASUSTADO := "res://assets/retratos/mateo_asustado.png"
const RETRATO_MATEO_HERIDO := "res://assets/retratos/mateo_herido.png"
const RETRATO_MATEO_ENOJADO := "res://assets/retratos/mateo_enojado.png"
const RETRATO_ANTONIO_SERIO := "res://assets/retratos/antonio_serio.png"
const RETRATO_ANTONIO_TRISTE := "res://assets/retratos/antonio_triste.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_ANTONIO := 0.78

var _imagen: TextureRect
var _titulo: Label
var _telon: ColorRect


func _ready() -> void:
	HUD.mostrar_marcador(false)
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

	_titulo = Label.new()
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_titulo.grow_vertical = Control.GROW_DIRECTION_BOTH
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 34)
	_titulo.add_theme_color_override("font_color", Color.WHITE)
	_titulo.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.95))
	_titulo.add_theme_constant_override("outline_size", 8)
	_titulo.modulate.a = 0.0
	capa.add_child(_titulo)

	_telon = ColorRect.new()
	_telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_telon.color = Color.BLACK
	_telon.modulate.a = 1.0
	_telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(_telon)


func _reproducir_cierre() -> void:
	# 1. Mateo saliendo de la bodega con el Libro de Pagos
	_imagen.texture = IMG_SALIDA
	await _fundido(0.0, 0.9)

	await HUD.dialogo([
		HUD.linea("Mateo", "Salí... tengo el Libro de Pagos. Si se lo llevo a Valeria antes del amanecer, no van a poder taparlo.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Mateo", "Pero hay algo que me dejó helado en esos papeles... todos los movimientos de la bodega los firma alguien llamado \"El Mochomo\".", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Mateo", "¿Quién diablos será ese tipo...?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
	])

	# 2. Emboscada por la espalda (silueta oscura) + golpe + corte a negro
	await _fundido(1.0, 0.35)
	_imagen.texture = IMG_GOLPE
	await _fundido(0.0, 0.35)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Unos pasos secos crujen sobre la tierra justo detrás de ti.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "¿Eh—?!", RETRATO_MATEO_ASUSTADO, VOZ_MATEO),
	])

	Audio.reproducir("dano")
	await _sacudir_pantalla()
	_telon.modulate.a = 1.0
	_imagen.texture = null
	await get_tree().create_timer(0.8).timeout

	# 3. Pantalla en negro: inconsciente
	_titulo.text = "Inconsciente..."
	_titulo.move_to_front()
	await _mostrar_texto_central(1.8)
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Horas después... el frío del cemento y el olor a humedad te despiertan poco a poco.[/color][/i]", null, VOZ_NARRADOR),
	])

	# 4. Despertar con parpadeo borroso en el Casino del Diablo frente a Antonio
	_telon.move_to_front()
	_imagen.texture = IMG_ANTONIO
	await _efecto_despertar()

	await HUD.dialogo([
		HUD.linea("Mateo", "Agh... mi cabeza... ¿dónde estoy? Estas ruinas... ¿es el Casino del Diablo?", RETRATO_MATEO_HERIDO, VOZ_MATEO),
		HUD.linea("", "[i][color=#b0b5c4]Tu vista se aclara lentamente bajo el foco parpadeante. Sentado frente a ti hay alguien con gorra negra.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "¿...Antonio? ¡Carnal! ¿Qué haces aquí, también te levantaron?!", RETRATO_MATEO_HERIDO, VOZ_MATEO),
		HUD.linea("Antonio", "Te dije que no te metieras en esto, Mateo. Te lo advertí en tu cuarto y no me hiciste caso.", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
		HUD.linea("Mateo", "...Espera. ¿Por qué no estás amarrado? El recado de la bodega... \"El Mochomo\"... No me digas que tú—", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Antonio", "No tuve opción, bro. Si no trabajo para El Güero, le pasa algo a mi familia. Y tú acabas de robarles el libro con el que pagan hasta Palacio Nacional.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Mateo", "¡Eres mi amigo, Antonio! ¡Esa gente está desapareciendo personas en Hermosillo!", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
		HUD.linea("Antonio", "Y por eso te traje yo aquí antes de que te tiraran en el monte... pero los demás ya vienen en camino.", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
	])

	# 5. Fin del Acto 2
	await _fundido(1.0, 0.9)
	_titulo.text = "FIN DEL ACTO 2\nHilos de Sangre"
	_titulo.move_to_front()
	await _mostrar_texto_central(2.0)

	if ResourceLoader.exists(ESCENA_SIGUIENTE):
		get_tree().change_scene_to_file(ESCENA_SIGUIENTE)
	else:
		_titulo.text = "Continuará..."
		await _mostrar_texto_central(1.8)
		HUD.salir()


func _efecto_despertar() -> void:
	# Dos parpadeos lentos y ligero acercamiento para simular vista borrosa al despertar
	_imagen.pivot_offset = get_viewport_rect().size * 0.5
	_imagen.scale = Vector2(1.08, 1.08)
	var zoom := create_tween()
	zoom.tween_property(_imagen, "scale", Vector2.ONE, 2.4).set_trans(Tween.TRANS_SINE)

	await _fundido(0.55, 0.7)
	await _fundido(0.9, 0.45)
	await _fundido(0.35, 0.65)
	await _fundido(0.75, 0.35)
	await _fundido(0.0, 0.9)


func _sacudir_pantalla() -> void:
	var orig := _imagen.position
	for offset in [Vector2(-14, 8), Vector2(14, -10), Vector2(-10, -6), Vector2(8, 6), Vector2.ZERO]:
		_imagen.position = orig + offset
		await get_tree().create_timer(0.04).timeout


func _mostrar_texto_central(espera: float) -> void:
	var tw := create_tween()
	tw.tween_property(_titulo, "modulate:a", 1.0, 0.8)
	tw.tween_interval(espera)
	tw.tween_property(_titulo, "modulate:a", 0.0, 0.6)
	await tw.finished


func _fundido(alpha_destino: float, duracion: float) -> void:
	var tween := create_tween()
	tween.tween_property(_telon, "modulate:a", alpha_destino, duracion)
	await tween.finished
