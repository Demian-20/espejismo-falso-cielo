@tool
class_name MapaArchivo
extends Node2D
## Mapa provisional del Archivo del Palacio Municipal (Nivel 1, #77).
##
## Dibuja el piso, los muros y los muebles con figuras simples y crea sus colisiones
## (capa 1), que también tapan la vista del guardia. Cuando esté el arte final se puede
## poner encima como Sprite2D o TileMapLayer y desactivar `dibujar`; las colisiones se quedan.
##
##   +-----------------+--------+-----------------+
##   | Sala de juntas  | escal. | Oficina del dir. |
##   +----  ----------+--------+----------  -----+
##   |          Oficina central y pasillo         |
##   +------  -------+--------+-------  ---------+
##   | Entrada       | baños  | Sala de archiveros |
##   +---------------+--------+--------------------+

const TAM := Vector2(960, 640)
const GROSOR := 16.0

## Muros: rectángulos sólidos. Los huecos entre ellos son las puertas.
const MUROS: Array[Rect2] = [
	# Contorno
	Rect2(0, 0, 960, 16), Rect2(0, 624, 960, 16), Rect2(0, 0, 16, 640), Rect2(944, 0, 16, 640),
	# Entre las salas de arriba y la oficina central (puertas en x 136-184 y 776-824)
	Rect2(0, 232, 136, 16), Rect2(184, 232, 592, 16), Rect2(824, 232, 136, 16),
	# Bloque de la escalera entre las dos salas de arriba
	Rect2(400, 0, 160, 248),
	# Entre la oficina central y las salas de abajo (puertas en x 232-280 y 696-744)
	Rect2(0, 392, 232, 16), Rect2(280, 392, 416, 16), Rect2(744, 392, 216, 16),
	# Bloque de los baños entre la entrada y los archiveros
	Rect2(440, 392, 120, 248),
]

## Muebles: [rectángulo, tipo]. Tapan el paso y la vista igual que los muros.
const MUEBLES: Array = [
	# Sala de juntas
	[Rect2(96, 96, 208, 64), "mesa"],
	[Rect2(150, 16, 120, 14), "pizarron"],
	# Oficina del director
	[Rect2(660, 92, 136, 44), "escritorio"],
	[Rect2(860, 18, 72, 26), "librero"],
	# Oficina central
	[Rect2(120, 262, 76, 30), "escritorio"],
	[Rect2(330, 352, 76, 30), "escritorio"],
	[Rect2(560, 262, 76, 30), "escritorio"],
	[Rect2(800, 352, 76, 30), "escritorio"],
	# Entrada
	[Rect2(40, 450, 96, 24), "banca"],
	[Rect2(330, 520, 40, 40), "maceta"],
	# Sala de archiveros
	[Rect2(576, 420, 44, 60), "archivero"],
	[Rect2(628, 420, 44, 60), "archivero"],
	[Rect2(866, 420, 44, 60), "archivero"],
	[Rect2(760, 540, 44, 60), "archivero"],
]

## Puertas que solo se dibujan (no son huecos): la entrada lateral y la de servicio.
const PUERTAS: Array[Rect2] = [Rect2(0, 536, 16, 52), Rect2(944, 568, 16, 52)]

const COLOR_PISO := Color(0.42, 0.36, 0.3)
const COLOR_PISO_B := Color(0.36, 0.3, 0.25)
const COLOR_MURO := Color(0.2, 0.15, 0.13)
const COLOR_MURO_LUZ := Color(0.34, 0.27, 0.22)
const COLORES := {
	"mesa": Color(0.38, 0.24, 0.14), "escritorio": Color(0.44, 0.29, 0.17), "librero": Color(0.3, 0.2, 0.12),
	"pizarron": Color(0.16, 0.26, 0.2), "banca": Color(0.34, 0.24, 0.16), "maceta": Color(0.24, 0.4, 0.22),
	"archivero": Color(0.42, 0.45, 0.48),
}

## En false no se dibuja nada (para cuando esté el arte final); las colisiones siguen.
@export var dibujar: bool = true:
	set(valor):
		dibujar = valor
		queue_redraw()


func _ready() -> void:
	z_index = -10
	if Engine.is_editor_hint():
		return
	var cuerpo := StaticBody2D.new()
	cuerpo.name = "Colisiones"
	add_child(cuerpo)
	for r in MUROS:
		_agregar_forma(cuerpo, r)
	for m in MUEBLES:
		_agregar_forma(cuerpo, m[0])


func _agregar_forma(cuerpo: StaticBody2D, r: Rect2) -> void:
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	forma.shape = rect
	forma.position = r.get_center()
	cuerpo.add_child(forma)


func _draw() -> void:
	if not dibujar:
		return
	# Piso de mosaico colonial (cuadros de 32).
	for y in range(0, int(TAM.y), 32):
		for x in range(0, int(TAM.x), 32):
			draw_rect(Rect2(x, y, 32, 32), COLOR_PISO if ((x + y) / 32) % 2 == 0 else COLOR_PISO_B)
	# Tapetes de cada zona para distinguirlas.
	draw_rect(Rect2(16, 248, 928, 144), Color(0.3, 0.12, 0.12, 0.35))
	draw_rect(Rect2(560, 408, 384, 216), Color(0.2, 0.22, 0.26, 0.35))
	for r in MUROS:
		draw_rect(r, COLOR_MURO)
		draw_rect(Rect2(r.position, Vector2(r.size.x, minf(4.0, r.size.y))), COLOR_MURO_LUZ)
	for r in PUERTAS:
		draw_rect(r, Color(0.5, 0.33, 0.18))
		draw_rect(r, Color(0.78, 0.6, 0.3), false, 2.0)
	for m in MUEBLES:
		var r: Rect2 = m[0]
		var c: Color = COLORES.get(m[1], Color.GRAY)
		draw_rect(r, c)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), c.lightened(0.25))
		draw_rect(r, c.darkened(0.45), false, 2.0)
		if m[1] == "archivero":
			for k in range(1, 4):
				var y := r.position.y + r.size.y * k / 4.0
				draw_line(Vector2(r.position.x + 4, y), Vector2(r.end.x - 4, y), c.darkened(0.4), 2.0)
