extends Control
## Epílogo final y créditos de Espejismo: Falso Cielo.
## Flujo:
## 1. Camino nocturno fuera del Casino del Diablo -> Encuentro y revelación de Don Chente (Tezcatlipoca).
## 2. Llamada de Valeria (fondo oscuro + retratos) reaccionando a Antonio / El Mochomo.
## 3. Noticiero -> Caída y arresto de la Dra. Sofía Castellanos.
## 4. 2 de noviembre -> Mega Altar de Día de Muertos (arranca el piano).
## 5. Mirador -> Mateo y Valeria mirando Hermosillo.
## 6. Despedida lejana de Don Chente.
## 7. Créditos finales con regreso al menú.

const IMG_ENCUENTRO_CHENTE := "res://assets/epilogo/epilogo_encuentro_chente.jpeg"
const IMG_ARRESTO := "res://assets/epilogo/epilogo_arresto.jpg"
const IMG_ALTAR := "res://assets/epilogo/epilogo_altar.jpg"
const IMG_MATEO_VALERIA := "res://assets/epilogo/epilogo_mateo_valeria.jpg"
const IMG_DON_CHENTE := "res://assets/epilogo/epilogo_don_chente.jpg"

const MUSICA_CREDITOS := "res://assets/audio/creditos.ogg"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_MATEO_HERIDO := "res://assets/retratos/mateo_herido.png"
const RETRATO_MATEO_TRISTE := "res://assets/retratos/mateo_triste.png"
const RETRATO_MATEO_SONRIENDO := "res://assets/retratos/mateo_sonriendo.png"
const RETRATO_MATEO_CONMOVIDO := "res://assets/retratos/mateo_conmovido.png"

const RETRATO_VALERIA_ASUSTADA := "res://assets/retratos/valeria_asustada.png"
const RETRATO_VALERIA_PREOCUPADA := "res://assets/retratos/valeria_preocupada.png"
const RETRATO_VALERIA_SERIA := "res://assets/retratos/valeria_seria.png"
const RETRATO_VALERIA_ALEGRE := "res://assets/retratos/valeria_alegre.png"
const RETRATO_VALERIA_SONROJADA := "res://assets/retratos/valeria_sonrojada.png"

const RETRATO_CHENTE_SERIO := "res://assets/retratos/don_chente_hibrido_serio.png"
const RETRATO_CHENTE_SONRIENDO := "res://assets/retratos/don_chente_hibrido_sonriendo.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_VALERIA := 1.32
const VOZ_CHENTE := 0.85
const VOZ_REPORTERA := 1.22

var _fondo: ColorRect
var _imagen: TextureRect
var _titulo: Label
var _velo: ColorRect
var _piano: AudioStreamPlayer
var _saltando_creditos: bool = false


func _ready() -> void:
	get_tree().paused = false
	HUD.mostrar_marcador(false)
	HUD.ocultar_aviso()
	HUD.ocultar_tension()
	if Audio.has_method("detener_musica"):
		Audio.detener_musica()
	_construir_interfaz()
	_ejecutar_epilogo()


func _construir_interfaz() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	_fondo = ColorRect.new()
	_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fondo.color = Color.BLACK
	add_child(_fondo)

	_imagen = TextureRect.new()
	_imagen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_imagen)

	_titulo = Label.new()
	_titulo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_titulo.offset_top = 28
	_titulo.offset_bottom = 90
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 32)
	_titulo.add_theme_color_override("font_color", Color.WHITE)
	_titulo.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.95))
	_titulo.add_theme_constant_override("outline_size", 8)
	_titulo.visible = false
	add_child(_titulo)

	_velo = ColorRect.new()
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_velo.color = Color.BLACK
	_velo.modulate.a = 1.0
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_velo)

	_piano = AudioStreamPlayer.new()
	_piano.bus = "Master"
	add_child(_piano)


func _fundido(alfa: float, duracion: float = 0.8) -> void:
	var t := create_tween()
	t.tween_property(_velo, "modulate:a", alfa, duracion)
	await t.finished


func _mostrar_escena(ruta_imagen: String, texto_titulo: String = "") -> void:
	await _fundido(1.0, 0.6)
	if ruta_imagen != "" and ResourceLoader.exists(ruta_imagen):
		_imagen.texture = load(ruta_imagen)
		_imagen.visible = true
	else:
		_imagen.texture = null
		_imagen.visible = false
	_titulo.text = texto_titulo
	_titulo.visible = texto_titulo != ""
	await _fundido(0.0, 0.9)


func _iniciar_piano() -> void:
	if not ResourceLoader.exists(MUSICA_CREDITOS):
		return
	var stream := load(MUSICA_CREDITOS) as AudioStream
	if stream == null:
		return
	_piano.stream = stream
	_piano.volume_db = -24.0
	_piano.play()
	var t := create_tween()
	t.tween_property(_piano, "volume_db", -2.0, 2.5)


