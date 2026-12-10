extends Node2D
## Nivel 2: la bodega de la maña (#86).
##
## Mateo entra de noche a la dirección que salió en el expediente 0314. Tiene que encontrar
## el hacha, romper las tablas de la oficina, tomar el Libro de Pagos de El Güero y salir
## por el portón sin que lo agarren los sicarios.
##
## - Los dos sicarios usan la vista de Guardia; aquí se llena una sola barra de ALERTA.
## - Los hachazos hacen ruido: al caer la última tabla, un sicario va a revisar la oficina.
## - Si la barra se llena: -1 vida y Mateo regresa al último avance (entrada, hacha o libro).

const EVIDENCIA_BITACORA := "Bitácora de entregas"
const EVIDENCIA_RECADO := "Recado de El Mochomo"
const EVIDENCIA_LIBRO := "Libro de Pagos de El Güero"
const PISTAS: Array[String] = [EVIDENCIA_BITACORA, EVIDENCIA_RECADO]

## Imagen de la bodega por fuera. Es opcional: mientras no exista, la intro va sobre negro.
const FACHADA := "res://assets/acto2/bodega_exterior_noche.jpg"
const ESCENA_SIGUIENTE := "res://scenes/nivel/acto_2_cierre.tscn"
const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_ASUSTADO := "res://assets/retratos/mateo_asustado.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_MATEO_ENOJADO := "res://assets/retratos/mateo_enojado.png"
const RETRATO_SICARIO := "res://assets/retratos/narco_enojado.png"
const VOZ_MATEO := 0.98
const VOZ_SICARIO := 0.78

## Lo que sube la ALERTA por segundo mientras un sicario ve a Mateo (más si está cerca).
const ALERTA_SUBE := 1.0
const ALERTA_CERCA := 1.5
## Lo que baja por segundo cuando ya nadie lo ve.
const ALERTA_BAJA := 0.3
## Lo que sube la ALERTA con cada hachazo. El puro ruido no pasa de ALERTA_MAX_RUIDO.
const ALERTA_HACHAZO := 0.3
const ALERTA_MAX_RUIDO := 0.9
## Nivel mínimo de ALERTA al romper la última tabla.
const ALERTA_RUIDO := 0.5

var alerta: float = 0.0
var detecciones: int = 0

var _atrapando: bool = false
var _terminado: bool = false
var _bono_sigilo: bool = true
var _reaparicion: Vector2
var _velo: ColorRect
var _zona_hacha: ZonaAccion
var _zona_tablas: ZonaAccion
var _zona_libro: ZonaAccion
var _zona_salida: ZonaAccion

@onready var jugador: Jugador = $Jugador
@onready var sicarios: Array[Guardia] = [$Sicario1, $Sicario2]
@onready var tablas: Tablas = $Objetos/Tablas
@onready var inicio: Marker2D = $Inicio
@onready var punto_hacha: Marker2D = $PuntoHacha
@onready var punto_oficina: Marker2D = $PuntoOficina


func _ready() -> void:
	get_tree().paused = false
	HUD.entrar_al_juego()
	HUD.mostrar_marcador(true)
	Audio.musica("plaza_noche")
	_crear_velo()
	_preparar_camara()
	_preparar_luz()
	for s in sicarios:
		s.vigilar(jugador)
	$Sicario2.llego_a_investigar.connect(func() -> void: $Sicario2.mirar_hacia(punto_oficina.global_position))
	tablas.rotas.connect(_al_romper_tablas)
	_zona_hacha = _zona($Objetos/Hacha, "Agarrar el hacha", _usar_hacha)
	_zona_tablas = _zona(tablas, "", _usar_tablas)
	_zona_libro = _zona($Objetos/Libro, "Revisar el escritorio", _usar_libro)
	_zona_salida = _zona($Objetos/Salida, "", _usar_salida)

	var con_libro := GameState.tiene_evidencia(EVIDENCIA_LIBRO)
	if con_libro:
		tablas.quitar()
		_reaparicion = punto_oficina.global_position
	elif GameState.tiene_hacha:
		_reaparicion = punto_hacha.global_position
	else:
		_reaparicion = inicio.global_position
	jugador.con_hacha = GameState.tiene_hacha
	var reintento := GameState.escena_punto_control() == scene_file_path
	# Cada intento empieza con las vidas completas, pero retomarlo a la mitad quita el bono de sigilo.
	GameState.vidas = GameState.VIDAS_INICIALES
	_bono_sigilo = not (reintento and GameState.tiene_hacha)
	GameState.guardar_punto_control(_reaparicion)
	_actualizar_zonas()
	_empezar(reintento)


func _physics_process(delta: float) -> void:
	# Durante los diálogos la ALERTA se congela (los sicarios también se detienen).
	if _atrapando or _terminado or HUD.esta_en_dialogo():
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


