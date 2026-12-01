extends Node2D
## Nivel 1: el Archivo del Palacio Municipal (#77, GDD 2.5).
##
## Mateo entra de noche por la puerta lateral. Tiene que llegar a la sala de archiveros
## sin que lo vea el guardia, abrir el candado del archivero C (la combinación sale de
## las pistas de la sala de juntas y de la oficina del director) y salir por la puerta
## de servicio con el Expediente CONFIDENCIAL.
##
## - El guardia (Guardia) solo avisa si ve a Mateo; aquí se llena la barra de ALERTA.
## - Si se llena: -1 vida y Mateo regresa a la entrada (o a la sala de archiveros si ya
##   tiene el expediente). Sin vidas, Game Over; Reintentar regresa al inicio del nivel.
## - Combinación incorrecta: suena la alarma y el guardia va a revisar la sala.

const EVIDENCIA_AVISO := "Aviso interno del Archivo"
const EVIDENCIA_REGISTRO := "Libro de registro de denuncias"
const EVIDENCIA_EXPEDIENTE := "Expediente CONFIDENCIAL"
const PISTAS: Array[String] = [EVIDENCIA_AVISO, EVIDENCIA_REGISTRO]
const COMBINACION := "0314"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_ASUSTADO := "res://assets/retratos/mateo_asustado.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_MATEO_SONRIENDO := "res://assets/retratos/mateo_sonriendo.png"
const VOZ_MATEO := 0.98
const VOZ_GUARDIA := 0.82

## Lo que sube la ALERTA por segundo mientras el guardia ve a Mateo (más si está cerca).
const ALERTA_SUBE := 0.8
const ALERTA_CERCA := 1.4
## Lo que baja por segundo cuando ya no lo ve.
const ALERTA_BAJA := 0.3
## Nivel de ALERTA al que sube con la alarma del candado.
const ALERTA_ALARMA := 0.5

var alerta: float = 0.0
var detecciones: int = 0

var _atrapando: bool = false
var _terminado: bool = false
var _reaparicion: Vector2
var _velo: ColorRect
var _candado: PanelCandado
var _zona_archivero: ZonaAccion
var _zona_salida: ZonaAccion

@onready var jugador: Jugador = $Jugador
@onready var guardia: Guardia = $Guardia
@onready var inicio: Marker2D = $Inicio
@onready var punto_archivos: Marker2D = $PuntoArchivos
@onready var revisar_archivos: Marker2D = $RevisarArchivos


func _ready() -> void:
	get_tree().paused = false
	HUD.entrar_al_juego()
	HUD.mostrar_marcador(true)
	Audio.musica("plaza_noche")
	_crear_velo()
	_candado = PanelCandado.new()
	add_child(_candado)
	_preparar_camara()
	_preparar_luz()
	guardia.vigilar(jugador)
	_zona_archivero = _zona($Objetos/ArchiveroC, "Revisar el archivero C", _usar_archivero)
	_zona_salida = _zona($Objetos/Salida, "Puerta de servicio", _usar_salida)
	var con_expediente := GameState.tiene_evidencia(EVIDENCIA_EXPEDIENTE)
	_reaparicion = punto_archivos.global_position if con_expediente else inicio.global_position
	# El nivel empieza con las vidas completas. Con el expediente ya se reaparece en la
	# sala de archiveros y se conservan las vidas que había al sacarlo.
	if not con_expediente:
		GameState.vidas = GameState.VIDAS_INICIALES
	# Al entrar (o al reintentar) aquí queda el punto de control del nivel.
	GameState.guardar_punto_control(_reaparicion)
	_actualizar_zonas()
	_empezar(con_expediente)