func _ejecutar_epilogo() -> void:
	# =========================================================================
	# 1. CAMINO NOCTURNO — REVELACIÓN DE DON CHENTE (TEZCATLIPOCA)
	# =========================================================================
	await _mostrar_escena(IMG_ENCUENTRO_CHENTE, "A las afueras del Casino del Diablo — esa misma noche")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Las sirenas apenas empiezan a sonar a lo lejos. Mateo camina tambaleándose por la carretera solitaria con el Libro de Pagos y la memoria USB apretados contra el pecho.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("", "[i][color=#b0b5c4]Bajo el único poste encendido del camino, una figura conocida ya lo está esperando.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "¿Don Chente...? ¿Qué hace aquí tan lejos de la plaza? Usted... allá atrás, en el casino... ¡esas sombras eran usted!", RETRATO_MATEO_HERIDO, VOZ_MATEO),
		HUD.linea("Don Chente", "Tranquilo, muchacho. Respira. Ya saliste del fuego.", RETRATO_CHENTE_SERIO, VOZ_CHENTE),
		HUD.linea("Mateo", "Primero en el callejón, y ahora aquí. Ninguna persona normal puede hacer eso... ¿Quién es usted en realidad?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("", "[i][color=#b0b5c4]Del abrigo viejo de Don Chente se desprende una fina voluta de humo oscuro, como ceniza que no quema. Sus ojos brillan un instante con un destello ámbar.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Don Chente", "En estas tierras me pusieron muchos nombres hace siglos. El que más me gusta es el Espejo Humeante... Tezcatlipoca.", RETRATO_CHENTE_SERIO, VOZ_CHENTE),
		HUD.linea("Mateo", "¿Tezcatlipoca...?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Don Chente", "No soy pura luz ni pura sombra, Mateo. Yo solo pongo el espejo enfrente para que cada quien vea lo que de verdad carga por dentro.", RETRATO_CHENTE_SERIO, VOZ_CHENTE),
		HUD.linea("Don Chente", "Los que te persiguieron se ahogaron en su propia culpa. Tu amigo Antonio miró su reflejo... y eligió pagar por lo que hizo en vez de seguir huyendo.", RETRATO_CHENTE_SERIO, VOZ_CHENTE),
		HUD.linea("Mateo", "¿Y yo? ¿Por qué me ayudó a mí?", RETRATO_MATEO_TRISTE, VOZ_MATEO),
		HUD.linea("Don Chente", "Porque en la plaza me diste lo poco que tenías sin pedir nada a cambio. Y porque cuando todos voltearon a otro lado, tú seguiste buscando a los que quisieron borrar.", RETRATO_CHENTE_SONRIENDO, VOZ_CHENTE),
		HUD.linea("Don Chente", "Ya tienes las pruebas en tus manos. Haz que esta ciudad despierte... antes de que el humo se lleve también su memoria.", RETRATO_CHENTE_SERIO, VOZ_CHENTE),
		HUD.linea("", "[i][color=#b0b5c4]La luz del poste parpadea una vez. Cuando vuelve a encenderse, Don Chente ya no está.[/color][/i]", null, VOZ_NARRADOR),
	])

	# =========================================================================
	# 2. LLAMADA DE VALERIA (FONDO OSCURO + RETRATOS)
	# =========================================================================
	await _mostrar_escena("", "")
	if Audio.has_method("reproducir"):
		Audio.reproducir("vibracion")
	await get_tree().create_timer(0.6).timeout

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]El celular de Mateo vuelve a tener señal y vibra sin parar. Es Valeria.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "¡Mateo! ¡Por Dios, dime que estás bien! Vi el humo desde la ciudad y me dijeron que hubo disparos rumbo al Casino del Diablo...", RETRATO_VALERIA_ASUSTADA, VOZ_VALERIA),
		HUD.linea("Mateo", "Estoy bien, Valeria... un poco golpeado, pero salí vivo. Y tengo todo: el Libro de Pagos y una copia completa de los archivos de El Güero.", RETRATO_MATEO_HERIDO, VOZ_MATEO),
		HUD.linea("Valeria", "Gracias al cielo... Espera, ¿y Antonio? No me contesta desde ayer, pensé que estaba contigo...", RETRATO_VALERIA_PREOCUPADA, VOZ_VALERIA),
		HUD.linea("", "[i][color=#b0b5c4]Mateo se queda en silencio un segundo, mirando la memoria USB que Antonio le dejó antes de quedarse atrás.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "Valeria... Antonio era El Mochomo. Lo tenían amenazado con su familia para trabajar con ellos.", RETRATO_MATEO_TRISTE, VOZ_MATEO),
		HUD.linea("Valeria", "¿Qué...? No, Mateo, no puede ser... ¡Antonio es nuestro mejor amigo!", RETRATO_VALERIA_ASUSTADA, VOZ_VALERIA),
		HUD.linea("Mateo", "Al final me sacó del fuego, me dio las últimas pruebas y se entregó a la policía para declarar contra toda la red.", RETRATO_MATEO_TRISTE, VOZ_MATEO),
		HUD.linea("", "[i][color=#b0b5c4]Al otro lado de la línea se escucha un sollozo contenido.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "No puedo creer que haya cargado con todo eso solo... Mándame los archivos ya, Mateo. Voy a subir todo a la prensa antes de que puedan ocultarlo. No vamos a dejar que su sacrificio sea en vano.", RETRATO_VALERIA_SERIA, VOZ_VALERIA),
	])

	# =========================================================================
	# 3. NOTICIERO — CAÍDA DE LA DRA. SOFÍA CASTELLANOS
	# =========================================================================
	await _mostrar_escena(IMG_ARRESTO, "Semanas después — Última Hora")

	await HUD.dialogo([
		HUD.linea("Noticiero", "ÚLTIMA HORA: Tras la filtración del llamado 'Libro de Pagos' y el testimonio de un testigo clave desde Sonora, autoridades federales detuvieron esta mañana a la presidenta Sofía Castellanos.", null, VOZ_REPORTERA),
		HUD.linea("Noticiero", "Los documentos vinculan directamente a su partido, conocido internamente como 'El Güero', con desapariciones forzadas y encubrimientos en el Archivo Municipal de Hermosillo.", null, VOZ_REPORTERA),
		HUD.linea("Noticiero", "Por primera vez en años, cientos de familias exigieron abrir los expedientes ocultos y nombrar públicamente a cada persona desaparecida.", null, VOZ_REPORTERA),
	])

	# =========================================================================
	# 4. 2 DE NOVIEMBRE — MEGA ALTAR DE DÍA DE MUERTOS (INICIA EL PIANO)
	# =========================================================================
	_iniciar_piano()
	await _mostrar_escena(IMG_ALTAR, "2 de noviembre — Hermosillo, Sonora")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]El olor a cempasúchil y copal llena la noche frente al Cerro de la Campana. Cientos de veladoras iluminan las fotografías que durante años alguien quiso esconder bajo llave.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "Nadie merecía que los borraran así, Doña Carmen. Nunca los vamos a olvidar.", RETRATO_MATEO_CONMOVIDO, VOZ_MATEO),
		HUD.linea("", "[i][color=#b0b5c4]Entre las luces del altar también arde una veladora silenciosa por quienes perdieron el rumbo y, al final, eligieron decir la verdad.[/color][/i]", null, VOZ_NARRADOR),
	])

	# =========================================================================
	# 5. MIRADOR — MATEO Y VALERIA
	# =========================================================================
	await _mostrar_escena(IMG_MATEO_VALERIA, "")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Valeria da un paso hacia Mateo y toma su mano con suavidad bajo la luz cálida de las veladoras.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "Oye, Mateo... ya que por fin podemos respirar tranquilos... cuando acabe esta noche, ¿me dejas invitarte ese café que te debo?", RETRATO_VALERIA_ALEGRE, VOZ_VALERIA),
		HUD.linea("Valeria", "Digo... si tú también quieres que intentemos algo más que solo meternos en problemas.", RETRATO_VALERIA_SONROJADA, VOZ_VALERIA),
		HUD.linea("Mateo", "Me encantaría, Valeria. Contigo a mi lado... creo que hasta este cielo se siente un poco más real.", RETRATO_MATEO_SONRIENDO, VOZ_MATEO),
	])

	# =========================================================================
	# 6. DESPEDIDA DE DON CHENTE
	# =========================================================================
	await _mostrar_escena(IMG_DON_CHENTE, "")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]A lo lejos, entre el humo de las veladoras y las luces de Hermosillo, una silueta conocida se detiene un instante, inclina la cabeza en señal de despedida y se desvanece en la brisa nocturna.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Don Chente", "Cuida tu reflejo, muchacho...", RETRATO_CHENTE_SONRIENDO, VOZ_CHENTE),
	])

	# =========================================================================
	# 7. CRÉDITOS FINALES
	# =========================================================================
	await _mostrar_creditos()


