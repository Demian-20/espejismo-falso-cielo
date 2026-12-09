extends Node2D
## Nivel 3: El Casino del Diablo (#101).
##
## Sigue justo después de acto_2_cierre: Mateo despierta frente a Antonio, conversan sobre la
## Plaza Zaragoza y los levantones, forcejean, llegan los sicarios prendiendo fuego al casino
## porque El Mochomo los traicionó, y Antonio ayuda a Mateo a escapar.

const EVIDENCIA_LIBRO := "Libro de Pagos de El Güero"
const EVIDENCIA_FICHA := "Ficha con tu foto"
const EVIDENCIA_NOMINA := "Nómina del casino"
const PISTAS: Array[String] = [EVIDENCIA_FICHA, EVIDENCIA_NOMINA]

const ESCENA_SIGUIENTE := "res://scenes/nivel/epilogo_final.tscn"
const IMG_SALIDA_CHENTE := "res://assets/acto3/casino_salida_don_chente.jpg"
const IMG_ANTONIO_ENTREGA := "res://assets/acto3/casino_antonio_entrega.jpg"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_ASUSTADO := "res://assets/retratos/mateo_asustado.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_MATEO_ENOJADO := "res://assets/retratos/mateo_enojado.png"
const RETRATO_MATEO_HERIDO := "res://assets/retratos/mateo_herido.png"
const RETRATO_MATEO_TRISTE := "res://assets/retratos/mateo_triste.png"
const RETRATO_ANTONIO_SERIO := "res://assets/retratos/antonio_serio.png"
const RETRATO_ANTONIO_TRISTE := "res://assets/retratos/antonio_triste.png"
const RETRATO_ANTONIO_HERIDO := "res://assets/retratos/antonio_herido.png"
const RETRATO_SICARIO := "res://assets/retratos/narco_enojado.png"

const VOZ_MATEO := 0.98
const VOZ_ANTONIO := 0.78
const VOZ_SICARIO := 0.72
const VOZ_NARRADOR := 1.15

const ALERTA_SUBE := 1.0
const ALERTA_CERCA := 1.5
const ALERTA_BAJA := 0.3
const ALERTA_DERRUMBE := 0.35
const PUNTOS_QUEMADURA := -100

var alerta: float = 0.0
var detecciones: int = 0
var quemaduras: int = 0

var _atrapando: bool = false
var _terminado: bool = false
var _bono_sigilo: bool = true
var _reaparicion: Vector2
var _velo: ColorRect
var _zona_libro: ZonaAccion
var _zona_salida: ZonaAccion

@onready var jugador: Jugador = $Jugador
@onready var antonio: Seguidor = $Antonio
@onready var sicarios: Array[Guardia] = [$Sicario1, $Sicario2]
@onready var inicio: Marker2D = $Inicio
@onready var punto_libro: Marker2D = $PuntoLibro
@onready var libro: Node2D = $Objetos/Libro


func _ready() -> void:
	get_tree().paused = false
	HUD.entrar_al_juego()
	HUD.mostrar_marcador(true)
	Audio.musica("tension")
	_crear_velo()
	_preparar_camara()
	_preparar_luz()
	for s in sicarios:
		s.vigilar(jugador)
	antonio.objetivo = jugador
	_zona_libro = _zona(libro, "Tomar el Libro de Pagos", _usar_libro)
	_zona_salida = _zona($Objetos/Salida, "", _usar_salida)

	var reintento := GameState.escena_punto_control() == scene_file_path
	if not reintento:
		_quitar_libro()
	var con_libro := GameState.tiene_evidencia(EVIDENCIA_LIBRO)
	_reaparicion = punto_libro.global_position if con_libro else inicio.global_position
	GameState.vidas = GameState.VIDAS_INICIALES
	_bono_sigilo = not (reintento and con_libro)
	GameState.guardar_punto_control(_reaparicion)
	jugador.global_position = _reaparicion
	antonio.colocar(_reaparicion + Vector2(-26, 6) if con_libro else $PuntoAntonio.global_position)
	_extender_fuego(con_libro)
	_actualizar_zonas()
	_empezar(reintento)


