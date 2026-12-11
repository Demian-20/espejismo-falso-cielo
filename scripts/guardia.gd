class_name Guardia
extends Personaje
## Guardia del Archivo (Nivel 1, #77) y sicarios de la bodega (Nivel 2, #86): recorre una ruta fija y ve con un cono de visión.
##
## La ruta son los Marker2D hijos del nodo `ruta` (en orden, y al terminar vuelve al
## primero). Si un Marker2D tiene el metadato "mirar" ("arriba", "abajo", "izquierda" o
## "derecha"), ahí se detiene `espera` segundos mirando hacia allá; los demás son de paso.
##
## El guardia no decide qué pasa cuando ve a Mateo: solo expone `ve_al_jugador` y
## `distancia_al_jugador`; el nivel llena la barra de ALERTA con eso.

## Se emite al llegar al punto que se le mandó revisar con `investigar()`.
signal llego_a_investigar

const ALCANCE: float = 170.0
## Mitad del ángulo del cono, en grados.
const MEDIO_ANGULO: float = 32.0
const RAYOS_CONO: int = 20
const VELOCIDAD_RUTA: float = 70.0
const VELOCIDAD_ALARMA: float = 120.0

@export var ruta: NodePath
@export var espera: float = 1.4

var ve_al_jugador: bool = false
var distancia_al_jugador: float = INF
var activo: bool = true

var _puntos: Array[Marker2D] = []
var _indice: int = 0
var _esperando: float = 0.0
var _investigando: Array[Vector2] = []
## Puntos para salir de donde fue a revisar, antes de retomar la ruta.
var _regreso: Array[Vector2] = []
var _cono: Polygon2D
var _jugador: Node2D


func _ready() -> void:
	super._ready()
	velocidad = VELOCIDAD_RUTA
	var nodo_ruta := get_node_or_null(ruta)
	if nodo_ruta != null:
		for hijo in nodo_ruta.get_children():
			if hijo is Marker2D:
				_puntos.append(hijo)
	_crear_cono()
	animacion.play("idle_abajo")


## Persona a la que vigila (Mateo).
func vigilar(jugador: Node2D) -> void:
	_jugador = jugador


## Lo regresa al primer punto de la ruta, quieto y sin alarma (al reaparecer Mateo).
func reiniciar() -> void:
	_investigando.clear()
	_regreso.clear()
	_indice = 0
	_esperando = espera
	velocidad = VELOCIDAD_RUTA
	if not _puntos.is_empty():
		global_position = _puntos[0].global_position
	actualizar_animacion(Vector2.ZERO)


## Va a revisar el último punto de `camino` (puntos globales) y luego vuelve a su ruta.
## Sale por el penúltimo, por donde entró: si fuera directo a su ruta se atoraría en la pared.
func investigar(camino: Array[Vector2]) -> void:
	_investigando = camino.duplicate()
	_regreso.clear()
	if camino.size() > 1:
		_regreso.append(camino[-2])
	velocidad = VELOCIDAD_ALARMA


## Voltea hacia un punto sin moverse.
func mirar_hacia(punto: Vector2) -> void:
	var d := punto - global_position
	direccion_mirada = Vector2(signf(d.x), 0) if absf(d.x) > absf(d.y) else Vector2(0, signf(d.y))
	actualizar_animacion(Vector2.ZERO)
	_voltear_sprite()


func _physics_process(delta: float) -> void:
	# Durante los diálogos el guardia se queda quieto, para que no atrape a Mateo mientras lee.
	if activo and not HUD.esta_en_dialogo():
		_avanzar(delta)
	elif velocity != Vector2.ZERO:
		velocity = Vector2.ZERO
		actualizar_animacion(Vector2.ZERO)
	_revisar_vista()
	_actualizar_cono()


