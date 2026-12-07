@tool
class_name MapaCasino
extends Node2D
## Mapa del Casino del Diablo (Nivel 3, #101): muros, muebles y colisiones.
##
## Mientras no exista `ARTE` se dibuja con rectángulos. Al guardar ahí el dibujo de Demian
## (proporción 3:2, por ejemplo 1600x1067) se usa solo, sin cambiar código, y en el editor
## las colisiones se ven en rojo encima para comprobar que coincidan. El fuego no va en el
## dibujo: lo pone el juego (Fuego), porque se prende y se apaga.
##
##   +-----------------+ escombro +------------------+
##   | Interrogatorio  |  (bloque) | Barra / oficina  |
##   +---  -----------+-----------+----------  ------+
##   |  pasillo de arriba (y = 290)                    |
##   |   [P]       [P]       [P]       [P]             |
##   |  pasillo de en medio (y = 420)        [escombro]|
##   |   [P]       [P]       [P]       [P]             |
##   |  pasillo de abajo (y = 560)                     |
##   +-------------------[SALIDA]---------------------+

const ARTE := "res://assets/acto3/mapa_casino.jpg"
const TAM := Vector2(960, 640)

## Centro de los pasillos. Los sicarios solo caminan por estas líneas.
const PASILLOS_Y: Array[float] = [290.0, 420.0, 560.0]
const PASILLOS_X: Array[float] = [90.0, 280.0, 480.0, 680.0, 870.0]

## Puertas de los cuartos de arriba y la salida principal (huecos en los muros).
const PUERTA_INTERROGATORIO := Rect2(160, 200, 48, 50)
const PUERTA_BARRA := Rect2(740, 200, 48, 50)
const SALIDA := Rect2(440, 604, 80, 36)

const MUROS: Array[Rect2] = [
	# Contorno (la salida principal es el hueco de abajo, entre x = 440 y 520)
	Rect2(0, 0, 960, 80), Rect2(0, 80, 36, 560), Rect2(924, 80, 36, 560),
	Rect2(36, 604, 404, 36), Rect2(520, 604, 404, 36), Rect2(440, 628, 80, 12),
	# Entre el interrogatorio y la barra: parte del techo que se cayó
	Rect2(400, 80, 160, 120),
	# Entre los cuartos y el salón (puertas del interrogatorio y de la barra)
	Rect2(36, 200, 124, 50), Rect2(208, 200, 532, 50), Rect2(788, 200, 136, 50),
]

## Pilares de concreto del salón, entre los pasillos.
const PILARES: Array[Rect2] = [
	Rect2(163, 333, 44, 44), Rect2(358, 333, 44, 44), Rect2(558, 333, 44, 44), Rect2(753, 333, 44, 44),
	Rect2(163, 468, 44, 44), Rect2(358, 468, 44, 44), Rect2(558, 468, 44, 44), Rect2(753, 468, 44, 44),
]

const MESAS: Array[Rect2] = [
	# Interrogatorio: silla de madera y una mesita
	Rect2(186, 112, 28, 26), Rect2(300, 92, 64, 30),
	# Barra: mostrador roto, repisa de botellas y la mesa del libro
	Rect2(586, 120, 130, 28), Rect2(600, 80, 150, 22), Rect2(830, 112, 64, 34),
	# Salón: mesas de juego volcadas
	Rect2(298, 330, 44, 26), Rect2(410, 500, 40, 34), Rect2(605, 330, 44, 26), Rect2(815, 470, 30, 40),
]

## Escombros que bloquean: uno tapa el pasillo de en medio del lado derecho.
const ESCOMBROS: Array[Rect2] = [
	Rect2(60, 140, 54, 34), Rect2(780, 398, 56, 44), Rect2(36, 250, 30, 30),
]


func _ready() -> void:
	z_index = -10
	if ResourceLoader.exists(ARTE):
		var textura := load(ARTE) as Texture2D
		var arte := Sprite2D.new()
		arte.texture = textura
		arte.centered = false
		arte.scale = TAM / textura.get_size()
		# Debajo de lo que dibuja _draw() en el editor.
		arte.z_index = -1
		add_child(arte)
		_crear_dinteles(textura)
	if Engine.is_editor_hint():
		return
	var cuerpo := StaticBody2D.new()
	add_child(cuerpo)
	for r in colisiones():
		var forma := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		forma.shape = rect
		forma.position = r.get_center()
		cuerpo.add_child(forma)