func _physics_process(delta: float) -> void:
	if _atrapando or _terminado or HUD.esta_en_dialogo() or not jugador.puede_moverse:
		return
	for f in fuegos():
		if f.contiene(jugador.global_position):
			_quemado()
			return
	var sube := 0.0
	for s in sicarios:
		if s.ve_al_jugador:
			var cercania := 1.0 - clampf(s.distancia_al_jugador / Guardia.ALCANCE, 0.0, 1.0)
			sube = maxf(sube, ALERTA_SUBE + ALERTA_CERCA * cercania)
	alerta = clampf(alerta + delta * (sube if sube > 0.0 else -ALERTA_BAJA), 0.0, 1.0)
	if alerta > 0.0:
		HUD.mostrar_tension(alerta)
	else:
		HUD.ocultar_tension()
	if alerta >= 1.0:
		_atrapado()


func fuegos() -> Array[Fuego]:
	var lista: Array[Fuego] = []
	for n in $Fuegos.get_children():
		if n is Fuego:
			lista.append(n)
	return lista


func _empezar(reintento: bool) -> void:
	_activar_sicarios(false)
	jugador.puede_moverse = false
	antonio.siguiendo = false
	if not reintento:
		await _intro()
	else:
		await _fundido(0.0, 0.8)
	jugador.puede_moverse = true
	antonio.siguiendo = true
	_activar_sicarios(true)
	if GameState.tiene_evidencia(EVIDENCIA_LIBRO):
		HUD.notificar("Objetivo: sal por la entrada principal (abajo)", 4.0)
	else:
		HUD.notificar("Objetivo: recupera el Libro de Pagos en la barra", 4.0)