func _physics_process(delta: float) -> void:
	# Durante los diálogos la ALERTA se congela (el guardia también se detiene).
	if _atrapando or _terminado or HUD.esta_en_dialogo():
		return
	if guardia.ve_al_jugador:
		var cercania := 1.0 - clampf(guardia.distancia_al_jugador / Guardia.ALCANCE, 0.0, 1.0)
		alerta += delta * (ALERTA_SUBE + ALERTA_CERCA * cercania)
	else:
		alerta -= delta * ALERTA_BAJA
	alerta = clampf(alerta, 0.0, 1.0)
	if alerta > 0.0:
		HUD.mostrar_tension(alerta)
	else:
		HUD.ocultar_tension()
	if alerta >= 1.0:
		_atrapado()


func _empezar(con_expediente: bool) -> void:
	guardia.activo = false
	jugador.puede_moverse = false
	await _fundido(0.0, 0.8)
	if con_expediente:
		await HUD.dialogo([HUD.linea("Mateo", "Ya tengo el expediente. Solo falta salir por la puerta de servicio.", RETRATO_MATEO, VOZ_MATEO)])
		HUD.notificar("Objetivo: sal por la puerta de servicio", 4.0)
	else:
		await HUD.dialogo([
			HUD.linea("Mateo", "La puerta lateral estaba abierta... Es el cambio de turno del guardia, como dijo el de los dogos.", RETRATO_MATEO, VOZ_MATEO),
			HUD.linea("Mateo", "Si hay algo del hijo de Doña Carmen, debe estar en la sala de archiveros, al fondo. Que no me vea el guardia.", RETRATO_MATEO, VOZ_MATEO),
		])
		HUD.notificar("Objetivo: encuentra el Expediente CONFIDENCIAL", 4.0)
	jugador.puede_moverse = true
	guardia.activo = true


# ---------------------------------------------------------------- Guardia y alerta

func _atrapado() -> void:
	_atrapando = true
	jugador.puede_moverse = false
	guardia.activo = false
	guardia.mirar_hacia(jugador.global_position)
	detecciones += 1
	GameState.agregar_puntos(GameState.PUNTOS_DETECCION)
	Audio.reproducir("dano")
	await HUD.dialogo([
		HUD.linea("Guardia", "¡Oye! ¿Quién anda ahí? ¡Alto!", null, VOZ_GUARDIA),
		HUD.linea("Mateo", "¡Me vio!", RETRATO_MATEO_ASUSTADO, VOZ_MATEO),
	])
	jugador.puede_moverse = false
	await _fundido(1.0, 0.5)
	HUD.ocultar_tension()
	if GameState.vidas <= 1:
		HUD.game_over.mensaje = "El guardia del Archivo te atrapó. Nadie va a saber lo que viste."
		GameState.perder_vida()
		return
	GameState.perder_vida()
	alerta = 0.0
	jugador.global_position = _reaparicion
	jugador.actualizar_animacion(Vector2.ZERO)
	guardia.reiniciar()
	await _fundido(0.0, 0.5)
	HUD.notificar("El guardia te vio. Te quedan %d vidas." % GameState.vidas, 3.0)
	jugador.puede_moverse = true
	guardia.activo = true
	_atrapando = false


# ---------------------------------------------------------------- Candado y salida

func _usar_archivero() -> void:
	if GameState.tiene_evidencia(EVIDENCIA_EXPEDIENTE):
		await HUD.dialogo([HUD.linea("Mateo", "Ya está vacío. Hay que salir de aquí.", RETRATO_MATEO, VOZ_MATEO)])
		return
	jugador.puede_moverse = false
	var codigo: String = await _candado.pedir("ARCHIVERO C", "Un candado de 4 dígitos")
	if codigo == "":
		jugador.puede_moverse = true
		return
	if codigo == COMBINACION:
		await _abrir_archivero()
	else:
		await _alarma()


