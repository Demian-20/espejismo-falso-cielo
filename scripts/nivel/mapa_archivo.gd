@tool
class_name MapaArchivo
extends Node2D
## Mapa del Archivo Municipal (Nivel 1, #77): el dibujo de Demian y sus colisiones.
##
## Las colisiones (capa 1) están medidas sobre el dibujo y también tapan la vista del
## guardia. En el editor se ven en rojo para ajustarlas si cambia el arte.
##
##   +----------------+   +----------+   +------------------+
##   | Sala de juntas |   | Escalera |   | Oficina del dir. |
##   +----  ----------+---+---  -----+---+----------  ------+
##   |              Oficina central y pasillo               |
##   +----------  ----+---+----------+---+------  ----------+
##   | Entrada        |   |  Baños   |   | Sala de archivos |
##   +----------------+   +----------+   +------------------+

const ARTE := preload("res://assets/acto1/mapa_archivo.jpg")
const TAM := Vector2(960, 640)
## Altura libre de muebles del pasillo: por aquí camina el guardia de lado a lado.
const PASILLO_Y := 337.0
## Centro de la puerta de la sala de archiveros.
const PUERTA_ARCHIVOS_X := 757.0

## Muros: los huecos entre ellos son las puertas.
const MUROS: Array[Rect2] = [
	# Contorno
	Rect2(0, 0, 960, 80), Rect2(0, 80, 40, 400), Rect2(0, 480, 36, 121), Rect2(921, 80, 39, 521), Rect2(0, 601, 960, 39),
	# Entre las salas de arriba, y la escalera (solo se pisa el descanso)
	Rect2(320, 80, 80, 120), Rect2(400, 80, 159, 80), Rect2(559, 80, 81, 120),
	# Entre las salas de arriba y el pasillo (puertas: juntas, escalera y director)
	Rect2(0, 200, 98, 78), Rect2(145, 200, 308, 78), Rect2(501, 200, 315, 78), Rect2(862, 200, 98, 78),
	# Entre el pasillo y las salas de abajo (puertas: entrada y archiveros)
	Rect2(0, 400, 230, 80), Rect2(267, 400, 470, 80), Rect2(778, 400, 182, 80),
	# Baños: no se entra
	Rect2(320, 480, 322, 121),
]

## Muebles: tapan el paso y la vista igual que los muros.
const MUEBLES: Array[Rect2] = [
	# Sala de juntas: mesa, sillas, papeles y planta
	Rect2(112, 117, 152, 62), Rect2(132, 94, 18, 23), Rect2(173, 94, 18, 23), Rect2(213, 94, 18, 23),
	Rect2(91, 127, 21, 32), Rect2(264, 127, 21, 32), Rect2(132, 179, 18, 11), Rect2(213, 179, 18, 11),
	Rect2(40, 80, 42, 30), Rect2(288, 80, 24, 35),
	# Oficina del director: credenza, repisa, sillón, escritorio y librero
	Rect2(645, 80, 74, 28), Rect2(642, 115, 25, 76), Rect2(774, 86, 30, 31), Rect2(732, 117, 110, 55), Rect2(847, 80, 74, 28),
	# Pasillo: escritorios de arriba y de abajo, botes, plantas, banca y repisa
	Rect2(200, 273, 77, 46), Rect2(361, 273, 77, 46), Rect2(522, 273, 77, 46), Rect2(683, 273, 77, 46),
	Rect2(361, 355, 77, 45), Rect2(562, 355, 77, 45), Rect2(608, 278, 18, 28), Rect2(647, 376, 19, 24),
	Rect2(44, 278, 26, 24), Rect2(889, 278, 24, 22), Rect2(40, 312, 27, 88), Rect2(900, 303, 21, 97),
	# Entrada: puerta, banca, repisa y planta
	Rect2(36, 493, 34, 67), Rect2(80, 480, 76, 19), Rect2(298, 484, 22, 66), Rect2(286, 550, 28, 50),
	# Sala de archiveros: A, B, C, gabinete y D
	Rect2(643, 480, 36, 39), Rect2(683, 480, 37, 39), Rect2(804, 480, 37, 39), Rect2(643, 541, 32, 60), Rect2(722, 541, 79, 60),
]


func _ready() -> void:
	z_index = -10
	var arte := Sprite2D.new()
	arte.texture = ARTE
	arte.centered = false
	arte.scale = TAM / ARTE.get_size()
	# Debajo de lo que dibuja _draw() en el editor.
	arte.z_index = -1
	add_child(arte)
	if Engine.is_editor_hint():
		return
	var cuerpo := StaticBody2D.new()
	cuerpo.name = "Colisiones"
	add_child(cuerpo)
	for r: Rect2 in MUROS + MUEBLES:
		var forma := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		forma.shape = rect
		forma.position = r.get_center()
		cuerpo.add_child(forma)


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	for r: Rect2 in MUROS + MUEBLES:
		draw_rect(r, Color(1, 0.2, 0.2, 0.25))
		draw_rect(r, Color(1, 0.3, 0.3), false, 1.0)