## "ACTO 3", conversación larga con Antonio (Plaza Zaragoza, levantones) y forcejeo.
func _intro() -> void:
	HUD.mostrar_marcador(false)
	var capa := CanvasLayer.new()
	capa.layer = 11
	add_child(capa)
	var titulo := EstiloUI.etiqueta("ACTO 3\nEl Casino del Diablo", 34, Color.WHITE)
	titulo.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.95))
	titulo.add_theme_constant_override("outline_size", 8)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titulo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	titulo.modulate.a = 0.0
	capa.add_child(titulo)
	var tw := create_tween()
	tw.tween_property(titulo, "modulate:a", 1.0, 0.9)
	tw.tween_interval(1.6)
	tw.tween_property(titulo, "modulate:a", 0.0, 0.7)
	await tw.finished
	capa.queue_free()

	antonio.mirar("lado")
	await _fundido(0.0, 0.9)
	# Mateo mira hacia la derecha (a Antonio) y Antonio se voltea a la izquierda (a Mateo).
	jugador.ultima_direccion = "lado"
	jugador.animacion.flip_h = false
	jugador.animacion.play("idle_lado")
	var sprite_antonio := antonio.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite_antonio:
		sprite_antonio.flip_h = true
		sprite_antonio.play("idle_lado")
	await HUD.dialogo([
		HUD.linea("Mateo", "No puedo creerlo... todo este tiempo eras tú, Antonio. ¿Por qué me trajiste aquí? ¿Por qué trabajas para ellos?", RETRATO_MATEO_HERIDO, VOZ_MATEO),
		HUD.linea("Antonio", "Te lo advertí mil veces, Mateo. ¿Te acuerdas del día en la Plaza Zaragoza? Te tiré la indirecta para que te fueras porque sabía que esa noche iban a levantar gente por ahí.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Mateo", "¿Qué...? Entonces la persona que estaba esperando ese día...", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Antonio", "Probablemente se la llevaron, bro. La gente de El Güero desaparece a cualquiera que vea sus entregas, filtre algo o no quiera jalar con ellos... y luego entierran las denuncias en el Archivo.", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
		HUD.linea("Antonio", "No tuve opción cuando me metieron en esto. Si me salía, iban contra mi familia. Pero cuando te mandaron levantar anoche, te escondí aquí en vez de tirarte en el monte.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Mateo", "¡Aun así firmabas sus órdenes, Antonio! ¡Gente como el hijo de Doña Carmen desapareció por culpa de esa red!", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
	])
	jugador.puede_moverse = false
	await _forcejeo()
	await HUD.dialogo([
		HUD.linea("Antonio", "¡Suéltame, bro! ¡Escúchame, ya sé que la regué, pero ahorita no es momento!", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
		HUD.linea("", "[i][color=#b0b5c4]Afuera rechinan llantas y se azotan puertas de camioneta. Por debajo de la puerta empieza a entrar humo negro.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Sicario", "¡El Mochomo nos traicionó! ¡Préndanle a todo, que no salgan vivos ni él ni el chavo!", RETRATO_SICARIO, VOZ_SICARIO),
	])
	jugador.puede_moverse = false
	Audio.reproducir("tabla_rota")
	await _sacudir(0.35)
	await HUD.dialogo([
		HUD.linea("Antonio", "Se enteraron de que no te maté... vienen a quemarnos vivos con todo y libro.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Mateo", "Si salimos de esta, todavía puedes hacer lo correcto, Antonio. No dejes que sigan borrando gente.", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
		HUD.linea("Antonio", "...Tienes razón, carnal. Tu libro lo dejaron en la barra, al otro lado del salón. Lo agarras y nos vamos por la entrada principal. Voy detrás de ti.", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
		HUD.linea("Antonio", "Adentro se quedaron dos. Si te ven, nos cargó. Y cuidado con el fuego: las brasas se avivan de repente.", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
	])
	jugador.puede_moverse = false
	HUD.mostrar_marcador(true)


func _forcejeo() -> void:
	var desde := jugador.global_position
	var hacia := antonio.global_position + Vector2(-22, 0)
	jugador.actualizar_animacion(Vector2.RIGHT)
	var tw := create_tween()
	tw.tween_property(jugador, "global_position", hacia, 0.18)
	await tw.finished
	Audio.reproducir("dano")
	var a := create_tween()
	a.tween_property(antonio, "global_position", antonio.global_position + Vector2(16, 0), 0.12)
	await _sacudir(0.3)
	await get_tree().create_timer(0.35).timeout
	var regreso := create_tween()
	regreso.tween_property(jugador, "global_position", desde.lerp(hacia, 0.4), 0.25)
	await regreso.finished
	jugador.actualizar_animacion(Vector2.ZERO)


# ---------------------------------------------------------------- Sicarios, fuego y vidas

func _activar_sicarios(activo: bool) -> void:
	for s in sicarios:
		s.activo = activo


func _atrapado() -> void:
	_atrapando = true
	jugador.puede_moverse = false
	_activar_sicarios(false)
	for s in sicarios:
		if s.ve_al_jugador:
			s.mirar_hacia(jugador.global_position)
	detecciones += 1
	GameState.agregar_puntos(GameState.PUNTOS_DETECCION)
	Audio.reproducir("dano")
	await HUD.dialogo([
		HUD.linea("Sicario", "¡Ahí va el chavo! ¡Y el traidor viene con él!", RETRATO_SICARIO, VOZ_SICARIO),
		HUD.linea("Mateo", "¡Nos vieron!", RETRATO_MATEO_ASUSTADO, VOZ_MATEO),
	])
	await _perder_vida("Los sicarios los agarraron entre el humo. Nadie supo que salieron vivos del casino.", "Te vieron.")


func _quemado() -> void:
	_atrapando = true
	jugador.puede_moverse = false
	_activar_sicarios(false)
	quemaduras += 1
	GameState.agregar_puntos(PUNTOS_QUEMADURA)
	Audio.reproducir("dano")
	await _destello_rojo()
	await _perder_vida("El fuego te alcanzó. El casino se vino abajo con todo y el Libro de Pagos.", "Te quemaste.")


func _perder_vida(mensaje_game_over: String, aviso: String) -> void:
	jugador.puede_moverse = false
	antonio.siguiendo = false
	await _fundido(1.0, 0.5)
	HUD.ocultar_tension()
	if GameState.vidas <= 1:
		HUD.game_over.mensaje = mensaje_game_over
		GameState.perder_vida()
		return
	GameState.perder_vida()
	alerta = 0.0
	jugador.global_position = _reaparicion
	jugador.actualizar_animacion(Vector2.ZERO)
	antonio.colocar(_reaparicion + Vector2(-26, 6))
	for s in sicarios:
		s.reiniciar()
	await _fundido(0.0, 0.5)
	HUD.notificar("%s Te queda 1 vida." % aviso if GameState.vidas == 1 else "%s Te quedan %d vidas." % [aviso, GameState.vidas], 3.0)
	jugador.puede_moverse = true
	antonio.siguiendo = true
	_activar_sicarios(true)
	_atrapando = false


func _extender_fuego(extendido: bool) -> void:
	for f in fuegos():
		if f.is_in_group("extiende"):
			f.activo = extendido


# ---------------------------------------------------------------- Libro y salida

func _usar_libro() -> void:
	await HUD.dialogo([
		HUD.linea("Mateo", "Aquí está... completo. Todavía trae las hojas de \"S. C., Palacio\".", RETRATO_MATEO, VOZ_MATEO),
	])
	if GameState.agregar_evidencia(EVIDENCIA_LIBRO):
		GameState.agregar_puntos(GameState.PUNTOS_LIBRO)
		HUD.notificar("Recuperaste: %s (+%d)" % [EVIDENCIA_LIBRO, GameState.PUNTOS_LIBRO], 3.5)
	_reaparicion = punto_libro.global_position
	GameState.guardar_punto_control(_reaparicion)
	_actualizar_zonas()
	jugador.puede_moverse = false
	Audio.reproducir("tabla_rota")
	_extender_fuego(true)
	await _sacudir(0.45)
	alerta = maxf(alerta, ALERTA_DERRUMBE)
	await HUD.dialogo([
		HUD.linea("Antonio", "¡Se está cayendo el techo! ¡Por arriba ya no se puede, bájale por los lados!", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
	])
	HUD.notificar("Objetivo: sal por la entrada principal (abajo)", 4.0)


func _usar_salida() -> void:
	if not GameState.tiene_evidencia(EVIDENCIA_LIBRO):
		await HUD.dialogo([HUD.linea("Mateo", "No me voy sin el libro. Sin eso, todo esto fue para nada.", RETRATO_MATEO_ENOJADO, VOZ_MATEO)])
		return
	await _terminar()


## El último cruce: Antonio cubre a Mateo, huyen mientras las sombras atrapan a los sicarios y Antonio entrega la USB.
func _terminar() -> void:
	_terminado = true
	jugador.puede_moverse = false
	antonio.siguiendo = false
	_activar_sicarios(false)
	HUD.ocultar_tension()
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]En la puerta, un sicario les sale de entre el humo con la pistola en alto.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Antonio", "¡Mateo, agáchate!", RETRATO_ANTONIO_SERIO, VOZ_ANTONIO),
	])
	jugador.puede_moverse = false
	var tw := create_tween()
	tw.tween_property(antonio, "global_position", jugador.global_position + Vector2(0, 22), 0.2)
	await tw.finished
	antonio.mirar("abajo")
	Audio.reproducir("disparo")
	await _destello_rojo()
	await _sacudir(0.3)
	await HUD.dialogo([
		HUD.linea("Antonio", "Agh... Ya me tocaba, carnal. Agarra el libro y corre.", RETRATO_ANTONIO_HERIDO, VOZ_ANTONIO),
		HUD.linea("Mateo", "¡Antonio! ¡Ni loco te dejo aquí adentro! ¡Apóyate en mí, salimos los dos!", RETRATO_MATEO_HERIDO, VOZ_MATEO),
	])
	jugador.puede_moverse = false

	await _mostrar_cinematica_salida()

	var pistas := 0
	for p in PISTAS:
		if GameState.tiene_evidencia(p):
			pistas += 1
	var filas: Array = [
		["Pistas del casino (%d de %d)" % [pistas, PISTAS.size()], pistas * GameState.PUNTOS_PISTA],
		["Libro de Pagos recuperado", GameState.PUNTOS_LIBRO],
	]
	if detecciones == 0 and quemaduras == 0 and _bono_sigilo:
		GameState.agregar_puntos(GameState.PUNTOS_SIGILO)
		filas.append(["Sin que te vieran ni te quemaras", GameState.PUNTOS_SIGILO])
	if detecciones > 0:
		filas.append(["Veces que te vieron (%d)" % detecciones, detecciones * GameState.PUNTOS_DETECCION])
	if quemaduras > 0:
		filas.append(["Veces que te quemaste (%d)" % quemaduras, quemaduras * PUNTOS_QUEMADURA])
	var maximo := PISTAS.size() * GameState.PUNTOS_PISTA + GameState.PUNTOS_LIBRO + GameState.PUNTOS_SIGILO
	var resumen := "Vidas: %d de %d.  Evidencias: %d." % [GameState.vidas, GameState.VIDAS_INICIALES, GameState.evidencias.size()]
	HUD.mostrar_resultados_nivel("FIN DEL NIVEL 3", "El Casino del Diablo", filas, resumen, maximo,
		ESCENA_SIGUIENTE if ResourceLoader.exists(ESCENA_SIGUIENTE) else "")


func _mostrar_cinematica_salida() -> void:
	await _fundido(1.0, 0.8)
	HUD.mostrar_marcador(false)
	Audio.musica("plaza_noche")

	var capa := CanvasLayer.new()
	capa.layer = 5
	add_child(capa)
	var fondo := ColorRect.new()
	fondo.color = Color.BLACK
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)
	var imagen := TextureRect.new()
	imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	capa.add_child(imagen)

	# 1. Salida del Casino en llamas: huyen mientras las sombras atrapan a los sicarios
	if ResourceLoader.exists(IMG_SALIDA_CHENTE):
		imagen.texture = load(IMG_SALIDA_CHENTE)
	await _fundido(0.0, 0.9)
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Afuera del casino en llamas, Mateo arrastra a Antonio herido lejos del derrumbe. En la oscuridad, sombras espesas brotan de la tierra y engullen a los sicarios que intentaban rodearlos.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Antonio", "¿Qué... qué fue eso en la oscuridad, Mateo?! Los sicarios desaparecieron entre las sombras...", RETRATO_ANTONIO_HERIDO, VOZ_ANTONIO),
		HUD.linea("Mateo", "Es Don Chente... no sé exactamente qué sea, pero otra vez nos acaba de salvar la vida. ¡Aguanta, ya casi llegamos al camino!", RETRATO_MATEO_HERIDO, VOZ_MATEO),
	])
	jugador.puede_moverse = false

	# 2. En el camino: Antonio entrega la última prueba (USB) y decide entregarse
	await _fundido(1.0, 0.8)
	if ResourceLoader.exists(IMG_ANTONIO_ENTREGA):
		imagen.texture = load(IMG_ANTONIO_ENTREGA)
	await _fundido(0.0, 0.9)
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Más adelante sobre el camino de terracería, las torretas de la policía se acercan a lo lejos.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Antonio", "Espera, bro... toma esto. Es una memoria con las grabaciones, rutas y nombres que guardé por si algún día iban contra mí.", RETRATO_ANTONIO_HERIDO, VOZ_ANTONIO),
		HUD.linea("Antonio", "Con el Libro de Pagos y esto, no hay forma de que El Güero ni la presidenta se salven.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Mateo", "Antonio... ¿qué vas a hacer? ¡Vámonos antes de que lleguen!", RETRATO_MATEO_TRISTE, VOZ_MATEO),
		HUD.linea("Antonio", "No, carnal. Yo me quedo y me entrego. Voy a declarar todo lo que hice y todo lo que sé... es lo único bueno que me queda por hacer.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Antonio", "Perdóname por traicionarte, amigo. Llévale todo a Valeria... y dile que me perdone también.", RETRATO_ANTONIO_TRISTE, VOZ_ANTONIO),
		HUD.linea("Mateo", "Aunque me duela todo lo que pasó... al final volviste a ser mi amigo, Antonio. No te voy a dejar solo en esto.", RETRATO_MATEO_TRISTE, VOZ_MATEO),
	])
	jugador.puede_moverse = false

	await _fundido(1.0, 1.0)
	capa.queue_free()