func _abrir_archivero() -> void:
	Audio.reproducir("candado")
	await HUD.dialogo([
		HUD.linea("Mateo", "¡Abrió! ...\"Expediente CONFIDENCIAL. Denuncia 0314.\"", RETRATO_MATEO_SONRIENDO, VOZ_MATEO),
		HUD.linea("Mateo", "Fotos, nombres, oficios con sello de la Presidencia... Esto es lo que no querían que nadie viera.", RETRATO_MATEO, VOZ_MATEO),
	])
	if GameState.agregar_evidencia(EVIDENCIA_EXPEDIENTE):
		GameState.agregar_puntos(GameState.PUNTOS_EXPEDIENTE)
		Audio.reproducir("evidencia")
		HUD.notificar("Evidencia obtenida: %s (+%d)" % [EVIDENCIA_EXPEDIENTE, GameState.PUNTOS_EXPEDIENTE], 3.5)
	# Si el guardia lo ve después de esto, reaparece aquí y conserva el expediente.
	_reaparicion = punto_archivos.global_position
	GameState.guardar_punto_control(_reaparicion)
	_actualizar_zonas()


func _alarma() -> void:
	Audio.reproducir("alarma")
	alerta = maxf(alerta, ALERTA_ALARMA)
	await HUD.dialogo([HUD.linea("Mateo", "¡No era esa! Ese ruido... alguien viene.", RETRATO_MATEO_ASUSTADO, VOZ_MATEO)])
	# El guardia va a la puerta de la sala de archiveros y se asoma.
	var camino: Array[Vector2] = [Vector2(revisar_archivos.global_position.x, 320.0), revisar_archivos.global_position]
	guardia.investigar(camino)


func _usar_salida() -> void:
	if not GameState.tiene_evidencia(EVIDENCIA_EXPEDIENTE):
		await HUD.dialogo([HUD.linea("Mateo", "No me voy sin el expediente. Para eso vine.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO)])
		return
	await _terminar()


func _terminar() -> void:
	_terminado = true
	jugador.puede_moverse = false
	guardia.activo = false
	HUD.ocultar_tension()
	await HUD.dialogo([HUD.linea("Mateo", "Ya estoy afuera... Ahora sí, Doña Carmen va a saber la verdad.", RETRATO_MATEO, VOZ_MATEO)])
	await _fundido(1.0, 1.0)
	var pistas := 0
	for p in PISTAS:
		if GameState.tiene_evidencia(p):
			pistas += 1
	var filas: Array = [
		["Pistas del Archivo (%d de %d)" % [pistas, PISTAS.size()], pistas * GameState.PUNTOS_PISTA],
		["Expediente CONFIDENCIAL", GameState.PUNTOS_EXPEDIENTE],
	]
	if detecciones == 0:
		GameState.agregar_puntos(GameState.PUNTOS_SIGILO)
		filas.append(["Sin que te viera el guardia", GameState.PUNTOS_SIGILO])
	else:
		filas.append(["Veces que te vio el guardia (%d)" % detecciones, detecciones * GameState.PUNTOS_DETECCION])
	var maximo := PISTAS.size() * GameState.PUNTOS_PISTA + GameState.PUNTOS_EXPEDIENTE + GameState.PUNTOS_SIGILO
	var resumen := "Vidas: %d de %d.  Evidencias: %d." % [GameState.vidas, GameState.VIDAS_INICIALES, GameState.evidencias.size()]
	HUD.mostrar_resultados_nivel("FIN DEL NIVEL 1", "El Archivo", filas, resumen, maximo)


func _actualizar_zonas() -> void:
	var con_expediente := GameState.tiene_evidencia(EVIDENCIA_EXPEDIENTE)
	_zona_archivero.texto = "Revisar el archivero C" if not con_expediente else "Archivero C (vacío)"
	_zona_salida.texto = "Salir por la puerta de servicio" if con_expediente else "Puerta de servicio"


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
	camara.limit_right = int(MapaArchivo.TAM.x)
	camara.limit_bottom = int(MapaArchivo.TAM.y)


## Luz alrededor de Mateo: el Archivo está a oscuras (CanvasModulate de la escena).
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
	luz.color = Color(1.0, 0.92, 0.75)
	luz.energy = 0.9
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
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(_velo)


func _fundido(alfa: float, segundos: float) -> void:
	var tween := create_tween()
	tween.tween_property(_velo, "color:a", alfa, segundos)
	await tween.finished
