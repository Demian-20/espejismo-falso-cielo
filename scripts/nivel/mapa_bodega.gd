@tool
class_name MapaBodega
extends Node2D
## Mapa de la bodega (Nivel 2, #86): muros, muebles y colisiones.
##
## Mientras no exista `ARTE` se dibuja con rectángulos. Al guardar ahí el dibujo de Demian
## (proporción 3:2, por ejemplo 1600x1067) se usa solo, sin cambiar código, y en el editor
## las colisiones se ven en rojo encima para comprobar que coincidan.
##
##   +--------------+  +-----------+  +---------------+
##   | Herramientas |  | Descanso  |  | Oficina       |
##   +----  --------+--+----   ----+--+-----[tablas]--+
##   |  pasillo de arriba (y = 310)                   |
##   |  [cajas]   [cajas]   [cajas]        [c]        |
##   |  pasillo de en medio (y = 447)            Salida
##   |  [cajas]   [cajas]   [camioneta]    [c]        |
##   Entrada  pasillo de abajo (y = 580)              |
##   +------------------------------------------------+

const ARTE := "res://assets/acto2/mapa_bodega.jpg"
const TAM := Vector2(960, 640)

## Centro de los pasillos. Los sicarios solo caminan por estas líneas.
const PASILLOS_Y: Array[float] = [310.0, 447.0, 580.0]
const PASILLOS_X: Array[float] = [62.0, 295.0, 525.0, 784.0, 897.0]

## Hueco de la puerta de la oficina, donde van las tablas.
const PUERTA_OFICINA := Rect2(760, 200, 48, 78)

const MUROS: Array[Rect2] = [
	# Contorno
	Rect2(0, 0, 960, 80), Rect2(0, 80, 36, 560), Rect2(924, 80, 36, 560), Rect2(36, 604, 888, 36),
	# Entre los cuartos de arriba
	Rect2(300, 80, 40, 120), Rect2(600, 80, 40, 120),
	# Entre los cuartos y la nave (puertas: herramientas, descanso y oficina)
	Rect2(36, 200, 104, 78), Rect2(188, 200, 252, 78), Rect2(488, 200, 272, 78), Rect2(808, 200, 116, 78),
]

const CAJAS: Array[Rect2] = [
	# Fila de arriba. La segunda tiene un hueco para esconderse.
	Rect2(90, 345, 180, 70),
	Rect2(320, 345, 60, 70), Rect2(380, 387, 60, 28), Rect2(440, 345, 60, 70),
	Rect2(550, 345, 207, 70), Rect2(811, 345, 59, 70),
	# Fila de abajo. La primera tiene un hueco para esconderse.
	Rect2(90, 480, 60, 70), Rect2(150, 522, 60, 28), Rect2(210, 480, 60, 70),
	Rect2(320, 480, 180, 70), Rect2(811, 480, 59, 70),
]
const CAMIONETA := Rect2(550, 462, 207, 92)
const MESAS: Array[Rect2] = [
	# Herramientas: banco de trabajo y repisa
	Rect2(36, 80, 110, 34), Rect2(228, 80, 72, 28),
	# Descanso: mesa y catre
	Rect2(400, 112, 84, 36), Rect2(536, 84, 64, 100),
	# Oficina: librero, caja fuerte y escritorio
	Rect2(640, 80, 90, 28), Rect2(884, 80, 40, 36), Rect2(826, 122, 78, 34),
]
const TAMBOS: Array[Rect2] = [Rect2(262, 150, 38, 40), Rect2(340, 80, 34, 34)]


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


func _crear_dinteles(textura: Texture2D) -> void:
	var escala := TAM / textura.get_size()
	for r: Rect2 in [
		Rect2(134, 198, 60, 26),
		Rect2(434, 198, 60, 26),
		Rect2(754, 198, 60, 26),
	]:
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
	todo.append_array(CAJAS)
	todo.append(CAMIONETA)
	todo.append_array(MESAS)
	todo.append_array(TAMBOS)
	return todo


