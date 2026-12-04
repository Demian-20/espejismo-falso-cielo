class_name Tablas
extends StaticBody2D
## Tablas clavadas que tapan una puerta (#86). Se rompen a hachazos, una por golpe, y
## mientras quede alguna tapan el paso y la vista. El nodo va en la base de la puerta.

## Se emite al romper la última.
signal rotas

const TOTAL: int = 3
const COLOR_TABLA := Color("a07a4a")
const COLOR_BORDE := Color("2a1e10")

@export var ancho: float = 48.0
@export var alto: float = 62.0

var restantes: int = TOTAL

var _forma: CollisionShape2D


func _ready() -> void:
	_forma = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(ancho, 24)
	_forma.shape = rect
	_forma.position = Vector2(0, -12)
	add_child(_forma)


func golpear() -> void:
	if restantes <= 0:
		return
	restantes -= 1
	Audio.reproducir("hachazo")
	queue_redraw()
	var sacudida := create_tween()
	for x: float in [2.0, -2.0, 1.0, 0.0]:
		sacudida.tween_property(self, "position:x", position.x + x, 0.04)
	if restantes == 0:
		Audio.reproducir("tabla_rota")
		quitar()
		rotas.emit()


## Deja el paso libre sin ruido (al reintentar con el libro en la mano).
func quitar() -> void:
	restantes = 0
	_forma.set_deferred("disabled", true)
	queue_redraw()


func _draw() -> void:
	for i in restantes:
		var y := -alto + 12.0 + i * 19.0
		var caida := 5.0 if i % 2 == 0 else -5.0
		var puntos := PackedVector2Array([
			Vector2(-ancho / 2 - 5, y - caida), Vector2(ancho / 2 + 5, y + caida),
			Vector2(ancho / 2 + 5, y + caida + 11), Vector2(-ancho / 2 - 5, y - caida + 11),
		])
		draw_colored_polygon(puntos, COLOR_TABLA)
		puntos.append(puntos[0])
		draw_polyline(puntos, COLOR_BORDE, 2.0)
		draw_circle(Vector2(-ancho / 2, y - caida + 5), 1.5, COLOR_BORDE)
		draw_circle(Vector2(ancho / 2, y + caida + 5), 1.5, COLOR_BORDE)
	if restantes == 0:
		# Astillas en el piso, a los lados de la puerta.
		for x: float in [-22.0, -14.0, 16.0, 23.0]:
			draw_line(Vector2(x, -3), Vector2(x + 7, -6 if x < 0 else 1), COLOR_TABLA, 3.0)
