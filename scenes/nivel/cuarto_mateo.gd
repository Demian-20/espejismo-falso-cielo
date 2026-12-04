extends Node2D

const IMG_CUARTO := preload("res://assets/cuarto/cuarto_mateo.jpg")
const ESCENA_JUGADOR := preload("res://scenes/jugador.tscn")
## Nivel 1 (#77); la puerta del cuarto lleva ahí (#80).
const ESCENA_ARCHIVO := "res://scenes/nivel/archivo.tscn"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_VALERIA := "res://assets/retratos/valeria_neutral.png"
const RETRATO_VALERIA_INCOMODA := "res://assets/retratos/valeria_incomoda.png"
const RETRATO_VALERIA_PREOCUPADA := "res://assets/retratos/valeria_preocupada.png"
const RETRATO_ANTONIO_ALEGRE := "res://assets/retratos/antonio_alegre.png"
const RETRATO_ANTONIO := "res://assets/retratos/antonio_serio.png"
const RETRATO_ANTONIO_BURLON := "res://assets/retratos/antonio_burlon.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_VALERIA := 1.32
const VOZ_ANTONIO := 0.78

var _jugador: Jugador
var _llamadas_listas: bool = false
var _saliendo: bool = false


func _ready() -> void:
	y_sort_enabled = true
	# También se llega aquí desde el menú, al cargar la partida de la libreta.
	HUD.entrar_al_juego()
	HUD.mostrar_marcador(true)
	Audio.musica("plaza_tarde")
	_construir_cuarto()
	_colocar_camara_fija()
	_colocar_jugador()
	GameState.guardar_punto_control(_jugador.global_position)
	if GameState.llamadas_cuarto_vistas:
		_llamadas_listas = true
	else:
		_iniciar_despertar()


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
	_agregar_caja(cuerpo, Vector2(600, 160), Vector2(1200, 320)) # Pared superior hasta el zócalo
	_agregar_caja(cuerpo, Vector2(600, 740), Vector2(1200, 270)) # Pared inferior
	_agregar_caja(cuerpo, Vector2(600, 585), Vector2(160, 75))   # Puerta (para no pisarla)
	_agregar_caja(cuerpo, Vector2(45, 450), Vector2(90, 900))    # Pared izquierda
	_agregar_caja(cuerpo, Vector2(1155, 450), Vector2(90, 900))  # Pared derecha

	# Muebles
	_agregar_caja(cuerpo, Vector2(210, 415), Vector2(180, 250)) # Cama
	_agregar_caja(cuerpo, Vector2(352, 355), Vector2(85, 110))  # Buró y mochila
	_agregar_caja(cuerpo, Vector2(645, 365), Vector2(205, 110)) # Escritorio y silla
	_agregar_caja(cuerpo, Vector2(998, 395), Vector2(170, 190)) # Mueble TV y ventilador

	# Objetos examinables
	_crear_examinable("Examinar Cama", Vector2(260, 450), Vector2(220, 200), [
		"Apenas dormí tres horas... sigo viendo la pistola de anoche cada vez que cierro los ojos.",
	])
	_crear_examinable("Examinar Televisión", Vector2(998, 410), Vector2(190, 220), [
		"Apagué la tele del puro coraje. Casi me matan a dos cuadras de la plaza y salen diciendo que todo está tranquilo.",
	])

	# Libreta en el escritorio -> Guardar partida
	var zona_libreta := Interactuable.new()
	zona_libreta.texto = "Libreta (Guardar partida)"
	zona_libreta.position = Vector2(645, 435)
	zona_libreta.radio = 55.0
	zona_libreta.interactuado.connect(_guardar_en_libreta)
	add_child(zona_libreta)

	# Puerta de salida -> Archivo Municipal
	var zona_puerta := Interactuable.new()
	zona_puerta.texto = "Salir hacia el Archivo"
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


