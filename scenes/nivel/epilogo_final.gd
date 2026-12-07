extends Control

const IMG_ARRESTO := preload("res://assets/epilogo/epilogo_arresto.jpg")
const IMG_ALTAR := preload("res://assets/epilogo/epilogo_altar.jpg")
const IMG_MATEO_VALERIA := preload("res://assets/epilogo/epilogo_mateo_valeria.jpg")
const IMG_DON_CHENTE := preload("res://assets/epilogo/epilogo_don_chente.jpg")
const AUDIO_CREDITOS := "res://assets/audio/creditos.ogg"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_SONRIENDO := "res://assets/retratos/mateo_sonriendo.png"
const RETRATO_MATEO_CONMOVIDO := "res://assets/retratos/mateo_conmovido.png"
const RETRATO_VALERIA_SERIA := "res://assets/retratos/valeria_seria.png"
const RETRATO_VALERIA_ALEGRE := "res://assets/retratos/valeria_alegre.png"
const RETRATO_VALERIA_SONROJADA:= "res://assets/retratos/valeria_sonrojada.png"
const RETRATO_DON_CHENTE := "res://assets/retratos/don_chente_hibrido_sonriendo.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_VALERIA := 1.32
const VOZ_NOTICIERO := 0.92
const VOZ_CARMEN := 1.12
const VOZ_CHENTE := 0.72

var _imagen: TextureRect
var _titulo: Label
var _telon: ColorRect
var _creditos_contenedor: Control
var _reproductor_piano: AudioStreamPlayer
var _en_creditos: bool = false
var _saltar_creditos: bool = false


func _ready() -> void:
	HUD.mostrar_marcador(false)
	GameState.guardar_punto_control(Vector2.ZERO)
	Audio.musica("plaza_tarde")
	_construir_ui()
	await _reproducir_epilogo()


func _unhandled_input(event: InputEvent) -> void:
	if _en_creditos and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("interactuar")):
		_saltar_creditos = true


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
	_titulo.offset_top = 38
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 30)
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

	_creditos_contenedor = Control.new()
	_creditos_contenedor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_creditos_contenedor.visible = false
	capa.add_child(_creditos_contenedor)

	_reproductor_piano = AudioStreamPlayer.new()
	add_child(_reproductor_piano)


