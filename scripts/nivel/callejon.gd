extends Node2D
## Callejón del prólogo (issue #7): el encuentro con el narco, la persecución y el
## acorralamiento frente a la reja (Fase 4 del guion).

signal persecucion_iniciada
signal mateo_acorralado

enum Fase { AFUERA, ENTRANDO, ENCUENTRO, PERSECUCION, ACORRALADO }

const RETRATO_MATEO := "res://assets/retratos/mateo_asustado.png"
const RETRATO_NARCO := "res://assets/retratos/narco.png"
const RETRATO_NARCO_ENOJADO := "res://assets/retratos/narco_enojado.png"
const RETRATO_NARCO_ASUSTADO := "res://assets/retratos/narco_asustado.png"
const RETRATO_CHENTE_HIBRIDO_SERIO := "res://assets/retratos/don_chente_hibrido_serio.png"
const RETRATO_CHENTE_HIBRIDO_SONRIENDO := "res://assets/retratos/don_chente_hibrido_sonriendo.png"
const IMG_SOMBRA_NARCO := preload("res://assets/intro/sombra_narco.jpg")
const IMG_NARCO_DESAPARECE := preload("res://assets/intro/narco_desaparece.jpg")
const ESCENA_JUGADOR := preload("res://scenes/jugador.tscn")
## Primera escena del Acto 1; se llega desde los resultados del prólogo (#80).
const ESCENA_ACTO_1 := "res://scenes/nivel/acto_1_mananera.tscn"
const VOZ_CHENTE := 0.85
const VOZ_MATEO := 0.98
const VOZ_NARCO := 0.7

const TAMANO_ZONA := Vector2(640, 1700)
const AREA_LIBRE := Rect2(150, 200, 340, 1450)
const DISTANCIA_INICIAL := 140.0
const REACCION_NARCO := 0.5
const GRACIA_ALCANCE := 1.0
const MENSAJE_GAME_OVER := "El narco te alcanzó en el callejón."

var fase: Fase = Fase.AFUERA
var jugador: Jugador = null
var _inicio_persecucion_jugador: Vector2
var _inicio_persecucion_narco: Vector2
var _velo: ColorRect

@onready var entrada: Interactuable = get_node_or_null("Entrada") as Interactuable
@onready var zona: Node2D = $Zona
@onready var narco: Narco = $Zona/Narco
@onready var navegacion: NavigationRegion2D = $Zona/Navegacion
@onready var inicio_jugador: Marker2D = $Zona/InicioJugador
@onready var encuentro: Area2D = $Zona/Encuentro
@onready var final: Area2D = $Zona/Final


func _ready() -> void:
	if entrada != null:
		entrada.receptor = self
	_actualizar_entrada(GameState.etapa_prologo)
	GameState.etapa_cambio.connect(_actualizar_entrada)
	encuentro.body_entered.connect(_al_entrar_encuentro)
	final.body_entered.connect(_al_llegar_final)
	narco.mateo_alcanzado.connect(_al_alcanzar)
	narco.mateo_acorralado.connect(_al_acorralar)
	narco.mirar_hacia(narco.global_position + Vector2.RIGHT)
	_crear_velo()
	_hornear_navegacion()
	if get_parent().get_node_or_null("Jugador") == null:
		_iniciar_solo()


func _process(_delta: float) -> void:
	if fase == Fase.PERSECUCION and jugador != null:
		var distancia: float = jugador.global_position.distance_to(narco.global_position)
		HUD.mostrar_tension(1.0 - (distancia - Narco.DISTANCIA_ALCANCE) / 260.0)


func interactuar() -> void:
	if fase != Fase.AFUERA:
		return
	jugador = get_parent().get_node_or_null("Jugador") as Jugador
	if jugador == null:
		return
	fase = Fase.ENTRANDO
	if entrada != null:
		entrada.activo = false
	jugador.puede_moverse = false
	await _fundido(1.0, 0.6)
	jugador.global_position = inicio_jugador.global_position
	_voltear_jugador("arriba")
	_limitar_camara(true)
	await get_tree().physics_frame
	await _fundido(0.0, 0.6)
	jugador.puede_moverse = true