func _empezar(reintento: bool) -> void:
	_activar_sicarios(false)
	jugador.puede_moverse = false
	if not reintento:
		await _intro()
	await _fundido(0.0, 0.8)
	if GameState.tiene_evidencia(EVIDENCIA_LIBRO):
		HUD.notificar("Objetivo: sal por el portón de la derecha", 4.0)
	elif GameState.tiene_hacha:
		HUD.notificar("Objetivo: rompe las tablas de la oficina", 4.0)
	else:
		await HUD.dialogo([
			HUD.linea("Mateo", "Son dos, y traen armas. Si me ven, no me van a preguntar qué hago aquí.", RETRATO_MATEO_ASUSTADO, VOZ_MATEO),
			HUD.linea("Mateo", "Las cuentas tienen que estar en la oficina del fondo. Me voy entre las cajas.", RETRATO_MATEO, VOZ_MATEO),
		])
		HUD.notificar("Objetivo: entra a la oficina del fondo", 4.0)
	jugador.puede_moverse = true
	_activar_sicarios(true)


## La bodega por fuera, con lo que piensa Mateo antes de entrar.
func _intro() -> void:
	HUD.mostrar_marcador(false)
	_velo.color.a = 0.0
	var capa := CanvasLayer.new()
	# Debajo de la caja de diálogo del HUD (10).
	capa.layer = 5
	add_child(capa)
	var negro := ColorRect.new()
	negro.color = Color.BLACK
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(negro)
	var cuadro := Control.new()
	cuadro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cuadro.modulate.a = 0.0
	capa.add_child(cuadro)
	if ResourceLoader.exists(FACHADA):
		var imagen := TextureRect.new()
		imagen.texture = load(FACHADA)
		imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cuadro.add_child(imagen)
	var titulo := EstiloUI.etiqueta("Bodega a las orillas de Hermosillo, 11:40 PM", 30, Color.WHITE)
	titulo.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.95))
	titulo.add_theme_constant_override("outline_size", 8)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	titulo.offset_top = 42
	cuadro.add_child(titulo)
	var entrada := create_tween()
	entrada.tween_property(cuadro, "modulate:a", 1.0, 0.8)
	await entrada.finished
	await HUD.dialogo([
		HUD.linea("Mateo", "Aquí es. La misma dirección que se repite en todas las hojas del expediente.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Mateo", "Si la presidenta dice que no existe ninguna lista, le voy a enseñar quién la paga.", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
	])
	# Al cerrar el diálogo el HUD suelta a Mateo; todavía no empieza el nivel.
	jugador.puede_moverse = false
	var salida := create_tween()
	salida.tween_property(cuadro, "modulate:a", 0.0, 0.6)
	await salida.finished
	_velo.color.a = 1.0
	capa.queue_free()
	HUD.mostrar_marcador(true)


# ---------------------------------------------------------------- Sicarios y alerta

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
		HUD.linea("Sicario", "¡Ey! ¡Hay alguien aquí adentro! ¡Agárralo!", RETRATO_SICARIO, VOZ_SICARIO),
		HUD.linea("Mateo", "¡Ya me vieron!", RETRATO_MATEO_ASUSTADO, VOZ_MATEO),
	])
	jugador.puede_moverse = false
	await _fundido(1.0, 0.5)
	HUD.ocultar_tension()
	if GameState.vidas <= 1:
		HUD.game_over.mensaje = "Los sicarios te agarraron. Mañana alguien más va a repartir una ficha con tu foto."
		GameState.perder_vida()
		return
	GameState.perder_vida()
	alerta = 0.0
	jugador.global_position = _reaparicion
	jugador.actualizar_animacion(Vector2.ZERO)
	for s in sicarios:
		s.reiniciar()
	await _fundido(0.0, 0.5)
	HUD.notificar("Te vieron. Te queda 1 vida." if GameState.vidas == 1 else "Te vieron. Te quedan %d vidas." % GameState.vidas, 3.0)
	jugador.puede_moverse = true
	_activar_sicarios(true)
	_atrapando = false


# ---------------------------------------------------------------- Hacha, oficina y salida