## Los marcos de las dos puertas de arriba se dibujan encima de Mateo para que pase por debajo.
func _crear_dinteles(textura: Texture2D) -> void:
	var escala := TAM / textura.get_size()
	for puerta: Rect2 in [PUERTA_INTERROGATORIO, PUERTA_BARRA]:
		var r := Rect2(puerta.position.x - 6, puerta.position.y - 2, puerta.size.x + 12, 22)
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(r.position / escala, r.size / escala)
		var dintel := Sprite2D.new()
		dintel.texture = atlas
		dintel.centered = false
		dintel.position = r.position
		dintel.scale = escala
		dintel.z_as_relative = false
		dintel.z_index = 5
		add_child(dintel)


## Todo lo que tapa el paso y la vista de los sicarios.
static func colisiones() -> Array[Rect2]:
	var todo: Array[Rect2] = []
	todo.append_array(MUROS)
	todo.append_array(PILARES)
	todo.append_array(MESAS)
	todo.append_array(ESCOMBROS)
	return todo


func _draw() -> void:
	if ResourceLoader.exists(ARTE):
		if Engine.is_editor_hint():
			for r in colisiones():
				draw_rect(r, Color(1, 0.15, 0.15, 0.3), true)
				draw_rect(r, Color(1, 0.15, 0.15, 0.9), false, 1.0)
		return
	_dibujar_provisional()


func _dibujar_provisional() -> void:
	# Piso: alfombra quemada del salón y loseta en los cuartos.
	draw_rect(Rect2(Vector2.ZERO, TAM), Color("4a2b2b"))
	for x in range(0, int(TAM.x), 40):
		for y in range(250, int(TAM.y), 40):
			if (x / 40 + y / 40) % 2 == 0:
				draw_rect(Rect2(x, y, 40, 40), Color("52302f"))
	draw_rect(Rect2(36, 80, 364, 120), Color("5e5a52"))
	draw_rect(Rect2(560, 80, 364, 120), Color("4d4036"))
	for x in range(36, 924, 32):
		draw_line(Vector2(x, 80), Vector2(x, 200), Color(0, 0, 0, 0.12), 1.0)
	# Manchas de hollín
	for c: Vector3 in [Vector3(300, 300, 34), Vector3(620, 560, 40), Vector3(120, 520, 30), Vector3(860, 330, 28), Vector3(700, 150, 24)]:
		draw_circle(Vector2(c.x, c.y), c.z, Color(0.08, 0.05, 0.05, 0.45))
	for r in MUROS:
		draw_rect(r, Color("231c1c"))
	# Cara de los muros que da al salón y a los cuartos
	for r: Rect2 in [Rect2(36, 50, 364, 30), Rect2(560, 50, 364, 30), Rect2(36, 226, 124, 24), Rect2(208, 226, 532, 24), Rect2(788, 226, 136, 24)]:
		draw_rect(r, Color("6b3a3a"))
		for x in range(int(r.position.x) + 8, int(r.end.x), 16):
			draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color("5a2f2f"), 2.0)
	# Bloque derrumbado entre los cuartos
	for i in 7:
		draw_rect(Rect2(410 + (i * 37) % 130, 90 + (i * 23) % 90, 26, 18), Color("3d3633"))
	for r in PILARES:
		draw_rect(r, Color("8a8580"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 10)), Color("a39d97"))
		draw_rect(r, Color("2a2624"), false, 2.0)
		draw_line(r.position + Vector2(10, 16), r.position + Vector2(24, 34), Color("5d5955"), 2.0)
	for r in MESAS:
		draw_rect(r, Color("2f4d34"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.35)), Color("6a4a2c"))
		draw_rect(r, Color("140f0c"), false, 2.0)
	for r in ESCOMBROS:
		draw_rect(r, Color("4a4440"))
		for i in 4:
			draw_rect(Rect2(r.position + Vector2(4 + (i * 13) % int(maxf(r.size.x - 14, 1.0)), 4 + (i * 9) % int(maxf(r.size.y - 12, 1.0))), Vector2(12, 9)), Color("6b6460"))
		draw_rect(r, Color("1d1a18"), false, 2.0)
	# Libro sobre la mesa de la barra (lo pinta el juego aparte) y puertas
	draw_rect(Rect2(440, 604, 80, 24), Color("7a5a2a"))
	draw_rect(Rect2(444, 606, 34, 20), Color("9a7438"))
	draw_rect(Rect2(482, 606, 34, 20), Color("9a7438"))