func _actualizar_entrada(etapa: int) -> void:
	if entrada != null:
		entrada.activo = fase == Fase.AFUERA and etapa >= GameState.Etapa.NOCHE


func _al_entrar_encuentro(cuerpo: Node2D) -> void:
	if cuerpo is Jugador and fase == Fase.ENTRANDO:
		fase = Fase.ENCUENTRO
		_encuentro()


func _encuentro() -> void:
	jugador.puede_moverse = false
	narco.mirar_hacia(jugador.global_position)
	await HUD.dialogo([
		HUD.linea("Narco", "¡Ey, tú! ¡¿Qué andas espiando aquí, morro?!", RETRATO_NARCO, VOZ_NARCO),
	])
	_voltear_jugador_hacia(narco.global_position)
	narco.acercarse(jugador, DISTANCIA_INICIAL)
	await HUD.dialogo([
		HUD.linea("Mateo", "¡¿Qué...?! Perdón, yo solo iba de paso—", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Narco", "¡Ven pa' acá! ¡De este callejón no vas a salir a contar nada!", RETRATO_NARCO, VOZ_NARCO),
	])
	if fase != Fase.ENCUENTRO:
		return
	narco.detener()
	_inicio_persecucion_jugador = jugador.global_position
	_inicio_persecucion_narco = narco.global_position
	GameState.etapa_prologo = GameState.Etapa.PERSECUCION
	Audio.musica("tension")
	jugador.activar_modo_huida(true)
	jugador.puede_moverse = true
	fase = Fase.PERSECUCION
	persecucion_iniciada.emit()
	_aviso_temporal("¡Presiona [SHIFT / ESPACIO] para correr y esquiva los obstáculos!", 3.5)
	await get_tree().create_timer(REACCION_NARCO).timeout
	if fase == Fase.PERSECUCION:
		narco.perseguir(jugador)


func _al_alcanzar() -> void:
	if fase != Fase.PERSECUCION:
		return
	fase = Fase.ENCUENTRO
	jugador.puede_moverse = false
	jugador.animacion.play("dano_" + jugador.ultima_direccion)
	if GameState.vidas <= 1:
		HUD.game_over.mensaje = MENSAJE_GAME_OVER
	var vidas_restantes: int = GameState.perder_vida()
	if vidas_restantes <= 0:
		jugador.activar_modo_huida(false)
		HUD.ocultar_tension()
		HUD.ocultar_aviso()
		jugador.animacion.play("muerte")
		return
	await get_tree().create_timer(0.5).timeout
	await _fundido(1.0, 0.35)
	jugador.global_position = _inicio_persecucion_jugador
	narco.global_position = _inicio_persecucion_narco
	narco.detener()
	narco.mirar_hacia(jugador.global_position)
	_voltear_jugador("arriba")
	await get_tree().physics_frame
	await _fundido(0.0, 0.35)
	fase = Fase.PERSECUCION
	jugador.puede_moverse = true
	_aviso_temporal("¡Te alcanzó! Te quedan %d vidas. ¡Corre!" % vidas_restantes, 2.0)
	await get_tree().create_timer(GRACIA_ALCANCE).timeout
	if fase == Fase.PERSECUCION:
		narco.perseguir(jugador)


func _al_llegar_final(cuerpo: Node2D) -> void:
	if not cuerpo is Jugador or fase != Fase.PERSECUCION:
		return
	fase = Fase.ACORRALADO
	GameState.agregar_puntos(GameState.PUNTOS_ESCAPAR_NARCO)
	jugador.activar_modo_huida(false)
	HUD.ocultar_tension()
	HUD.ocultar_aviso()
	_voltear_jugador("arriba")
	narco.acorralar(jugador)
	await HUD.dialogo([
		HUD.linea("Mateo", "¡No, no, no...! ¡Está cerrada con candado!", RETRATO_MATEO, VOZ_MATEO),
	])
	jugador.puede_moverse = false
	_voltear_jugador_hacia(narco.global_position)


func _iniciar_solo() -> void:
	jugador = ESCENA_JUGADOR.instantiate() as Jugador
	add_child(jugador)
	jugador.global_position = inicio_jugador.global_position
	_voltear_jugador("arriba")
	_limitar_camara(true)
	GameState.etapa_prologo = GameState.Etapa.NOCHE
	# No se guarda punto de control aquí: el de antes de Don Chente es el que vale para el
	# Reintentar, así se puede cambiar la decisión (#59).
	Audio.musica("plaza_noche")
	fase = Fase.ENTRANDO
	if entrada != null:
		entrada.activo = false
	_velo.color.a = 1.0
	await get_tree().physics_frame
	await _fundido(0.0, 0.7)
	jugador.puede_moverse = true


func _al_acorralar() -> void:
	if jugador != null:
		jugador.puede_moverse = false
		_voltear_jugador_hacia(narco.global_position)
	mateo_acorralado.emit()
	# Si Mateo todavía está diciendo "¡Está cerrada!", se espera a que termine: dos diálogos
	# encimados dejaban el desenlace esperando para siempre (#59).
	while HUD.esta_en_dialogo():
		await get_tree().process_frame
	await _desenlace_prologo()


func _desenlace_prologo() -> void:
	if GameState.ayudo_a_chente:
		await HUD.dialogo([
			HUD.linea("Narco", "¡Hasta aquí llegaste, morro! De este callejón no sales vivo.", RETRATO_NARCO, VOZ_NARCO),
		])

		await _fundido(1.0, 0.4)
		var capa := CanvasLayer.new()
		capa.layer = 0
		add_child(capa)
		var img := TextureRect.new()
		img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.texture = IMG_SOMBRA_NARCO
		capa.add_child(img)
		await _fundido(0.0, 0.5)

		await HUD.dialogo([
			HUD.linea("", "[i][color=#b0b5c4]La piedra de obsidiana en el bolsillo de Mateo arde de golpe. Detrás del sujeto, las sombras del callejón cobran forma.[/color][/i]", null, 1.15),
			HUD.linea("Mateo", "¿Q-qué es eso detrás de ti...?", RETRATO_MATEO, VOZ_MATEO),
		])

		img.texture = IMG_NARCO_DESAPARECE
		await HUD.dialogo([
			HUD.linea("Narco", "¡¿Qué chingados es esto?! ¡Suelt—!", RETRATO_NARCO_ASUSTADO, VOZ_NARCO),
			HUD.linea("", "[i][color=#b0b5c4]Un humo negro espeso envuelve al hombre por completo y lo desvanece en la oscuridad.[/color][/i]", null, 1.15),
		])

		await _fundido(1.0, 0.5)
		capa.queue_free()
		var pos_chente := narco.global_position
		narco.visible = false
		narco.process_mode = Node.PROCESS_MODE_DISABLED
		var sprite_chente := _mostrar_don_chente_oscuro(pos_chente)
		_voltear_jugador_hacia(pos_chente)
		await _fundido(0.0, 0.6)

		await HUD.dialogo([
			HUD.linea("Mateo", "¿Q-qué... qué acaba de pasar? ¿A dónde se lo llevó ese humo?!", RETRATO_MATEO, VOZ_MATEO),
			HUD.linea("Señor de la plaza", "Lejos de aquí, muchacho. Lo suficiente para que no te alcance esta noche.", RETRATO_CHENTE_HIBRIDO_SERIO, VOZ_CHENTE),
			HUD.linea("Mateo", "¡¿Usted?! ¡¿El señor de la plaza?! Sus ojos... esa cosa negra detrás de él... ¡¿qué es usted?! ¡¿Cómo hizo eso?!", RETRATO_MATEO, VOZ_MATEO),
			HUD.linea("Don Chente", "Llámame Don Chente. Qué soy yo no es lo que te debería quitar el sueño esta noche, mijo.", RETRATO_CHENTE_HIBRIDO_SERIO, VOZ_CHENTE),
			HUD.linea("Mateo", "¡¿Cómo que no importa?! ¡Acaba de desaparecer a una persona frente a mis ojos! Yo... yo solo iba caminando a mi casa y ese tipo me iba a matar...", RETRATO_MATEO, VOZ_MATEO),
			HUD.linea("Don Chente", "Y eso pasa todos los días aquí. Gente que nomás salió a la tienda o iba de regreso a su casa, los confunden, los levantan... y al otro día amanecen en bolsas.", RETRATO_CHENTE_HIBRIDO_SERIO, VOZ_CHENTE),
			HUD.linea("Don Chente", "No todos tienen la suerte de toparse con algo que los proteja. La mayoría desaparece y al gobierno le vale madre; para ellos solo es un número menos.", RETRATO_CHENTE_HIBRIDO_SERIO, VOZ_CHENTE),
			HUD.linea("Mateo", "¿En bolsas...? ¡Pero si estamos a dos cuadras de la plaza! Había un policía en la entrada del Palacio... había gente ahí...", RETRATO_MATEO, VOZ_MATEO),
			HUD.linea("Don Chente", "Los mismos policías tienen órdenes de voltear para otro lado. Mientras los de arriba salgan en la tele diciendo que aquí no pasa nada, los de abajo seguimos poniendo los muertos.", RETRATO_CHENTE_HIBRIDO_SERIO, VOZ_CHENTE),
			HUD.linea("Mateo", "No... esto no puede estar pasando... Pude haber sido yo hoy...", RETRATO_MATEO, VOZ_MATEO),
			HUD.linea("Don Chente", "Ahorita sigues respirando, Mateo. Puedes irte a tu casa, sentir el alivio de haberte salvado y hacer como que no pasó nada... igual que todos.", RETRATO_CHENTE_HIBRIDO_SONRIENDO, VOZ_CHENTE),
			HUD.linea("Don Chente", "O puedes decidir si de verdad quieres hacer algo para cambiarlo. Piénsalo bien esta noche.", RETRATO_CHENTE_HIBRIDO_SERIO, VOZ_CHENTE),
			HUD.linea("Mateo", "...Mis manos no dejan de temblar. Tengo que llegar a mi casa...", RETRATO_MATEO, VOZ_MATEO),
		])

		await _fundido(1.0, 0.8)
		if sprite_chente:
			sprite_chente.queue_free()
		HUD.mostrar_marcador(false)
		await _mostrar_fin_prologo()
		# Después de "FIN DEL PRÓLOGO" se muestran los resultados (puntaje y rango) para
		# que haya forma de seguir y regresar al menú (#59).
		if not is_inside_tree():
			return
		await get_tree().create_timer(2.5).timeout
		HUD.mostrar_resultados(ESCENA_ACTO_1, "Continuar al Acto 1")
	else:
		await HUD.dialogo([
			HUD.linea("Narco", "Hasta aquí llegaste, morro. Nadie te mandó a meterte donde no te llaman.", RETRATO_NARCO_ENOJADO, VOZ_NARCO),
			HUD.linea("Mateo", "¡Espera, por favor—!", RETRATO_MATEO, VOZ_MATEO),
		])
		await _fundido(1.0, 0.25)
		HUD.game_over.mensaje = "El narco te acorraló en el callejón sin escapatoria."
		GameState.perder_todas_las_vidas()


func _mostrar_don_chente_oscuro(pos: Vector2) -> AnimatedSprite2D:
	const RUTA_FRAMES := "res://assets/personajes/tezcatlipoca/tezcatlipoca.tres"
	if not ResourceLoader.exists(RUTA_FRAMES):
		return null
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = load(RUTA_FRAMES)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(1.5, 1.5)
	spr.global_position = pos + Vector2(0, -18)
	add_child(spr)
	if spr.sprite_frames.has_animation("idle_arriba"):
		spr.play("idle_arriba")
	elif spr.sprite_frames.has_animation("idle_abajo"):
		spr.play("idle_abajo")
	return spr


func _mostrar_fin_prologo() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 50
	add_child(capa)

	var fondo := ColorRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color.BLACK
	capa.add_child(fondo)

	var texto := Label.new()
	texto.text = "FIN DEL PRÓLOGO"
	texto.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	texto.grow_horizontal = Control.GROW_DIRECTION_BOTH
	texto.grow_vertical = Control.GROW_DIRECTION_BOTH
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 42)
	texto.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	texto.modulate.a = 0.0
	capa.add_child(texto)

	var tween := create_tween()
	tween.tween_property(texto, "modulate:a", 1.0, 1.0)
	await tween.finished

	await get_tree().create_timer(2.0).timeout

	var tween_salida := create_tween()
	tween_salida.tween_property(texto, "modulate:a", 0.0, 0.8)
	await tween_salida.finished

	for ruta in [
		"res://scenes/nivel/acto_1_mananera.tscn",
		"res://scenes/acto_1_mananera.tscn",
	]:
		if ResourceLoader.exists(ruta):
			get_tree().change_scene_to_file(ruta)
			return