func _iniciar_despertar() -> void:
	_jugador.puede_moverse = false
	await get_tree().create_timer(0.4).timeout

	await HUD.dialogo([
		HUD.linea("Mateo", "¿'En estado de crisis'...? Ese tipo me apuntó con un arma anoche a dos cuadras de la plaza.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Mateo", "Y si no hubiera sido por Don Chente, ahorita sería otro desaparecido más como el hijo de Doña Carmen...", RETRATO_MATEO, VOZ_MATEO),
	])

	# Llamada de Valeria
	_jugador.puede_moverse = false
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.4).timeout
	Audio.reproducir("notificacion")
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]El celular vibra sobre el buró. Es Valeria.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "Mateo, acabo de ver las noticias... dime por favor que llegaste bien a tu casa anoche.", RETRATO_VALERIA_PREOCUPADA, VOZ_VALERIA),
		HUD.linea("Mateo", "Valeria... el tipo que se entregó anoche fue el que me persiguió en el callejón.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Valeria", "¿¡Qué!? ¡¿Me estás hablando en serio?! Mateo, cierra la puerta con llave y no salgas hoy, ¡por favor!", RETRATO_VALERIA_PREOCUPADA, VOZ_VALERIA),
		HUD.linea("Mateo", "No puedo hacer como que no pasó nada. La presidenta acaba de tapar todo en vivo... y además conocí a una señora, Doña Carmen, que sigue buscando a su hijo en la plaza sin que nadie le haga caso.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Valeria", "Eres un necio... Escúchame: ayer hablé con un excompañero de la facultad que trabaja en un periódico local. Dice que todas las denuncias archivadas de desaparecidos terminan guardadas en el Archivo Municipal.", RETRATO_VALERIA, VOZ_VALERIA),
		HUD.linea("Valeria", "Me dijo que no quiere involucrarse en persona porque ya lo amenazaron antes, pero me pasó el dato: a las 10:30 PM dejan abierta la puerta lateral en el cambio de turno.", RETRATO_VALERIA, VOZ_VALERIA),
		HUD.linea("Mateo", "Si el expediente del hijo de Doña Carmen está ahí, seguro vienen los nombres de quiénes los están contactando y moviendo. Voy a entrar hoy en la noche.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Valeria", "Anota todo en tu libreta antes de salir y prométeme que si ves al guardia te escondes y te largas de ahí.", RETRATO_VALERIA_PREOCUPADA, VOZ_VALERIA),
	])

	# Llamada de Antonio. Al cerrar un diálogo el HUD vuelve a soltar a Mateo; se
	# detiene otra vez para que no camine entre una llamada y otra (#80).
	_jugador.puede_moverse = false
	await get_tree().create_timer(0.5).timeout
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.4).timeout
	Audio.reproducir("notificacion")
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Apenas cuelga Valeria, entra otra llamada. Es Antonio.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Antonio", "Qué onda, bro. Oye... ¿sí llegaste bien ayer a tu depa? Te vi medio desconectado.", RETRATO_ANTONIO_BURLON, VOZ_ANTONIO),
		HUD.linea("Mateo", "Sí, carnal... oye, ¿tú has escuchado cosas raras de la gente de El Güero aquí en Hermosillo?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Antonio", "...¿Para qué preguntas esas mamadas, bro? Mejor ni te metas en política ni en chismes de la calle, concéntrate en la uni y ya, ¿va?", RETRATO_ANTONIO, VOZ_ANTONIO),
		HUD.linea("Mateo", "(Qué raro se puso otra vez cuando mencioné a El Güero...)", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
	])

	_llamadas_listas = true
	GameState.llamadas_cuarto_vistas = true
	_jugador.puede_moverse = true


## Guarda en disco; la partida se carga desde el menú y regresa a este cuarto.
func _guardar_en_libreta() -> void:
	if not _llamadas_listas or _saliendo:
		return
	var texto := "Mateo anota sus pistas y pensamientos en su libreta. Partida guardada."
	if not GameState.guardar_partida(scene_file_path, _jugador.global_position, true):
		texto = "No se pudo guardar la partida."
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]%s[/color][/i]" % texto, null, VOZ_NARRADOR),
	])


func _al_salir_puerta() -> void:
	if not _llamadas_listas or _saliendo:
		return
	var opcion := await HUD.preguntar(
		HUD.linea("Mateo", "¿Salgo ya rumbo al Archivo Municipal?", RETRATO_MATEO, VOZ_MATEO),
		["Salir al Archivo", "Todavía no"]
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

	get_tree().change_scene_to_file(ESCENA_ARCHIVO)