## Camino por los pasillos desde `desde` hasta el punto (x, PASILLOS_Y[0]) del pasillo de
## arriba, en tramos rectos, para que un sicario llegue sin atorarse en las cajas.
static func camino_al_pasillo_de_arriba(desde: Vector2, x: float) -> Array[Vector2]:
	var arriba: float = PASILLOS_Y[0]
	var camino: Array[Vector2] = []
	if absf(desde.y - arriba) > 4.0:
		var columna: float = PASILLOS_X[0]
		for c in PASILLOS_X:
			if absf(c - desde.x) < absf(columna - desde.x):
				columna = c
		if absf(columna - desde.x) > 4.0:
			camino.append(Vector2(columna, desde.y))
		camino.append(Vector2(columna, arriba))
	camino.append(Vector2(x, arriba))
	return camino


func _draw() -> void:
	if ResourceLoader.exists(ARTE):
		if Engine.is_editor_hint():
			for r in colisiones():
				draw_rect(r, Color(1, 0.15, 0.15, 0.3), true)
				draw_rect(r, Color(1, 0.15, 0.15, 0.9), false, 1.0)
		return
	_dibujar_provisional()


func _dibujar_provisional() -> void:
	draw_rect(Rect2(Vector2.ZERO, TAM), Color("6b6a66"))
	for x in range(0, int(TAM.x), 48):
		draw_line(Vector2(x, 0), Vector2(x, TAM.y), Color("5f5e5a"), 1.0)
	for y in range(0, int(TAM.y), 48):
		draw_line(Vector2(0, y), Vector2(TAM.x, y), Color("5f5e5a"), 1.0)
	for r in MUROS:
		draw_rect(r, Color("2b2d33"))
	# Cara del muro que da a la nave y a los cuartos: lámina acanalada.
	for r: Rect2 in [Rect2(36, 40, 888, 40), Rect2(36, 226, 104, 52), Rect2(188, 226, 252, 52), Rect2(488, 226, 272, 52), Rect2(808, 226, 116, 52)]:
		draw_rect(r, Color("59616b"))
		for x in range(int(r.position.x) + 6, int(r.end.x), 12):
			draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color("4a515a"), 2.0)
	for r in CAJAS:
		_caja(r)
	for r in MESAS:
		draw_rect(r, Color("5b4130"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y - 10)), Color("7d5c43"))
		draw_rect(r, Color("1c1410"), false, 2.0)
	for r in TAMBOS:
		draw_circle(r.get_center(), r.size.x / 2.0, Color("1d2b3a"))
		draw_circle(r.get_center(), r.size.x / 2.0 - 3.0, Color("35577a"))
	_camioneta(CAMIONETA)
	# Entrada y portón de salida
	draw_rect(Rect2(26, 556, 10, 46), Color("8a6a2f"))
	draw_rect(Rect2(924, 420, 12, 54), Color("3f7a4a"))


func _caja(r: Rect2) -> void:
	var columnas := maxi(1, roundi(r.size.x / 60.0))
	var ancho := r.size.x / columnas
	for i in columnas:
		var c := Rect2(r.position + Vector2(i * ancho, 0), Vector2(ancho, r.size.y))
		draw_rect(c, Color("8c6b42"))
		draw_rect(Rect2(c.position, Vector2(c.size.x, c.size.y * 0.4)), Color("a98555"))
		draw_line(c.position + Vector2(0, c.size.y * 0.4), c.position + Vector2(c.size.x, c.size.y * 0.4), Color("5a4327"), 2.0)
		draw_line(c.position + Vector2(4, c.size.y * 0.4), c.end - Vector2(4, 2), Color("6e5232"), 3.0)
		draw_rect(c, Color("2a1e10"), false, 2.0)


func _camioneta(r: Rect2) -> void:
	draw_rect(r, Color("20242b"))
	draw_rect(Rect2(r.position + Vector2(4, 6), Vector2(96, r.size.y - 14)), Color("3a404b"))
	draw_rect(Rect2(r.position + Vector2(104, 2), Vector2(58, r.size.y - 10)), Color("4b5361"))
	draw_rect(Rect2(r.position + Vector2(110, 8), Vector2(46, 22)), Color("8fa9bd"))
	draw_rect(Rect2(r.position + Vector2(166, 8), Vector2(38, r.size.y - 18)), Color("3a404b"))
	for x: float in [34.0, 176.0]:
		draw_circle(r.position + Vector2(x, r.size.y - 6), 11.0, Color("0d0e11"))