func _hornear_navegacion() -> void:
	var poligono := NavigationPolygon.new()
	poligono.agent_radius = 12.0
	poligono.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	poligono.parsed_collision_mask = 1
	var r := AREA_LIBRE
	poligono.add_outline(PackedVector2Array([
		r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y),
	]))
	navegacion.navigation_polygon = poligono
	navegacion.bake_navigation_polygon(false)


func _limitar_camara(activo: bool) -> void:
	var camara := jugador.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	if activo:
		camara.limit_left = int(zona.global_position.x)
		camara.limit_top = int(zona.global_position.y)
		camara.limit_right = int(zona.global_position.x + TAMANO_ZONA.x)
		camara.limit_bottom = int(zona.global_position.y + TAMANO_ZONA.y)
	else:
		camara.limit_left = -10000000
		camara.limit_top = -10000000
		camara.limit_right = 10000000
		camara.limit_bottom = 10000000
	camara.reset_smoothing()


func _voltear_jugador(direccion: String) -> void:
	jugador.ultima_direccion = direccion
	jugador.animacion.flip_h = false
	jugador.animacion.play("idle_" + direccion)


func _voltear_jugador_hacia(punto: Vector2) -> void:
	var diferencia: Vector2 = punto - jugador.global_position
	if absf(diferencia.x) > absf(diferencia.y):
		_voltear_jugador("lado")
		jugador.animacion.flip_h = diferencia.x < 0.0
	else:
		_voltear_jugador("arriba" if diferencia.y < 0.0 else "abajo")


func _aviso_temporal(texto: String, segundos: float) -> void:
	HUD.mostrar_aviso(texto)
	await get_tree().create_timer(segundos).timeout
	if HUD._texto_aviso.text == texto:
		HUD.ocultar_aviso()


func _crear_velo() -> void:
	var capa := CanvasLayer.new()
	# Encima del mundo y de las ilustraciones (capa 0), debajo del Game Over (20) y la pausa (15).
	capa.layer = 10
	add_child(capa)
	_velo = ColorRect.new()
	_velo.color = Color(0, 0, 0, 0)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(_velo)


func _fundido(alfa: float, segundos: float) -> void:
	var tween := create_tween()
	tween.tween_property(_velo, "color:a", alfa, segundos)
	await tween.finished