func _quitar_libro() -> void:
	if GameState.evidencias.has(EVIDENCIA_LIBRO):
		GameState.evidencias.erase(EVIDENCIA_LIBRO)
		GameState.evidencias_cambio.emit(GameState.evidencias.duplicate())


func _actualizar_zonas() -> void:
	var con_libro := GameState.tiene_evidencia(EVIDENCIA_LIBRO)
	libro.visible = not con_libro
	_zona_libro.activo = not con_libro
	_zona_salida.texto = "Salir del casino" if con_libro else "Entrada principal"


# ---------------------------------------------------------------- Ayudantes

func _zona(padre: Node2D, texto: String, accion: Callable) -> ZonaAccion:
	var z := ZonaAccion.new()
	z.texto = texto
	z.radio = 30.0
	z.accion = accion
	padre.add_child(z)
	return z


func _preparar_camara() -> void:
	var camara := jugador.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	camara.limit_left = 0
	camara.limit_top = 0
	camara.limit_right = int(MapaCasino.TAM.x)
	camara.limit_bottom = int(MapaCasino.TAM.y)


func _preparar_luz() -> void:
	var degradado := Gradient.new()
	degradado.set_color(0, Color(1, 1, 1, 1))
	degradado.set_color(1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 256
	textura.height = 256
	var luz := PointLight2D.new()
	luz.texture = textura
	luz.color = Color(1.0, 0.85, 0.7)
	luz.energy = 1.1
	luz.position = Vector2(0, -10)
	jugador.add_child(luz)


func _crear_velo() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 10
	add_child(capa)
	_velo = ColorRect.new()
	_velo.color = Color(0, 0, 0, 1)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(_velo)


func _fundido(alfa: float, segundos: float) -> void:
	var tween := create_tween()
	tween.tween_property(_velo, "color:a", alfa, segundos)
	await tween.finished


func _destello_rojo() -> void:
	_velo.color = Color(0.7, 0.05, 0.02, 0.0)
	var tw := create_tween()
	tw.tween_property(_velo, "color:a", 0.55, 0.08)
	tw.tween_property(_velo, "color:a", 0.0, 0.3)
	await tw.finished
	_velo.color = Color(0, 0, 0, 0)


func _sacudir(segundos: float) -> void:
	var camara := jugador.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		await get_tree().create_timer(segundos).timeout
		return
	var t := 0.0
	while t < segundos:
		camara.offset = Vector2(randf_range(-6, 6), randf_range(-5, 5))
		await get_tree().create_timer(0.04).timeout
		t += 0.04
	camara.offset = Vector2.ZERO