func _usar_hacha() -> void:
	Audio.reproducir("evidencia")
	GameState.tiene_hacha = true
	jugador.con_hacha = true
	_avanzar_a(punto_hacha)
	await HUD.dialogo([
		HUD.linea("Mateo", "Un hacha... Con esto sí tumbo las tablas de la oficina.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Mateo", "Pero va a sonar en toda la bodega. Mejor cuando anden lejos.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
	])
	HUD.notificar("Objetivo: rompe las tablas de la oficina", 4.0)


func _usar_tablas() -> void:
	if not GameState.tiene_hacha:
		await HUD.dialogo([HUD.linea("Mateo", "Clavaron tablas en la puerta de la oficina. Con las manos no puedo; necesito algo para romperlas.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO)])
		HUD.notificar("Objetivo: busca con qué romper las tablas", 4.0)
		return
	await jugador.golpear_con_hacha(_pegar_a_las_tablas)


func _pegar_a_las_tablas() -> void:
	# Si lo atraparon a medio hachazo, el golpe ya no cuenta.
	if _atrapando:
		return
	alerta = maxf(alerta, minf(alerta + ALERTA_HACHAZO, ALERTA_MAX_RUIDO))
	tablas.golpear()


func _al_romper_tablas() -> void:
	alerta = maxf(alerta, ALERTA_RUIDO)
	_actualizar_zonas()
	await HUD.dialogo([HUD.linea("Mateo", "¡Ya! ...Eso se oyó hasta la calle. Alguien va a venir a ver.", RETRATO_MATEO_ASUSTADO, VOZ_MATEO)])
	var sicario: Guardia = $Sicario2
	sicario.investigar(MapaBodega.camino_al_pasillo_de_arriba(sicario.global_position, MapaBodega.PUERTA_OFICINA.get_center().x))


func _usar_libro() -> void:
	await HUD.dialogo([
		HUD.linea("Mateo", "Un libro de pagos... Fechas, cantidades, apodos. Policías, ministerios públicos, gente del Archivo.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Mateo", "Todo lo firma El Güero. Y cada mes, el pago más grande va a las mismas iniciales: \"S. C., Palacio\".", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Mateo", "Sofía Castellanos... Esto ya no lo pueden tapar con una mañanera.", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
	])
	if GameState.agregar_evidencia(EVIDENCIA_LIBRO):
		GameState.agregar_puntos(GameState.PUNTOS_LIBRO)
		HUD.notificar("Evidencia obtenida: %s (+%d)" % [EVIDENCIA_LIBRO, GameState.PUNTOS_LIBRO], 3.5)
	_avanzar_a(punto_oficina)


func _usar_salida() -> void:
	if not GameState.tiene_evidencia(EVIDENCIA_LIBRO):
		await HUD.dialogo([HUD.linea("Mateo", "Por aquí puedo salir... pero no sin la prueba. Para eso vine.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO)])
		return
	await _terminar()


func _terminar() -> void:
	_terminado = true
	jugador.puede_moverse = false
	_activar_sicarios(false)
	HUD.ocultar_tension()
	await HUD.dialogo([HUD.linea("Mateo", "Lo tengo. Ahora a correr y no parar hasta llegar con Valeria.", RETRATO_MATEO, VOZ_MATEO)])
	jugador.puede_moverse = false
	await _fundido(1.0, 1.0)
	var pistas := 0
	for p in PISTAS:
		if GameState.tiene_evidencia(p):
			pistas += 1
	var filas: Array = [
		["Pistas de la bodega (%d de %d)" % [pistas, PISTAS.size()], pistas * GameState.PUNTOS_PISTA],
		[EVIDENCIA_LIBRO, GameState.PUNTOS_LIBRO],
	]
	if detecciones == 0 and _bono_sigilo:
		GameState.agregar_puntos(GameState.PUNTOS_SIGILO)
		filas.append(["Sin que te vieran los sicarios", GameState.PUNTOS_SIGILO])
	elif detecciones > 0:
		filas.append(["Veces que te vieron (%d)" % detecciones, detecciones * GameState.PUNTOS_DETECCION])
	var maximo := PISTAS.size() * GameState.PUNTOS_PISTA + GameState.PUNTOS_LIBRO + GameState.PUNTOS_SIGILO
	var resumen := "Vidas: %d de %d.  Evidencias: %d." % [GameState.vidas, GameState.VIDAS_INICIALES, GameState.evidencias.size()]
	HUD.mostrar_resultados_nivel("FIN DEL NIVEL 2", "La Bodega", filas, resumen, maximo,
		ESCENA_SIGUIENTE if ResourceLoader.exists(ESCENA_SIGUIENTE) else "")


## Guarda el avance: si lo atrapan o reintenta, Mateo reaparece en `punto`.
func _avanzar_a(punto: Marker2D) -> void:
	_reaparicion = punto.global_position
	GameState.guardar_punto_control(_reaparicion)
	_actualizar_zonas()


func _actualizar_zonas() -> void:
	var con_libro := GameState.tiene_evidencia(EVIDENCIA_LIBRO)
	$Objetos/Hacha.visible = not GameState.tiene_hacha
	_zona_hacha.activo = not GameState.tiene_hacha
	_zona_tablas.activo = tablas.restantes > 0
	_zona_tablas.texto = "Romper las tablas" if GameState.tiene_hacha else "Revisar la puerta"
	_zona_libro.activo = not con_libro and tablas.restantes == 0
	_zona_salida.texto = "Salir por el portón" if con_libro else "Portón de carga"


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
	camara.limit_right = int(MapaBodega.TAM.x)
	camara.limit_bottom = int(MapaBodega.TAM.y)


## Luz alrededor de Mateo: la bodega está a oscuras (CanvasModulate de la escena).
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
	luz.color = Color(1.0, 0.9, 0.7)
	luz.energy = 1.3
	luz.position = Vector2(0, -10)
	jugador.add_child(luz)


func _crear_velo() -> void:
	var capa := CanvasLayer.new()
	# Encima del mundo, debajo de la pausa (15), los resultados (19) y el Game Over (20).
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
