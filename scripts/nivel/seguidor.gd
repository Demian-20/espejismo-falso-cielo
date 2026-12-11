class_name Seguidor
extends Node2D
## Personaje que camina detrás de Mateo (Antonio en el Casino del Diablo, #101).
##
## Va pisando por donde pasó Mateo (una fila de puntos), así no se atora en los muros ni
## atraviesa el fuego que Mateo esquivó. No choca con nada y los sicarios no lo ven.

## Distancia a la que se queda detrás de Mateo.
const DISTANCIA := 30.0
const VELOCIDAD := 190.0
## Cada cuánto deja Mateo un punto en la fila.
const PASO := 6.0

@export var cuadros: SpriteFrames
var objetivo: Node2D
var siguiendo: bool = false

var _fila: Array[Vector2] = []
var _sprite: AnimatedSprite2D
var _mirada: String = "abajo"


func _ready() -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = cuadros
	_sprite.position = Vector2(0, -18)
	_sprite.scale = Vector2(1.5, 1.5)
	add_child(_sprite)
	_sprite.play("idle_abajo")


## Lo pone en `punto` y olvida el camino (al empezar o al reaparecer Mateo).
func colocar(punto: Vector2) -> void:
	global_position = punto
	_fila.clear()
	_animar(Vector2.ZERO)


func mirar(direccion: String) -> void:
	_mirada = direccion
	_animar(Vector2.ZERO)


func _physics_process(delta: float) -> void:
	if objetivo == null or not siguiendo:
		return
	var destino := objetivo.global_position
	if _fila.is_empty() or _fila.back().distance_to(destino) >= PASO:
		_fila.append(destino)
	# Avanza por la fila mientras esté más lejos que DISTANCIA de Mateo.
	var movimiento := Vector2.ZERO
	var queda := VELOCIDAD * delta
	while not _fila.is_empty() and global_position.distance_to(destino) > DISTANCIA and queda > 0.0:
		var siguiente: Vector2 = _fila[0]
		var d := siguiente - global_position
		if d.length() <= queda:
			global_position = siguiente
			movimiento += d
			queda -= d.length()
			_fila.pop_front()
		else:
			global_position += d.normalized() * queda
			movimiento += d.normalized() * queda
			queda = 0.0
	_animar(movimiento)


func _animar(movimiento: Vector2) -> void:
	if movimiento.length() > 0.1:
		if absf(movimiento.x) > absf(movimiento.y):
			_mirada = "lado"
			_sprite.flip_h = movimiento.x < 0.0
		else:
			_mirada = "abajo" if movimiento.y > 0.0 else "arriba"
	var nombre := ("walk_" if movimiento.length() > 0.1 else "idle_") + _mirada
	if _sprite.animation != nombre:
		_sprite.play(nombre)
