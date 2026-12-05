extends Node2D

const IMG_CUARTO := preload("res://assets/cuarto/cuarto_mateo.jpg")
const ESCENA_JUGADOR := preload("res://scenes/jugador.tscn")
const ESCENA_BODEGA := "res://scenes/nivel/bodega.tscn"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_MATEO_ENOJADO := "res://assets/retratos/mateo_enojado.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98

var _jugador: Jugador
var _listo: bool = false
var _saliendo: bool = false


func _ready() -> void:
	y_sort_enabled = true
	HUD.entrar_al_juego()
	HUD.mostrar_marcador(true)
	Audio.musica("plaza_tarde")
	_construir_cuarto()
	_colocar_camara_fija()
	_colocar_jugador()
	GameState.guardar_punto_control(_jugador.global_position)
	_iniciar_reflexion()


func _construir_cuarto() -> void:
	var fondo := Sprite2D.new()
	fondo.name = "Fondo"
	fondo.texture = IMG_CUARTO
	fondo.centered = false
	fondo.z_index = -1
	add_child(fondo)

	var cuerpo := StaticBody2D.new()
	cuerpo.name = "Colisiones"
	add_child(cuerpo)

	# Paredes del cuarto (1200 x 896)
	_agregar_caja(cuerpo, Vector2(600, 160), Vector2(1200, 320))
	_agregar_caja(cuerpo, Vector2(600, 740), Vector2(1200, 270))
	_agregar_caja(cuerpo, Vector2(600, 585), Vector2(160, 75))
	_agregar_caja(cuerpo, Vector2(45, 450), Vector2(90, 900))
	_agregar_caja(cuerpo, Vector2(1155, 450), Vector2(90, 900))

	# Muebles
	_agregar_caja(cuerpo, Vector2(210, 415), Vector2(180, 250)) # Cama
	_agregar_caja(cuerpo, Vector2(352, 355), Vector2(85, 110))  # Buró y mochila
	_agregar_caja(cuerpo, Vector2(645, 365), Vector2(205, 110)) # Escritorio y silla
	_agregar_caja(cuerpo, Vector2(998, 395), Vector2(170, 190)) # Mueble TV y ventilador

	# Objetos examinables (versión Acto 2)
	_crear_examinable("Examinar Cama", Vector2(260, 450), Vector2(220, 200), [
		"No pude pegar el ojo revisando el expediente 0314. Si no entro hoy a esa bodega, van a desaparecer todas las pruebas.",
	])
	_crear_examinable("Revisar Celular", Vector2(352, 385), Vector2(110, 130), [
		"Ni un mensaje ni una llamada de Antonio desde ayer... se desapareció justo cuando empecé a preguntar por El Güero.",
	])
	_crear_examinable("Examinar Televisión", Vector2(998, 410), Vector2(190, 220), [
		"Todavía me hierve la sangre... la presidenta negando todo en televisión nacional como si nada hubiera pasado.",
	])

	# Libreta en el escritorio -> Guardar partida (guarda en cuarto_mateo_acto2.tscn)
	var zona_libreta := Interactuable.new()
	zona_libreta.texto = "Libreta (Guardar partida)"
	zona_libreta.position = Vector2(645, 435)
	zona_libreta.radio = 55.0
	zona_libreta.interactuado.connect(_guardar_en_libreta)
	add_child(zona_libreta)

	# Puerta de salida -> La Bodega
	var zona_puerta := Interactuable.new()
	zona_puerta.texto = "Salir hacia la Bodega"
	zona_puerta.position = Vector2(600, 560)
	zona_puerta.radio = 55.0
	zona_puerta.interactuado.connect(_al_salir_puerta)
	add_child(zona_puerta)


func _agregar_caja(padre: StaticBody2D, pos: Vector2, tamano: Vector2) -> void:
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = tamano
	col.shape = rect
	col.position = pos
	padre.add_child(col)


func _crear_examinable(aviso: String, pos: Vector2, tamano: Vector2, textos: Array[String]) -> void:
	var obj := ObjetoExaminable.new()
	obj.texto_aviso = aviso
	obj.position = pos
	obj.tamano_caja = tamano
	obj.retrato_mateo = load(RETRATO_MATEO)
	obj.lineas = textos
	add_child(obj)


func _colocar_camara_fija() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(600, 448)
	cam.zoom = Vector2(0.8, 0.8)
	cam.enabled = true
	add_child(cam)
	cam.make_current()


func _colocar_jugador() -> void:
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.position = Vector2(880, 460)
	_jugador.scale = Vector2(2.1, 2.1)
	add_child(_jugador)
	_jugador.ultima_direccion = "arriba"
	_jugador.animacion.play("idle_arriba")
	var cam := _jugador.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.enabled = false


func _iniciar_reflexion() -> void:
	_jugador.puede_moverse = false
	await get_tree().create_timer(0.4).timeout
	await HUD.dialogo([
		HUD.linea("Mateo", "Qué raro... Antonio lleva desde ayer sin contestar ni un mensaje.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Mateo", "Mejor anoto todo en mi libreta antes de que anochezca y me lanzo a esa bodega.", RETRATO_MATEO_ENOJADO, VOZ_MATEO),
	])
	_listo = true
	_jugador.puede_moverse = true


func _guardar_en_libreta() -> void:
	if not _listo or _saliendo:
		return
	var texto := "Mateo anota la dirección de la bodega en su libreta. Partida guardada."
	if not GameState.guardar_partida(scene_file_path, _jugador.global_position, true):
		texto = "No se pudo guardar la partida."
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]%s[/color][/i]" % texto, null, VOZ_NARRADOR),
	])


func _al_salir_puerta() -> void:
	if not _listo or _saliendo:
		return
	var opcion := await HUD.preguntar(
		HUD.linea("Mateo", "¿Salgo ya rumbo a la bodega?", RETRATO_MATEO, VOZ_MATEO),
		["Salir a la Bodega", "Todavía no"]
	)
	if opcion != 0:
		return

	_saliendo = true
	_jugador.puede_moverse = false
	var capa := CanvasLayer.new()
	capa.layer = 50
	add_child(capa)
	var fondo := ColorRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color.BLACK
	fondo.modulate.a = 0.0
	capa.add_child(fondo)

	var tw := create_tween()
	tw.tween_property(fondo, "modulate:a", 1.0, 0.8)
	await tw.finished

	get_tree().change_scene_to_file(ESCENA_BODEGA)