func _avanzar(delta: float) -> void:
	var destino: Variant = null
	if not _investigando.is_empty():
		destino = _investigando[0]
	elif _esperando > 0.0:
		_esperando -= delta
		velocity = Vector2.ZERO
		actualizar_animacion(Vector2.ZERO)
		return
	elif not _regreso.is_empty():
		destino = _regreso[0]
	elif not _puntos.is_empty():
		destino = _puntos[_indice].global_position
	if destino == null:
		return
	var d: Vector2 = destino - global_position
	if d.length() <= 3.0:
		_llegar()
		return
	# Solo en línea recta horizontal o vertical, como Mateo.
	var dir := Vector2(signf(d.x), 0) if absf(d.x) > 2.0 else Vector2(0, signf(d.y))
	mover(dir)


func _llegar() -> void:
	velocity = Vector2.ZERO
	if not _investigando.is_empty():
		_investigando.remove_at(0)
		if _investigando.is_empty():
			velocidad = VELOCIDAD_RUTA
			_esperando = espera * 2.0
			llego_a_investigar.emit()
		return
	if not _regreso.is_empty():
		_regreso.remove_at(0)
		return
	var punto := _puntos[_indice]
	# Solo se detiene en los puntos que dicen hacia dónde mirar; los demás son de paso.
	if punto.has_meta("mirar"):
		var hacia: String = str(punto.get_meta("mirar"))
		direccion_mirada = {"arriba": Vector2.UP, "abajo": Vector2.DOWN, "izquierda": Vector2.LEFT,
			"derecha": Vector2.RIGHT}.get(hacia, direccion_mirada)
		_voltear_sprite()
		_esperando = espera
	_indice = (_indice + 1) % _puntos.size()


func _voltear_sprite() -> void:
	if direccion_mirada.x != 0.0:
		ultima_direccion = "lado"
		animacion.flip_h = direccion_mirada.x < 0.0
	elif direccion_mirada.y < 0.0:
		ultima_direccion = "arriba"
		animacion.flip_h = false
	else:
		ultima_direccion = "abajo"
		animacion.flip_h = false
	animacion.play("idle_" + ultima_direccion)


## Punto de donde sale la vista: la cabeza del guardia.
func _ojos() -> Vector2:
	return global_position + Vector2(0, -12)


func _revisar_vista() -> void:
	ve_al_jugador = false
	distancia_al_jugador = INF
	if _jugador == null or not is_instance_valid(_jugador):
		return
	var objetivo := _jugador.global_position + Vector2(0, -8)
	var d := objetivo - _ojos()
	if d.length() > ALCANCE:
		return
	if absf(rad_to_deg(direccion_mirada.angle_to(d))) > MEDIO_ANGULO:
		return
	var consulta := PhysicsRayQueryParameters2D.create(_ojos(), objetivo, 1, [get_rid()])
	var choque := get_world_2d().direct_space_state.intersect_ray(consulta)
	if choque.is_empty() or choque.collider == _jugador:
		ve_al_jugador = true
		distancia_al_jugador = d.length()


func _crear_cono() -> void:
	_cono = Polygon2D.new()
	_cono.color = Color(1.0, 0.86, 0.45, 0.22)
	# Se ve igual de claro aunque el nivel esté oscuro.
	var material := CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_cono.material = material
	# Encima del piso y los muebles (-10), debajo de los personajes.
	_cono.z_index = -1
	_cono.top_level = true
	add_child(_cono)


## Recorta el cono con rayos para que no atraviese muros ni muebles.
func _actualizar_cono() -> void:
	var excluir: Array[RID] = [get_rid()]
	if _jugador is CollisionObject2D:
		excluir.append((_jugador as CollisionObject2D).get_rid())
	var espacio := get_world_2d().direct_space_state
	var origen := _ojos()
	var puntos := PackedVector2Array([origen])
	var base := direccion_mirada.angle()
	for i in RAYOS_CONO + 1:
		var a := base + deg_to_rad(-MEDIO_ANGULO + 2.0 * MEDIO_ANGULO * i / RAYOS_CONO)
		var fin := origen + Vector2.from_angle(a) * ALCANCE
		var choque := espacio.intersect_ray(PhysicsRayQueryParameters2D.create(origen, fin, 1, excluir))
		puntos.append(choque.position if not choque.is_empty() else fin)
	_cono.polygon = puntos
	_cono.color.a = 0.38 if ve_al_jugador else 0.22
