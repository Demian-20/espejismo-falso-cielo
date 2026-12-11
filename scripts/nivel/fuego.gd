class_name Fuego
extends Node2D
## Foco de incendio del Casino del Diablo (#101). Quema a Mateo si se mete en él.
##
## - Fijo: siempre quema. Sirve para tapar un pasillo o un rincón.
## - Intermitente: se aviva `encendido` segundos y baja a brasas `apagado` segundos; en las
##   brasas se puede pasar. Medio segundo antes de avivarse, las brasas crecen como aviso.
## - `activo` en false lo esconde: el nivel prende algunos cuando el fuego se extiende.

## Tamaño de la zona que quema, centrada en la posición del nodo.
@export var tam: Vector2 = Vector2(40, 40)
@export var intermitente: bool = false
@export var encendido: float = 1.8
@export var apagado: float = 1.6
## Desfase del ciclo, para que dos fuegos intermitentes no se prendan al mismo tiempo.
@export var fase: float = 0.0
@export var activo: bool = true:
	set(valor):
		activo = valor
		visible = valor
		if _luz:
			_luz.enabled = valor

const AVISO := 0.5

var _t: float = 0.0
var _luz: PointLight2D


func _ready() -> void:
	visible = activo
	_t = fase
	var degradado := Gradient.new()
	degradado.set_color(0, Color(1, 1, 1, 1))
	degradado.set_color(1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 128
	textura.height = 128
	_luz = PointLight2D.new()
	_luz.texture = textura
	_luz.color = Color(1.0, 0.55, 0.2)
	_luz.texture_scale = maxf(tam.x, tam.y) / 40.0
	_luz.enabled = activo
	add_child(_luz)


func _process(delta: float) -> void:
	if not activo:
		return
	_t += delta
	var fuerza := nivel()
	_luz.energy = 0.5 + 0.9 * fuerza + 0.1 * sin(_t * 23.0)
	queue_redraw()


## 1.0 cuando quema, entre 0 y 0.5 en las brasas (sube durante el aviso).
func nivel() -> float:
	if not intermitente:
		return 1.0
	var ciclo := encendido + apagado
	var t := fmod(_t, ciclo)
	if t < encendido:
		return 1.0
	var falta := ciclo - t
	return 0.15 + (0.35 * (1.0 - falta / AVISO) if falta < AVISO else 0.0)


func quema() -> bool:
	return activo and nivel() >= 1.0


## La zona que quema, en coordenadas globales (un poco más chica que el dibujo).
func zona() -> Rect2:
	return Rect2(global_position - tam / 2.0, tam).grow(-4.0)


func contiene(punto: Vector2) -> bool:
	return quema() and zona().has_point(punto)


func _draw() -> void:
	var fuerza := nivel()
	var r := Rect2(-tam / 2.0, tam)
	# Piso quemado
	draw_rect(r, Color(0.1, 0.05, 0.03, 0.55))
	var lenguas := maxi(3, int(tam.x / 10.0))
	for i in lenguas:
		var x := r.position.x + (i + 0.5) * tam.x / lenguas
		var vaiven := sin(_t * 9.0 + i * 1.7) * 3.0
		var alto := tam.y * (0.25 + 0.75 * fuerza) * (0.75 + 0.25 * sin(_t * 13.0 + i * 2.3))
		var base := r.end.y - 2.0
		var ancho := tam.x / lenguas * 0.75
		var punta := Vector2(x + vaiven, base - alto)
		draw_colored_polygon(PackedVector2Array([Vector2(x - ancho, base), punta, Vector2(x + ancho, base)]),
			Color(0.85, 0.25, 0.05, 0.9) if fuerza >= 1.0 else Color(0.55, 0.15, 0.05, 0.8))
		draw_colored_polygon(PackedVector2Array([Vector2(x - ancho * 0.5, base), punta.lerp(Vector2(x, base), 0.35), Vector2(x + ancho * 0.5, base)]),
			Color(1.0, 0.75, 0.2, 0.95) if fuerza >= 1.0 else Color(0.9, 0.4, 0.1, 0.7))
	if fuerza < 1.0:
		# Brasas
		for i in 5:
			draw_circle(Vector2(r.position.x + 6 + (i * 11) % int(maxf(tam.x - 12, 1.0)), r.end.y - 5 - (i % 2) * 4), 2.0, Color(1, 0.5, 0.1, 0.6 + 0.4 * fuerza))