func _mostrar_creditos() -> void:
	_saltando_creditos = false
	await _fundido(1.0, 1.2)
	_imagen.visible = false
	_titulo.visible = false
	_velo.modulate.a = 0.0

	var ancho: float = get_viewport_rect().size.x
	var alto: float = get_viewport_rect().size.y

	var contenedor := Control.new()
	contenedor.set_anchors_preset(Control.PRESET_FULL_RECT)
	contenedor.clip_contents = true
	add_child(contenedor)

	var bloque := VBoxContainer.new()
	bloque.custom_minimum_size.x = ancho
	bloque.alignment = BoxContainer.ALIGNMENT_CENTER
	bloque.add_theme_constant_override("separation", 28)
	contenedor.add_child(bloque)

	var crear_texto := func(texto: String, tamano: int, color: Color = Color.WHITE) -> Label:
		var lbl := Label.new()
		lbl.text = texto
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size.x = ancho - 120.0
		lbl.add_theme_font_size_override("font_size", tamano)
		lbl.add_theme_color_override("font_color", color)
		return lbl

	bloque.add_child(crear_texto.call("ESPEJISMO: FALSO CIELO", 42, Color(0.95, 0.82, 0.45)))
	bloque.add_child(crear_texto.call("\n— EQUIPO DE DESARROLLO —", 24, Color(0.85, 0.87, 0.92)))

	var fila_equipo := HBoxContainer.new()
	fila_equipo.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_equipo.add_theme_constant_override("separation", 48)
	bloque.add_child(fila_equipo)

	var equipo := [
		{
			"nombre": "Demian Leonardo\nSoto Guerrero",
			"rol": "Narrativa, Actos 1–3,\nEpílogo y Arte",
			"ruta": "res://assets/creditos/demian.png",
		},
		{
			"nombre": "Filiberto\nSañudo",
			"rol": "UI/HUD, GameState,\nAudio Web y QA",
			"ruta": "res://assets/creditos/filiberto.png",
		},
		{
			"nombre": "José Luis Germán\nLabandera",
			"rol": "Motor 2D, Escenas\ny Empaque",
			"ruta": "res://assets/creditos/german.png",
		},
	]

	for miembro in equipo:
		var tarjeta := VBoxContainer.new()
		tarjeta.alignment = BoxContainer.ALIGNMENT_CENTER
		tarjeta.add_theme_constant_override("separation", 10)

		var foto := TextureRect.new()
		foto.custom_minimum_size = Vector2(150, 185)
		foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(miembro["ruta"]):
			foto.texture = load(miembro["ruta"])
		tarjeta.add_child(foto)

		var lbl_nombre := Label.new()
		lbl_nombre.text = miembro["nombre"]
		lbl_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_nombre.add_theme_font_size_override("font_size", 20)
		lbl_nombre.add_theme_color_override("font_color", Color.WHITE)
		tarjeta.add_child(lbl_nombre)

		var lbl_rol := Label.new()
		lbl_rol.text = miembro["rol"]
		lbl_rol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_rol.add_theme_font_size_override("font_size", 15)
		lbl_rol.add_theme_color_override("font_color", Color(0.75, 0.78, 0.85))
		tarjeta.add_child(lbl_rol)

		fila_equipo.add_child(tarjeta)

	bloque.add_child(crear_texto.call("\n— UNIVERSIDAD TECNOLÓGICA DE HERMOSILLO —", 24, Color(0.95, 0.82, 0.45)))
	bloque.add_child(crear_texto.call("Creación de Videojuegos\nProf. M.C. Iván Rogelio Chenoweth Chenoweth", 24, Color.WHITE))
	bloque.add_child(crear_texto.call("\n— GRACIAS POR JUGAR —", 26, Color(0.95, 0.82, 0.45)))
	bloque.add_child(crear_texto.call("\"Mientras alguien los nombre,\nningún espejo podrá borrarlos.\"", 24, Color(0.88, 0.9, 0.95)))
	bloque.add_child(crear_texto.call("\nHermosillo, Sonora · 2026", 22, Color(0.75, 0.78, 0.85)))

	var aviso := Label.new()
	aviso.text = "[Esc / Espacio] Volver al menú"
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	aviso.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	aviso.offset_left = -340
	aviso.offset_top = -42
	aviso.offset_right = -20
	aviso.offset_bottom = -12
	aviso.add_theme_font_size_override("font_size", 18)
	aviso.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8, 0.75))
	add_child(aviso)

	await get_tree().process_frame
	bloque.position = Vector2(0, alto + 40.0)
	var alto_total: float = maxf(bloque.size.y, bloque.get_combined_minimum_size().y)
	var destino_y: float = -alto_total - 80.0

	var t := create_tween()
	t.tween_property(bloque, "position:y", destino_y, 36.0)

	while t.is_running() and not _saltando_creditos:
		await get_tree().process_frame

	if t.is_running():
		t.kill()

	if _piano.playing:
		var tf := create_tween()
		tf.tween_property(_piano, "volume_db", -40.0, 1.2)
		await tf.finished
		_piano.stop()

	await _fundido(1.0, 0.8)
	HUD.salir()


func _unhandled_input(event: InputEvent) -> void:
	if _imagen != null and not _imagen.visible and _velo.modulate.a == 0.0:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
			_saltando_creditos = true
