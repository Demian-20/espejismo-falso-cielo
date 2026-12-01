extends Node2D

const IMG_CUARTO := preload("res://assets/cuarto/cuarto_mateo.jpg")
const ESCENA_JUGADOR := preload("res://scenes/jugador.tscn")
## Nivel 1 (#77); la puerta del cuarto lleva ahí (#80).
const ESCENA_ARCHIVO := "res://scenes/nivel/archivo.tscn"

const RETRATO_MATEO := "res://assets/retratos/mateo_normal.png"
const RETRATO_MATEO_CONFUNDIDO := "res://assets/retratos/mateo_confundido.png"
const RETRATO_VALERIA := "res://assets/retratos/valeria_neutral.png"
const RETRATO_VALERIA_INCOMODA := "res://assets/retratos/valeria_incomoda.png"
const RETRATO_ANTONIO := "res://assets/retratos/antonio_alegre.png"

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_VALERIA := 1.32
const VOZ_ANTONIO := 0.78

var _jugador: Jugador
var _llamadas_listas: bool = false
var _saliendo: bool = false


func _ready() -> void:
	y_sort_enabled = true
	HUD.mostrar_marcador(true)
	Audio.musica("plaza_tarde")
	_construir_cuarto()
	_colocar_camara_fija()
	_colocar_jugador()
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
		"Apenas dormí tres horas... todavía tengo la cabeza dando vueltas por lo del callejón.",
	])
	_crear_examinable("Examinar Laptop", Vector2(645, 370), Vector2(220, 150), [
		"Mis apuntes de la uni y el reporte del medio tiempo. Me parto el lomo para pagar este cuartito y apenas traía $20 ayer...",
	])
	_crear_examinable("Examinar Televisión", Vector2(998, 410), Vector2(190, 220), [
		"Apagué la tele del puro coraje. Casi me matan a dos cuadras de la plaza y la presidenta sale diciendo que son inventos.",
	])

	var zona_puerta := Interactuable.new()
	zona_puerta.texto = "Salir de casa"
	zona_puerta.position = Vector2(600, 570)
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
	_jugador.scale = Vector2(1.8, 1.8)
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
		HUD.linea("Mateo", "¿'En estado de crisis'...? ¡Ese tipo me apuntó con un arma anoche! ¿Y todavía salen en televisión a reírse diciendo que no pasa nada?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
	])

	# Llamada de Valeria
	_jugador.puede_moverse = false
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.4).timeout
	Audio.reproducir("notificacion")
	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]El celular vibra sobre el buró. Es Valeria.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "Mateo, acabo de ver las noticias... dime por favor que llegaste bien a tu casa anoche.", RETRATO_VALERIA_INCOMODA, VOZ_VALERIA),
		HUD.linea("Mateo", "Valeria... el tipo que se entregó en las noticias fue el que me persiguió en el callejón.", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Valeria", "¿¡Qué!? ¡¿Me estás hablando en serio?! Mateo, cierra la puerta con llave y no salgas hoy, ¡por favor! Si esa gente anda cerca te van a ubicar.", RETRATO_VALERIA_INCOMODA, VOZ_VALERIA),
		HUD.linea("Mateo", "No puedo hacer como que no pasó nada, Valeria. Casi me matan por ir caminando a mi casa, y la presidenta acaba de tapar todo frente a todo el país.", RETRATO_MATEO, VOZ_MATEO),
		HUD.linea("Valeria", "Eres un necio... Escúchame bien: si vas a buscar qué hay detrás de esto, no vayas a ciegas. Un amigo mío de la facultad trabaja en un medio local y guarda notas que nunca le dejaron publicar sobre El Güero.", RETRATO_VALERIA, VOZ_VALERIA),
		HUD.linea("Valeria", "Te mando su ubicación. Pero prométeme que si ves algo raro te regresas en ese mismo instante.", RETRATO_VALERIA_INCOMODA, VOZ_VALERIA),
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
		HUD.linea("Antonio", "Qué onda, bro. Oye... ¿sí llegaste bien ayer a tu depa? Te vi medio desconectado.", RETRATO_ANTONIO, VOZ_ANTONIO),
		HUD.linea("Mateo", "Sí, carnal... oye, ¿tú has escuchado cosas raras de la gente de El Güero aquí en Hermosillo?", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
		HUD.linea("Antonio", "...¿Para qué preguntas esas mamadas, bro? Mejor ni te metas en política ni en chismes de la calle, concéntrate en la uni y ya, ¿va?", RETRATO_ANTONIO, VOZ_ANTONIO),
		HUD.linea("Mateo", "(Qué raro se puso otra vez cuando mencioné a El Güero...)", RETRATO_MATEO_CONFUNDIDO, VOZ_MATEO),
	])

	_llamadas_listas = true
	_jugador.puede_moverse = true


func _al_salir_puerta() -> void:
	if not _llamadas_listas or _saliendo:
		return
	await HUD.dialogo([
		HUD.linea("Mateo", "Hora de salir. Voy a ver al contacto que me pasó Valeria.", RETRATO_MATEO, VOZ_MATEO),
	])
	_saliendo = true
	_jugador.puede_moverse = false
	get_tree().change_scene_to_file(ESCENA_ARCHIVO)