func _reproducir_epilogo() -> void:
	# 1. Noticiero nacional: arresto de la Dra. Sofía Castellanos
	_imagen.texture = IMG_ARRESTO
	_titulo.text = "Dos días después — Noticiero Nacional"
	_titulo.modulate.a = 1.0
	await _fundido(0.0, 0.9)

	await HUD.dialogo([
		HUD.linea("Noticiero", "Última hora: tras la filtración del llamado 'Libro de Pagos' y el expediente 0314 de Hermosillo, fuerzas federales acaban de detener a la Dra. Sofía Castellanos.", null, VOZ_NOTICIERO),
		HUD.linea("Noticiero", "La red de sobornos y complicidad con el grupo conocido como 'El Güero' ya se encuentra bajo investigación federal.", null, VOZ_NOTICIERO),
		HUD.linea("Valeria", "Lo lograste, Mateo... esta vez no pudieron taparlo con ninguna mañanera.", _retrato(RETRATO_VALERIA_ALEGRE), VOZ_VALERIA),
		HUD.linea("Mateo", "No fui solo yo, Valeria. Sin tu ayuda, sin Antonio al final... y sin Don Chente, no habría salido de ahí.", _retrato(RETRATO_MATEO), VOZ_MATEO),
	])

	# 2. Mega Altar de Día de Muertos + inicia la música de piano
	await _fundido(1.0, 1.0)
	_iniciar_piano()
	_imagen.texture = IMG_ALTAR
	_titulo.text = "2 de noviembre — Hermosillo, Sonora"
	await _fundido(0.0, 1.2)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Al pie del Cerro de la Campana, cientos de veladoras iluminan un altar comunitario en memoria de todos los que faltan.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Doña Carmen", "Gracias, m'ijo... por primera vez siento que el nombre de mi hijo ya no está enterrado en el silencio.", null, VOZ_CARMEN),
		HUD.linea("Mateo", "Nadie merecía que los borraran así, Doña Carmen. Nunca los vamos a olvidar.", _retrato(RETRATO_MATEO_CONMOVIDO), VOZ_MATEO),
		HUD.linea("Valeria", "¿Supiste algo más de Antonio?", _retrato(RETRATO_VALERIA_SERIA), VOZ_VALERIA),
		HUD.linea("Mateo", "Se entregó para declarar todo lo que sabía. Va a pagar por lo que hizo... pero cuando más importaba, eligió ser mi amigo otra vez.", _retrato(RETRATO_MATEO), VOZ_MATEO),
	])

	# 3. Momento tranquilo entre Valeria y Mateo
	await _fundido(1.0, 0.7)
	_titulo.visible = false
	_imagen.texture = IMG_MATEO_VALERIA
	await _fundido(0.0, 0.9)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Valeria da un paso hacia Mateo y toma su mano con suavidad bajo la luz cálida de las veladoras.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "Oye, Mateo... ya que por fin podemos respirar tranquilos... cuando acabe esta noche, ¿me dejas invitarte ese café que te debo?", _retrato(RETRATO_VALERIA_ALEGRE), VOZ_VALERIA),
		HUD.linea("Valeria", "Digo... si tú también quieres que intentemos algo más que solo meternos en problemas.", _retrato(RETRATO_VALERIA_SONROJADA), VOZ_VALERIA),
		HUD.linea("Mateo", "Me encantaría, Valeria. Contigo a mi lado... creo que hasta este cielo se siente un poco más real.", _retrato(RETRATO_MATEO_SONRIENDO), VOZ_MATEO),
	])

	# 4. Despedida de Don Chente desvaneciéndose en la noche
	await _fundido(1.0, 0.8)
	_imagen.texture = IMG_DON_CHENTE
	await _fundido(0.0, 1.0)

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Un viento tibio levanta los pétalos de cempasúchil. Al voltear hacia la orilla de la escalinata, Don Chente te dedica una última sonrisa mientras se desvanece en humo oscuro y luz dorada.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Don Chente", "Hiciste bien, muchacho. Cuando la verdad brilla, las sombras ya no mandan aquí.", _retrato(RETRATO_DON_CHENTE), VOZ_CHENTE),
		HUD.linea("Mateo", "Gracias por todo, Don Chente...", _retrato(RETRATO_MATEO_CONMOVIDO), VOZ_MATEO),
	])

	# 5. Cierre y créditos finales mientras sigue sonando el piano
	await _fundido(1.0, 1.4)
	_imagen.texture = null
	await _mostrar_creditos()

	if _reproductor_piano.playing:
		var tw_audio := create_tween()
		tw_audio.tween_property(_reproductor_piano, "volume_db", -40.0, 1.2)
		await tw_audio.finished
		_reproductor_piano.stop()

	HUD.salir()


func _iniciar_piano() -> void:
	for hijo in Audio.get_children():
		if hijo is AudioStreamPlayer:
			hijo.stop()
	if ResourceLoader.exists(AUDIO_CREDITOS):
		_reproductor_piano.stream = load(AUDIO_CREDITOS)
		_reproductor_piano.volume_db = -24.0
		_reproductor_piano.play()
		var tw := create_tween()
		tw.tween_property(_reproductor_piano, "volume_db", -4.0, 2.0)


func _mostrar_creditos() -> void:
	_creditos_contenedor.visible = true
	_creditos_contenedor.move_to_front()

	var texto := Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 26)
	texto.add_theme_color_override("font_color", Color(0.96, 0.93, 0.86))
	texto.text = """ESPEJISMO: FALSO CIELO


— EQUIPO DE DESARROLLO —

Demian Leonardo Soto Guerrero
Filiberto Sañudo
José Luis Germán Labandera


— UNIVERSIDAD TECNOLÓGICA DE HERMOSILLO —

Creación de Videojuegos
Prof. M.C. Iván Rogelio Chenoweth Chenoweth


— GRACIAS POR JUGAR —

"Mientras alguien los nombre,
no han desaparecido."


[Presiona E o Espacio para volver al menú]"""

	var alto_pantalla := get_viewport_rect().size.y
	var ancho_pantalla := get_viewport_rect().size.x
	texto.size = Vector2(ancho_pantalla, 900)
	texto.position = Vector2(0, alto_pantalla + 40)
	_creditos_contenedor.add_child(texto)

	_en_creditos = true
	var destino_y := -texto.size.y - 40.0
	var velocidad := 48.0

	while texto.position.y > destino_y and not _saltar_creditos:
		texto.position.y -= velocidad * get_process_delta_time()
		await get_tree().process_frame

	_en_creditos = false
	await get_tree().create_timer(0.5).timeout


func _retrato(ruta: String) -> Variant:
	return ruta if ResourceLoader.exists(ruta) else null


func _fundido(alpha_destino: float, duracion: float) -> void:
	var tween := create_tween()
	tween.tween_property(_telon, "modulate:a", alpha_destino, duracion)
	await tween.finished
